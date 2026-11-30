function appProfileTool(app, event)
%APPPROFILETOOL  H, S, V profiles through a clicked lesion (r6 lesion 'sample').
%   Click a lesion on the crop: plot 1 shows the area around it (half
%   width 1.5 x the largest lesion scale), plot 2 the H, S, V profile
%   across the leaf (along the row) and plot 3 down the leaf (along the
%   column), to help choose the lesion scales and channels. Click again
%   for another lesion; Esc ends.
%   Scripting: pass an N x 2 list of points as event.

    if ~(appHas(app, 'crop') || appRunTo(app, 'shading'))
        return
    end
    half = round(app.p.lesion.detection.scale.max * 1.5);
    [nr, nc, ~] = size(app.r.crop);
    scripted = isnumeric(event) && ~isempty(event);
    n = 0;
    while true
        if scripted
            if n >= size(event, 1), break, end
            pt = event(n + 1, :);
        else
            pt = appDraw(app, 'point', 'crop', [], 'Click on a lesion');
            if isempty(pt), break, end
        end
        n = n + 1;
        x = round(pt(1));
        y = round(pt(2));
        rows = max(1, y - half):min(nr, y + half);
        cols = max(1, x - half):min(nc, x + half);
        patch = app.r.crop(rows, cols, :);
        hsv = app.r.hsv(rows, cols, :);
        cy = y - rows(1) + 1;
        cx = x - cols(1) + 1;

        ax = [app.PlotAxes1 app.PlotAxes2 app.PlotAxes3];
        for a = ax, cla(a, 'reset'); end
        imshow(patch, 'Parent', ax(1));
        hold(ax(1), 'on');
        plot(ax(1), [1 numel(cols)], [cy cy], 'r:');
        plot(ax(1), [cx cx], [1 numel(rows)], 'b:');
        hold(ax(1), 'off');
        title(ax(1), sprintf('Lesion at (%d, %d)', x, y), 'FontWeight', 'normal');
        plot(ax(2), cols - x, squeeze(hsv(cy, :, :)));
        legend(ax(2), {'H', 'S', 'V'}, 'Location', 'best');
        xlabel(ax(2), 'pixels across the leaf (red line)');
        plot(ax(3), rows - y, squeeze(hsv(:, cx, :)));
        legend(ax(3), {'H', 'S', 'V'}, 'Location', 'best');
        xlabel(ax(3), 'pixels down the leaf (blue line)');
        drawnow
    end
    appStatus(app, sprintf('%d lesion profiles', n));
end
