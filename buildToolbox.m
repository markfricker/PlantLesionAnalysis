function buildToolbox(version)
% buildToolbox  Package LesionApp as a distributable .mltbx toolbox.
%
%   Run from anywhere: the script locates itself.
%   Usage:
%       buildToolbox            % version from App Details (LesionApp.xml)
%       buildToolbox('2.1')
%
%   The script:
%     1. Updates and checks docs/UserGuide.md (refreshUserGuide), then
%        remakes docs/UserGuide.pdf and .docx from it (exportUserGuide,
%        needs pandoc and XeLaTeX); problems are warnings and never stop
%        the build.
%     2. Copies the run-time files into a temporary staging area
%        (stageLesionApp, shared with buildStandalone).
%     3. Adds every staged folder holding .m files to the installed MATLAB
%        path (private/ folders excepted: MATLAB finds them on its own).
%     4. Packages the .mltbx, registers LesionApp under Apps > My Apps, and
%        removes the staging directory.
%
%   Output: LesionGUI/release/PlantLesionAnalysis_v<version>.mltbx
%   Users install it by double-clicking, then start the app from
%   Apps > My Apps or by typing LesionApp.

%% ---- Directories -------------------------------------------------------------
repoRoot = fileparts(mfilename('fullpath'));
appXml   = fullfile(repoRoot, 'LesionGUI', 'LesionApp.xml');
if nargin < 1 || isempty(version)
    version = readAppDetail(appXml, 'Version', '2.0');
end
version = char(version);
fprintf('Building Plant Lesion Analysis %s toolbox\n', version);

outDir  = fullfile(repoRoot, 'LesionGUI', 'release');
outFile = fullfile(outDir, sprintf('PlantLesionAnalysis_v%s.mltbx', strrep(version, '.', '')));

% Toolbox UUID: keep fixed so the Add-On manager treats each build as an
% update to the same toolbox rather than installing a second copy.
TOOLBOX_UUID = 'b3d1c654-4d37-4d2a-98b8-a5138db82ec6';

ensureProjectOpen(repoRoot);   % the dependency check needs the project path

%% ---- User guide ---------------------------------------------------------------
% Update its generated sections (version, settings glossary) and check the
% rest against the code before staging, so the shipped copy is current.
% Then remake the PDF and Word copies from it.
% Problems are reported as a warning; they never stop the build.
addpath(fullfile(repoRoot, 'utils'));
refreshUserGuide(version);
exportUserGuide();

%% ---- Stage ------------------------------------------------------------------
if ~isfolder(outDir), mkdir(outDir); end
stageDir = stageLesionApp(outDir);

%% ---- Installed path -----------------------------------------------------------
allDirs  = strsplit(genpath(stageDir), pathsep);
allDirs  = allDirs(~cellfun('isempty', allDirs));
hasMfile = cellfun(@(d) ~isempty(dir(fullfile(d, '*.m'))), allDirs);
isPriv   = endsWith(allDirs, [filesep 'private']);
pathDirs = allDirs(hasMfile & ~isPriv);
% The Apps-toolstrip icon calls the bare name 'LesionApp', so its folder
% must be on the installed path; keep it explicit.
pathDirs = unique([pathDirs, {fullfile(stageDir, 'LesionGUI')}]);
fprintf('  %d folders go on the installed path.\n', numel(pathDirs));

%% ---- Configure and package ----------------------------------------------------
appName = readAppDetail(appXml, 'Name', 'Plant Lesion Analysis');
appSumm = readAppDetail(appXml, 'Summary', '');
appDesc = readAppDetail(appXml, 'Description', '');
author  = readAppDetail(appXml, 'Author', 'Mark Fricker');

% R2026b has no Description option: the package README takes its place
% (shown in the Add-Ons panel). It must exist before ToolboxOptions scans
% stageDir, or packageToolbox cannot find it among the package files.
readmeFile = fullfile(stageDir, 'README.md');
fid = fopen(readmeFile, 'w', 'n', 'UTF-8');
fprintf(fid, '# %s %s\n\n%s.\n\n', appName, version, appDesc);
fprintf(fid, 'Start it from Apps > My Apps, or type `LesionApp` in the Command Window.\n\n');
fprintf(fid, 'The user guide is in the `docs` folder of the installed toolbox (UserGuide.pdf, UserGuide.docx or UserGuide.md).\n');
fclose(fid);

opts = matlab.addons.toolbox.ToolboxOptions(stageDir, TOOLBOX_UUID);
opts.ToolboxName       = appName;
% R2026b installs .mltbx files as MATLAB packages; PackageName names the
% package and its install folder. No spaces, so set it explicitly.
opts.PackageName       = 'PlantLesionAnalysis';
opts.ToolboxVersion    = version;
opts.AuthorName        = author;
opts.Summary           = appSumm;
opts.Readme            = readmeFile;
opts.ToolboxMatlabPath = pathDirs(:);   % column cell array required
opts.OutputFile        = outFile;
% The plain-text app format (.m + .xml) needs R2026b: older releases
% cannot load the app at all ("Unknown FileType").
opts.MinimumMatlabRelease = 'R2026b';
% Register the app under Apps > My Apps.
opts.AppGalleryFiles   = {fullfile(stageDir, 'LesionGUI', 'LesionApp.m')};

% Optional Add-Ons manager icon: drop a PNG here to use one.
iconFile = fullfile(repoRoot, 'LesionGUI', 'LesionApp_icon.png');
if isfile(iconFile)
    opts.ToolboxImageFile = iconFile;
end

fprintf('Packaging %s...\n', outFile);
matlab.addons.toolbox.packageToolbox(opts);

