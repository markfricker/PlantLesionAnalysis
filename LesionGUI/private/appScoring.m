function out = appScoring(app, what, event)
%APPSCORING  Hand scoring of lesions (Scoring tab): ground truth for Phase 4.
%   appScoring(app, what, event) handles the Scoring tab. While the tab is
%   open, view A is an overview of the crop and view B the detail view:
%   click view A to move view B there (or onto the region clicked); marks
%   are placed in view B. Both views must show a crop image (Crop, HSV or
%   a leaf mask); the tab switches them to the crop when it opens.
%
%   How to score:
%     1. Move the detail view to part of a leaf, 'Add region' and draw a
%        rectangle in the detail view. Score a region COMPLETELY: every
%        lesion in it must be marked, because anything the analysis finds
%        there without a mark counts as a false positive.
%     2. With 'Click' set to 'lesion', click the centre of each lesion in
%        the region. Right-click (or 'uncertain') marks one you are not
%        sure of: it counts neither as found nor as missed.
%        With 'healthy leaf' or 'background', press and drag to paint a
%        stroke 'Brush' scan pixels wide over areas that are NOT lesions,
%        anywhere (no region needed); a click paints a dot. Every painted
%        pixel is labelled (lesionScoreStrokePixels).
%        Shift+click (or 'delete') removes the mark or stroke nearest the
%        click; 'Erase area' removes everything inside a rectangle. Keys
%        1-5 choose the click type; Ctrl+Z undoes. Clicks in the corner
%        where the axes toolbar appears are ignored.
%     3. Optionally 'Outline' a few lesions to check lesion areas.
%     4. 'Save' writes <scan name>_scores.mat beside the scan, in scan
%        pixel coordinates (valid if the crop changes). Saved scores are
%        reopened with the scan.
%   The tab does not show the analysis' lesions while scoring, so the
%   scores stay independent of it. 'Evaluate' then runs the analysis (if
%   needed) and compares it with the scores (lesionScoreEvaluate); 'Show
%   on views' draws the comparison: found (green circle), missed (red
%   circle), false positives (magenta diamond), failed healthy leaf /
%   background checks (red square; red dots for painted pixels).
%
%   Actions: 'load' (new scan), 'enter' / 'leave' (tab opened / left),
%   'views' (after appView), 'key', 'confirmDiscard' (returns false to
%   cancel), and the Score* buttons. Scripting (tests): the buttons take
%   their drawing as event ([x y w h] region, N x 2 outline, in crop
%   pixels); a mark is placed by calling view B's image ButtonDownFcn with
%   struct('IntersectionPoint', [x y 0]), a stroke by adding a field
%   'Stroke' (N x 2 crop pixels) in place of the drag, and Shift+click by
%   a field 'SelectionType', 'extend'.

    out = true;
    if nargin < 3, event = []; end
    switch what
        case 'load'
            S = lesionScoresLoad(app.state.imageFile);
            app.state.score = struct('S', S, 'saved', S, 'undo', {{}}, 'eval', []);
            if ~isempty(S.scorer)
                app.ScoreScorerEditField.Value = S.scorer;
            end
            refresh(app);
            app.ScoreSummaryTable.Data = table();
        case 'active'
            out = isequal(app.WorkflowTabGroup.SelectedTab, app.GroundTruthTab);
        case 'enter'
            enter(app);
        case 'leave'
            if isappdata(app.ViewBAxes, 'lesionAxesFillAfter')
                rmappdata(app.ViewBAxes, 'lesionAxesFillAfter');
            end
            appView(app);
        case 'views'
            decorate(app);
        case 'key'
            key(app, event);
        case 'confirmDiscard'                           % event true: closing, no Cancel
            out = confirmDiscard(app, isequal(event, true));
        case 'ScoreAddRegionButtonPushed'
            addRegion(app, event);
        case 'ScoreDeleteRegionButtonPushed'
            deleteRegion(app);
        case {'ScoreShowRegionButtonPushed', 'ScoreRegionListBoxValueChanged'}
            k = selectedRegion(app);
            if ~isempty(k), showRegion(app, k); end
        case 'ScoreWholeButtonPushed'
            if ready(app)
                ax = app.ViewAAxes;
                lesionAxesFill(ax, [0.5 ax.UserData(2) + 0.5], [0.5 ax.UserData(1) + 0.5]);
            end
        case 'ScoreOutlineButtonPushed'
            outline(app, event);
        case 'ScoreEraseButtonPushed'
            eraseArea(app, event);
        case 'ScoreUndoButtonPushed'
            undoLast(app);
        case 'ScoreSaveButtonPushed'
            saveScores(app);
        case 'ScoreEvaluateButtonPushed'
            evaluate(app);
        case 'ScoreShowCheckBoxValueChanged'
            decorate(app);
    end
