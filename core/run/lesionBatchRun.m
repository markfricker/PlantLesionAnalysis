function summary = lesionBatchRun(target, varargin)
%LESIONBATCHRUN  Analyse every scan in a folder (or a list of files), no window.
%   summary = lesionBatchRun(target) runs lesionPipelineRun on target: an
%   image file, a folder (its .tif/.tiff/.png/.jpg files, subfolders
%   included, but not 'results' folders or images named *_overlay,
%   *_leafmask, *_lesionmask, *_clusters, which this function and the
%   app write) or a cell array of files. Each scan uses
%       factory defaults (+) 'Profile' (+) <scan name>_parameters.mat
%   when that file exists beside the scan (it holds the scan's crop and
%   anything else set for it in the app), so the app's saved settings are
%   reproduced exactly.
%
%   Writes, in 'OutputFolder' (default: a 'results' folder in the target
%   folder, or beside the first file):
%     lesion_results_<time>.xlsx  sheets Summary (one row per scan),
%                                 Leaves and Lesions (all scans, with a
%                                 Scan column)
%     <scan>_overlay.png          lesion and leaf outlines on the aligned
%                                 scan ('SaveOverlays', default true)
%     lesion_batch_<time>.txt     log, including any errors
%   A scan that fails is logged and the batch goes on.
%
%   Name-value options:
%     'Profile'       parameter profile .mat (e.g. configs\scan800dpi.mat), '' = none
%     'Parameters'    one parameter file or struct for every scan, used
%                     instead of the per-scan files
%     'OutputFolder'  where results go
%     'SaveOverlays'  true / false
%     'Progress'      function handle called as f(k, n, name) before each
%                     scan (after each, when parallel; the app uses it for
%                     its progress bar)
%     'UseParallel'   true: one scan per worker of a parallel pool (Parallel
%                     Computing Toolbox); 20 reference scans took 71 s with 6
%                     workers against 223 s serially. Each worker needs ~3-5 GB
%                     for an 800 dpi A4 scan, so choose 'Workers' to fit the
%                     memory (e.g. 6 on a 64 GB machine). Default false.
%                     Results are the same except the leaf MeanHue and
%                     MeanColour, which can differ in the last digit (~1e-16):
%                     workers run single-threaded, and MATLAB sums the
%                     millions of pixels of a leaf in a different order on
%                     one thread than on many. Masks, lesions and every
%                     lesion measurement are identical.
%     'Workers'       pool size to start if no pool is open ([] = default)
%
%   summary: Scan, Status, Message, Seconds, Leaves, LeafArea_mm2,
%   Lesions, LesionArea_mm2, LesionPct.
%
%   Works under matlab -batch:
%     matlab -batch "openProject('<project>'); lesionBatchRun('D:\scans', 'Profile', 'configs\scan800dpi.mat')"

    o = inputParser;
    o.addParameter('Profile', '');
    o.addParameter('Parameters', []);
    o.addParameter('OutputFolder', '');
    o.addParameter('SaveOverlays', true);
    o.addParameter('Progress', []);
    o.addParameter('UseParallel', false);
    o.addParameter('Workers', []);
    o.parse(varargin{:});
    o = o.Results;

    files = listScans(target);
    if isempty(files)
        error('lesionBatchRun:noFiles', 'No scans found in %s.', char(string(target)));
    end
    outDir = char(o.OutputFolder);
    if isempty(outDir)
        if isfolder(target)
            outDir = fullfile(char(target), 'results');
        else
            outDir = fullfile(fileparts(files{1}), 'results');
        end
    end
    if ~isfolder(outDir), mkdir(outDir); end
    stamp = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    logFile = fullfile(outDir, ['lesion_batch_' stamp '.txt']);
    fid = fopen(logFile, 'w');
    closeLog = onCleanup(@() fclose(fid));
    say('Batch of %d scans, %s', numel(files), stamp);

    n = numel(files);
    out = cell(n, 1);
    if o.UseParallel
        % one scan per worker; progress comes back through a DataQueue
        if isempty(gcp('nocreate'))
            if isempty(o.Workers), parpool; else, parpool(o.Workers); end
        end
        q = parallel.pool.DataQueue;
        done = 0;
        afterEach(q, @(name) progressDone(name));
        prof = o.Profile; pars = o.Parameters; ov = o.SaveOverlays;
        parfor k = 1:n
            out{k} = processScan(files{k}, prof, pars, ov, outDir);
            send(q, out{k}.row.Scan); %#ok<PFBNS>
        end
    else
        for k = 1:n
            [~, name, ext] = fileparts(files{k});
            if ~isempty(o.Progress)
                o.Progress(k, n, [name ext]);
            end
            out{k} = processScan(files{k}, o.Profile, o.Parameters, o.SaveOverlays, outDir);
            say('%s', out{k}.log);
        end
    end
    if o.UseParallel
        for k = 1:n, say('%s', out{k}.log); end
    end

    rows = cellfun(@(s) s.row, out, 'UniformOutput', false);
    summary = vertcat(rows{:});
    leaves = cellfun(@(s) s.leaves, out, 'UniformOutput', false);
    lesions = cellfun(@(s) s.lesions, out, 'UniformOutput', false);
    leaves = leaves(~cellfun(@isempty, leaves));
    lesions = lesions(~cellfun(@isempty, lesions));

    xlsx = fullfile(outDir, ['lesion_results_' stamp '.xlsx']);
    writetable(summary, xlsx, 'Sheet', 'Summary');
    if ~isempty(leaves)
        writetable(flatten(vertcat(leaves{:})), xlsx, 'Sheet', 'Leaves');
        writetable(vertcat(lesions{:}), xlsx, 'Sheet', 'Lesions');
    end
    say('Results: %s', xlsx);

    function progressDone(name)
        done = done + 1;
        if ~isempty(o.Progress)
            o.Progress(done, n, char(name));
        end
    end

    function say(varargin)
        msg = sprintf(varargin{:});
        fprintf(fid, '%s\n', msg);
        fprintf('%s\n', msg);
    end
