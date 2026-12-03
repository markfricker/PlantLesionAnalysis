function appAction(app, callback, event)
%APPACTION  Handle every button and non-parameter control of LesionApp.
%   appAction(app, callback, event) is called by each one-line callback in
%   LesionApp.m with the callback's name.
%
%   Scripting hook: actions that open a file dialog or wait for drawing
%   accept the answer in place of the event, e.g.
%       app.LoadImageButtonPushed('D:\scans\leaf1.tiff')
%       app.CropDrawButtonPushed([200 900 2100 8300])     % [x y w h]
%       app.EditDelLineButtonPushed([100 100; 600 100])  % vertices

    switch callback
        % ---------------- file -------------------------------------------
        case 'LoadImageButtonPushed'
            f = fileFromEvent(event, @() uigetfile({'*.tif;*.tiff;*.png;*.jpg', 'Scans'}, 'Load a scan'));
            if ~isempty(f), appLoadImage(app, f); end
        case 'RunAllButtonPushed'
            appRunTo(app, 'lesions');

        % ---------------- parameters -------------------------------------------
        case 'ProfileDropDownValueChanged'
            app.state.profileFile = appProfiles(app.ProfileDropDown.Value);
            setParameters(app, lesionParameters(app.state.profileFile, app.state.paramFile), ...
                ['Profile: ' app.ProfileDropDown.Value]);
        case 'ParametersLoadButtonPushed'
            f = fileFromEvent(event, @() uigetfile('*.mat', 'Load parameters'));
            if isempty(f), return, end
            try
                q = lesionParameters(app.state.profileFile, f);
            catch err
                appAlert(app, err.message);
                return
            end
            app.state.paramFile = f;
            setParameters(app, q, ['Loaded: ' shortName(f)]);
        case 'ParametersSaveButtonPushed'
            if isempty(app.state.imageFile)
                appAlert(app, 'Load a scan first: parameters are saved beside it.');
                return
            end
            [folder, name] = fileparts(app.state.imageFile);
            f = fullfile(folder, [name '_parameters.mat']);
            saveParameters(app, f);
        case 'ParametersSaveAsButtonPushed'
            f = fileFromEvent(event, @() uiputfile('*.mat', 'Save parameters as'));
            if ~isempty(f), saveParameters(app, f); end
        case 'ParametersResetButtonPushed'
            app.state.paramFile = '';
            setParameters(app, lesionParameters(app.state.profileFile), ...
                ['Profile: ' app.ProfileDropDown.Value ' (scan settings cleared)']);
        case 'ParametersEditButtonPushed'
            appParameterEditor(app);

        % ---------------- calibration ----------------------------------------------
        case 'CalibrationDrawButtonPushed'
            if ~hasImage(app), return, end
            pos = appDraw(app, 'line', 'scan', event, 'Draw a line of known length on the scan');
            if isempty(pos), return, end
            change(app, struct('file', struct('main', struct('calibration', ...
                struct('use', true, 'line', pos)))), 'crop');
        case 'CalibrationDpiButtonPushed'
            if ~hasImage(app), return, end
            try
                info = imfinfo(app.state.imageFile);
                dpi = info(1).XResolution;
                unit = info(1).ResolutionUnit;
            catch
                dpi = [];
            end
            if isempty(dpi) || ~any(strcmpi(unit, {'Inch', 'Centimeter'}))
                appAlert(app, 'The image has no resolution (dpi) information.');
                return
            end
            mm = 25.4;
            if strcmpi(unit, 'Centimeter'), mm = 10; end
            change(app, struct('file', struct('main', struct('calibration', ...
                struct('use', true, 'line', [1 1; 1 + dpi 1], 'lengthMm', mm)))), 'crop');

        % ---------------- batch -------------------------------------------------------
        case 'BatchFolderButtonPushed'
            f = fileFromEvent(event, @() folderDialog());
            if ~isempty(f)
                app.state.batchFolder = f;
                app.BatchFolderLabel.Text = f;
            end
        case 'BatchOverlayCheckBoxValueChanged'
            % read when the batch runs
        case 'BatchRunButtonPushed'
            appBatch(app);

        % ---------------- crop -------------------------------------------------------
        case 'CropDrawButtonPushed'
            if ~hasImage(app), return, end
            pos = appDraw(app, 'rectangle', 'scan', event, 'Draw the region to analyse');
            if ~isempty(pos), setCrop(app, pos); end
        case 'CropAutoButtonPushed'
            if ~hasImage(app), return, end
            appStatus(app, 'Finding the leaves ...');
            setCrop(app, lesionSuggestCrop(app.state.imageFile));
        case 'CropWholeButtonPushed'
            setCrop(app, []);
        case 'CropRunButtonPushed'
            appRunTo(app, 'shading');

        % ---------------- colour reference -----------------------------------------
        case {'ReferenceBackButtonPushed', 'ReferenceLeafButtonPushed', 'ReferenceLesionButtonPushed'}
            if ~cropDone(app), return, end
            which = struct('ReferenceBackButtonPushed', {{'backRoi', 'a background (paper) area'}}, ...
                'ReferenceLeafButtonPushed', {{'leafRoi', 'healthy leaf'}}, ...
                'ReferenceLesionButtonPushed', {{'lesionRoi', 'a necrotic lesion'}});
            w = which.(callback);
            pos = appDraw(app, 'rectangle', 'crop', event, ['Draw a rectangle on ' w{2}]);
            if isempty(pos), return, end
            change(app, struct('process', struct('main', struct('reference', struct(w{1}, pos)))), 'reference');
            appRunTo(app, 'shading');
        case 'ReferenceClearButtonPushed'
            change(app, struct('process', struct('main', struct('reference', ...
                struct('backRoi', [], 'leafRoi', [], 'lesionRoi', [])))), 'reference');
            if appHas(app, 'crop'), appRunTo(app, 'shading'); end

        % ---------------- segmentation and edits ------------------------------------
        case 'SegmentRunButtonPushed'
            appRunTo(app, 'segment');
        case {'EditAddLineButtonPushed', 'EditDelLineButtonPushed', 'EditAddAreaButtonPushed', 'EditDelAreaButtonPushed'}
            appEdit(app, callback, event);
        case 'EditUndoButtonPushed'
            appEdit(app, 'undo', event);
        case 'EditClearButtonPushed'
            appEdit(app, 'clear', event);
        case 'EditLoadButtonPushed'
            f = fileFromEvent(event, @() uigetfile('*.mat', 'Load an r6 edit mask file'));
            if ~isempty(f), appEdit(app, 'load', f); end

        % ---------------- leaf colour, lesions ---------------------------------------
        case 'HueSampleButtonPushed'
            appHueSample(app, event);
        case 'DetectRunButtonPushed'
            appRunTo(app, 'lesions');
        case 'ProfileToolButtonPushed'
            appProfileTool(app, event);

        % ---------------- results ------------------------------------------------------
        case 'ResultsTableDropDownValueChanged'
            appResults(app);
        case {'PlotLeavesButtonPushed', 'PlotLesionSizeButtonPushed', 'PlotLesionDarkButtonPushed', ...
              'PlotHueButtonPushed'}
            appPlot(app, erase(callback, {'Plot', 'ButtonPushed'}));
        case {'PlotLogCheckBoxValueChanged', 'PlotMmCheckBoxValueChanged'}
            % read when a plot is drawn
        case {'ExportExcelButtonPushed', 'ExportImagesButtonPushed', 'ExportWorkspaceButtonPushed'}
            appExport(app, erase(callback, {'Export', 'ButtonPushed'}), event);

        % ---------------- scoring -------------------------------------------------------
        case 'WorkflowTabGroupSelectionChanged'
            if appScoring(app, 'active')
                appScoring(app, 'enter');
            elseif isequal(event, []) || ~isprop(event, 'OldValue') || isequal(event.OldValue, app.ScoringTab)
                appScoring(app, 'leave');
            end
        case {'ScoreAddRegionButtonPushed', 'ScoreDeleteRegionButtonPushed', 'ScoreShowRegionButtonPushed', ...
              'ScoreWholeButtonPushed', 'ScoreOutlineButtonPushed', 'ScoreEraseButtonPushed', 'ScoreUndoButtonPushed', ...
              'ScoreSaveButtonPushed', 'ScoreEvaluateButtonPushed', 'ScoreRegionListBoxValueChanged', ...
              'ScoreShowCheckBoxValueChanged'}
            appScoring(app, callback, event);

        % ---------------- views ---------------------------------------------------------
        case {'ViewDropDownValueChanged', 'LinkCheckBoxValueChanged'}
            appView(app);
        case 'FitButtonPushed'
            for ax = [app.ViewAAxes app.ViewBAxes]
                if ~isempty(ax.UserData)
                    lesionAxesFill(ax, [0.5 ax.UserData(2) + 0.5], [0.5 ax.UserData(1) + 0.5]);
                end
            end

        otherwise
            error('appAction:unknown', 'No action for callback %s.', callback);
    end
