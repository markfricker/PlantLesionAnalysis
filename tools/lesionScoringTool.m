function tool = lesionScoringTool(scanFile, varargin)
%LESIONSCORINGTOOL  Mark lesions by hand on a scan, as ground truth for Phase 4.
%   lesionScoringTool            asks for a scan
%   lesionScoringTool(scanFile)  opens that scan
%   lesionScoringTool(..., 'Profile', file)  parameter profile used with the
%       scan's own <name>_parameters.mat to find its crop (default
%       configs/scan800dpi.mat when it exists)
%
%   How to score:
%     1. 'Add region' and draw a rectangle round part of a leaf (or
%        several leaves). Score a region COMPLETELY: every lesion in it
%        must be marked, because anything the analysis finds there without
%        a mark counts as a false positive. A strip a few cm long across
%        2-3 leaves is a good unit; pick regions from different leaves,
%        healthy and diseased.
%     2. With 'Click' set to 'lesion', click the centre of each lesion in
%        the region. Right-click (or 'Click' = 'uncertain') marks one you
%        are not sure of: it counts neither as found nor as missed.
%        'Click' = 'delete' removes the mark nearest the click.
%     3. Optionally 'Outline' a few lesions (draw round the lesion; the
%        outline belongs to the mark inside it) to check lesion areas.
%     4. 'Save' writes <scan name>_scores.mat beside the scan (scan pixel
%        coordinates, so it stays valid if the crop changes). Saved scores
%        are reopened with the scan.
%   Use the axes toolbar to zoom and pan (clicks do not mark while zoom
%   or pan is on); 'Go to region' zooms to the selected region.
%
%   The tool deliberately does not show the analysis' own lesions, so the
%   scores are independent of it. Compare with lesionScoreEvaluate
%   (debug/lesion_score_evaluation runs it on every scored scan).
%
%   tool = lesionScoringTool(...) returns a struct of functions for
%   scripting and tests: tool.addRegion([x y w h]), tool.mark([x y], type),
%   tool.outline(vertices), tool.save(), tool.scores(), tool.close(); all
%   positions in crop pixels as shown in the window.

    o = inputParser;
    root = fileparts(fileparts(mfilename('fullpath')));
    defProfile = fullfile(root, 'configs', 'scan800dpi.mat');
    if ~isfile(defProfile), defProfile = ''; end
    o.addParameter('Profile', defProfile);
    o.parse(varargin{:});
    profile = o.Results.Profile;

    if nargin < 1 || isempty(scanFile)
        [n, d] = uigetfile({'*.tif;*.tiff;*.png;*.jpg', 'Scans'}, 'Scan to score');
        if ~ischar(n), tool = []; return, end
        scanFile = fullfile(d, n);
    end
    scanFile = char(scanFile);
    [folder, name] = fileparts(scanFile);
    own = fullfile(folder, [name '_parameters.mat']);
    if ~isfile(own), own = ''; end
    p = lesionParameters(profile, own);
    r = lesionPipelineRun(scanFile, p, 'Until', 'crop');
    crop = r.crop;
    clear r

    S = lesionScoresLoad(scanFile);
    undo = {};

    % ---- window ------------------------------------------------------------------
    fig = uifigure('Name', ['Lesion scoring - ' name], 'Position', [80 60 1400 900]);
    g = uigridlayout(fig, [2 2], 'ColumnWidth', {260, '1x'}, 'RowHeight', {'1x', 22});
    side = uigridlayout(g, [16 2], 'RowHeight', repmat({26}, 1, 16), 'ColumnWidth', {'1x', '1x'});
    side.Layout.Row = 1;
    side.Layout.Column = 1;
    ax = uiaxes(g);
    ax.Layout.Row = 1;
    ax.Layout.Column = 2;
    status = uilabel(g, 'Text', '');
    status.Layout.Row = 2;
    status.Layout.Column = [1 2];

    uilabel(side, 'Text', 'Scorer');
    scorer = uieditfield(side, 'Value', S.scorer);
    regionsLabel = uilabel(side, 'Text', 'Regions (scored completely)', 'FontWeight', 'bold');
    regionsLabel.Layout.Column = [1 2];
    regionList = uilistbox(side, 'Items', {});
    regionList.Layout.Row = [4 8];
    regionList.Layout.Column = [1 2];
    uibutton(side, 'Text', 'Add region', 'ButtonPushedFcn', @(~, ~) addRegion([]));
    uibutton(side, 'Text', 'Delete region', 'ButtonPushedFcn', @(~, ~) deleteRegion());
    uibutton(side, 'Text', 'Go to region', 'ButtonPushedFcn', @(~, ~) goToRegion());
    uibutton(side, 'Text', 'Whole crop', 'ButtonPushedFcn', @(~, ~) fit());
    uilabel(side, 'Text', 'Click', 'FontWeight', 'bold');
    clickMode = uidropdown(side, 'Items', {'lesion', 'uncertain', 'delete'});
    uibutton(side, 'Text', 'Outline', 'ButtonPushedFcn', @(~, ~) outline([]));
    uibutton(side, 'Text', 'Undo', 'ButtonPushedFcn', @(~, ~) undoLast());
    uibutton(side, 'Text', 'Save', 'ButtonPushedFcn', @(~, ~) saveScores(), 'FontWeight', 'bold');
    uibutton(side, 'Text', 'Close', 'ButtonPushedFcn', @(~, ~) closeTool());
    counts = uilabel(side, 'Text', '', 'WordWrap', 'on');
    counts.Layout.Row = [15 16];
    counts.Layout.Column = [1 2];

    him = imshow(crop, 'Parent', ax);
    him.ButtonDownFcn = @clicked;
    disableDefaultInteractivity(ax);
    ax.Toolbar.Visible = 'on';
    fig.CloseRequestFcn = @(~, ~) closeTool();
    redraw();
    say('Add a region, then click every lesion in it. Right-click = uncertain.');

    tool = struct('addRegion', @addRegion, 'mark', @markAt, 'outline', @outline, ...
        'save', @saveScores, 'scores', @() current(), 'close', @closeTool, 'figure', fig);

    % ---- actions ---------------------------------------------------------------------
    function addRegion(pos)
        if isempty(pos)
            say('Draw the region (Esc cancels)');
            roi = drawrectangle(ax, 'Color', 'y');
            if ~isvalid(roi) || isempty(roi.Position), say('Cancelled'); return, end
            pos = roi.Position;
            delete(roi);
        end
        push();
        a = lesionScanToCrop([pos(1) pos(2)], p, true);
        b = lesionScanToCrop([pos(1) + pos(3), pos(2) + pos(4)], p, true);
        S.regions(end+1, :) = [a, b - a];
        regionList.Value = {};
        redraw();
        say(sprintf('Region %d added: mark every lesion in it', size(S.regions, 1)));
    end

    function deleteRegion()
        k = selectedRegion();
        if isempty(k), return, end
        n = nnz(S.lesions.Region == k);
        if n > 0
            sel = uiconfirm(fig, sprintf('Region %d has %d marks. Delete it and its marks?', k, n), ...
                'Delete region', 'Options', {'Delete', 'Cancel'}, 'DefaultOption', 2);
            if ~strcmp(sel, 'Delete'), return, end
        end
        push();
        S.lesions(S.lesions.Region == k, :) = [];
        S.regions(k, :) = [];
        S.lesions.Region(S.lesions.Region > k) = S.lesions.Region(S.lesions.Region > k) - 1;
        redraw();
    end

    function goToRegion()
        k = selectedRegion();
        if isempty(k), return, end
        g2 = S.regions(k, :);
        a = lesionScanToCrop(g2(1:2), p);
        b = lesionScanToCrop(g2(1:2) + g2(3:4), p);
        pad = 20;
        ax.XLim = [a(1) - pad, b(1) + pad];
        ax.YLim = [a(2) - pad, b(2) + pad];
    end

    function fit()
        ax.XLim = [0.5 size(crop, 2) + 0.5];
        ax.YLim = [0.5 size(crop, 1) + 0.5];
    end

    function clicked(~, ev)
        xy = ev.IntersectionPoint(1:2);
        type = clickMode.Value;
        if strcmp(fig.SelectionType, 'alt') && ~strcmp(type, 'delete')
            type = 'uncertain';
        end
        markAt(xy, type);
    end

    function markAt(xy, type)
        if nargin < 2, type = 'lesion'; end
        xyScan = lesionScanToCrop(xy, p, true);
        if strcmp(type, 'delete')
            if isempty(S.lesions), return, end
            d = hypot(S.lesions.X - xyScan(1), S.lesions.Y - xyScan(2));
            [dm, k] = min(d);
            if dm > 30, say('No mark near the click'); return, end
            push();
            S.lesions(k, :) = [];
            redraw();
            return
        end
        k = regionOf(xyScan);
        if k == 0
            say('Marks must be inside a region: add a region first');
            return
        end
        push();
        S.lesions(end+1, :) = {xyScan(1), xyScan(2), k, type, {[]}};
        redraw();
    end

    function outline(vertices)
        if isempty(vertices)
            say('Draw round the lesion (Esc cancels)');
            roi = drawfreehand(ax, 'Color', 'c');
            if ~isvalid(roi) || isempty(roi.Position), say('Cancelled'); return, end
            vertices = roi.Position;
            delete(roi);
        end
        vScan = lesionScanToCrop(vertices, p, true);
        inside = inpolygon(S.lesions.X, S.lesions.Y, vScan(:, 1), vScan(:, 2));
        push();
        if any(inside)
            c = mean(vScan, 1);
            idx = find(inside);
            [~, j] = min(hypot(S.lesions.X(idx) - c(1), S.lesions.Y(idx) - c(2)));
            S.lesions.Outline{idx(j)} = vScan;
        else
            % no mark inside: the outline makes one at its centre
            c = mean(vScan, 1);
            k = regionOf(c);
            if k == 0
                undo(end) = [];
                say('The outline must be inside a region');
                return
            end
            S.lesions(end+1, :) = {c(1), c(2), k, 'lesion', {vScan}};
        end
        redraw();
    end

    function undoLast()
        if isempty(undo), say('Nothing to undo'); return, end
        S = undo{end};
        undo(end) = [];
        redraw();
    end

    function saveScores()
        S.scorer = scorer.Value;
        f = lesionScoresSave(scanFile, S);
        say(['Saved ' f]);
    end

    function s = current()
        s = S;
        s.scorer = scorer.Value;
    end

    function closeTool()
        if isvalid(fig)
            delete(fig);
        end
    end

    % ---- helpers ----------------------------------------------------------------------
    function push()
        undo{end+1} = S;
        if numel(undo) > 50, undo(1) = []; end
    end

    function k = selectedRegion()
        k = find(strcmp(regionList.Items, regionList.Value), 1);
        if isempty(k), say('Select a region in the list'); end
    end

    function k = regionOf(xyScan)
        k = 0;
        for j = size(S.regions, 1):-1:1
            g2 = S.regions(j, :);
            if xyScan(1) >= g2(1) && xyScan(1) <= g2(1) + g2(3) && xyScan(2) >= g2(2) && xyScan(2) <= g2(2) + g2(4)
                k = j;
                return
            end
        end
    end

    function redraw()
        delete(findobj(ax, 'Tag', 'score'));
        hold(ax, 'on');
        items = cell(1, size(S.regions, 1));
        for k = 1:size(S.regions, 1)
            g2 = S.regions(k, :);
            a = lesionScanToCrop(g2(1:2), p);
            b = lesionScanToCrop(g2(1:2) + g2(3:4), p);
            plot(ax, [a(1) b(1) b(1) a(1) a(1)], [a(2) a(2) b(2) b(2) a(2)], 'y-', 'LineWidth', 1.5, ...
                'Tag', 'score', 'HitTest', 'off');
            text(ax, a(1) + 5, a(2) + 15, sprintf('%d', k), 'Color', 'y', 'FontWeight', 'bold', ...
                'Tag', 'score', 'HitTest', 'off');
            items{k} = sprintf('Region %d: %d lesions, %d uncertain', k, ...
                nnz(S.lesions.Region == k & strcmp(S.lesions.Type, 'lesion')), ...
                nnz(S.lesions.Region == k & strcmp(S.lesions.Type, 'uncertain')));
        end
        regionList.Items = items;
        if ~isempty(S.lesions)
            xy = lesionScanToCrop([S.lesions.X S.lesions.Y], p);
            sure = strcmp(S.lesions.Type, 'lesion');
            plot(ax, xy(sure, 1), xy(sure, 2), 'g+', 'MarkerSize', 10, 'LineWidth', 1.5, ...
                'Tag', 'score', 'HitTest', 'off');
            plot(ax, xy(~sure, 1), xy(~sure, 2), 'o', 'Color', [1 0.6 0], 'MarkerSize', 9, ...
                'LineWidth', 1.5, 'Tag', 'score', 'HitTest', 'off');
            for k = find(~cellfun(@isempty, S.lesions.Outline))'
                v = lesionScanToCrop(S.lesions.Outline{k}, p);
                plot(ax, v([1:end 1], 1), v([1:end 1], 2), 'c-', 'Tag', 'score', 'HitTest', 'off');
            end
        end
        hold(ax, 'off');
        counts.Text = sprintf('%d regions, %d lesions, %d uncertain, %d outlined', size(S.regions, 1), ...
            nnz(strcmp(S.lesions.Type, 'lesion')), nnz(strcmp(S.lesions.Type, 'uncertain')), ...
            nnz(~cellfun(@isempty, S.lesions.Outline)));
    end

    function say(msg)
        status.Text = msg;
        drawnow limitrate
    end
end
