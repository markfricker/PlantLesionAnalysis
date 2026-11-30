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
%                     scan (the app uses it for its progress bar)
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
    summary = table('Size', [n 9], 'VariableTypes', ...
        {'string', 'string', 'string', 'double', 'double', 'double', 'double', 'double', 'double'}, ...
        'VariableNames', {'Scan', 'Status', 'Message', 'Seconds', 'Leaves', 'LeafArea_mm2', ...
        'Lesions', 'LesionArea_mm2', 'LesionPct'});
    summary.Message(:) = "";
    leaves = {};
    lesions = {};
    for k = 1:n
        [folder, name, ext] = fileparts(files{k});
        summary.Scan(k) = string([name ext]);
        if ~isempty(o.Progress)
            o.Progress(k, n, [name ext]);
        end
        t0 = tic;
        try
            if isempty(o.Parameters)
                own = fullfile(folder, [name '_parameters.mat']);
                if ~isfile(own), own = ''; end
                p = lesionParameters(o.Profile, own);
            else
                p = lesionParameters(o.Profile, o.Parameters);
            end
            r = lesionPipelineRun(files{k}, p);
            L = r.leafTable;
            S = r.lesionTable;
            summary.Status(k) = "done";
            summary.Leaves(k) = height(L);
            summary.LeafArea_mm2(k) = sum(L.Area_mm);
            summary.Lesions(k) = height(S);
            summary.LesionArea_mm2(k) = sum(S.Area_mm);
            summary.LesionPct(k) = 100 * sum(S.Area_mm) / sum(L.Area_mm);
            leaves{end+1} = addScan(L, name); %#ok<AGROW>
            lesions{end+1} = addScan(S, name); %#ok<AGROW>
            if o.SaveOverlays
                imwrite(lesionOverlayImage(r.cropAligned, r.lesionMask, r.analysisMask), ...
                    fullfile(outDir, [name '_overlay.png']));
            end
            clear r
        catch err
            summary.Status(k) = "failed";
            summary.Message(k) = string(err.message);
            say('%s FAILED: %s', name, getReport(err, 'extended', 'hyperlinks', 'off'));
        end
        summary.Seconds(k) = toc(t0);
        say('%s: %s (%.1f s)', name, summary.Status(k), summary.Seconds(k));
    end

    xlsx = fullfile(outDir, ['lesion_results_' stamp '.xlsx']);
    writetable(summary, xlsx, 'Sheet', 'Summary');
    if ~isempty(leaves)
        writetable(flatten(vertcat(leaves{:})), xlsx, 'Sheet', 'Leaves');
        writetable(vertcat(lesions{:}), xlsx, 'Sheet', 'Lesions');
    end
    say('Results: %s', xlsx);

    function say(varargin)
        msg = sprintf(varargin{:});
        fprintf(fid, '%s\n', msg);
        fprintf('%s\n', msg);
    end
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