end

function s = processScan(file, profile, parameters, saveOverlay, outDir)
% analyse one scan; never errors (a failure is reported in s.row / s.log)
    [folder, name, ext] = fileparts(file);
    row = table(string([name ext]), "done", "", 0, NaN, NaN, NaN, NaN, NaN, ...
        'VariableNames', {'Scan', 'Status', 'Message', 'Seconds', 'Leaves', 'LeafArea_mm2', ...
        'Lesions', 'LesionArea_mm2', 'LesionPct'});
    s = struct('row', row, 'leaves', [], 'lesions', [], 'log', '');
    t0 = tic;
    try
        if isempty(parameters)
            own = fullfile(folder, [name '_parameters.mat']);
            if ~isfile(own), own = ''; end
            p = lesionParameters(profile, own);
        else
            p = lesionParameters(profile, parameters);
        end
        r = lesionPipelineRun(file, p, 'Keep', 'results');
        L = r.leafTable;
        S = r.lesionTable;
        row.Leaves = height(L);
        row.LeafArea_mm2 = sum(L.Area_mm);
        row.Lesions = height(S);
        row.LesionArea_mm2 = sum(S.Area_mm);
        row.LesionPct = 100 * sum(S.Area_mm) / sum(L.Area_mm);
        s.leaves = addScan(L, name);
        s.lesions = addScan(S, name);
        if saveOverlay
            imwrite(lesionOverlayImage(r.cropAligned, r.lesionMask, r.analysisMask), ...
                fullfile(outDir, [name '_overlay.png']));
        end
        row.Seconds = toc(t0);
        s.log = sprintf('%s: done (%.1f s)', name, row.Seconds);
    catch err
        row.Status = "failed";
        row.Message = string(err.message);
        row.Seconds = toc(t0);
        s.log = sprintf('%s FAILED (%.1f s): %s', name, row.Seconds, ...
            getReport(err, 'extended', 'hyperlinks', 'off'));
    end
    s.row = row;
end

function files = listScans(target)
    if iscell(target)
        files = cellfun(@char, target, 'UniformOutput', false);
    elseif isfolder(target)
        d = [];
        for e = {'*.tif', '*.tiff', '*.png', '*.jpg'}
            d = [d; dir(fullfile(char(target), '**', e{1}))]; %#ok<AGROW>
        end
        % not images this function or the app wrote (results folder, exports)
        own = endsWith(erase({d.name}, {'.png', '.tif', '.tiff', '.jpg'}), ...
            {'_overlay', '_leafmask', '_lesionmask', '_clusters'});
        inResults = endsWith({d.folder}, [filesep 'results']);
        d = d(~own & ~inResults);
        files = fullfile({d.folder}, {d.name});
        files = unique(files, 'stable');
    else
        files = {char(target)};
    end
end

function t = addScan(t, name)
    t = [table(repmat(string(name), height(t), 1), 'VariableNames', {'Scan'}) t];
end

function t = flatten(t)
% writetable cannot write the 3-column IDColour into one sheet column nicely
    if ismember('IDColour', t.Properties.VariableNames)
        c = t.IDColour;
        t.IDColour = [];
        t.ColourR = c(:, 1); t.ColourG = c(:, 2); t.ColourB = c(:, 3);
    end
end
