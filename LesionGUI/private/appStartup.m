function appStartup(app)
%APPSTARTUP  Set up the app: parameters, dropdowns, tables, views.

    % centre on screen
    s = get(groot, 'ScreenSize');
    pos = app.MainScreen.Position;
    app.MainScreen.Position = [max(1, round((s(3) - pos(3)) / 2)), max(1, round((s(4) - pos(4)) / 2)), pos(3:4)];

    app.r = struct();
    app.state = struct( ...
        'imageFile', '', ...            % loaded scan
        'paramFile', '', ...            % parameter file the current settings came from
        'profileFile', '', ...          % profile (configs/*.mat) or '' for defaults
        'imageFolder', '', ...          % folder listed in the File tab's 'In folder'
        'done', {{}}, ...               % steps whose results match app.p
        'seconds', struct(), ...        % time of the last run of each step
        'editUndo', {{}}, ...           % previous edit lists, for Undo
        'busy', false);

    % profiles: configs/*.mat beside the project
    app.ProfileDropDown.Items = [{'defaults'}, appProfiles()];
    if any(strcmp(app.ProfileDropDown.Items, 'scan800dpi'))
        app.ProfileDropDown.Value = 'scan800dpi';
    else
        app.ProfileDropDown.Value = 'defaults';
    end
    app.state.profileFile = appProfiles(app.ProfileDropDown.Value);
    app.p = lesionParameters(app.state.profileFile);

    % fixed lists
    app.ResultsTableDropDown.Items = {'Leaves', 'Lesions', 'Steps'};
    app.ViewALayerDropDown.Items = {'all', 'channel 1', 'channel 2', 'channel 3', 'invert'};
    app.ViewBLayerDropDown.Items = app.ViewALayerDropDown.Items;
    app.ReferenceTable.ColumnName = {'', 'R', 'G', 'B', 'H', 'S', 'V'};
    app.ReferenceTable.ColumnWidth = {70, 45, 45, 45, 50, 50, 50};
    app.ReferenceTable.RowName = {};
    app.ResultsTable.RowName = {};
    app.ScoreClickDropDown.Items = {'lesion', 'uncertain', 'healthy leaf (paint)', 'background (paint)', 'delete'};
    app.ScoreClickDropDown.ItemsData = {'lesion', 'uncertain', 'leaf', 'background', 'delete'};
    app.ScoreSummaryTable.RowName = {};
    app.ScoreSummaryTable.ColumnName = {'Measure', 'Value'};
    app.ScoreSummaryTable.ColumnWidth = {250, 'auto'};
    app.MainScreen.WindowKeyPressFcn = @(~, ev) appScoring(app, 'key', ev);   % scoring keys 1-5, Ctrl+Z
    % image views: the axes toolbar (zoom, pan, restore) always shown;
    % plot axes: none (cla 'reset' brings it back, so the plot functions
    % hide it again after each reset)
    for ax = [app.ViewAAxes, app.ViewBAxes]
        axis(ax, 'off');
        ax.Toolbar.Visible = 'on';
        ax.Toolbar.Expanded = 'on';
        disableDefaultInteractivity(ax);
    end
    for ax = [app.PlotAxes1, app.PlotAxes2, app.PlotAxes3]
        ax.Toolbar.Visible = 'off';
    end
    % image lists: a double-click in 'In folder' adds the scan to Selected
    app.ImageInFolderListBox.DoubleClickedFcn = @(~, ~) appImageList(app, 'add', []);
    app.ImageInFolderListBox.ItemsData = {};
    app.ImageSelectedListBox.ItemsData = {};
    app.ImageInFolderListBox.Tooltip = 'Scans in the folder. Highlight some and press >, or double-click one, to add them to Selected.';
    app.ImageSelectedListBox.Tooltip = 'Scans to analyse. Click one to open it; Run all analyses them all.';
    app.ImageAddButton.Tooltip = 'Add the highlighted scans to Selected';
    app.ImageAddAllButton.Tooltip = 'Add every scan in the folder to Selected';
    app.ImageRemoveButton.Tooltip = 'Remove the highlighted scan from Selected';
    app.ImageRemoveAllButton.Tooltip = 'Empty Selected';
    app.RunCurrentButton.Tooltip = 'Run every step, crop to lesions, on the open scan with the settings shown';
    app.RunAllButton.Tooltip = ['Analyse every scan in Selected (profile + each scan''s saved settings) ' ...
        'and write the results to a ''results'' folder beside the first'];
    title(app.PlotAxes1, ''); title(app.PlotAxes2, ''); title(app.PlotAxes3, '');

    appScoring(app, 'load');                        % no scan yet: empty scores
    appParamsToControls(app);
    appViewItems(app);
    app.ParametersSourceLabel.Text = ['Profile: ' app.ProfileDropDown.Value];
    appStatus(app, 'Choose a folder of scans and add them to Selected to start (File tab).');
end
