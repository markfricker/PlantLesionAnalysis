function appBatch(app)
%APPBATCH  Run all: lesionBatchRun on the Selected scans, with a progress bar.
%   Each scan uses the profile plus its own saved settings
%   (<scan>_parameters.mat, from 'Save for scan'). If the open scan's
%   settings have changed since they were saved, the user is asked
%   whether to save them first. Results go to a 'results' folder beside
%   the first scan.
    files = app.ImageSelectedListBox.ItemsData;
    if isempty(files)
        appAlert(app, 'Add scans to the Selected list first (File tab: Folder..., then > or >>).');
        return
    end
    if ~saveOpenScan(app), return, end
    dlg = [];
    if strcmp(app.MainScreen.Visible, 'on')
        dlg = uiprogressdlg(app.MainScreen, 'Title', 'Run all', 'Cancelable', 'off');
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
    msg = sprintf('Run all finished: %d of %d scans done; results in %s', nDone, height(summary), ...
        fullfile(fileparts(files{1}), 'results'));
    app.BatchStatusLabel.Text = sprintf('%d of %d done', nDone, height(summary));
    appStatus(app, msg);
    app.ResultsTable.Data = summary;
    app.ResultsTable.ColumnName = summary.Properties.VariableNames;
    app.ResultsCountLabel.Text = 'batch summary';
end

function ok = saveOpenScan(app)
% If the open scan is in the list and its settings differ from what Run all
% would use for it, offer to save them for it. false = cancelled.
    ok = true;
    f = app.state.imageFile;
    if isempty(f) || ~any(strcmp(app.ImageSelectedListBox.ItemsData, f)) || ...
            ~strcmp(app.MainScreen.Visible, 'on')
        return
    end
    [folder, name, ext] = fileparts(f);
    own = fullfile(folder, [name '_parameters.mat']);
    if isfile(own)
        used = lesionParameters(app.state.profileFile, own);
    else
        used = lesionParameters(app.state.profileFile);
    end
    if isequaln(used, app.p), return, end
    answer = uiconfirm(app.MainScreen, sprintf(['The settings of %s have changed since they were saved. ' ...
        'Run all uses each scan''s saved settings.'], [name ext]), 'Run all', ...
        'Options', {'Save for scan and run', 'Run without saving', 'Cancel'}, ...
        'DefaultOption', 1, 'CancelOption', 3);
    switch answer
        case 'Save for scan and run'
            app.ParametersSaveButtonPushed([]);
        case 'Cancel'
            ok = false;
    end
end
