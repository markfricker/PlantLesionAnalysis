function appView(app)
%APPVIEW  Draw both views from their dropdown choices, with outlines.
%   Zoom is kept while the image size stays the same, and the view always
%   fills the axes box (lesionAxesFill); with 'Link views'
%   ticked and both views the same size, zoom and pan move together.
%   Outlines (when ticked): on the scan, the crop rectangle; on cropped
%   images, the colour reference rectangles and mask edits; on aligned
%   images, leaf numbers. 'Brighten' lifts dark areas of colour and scalar
%   images (gamma 1 / (1 + value)), for display only. With the Scoring tab open, hand scores are drawn
%   on crop views and clicks mark them (appScoring).

    cat = appViewCatalogue(app);
    views = {app.ViewAAxes, app.ViewADropDown, app.ViewALayerDropDown
             app.ViewBAxes, app.ViewBDropDown, app.ViewBLayerDropDown};
    sizes = cell(1, 2);
    for v = 1:2
        ax = views{v, 1};
        k = find(strcmp({cat.name}, views{v, 2}.Value), 1);
        if isempty(k)
            cla(ax);
            continue
        end
        im = viewImage(app, cat(k), views{v, 3}.Value);
        sizes{v} = size(im, [1 2]);
        keepZoom = ~isempty(ax.Children) && isequal(ax.UserData, sizes{v});
        lims = {ax.XLim, ax.YLim};
        imshow(im, 'Parent', ax, 'Border', 'tight');
        ax.UserData = sizes{v};
        if ~keepZoom
            lims = {[0.5 sizes{v}(2) + 0.5], [0.5 sizes{v}(1) + 0.5]};
        end
        % the view fills the axes box, so a zoomed view uses its full width
        lesionAxesFill(ax, lims{:});
        if app.OverlayCheckBox.Value
            outlines(app, ax, cat(k));
        end
        title(ax, cat(k).name, 'FontSize', 10, 'FontWeight', 'normal');
    end
    % Linked views share the region asked for (lesionAxesFill's 'want'), and
    % each fits it to its own box. Linking the limits themselves (linkprop)
    % made two boxes of slightly different shape widen each other's view
    % for ever.
    for ax = [app.ViewAAxes app.ViewBAxes]
        if isappdata(ax, 'lesionAxesFillAfter')
            rmappdata(ax, 'lesionAxesFillAfter');
        end
    end
    % while scoring, view A is the overview and view B the detail: never linked
    scoring = appScoring(app, 'active');
    if app.LinkCheckBox.Value && ~scoring && ~isempty(sizes{1}) && isequal(sizes{1}, sizes{2})
        a = app.ViewAAxes;
        b = app.ViewBAxes;
        setappdata(a, 'lesionAxesFillAfter', @() follow(a, b));
        setappdata(b, 'lesionAxesFillAfter', @() follow(b, a));
        follow(a, b);
    end
    if scoring
        appScoring(app, 'views');                    % hand scores, clicks
    end
end

function follow(src, dst)
% show in dst the region src was asked to show (after a zoom / pan of src)
    w = getappdata(src, 'lesionAxesFillWant');
    if isvalid(dst) && ~isempty(w) && ~isequal(w, getappdata(dst, 'lesionAxesFillWant'))
        lesionAxesFill(dst, w(1:2), w(3:4));
    end
end

function im = viewImage(app, c, layer)
    r = app.r;
    if strcmp(c.field, 'overlay')
        im = lesionOverlayImage(r.cropAligned, r.lesionMask, r.analysisMask);
    elseif strcmp(c.field, 'enhanced')
        im = lesionEnhancedImage(r.hsvDeveined, r.leafTable.MaxInt, app.p.lesion.detection, ...
            app.p.leaf.colour.hueScale);
    else
        im = r.(c.field);
    end
    switch c.kind
        case 'label'
            im = label2rgb(im, 'jet', 'k', 'shuffle');
        case 'scalar'
            im = double(im);
            mx = max(im(:));
            if mx > 0, im = im ./ mx; end
        case 'mask'
            im = logical(im);
    end
    if size(im, 3) == 3
        switch layer
            case 'channel 1', im = im(:, :, 1);
            case 'channel 2', im = im(:, :, 2);
            case 'channel 3', im = im(:, :, 3);
        end
    end
    if strcmp(layer, 'invert')
        im = imcomplement(im);
    end
    % Brighten (display only): a gamma curve lifts dark leaf tissue while
    % white paper stays white. Colour and scalar images only, not HSV,
    % masks or labels.
    b = app.BrightenSlider.Value;
    if b > 0 && any(strcmp(c.kind, {'rgb', 'scalar'}))
        g = 1 / (1 + b);
        if isa(im, 'uint8')
            im = intlut(im, uint8(round(255 * ((0:255) / 255) .^ g)));
        else
            im = max(im, 0) .^ g;
        end
    end
end

function outlines(app, ax, c)
    p = app.p;
    hold(ax, 'on');
    if strcmp(c.space, 'scan')
        rect(ax, p.process.main.crop.roi, 'y');
        line = p.file.main.calibration.line;
        if ~isempty(line) && strcmp(p.file.main.calibration.source, 'line')
            plot(ax, line(:, 1), line(:, 2), 'm-', 'LineWidth', 1.5);
        end
    elseif any(strcmp(c.field, {'crop', 'hsv', 'leafMask', 'leafMaskUnedited', 'shading'}))
        ref = p.process.main.reference;
        rect(ax, ref.backRoi, 'c');
        rect(ax, ref.leafRoi, 'g');
        rect(ax, ref.lesionRoi, 'r');
        e = p.leaf.segmentation.edit;
        poly(ax, e.addLine, 'g'); poly(ax, e.delLine, 'r');
        poly(ax, e.addArea, 'c'); poly(ax, e.delArea, 'm');
    elseif isfield(app.r, 'leafTable') && appHas(app, 'process')
        L = app.r.leafTable;
        text(ax, L.X, L.Y, string(L.ID), 'Color', 'y', 'FontWeight', 'bold', ...
            'HorizontalAlignment', 'center', 'Clipping', 'on');
    end
    hold(ax, 'off');
end

function rect(ax, roi, colour)
    if isempty(roi), return, end
    x = roi(1) + [0 roi(3) roi(3) 0 0];
    y = roi(2) + [0 0 roi(4) roi(4) 0];
    plot(ax, x, y, '-', 'Color', colour, 'LineWidth', 1.5);
end

function poly(ax, list, colour)
    for k = 1:numel(list)
        plot(ax, list{k}(:, 1), list{k}(:, 2), '-', 'Color', colour, 'LineWidth', 1);
    end
end
