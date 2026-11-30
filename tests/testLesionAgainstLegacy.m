function tests = testLesionAgainstLegacy
%TESTLESIONAGAINSTLEGACY  The new pipeline must reproduce legacy r6 exactly.
%   runtests('testLesionAgainstLegacy')   synthetic cases (~1 min)
%   The real reference scans are checked by testLesionReferenceScans.
%
%   Synthetic cases: r6 is run headless (debug/lesionLegacyRun) on a
%   synthetic scan with three parameter sets that between them use every
%   step and option, and every r6 output is compared with
%   lesionPipelineRun's (debug/lesionCompareToLegacy).
    tests = functiontests(localfunctions);
end

function setupOnce(tc)
    tc.TestData.image = [tempname '.png'];
    makeSyntheticLeafScan(tc.TestData.image);
    tc.addTeardown(@() delete(tc.TestData.image));
end

function testDefaults(tc)
    p = lesionParameterSchema();
    p.process.main.reference.backRoi = [5 5 30 30];
    checkCase(tc, p);
end

function testAllOptionalSteps(tc)
    % calibration, crop, all three reference rectangles, shading, edits,
    % criteria (none), k-means on RGB
    p = lesionParameterSchema();
    p.file.main.calibration.use = true;
    p.file.main.calibration.line = [10 10; 110 40];
    p.file.main.calibration.lengthMm = 5;
    p.process.main.crop.roi = [20 30 640 840];
    p.process.main.reference.backRoi = [5 5 30 30];
    p.process.main.reference.leafRoi = [150 300 20 40];
    p.process.main.reference.lesionRoi = [300 400 10 10];
    p.process.background.shading.use = true;
    p.leaf.segmentation.edit.use = true;
    p.leaf.segmentation.edit.addLine = {[60 100; 60 300]};
    p.leaf.segmentation.edit.delLine = {[100 100; 600 100]};
    p.leaf.segmentation.edit.addArea = {[10 10; 40 10; 40 40; 10 40; 10 10]};
    p.leaf.segmentation.edit.delArea = {[100 600; 200 600; 200 700; 100 700; 100 600]};
    p.cluster.main.criteria.use = true;
    p.cluster.main.kmeans.use = true;
    p.cluster.main.kmeans.nClusters = 3;
    p.cluster.main.kmeans.sampling = 5;
    p.cluster.main.kmeans.channel1Use = true;
    p.cluster.main.kmeans.channel2Use = true;
    p.cluster.main.kmeans.channel3Use = true;
    checkCase(tc, p);
end

function testOtherBranches(tc)
    % other criteria and comparisons, rotation, sub-sampling, no alignment
    % or vein removal, saturation channel, positive signs, other scales
    p = lesionParameterSchema();
    p.file.main.load.rotate = true;
    p.process.main.crop.subsampleUse = true;
    p.process.main.crop.subsampleKernel = 3;
    p.process.main.reference.backRoi = [3 3 12 12];
    p.leaf.segmentation.criterion1.channel = 'green';
    p.leaf.segmentation.criterion1.method = 'bk - SD';
    p.leaf.segmentation.criterion2.use = true;
    p.leaf.segmentation.criterion2.channel = 'intensity';
    p.leaf.segmentation.criterion2.method = '<';
    p.leaf.segmentation.criterion2.value = 0.8;
    p.leaf.segmentation.criterion3.use = true;
    p.leaf.segmentation.criterion3.channel = 'saturation';
    p.leaf.segmentation.criterion3.method = 'bk + SD';
    p.leaf.segmentation.criteria.sdFactor = 2;
    p.leaf.segmentation.cleanup.minArea = 2000;
    p.leaf.process.align.use = false;
    p.leaf.process.veins.use = false;
    p.leaf.process.mask.border = 2;
    p.lesion.detection.saturation.use = true;
    p.lesion.detection.saturation.sign = 'pos';
    p.lesion.detection.hue.sign = 'pos';
    p.lesion.detection.scale.min = 5;
    p.lesion.detection.scale.max = 9;
    p.lesion.detection.scale.aspect = 2;
    checkCase(tc, p);
end

function checkCase(tc, p)
    ref = lesionLegacyRun(tc.TestData.image, p);
    failed = ref.steps(~cellfun(@isempty, {ref.steps.error}));
    tc.assertEmpty(failed, 'r6 itself failed on this case');
    r = lesionPipelineRun(tc.TestData.image, p);
    T = lesionCompareToLegacy(ref, r);
    tc.verifyGreaterThan(height(T), 10);
    tc.verifyTrue(all(T.Match), sprintf('Differs from r6:\n%s', formattedDisplayText(T(~T.Match, :))));
end
