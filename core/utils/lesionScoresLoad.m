function scores = lesionScoresLoad(source)
%LESIONSCORESLOAD  Load hand scores of a scan (or make an empty set).
%   scores = lesionScoresLoad(scanFile) loads <scan name>_scores.mat beside
%   the scan, or returns an empty set if there is none.
%   scores = lesionScoresLoad(scoresFile) loads that file.
%   scores = lesionScoresLoad() returns an empty set.
%
%   scores fields (all coordinates in scan pixels, x = column, y = row):
%     scan      scan file name (no folder)
%     regions   N x 4 [x y w h]: areas scored completely - every lesion in
%               them is marked, so detections there without a mark are
%               false positives
%     lesions   table: X, Y (mark), Region (row of regions, 0 = none),
%               Type ('lesion', 'uncertain', or 'leaf' / 'background' for
%               points that are healthy leaf / not leaf), Outline (cell:
%               [] or M x 2 vertices of the lesion's outline)
%     scorer, modified, version
%   Written by tools/lesionScoringTool (lesionScoresSave); compared with
%   the pipeline by lesionScoreEvaluate.

    empty = struct('scan', '', 'regions', zeros(0, 4), ...
        'lesions', table(zeros(0, 1), zeros(0, 1), zeros(0, 1), cell(0, 1), cell(0, 1), ...
            'VariableNames', {'X', 'Y', 'Region', 'Type', 'Outline'}), ...
        'scorer', '', 'modified', '', 'version', 1);
    if nargin == 0 || isempty(source)
        scores = empty;
        return
    end
    source = char(source);
    if ~endsWith(source, '_scores.mat')
        [folder, name] = fileparts(source);
        file = fullfile(folder, [name '_scores.mat']);
        empty.scan = [name, extOf(source)];
    else
        file = source;
    end
    if ~isfile(file)
        scores = empty;
        return
    end
    t = load(file, 'scores');
    scores = t.scores;
end

function e = extOf(f)
    [~, ~, e] = fileparts(f);
end