% ---- Apps toolstrip label + summary -------------------------------------------
% For a plain-text app packageToolbox labels the My Apps entry with the file
% name ('LesionApp') and leaves its summary empty. Patch both from App
% Details: DesktopToolset.xml (older installers) and resources/extensions.json
% (R2026b Package Manager). The toolbox signature covers only
% metadata/systemRequirements.xml, so editing fsroot/ files leaves it valid.
patchMltbx(outFile, { ...
    'label="LesionApp"',   sprintf('label="%s"', xmlEscape(appName)); ...
    '<summary></summary>', sprintf('<summary>%s</summary>', xmlEscape(appSumm))}, ...
    'fsroot/DesktopToolset.xml');
patchMltbx(outFile, { ...
    '"text":"LesionApp"', ['"text":' jsonencode(appName)]; ...
    '"description":""',   ['"description":' jsonencode(appSumm)]}, ...
    'fsroot/resources/extensions.json');

%% ---- Clean up staging ---------------------------------------------------------
% Remove this and any orphaned staging_* folders; skip any MATLAB still locks.
fprintf('Cleaning up staging directories...\n');
for sd = dir(fullfile(outDir, 'staging_*'))'
    sdPath = fullfile(outDir, sd.name);
    try
        rmdir(sdPath, 's');
    catch
        fprintf('  (still locked, removed on the next run: %s)\n', sd.name);
    end
end

fprintf('\nDone. Toolbox written to:\n  %s\n', outFile);
end


% ---- Helpers -----------------------------------------------------------------
function ensureProjectOpen(repoRoot)
try
    isOpen = strcmpi(currentProject().RootFolder, repoRoot);
catch
    isOpen = false;
end
if ~isOpen
    openProject(repoRoot);
end
end

function patchMltbx(mltbxPath, pairs, target)
% Replace each pairs{k,1} with pairs{k,2} inside one file of the .mltbx ZIP,
% in place, using Python's zipfile. Warns if a search string is not found
% (the packager's output format changed). The pairs travel via a UTF-8 JSON
% file, not the command line.
[~, targetName, targetExt] = fileparts(target);
pyExe = getPyExe();
if isempty(pyExe)
    warning('buildToolbox:patch', 'Python not found: My Apps label not patched (%s%s).', targetName, targetExt);
    return
end
tag      = randi(1e8);
pyScript = fullfile(tempdir, sprintf('patch_mltbx_%d.py', tag));
jsFile   = fullfile(tempdir, sprintf('patch_mltbx_%d.json', tag));
fid = fopen(jsFile, 'w', 'n', 'UTF-8');
fprintf(fid, '%s', jsonencode(reshape(pairs.', 1, [])));   % [old1,new1,old2,...]
fclose(fid);
fid = fopen(pyScript, 'w');
fprintf(fid, 'import zipfile, os, sys, json\n');
fprintf(fid, 'mltbx, target = sys.argv[1], sys.argv[3]\n');
fprintf(fid, 'flat = json.load(open(sys.argv[2], encoding="utf-8"))\n');
fprintf(fid, 'pairs = list(zip(flat[0::2], flat[1::2]))\n');
fprintf(fid, 'tmp = mltbx + ".patching"\n');
fprintf(fid, 'if target not in zipfile.ZipFile(mltbx).namelist(): print("NOT FOUND:", target)\n');
fprintf(fid, 'with zipfile.ZipFile(mltbx, "r") as zin, zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as zout:\n');
fprintf(fid, '    for item in zin.infolist():\n');
fprintf(fid, '        data = zin.read(item.filename)\n');
fprintf(fid, '        if item.filename == target:\n');
fprintf(fid, '            for old, new in pairs:\n');
fprintf(fid, '                if old.encode() not in data: print("NOT FOUND:", old)\n');
fprintf(fid, '                data = data.replace(old.encode(), new.encode())\n');
fprintf(fid, '        zout.writestr(item, data)\n');
fprintf(fid, 'os.replace(tmp, mltbx)\n');
fclose(fid);
[rc, out] = system(sprintf('"%s" "%s" "%s" "%s" "%s" 2>&1', pyExe, pyScript, mltbxPath, jsFile, target));
delete(pyScript); delete(jsFile);
if rc ~= 0
    warning('buildToolbox:patch', 'Patching %s%s failed: %s', targetName, targetExt, strtrim(out));
elseif contains(out, 'NOT FOUND')
    warning('buildToolbox:patch', '%s%s did not match the expected text:\n%s', targetName, targetExt, strtrim(out));
else
    fprintf('  Patched My Apps label/summary in %s%s\n', targetName, targetExt);
end
end

function pyExe = getPyExe()
pyExe = '';
try
    pe = pyenv();
    if isfile(pe.Executable), pyExe = char(pe.Executable); return; end
catch
end
for cand = {'python', 'py'}
    [rc, loc] = system(['where ' cand{1} ' 2>nul']);
    if rc == 0
        parts = strsplit(strtrim(loc), newline);
        pyExe = strtrim(parts{1});
        return
    end
end
end

function v = readAppDetail(xmlPath, field, default)
% Read <AppDetails><field> from the plain-text app's .xml; strip the quotes
% App Designer sometimes stores around text values.
v = default;
if ~isfile(xmlPath), return; end
tok = regexp(fileread(xmlPath), ...
    sprintf('<AppDetails>.*?<%s>([^<]*)</%s>', field, field), 'tokens', 'once');
if ~isempty(tok) && ~isempty(strtrim(tok{1}))
    v = strtrim(tok{1});
    if numel(v) >= 2 && v(1) == '''' && v(end) == '''', v = v(2:end-1); end
end
end

function s = xmlEscape(s)
s = strrep(s, '&', '&amp;');
s = strrep(s, '<', '&lt;');
s = strrep(s, '>', '&gt;');
s = strrep(s, '"', '&quot;');
end
