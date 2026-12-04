function appLoadImage(app, file)
%APPLOADIMAGE  Load a scan and its saved parameters, if any.
%   The scan's own settings (<name>_parameters.mat beside it, written by
%   'Save for scan') are layered on the selected profile, as the batch run
%   does, so reopening a scan restores its crop, rectangles and edits.

    if ~appScoring(app, 'confirmDiscard')            % unsaved hand scores of the last scan
        return
    end
    appStatus(app, ['Loading ' file ' ...']);
    try
        im = imread(file);
    catch err
        appAlert(app, sprintf('Could not read %s:\n%s', file, err.message));
        return
    end
    if size(im, 3) ~= 3
        appAlert(app, 'The scan must be an RGB colour image.');
        return
    end
    if ~isa(im, 'uint8')
        im = im2uint8(im);
    end
    app.r = struct('image', im, 'dpi', lesionImageDpi(file));
    app.state.imageFile = file;
    app.state.done = {};
    app.state.editUndo = {};

    [folder, name, ext] = fileparts(file);
    own = fullfile(folder, [name '_parameters.mat']);
    source = ['Profile: ' app.ProfileDropDown.Value];
    if isfile(own)
        try
            app.p = lesionParameters(app.state.profileFile, own);
            app.state.paramFile = own;
            source = [source ' + saved settings for this scan'];
        catch err
            appAlert(app, sprintf('Saved settings for this scan were not loaded:\n%s', err.message));
            app.p = lesionParameters(app.state.profileFile);
            app.state.paramFile = '';
        end
    else
        app.p = lesionParameters(app.state.profileFile);
        app.state.paramFile = '';
    end

    app.ImageFileLabel.Text = ['Open: ' name ext];
    app.ImageFileLabel.Tooltip = file;
    app.ImageSizeLabel.Text = sprintf('%d x %d pixels', size(im, 2), size(im, 1));
    app.ParametersSourceLabel.Text = source;
    app.MainScreen.Name = ['Plant Lesion Analysis - ' name ext];
    appParamsToControls(app);
    for ax = [app.PlotAxes1 app.PlotAxes2 app.PlotAxes3]
        cla(ax);
    end
    appScoring(app, 'load');
    if appScoring(app, 'active')
        appScoring(app, 'enter');
    else
        appViewItems(app, 'Scan', 'Scan');
    end
    appResults(app);
    appImageList(app, 'loaded', file);
    appStatus(app, sprintf('Loaded %s. %s. Next: crop (Leaves tab), or Run current.', [name ext], source));
end