end

% ======================================================================
% opening the tab, views
function enter(app)
    if ~isfield(app.r, 'image')
        appStatus(app, 'Load a scan to score (File tab).');
        return
    end
    if app.p.file.main.load.rotate
        appAlert(app, 'Scoring does not support scans rotated by 90 degrees.');
        return
    end
    if ~appHas(app, 'crop') && ~appRunTo(app, 'crop')
        return
    end
    appViewItems(app, 'Crop', 'Crop');                 % draws, then decorate()
    b = app.ViewBAxes;
    sz = b.UserData;
    if diff(b.XLim) >= sz(2) - 1 && diff(b.YLim) >= sz(1) - 1
        % the detail view still shows the whole crop: zoom it in
        w = min([sz 800]);
        lesionAxesFill(b, sz(2) / 2 + [-1 1] * w / 2, sz(1) / 2 + [-1 1] * w / 2);
    end
    appStatus(app, ['Scoring: click view A to move the detail view (B). Add region, then click ' ...
        'every lesion in it (right-click = uncertain).']);
end

function tf = isCropView(app, dd)
% view shows an unaligned crop-space image, so scan <-> crop mapping holds
    tf = any(strcmp(dd.Value, {'Crop', 'HSV', 'Leaf mask (unedited)', 'Leaf mask'})) && ...
        isfield(app.r, 'crop');
end

function ok = ready(app)
    ok = isfield(app.r, 'crop') && isCropView(app, app.ViewADropDown) && isCropView(app, app.ViewBDropDown);
    if ~ok
        appAlert(app, 'Show the crop (or HSV / leaf mask) in both views to score.');
    end
end

function decorate(app)
% after appView redrew the views: marks, click handlers, detail extent
    if ~appScoring(app, 'active') || ~isfield(app.state, 'score')
        return
    end
    views = {app.ViewAAxes, app.ViewADropDown, 0.6, @(~, ev) overviewClicked(app, ev)
             app.ViewBAxes, app.ViewBDropDown, 1,   @(~, ev) detailClicked(app, ev)};
    for v = 1:2
        ax = views{v, 1};
        delete(findobj(ax, 'Tag', 'score'));
        if ~isCropView(app, views{v, 2}), continue, end
        h = findobj(ax, 'Type', 'image');
        set(h, 'ButtonDownFcn', views{v, 4});
        drawMarks(app, ax, views{v, 3});
    end
    setappdata(app.ViewBAxes, 'lesionAxesFillAfter', @() extent(app));
    extent(app);
end

function extent(app)
% the detail view's extent, drawn on the overview
    a = app.ViewAAxes;
    if ~isvalid(a), return, end
    delete(findobj(a, 'Tag', 'scoreExtent'));
    if ~appScoring(app, 'active') || ~isCropView(app, app.ViewADropDown) || ~isCropView(app, app.ViewBDropDown)
        return
    end
    x = app.ViewBAxes.XLim;
    y = app.ViewBAxes.YLim;
    line(a, x([1 2 2 1 1]), y([1 1 2 2 1]), 'Color', 'w', 'LineStyle', '--', ...
        'LineWidth', 1, 'Tag', 'scoreExtent', 'PickableParts', 'none');
end

