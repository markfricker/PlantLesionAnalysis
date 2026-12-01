function pos = appDraw(app, shape, space, event, prompt)
%APPDRAW  Let the user draw a shape on view A and return its position.
%   pos = appDraw(app, shape, space, event, prompt)
%     shape  'rectangle' ([x y w h]), 'line' (2 x 2), 'polyline' or
%            'polygon' (N x 2 vertices; a polygon is closed by repeating
%            the first vertex, as r6 stored areas), 'point' ([x y])
%     space  'scan' or 'crop': view A is switched to the scan or the crop
%            first if it is not showing an image of that size
%     event  callback event; a numeric event is used as the position
%            directly (scripting and tests), with no drawing
%   pos is [] if the user pressed Esc.

    if isnumeric(event) && ~isempty(event)
        pos = event;
        return
    end
    want = 'Crop';
    if strcmp(space, 'scan'), want = 'Scan'; end
    cat = appViewCatalogue(app);
    k = find(strcmp({cat.name}, app.ViewADropDown.Value), 1);
    if isempty(k) || ~strcmp(cat(k).space, space)
        appViewItems(app, want, '');
    end
    appStatus(app, [prompt ' (Esc to cancel)']);
    ax = app.ViewAAxes;
    % zoom and pan off first, or the drag zooms instead of drawing
    zoom(app.MainScreen, 'off');
    pan(app.MainScreen, 'off');
    switch shape
        case 'rectangle', roi = drawrectangle(ax, 'Color', 'y');
        case 'line',      roi = drawline(ax, 'Color', 'm');
        case 'polyline',  roi = drawpolyline(ax, 'Color', 'g');
        case 'polygon',   roi = drawpolygon(ax, 'Color', 'c');
        case 'point',     roi = drawpoint(ax, 'Color', 'r');
    end
    pos = [];
    if isvalid(roi)
        pos = roi.Position;
        delete(roi);
    end
    if isempty(pos)
        appStatus(app, 'Cancelled');
        return
    end
    if strcmp(shape, 'rectangle')
        pos = round(pos);
    elseif strcmp(shape, 'polygon')
        pos(end + 1, :) = pos(1, :);
    end
end
