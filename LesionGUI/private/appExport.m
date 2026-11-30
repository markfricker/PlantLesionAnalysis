function appExport(app, what, event)
%APPEXPORT  Export results: 'Excel', 'Images' or 'Workspace'.
%   Excel: one workbook with sheets Summary, Leaves, Lesions and
%   Parameters (every parameter path and value used), so a results file
%   records how it was made.
%   Images: overlay, leaf mask, lesion mask (and clusters if run) as PNG,
%   named after the scan, in a chosen folder.
%   Workspace: lesionResults (app.r) and lesionParams (app.p) in the base
%   workspace.
%   The file / folder can be passed as event (scripting).

    r = app.r;
    if ~appHas(app, 'lesions')
        appAlert(app, 'Run lesion detection first.');
        return
    end
    [~, scan] = fileparts(app.state.imageFile);
    switch what
        case 'Excel'
            if ischar(event) || isstring(event)
                f = char(event);
            else
                [n, d] = uiputfile('*.xlsx', 'Save results', [scan '_results.xlsx']);
                if ~ischar(n), return, end
                f = fullfile(d, n);
            end
            L = r.leafTable;
            S = r.lesionTable;
            summary = table(string(app.state.imageFile), height(L), sum(L.Area_mm), height(S), ...
                sum(S.Area_mm), 100 * sum(S.Area) / sum(L.Area), r.mmPerPixel, ...
                string(char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm'))), ...
                'VariableNames', {'Scan', 'Leaves', 'LeafArea_mm2', 'Lesions', 'LesionArea_mm2', ...
                'LesionPct', 'mmPerPixel', 'Date'});
            if isfile(f), delete(f); end
            writetable(summary, f, 'Sheet', 'Summary');
            writetable(appFlatten(L), f, 'Sheet', 'Leaves');
            writetable(S, f, 'Sheet', 'Lesions');
            writetable(parameterTable(app.p), f, 'Sheet', 'Parameters');
            app.ExportStatusLabel.Text = ['Saved ' f];
        case 'Images'
            if ischar(event) || isstring(event)
                d = char(event);
            else
                d = uigetdir('', 'Folder for the images');
                if ~ischar(d), return, end
            end
            imwrite(lesionOverlayImage(r.cropAligned, r.lesionMask, r.analysisMask), fullfile(d, [scan '_overlay.png']));
            imwrite(r.leafMask, fullfile(d, [scan '_leafmask.png']));
            imwrite(r.lesionMask, fullfile(d, [scan '_lesionmask.png']));
            if isfield(r, 'clusterLabel')
                imwrite(label2rgb(r.clusterLabel, 'lines', 'k'), fullfile(d, [scan '_clusters.png']));
            end
            app.ExportStatusLabel.Text = ['Images saved in ' d];
        case 'Workspace'
            assignin('base', 'lesionResults', r);
            assignin('base', 'lesionParams', app.p);
            app.ExportStatusLabel.Text = 'lesionResults and lesionParams are in the workspace';
    end
    appStatus(app, app.ExportStatusLabel.Text);
end

function t = parameterTable(p)
    paths = lesionParameterLeafPaths(p);
    values = cell(size(paths));
    for k = 1:numel(paths)
        parts = strsplit(paths{k}, '.');
        v = getfield(p, parts{:}); %#ok<GFLD>
        if iscell(v)
            values{k} = sprintf('%d drawn', numel(v));
        elseif ischar(v)
            values{k} = v;
        else
            values{k} = mat2str(v, 6);
        end
    end
    t = table(paths, values, 'VariableNames', {'Parameter', 'Value'});
end