function drawMarks(app, ax, scale)
% every overlay ignores clicks (PickableParts 'none'), so a click on a
% label or mark still reaches the image underneath
    S = app.state.score.S;
    p = app.p;
    style = struct( ...                                  % marker, colour, size
        'lesion',     {{'+', [0 1 0], 10}}, ...
        'uncertain',  {{'o', [1 0.6 0], 9}}, ...
        'leaf',       {{'x', [1 0 1], 9}}, ...
        'background', {{'s', [0.2 0.5 1], 9}});
    tagged = {'Tag', 'score', 'PickableParts', 'none'};
    hold(ax, 'on');
    for k = 1:size(S.regions, 1)
        g = S.regions(k, :);
        b0 = lesionScanToCrop(g(1:2), p);
        b1 = lesionScanToCrop(g(1:2) + g(3:4), p);
        plot(ax, [b0(1) b1(1) b1(1) b0(1) b0(1)], [b0(2) b0(2) b1(2) b1(2) b0(2)], 'y-', ...
            'LineWidth', 1.5, tagged{:});
        text(ax, b0(1), b0(2), sprintf('%d', k), 'Color', 'y', 'FontWeight', 'bold', ...
            'VerticalAlignment', 'bottom', 'Clipping', 'on', tagged{:});
    end
    % painted strokes: their true width at any zoom
    colours = struct('leaf', [1 0 1], 'background', [0.2 0.5 1]);
    step = cropStep(p);
    for k = 1:height(S.strokes)
        v = lesionScanToCrop(S.strokes.Points{k}, p);
        w = S.strokes.Width(k) / step;
        if size(v, 1) == 1
            ps = nsidedpoly(24, 'Center', v, 'Radius', w / 2);
        else
            ps = polybuffer(v, 'lines', w / 2);
        end
        pg = plot(ax, ps, 'FaceColor', colours.(S.strokes.Type{k}), 'FaceAlpha', 0.35, ...
            'EdgeColor', 'none');
        set(pg, tagged{:});
    end
    if ~isempty(S.lesions)
        xy = lesionScanToCrop([S.lesions.X S.lesions.Y], p);
        for t = fieldnames(style)'
            st = style.(t{1});
            m = strcmp(S.lesions.Type, t{1});
            if ~any(m), continue, end
            plot(ax, xy(m, 1), xy(m, 2), st{1}, 'Color', st{2}, 'MarkerSize', st{3} * scale, ...
                'LineWidth', 1.5, 'LineStyle', 'none', tagged{:});
        end
        for k = find(~cellfun(@isempty, S.lesions.Outline))'
            v = lesionScanToCrop(S.lesions.Outline{k}, p);
            plot(ax, v([1:end 1], 1), v([1:end 1], 2), 'c-', tagged{:});
        end
    end
    % the comparison with the analysis, only when asked for and up to date
    e = app.state.score.eval;
    if app.ScoreShowCheckBox.Value && evalCurrent(app)
        P = e.points;
        xyP = lesionScanToCrop([P.ScanX P.ScanY], p);
        mk = @(m, sym, col, sz) plot(ax, xyP(m, 1), xyP(m, 2), sym, 'Color', col, ...
            'MarkerSize', sz * scale, 'LineWidth', 1.5, 'LineStyle', 'none', tagged{:});
        isLesion = P.Type == "lesion";
        mk(isLesion & P.Cause == "found", 'o', [0 1 0], 16);
        mk(isLesion & P.Cause ~= "found", 'o', [1 0 0], 16);
        mk(ismember(P.Type, ["leaf" "background"]) & P.Cause ~= "ok", 's', [1 0 0], 16);
        SP = e.strokes;
        bad = (SP.Type == "leaf" & (SP.InLesion | ~SP.OnLeaf)) | (SP.Type == "background" & SP.OnLeaf);
        if any(bad)
            plot(ax, SP.X(bad), SP.Y(bad), '.', 'Color', [1 0 0], 'MarkerSize', 4, tagged{:});
        end
        F = e.fp;
        if ~isempty(F)
            xy = lesionScanToCrop([F.ScanX F.ScanY], p);
            plot(ax, xy(:, 1), xy(:, 2), 'd', 'Color', [1 0 1], 'MarkerSize', 12 * scale, ...
                'LineWidth', 1.5, 'LineStyle', 'none', tagged{:});
        end
    end
    hold(ax, 'off');
end

% ======================================================================
% clicks and keys
function overviewClicked(app, ev)
    xy = ev.IntersectionPoint(1:2);
    k = regionOf(app, lesionScanToCrop(xy, app.p, true));
    if k > 0
        showRegion(app, k);
        return
    end
    b = app.ViewBAxes;
    half = [diff(b.XLim) diff(b.YLim)] / 2;
    lesionAxesFill(b, xy(1) + [-1 1] * half(1), xy(2) + [-1 1] * half(2));
    extent(app);
