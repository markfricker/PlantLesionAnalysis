function tests = testLesionScoring
%TESTLESIONSCORING  Coordinate mapping and evaluation of hand scores.
%   (The app's Scoring tab is tested in testLesionApp.)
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
    % healthy leaf / background spot checks: on a lesion, on the background
    nb = height(s.lesions);
    s.lesions(nb + 1, :) = {t.X(1), t.Y(1), 0, 'leaf', {[]}};
    s.lesions(nb + 2, :) = {t.X(1), t.Y(1), 0, 'background', {[]}};
    s.lesions(nb + 3, :) = {25, 35, 0, 'background', {[]}};       % crop corner: paper
    [sm, pts] = lesionScoreEvaluate(r, p, s);
    tc.verifyEqual(sm.Marked, height(t));                            % spot checks not counted as marks
    tc.verifyEqual([sm.LeafPoints sm.BackgroundPoints], [1 2]);
    tc.verifyEqual(pts.Cause(nb + (1:3))', ["in lesion" "on leaf" "ok"]);
    s.lesions = s.lesions([], :);
    sm0 = lesionScoreEvaluate(r, p, s);
    tc.verifyEqual(sm0.FP, sm0.Detected);
    tc.verifyEqual(sm0.TP, 0);
end

function testStrokePixels(tc)
    % a painted stroke covers the pixels within Width/2 of its line;
    % leaf strokes over detected lesions count as in lesion
    p = tc.TestData.p;
    s = lesionScoresLoad();
    s.strokes = table({'leaf'; 'background'}, [11; 5], {[120 230; 220 230]; [25 35]}, ...
        'VariableNames', {'Type', 'Width', 'Points'});                    % scan pixels
    [xy, type, k] = lesionScoreStrokePixels(s, p, [840 640]);
    leaf = xy(type == "leaf", :);
    c = lesionScanToCrop([120 230; 220 230], p);
    tc.verifyEqual(min(leaf(:, 1)), c(1, 1) - 5, 'AbsTol', 1);
    tc.verifyEqual(max(leaf(:, 1)), c(2, 1) + 5, 'AbsTol', 1);
    tc.verifyEqual(max(abs(leaf(:, 2) - c(1, 2))), 5, 'AbsTol', 1);
    tc.verifyEqual(nnz(type == "background"), nnz(k == 2));
    tc.verifyEqual(nnz(type == "background"), 21, 'AbsTol', 8);          % a dot of radius 2.5
    % over the true lesions: some leaf pixels fall in detections
    r = lesionPipelineRun(tc.TestData.scan, p);
    t = tc.TestData.truth.lesions;
    s.strokes = table(repmat({'leaf'}, 3, 1), [9; 9; 9], {[t.X(1) t.Y(1)]; [t.X(2) t.Y(2)]; [25 35; 60 35]}, ...
        'VariableNames', {'Type', 'Width', 'Points'});
    [sm, ~, ~, px] = lesionScoreEvaluate(r, p, s);
    tc.verifyEqual(sm.LeafStrokePixels, height(px));
    tc.verifyGreaterThan(sm.LeafStrokeInLesion, 0);
    tc.verifyGreaterThan(sm.LeafStrokeOffLeaf, 0);                        % the paper stroke
end

function testOldScoresGetStrokes(tc)
    % version 1 files (no strokes) load with an empty strokes table
    f = fullfile(tc.TestData.folder, 'old_scores.mat');
    scores = rmfield(lesionScoresLoad(), 'strokes');
    scores.version = 1;
    save(f, 'scores');
    s = lesionScoresLoad(f);
    tc.verifyEqual(height(s.strokes), 0);
    tc.verifyEqual(s.strokes.Properties.VariableNames, {'Type', 'Width', 'Points'});
    delete(f);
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

function testAxesFill(tc)
    % the view takes the shape of the axes box, so a zoom fills its width
    fig = uifigure('Position', [100 100 900 500]);
    tc.addTeardown(@() delete(fig));
    g = uigridlayout(fig, [1 1]);
    ax = uiaxes(g);
    imshow(rand(900, 300), 'Parent', ax);
    drawnow
    lesionAxesFill(ax, [100 150], [400 450]);
    drawnow
    ax.Units = 'pixels';
    box = ax.InnerPosition(3) / ax.InnerPosition(4);          % the plot box as drawn
    tc.verifyEqual(diff(ax.XLim) / diff(ax.YLim), box, 'RelTol', 0.05);
    tc.verifyGreaterThan(diff(ax.XLim), 1.5 * 50);            % a wide view, not a 50 px strip
    tc.verifyEqual(diff(ax.YLim), 50, 'AbsTol', 1e-9);           % the taller side is kept
    tc.verifyEqual(mean(ax.XLim), 125, 'AbsTol', 1e-9);          % centred
end
