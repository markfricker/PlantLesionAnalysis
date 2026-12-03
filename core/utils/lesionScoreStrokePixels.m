function [xyCrop, type, stroke] = lesionScoreStrokePixels(scores, p, cropSize)
%LESIONSCORESTROKEPIXELS  The crop pixels covered by painted strokes.
%   [xyCrop, type, stroke] = lesionScoreStrokePixels(scores, p, cropSize)
%     scores    hand scores (lesionScoresLoad) with a strokes table
%     p         parameters (crop and sub-sampling, as lesionScanToCrop)
%     cropSize  [rows cols] of the crop
%   xyCrop  N x 2 pixel centres [x y] of the crop within Width/2 of a
%           stroke's centre line (clipped to the crop)
%   type    N x 1 string, 'leaf' or 'background'
%   stroke  N x 1 row of scores.strokes each pixel came from
%   A pixel painted by two strokes of the same type is listed once; one
%   painted as both leaf and background is listed for each type.
%   These are labelled pixels: for checking the analysis
%   (lesionScoreEvaluate) and as training data.

    xyCrop = zeros(0, 2);
    type = strings(0, 1);
    stroke = zeros(0, 1);
    if ~isfield(scores, 'strokes') || isempty(scores.strokes)
        return
    end
    S = scores.strokes;
    c = p.process.main.crop;
    step = 1;
    if c.subsampleUse
        step = (c.subsampleKernel + 1) / 2;
    end
    nr = cropSize(1);
    nc = cropSize(2);
    idx = cell(height(S), 1);
    for k = 1:height(S)
        v = lesionScanToCrop(S.Points{k}, p);
        r = max(0.5, S.Width(k) / step / 2);               % radius, crop pixels
        % the centre line, sampled every half pixel
        pts = v(1, :);
        for j = 2:size(v, 1)
            n = max(1, ceil(2 * norm(v(j, :) - v(j - 1, :))));
            t = (1:n)' / n;
            pts = [pts; v(j - 1, :) + t .* (v(j, :) - v(j - 1, :))]; %#ok<AGROW>
        end
        % every pixel within r of a sample, in the stroke's bounding box
        lo = max([1 1], floor(min(pts, [], 1) - r));
        hi = min([nc nr], ceil(max(pts, [], 1) + r));
        if any(hi < lo), idx{k} = zeros(0, 1); continue, end
        % the line's pixels, then all pixels within r of them (bwdist)
        box = hi - lo + 1;
        q = round(pts) - lo + 1;
        q = q(all(q >= 1 & q <= box, 2), :);
        line = false(box(2), box(1));
        line(sub2ind(size(line), q(:, 2), q(:, 1))) = true;
        if ~any(line(:)), idx{k} = zeros(0, 1); continue, end
        [yy, xx] = find(bwdist(line) <= r);
        idx{k} = sub2ind([nr nc], yy + lo(2) - 1, xx + lo(1) - 1);
    end
    for t = ["leaf" "background"]
        ks = find(strcmp(S.Type, t));
        if isempty(ks), continue, end
        ids = cell2mat(idx(ks));
        from = repelem(ks, cellfun(@numel, idx(ks)));
        from = from(:);                                  % a row when ks is scalar
        [u, first] = unique(ids, 'stable');
        [yy, xx] = ind2sub([nr nc], u);
        xyCrop = [xyCrop; xx yy]; %#ok<AGROW>
        type = [type; repmat(t, numel(u), 1)]; %#ok<AGROW>
        stroke = [stroke; from(first)]; %#ok<AGROW>
    end
end