end

function detailClicked(app, ev)
    xy = ev.IntersectionPoint(1:2);
    if nearToolbar(app.ViewBAxes, xy)
        appStatus(app, 'Click ignored: too close to the axes toolbar');
        return
    end
    sel = app.MainScreen.SelectionType;
    if isstruct(ev) && isfield(ev, 'SelectionType'), sel = ev.SelectionType; end
    type = app.ScoreClickDropDown.Value;
    if strcmp(sel, 'extend')                         % Shift+click
        type = 'delete';
    elseif strcmp(sel, 'alt') && ~strcmp(type, 'delete')
        type = 'uncertain';
    end
    if any(strcmp(type, {'leaf', 'background'}))
        if isstruct(ev) && isfield(ev, 'Stroke')
            v = ev.Stroke;                           % scripting: the stroke drawn
        else
            v = paint(app, xy, type);
        end
        addStroke(app, v, type);
    else
        markAt(app, xy, type);
    end
end

function tf = nearToolbar(ax, xy)
% the axes toolbar appears in the top-right corner of the plot box, over
% the image: a click there was most likely meant for the toolbar
    u = ax.Units;
    ax.Units = 'pixels';
    box = ax.InnerPosition;
    ax.Units = u;
    fromRight = (ax.XLim(2) - xy(1)) / diff(ax.XLim) * box(3);
    fromTop = (xy(2) - ax.YLim(1)) / diff(ax.YLim) * box(4);    % image axes: y down
    tf = fromRight < 140 && fromTop < 35;
end

function v = paint(app, xy, type)
% follow the mouse from the press until release, as an open freehand line
    colours = struct('leaf', [1 0 1], 'background', [0.2 0.5 1]);
    zoom(app.MainScreen, 'off');
    pan(app.MainScreen, 'off');
    roi = images.roi.Freehand(app.ViewBAxes, 'Closed', false, 'Color', colours.(type), ...
        'LineWidth', 3, 'FaceAlpha', 0, 'Deletable', false);
    beginDrawingFromPoint(roi, xy);
    v = [];
    if isvalid(roi)
        v = roi.Position;
        delete(roi);
    end
    if isempty(v), v = xy; end                       % a click without a drag: a dot
end

function key(app, ev)
    if ~appScoring(app, 'active'), return, end
    o = app.MainScreen.CurrentObject;
    if isa(o, 'matlab.ui.control.EditField') || isa(o, 'matlab.ui.control.NumericEditField')
        return                                          % typing a name or number
    end
    types = app.ScoreClickDropDown.ItemsData;
    k = str2double(ev.Character);
    if ~isnan(k) && k >= 1 && k <= numel(types)
        app.ScoreClickDropDown.Value = types{k};
        appStatus(app, ['Click: ' app.ScoreClickDropDown.Items{k}]);
    elseif strcmp(ev.Key, 'z') && any(strcmp(ev.Modifier, 'control'))
        undoLast(app);
    end
end

% ======================================================================
% editing the scores
function markAt(app, xy, type)
    S = app.state.score.S;
    xyScan = lesionScanToCrop(xy, app.p, true);
    if strcmp(type, 'delete')
        deleteNearest(app, xy);
        return
    end
    k = regionOf(app, xyScan);
    if k == 0 && any(strcmp(type, {'lesion', 'uncertain'}))
        appStatus(app, 'Lesion marks must be inside a region: add a region first');
        return
    end
    S.lesions(end+1, :) = {xyScan(1), xyScan(2), k, type, {[]}};
    commit(app, S);
end

