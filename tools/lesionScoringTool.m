function tool = lesionScoringTool(scanFile, varargin)
%LESIONSCORINGTOOL  Mark lesions by hand on a scan, as ground truth for Phase 4.
%   lesionScoringTool            asks for a scan
%   lesionScoringTool(scanFile)  opens that scan
%   lesionScoringTool(..., 'Profile', file)  parameter profile used with the
%       scan's own <name>_parameters.mat to find its crop (default
%       configs/scan800dpi.mat when it exists)
%
%   The window has an overview of the whole crop (left) and a detail view
%   (right). Click the overview to move the detail view there, or onto the
%   region clicked; marks are placed in the detail view.
%
%   How to score:
%     1. Move the detail view to part of a leaf, 'Add region' and draw a
%        rectangle in the detail view. Score a region COMPLETELY: every
%        lesion in it must be marked, because anything the analysis finds
%        there without a mark counts as a false positive. A strip a few cm
%        long across 2-3 leaves is a good unit; pick regions from different
%        leaves, healthy and diseased.
%     2. With 'Click' set to 'lesion', click the centre of each lesion in
%        the region. Right-click (or 'Click' = 'uncertain') marks one you
%        are not sure of: it counts neither as found nor as missed.
%        'healthy leaf' and 'background' mark points that are NOT lesions,
%        anywhere (no region needed): spot checks of false positives and of
%        the leaf segmentation, and labelled points for Phase 4.
%        'delete' removes the mark nearest the click. Keys 1-5 choose the
%        click type; Ctrl+Z undoes.
%     3. Optionally 'Outline' a few lesions (draw round the lesion in the
%        detail view; the outline belongs to the mark inside it) to check
%        lesion areas.
%     4. 'Save' writes <scan name>_scores.mat beside the scan (scan pixel
%        coordinates, so it stays valid if the crop changes). Saved scores
%        are reopened with the scan.
%   Both views zoom and pan with their toolbars (clicks do not mark while
%   zoom or pan is on; drawing a region or an outline turns them off).
%   Selecting a region in the list shows it in the detail view.
%
%   The tool deliberately does not show the analysis' own lesions, so the
%   scores are independent of it. Compare with lesionScoreEvaluate
%   (debug/lesion_score_evaluation runs it on every scored scan).
%
%   tool = lesionScoringTool(...) returns a struct of functions for
%   scripting and tests: tool.addRegion([x y w h]), tool.mark([x y], type),
%   tool.outline(vertices), tool.show(k), tool.save(), tool.scores(),
%   tool.close(); positions in crop pixels as shown in the window; types
%   'lesion', 'uncertain', 'leaf', 'background', 'delete'.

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
    [nr, nc, ~] = size(crop);

    S = lesionScoresLoad(scanFile);
    undo = {};
    types = {'lesion', 'uncertain', 'leaf', 'background', 'delete'};
    typeLabels = {'lesion', 'uncertain', 'healthy leaf', 'background', 'delete'};
    style = struct( ...                                  % marker, colour, size
        'lesion',     {{'+', [0 1 0], 10}}, ...
        'uncertain',  {{'o', [1 0.6 0], 9}}, ...
        'leaf',       {{'x', [1 0 1], 9}}, ...
        'background', {{'s', [0.2 0.5 1], 9}});

    % ---- window ------------------------------------------------------------------
    fig = uifigure('Name', ['Lesion scoring - ' name], 'Position', [60 50 1500 920]);
    g = uigridlayout(fig, [2 3], 'ColumnWidth', {250, '1x', '2x'}, 'RowHeight', {'1x', 22});
    side = uigridlayout(g, [17 2], 'RowHeight', repmat({26}, 1, 17), 'ColumnWidth', {'1x', '1x'});
    side.Layout.Row = 1;
    side.Layout.Column = 1;
    over = uiaxes(g);
    over.Layout.Row = 1;
    over.Layout.Column = 2;
    ax = uiaxes(g);
    ax.Layout.Row = 1;
    ax.Layout.Column = 3;
    status = uilabel(g, 'Text', '');
    status.Layout.Row = 2;
    status.Layout.Column = [1 3];

    uilabel(side, 'Text', 'Scorer');
    scorer = uieditfield(side, 'Value', S.scorer);
    regionsLabel = uilabel(side, 'Text', 'Regions (scored completely)', 'FontWeight', 'bold');
    regionsLabel.Layout.Column = [1 2];
    regionList = uilistbox(side, 'Items', {}, 'ValueChangedFcn', @(~, ~) goToRegion());
    regionList.Layout.Row = [4 8];
    regionList.Layout.Column = [1 2];
    uibutton(side, 'Text', 'Add region', 'ButtonPushedFcn', @(~, ~) addRegion([]));
    uibutton(side, 'Text', 'Delete region', 'ButtonPushedFcn', @(~, ~) deleteRegion());
    uibutton(side, 'Text', 'Show region', 'ButtonPushedFcn', @(~, ~) goToRegion());
    uibutton(side, 'Text', 'Whole crop', 'ButtonPushedFcn', @(~, ~) fit());
    uilabel(side, 'Text', 'Click (keys 1-5)', 'FontWeight', 'bold');
    clickMode = uidropdown(side, 'Items', typeLabels, 'ItemsData', types);
    uibutton(side, 'Text', 'Outline', 'ButtonPushedFcn', @(~, ~) outline([]));
    uibutton(side, 'Text', 'Undo', 'ButtonPushedFcn', @(~, ~) undoLast());
    uibutton(side, 'Text', 'Save', 'ButtonPushedFcn', @(~, ~) saveScores(), 'FontWeight', 'bold');
    uibutton(side, 'Text', 'Close', 'ButtonPushedFcn', @(~, ~) closeTool());
    counts = uilabel(side, 'Text', '', 'WordWrap', 'on', 'VerticalAlignment', 'top');
    counts.Layout.Row = [15 17];
    counts.Layout.Column = [1 2];

    hOver = imshow(crop, 'Parent', over);
    hOver.ButtonDownFcn = @overviewClicked;
    him = imshow(crop, 'Parent', ax);
    him.ButtonDownFcn = @clicked;
    title(over, 'Overview: click to move the detail view', 'FontSize', 10, 'FontWeight', 'normal');
    title(ax, 'Detail: click to mark', 'FontSize', 10, 'FontWeight', 'normal');
    for a = [over ax]
        axis(a, 'off');
        disableDefaultInteractivity(a);
        a.Toolbar.Visible = 'on';
    end
    drawnow                                             % lay the window out before fitting
    lesionAxesFill(over, [0.5 nc + 0.5], [0.5 nr + 0.5]);
    w0 = min([nc, nr, 800]);
    lesionAxesFill(ax, nc / 2 + [-1 1] * w0 / 2, nr / 2 + [-1 1] * w0 / 2);
    setappdata(ax, 'lesionAxesFillAfter', @viewMoved);
    fig.CloseRequestFcn = @(~, ~) closeTool();
    fig.KeyPressFcn = @keyPressed;
    fig.AutoResizeChildren = 'off';                      % the grid still resizes
    fig.SizeChangedFcn = @(~, ~) refitBoth();
    % refit once the window has really been laid out (the first drawnow can
    % still report the axes' default size)
    t = timer('StartDelay', 0.5, 'TimerFcn', @(t, ~) refitOnce(t));
    start(t);
    redraw();
    say('Click the overview to move the detail view. Add region, then click every lesion in it (right-click = uncertain).');

    tool = struct('addRegion', @addRegion, 'mark', @markAt, 'outline', @outline, 'show', @showRegion, ...
        'save', @saveScores, 'scores', @() current(), 'close', @closeTool, 'figure', fig);

    % ---- actions ---------------------------------------------------------------------
    function addRegion(pos)
        if isempty(pos)
            pos = drawShape(@drawrectangle, 'y', 'Draw the region in the detail view (Esc cancels)');
            if isempty(pos), return, end
        end
        push();
        a = lesionScanToCrop([pos(1) pos(2)], p, true);
        b = lesionScanToCrop([pos(1) + pos(3), pos(2) + pos(4)], p, true);
        S.regions(end+1, :) = [a, b - a];
        % healthy leaf / background points already inside now belong to it
        for i = find(S.lesions.Region == 0)'
            S.lesions.Region(i) = regionOf([S.lesions.X(i) S.lesions.Y(i)]);
        end
        redraw();
        regionList.Value = regionList.Items{end};
        say(sprintf('Region %d added: mark every lesion in it', size(S.regions, 1)));
    end

    function deleteRegion()
        k = selectedRegion();
        if isempty(k), return, end
        inK = S.lesions.Region == k & ismember(S.lesions.Type, {'lesion', 'uncertain'});
        n = nnz(inK);
        if n > 0
            sel = uiconfirm(fig, sprintf('Region %d has %d lesion marks. Delete it and those marks?', k, n), ...
                'Delete region', 'Options', {'Delete', 'Cancel'}, 'DefaultOption', 2);
            if ~strcmp(sel, 'Delete'), return, end
        end
        push();
        S.lesions(inK, :) = [];
        S.regions(k, :) = [];
        S.lesions.Region(S.lesions.Region == k) = 0;          % healthy leaf / background points stay
        later = S.lesions.Region > k;
        S.lesions.Region(later) = S.lesions.Region(later) - 1;
        redraw();
    end

    function goToRegion()
        k = selectedRegion();
        if ~isempty(k), showRegion(k); end
    end

    function showRegion(k)
        g2 = S.regions(k, :);
        a = lesionScanToCrop(g2(1:2), p);
        b = lesionScanToCrop(g2(1:2) + g2(3:4), p);
        pad = 0.05 * max(b - a) + 10;
        lesionAxesFill(ax, [a(1) - pad, b(1) + pad], [a(2) - pad, b(2) + pad]);
        if ~strcmp(regionList.Value, regionList.Items{k})
            regionList.Value = regionList.Items{k};
        end
        viewMoved();
    end

    function fit()
        lesionAxesFill(over, [0.5 nc + 0.5], [0.5 nr + 0.5]);
    end

    function overviewClicked(~, ev)
        xy = ev.IntersectionPoint(1:2);
        k = regionOf(lesionScanToCrop(xy, p, true));
        if k > 0
            showRegion(k);
            return
        end
        half = [diff(ax.XLim) diff(ax.YLim)] / 2;
        lesionAxesFill(ax, xy(1) + [-1 1] * half(1), xy(2) + [-1 1] * half(2));
        viewMoved();
    end

    function clicked(~, ev)
        xy = ev.IntersectionPoint(1:2);
        type = clickMode.Value;
        if strcmp(fig.SelectionType, 'alt') && ~strcmp(type, 'delete')
            type = 'uncertain';
        end
        markAt(xy, type);
    end

    function keyPressed(~, ev)
        k = str2double(ev.Character);
        if ~isnan(k) && k >= 1 && k <= numel(types)
            clickMode.Value = types{k};
            say(['Click: ' typeLabels{k}]);
        elseif strcmp(ev.Key, 'z') && any(strcmp(ev.Modifier, 'control'))
            undoLast();
        end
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
        if k == 0 && any(strcmp(type, {'lesion', 'uncertain'}))
            say('Lesion marks must be inside a region: add a region first');
            return
        end
        push();
        S.lesions(end+1, :) = {xyScan(1), xyScan(2), k, type, {[]}};
        redraw();
    end

    function outline(vertices)
        if isempty(vertices)
            vertices = drawShape(@drawfreehand, 'c', 'Draw round the lesion in the detail view (Esc cancels)');
            if isempty(vertices), return, end
        end
        vScan = lesionScanToCrop(vertices, p, true);
        isLesion = ismember(S.lesions.Type, {'lesion', 'uncertain'});
        inside = isLesion & inpolygon(S.lesions.X, S.lesions.Y, vScan(:, 1), vScan(:, 2));
        c = mean(vScan, 1);
        if any(inside)
            push();
            idx = find(inside);
            [~, j] = min(hypot(S.lesions.X(idx) - c(1), S.lesions.Y(idx) - c(2)));
            S.lesions.Outline{idx(j)} = vScan;
        else
            % no mark inside: the outline makes one at its centre
            k = regionOf(c);
            if k == 0
                say('The outline must be inside a region');
                return
            end
            push();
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
    function pos = drawShape(drawFcn, colour, msg)
        % zoom and pan off first, or the drag zooms instead of drawing
        zoom(fig, 'off');
        pan(fig, 'off');
        say(msg);
        roi = drawFcn(ax, 'Color', colour);
        pos = [];
        if isvalid(roi) && ~isempty(roi.Position)
            pos = roi.Position;
        else
            say('Cancelled');
        end
        if isvalid(roi), delete(roi); end
    end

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

    function refitOnce(t)
        stop(t);
        delete(t);
        if isvalid(fig), refitBoth(); end
    end

    function refitBoth()
        lesionAxesFill(over);
        lesionAxesFill(ax);
        viewMoved();
    end

    function viewMoved()
        % the detail view's extent, drawn on the overview
        if ~isvalid(over), return, end
        delete(findobj(over, 'Tag', 'detailExtent'));
        x = ax.XLim;
        y = ax.YLim;
        line(over, x([1 2 2 1 1]), y([1 1 2 2 1]), 'Color', 'w', 'LineStyle', '--', ...
            'LineWidth', 1, 'Tag', 'detailExtent', 'PickableParts', 'none');
    end

    function redraw()
        items = cell(1, size(S.regions, 1));
        for k = 1:size(S.regions, 1)
            items{k} = sprintf('Region %d: %d lesions, %d uncertain', k, ...
                nnz(S.lesions.Region == k & strcmp(S.lesions.Type, 'lesion')), ...
                nnz(S.lesions.Region == k & strcmp(S.lesions.Type, 'uncertain')));
        end
        k = selectedIndex();
        regionList.Items = items;
        if ~isempty(k) && k <= numel(items)
            regionList.Value = items{k};
        end
        drawMarks(over, 0.6);
        drawMarks(ax, 1);
        viewMoved();
        n = @(t) nnz(strcmp(S.lesions.Type, t));
        counts.Text = sprintf(['%d regions: %d lesions, %d uncertain, %d outlined\n' ...
            '%d healthy leaf, %d background points'], size(S.regions, 1), n('lesion'), ...
            n('uncertain'), nnz(~cellfun(@isempty, S.lesions.Outline)), n('leaf'), n('background'));
    end

    function k = selectedIndex()
        k = [];
        if ~isempty(regionList.Value)
            k = find(strcmp(regionList.Items, regionList.Value), 1);
        end
    end

    function drawMarks(a, scale)
        % every overlay ignores clicks (PickableParts 'none'), so a click on
        % a label or a mark still reaches the image underneath
        delete(findobj(a, 'Tag', 'score'));
        hold(a, 'on');
        for k = 1:size(S.regions, 1)
            g2 = S.regions(k, :);
            b0 = lesionScanToCrop(g2(1:2), p);
            b1 = lesionScanToCrop(g2(1:2) + g2(3:4), p);
            plot(a, [b0(1) b1(1) b1(1) b0(1) b0(1)], [b0(2) b0(2) b1(2) b1(2) b0(2)], 'y-', ...
                'LineWidth', 1.5, 'Tag', 'score', 'PickableParts', 'none');
            text(a, b0(1), b0(2), sprintf('%d', k), 'Color', 'y', 'FontWeight', 'bold', ...
                'VerticalAlignment', 'bottom', 'Clipping', 'on', 'Tag', 'score', 'PickableParts', 'none');
        end
        if ~isempty(S.lesions)
            xy = lesionScanToCrop([S.lesions.X S.lesions.Y], p);
            for t = fieldnames(style)'
                st = style.(t{1});
                m = strcmp(S.lesions.Type, t{1});
                if ~any(m), continue, end
                plot(a, xy(m, 1), xy(m, 2), st{1}, 'Color', st{2}, 'MarkerSize', st{3} * scale, ...
                    'LineWidth', 1.5, 'LineStyle', 'none', 'Tag', 'score', 'PickableParts', 'none');
            end
            for k = find(~cellfun(@isempty, S.lesions.Outline))'
                v = lesionScanToCrop(S.lesions.Outline{k}, p);
                plot(a, v([1:end 1], 1), v([1:end 1], 2), 'c-', 'Tag', 'score', 'PickableParts', 'none');
            end
        end
        hold(a, 'off');
    end

    function say(msg)
        status.Text = msg;
        drawnow limitrate
    end
end
