function ref = lesionLegacyRun(imageFile, p, varargin)
%LESIONLEGACYRUN  Run the unmodified legacy GUI headless with scripted inputs.
%   ref = lesionLegacyRun(imageFile, p) opens legacy/Mgpathv1r6 invisibly,
%   sets its controls from the parameter struct p (lesionParameters), and
%   presses its buttons in the order a user would:
%
%     load > calibrate > crop > reference > shading > segment > edit >
%     colour > process > lesions > criteria > kmeans
%
%   Steps whose 'use' flag is off (calibrate, shading, edit, criteria,
%   kmeans) or whose rectangles are not set (reference) are skipped.
%   Drawn inputs (rectangles, lines, file names) come from p through the
%   stubs in debug/stubs instead of the mouse; nothing in r6 is changed.
%
%   This is the Phase 0 reference: the refactored code in core/ must
%   reproduce ref.data for the same image and parameters.
%
%   Name-value options:
%     'SaveFile'     .mat file to save ref to ('' = don't save)
%     'StopOnError'  true (default): stop at the first failing step and
%                    return what ran so far, with the error in ref.steps.
%                    false: rethrow the error.
%     'Legacy'       legacy program to run (default 'Mgpathv1r6')
%
%   ref fields:
%     .info    legacy file + SHA-256, MATLAB version, image file, date
%     .p       the parameters used
%     .steps   one row per step run: name, seconds, memMB (MATLAB memory
%              after the step), error message ('' if it ran)
%     .data    struct with one field per step holding the outputs that
%              step produced, copied from r6's handles (see stepFields)
%
%   Timings include r6's own display updates, so they over-state the
%   analysis cost; they are a baseline for comparison, not a profile.
%
%   Example:
%     p = lesionParameters('leaf1_parameters.mat');
%     ref = lesionLegacyRun('D:\scans\leaf1.tif', p, 'SaveFile', 'tests\reference\leaf1_r6.mat');

    opts = inputParser;
    opts.addParameter('SaveFile', '', @(x) ischar(x) || isstring(x));
    opts.addParameter('StopOnError', true, @islogical);
    opts.addParameter('Legacy', 'Mgpathv1r6', @(x) ischar(x) || isstring(x));
    opts.parse(varargin{:});
    o = opts.Results;
    legacyName = char(o.Legacy);

    imageFile = char(imageFile);
    if ~isfile(imageFile)
        error('lesionLegacyRun:noImage', 'Image not found: %s', imageFile);
    end
    imageFile = absolutePath(imageFile);
    checkParameters(p);

    root = fileparts(fileparts(mfilename('fullpath')));
    legacyDir = fullfile(root, 'legacy');
    stubDir = fullfile(root, 'debug', 'stubs');

    % r6 runs from a temporary copy of legacy/ whose private/ folder holds
    % the stand-ins for imrect, gcbo, uigetfile... (debug/stubs/shadow).
    % MATLAB resolves private functions only for code in the parent
    % folder, so r6 gets the stand-ins while MATLAB's own code (e.g. the
    % overview panel, which uses the real imrect) is untouched, and
    % nothing is shadowed for the rest of the session.
    runDir = tempname;
    copyfile(legacyDir, runDir);
    mkdir(fullfile(runDir, 'private'));
    copyfile(fullfile(stubDir, 'shadow', '*.m'), fullfile(runDir, 'private'));

    % Path, folder and temp copy are restored however the run ends (r6's
    % Load does cd).
    oldPath = path;
    oldDir = pwd;
    w = warning('off', 'MATLAB:dispatcher:nameConflict');   % private/gcbo etc. are deliberate
    addpath(runDir);
    addpath(stubDir);                       % lesionStubNext / lesionStubRoi
    warning(w);
    restoreEnv = onCleanup(@() restore(oldPath, oldDir, runDir));

    ref = struct();
    ref.info = struct( ...
        'legacy', legacyName, ...
        'legacyFile', fullfile(legacyDir, [legacyName '.m']), ...
        'legacySha256', fileSha256(fullfile(legacyDir, [legacyName '.m'])), ...
        'matlab', version, ...
        'computer', computer, ...
        'image', imageFile, ...
        'date', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
    ref.p = p;
    ref.steps = struct('name', {}, 'seconds', {}, 'memMB', {}, 'error', {});
    ref.data = struct();

    rng(0, 'twister');                      % kmeans replicates start from random seeds
    setappdata(0, 'lesionStubQueue', {});
    h = feval(legacyName);
    % GUIDE windows are only visible to gcf while one of their callbacks is
    % running; r6 reads and writes its state with guidata(gcf) in many
    % places, so make it visible to gcf throughout, as during a real click.
    set(h, 'Visible', 'off', 'HandleVisibility', 'on');
    setappdata(0, 'lesionStubFigure', h);
    closeFig = onCleanup(@() closeLegacy(h));

    steps = stepList(p);
    for k = 1:numel(steps)
        name = steps{k};
        set(0, 'CurrentFigure', h);
        t0 = tic;
        msg = '';
        try
            runStep(name);
        catch err
            msg = err.message;
            if ~o.StopOnError
                rethrow(err)
            end
        end
        ref.steps(end+1) = struct('name', name, 'seconds', toc(t0), ...
            'memMB', memUsedMB(), 'error', msg);
        if isempty(msg)
            ref.data.(name) = snapshot(name);
        else
            fprintf(2, 'lesionLegacyRun: step ''%s'' failed: %s\n', name, msg);
            break
        end
    end

    leftover = getappdata(0, 'lesionStubQueue');
    if isempty(ref.steps(end).error) && ~isempty(leftover)
        warning('lesionLegacyRun:unused', '%d scripted input(s) were not used.', numel(leftover));
    end

    if strlength(string(o.SaveFile)) > 0
        save(char(o.SaveFile), 'ref', '-v7.3');
    end

    % ------------------------------------------------------------------
    % Steps
    % ------------------------------------------------------------------
    function runStep(name)
        switch name
            case 'load'
                setCheck('chk_rotate', p.file.main.load.rotate);
                queue('file', imageFile);
                click('btn_load');

            case 'calibrate'
                c = p.file.main.calibration;
                queue('line', c.line);
                queue('text', numText(c.lengthMm));
                click('btn_calibrate');

            case 'crop'
                c = p.process.main.crop;
                roi = c.roi;
                if isempty(roi)
                    hd = guidata(h);
                    roi = [1 1 size(hd.input, 2) - 1 size(hd.input, 1) - 1];
                end
                setCheck('chk_subsample', c.subsampleUse);
                setPopup('pop_kernel', c.subsampleKernel);
                queue('rect', roi);
                click('btn_crop');

            case 'reference'
                r = p.process.main.reference;
                buttons = {'backRoi', 'btn_back'; 'leafRoi', 'btn_leaf_ref'; 'lesionRoi', 'btn_lesion_ref'};
                for b = 1:size(buttons, 1)
                    if ~isempty(r.(buttons{b, 1}))
                        queue('rect', r.(buttons{b, 1}));
                        click(buttons{b, 2});
                    end
                end

            case 'shading'
                click('btn_shading');

            case 'segment'
                s = p.leaf.segmentation;
                for c = 1:3
                    cr = s.(sprintf('criterion%d', c));
                    setCheck(sprintf('chk_C%d', c), cr.use);
                    setPopup(sprintf('pop_criteria%d', c), cr.channel);
                    setPopup(sprintf('pop_C%d', c), cr.method);
                    setEdit(sprintf('txt_C%d', c), cr.value);
                end
                setPopup('pop_SD', s.criteria.sdFactor);
                setCheck('chk_area', s.cleanup.minAreaUse);
                setEdit('txt_area', s.cleanup.minArea);
                click('btn_segment');

            case 'edit'
                e = p.leaf.segmentation.edit;
                hd = guidata(h);
                hd.edits = struct('addline', {e.addLine}, 'delline', {e.delLine}, ...
                    'addarea', {e.addArea}, 'delarea', {e.delArea});
                guidata(h, hd);
                setPopup('pop_line_thickness', e.lineThickness);
                click('btn_apply_editmask');

            case 'colour'
                c = p.leaf.colour;
                setEdit('txt_cs_min', c.hueScale.min);
                setEdit('txt_cs_max', c.hueScale.max);
                setEdit('txt_cs_inc', c.hueScale.increment);
                setEdit('txt_T1', c.bands.yellowMin);
                setEdit('txt_T2', c.bands.yellowMax);
                setEdit('txt_T3', c.bands.greenMin);
                setEdit('txt_T4', c.bands.greenMax);
                click('btn_analyse_colour');

            case 'process'
                c = p.leaf.process;
                setCheck('chk_align', c.align.use);
                setCheck('chk_veins', c.veins.use);
                setEdit('txt_border', c.mask.border);
                click('btn_process');

            case 'lesions'
                d = p.lesion.detection;
                setCheck('chk_lesion_H', d.hue.use);
                setCheck('chk_lesion_S', d.saturation.use);
                setCheck('chk_lesion_I', d.intensity.use);
                setPopup('pop_sign_H', d.hue.sign);
                setPopup('pop_sign_S', d.saturation.sign);
                setPopup('pop_sign_I', d.intensity.sign);
                setPopup('pop_scale_min', d.scale.min);
                setPopup('pop_scale_max', d.scale.max);
                setEdit('txt_aspect', d.scale.aspect);
                setEdit('txt_corr_thresh', d.threshold.correlation);
                setEdit('txt_int_thresh', d.threshold.intensity);
                click('btn_lesions');

            case 'criteria'
                c = p.cluster.main.criteria;
                setPopup('pop_criteria', c.method);
                setPopup('pop_criteria_channel', c.channel);
                setPopup('pop_criteria_size', c.size);
                click('btn_criteria');

            case 'kmeans'
                c = p.cluster.main.kmeans;
                setPopup('pop_Kmode', c.mode);
                setPopup('pop_nClust', c.nClusters);
                setPopup('pop_Kdistance', c.distance);
                setPopup('pop_kmeans_sample', c.sampling);
                setCheck('chk_Ch1_C', c.channel1Use);
                setCheck('chk_Ch2_C', c.channel2Use);
                setCheck('chk_Ch3_C', c.channel3Use);
                setCheck('chk_L', c.lesionUse);
                setCheck('chk_C', c.criteriaUse);
                click('btn_kmeans');
        end
    end

    function s = snapshot(name)
        hd = guidata(h);
        s = struct();
        for f = stepFields(name)
            if isfield(hd, f{1})
                v = hd.(f{1});
                if strcmp(f{1}, 'leaf_stats') && isstruct(v)
                    % pixel lists and masks are reproducible from the label image
                    v = rmfield(v, intersect(fieldnames(v), {'PixelIdxList', 'PixelValues', 'Image'}));
                end
                s.(f{1}) = v;
            end
        end
        if strcmp(name, 'segment')
            % thresholds actually used ('auto' / 'bk - SD' write them back to the edit boxes)
            s.thresholdText = arrayfun(@(c) get(hd.(sprintf('txt_C%d', c)), 'String'), 1:3, ...
                'UniformOutput', false);
        end
    end

    % ------------------------------------------------------------------
    % GUI helpers
    % ------------------------------------------------------------------
    function click(tag)
        hd = guidata(h);
        set(0, 'CurrentFigure', h);
        feval(legacyName, [tag '_Callback'], hd.(tag), [], hd);
        drawnow;
    end

    function setPopup(tag, value)
        hd = guidata(h);
        if isnumeric(value)
            value = num2str(value);
        end
        items = cellstr(get(hd.(tag), 'String'));
        idx = find(strcmp(items, value), 1);
        if isempty(idx)
            error('lesionLegacyRun:option', '''%s'' is not an option of %s {%s}.', ...
                value, tag, strjoin(items, ', '));
        end
        set(hd.(tag), 'Value', idx);
    end

    function setCheck(tag, value)
        hd = guidata(h);
        set(hd.(tag), 'Value', double(logical(value)));
    end

    function setEdit(tag, value)
        hd = guidata(h);
        set(hd.(tag), 'String', numText(value));
    end
end

% ======================================================================
function steps = stepList(p)
    steps = {'load'};
    if p.file.main.calibration.use, steps{end+1} = 'calibrate'; end
    steps{end+1} = 'crop';
    r = p.process.main.reference;
    if ~isempty(r.backRoi) || ~isempty(r.leafRoi) || ~isempty(r.lesionRoi)
        steps{end+1} = 'reference';
    end
    if p.process.background.shading.use, steps{end+1} = 'shading'; end
    steps{end+1} = 'segment';
    if p.leaf.segmentation.edit.use, steps{end+1} = 'edit'; end
    steps = [steps, {'colour', 'process', 'lesions'}];
    if p.cluster.main.criteria.use, steps{end+1} = 'criteria'; end
    if p.cluster.main.kmeans.use, steps{end+1} = 'kmeans'; end
end

function f = stepFields(name)
%STEPFIELDS  r6 handles fields each step produces (and the reference keeps).
    switch name
        case 'load',      f = {'nrows', 'ncols', 'nchannels'};
        case 'calibrate', f = {'calib'};
        case 'crop',      f = {'crop', 'HSI', 'newnrows', 'newncols'};
        case 'reference', f = {'colour_ref', 'colour_sd'};
        case 'shading',   f = {'HSI', 'shading'};
        case 'segment',   f = {'segmented'};
        case 'edit',      f = {'segmented'};
        case 'colour',    f = {'leaf_properties', 'leaf_stats', 'freq', 'hbins', 'leaves', 'leavesRGB'};
        case 'process',   f = {'bwaligned', 'cropaligned', 'HSIaligned', 'deveined', 'mask', ...
                               'leaf_properties', 'leaf_stats', 'freq', 'hbins', 'leaves', 'leavesRGB'};
        case 'lesions',   f = {'enhanced', 'lesion_max', 'lesion_size', 'lesions', 'bwlesions', ...
                               'final', 'lesion_properties'};
        case 'criteria',  f = {'local'};
        case 'kmeans',    f = {'kmeans', 'ClassIdx', 'Ccentre', 'RGBkmeans'};
        otherwise,        f = {};
    end
end

function checkParameters(p)
    problems = lesionParameterValidate(p);
    % r6 hard-codes these; it cannot run with any other value.
    defaults = lesionParameterSchema();
    fixed = {'process.background.shading.subsample', 'process.background.shading.erodeSize', ...
        'process.background.shading.smoothSize', 'leaf.segmentation.cleanup.medianSize', ...
        'leaf.colour.maxIntensity.nPixels', 'leaf.process.veins.medianLength', ...
        'leaf.process.veins.smoothSize', 'lesion.detection.scale.step'};
    for k = 1:numel(fixed)
        parts = strsplit(fixed{k}, '.');
        if ~isequal(getfield(p, parts{:}), getfield(defaults, parts{:})) %#ok<GFLD>
            problems{end+1, 1} = sprintf('%s: fixed at %g in r6', fixed{k}, getfield(defaults, parts{:})); %#ok<AGROW,GFLD>
        end
    end
    for c = 1:3
        cr = p.leaf.segmentation.(sprintf('criterion%d', c));
        if cr.use && strcmp(cr.channel, 'area')
            problems{end+1, 1} = sprintf('leaf.segmentation.criterion%d.channel: ''area'' is listed in r6 but not implemented', c); %#ok<AGROW>
        end
    end
    if ~isempty(problems)
        error('lesionLegacyRun:parameters', 'Parameters cannot be run by the legacy GUI:\n  %s', ...
            strjoin(problems, '\n  '));
    end
end

function queue(kind, value)
    q = getappdata(0, 'lesionStubQueue');
    q{end+1} = struct('kind', kind, 'value', value);
    setappdata(0, 'lesionStubQueue', q);
end

function s = numText(v)
%NUMTEXT  Shortest text that str2double turns back into exactly v.
    s = num2str(v);
    if str2double(s) ~= v
        s = sprintf('%.17g', v);
    end
end

function mb = memUsedMB()
    mb = NaN;
    try
        u = memory;
        mb = u.MemUsedMATLAB / 2^20;
    catch
    end
end

function f = absolutePath(f)
    d = dir(f);
    f = fullfile(d.folder, d.name);
end

function h = fileSha256(file)
    md = java.security.MessageDigest.getInstance('SHA-256');
    fid = fopen(file, 'r');
    bytes = fread(fid, Inf, '*uint8');
    fclose(fid);
    md.update(bytes);
    h = lower(reshape(dec2hex(typecast(md.digest(), 'uint8'))', 1, []));
end

function restore(oldPath, oldDir, runDir)
    path(oldPath);
    cd(oldDir);
    if isfolder(runDir)
        rmdir(runDir, 's');
    end
    if isappdata(0, 'lesionStubQueue'), rmappdata(0, 'lesionStubQueue'); end
    if isappdata(0, 'lesionStubFigure'), rmappdata(0, 'lesionStubFigure'); end
end

function closeLegacy(h)
    if isgraphics(h)
        delete(h);
    end
end