function deleteNearest(app, xy)
% remove the mark or stroke nearest the click (crop pixels), if it is
% within a few screen pixels of it
    S = app.state.score.S;
    p = app.p;
    b = app.ViewBAxes;
    u = b.Units;
    b.Units = 'pixels';
    perPixel = diff(b.XLim) / b.InnerPosition(3);   % crop pixels per screen pixel
    b.Units = u;
    tol = 12 * perPixel;
    best = inf;
    which = [];
    if ~isempty(S.lesions)
        m = lesionScanToCrop([S.lesions.X S.lesions.Y], p);
        [d, k] = min(hypot(m(:, 1) - xy(1), m(:, 2) - xy(2)));
        if d < best, best = d; which = {'lesions', k}; end
    end
    for k = 1:height(S.strokes)
        v = lesionScanToCrop(S.strokes.Points{k}, p);
        d = min(hypot(v(:, 1) - xy(1), v(:, 2) - xy(2))) - S.strokes.Width(k) / cropStep(p) / 2;
        if d < best, best = max(d, 0); which = {'strokes', k}; end
    end
    if isempty(which) || best > tol
        appStatus(app, 'No mark near the click');
        return
    end
    S.(which{1})(which{2}, :) = [];
    commit(app, S);
    names = struct('lesions', 'mark', 'strokes', 'stroke');
    appStatus(app, ['Deleted a ' names.(which{1})]);
end

function addStroke(app, v, type)
    S = app.state.score.S;
    S.strokes(end+1, :) = {type, app.ScoreBrushEditField.Value, {lesionScanToCrop(v, app.p, true)}};
    commit(app, S);
end

function eraseArea(app, pos)
% remove every mark, and the parts of strokes, inside a rectangle
    if ~isfield(app.r, 'crop') || ~ready(app), return, end
    if ~isnumeric(pos) || isempty(pos)               % a button click: draw it
        pos = drawShape(app, @drawrectangle, 'r', 'Draw the area to erase in view B');
        if isempty(pos), return, end
    end
    S = app.state.score.S;
    a = lesionScanToCrop(pos(1:2), app.p, true);
    b = lesionScanToCrop(pos(1:2) + pos(3:4), app.p, true);
    inside = @(xy) xy(:, 1) >= a(1) & xy(:, 1) <= b(1) & xy(:, 2) >= a(2) & xy(:, 2) <= b(2);
    nMarks = 0;
    if ~isempty(S.lesions)
        gone = inside([S.lesions.X S.lesions.Y]);
        nMarks = nnz(gone);
        S.lesions(gone, :) = [];
    end
    % strokes: keep the runs of vertices outside, each as its own stroke
    T = S.strokes([], :);
    nCut = 0;
    for k = 1:height(S.strokes)
        v = S.strokes.Points{k};
        keep = ~inside(v);
        if all(keep)
            T(end+1, :) = S.strokes(k, :); %#ok<AGROW>
            continue
        end
        nCut = nCut + 1;
        d = diff([false; keep; false]);
        starts = find(d == 1);
        ends = find(d == -1) - 1;
        for j = 1:numel(starts)
            T(end+1, :) = {S.strokes.Type{k}, S.strokes.Width(k), {v(starts(j):ends(j), :)}}; %#ok<AGROW>
        end
    end
    S.strokes = T;
    if nMarks == 0 && nCut == 0
        appStatus(app, 'Nothing to erase there');
        return
    end
    commit(app, S);
    appStatus(app, sprintf('Erased %d marks and parts of %d strokes', nMarks, nCut));
end

function s = cropStep(p)
% scan pixels per crop pixel
    s = 1;
    c = p.process.main.crop;
    if c.subsampleUse, s = (c.subsampleKernel + 1) / 2; end
end

function addRegion(app, pos)
    if ~isfield(app.r, 'crop') || ~ready(app), return, end
    if ~isnumeric(pos) || isempty(pos)               % a button click: draw it
        pos = drawShape(app, @drawrectangle, 'y', 'Draw the region in view B');
        if isempty(pos), return, end
    end
    S = app.state.score.S;
    a = lesionScanToCrop([pos(1) pos(2)], app.p, true);
    b = lesionScanToCrop([pos(1) + pos(3), pos(2) + pos(4)], app.p, true);
    S.regions(end+1, :) = [a, b - a];
    % healthy leaf / background points already inside now belong to it
    for i = find(S.lesions.Region == 0)'
        S.lesions.Region(i) = regionOfIn(S, [S.lesions.X(i) S.lesions.Y(i)]);
    end
    commit(app, S);
    app.ScoreRegionListBox.Value = app.ScoreRegionListBox.Items{end};
    appStatus(app, sprintf('Region %d added: mark every lesion in it', size(S.regions, 1)));
