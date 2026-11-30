function appResults(app)
%APPRESULTS  Show the chosen results table (Results tab).
    r = app.r;
    t = table();
    switch app.ResultsTableDropDown.Value
        case 'Leaves'
            if isfield(r, 'leafTable') && appHas(app, 'process')
                t = appFlatten(r.leafTable);
            end
        case 'Lesions'
            if isfield(r, 'lesionTable') && appHas(app, 'lesions')
                t = r.lesionTable;
            end
        case 'Steps'
            s = fieldnames(app.state.seconds);
            t = table(s, cellfun(@(f) app.state.seconds.(f), s), ismember(s, app.state.done), ...
                'VariableNames', {'Step', 'Seconds', 'UpToDate'});
    end
    if isempty(t)
        app.ResultsTable.Data = table();
        app.ResultsCountLabel.Text = 'not run yet';
        return
    end
    app.ResultsTable.Data = t;
    app.ResultsTable.ColumnName = t.Properties.VariableNames;
    app.ResultsCountLabel.Text = sprintf('%d rows', height(t));
end
