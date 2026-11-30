function appPlot(app, what)
%APPPLOT  Draw one of the plot sets in the three plot axes.
%   what: 'Leaves', 'LesionSize', 'LesionDark', 'Hue' (r6's colour plots),
%   'Kmeans' (feature scatter plots coloured by cluster).
%   'mm' uses calibrated sizes; 'log' plots log10 of sizes / darkness.

    r = app.r;
    ax = [app.PlotAxes1 app.PlotAxes2 app.PlotAxes3];
    for a = ax, cla(a, 'reset'); end
    useMm = app.PlotMmCheckBox.Value;
    useLog = app.PlotLogCheckBox.Value;
    switch what
        case 'Leaves'
            if ~need(app, 'process'), return, end
            L = r.leafTable;
            col = L.IDColour ./ 255;
            [area, unit] = sizes(L.Area, L.Area_mm, useMm, 2);
            barColour(ax(1), L.ID, area, col);
            labels(ax(1), 'leaf', ['leaf area ' unit], 'Leaf area');
            barColour(ax(2), L.ID, L.MeanHue, col);
            labels(ax(2), 'leaf', 'mean hue', 'Leaf colour');
            barColour(ax(3), L.ID, L.GYRatio, col);
            labels(ax(3), 'leaf', '(green - yellow) / (green + yellow)', 'Green to yellow');

        case 'LesionSize'
            if ~need(app, 'lesions'), return, end
            S = r.lesionTable;
            [area, unit] = sizes(S.Area, S.Area_mm, useMm, 2);
            [major, lu] = sizes(S.MajorAx, S.MajorAx_mm, useMm, 1);
            minor = sizes(S.MinorAx, S.MinorAx_mm, useMm, 1);
            histogram(ax(1), logIf(area, useLog), 40);
            labels(ax(1), logLabel(['lesion area ' unit], useLog), 'lesions', sprintf('%d lesions', height(S)));
            scatter(ax(2), minor, major, 8, 'filled', 'MarkerFaceAlpha', 0.4);
            labels(ax(2), ['minor axis ' lu], ['major axis ' lu], 'Lesion shape');
            counts = accumarray(double(S.Leaf), 1, [height(r.leafTable) 1]);
            bar(ax(3), r.leafTable.ID, counts);
            labels(ax(3), 'leaf', 'lesions', 'Lesions per leaf');

        case 'LesionDark'
            if ~need(app, 'lesions'), return, end
            S = r.lesionTable;
            histogram(ax(1), logIf(S.MaxInt, useLog), 40);
            labels(ax(1), logLabel('max darkness (1 - V)', useLog), 'lesions', 'Darkest point');
            histogram(ax(2), logIf(S.MeanInt, useLog), 40);
            labels(ax(2), logLabel('mean darkness (1 - V)', useLog), 'lesions', 'Mean darkness');
            [area, unit] = sizes(S.Area, S.Area_mm, useMm, 2);
            scatter(ax(3), area, S.MeanInt, 8, 'filled', 'MarkerFaceAlpha', 0.4);
            if useLog, ax(3).XScale = 'log'; end
            labels(ax(3), ['lesion area ' unit], 'mean darkness', 'Darkness vs size');

        case 'Hue'
            if ~need(app, 'process'), return, end
            L = r.leafTable;
            col = L.IDColour ./ 255;
            ax(1).ColorOrder = col;
            hold(ax(1), 'on');
            stairs(ax(1), r.hueBins, r.hueHistogram);
            bandLines(ax(1), app.p.leaf.colour.bands);
            hold(ax(1), 'off');
            xlim(ax(1), [min(r.hueBins) max(r.hueBins)]);
            labels(ax(1), 'hue', 'pixels', 'Hue histogram per leaf');
            scatterIds(ax(2), L.MeanColour, L.Skew, col, L.ID);
            labels(ax(2), 'mean hue', 'skewness (of histogram)', '');
            scatterIds(ax(3), L.ModeColour, L.Kurtosis, col, L.ID);
            labels(ax(3), 'modal hue', 'kurtosis (of histogram)', '');

        case 'Kmeans'
            if ~isfield(r, 'clusterFeatures')
                appAlert(app, 'Run k-means first (Cluster tab).');
                return
            end
            f = r.clusterFeatures.channels;
            idx = r.classIdx;
            pick = 1:max(1, floor(numel(idx) / 20000)):numel(idx);     % keep plots light
            names = struct('RGB', {{'R', 'G', 'B'}}, 'HSI', {{'H', 'S', 'V'}}, ...
                'enhanced', {{'1 - H', 'S', '1 - V'}});
            n = names.(app.p.cluster.main.kmeans.mode);
            pairs = [1 3; 1 2; 2 3];
            cmap = lines(max(idx));
            for k = 1:3
                scatter(ax(k), f(pick, pairs(k, 1)), f(pick, pairs(k, 2)), 4, cmap(idx(pick), :), 'filled');
                labels(ax(k), n{pairs(k, 1)}, n{pairs(k, 2)}, '');
            end
            title(ax(1), sprintf('%d clusters', max(idx)));
    end
end

function ok = need(app, step)
    ok = appHas(app, step);
    if ~ok, appAlert(app, sprintf('Run the analysis up to ''%s'' first.', step)); end
end

function [v, unit] = sizes(px, mm, useMm, power)
    if useMm
        v = mm;
        unit = '(mm)';
        if power == 2, unit = '(mm^2)'; end
    else
        v = px;
        unit = '(pixels)';
    end
end

function v = logIf(v, useLog)
    if useLog, v = log10(double(v)); end
end

function s = logLabel(s, useLog)
    if useLog, s = ['log_{10} ' s]; end
end

function labels(ax, x, y, t)
    xlabel(ax, x);
    ylabel(ax, y);
    title(ax, t, 'FontWeight', 'normal');
end

function barColour(ax, x, y, col)
    b = bar(ax, x, y, 'FaceColor', 'flat');
    b.CData = col;
    xlim(ax, [0 numel(x) + 1]);
end

function bandLines(ax, b)
    for v = [b.yellowMin b.yellowMax]
        xline(ax, v, ':', 'Color', [0.8 0.7 0]);
    end
    for v = [b.greenMin b.greenMax]
        xline(ax, v, ':', 'Color', [0 0.6 0]);
    end
end

function scatterIds(ax, x, y, col, id)
    scatter(ax, x, y, 50, col, 'filled', 'MarkerEdgeColor', 'k');
    text(ax, x, y, "  " + string(id), 'FontSize', 8);
end