end

function deleteRegion(app)
    k = selectedRegion(app);
    if isempty(k), return, end
    S = app.state.score.S;
    inK = S.lesions.Region == k & ismember(S.lesions.Type, {'lesion', 'uncertain'});
    n = nnz(inK);
    if n > 0 && strcmp(app.MainScreen.Visible, 'on')
        sel = uiconfirm(app.MainScreen, sprintf('Region %d has %d lesion marks. Delete it and those marks?', k, n), ...
            'Delete region', 'Options', {'Delete', 'Cancel'}, 'DefaultOption', 2);
        if ~strcmp(sel, 'Delete'), return, end
    end
    S.lesions(inK, :) = [];
    S.regions(k, :) = [];
    S.lesions.Region(S.lesions.Region == k) = 0;          % healthy leaf / background points stay
    later = S.lesions.Region > k;
    S.lesions.Region(later) = S.lesions.Region(later) - 1;
    commit(app, S);
end

function outline(app, vertices)
    if ~isfield(app.r, 'crop') || ~ready(app), return, end
    if ~isnumeric(vertices) || isempty(vertices)     % a button click: draw it
        vertices = drawShape(app, @drawfreehand, 'c', 'Draw round the lesion in view B');
        if isempty(vertices), return, end
    end
    S = app.state.score.S;
    vScan = lesionScanToCrop(vertices, app.p, true);
    isLesion = ismember(S.lesions.Type, {'lesion', 'uncertain'});
    inside = isLesion & inpolygon(S.lesions.X, S.lesions.Y, vScan(:, 1), vScan(:, 2));
    c = mean(vScan, 1);
    if any(inside)
        idx = find(inside);
        [~, j] = min(hypot(S.lesions.X(idx) - c(1), S.lesions.Y(idx) - c(2)));
        S.lesions.Outline{idx(j)} = vScan;
    else
        % no mark inside: the outline makes one at its centre
        k = regionOfIn(S, c);
        if k == 0
            appStatus(app, 'The outline must be inside a region');
            return
        end
        S.lesions(end+1, :) = {c(1), c(2), k, 'lesion', {vScan}};
    end
    commit(app, S);
end

function commit(app, S)
% keep an undo step, store, redraw
    u = app.state.score.undo;
    u{end+1} = app.state.score.S;
    if numel(u) > 50, u(1) = []; end
    app.state.score.undo = u;
    app.state.score.S = S;
    refresh(app);
    decorate(app);
end

function undoLast(app)
    if isempty(app.state.score.undo)
        appStatus(app, 'Nothing to undo');
        return
    end
    app.state.score.S = app.state.score.undo{end};
    app.state.score.undo(end) = [];
    refresh(app);
    decorate(app);
end

function saveScores(app)
    if isempty(app.state.imageFile)
        appAlert(app, 'Load a scan first: scores are saved beside it.');
        return
    end
    S = app.state.score.S;
    S.scorer = app.ScoreScorerEditField.Value;
    f = lesionScoresSave(app.state.imageFile, S);
    S = lesionScoresLoad(f);                            % with its save time
    app.state.score.S = S;
    app.state.score.saved = S;
    refresh(app);
    appStatus(app, ['Saved ' f]);
end

function ok = confirmDiscard(app, closing)
% before the scan changes or the app closes: save unsaved scores?
    ok = true;
    if ~isfield(app.state, 'score') || ~dirty(app) || ~strcmp(app.MainScreen.Visible, 'on')
        return
    end
    opts = {'Save', 'Discard', 'Cancel'};
    if closing, opts = opts(1:2); end
    sel = uiconfirm(app.MainScreen, 'The hand scores of this scan have unsaved changes.', ...
        'Unsaved scores', 'Options', opts, 'DefaultOption', 1, 'CancelOption', numel(opts));
    switch sel
        case 'Save',    saveScores(app);
        case 'Cancel',  ok = false;
    end
end

function tf = dirty(app)
    s = app.state.score;
    tf = ~isequal(s.S.regions, s.saved.regions) || ~isequal(s.S.lesions, s.saved.lesions) || ...
        ~isequal(s.S.strokes, s.saved.strokes);
