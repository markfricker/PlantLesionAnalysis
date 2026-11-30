%LESION_REFERENCE_HARNESS  Build the Phase 0 reference outputs from legacy r6.
%
% For each image in the reference set, runs the unmodified legacy GUI
% (legacy/Mgpathv1r6.m) headless with that image's saved parameters
% (debug/lesionLegacyRun) and saves the result to tests/reference/.
% The refactored pipeline in core/ is later tested against these files.
%
% Reference set: put each image in referenceDir together with its
% parameters, saved by lesionParameterSave as <image name>_parameters.mat
% (crop and colour-reference rectangles, thresholds, edits...). An image
% without a parameter file runs on the profile / factory defaults.
%
% Run section by section, or top to bottom under matlab -batch:
%   matlab -batch "openProject('<this project>'); lesion_reference_harness"
%
% Same role as AnalyzER's debug/*_debug_harness.m scripts.

proj = currentProject;
root = proj.RootFolder;

%% 1. Settings
referenceDir = fullfile(root, 'tests', 'reference', 'images');   % images + <name>_parameters.mat
outDir       = fullfile(root, 'tests', 'reference');
profile      = '';            % optional configs/*.mat applied under each image's own parameters
checkRepeat  = true;          % run each image twice and confirm identical output

%% 2. Synthetic smoke-test image (used when the reference set is empty)
if ~isfolder(referenceDir), mkdir(referenceDir); end
files = [dir(fullfile(referenceDir, '*.tif')); dir(fullfile(referenceDir, '*.png')); ...
         dir(fullfile(referenceDir, '*.jpg'))];
if isempty(files)
    fprintf('No reference images in %s: using a synthetic scan.\n', referenceDir);
    makeSyntheticLeafScan(fullfile(referenceDir, 'synthetic01.png'));
    p = lesionParameterSchema();
    p.process.main.reference.backRoi = [5 5 30 30];          % white corner of the synthetic scan
    lesionParameterSave(fullfile(referenceDir, 'synthetic01_parameters.mat'), p);
    files = dir(fullfile(referenceDir, 'synthetic01.png'));
end

%% 3. Run the legacy program on every image
logFile = fullfile(root, 'debug', 'harness_logs', ...
    ['reference_' char(datetime('now', 'Format', 'yyyyMMdd_HHmmss')) '.txt']);
diary(logFile);
summary = table();
for k = 1:numel(files)
    imageFile = fullfile(files(k).folder, files(k).name);
    [~, name] = fileparts(files(k).name);
    pFile = fullfile(files(k).folder, [name '_parameters.mat']);
    if ~isfile(pFile), pFile = ''; end
    p = lesionParameters(profile, pFile);

    fprintf('\n=== %s ===\n', files(k).name);
    outFile = fullfile(outDir, [name '_r6.mat']);
    ref = lesionLegacyRun(imageFile, p, 'SaveFile', outFile);
    disp(struct2table(ref.steps));

    same = NaN;
    if checkRepeat && isempty(ref.steps(end).error)
        ref2 = lesionLegacyRun(imageFile, p);
        same = isequaln(ref.data, ref2.data);
        fprintf('Repeat run identical: %d\n', same);
    end
    failed = ref.steps(~cellfun(@isempty, {ref.steps.error}));
    summary = [summary; table(string(files(k).name), numel(ref.steps), ...
        string(strjoin({failed.name}, ',')), sum([ref.steps.seconds]), ...
        max([ref.steps.memMB]), same, string(outFile), ...
        'VariableNames', {'Image','Steps','Failed','Seconds','PeakMemMB','Repeatable','Reference'})]; %#ok<AGROW>
end
disp(summary);
diary off
