function [summary, points, falsePositives, strokePixels] = lesionScoreEvaluate(r, p, scores, varargin)
%LESIONSCOREEVALUATE  Compare detected lesions with hand scores.
%   [summary, points, falsePositives, strokePixels] = lesionScoreEvaluate(r, p, scores)
%     r       lesionPipelineRun results (needs leafMask, leafStatsOriginal,
%             analysisMask, lesionMask, lesionTable; run with 'Keep', 'all')
%     p       the parameters r was made with
%     scores  hand scores (lesionScoresLoad / the app's Scoring tab):
%             regions scored completely, and the lesions marked in them,
%             in scan pixel coordinates
%
%   Each marked lesion is mapped onto the aligned leaves
%   (lesionScanToCrop, lesionAlignPoints) and paired with the nearest
%   detected lesion within 'Tolerance' pixels (default 5), each detection
%   at most once (closest pairs first). Then, inside the scored regions:
%     TP  marked lesions with a detection
%     FN  marked lesions without one; points.Cause says why:
%           'not on leaf'       the mark is outside the segmented leaves
%           'outside analysis'  on a leaf but outside analysisMask (border)
%           'merged'            the nearest detection was already paired
%                               with another mark (two lesions found as one)
%           'not detected'      no detection near it
%     FP  detections (centroid in a scored region) paired with no mark
%   Marks of Type 'uncertain' are paired like the others but count neither
%   way, and detections paired with them are not FPs.
%   Points of Type 'leaf' (healthy leaf) and 'background' are spot checks,
%   inside regions or not, and are not paired. points.Cause for them:
%     leaf        'ok', 'in lesion' (a detection within Tolerance: a false
%                 positive), 'not on leaf' (missed by the leaf mask)
%     background  'ok', 'on leaf' (inside the leaf mask)
%   Painted strokes (scores.strokes, lesionScoreStrokePixels) are checked
%   pixel by pixel: healthy leaf pixels inside a detected lesion (exactly,
%   no tolerance) or off the leaf mask, background pixels on the leaf mask.
%   For marked lesions with an outline, the outline is mapped too and
%   compared with the paired detection: AreaRatio (detected / marked) and
%   Dice overlap.
%
%   summary (one row): Regions, ScoredArea_mm2, Marked, Uncertain,
%   Detected (in regions), TP, FP, FN, Precision, Recall, F1, FN by cause,
%   Outlined, MedianAreaRatio, MeanDice, LeafPoints, LeafInLesion,
%   LeafNotOnLeaf, BackgroundPoints, BackgroundOnLeaf, LeafStrokePixels,
%   LeafStrokeInLesion, LeafStrokeOffLeaf, BackgroundStrokePixels,
%   BackgroundStrokeOnLeaf (pixel counts, crop pixels).
%   points: one row per mark (scan and aligned coordinates, paired
%   detection ID, distance, Cause, AreaRatio, Dice).
%   falsePositives: the unpaired detections in scored regions (ID, X, Y in
%   aligned and scan coordinates, Area).
%   strokePixels: one row per painted pixel: X, Y (crop), Type, Stroke
%   (row of scores.strokes), OnLeaf (leaf mask), InLesion (detected).

    o = inputParser;
    o.addParameter('Tolerance', 5);
    o.parse(varargin{:});
    tol = o.Results.Tolerance;

    regions = scores.regions;
    L = scores.lesions;
    n = height(L);
    mm = r.mmPerPixel;

    % ---- marks: scan -> crop -> aligned ------------------------------------
    xyCrop = lesionScanToCrop([L.X L.Y], p);
    [xyA, leafOf] = lesionAlignPoints(xyCrop, r, p, 'forward');

    % ---- detections ------------------------------------------------------------
    CC = bwconncomp(r.lesionMask);            % same order as r.lesionTable
    lab = labelmatrix(CC);
    [nr, nc] = size(lab);
    det = r.lesionTable;
    detCrop = lesionAlignPoints([det.X det.Y], r, p, 'inverse');
    detScan = lesionScanToCrop(detCrop, p, true);
    inRegion = false(height(det), 1);
    for k = 1:size(regions, 1)
        g = regions(k, :);
        inRegion = inRegion | (detScan(:, 1) >= g(1) & detScan(:, 1) <= g(1) + g(3) & ...
                               detScan(:, 2) >= g(2) & detScan(:, 2) <= g(2) + g(4));
    end

    % ---- candidate pairs within tolerance ------------------------------------------
    pairs = zeros(0, 3);                       % mark, detection, distance
    [dx, dy] = meshgrid(-ceil(tol):ceil(tol));
    isMark = ismember(L.Type, {'lesion', 'uncertain'});
    near = zeros(n, 1);                        % any detection within tol (leaf points)
    for i = 1:n
        if leafOf(i) == 0, continue, end
        c = round(xyA(i, :));
        xs = c(1) + dx(:); ys = c(2) + dy(:);
        ok = xs >= 1 & xs <= nc & ys >= 1 & ys <= nr;
        xs = xs(ok); ys = ys(ok);
        ids = double(lab(sub2ind([nr nc], ys, xs)));
        dist = hypot(xs - xyA(i, 1), ys - xyA(i, 2));
        keep = ids > 0 & dist <= tol;
        if ~any(keep), continue, end
        if ~isMark(i)
            near(i) = ids(find(keep, 1));
            continue
        end
        [u, ~, g] = unique(ids(keep));
        dmin = accumarray(g, dist(keep), [], @min);
        pairs = [pairs; repmat(i, numel(u), 1), u, dmin]; %#ok<AGROW>
    end
    pairs = sortrows(pairs, 3);
    pairedDet = zeros(n, 1);
    pairDist = nan(n, 1);
    used = false(height(det), 1);
    for k = 1:size(pairs, 1)
        i = pairs(k, 1); j = pairs(k, 2);
        if pairedDet(i) == 0 && ~used(j)
            pairedDet(i) = j;
            pairDist(i) = pairs(k, 3);
            used(j) = true;
        end
    end

    % ---- causes of misses ------------------------------------------------------------
    certain = strcmp(L.Type, 'lesion');
    cause = repmat("", n, 1);
    cause(pairedDet > 0) = "found";
    for i = find(pairedDet == 0 & isMark)'
        if leafOf(i) == 0
            cause(i) = "not on leaf";
            continue
        end
        c = round(xyA(i, :));
        if ~r.analysisMask(c(2), c(1))
            cause(i) = "outside analysis";
        elseif any(pairs(:, 1) == i)
            cause(i) = "merged";
        else
            cause(i) = "not detected";
        end
    end

    % ---- healthy leaf and background points ------------------------------------------------
    c = round(xyCrop);
    onMask = false(n, 1);
    okc = c(:, 1) >= 1 & c(:, 1) <= size(r.leafMask, 2) & c(:, 2) >= 1 & c(:, 2) <= size(r.leafMask, 1);
    onMask(okc) = r.leafMask(sub2ind(size(r.leafMask), c(okc, 2), c(okc, 1)));
    isLeaf = strcmp(L.Type, 'leaf');
    isBack = strcmp(L.Type, 'background');
    cause(isLeaf) = "ok";
    cause(isLeaf & near > 0) = "in lesion";
    cause(isLeaf & ~onMask) = "not on leaf";
    cause(isBack) = "ok";
    cause(isBack & onMask) = "on leaf";
    pairedDet(isLeaf) = near(isLeaf);

    % ---- painted strokes, pixel by pixel --------------------------------------------------------
    [sxy, stype, sk] = lesionScoreStrokePixels(scores, p, size(r.leafMask));
    sOnLeaf = r.leafMask(sub2ind(size(r.leafMask), sxy(:, 2), sxy(:, 1)));
    sInLesion = false(size(sOnLeaf));
    if any(sOnLeaf)
        [sa, sleaf] = lesionAlignPoints(sxy(sOnLeaf, :), r, p, 'forward');
        sa = round(sa);
        ok = sleaf > 0 & sa(:, 1) >= 1 & sa(:, 1) <= nc & sa(:, 2) >= 1 & sa(:, 2) <= nr;
        hit = false(size(sleaf));
        hit(ok) = lab(sub2ind([nr nc], sa(ok, 2), sa(ok, 1))) > 0;
        sInLesion(sOnLeaf) = hit;
    end
    strokePixels = table(sxy(:, 1), sxy(:, 2), stype, sk, sOnLeaf, sInLesion, ...
        'VariableNames', {'X', 'Y', 'Type', 'Stroke', 'OnLeaf', 'InLesion'});
    sLeaf = stype == "leaf";
    sBack = stype == "background";

    % ---- outlines: area ratio and Dice ---------------------------------------------------
    areaRatio = nan(n, 1);
    dice = nan(n, 1);
    hasOutline = false(n, 1);
    if ismember('Outline', L.Properties.VariableNames)
        for i = 1:n
            ol = L.Outline{i};
            if isempty(ol), continue, end
            hasOutline(i) = true;
            if pairedDet(i) == 0, continue, end
            olA = lesionAlignPoints(lesionScanToCrop(ol, p), r, p, 'forward');
            truth = poly2mask(olA(:, 1), olA(:, 2), nr, nc);
            found = lab == pairedDet(i);
            areaRatio(i) = nnz(found) / max(1, nnz(truth));
            dice(i) = 2 * nnz(truth & found) / (nnz(truth) + nnz(found));
        end
    end

    % ---- tables ----------------------------------------------------------------------------
    points = table((1:n)', L.X, L.Y, xyA(:, 1), xyA(:, 2), L.Region, string(L.Type), leafOf, ...
        pairedDet, pairDist, cause, hasOutline, areaRatio, dice, ...
        'VariableNames', {'Mark', 'ScanX', 'ScanY', 'AlignedX', 'AlignedY', 'Region', 'Type', ...
        'Leaf', 'Detection', 'Distance', 'Cause', 'Outlined', 'AreaRatio', 'Dice'});
    fpIdx = find(inRegion & ~used);
    falsePositives = table(fpIdx, det.X(fpIdx), det.Y(fpIdx), detScan(fpIdx, 1), detScan(fpIdx, 2), ...
        det.Area(fpIdx), 'VariableNames', {'Detection', 'AlignedX', 'AlignedY', 'ScanX', 'ScanY', 'Area'});

    tp = nnz(certain & pairedDet > 0);
    fn = nnz(certain & pairedDet == 0);
    fp = numel(fpIdx);
    precision = tp / max(1, tp + fp);
    recall = tp / max(1, tp + fn);
    f1 = 2 * precision * recall / max(eps, precision + recall);
    scanArea = sum(regions(:, 3) .* regions(:, 4));        % scan pixels (calibration is per scan pixel)
    summary = table(size(regions, 1), scanArea * mm^2, nnz(certain), nnz(strcmp(L.Type, 'uncertain')), ...
        nnz(inRegion), tp, fp, fn, precision, recall, f1, ...
        nnz(certain & cause == "not on leaf"), nnz(certain & cause == "outside analysis"), ...
        nnz(certain & cause == "merged"), nnz(certain & cause == "not detected"), ...
        nnz(hasOutline), median(areaRatio(certain & hasOutline), 'omitnan'), ...
        mean(dice(certain & hasOutline), 'omitnan'), ...
        nnz(isLeaf), nnz(cause == "in lesion"), nnz(isLeaf & cause == "not on leaf"), ...
        nnz(isBack), nnz(cause == "on leaf"), ...
        nnz(sLeaf), nnz(sLeaf & sInLesion), nnz(sLeaf & ~sOnLeaf), nnz(sBack), nnz(sBack & sOnLeaf), ...
        'VariableNames', {'Regions', 'ScoredArea_mm2', 'Marked', 'Uncertain', 'Detected', ...
        'TP', 'FP', 'FN', 'Precision', 'Recall', 'F1', 'FNNotOnLeaf', 'FNOutsideAnalysis', ...
        'FNMerged', 'FNNotDetected', 'Outlined', 'MedianAreaRatio', 'MeanDice', ...
        'LeafPoints', 'LeafInLesion', 'LeafNotOnLeaf', 'BackgroundPoints', 'BackgroundOnLeaf', ...
        'LeafStrokePixels', 'LeafStrokeInLesion', 'LeafStrokeOffLeaf', 'BackgroundStrokePixels', ...
        'BackgroundStrokeOnLeaf'});
end
