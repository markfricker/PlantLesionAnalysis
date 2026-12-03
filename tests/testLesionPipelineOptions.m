function tests = testLesionPipelineOptions
%TESTLESIONPIPELINEOPTIONS  Phase 3 speed / memory options change nothing in the results.
%   runtests('testLesionPipelineOptions')
%   - 'Keep', 'results' gives the same tables and masks as 'Keep', 'all';
%   - reading only the crop region of a TIFF gives the same crop as
%     reading the whole image;
%   - r6's 'enhanced' image made on demand has the expected channels;
%   - colour smoothing (for JPEG scans) removes colour blocks, keeps
%     brightness, and when off leaves the crop as r6 makes it;
%   - the scale comes from the file's dpi by default, from a drawn line
%     when asked, and stays 1 mm per pixel with neither.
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

function testColourSmoothing(tc)
    % JPEG-like 8x8 colour blocks are smoothed away; brightness is kept and
    % the option off leaves the crop exactly as r6 makes it
    p = tc.TestData.p;
    im = tc.TestData.image;
    ycc = double(rgb2ycbcr(im));
    [nr, nc, ~] = size(im);
    [cc, rr] = meshgrid(1:nc, 1:nr);
    blocks = 6 * (2 * mod(floor(rr / 8) + floor(cc / 8), 2) - 1);   % +-6 checkerboard of 8x8 blocks
    ycc(:, :, 2) = ycc(:, :, 2) + blocks;
    noisy = ycbcr2rgb(uint8(ycc));
    off = lesionPipelineRun(noisy, p, 'Until', 'crop');
    plain = lesionCropRun(noisy, p.process.main.crop, false);
    tc.verifyEqual(off.crop, plain, 'off: the crop is unchanged');
    p.process.main.crop.colourSmoothUse = true;
    on = lesionPipelineRun(noisy, p, 'Until', 'crop');
    yOff = double(rgb2ycbcr(off.crop));
    yOn = double(rgb2ycbcr(on.crop));
    dY = abs(yOn(:, :, 1) - yOff(:, :, 1));
    % brightness kept, except where the colour change hits the RGB gamut edge
    tc.verifyLessThanOrEqual(quantile(dY(:), 0.999), 2, 'brightness kept');
    tc.verifyLessThan(mean(dY(:)), 0.5, 'brightness kept');
    edgeOff = mean(abs(diff(yOff(:, :, 2), 1, 2)), 'all');
    edgeOn = mean(abs(diff(yOn(:, :, 2), 1, 2)), 'all');
    tc.verifyLessThan(edgeOn, 0.5 * edgeOff, 'colour blocks smoothed');
    r = lesionPipelineRun(noisy, p);                                % the rest of the pipeline runs
    tc.verifyTrue(istable(r.lesionTable));
end

function testScaleFromDpi(tc)
    p = tc.TestData.p;
    im = tc.TestData.image;
    d = fileparts(tc.TestData.tif);
    tif = fullfile(d, 'scan600.tif');
    imwrite(im, tif, 'Resolution', 600);
    png = fullfile(d, 'scan.png');
    imwrite(im, png);                                   % no resolution recorded
    tc.verifyEqual(lesionImageDpi(tif), 600);
    tc.verifyEmpty(lesionImageDpi(png));
    r = lesionPipelineRun(tif, p, 'Until', 'crop');
    tc.verifyEqual(r.dpi, 600);
    tc.verifyEqual(r.mmPerPixel, 25.4 / 600, 'RelTol', 1e-12);
    tc.verifyEqual(lesionPipelineRun(png, p, 'Until', 'crop').mmPerPixel, 1, 'no dpi: pixels');
    tc.verifyEqual(lesionPipelineRun(im, p, 'Until', 'crop').mmPerPixel, 1, 'an array has no dpi');
    q = p;
    q.file.main.calibration.source = 'line';
    q.file.main.calibration.line = [10 10; 110 10];
    q.file.main.calibration.lengthMm = 5;
    tc.verifyEqual(lesionPipelineRun(tif, q, 'Until', 'crop').mmPerPixel, 0.05, 'RelTol', 1e-12);
    q = p;
    q.file.main.calibration.use = false;
    tc.verifyEqual(lesionPipelineRun(tif, q, 'Until', 'crop').mmPerPixel, 1);
end
