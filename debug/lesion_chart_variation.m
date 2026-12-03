%LESION_CHART_VARIATION  How much do the colour chart's patches vary between scans?
%
% Every scan carries the same colour card (grey/white balance card: a 5 x 7
% grid of colour patches and a grey row of 10/25/50/75%) next to the
% leaves. This script finds the card in every reference scan, measures the
% mean colour of each patch (the central half, to keep clear of the
% edges) and reports:
%   - per patch, the spread across scans (RGB and CIEDE2000 from the
%     per-patch median over all scans);
%   - per scan, the median and largest colour difference from that
%     median, the grey row (exposure and white balance) and the noise
%     within a patch, for scale;
%   - what a correction fitted to the card would leave: a gain and offset
%     per channel from the grey row, and an affine 3 x 4 colour matrix
%     from all patches, each scored leave-one-patch-out so the residual
%     is honest;
%   - the resolution in each file and the patch pitch in mm it implies
%     (a check of the scale; the card's pitch is the same in every scan).
% If the differences are small next to the within-patch noise (a
% CIEDE2000 of 1-2 is about the smallest visible difference), a colour
% correction step will not help; if they are larger and the affine fit
% removes them, it is worth adding to the pipeline.
%
% The card is assumed upright and to the right of the leaves, as in all
% the reference scans. The fifth column is clipped by the scan edge in
% most scans; a patch is used only when it is whole.
%
% Run under matlab -batch after openProject, or section by section.
% Results: debug/harness_logs/chart_<time>.csv (one row per patch per
% scan), chart_<time>_scans.csv (one row per scan) and chart_<time>.png
% (the patches found, for checking).

proj = currentProject;
root = char(proj.RootFolder);

%% 1. Settings
imageDir = fullfile(root, 'tests', 'reference', 'images');
shrink = 8;             % detection on the scan shrunk by this factor
inner = 0.5;            % measure the central fraction of each patch (per side)

%% 2. Find and measure the patches in every scan
files = dir(fullfile(imageDir, '**', '*.tif*'));
patches = table();
scans = table();
checks = {};
for k = 1:numel(files)
    file = fullfile(files(k).folder, files(k).name);
    [~, name] = fileparts(file);
    [~, rep] = fileparts(files(k).folder);
    day = str2double(regexp(name, '^(\d+)DPI', 'tokens', 'once'));
    info = imfinfo(file);
    dpi = info(1).XResolution;
    if isfield(info, 'ResolutionUnit') && strcmpi(info(1).ResolutionUnit, 'Centimeter')
        dpi = dpi * 2.54;
    end
    I = imread(file);
    I = I(:, :, 1:3);
    [found, small] = findPatches(I, shrink);
    fprintf('%s/%s: %d patches\n', rep, name, height(found));
    for j = 1:height(found)
        b = found.Box(j, :) * shrink;                    % [x y w h] full scale
        c = b(1:2) + b(3:4) / 2;
        h = b(3:4) * inner / 2;
        rows = max(1, round(c(2) - h(2))):min(size(I, 1), round(c(2) + h(2)));
        cols = max(1, round(c(1) - h(1))):min(size(I, 2), round(c(1) + h(1)));
        P = double(I(rows, cols, :));
        m = squeeze(mean(P, [1 2]))';
        s = squeeze(std(reshape(P, [], 3)));
        L = rgb2lab(m / 255);
        patches = [patches; table(string(rep), day, string(name), found.PatchRow(j), found.PatchCol(j), ...
            found.Name(j), m(1), m(2), m(3), s(1), s(2), s(3), L(1), L(2), L(3), c(1), c(2), ...
            'VariableNames', {'Rep', 'Day', 'Scan', 'PatchRow', 'PatchCol', 'Patch', 'R', 'G', 'B', ...
            'SdR', 'SdG', 'SdB', 'L', 'a', 'b', 'X', 'Y'})]; %#ok<AGROW>
    end
    % patch pitch: median distance between neighbours in a row or column, mm
    pitch = gridPitch(found) * shrink;
    scans = [scans; table(string(rep), day, string(name), height(found), dpi, pitch, ...
        pitch / dpi * 25.4, 'VariableNames', {'Rep', 'Day', 'Scan', 'Patches', 'Dpi', ...
        'PitchPx', 'Pitch_mm'})]; %#ok<AGROW>
    checks{end+1} = drawCheck(small, found, sprintf('%s %s', rep, name)); %#ok<SAGROW>
    clear I
end

%% 3. Spread across scans, per patch
names = unique(patches.Patch, 'stable');
ref = table();
for n = names'
    q = patches(patches.Patch == n, :);
    ref = [ref; table(n, height(q), median(q.R), median(q.G), median(q.B), ...
        median(q.L), median(q.a), median(q.b), std(q.R), std(q.G), std(q.B), ...
        mean([q.SdR q.SdG q.SdB], 'all'), 'VariableNames', {'Patch', 'Scans', 'R', 'G', 'B', ...
        'L', 'a', 'b', 'SpreadR', 'SpreadG', 'SpreadB', 'Noise'})]; %#ok<AGROW>
end
[~, at] = ismember(patches.Patch, ref.Patch);
patches.dE = de2000([patches.L patches.a patches.b], [ref.L(at) ref.a(at) ref.b(at)]);
fprintf('\nSpread across scans, per patch (RGB 0-255: SD across scans; noise = SD within a patch):\n');
disp(ref(:, {'Patch', 'Scans', 'R', 'G', 'B', 'SpreadR', 'SpreadG', 'SpreadB', 'Noise'}));

%% 4. Per scan: difference from the median card, grey row, corrections
n = height(scans);
[scans.MedianDE, scans.MaxDE, scans.GreenDE, scans.Noise, scans.GainOffsetDE, scans.AffineDE] = deal(nan(n, 1));
[scans.G10, scans.G25, scans.G50, scans.G75] = deal(nan(n, 3));
for k = 1:height(scans)
    q = patches(patches.Scan == scans.Scan(k) & patches.Rep == scans.Rep(k), :);
    [~, at] = ismember(q.Patch, ref.Patch);
    target = [ref.R(at) ref.G(at) ref.B(at)];
    rgb = [q.R q.G q.B];
    scans.MedianDE(k) = median(q.dE);
    scans.MaxDE(k) = max(q.dE);
    scans.GreenDE(k) = median(q.dE(q.PatchRow == 4));           % the green row
    scans.Noise(k) = mean([q.SdR q.SdG q.SdB], 'all');
    for g = ["G10" "G25" "G50" "G75"]
        v = rgb(q.Patch == g, :);
        if isempty(v), v = nan(1, 3); end
        scans.(g)(k, :) = round(v);
    end
    grey = startsWith(q.Patch, "G");
    scans.GainOffsetDE(k) = median(looResidual(rgb, target, grey, 'gain'));
    scans.AffineDE(k) = median(looResidual(rgb, target, true(height(q), 1), 'affine'));
end
fprintf('Per scan (CIEDE2000 from the median card; after = leave-one-patch-out residual):\n');
disp(scans);
fprintf('Median over scans: dE %.2f before, %.2f after gain/offset (grey row), %.2f after affine (all patches)\n', ...
    median(scans.MedianDE), median(scans.GainOffsetDE), median(scans.AffineDE));
fprintf('Green row: median dE %.2f; within-patch noise %.1f (RGB SD)\n', median(scans.GreenDE), ...
    median(scans.Noise));
fprintf('Pitch: %.2f-%.2f mm (dpi %s)\n', min(scans.Pitch_mm), max(scans.Pitch_mm), ...
    mat2str(unique(scans.Dpi)'));

%% 5. Save
out = fullfile(root, 'debug', 'harness_logs', ['chart_' char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'))]);
writetable(patches, [out '.csv']);
writetable(scans, [out '_scans.csv']);
imwrite(imtile(checks, 'GridSize', [NaN 5], 'BorderSize', 4, 'BackgroundColor', 'w'), [out '.png']);
fprintf('Wrote %s.csv, %s_scans.csv and %s.png\n', out, out, out);

% ======================================================================
function [T, small] = findPatches(I, shrink)
% the whole, square patches on the black card, labelled by grid position
    small = imresize(I, 1 / shrink, 'box');
    mx = max(small, [], 3);
    dark = imopen(mx < 60, strel('square', 5));
    cc = bwconncomp(dark);
    [~, big] = max(cellfun(@numel, cc.PixelIdxList));
    card = false(size(dark));
    card(cc.PixelIdxList{big}) = true;
    st = regionprops(card, 'BoundingBox');
    bb = st.BoundingBox;
    level = median(double(mx(card)));
    box = false(size(dark));
    box(ceil(bb(2)):floor(bb(2) + bb(4)), ceil(bb(1)):floor(bb(1) + bb(3))) = true;
    bright = imclearborder(box & double(mx) > level + 25);
    bright = imopen(bright, strel('square', 3));
    st = regionprops(bright, 'BoundingBox', 'Area', 'Extent');
    bbs = reshape([st.BoundingBox], 4, [])';
    if isempty(bbs), bbs = zeros(0, 4); end
    side = 15 / 25.4 * 800 / shrink * 0.9;     % about 14 mm at 800 dpi
    ok = [st.Extent]' > 0.85 & abs(bbs(:, 3) ./ bbs(:, 4) - 1) < 0.2 ...
        & bbs(:, 3) > 0.7 * side & bbs(:, 3) < 1.3 * side;
    bbs = bbs(ok, :);
    c = bbs(:, 1:2) + bbs(:, 3:4) / 2;
    col = gridIndex(c(:, 1), median(bbs(:, 3)));
    row = gridIndex(c(:, 2), median(bbs(:, 4)));
    name = compose("C%d%d", row, col);
    grey = row == 8;
    pc = [10 25 50 75 100];
    name(grey) = compose("G%d", pc(col(grey)));
    T = table(bbs, row, col, name, 'VariableNames', {'Box', 'PatchRow', 'PatchCol', 'Name'});
    T = sortrows(T, {'PatchRow', 'PatchCol'});
    if max(row) ~= 8 || numel(unique(col)) < 4
        warning('lesionChart:grid', 'unexpected grid: %d rows, %d columns', max(row), numel(unique(col)));
    end
end

function idx = gridIndex(v, w)
% 1-based grid index of positions v (patch width w): cluster, then round
% by the pitch between cluster centres
    [s, o] = sort(v);
    g = cumsum([1; diff(s) > w / 2]);
    centres = accumarray(g, s, [], @mean);
    pitch = median(diff(centres));
    idx = zeros(size(v));
    idx(o) = round((s - centres(1)) / pitch) + 1;
end

function p = gridPitch(T)
% median centre-to-centre distance between grid neighbours (small scale)
    c = T.Box(:, 1:2) + T.Box(:, 3:4) / 2;
    d = [];
    for j = 1:height(T)
        n = find((T.PatchRow == T.PatchRow(j) & T.PatchCol == T.PatchCol(j) + 1) | (T.PatchCol == T.PatchCol(j) & T.PatchRow == T.PatchRow(j) + 1));
        d = [d; vecnorm(c(n, :) - c(j, :), 2, 2)]; %#ok<AGROW>
    end
    p = median(d);
end

function e = looResidual(rgb, target, use, model)
% CIEDE2000 between each patch corrected by a fit to the other patches
% (use: the patches the fit may use) and its median colour
    n = size(rgb, 1);
    e = nan(n, 1);
    for j = 1:n
        fit = use;
        fit(j) = false;
        if strcmp(model, 'gain')
            out = zeros(1, 3);
            for ch = 1:3
                pf = polyfit(rgb(fit, ch), target(fit, ch), 1);
                out(ch) = polyval(pf, rgb(j, ch));
            end
        else
            A = [rgb(fit, :) ones(nnz(fit), 1)];
            M = A \ target(fit, :);
            out = [rgb(j, :) 1] * M;
        end
        e(j) = de2000(rgb2lab(min(max(out, 0), 255) / 255), rgb2lab(target(j, :) / 255));
    end
end

function e = de2000(lab1, lab2)
% CIEDE2000 between rows of two N x 3 Lab arrays
    e = imcolordiff(reshape(lab1, [], 1, 3), reshape(lab2, [], 1, 3), ...
        'Standard', 'CIEDE2000', 'isInputLab', true);
    e = e(:);
end

function J = drawCheck(small, T, label)
% the card with the patches found and their names
    bb = T.Box;
    pad = 20;
    x0 = max(1, floor(min(bb(:, 1))) - pad);
    y0 = max(1, floor(min(bb(:, 2))) - pad);
    x1 = min(size(small, 2), ceil(max(bb(:, 1) + bb(:, 3))) + pad);
    y1 = min(size(small, 1), ceil(max(bb(:, 2) + bb(:, 4))) + pad);
    J = small(y0:y1, x0:x1, :);
    b = bb - [x0 - 1, y0 - 1, 0, 0];
    J = insertShape(J, 'rectangle', b, 'Color', 'yellow', 'LineWidth', 2);
    J = insertText(J, b(:, 1:2), cellstr(T.Name), 'FontSize', 9, 'BoxOpacity', 0.5);
    J = insertText(J, [1 1], label, 'FontSize', 10, 'BoxOpacity', 0.7);
end