end

% ======================================================================
% comparison with the analysis
function evaluate(app)
    if ~isfield(app.r, 'image')
        appAlert(app, 'Load a scan first (File tab).');
        return
    end
    S = app.state.score.S;
    if isempty(S.regions) && isempty(S.lesions) && isempty(S.strokes)
        appAlert(app, 'Nothing scored yet: add a region and mark its lesions first.');
        return
    end
    if ~appRunTo(app, 'lesions'), return, end
    tol = app.ScoreToleranceEditField.Value;
    [sm, pts, fps, spx] = lesionScoreEvaluate(app.r, app.p, S, 'Tolerance', tol);
    app.state.score.eval = struct('summary', sm, 'points', pts, 'fp', fps, 'strokes', spx, ...
        'S', S, 'p', app.p, 'tol', tol);
    pc = @(a, b) 100 * a / max(1, b);
    rows = {
        'Regions',                         sm.Regions,            '%d'
        'Scored area (mm^2)',              sm.ScoredArea_mm2,     '%.3g'
        'Marked lesions',                  sm.Marked,             '%d'
        'Uncertain',                       sm.Uncertain,          '%d'
        'Detected in regions',             sm.Detected,           '%d'
        'Found (TP)',                      sm.TP,                 '%d'
        'False positives (FP)',            sm.FP,                 '%d'
        'Missed (FN)',                     sm.FN,                 '%d'
        'Precision',                       sm.Precision,          '%.3f'
        'Recall',                          sm.Recall,             '%.3f'
        'F1',                              sm.F1,                 '%.3f'
        'Missed: not on leaf',             sm.FNNotOnLeaf,        '%d'
        'Missed: outside analysis',        sm.FNOutsideAnalysis,  '%d'
        'Missed: merged',                  sm.FNMerged,           '%d'
        'Missed: not detected',            sm.FNNotDetected,      '%d'
        'Outlined',                        sm.Outlined,           '%d'
        'Median area ratio (det / marked)', sm.MedianAreaRatio,   '%.2f'
        'Mean Dice',                       sm.MeanDice,           '%.2f'
        'Healthy leaf points',             sm.LeafPoints,         '%d'
        '   in a detected lesion',         sm.LeafInLesion,       '%d'
        '   off the leaf mask',            sm.LeafNotOnLeaf,      '%d'
        'Background points',               sm.BackgroundPoints,   '%d'
        '   on the leaf mask',             sm.BackgroundOnLeaf,   '%d'
        'Healthy leaf painted (px)',       sm.LeafStrokePixels,   '%d'
        '   in a detected lesion (%)',     pc(sm.LeafStrokeInLesion, sm.LeafStrokePixels), '%.2f'
        '   off the leaf mask (%)',        pc(sm.LeafStrokeOffLeaf, sm.LeafStrokePixels),  '%.2f'
        'Background painted (px)',         sm.BackgroundStrokePixels, '%d'
        '   on the leaf mask (%)',         pc(sm.BackgroundStrokeOnLeaf, sm.BackgroundStrokePixels), '%.2f'
        };
    values = cellfun(@(v, f) sprintf(f, v), rows(:, 2), rows(:, 3), 'UniformOutput', false);
    app.ScoreSummaryTable.Data = table(rows(:, 1), values, 'VariableNames', {'Measure', 'Value'});
    refresh(app);
    decorate(app);
    appStatus(app, sprintf('Compared with the analysis: precision %.2f, recall %.2f, F1 %.2f', ...
        sm.Precision, sm.Recall, sm.F1));
end

function tf = evalCurrent(app)
% the comparison matches the current scores, parameters and results
    e = app.state.score.eval;
    S = app.state.score.S;
    tf = ~isempty(e) && isequal(e.S.regions, S.regions) && isequal(e.S.lesions, S.lesions) && ...
        isequal(e.S.strokes, S.strokes) && ...
        isequal(e.p, app.p) && appHas(app, 'lesions') && e.tol == app.ScoreToleranceEditField.Value;
end

