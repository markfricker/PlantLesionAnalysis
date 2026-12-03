function appHueSample(app, event)
%APPHUESAMPLE  Hue histograms of rectangles drawn on the crop (r6 'Sample').
%   Draw rectangles one after another; each one's hue histogram (bins of
%   leaf.colour.hueScale) is added to plot 1 with the yellow and green
%   bands marked, to help set the bands. Esc ends sampling.
%   Scripting: pass an N x 4 list of rectangles as event.

    if ~(appHas(app, 'crop') || appRunTo(app, 'shading'))
        return
    end
    h = app.p.leaf.colour.hueScale;
    bins = h.min:h.increment:h.max;
    ax = app.PlotAxes1;
    cla(ax, 'reset');
    ax.Toolbar.Visible = 'off';
    hold(ax, 'on');
    for v = [app.p.leaf.colour.bands.yellowMin app.p.leaf.colour.bands.yellowMax]
        xline(ax, v, ':', 'Color', [0.8 0.7 0]);
    end
    for v = [app.p.leaf.colour.bands.greenMin app.p.leaf.colour.bands.greenMax]
        xline(ax, v, ':', 'Color', [0 0.6 0]);
    end
    xlim(ax, [h.min h.max]);
    xlabel(ax, 'hue'); ylabel(ax, 'pixels');
    title(ax, 'Hue of sampled areas', 'FontWeight', 'normal');

    scripted = isnumeric(event) && ~isempty(event);
    n = 0;
    while true
        if scripted
            if n >= size(event, 1), break, end
            pos = event(n + 1, :);
        else
            pos = appDraw(app, 'rectangle', 'crop', [], 'Draw a sample area');
            if isempty(pos), break, end
        end
        n = n + 1;
        rows = max(1, pos(2)):min(size(app.r.hsv, 1), pos(2) + pos(4));
        cols = max(1, pos(1)):min(size(app.r.hsv, 2), pos(1) + pos(3));
        hue = app.r.hsv(rows, cols, 1);
        stairs(ax, bins, lesionHistCounts(hue, bins), 'DisplayName', sprintf('sample %d', n));
        legend(ax, 'show', 'Location', 'northeast');
        drawnow
    end
    hold(ax, 'off');
    appStatus(app, sprintf('%d hue samples', n));
end
