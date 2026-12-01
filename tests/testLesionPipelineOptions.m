function tests = testLesionPipelineOptions
%TESTLESIONPIPELINEOPTIONS  Phase 3 speed / memory options change nothing in the results.
%   runtests('testLesionPipelineOptions')
%   - 'Keep', 'results' gives the same tables and masks as 'Keep', 'all';
%   - reading only the crop region of a TIFF gives the same crop as
%     reading the whole image;
%   - r6's 'enhanced' image made on demand has the expected channels.
%   (Identity with r6 itself is tested by testLesionAgainstLegacy and
%   testLesionReferenceScans.)
    tests = functiontests(localfunctions);
end

function setupOnce(tc)
    d = tempname;
    mkdir(d);
    tc.TestData.tif = fullfile(d, 'scan.tif');
    im = makeSyntheticLeafScan('');
    imwrite(im, tc.TestData.tif, 'Compression', 'lzw');
    tc.TestData.image = im;
    tc.addTeardown(@() rmdir(d, 's'));
    p = lesionParameterSchema();
    p.process.main.crop.roi = [20 30 640 840];
    p.process.main.reference.backRoi = [5 5 30 30];
    tc.TestData.p = p;
end

function testKeepResultsSameTables(tc)
    p = tc.TestData.p;
    a = lesionPipelineRun(tc.TestData.tif, p);
    b = lesionPipelineRun(tc.TestData.tif, p, 'Keep', 'results');
    for f = {'leafTable', 'lesionTable', 'lesionMask', 'analysisMask', 'cropAligned', 'leafLabel', 'lesionResponse'}
        tc.verifyEqual(b.(f{1}), a.(f{1}), f{1});
    end
    tc.verifyFalse(isfield(b, 'hsv') || isfield(b, 'hsvDeveined'), 'large intermediates should be freed');
end

function testTiffRegionReadSameCrop(tc)
    p = tc.TestData.p;
    fromFile = lesionPipelineRun(tc.TestData.tif, p, 'Until', 'crop');      % reads the region only
    fromArray = lesionPipelineRun(tc.TestData.image, p, 'Until', 'crop');   % whole image in memory
    tc.verifyEqual(fromFile.crop, fromArray.crop);
    tc.verifyEqual(fromFile.hsv, fromArray.hsv);
    tc.verifyEqual(fromFile.steps.Step{1}, 'load');
end

function testEnhancedOnDemand(tc)
    p = tc.TestData.p;
    r = lesionPipelineRun(tc.TestData.tif, p, 'Until', 'lesions');
    e = lesionEnhancedImage(r.hsvDeveined, r.leafTable.MaxInt, p.lesion.detection, p.leaf.colour.hueScale);
    tc.verifyEqual(e(:, :, 2), r.hsvDeveined(:, :, 2));          % S unchanged (it can leave 0..1 after vein removal)
    h = e(:, :, 1);
    v = e(:, :, 3);
    tc.verifyTrue(all(h(:) >= 0 & h(:) <= 1), 'H is 1 - stretched hue, in 0..1');
    tc.verifyTrue(all(v(:) >= 0 & v(:) <= 1), 'V is 1 - stretched value, in 0..1');
    tc.verifyEqual(h, 1 - lesionStretchChannel(r.hsvDeveined, 1, r.leafTable.MaxInt, p.leaf.colour.hueScale));
end
