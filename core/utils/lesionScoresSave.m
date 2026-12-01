function file = lesionScoresSave(scanFile, scores)
%LESIONSCORESSAVE  Save hand scores beside the scan as <scan name>_scores.mat.
%   file = lesionScoresSave(scanFile, scores); see lesionScoresLoad for the
%   format. The scores are small (coordinates only) and are meant to be
%   kept in git as the ground truth for Phase 4.

    [folder, name, ext] = fileparts(char(scanFile));
    file = fullfile(folder, [name '_scores.mat']);
    scores.scan = [name ext];
    scores.modified = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
    scores.version = 1;
    save(file, 'scores');
end
