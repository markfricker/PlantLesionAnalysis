function appBatch(app)
%APPBATCH  Run lesionBatchRun on the chosen folder with a progress bar.
    if isempty(app.state.batchFolder)
        appAlert(app, 'Choose a folder of scans first.');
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
        summary = lesionBatchRun(app.state.batchFolder, 'Profile', app.state.profileFile, ...
            'SaveOverlays', app.BatchOverlayCheckBox.Value, 'Progress', @progress);
    catch err
        appAlert(app, err.message, err);
        return
    end
    nDone = nnz(summary.Status == "done");
    msg = sprintf('Batch finished: %d of %d scans done; results in %s', nDone, height(summary), ...
        fullfile(app.state.batchFolder, 'results'));
    app.BatchStatusLabel.Text = sprintf('%d of %d done', nDone, height(summary));
    appStatus(app, msg);
    app.ResultsTable.Data = summary;
    app.ResultsTable.ColumnName = summary.Properties.VariableNames;
    app.ResultsCountLabel.Text = 'batch summary';
end
