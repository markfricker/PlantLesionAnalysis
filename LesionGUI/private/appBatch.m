function appBatch(app)
%APPBATCH  Run lesionBatchRun on the Selected images with a progress bar.
%   Results go to a 'results' folder beside the first of them.
    files = app.ImageSelectedListBox.ItemsData;
    if isempty(files)
        appAlert(app, 'Add scans to the Selected list first (File tab: Folder..., then Add or Add all).');
        return
    end
    dlg = [];
    if strcmp(app.MainScreen.Visible, 'on')
        dlg = uiprogressdlg(app.MainScreen, 'Title', 'Batch', 'Cancelable', 'off');
        cleanup = onCleanup(@() delete(dlg));
    end
    function progress(k, n, name)
        msg = sprintf('Scan %d of %d: %s', k, n, name);
        app.BatchStatusLabel.Text = msg;
        appStatus(app, msg);
        if ~isempty(dlg)
            dlg.Value = (k - 1) / n;
            dlg.Message = msg;
        end
    end
    try
        summary = lesionBatchRun(files, 'Profile', app.state.profileFile, ...
            'SaveOverlays', app.BatchOverlayCheckBox.Value, 'Progress', @progress);
    catch err
        appAlert(app, err.message, err);
        return
    end
    nDone = nnz(summary.Status == "done");
    msg = sprintf('Batch finished: %d of %d scans done; results in %s', nDone, height(summary), ...
        fullfile(fileparts(files{1}), 'results'));
    app.BatchStatusLabel.Text = sprintf('%d of %d done', nDone, height(summary));
    appStatus(app, msg);
    app.ResultsTable.Data = summary;
    app.ResultsTable.ColumnName = summary.Properties.VariableNames;
    app.ResultsCountLabel.Text = 'batch summary';
end
