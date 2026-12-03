%LESION_MERGED_ANALYSIS  Why are hand-marked lesions merged into one detection?
%
% For one hand-scored scan, finds every detection paired with two or more
% marked lesions (lesionScoreEvaluate's 'merged' misses) and measures, for
% each such group:
%   - whether the marks lie in the same watershed basin of the filter
%     response (one response peak for several lesions: the filter is too
%     coarse to separate them) or in different basins whose kept pixels
%     touch across the watershed line (the 8-connected mask joins them);
%   - the distance between neighbouring marks, the filter scale chosen
%     at each mark, and the dip in response and in darkness (1 - V)
%     along the line between them, relative to the lower of the two ends
%     (0 = no dip; 1 = falls to zero / to the leaf's brightness).
% Writes a table and a montage of the groups (aligned crop with marks and
% detection outline, and the filter response) to debug/harness_logs.
%
% Run under matlab -batch after openProject, or section by section.

proj = currentProject;
root = char(proj.RootFolder);

%% 1. Settings
scan = fullfile(root, 'tests', 'reference', 'images', 'Rep 1', '3DPI-Guy11-2026-08-29-001.tiff');
profile = fullfile(root, 'configs', 'scan800dpi_jpeg.mat');
tolerance = 5;

%% 2. Run and evaluate
[folder, name] = fileparts(scan);
own = fullfile(folder, [name '_parameters.mat']);
if ~isfile(own), own = ''; end
p = lesionParameters(profile, own);
r = lesionPipelineRun(scan, p);
S = lesionScoresLoad(scan);
[sm, pts] = lesionScoreEvaluate(r, p, S, 'Tolerance', tolerance);
fprintf('%s: TP %d, FP %d, FN %d (merged %d)\n', name, sm.TP, sm.FP, sm.FN, sm.FNMerged);

lab = labelmatrix(bwconncomp(r.lesionMask));
basin = basins(r.lesionResponse, p.lesion.detection.threshold);
[nr, nc] = size(lab);
dark = 1 - r.hsvDeveined(:, :, 3);
mm = r.mmPerPixel;

%% 3. Group the marks by the detection they fall on
isMark = ismember(pts.Type, ["lesion" "uncertain"]);
det = zeros(height(pts), 1);
for i = find(isMark)'
    det(i) = nearestDetection(lab, [pts.AlignedX(i) pts.AlignedY(i)], tolerance);
end
dets = unique(det(det > 0 & pts.Cause == "merged"));
rows = table();
groups = {};
for d = dets'
    m = find(det == d & isMark);
    xy = [pts.AlignedX(m) pts.AlignedY(m)];
    px = find(lab == d);
    nBasins = numel(unique(basin(px(basin(px) > 0))));
    b = arrayfun(@(k) basinAt(basin, lab, d, xy(k, :)), 1:numel(m))';
    % neighbouring marks: order along the leaf (y), measure each gap
    [~, o] = sort(xy(:, 2));
    for k = 1:numel(o) - 1
        a = xy(o(k), :);
        c = xy(o(k + 1), :);
        [respDip, darkDip] = dips(r.lesionResponse, dark, a, c);
        rows = [rows; table(d, numel(m), nnz(lab == d), nnz(lab == d) * mm^2, nBasins, ...
            b(o(k)) ~= b(o(k + 1)), norm(c - a), norm(c - a) * mm, ...
            r.lesionScale(round(a(2)), round(a(1))), r.lesionScale(round(c(2)), round(c(1))), ...
            respDip, darkDip, ...
            'VariableNames', {'Detection', 'Marks', 'AreaPx', 'Area_mm2', 'Basins', ...
            'DifferentBasins', 'GapPx', 'Gap_mm', 'ScaleA', 'ScaleB', 'ResponseDip', 'DarknessDip'})]; %#ok<AGROW>
    end
    groups{end+1} = struct('d', d, 'xy', xy); %#ok<SAGROW>
end
disp(rows);
fprintf('%d merged detections, %d gaps: %d in different basins (touching), %d in one basin\n', ...
    numel(dets), height(rows), nnz(rows.DifferentBasins), nnz(~rows.DifferentBasins));
fprintf('gap: median %.1f px (%.2f mm), range %.1f-%.1f px\n', median(rows.GapPx), ...
    median(rows.Gap_mm), min(rows.GapPx), max(rows.GapPx));
fprintf('scale (radius) at the marks: %s\n', mat2str(unique([rows.ScaleA; rows.ScaleB])'));
fprintf('response dip: median %.2f; darkness dip: median %.2f\n', median(rows.ResponseDip), ...
    median(rows.DarknessDip));
out = fullfile(root, 'debug', 'harness_logs', ['merged_' name]);
writetable(rows, [out '.csv']);

%% 4. Montage: aligned crop (marks, detection outline) and response
tiles = {};
for g = 1:numel(groups)
    G = groups{g};
    [yy, xx] = find(lab == G.d);
    pad = 25;
    x0 = max(1, min(xx) - pad); x1 = min(nc, max(xx) + pad);
    y0 = max(1, min(yy) - pad); y1 = min(nr, max(yy) + pad);
    rgb = im2double(r.cropAligned(y0:y1, x0:x1, :));
    rgb = min(1, rgb .^ 0.5);                                   % brightened, as Brighten 1
    edge = bwperim(lab(y0:y1, x0:x1) == G.d);
    other = bwperim(lab(y0:y1, x0:x1) > 0 & lab(y0:y1, x0:x1) ~= G.d);
    rgb = imoverlay(imoverlay(rgb, edge, [1 1 0]), other, [0 0.6 1]);
    rsp = r.lesionResponse(y0:y1, x0:x1);
    rsp = repmat(rsp ./ max(eps, max(rsp(:))), 1, 1, 3);
    rsp = imoverlay(rsp, basin(y0:y1, x0:x1) == 0 & lab(y0:y1, x0:x1) == G.d, [1 0 0]);
    tile = [rgb, ones(size(rgb, 1), 4, 3), rsp];
    for k = 1:size(G.xy, 1)
        c = round(G.xy(k, :) - [x0 y0] + 1);
        for off = [0 size(rgb, 2) + 4]
            tile = insertMarker(tile, c + [off 0], 'plus', 'Color', 'green', 'Size', 4);
        end
    end
    tile = insertText(tile, [1 1], sprintf('%d', g), 'FontSize', 10, 'BoxOpacity', 0.6);
    tiles{end+1} = imresize(tile, 3, 'nearest'); %#ok<SAGROW>
end
montage(tiles, 'BackgroundColor', 'white', 'BorderSize', 6);
imwrite(getframe(gca).cdata, [out '.png']);
fprintf('Wrote %s.csv and %s.png\n', out, out);

% ======================================================================
function L = basins(resp, t)
% the watershed basins lesionDetectRun uses, labelled over the whole image
% (0 = no response or a watershed line)
    resp(resp < t.correlation) = 0;
    [nr, nc] = size(resp);
    L = zeros(nr, nc);
    CC = bwconncomp(resp > 0, 8);
    next = 0;
    for k = 1:CC.NumObjects
        idx = CC.PixelIdxList{k};
        [rows, cols] = ind2sub([nr nc], idx);
        r0 = max(1, min(rows) - 1);
        c0 = max(1, min(cols) - 1);
        sz = [min(nr, max(rows) + 1) - r0 + 1, min(nc, max(cols) + 1) - c0 + 1];
        box = zeros(sz, 'like', resp);
        box(sub2ind(sz, rows - r0 + 1, cols - c0 + 1)) = resp(idx);
        W = watershed(imcomplement(box));
        [a, b] = find(W > 0 & box > 0);
        L(sub2ind([nr nc], a + r0 - 1, b + c0 - 1)) = double(W(sub2ind(sz, a, b))) + next;
        next = next + double(max(W(:)));
    end
end

function d = nearestDetection(lab, xy, tol)
    [nr, nc] = size(lab);
    [dx, dy] = meshgrid(-ceil(tol):ceil(tol));
    c = round(xy);
    xs = c(1) + dx(:); ys = c(2) + dy(:);
    ok = xs >= 1 & xs <= nc & ys >= 1 & ys <= nr & hypot(xs - xy(1), ys - xy(2)) <= tol;
    xs = xs(ok); ys = ys(ok);
    ids = double(lab(sub2ind([nr nc], ys, xs)));
    dist = hypot(xs - xy(1), ys - xy(2));
    dist(ids == 0) = inf;
    [dm, k] = min(dist);
    d = 0;
    if isfinite(dm), d = ids(k); end
end

function b = basinAt(basin, lab, d, xy)
% the basin of the detection's pixel nearest the mark
    [yy, xx] = find(lab == d & basin > 0);
    [~, k] = min(hypot(xx - xy(1), yy - xy(2)));
    b = basin(yy(k), xx(k));
end

function [respDip, darkDip] = dips(resp, dark, a, c)
% how far the response and the darkness fall along the line a -> c,
% relative to the lower end (0 = no dip, 1 = to zero)
    n = max(2, ceil(2 * norm(c - a)));
    t = linspace(0, 1, n)';
    q = a + t .* (c - a);
    v = interp2(double(resp), q(:, 1), q(:, 2));
    w = interp2(double(dark), q(:, 1), q(:, 2));
    ends = min(v([1 end]));
    respDip = max(0, (ends - min(v)) / max(eps, ends));
    endsW = min(w([1 end]));
    darkDip = max(0, (endsW - min(w)) / max(eps, endsW));
end
