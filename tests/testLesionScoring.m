function tests = testLesionScoring
%TESTLESIONSCORING  Hand-scoring tool, coordinate mapping and evaluation.
%   runtests('testLesionScoring')
%   Uses synthetic scans whose lesion centres are known
%   (makeSyntheticLeafScan), with tilted leaves so alignment rotates them.
    tests = functiontests(localfunctions);
end

function setupOnce(tc)
    d = tempname;
    mkdir(d);
    tc.TestData.folder = d;
    tc.TestData.scan = fullfile(d, 'scan.tif');
    [im, truth] = makeSyntheticLeafScan('', 'Tilt', 4, 'Seed', 5);
    imwrite(im, tc.TestData.scan, 'Compression', 'lzw');
    tc.TestData.truth = truth;
    p = lesionParameterSchema();
    p.process.main.crop.roi = [20 30 640 840];
    p.process.main.reference.backRoi = [5 5 30 30];
    lesionParameterSave(fullfile(d, 'scan_parameters.mat'), p);
    tc.TestData.p = lesionParameters(fullfile(d, 'scan_parameters.mat'));
    tc.addTeardown(@() rmdir(d, 's'));
end

function testScanCropRoundTrip(tc)
    p = tc.TestData.p;
    xy = [100.5 200; 37 41; 600 700];
    tc.verifyEqual(lesionScanToCrop(lesionScanToCrop(xy, p), p, true), xy, 'AbsTol', 1e-12);
    tc.verifyEqual(lesionScanToCrop([20 30], p), [1 1]);       % crop starts at the roi corner
    p.process.main.crop.subsampleUse = true;                   % kernel 3: 2 scan px per crop px
    tc.verifyEqual(lesionScanToCrop(lesionScanToCrop(xy, p), p, true), xy, 'AbsTol', 1e-12);
end

function testAlignPointsFollowPixels(tc)
    % a point mapped forward lands where alignment moved that leaf pixel
    p = tc.TestData.p;
    r = lesionPipelineRun(tc.TestData.scan, p, 'Until', 'process');
    k = 2;
    s = r.leafStatsOriginal(k);
    pos = round(s.BoundingBox);
    [rr, cc] = find(s.Image);
    pick = round(numel(rr) / 2);
    one = false(size(s.Image));
    one(rr(pick), cc(pick)) = true;
    o = s.Orientation;
    moved = imrotate(one, 90 * sign(o) - o, 'nearest', 'crop');
    [mr, mc] = find(moved, 1);
    xy = [cc(pick) + pos(1) - 1, rr(pick) + pos(2) - 1];
    [a, leaf] = lesionAlignPoints(xy, r, p, 'forward');
    tc.verifyEqual(leaf, k);
    tc.verifyLessThanOrEqual(norm(a - [mc + pos(1) - 1, mr + pos(2) - 1]), 1.5);
    back = lesionAlignPoints(a, r, p, 'inverse');
    tc.verifyEqual(back, xy, 'AbsTol', 1e-9);
end

function testEvaluateWithTrueLesions(tc)
    % marks at the synthetic lesions' true centres: most are found, and
    % deleting the marks makes the found lesions false positives
    p = tc.TestData.p;
    t = tc.TestData.truth.lesions;
    s = lesionScoresLoad();
    s.regions = [20 30 640 840];                               % the whole crop, in scan pixels
    s.lesions = table(t.X, t.Y, ones(height(t), 1), repmat({'lesion'}, height(t), 1), ...
        repmat({[]}, height(t), 1), 'VariableNames', {'X', 'Y', 'Region', 'Type', 'Outline'});
    r = lesionPipelineRun(tc.TestData.scan, p);
    [sm, pts] = lesionScoreEvaluate(r, p, s);
    tc.verifyEqual(sm.Marked, height(t));
    tc.verifyEqual(sm.TP + sm.FN, sm.Marked);
    tc.verifyGreaterThan(sm.Recall, 0.7, formattedDisplayText(pts(pts.Cause ~= "found", :)));
    s.lesions = s.lesions([], :);
    sm0 = lesionScoreEvaluate(r, p, s);
    tc.verifyEqual(sm0.FP, sm0.Detected);
    tc.verifyEqual(sm0.TP, 0);
end

function testOutlineAreaAndDice(tc)
    % an outline drawn round a detected lesion's own pixels gives Dice ~1
    p = tc.TestData.p;
    r = lesionPipelineRun(tc.TestData.scan, p);
    CC = bwconncomp(r.lesionMask);
    [~, j] = max(cellfun(@numel, CC.PixelIdxList));
    one = false(size(r.lesionMask));
    one(CC.PixelIdxList{j}) = true;
    b = bwboundaries(one, 'noholes');
    outlineA = fliplr(b{1});                                  % aligned [x y]
    outlineScan = lesionScanToCrop(lesionAlignPoints(outlineA, r, p, 'inverse'), p, true);
    c = lesionScanToCrop(lesionAlignPoints([r.lesionTable.X(j) r.lesionTable.Y(j)], r, p, 'inverse'), p, true);
    s = lesionScoresLoad();
    s.regions = [20 30 640 840];
    s.lesions = table(c(1), c(2), 1, {'lesion'}, {outlineScan}, ...
        'VariableNames', {'X', 'Y', 'Region', 'Type', 'Outline'});
    [sm, pts] = lesionScoreEvaluate(r, p, s);
    tc.verifyEqual(pts.Detection(1), j);
    tc.verifyGreaterThan(sm.MeanDice, 0.8);
    tc.verifyEqual(sm.MedianAreaRatio, 1, 'RelTol', 0.35);
end

function testToolMarksAndSaves(tc)
    p = tc.TestData.p;
    tool = lesionScoringTool(tc.TestData.scan, 'Profile', '');
    tc.addTeardown(@() tool.close());
    tool.figure.Visible = 'off';
    tool.addRegion([100 100 200 300]);                        % crop pixels
    tool.mark([150 150], 'lesion');
    tool.mark([160 200], 'uncertain');
    tool.mark([500 800], 'lesion');                           % outside the region: ignored
    tool.outline([140 140; 160 140; 160 160; 140 160]);       % round the first mark
    s = tool.scores();
    tc.verifyEqual(size(s.regions), [1 4]);
    tc.verifyEqual(height(s.lesions), 2);
    tc.verifyEqual(s.lesions.Type, {'lesion'; 'uncertain'});
    tc.verifyNotEmpty(s.lesions.Outline{1});
    tc.verifyEqual(lesionScanToCrop([s.lesions.X(1) s.lesions.Y(1)], p), [150 150], 'AbsTol', 1e-9);
    tool.mark([152 151], 'delete');
    tc.verifyEqual(height(tool.scores().lesions), 1);
    tool.save();
    tc.verifyTrue(isfile(fullfile(tc.TestData.folder, 'scan_scores.mat')));
    re = lesionScoresLoad(tc.TestData.scan);
    tc.verifyEqual(height(re.lesions), 1);
    delete(fullfile(tc.TestData.folder, 'scan_scores.mat'));
end