end

% ======================================================================
function f = fileFromEvent(event, dialog)
% a file name passed as the event (scripting), or ask with the dialog
    if ischar(event) || isstring(event)
        f = char(event);
        return
    end
    [name, folder] = dialog();
    f = '';
    if ischar(name)
        f = fullfile(folder, name);
    end
end

function [name, folder] = folderDialog()
    folder = uigetdir('', 'Folder of scans');
    name = '';
    if ischar(folder), name = ''; else, folder = 0; name = 0; end
end

function s = shortName(f)
    [~, n, e] = fileparts(f);
    s = [n e];
end

function ok = hasImage(app)
    ok = isfield(app.r, 'image');
    if ~ok, appAlert(app, 'Load a scan first (File tab).'); end
end

function ok = cropDone(app)
    ok = hasImage(app) && (appHas(app, 'crop') || appRunTo(app, 'crop'));
end

function setCrop(app, roi)
    change(app, struct('process', struct('main', struct('crop', struct('roi', roi)))), 'crop');
    appView(app);
end

function change(app, ov, step)
% apply a sparse parameter change and mark steps out of date
    problems = lesionParameterValidate(ov);
    if ~isempty(problems)
        appAlert(app, strjoin(problems, newline));
        return
    end
    app.p = lesionMergeParamStructsSparse(app.p, ov);
    appParamsToControls(app);
    appInvalidate(app, step);
end

function setParameters(app, q, source)
    app.p = q;
    app.state.done = {};
    appParamsToControls(app);
    app.ParametersSourceLabel.Text = source;
    appStatus(app, [source ' - rerun the steps to apply.']);
    appView(app);
end

function saveParameters(app, f)
    base = lesionParameters(app.state.profileFile);
    try
        ov = lesionParameterSave(f, app.p, base);
    catch err
        appAlert(app, err.message);
        return
    end
    app.state.paramFile = f;
    app.ParametersSourceLabel.Text = ['Saved: ' shortName(f)];
    appStatus(app, sprintf('Saved %d settings that differ from profile ''%s'' to %s', ...
        numel(lesionParameterLeafPaths(ov)), app.ProfileDropDown.Value, f));
end