% ======================================================================
% helpers
function refresh(app)
% region list, counts, file and comparison labels
    S = app.state.score.S;
    items = cell(1, size(S.regions, 1));
    for k = 1:size(S.regions, 1)
        items{k} = sprintf('Region %d: %d lesions, %d uncertain', k, ...
            nnz(S.lesions.Region == k & strcmp(S.lesions.Type, 'lesion')), ...
            nnz(S.lesions.Region == k & strcmp(S.lesions.Type, 'uncertain')));
    end
    lb = app.ScoreRegionListBox;
    k = listIndex(lb);
    lb.Items = items;
    if ~isempty(k) && k <= numel(items)
        lb.Value = items{k};
    elseif ~isempty(items)
        lb.Value = items{end};
    end
    n = @(t) nnz(strcmp(S.lesions.Type, t));
    ns = @(t) nnz(strcmp(S.strokes.Type, t));
    app.ScoreCountsLabel.Text = sprintf(['%d regions: %d lesions, %d uncertain, %d outlined\n' ...
        'Healthy leaf: %d strokes, %d points. Background: %d strokes, %d points'], ...
        size(S.regions, 1), n('lesion'), n('uncertain'), nnz(~cellfun(@isempty, S.lesions.Outline)), ...
        ns('leaf'), n('leaf'), ns('background'), n('background'));
    if dirty(app)
        app.ScoreFileLabel.Text = 'unsaved changes';
        app.ScoreFileLabel.FontColor = [0.8 0 0];
    elseif ~isempty(S.modified)
        app.ScoreFileLabel.Text = ['saved ' S.modified];
        app.ScoreFileLabel.FontColor = [0 0 0];
    else
        app.ScoreFileLabel.Text = 'no scores yet';
        app.ScoreFileLabel.FontColor = [0 0 0];
    end
    if isempty(app.state.score.eval)
        msg = ['Score first, then Evaluate: seeing the detections while scoring would ' ...
            'bias the scores.'];
    elseif evalCurrent(app)
        msg = ['Show on views: found (green circle), missed (red circle), false positive ' ...
            '(magenta diamond), failed leaf / background check (red square, red dots).'];
    else
        msg = 'Out of date (scores, parameters or results changed): Evaluate again.';
    end
    app.ScoreEvalLabel.Text = msg;
end

function k = selectedRegion(app)
    k = listIndex(app.ScoreRegionListBox);
    if isempty(k), appStatus(app, 'Select a region in the list'); end
end

function k = listIndex(lb)
% index of the list box's selection ([] when none or the list is empty)
    k = [];
    if ~isempty(lb.Items) && (ischar(lb.Value) || isstring(lb.Value)) && ~isempty(lb.Value)
        k = find(strcmp(lb.Items, lb.Value), 1);
    end
end

function showRegion(app, k)
    if ~ready(app), return, end
    g = app.state.score.S.regions(k, :);
    a = lesionScanToCrop(g(1:2), app.p);
    b = lesionScanToCrop(g(1:2) + g(3:4), app.p);
    pad = 0.05 * max(b - a) + 10;
    lesionAxesFill(app.ViewBAxes, [a(1) - pad, b(1) + pad], [a(2) - pad, b(2) + pad]);
    lb = app.ScoreRegionListBox;
    if ~strcmp(lb.Value, lb.Items{k})
        lb.Value = lb.Items{k};
    end
    extent(app);
end

function k = regionOf(app, xyScan)
    k = regionOfIn(app.state.score.S, xyScan);
end

function k = regionOfIn(S, xyScan)
    k = 0;
    for j = size(S.regions, 1):-1:1
        g = S.regions(j, :);
        if xyScan(1) >= g(1) && xyScan(1) <= g(1) + g(3) && xyScan(2) >= g(2) && xyScan(2) <= g(2) + g(4)
            k = j;
            return
        end
    end
end

function pos = drawShape(app, drawFcn, colour, msg)
% draw in the detail view; zoom and pan off first, or the drag zooms
    zoom(app.MainScreen, 'off');
    pan(app.MainScreen, 'off');
    appStatus(app, [msg ' (Esc cancels)']);
    roi = drawFcn(app.ViewBAxes, 'Color', colour);
    pos = [];
    if isvalid(roi) && ~isempty(roi.Position)
        pos = roi.Position;
    else
        appStatus(app, 'Cancelled');
    end
    if isvalid(roi), delete(roi); end
end
