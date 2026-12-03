function stageDir = stageLesionApp(outDir)
% stageLesionApp  Copy everything LesionApp needs at run time into a staging tree.
%
%   stageDir = stageLesionApp(outDir)
%
%   Shared by buildToolbox (.mltbx) and buildStandalone (.exe), so both
%   distributions ship exactly the same files. The staging tree is
%   outDir/staging_<timestamp>/ and keeps the repository layout, because
%   relative paths matter:
%     - LesionGUI/private/ must sit beside LesionApp.m (private functions
%       are only visible to files in the parent folder);
%     - LesionApp.xml is loaded relative to LesionApp.m (AppConfigFilename);
%     - appProfiles finds configs/ two folders above LesionGUI/private.
%
%     LesionGUI/  LesionApp.m, LesionApp.xml, private/
%     core/  configs/  demos/  docs/  README.md  LICENSE
%
%   Development-only folders (tests/, debug/, legacy/, utils/, resources/)
%   are not staged. LesionApp uses only this repository's code and MATLAB
%   toolboxes, so no sibling repository is staged. The caller removes the
%   staging directory.

repoRoot = fileparts(mfilename('fullpath'));

% A unique staging subdirectory each run, so we never collide with a
% directory MATLAB still has locked from a previous build.
stageDir = fullfile(outDir, sprintf('staging_%s', char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'))));
fprintf('Creating staging directory: %s\n', stageDir);
mkdir(stageDir);

% --- App (plain-text App Designer format: .m code + .xml layout) -------------
cpfile(fullfile(repoRoot, 'LesionGUI', 'LesionApp.m'),   fullfile(stageDir, 'LesionGUI', 'LesionApp.m'));
cpfile(fullfile(repoRoot, 'LesionGUI', 'LesionApp.xml'), fullfile(stageDir, 'LesionGUI', 'LesionApp.xml'));
cpdir (fullfile(repoRoot, 'LesionGUI', 'private'),       fullfile(stageDir, 'LesionGUI', 'private'));

% --- Processing code, parameter profiles, examples, documentation ------------
for d = {'core', 'configs', 'demos', 'docs'}
    cpdir(fullfile(repoRoot, d{1}), fullfile(stageDir, d{1}));
end
cpfile(fullfile(repoRoot, 'LICENSE'), fullfile(stageDir, 'LICENSE'));

% --- Editor leftovers ----------------------------------------------------------
junk = [dir(fullfile(stageDir, '**', '*.asv')); dir(fullfile(stageDir, '**', '*.m~'))];
for k = 1:numel(junk)
    delete(fullfile(junk(k).folder, junk(k).name));
end

% --- Check nothing outside the staged folders is reached ----------------------
checkDependencies(repoRoot);
end


% ---- Helpers -----------------------------------------------------------------
function cpfile(src, dst)
% Copy a single file; warn if missing.
if ~isfile(src)
    warning('stageLesionApp:missing', 'File not found, skipping: %s', src);
    return
end
if ~isfolder(fileparts(dst)), mkdir(fileparts(dst)); end
copyfile(src, dst);
end

function cpdir(src, dst)
% Copy a directory tree with robocopy (reliable with long Windows paths).
if ~isfolder(src)
    warning('stageLesionApp:missing', 'Directory not found, skipping: %s', src);
    return
end
cmd = sprintf('robocopy "%s" "%s" /E /XD .git .claude /XF nul /NFL /NDL /NJH /NJS /nc /ns /np > NUL', src, dst);
rc  = system(cmd);
% robocopy exit codes 0-7 are informational, 8+ are failures
if rc >= 8
    error('stageLesionApp:copy', 'robocopy failed (exit %d) copying:\n  %s\n-> %s', rc, src, dst);
end
end

function checkDependencies(repoRoot)
% Warn if the app reaches a file that the staging does not copy (e.g. a new
% call into a sibling repository or into debug/ or utils/).
fprintf('Checking dependencies...\n');
seeds = {fullfile(repoRoot, 'LesionGUI', 'LesionApp.m')};
for d = {fullfile('LesionGUI', 'private'), 'core'}
    f = dir(fullfile(repoRoot, d{1}, '**', '*.m'));
    seeds = [seeds, fullfile({f.folder}, {f.name})]; %#ok<AGROW>
end
used = string(matlab.codetools.requiredFilesAndProducts(seeds));
staged = fullfile(repoRoot, {'LesionGUI', 'core', 'configs', 'demos', 'docs'});
inside = false(size(used));
for k = 1:numel(staged)
    inside = inside | startsWith(lower(used), lower(string(staged{k}) + filesep));
end
outside = used(~inside);
if ~isempty(outside)
    warning('stageLesionApp:unstagedDependency', ...
        'LesionApp reaches files that are not staged:\n  %s', strjoin(outside, '\n  '));
end
end
