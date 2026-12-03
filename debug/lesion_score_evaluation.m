%LESION_SCORE_EVALUATION  Compare the analysis with every hand-scored scan.
%
% Finds every <scan>_scores.mat (the app's Ground Truth tab) under the
% reference images, runs the analysis on each scan with its saved
% parameters (profile + <scan>_parameters.mat) and compares the lesions
% found with the hand scores (lesionScoreEvaluate). This is the yardstick
% for Phase 4: a change to the method should raise F1 (precision and
% recall) on these scans, and the per-cause miss counts show where it
% helps.
%
% Run section by section, or under matlab -batch:
%   matlab -batch "openProject('<this project>'); lesion_score_evaluation"
% Results: debug/harness_logs/scores_<time>.xlsx (Summary, Marks,
% FalsePositives).

proj = currentProject;
root = char(proj.RootFolder);

%% 1. Settings
imageDir  = fullfile(root, 'tests', 'reference', 'images');
profile   = fullfile(root, 'configs', 'scan800dpi.mat');   % r6 baseline
% profile = fullfile(root, 'configs', 'scan800dpi_jpeg.mat');  % + colour smoothing (JPEG scans)
tolerance = 5;          % pixels between a mark and a detected lesion
override  = struct();   % parameter changes to try on top of each scan's own, e.g.
                        % override.lesion.detection.threshold.correlation = 0.1;

%% 2. Evaluate every scored scan
files = dir(fullfile(imageDir, '**', '*_scores.mat'));
if isempty(files)
    error('No hand scores found under %s: score some scans in the app''s Ground Truth tab first.', imageDir);
end
summary = table();
marks = table();
fps = table();
for k = 1:numel(files)
    s = load(fullfile(files(k).folder, files(k).name), 'scores');
    scan = fullfile(files(k).folder, s.scores.scan);
    [~, name] = fileparts(scan);
    own = fullfile(files(k).folder, [name '_parameters.mat']);
    if ~isfile(own), own = ''; end
    p = lesionParameters(profile, own, override);
    fprintf('%s ...\n', name);
    r = lesionPipelineRun(scan, p);
    [sm, pt, fp] = lesionScoreEvaluate(r, p, s.scores, 'Tolerance', tolerance);
    summary = [summary; [table(string(name), 'VariableNames', {'Scan'}), sm]]; %#ok<AGROW>
    marks = [marks; [table(repmat(string(name), height(pt), 1), 'VariableNames', {'Scan'}), pt]]; %#ok<AGROW>
    fps = [fps; [table(repmat(string(name), height(fp), 1), 'VariableNames', {'Scan'}), fp]]; %#ok<AGROW>
    clear r
end

%% 3. Totals
tp = sum(summary.TP); fp = sum(summary.FP); fn = sum(summary.FN);
precision = tp / max(1, tp + fp);
recall = tp / max(1, tp + fn);
fprintf('\n%d scans, %d regions, %d marked lesions\n', height(summary), sum(summary.Regions), sum(summary.Marked));
fprintf('TP %d, FP %d, FN %d: precision %.3f, recall %.3f, F1 %.3f\n', tp, fp, fn, ...
    precision, recall, 2 * precision * recall / max(eps, precision + recall));
fprintf('misses: not on leaf %d, outside analysis %d, merged %d, not detected %d\n', ...
    sum(summary.FNNotOnLeaf), sum(summary.FNOutsideAnalysis), sum(summary.FNMerged), sum(summary.FNNotDetected));
fprintf('healthy leaf points: %d, %d in a detected lesion, %d not on the leaf mask\n', ...
    sum(summary.LeafPoints), sum(summary.LeafInLesion), sum(summary.LeafNotOnLeaf));
fprintf('background points: %d, %d on the leaf mask\n', sum(summary.BackgroundPoints), sum(summary.BackgroundOnLeaf));
pc = @(a, b) 100 * sum(a) / max(1, sum(b));
fprintf('healthy leaf painted: %d px, %.2f%% in a detected lesion, %.2f%% off the leaf mask\n', ...
    sum(summary.LeafStrokePixels), pc(summary.LeafStrokeInLesion, summary.LeafStrokePixels), ...
    pc(summary.LeafStrokeOffLeaf, summary.LeafStrokePixels));
fprintf('background painted: %d px, %.2f%% on the leaf mask\n', sum(summary.BackgroundStrokePixels), ...
    pc(summary.BackgroundStrokeOnLeaf, summary.BackgroundStrokePixels));
disp(summary);

out = fullfile(root, 'debug', 'harness_logs', ['scores_' char(datetime('now', 'Format', 'yyyyMMdd_HHmmss')) '.xlsx']);
writetable(summary, out, 'Sheet', 'Summary');
writetable(removevars(marks, {}), out, 'Sheet', 'Marks');
writetable(fps, out, 'Sheet', 'FalsePositives');
fprintf('Saved %s\n', out);
