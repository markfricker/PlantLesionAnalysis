function results = buildStandalone(version, varargin)
% buildStandalone  Compile LesionApp into a standalone Windows .exe + installer.
%
%   Needs MATLAB Compiler. End users need no MATLAB licence, only the free
%   MATLAB Runtime R2026b (the installer downloads it if missing).
%   Usage:
%       buildStandalone                         % version from App Details
%       buildStandalone('2.1')
%       buildStandalone('2.1', 'Installer', false)   % .exe only, no installer
%       buildStandalone('2.1', 'Console', true)      % console window (debug)
%       buildStandalone('2.1', 'KeepStaging', true)  % keep the staged files
%
%   The script:
%     1. Updates and checks docs/UserGuide.md (refreshUserGuide), then
%        remakes docs/UserGuide.pdf and .docx from it (exportUserGuide,
%        needs pandoc and XeLaTeX); problems are warnings and never stop
%        the build.
%     2. Stages the same files as buildToolbox (stageLesionApp).
%     3. Compiles LesionApp with every staged folder added as
%        AdditionalFiles, so the folder layout is kept inside the deployed
%        archive: LesionApp.xml beside LesionApp.m, private/ beside the app,
%        configs/ where appProfiles looks for it.
%     4. Packages a web installer (downloads the MATLAB Runtime on demand).
%
%   Output: LesionGUI/release/standalone_v<version>/
%       app/        PlantLesionAnalysis.exe, mccExcludedFiles.log, requiredMCRProducts.txt
%       installer/  PlantLesionAnalysis_v<version>_Installer.exe
%
%   ALWAYS read app/mccExcludedFiles.log after a build: it lists files the
%   compiler refused to ship (functions not supported in deployed mode).

p = inputParser;
p.addParameter('Installer',   true,  @islogical);
p.addParameter('Console',     false, @islogical);
p.addParameter('KeepStaging', false, @islogical);
p.parse(varargin{:});
opt = p.Results;

repoRoot = fileparts(mfilename('fullpath'));
appXml   = fullfile(repoRoot, 'LesionGUI', 'LesionApp.xml');
if nargin < 1 || isempty(version)
    version = readAppDetail(appXml, 'Version', '2.0');
end
version = char(version);
appName = readAppDetail(appXml, 'Name', 'Plant Lesion Analysis');
appSumm = readAppDetail(appXml, 'Summary', 'Leaf lesion analysis');
appDesc = readAppDetail(appXml, 'Description', '');
author  = readAppDetail(appXml, 'Author', 'Mark Fricker');
exeName = 'PlantLesionAnalysis';
vTag    = strrep(version, '.', '');

relDir  = fullfile(repoRoot, 'LesionGUI', 'release');
outRoot = fullfile(relDir, sprintf('standalone_v%s', vTag));
appDir  = fullfile(outRoot, 'app');
instDir = fullfile(outRoot, 'installer');
if isfolder(outRoot), rmdir(outRoot, 's'); end
mkdir(appDir);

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
stageDir = stageLesionApp(relDir);
cleanup  = onCleanup(@() removeStaging(stageDir, opt.KeepStaging));

% demos/ is for users running scripts from MATLAB; there is no MATLAB here.
if isfolder(fullfile(stageDir, 'demos')), rmdir(fullfile(stageDir, 'demos'), 's'); end

%% ---- Additional files -----------------------------------------------------------
% Every staged item except the main app file. Folders are added whole: their
% .m files are compiled and put on the deployed path, other files (xml,
% mat, md) are shipped as data with their relative location kept.
items = dir(stageDir);
items = items(~ismember({items.name}, {'.', '..', 'LesionGUI'}));
addFiles = [fullfile(stageDir, {items.name}), ...
            {fullfile(stageDir, 'LesionGUI', 'LesionApp.xml'), ...
             fullfile(stageDir, 'LesionGUI', 'private')}];

%% ---- Compile --------------------------------------------------------------------
fprintf('Compiling %s %s (this takes several minutes)...\n', appName, version);
appFile   = fullfile(stageDir, 'LesionGUI', 'LesionApp.m');
nameValue = { ...
    'ExecutableName',      exeName, ...
    'ExecutableVersion',   normaliseVersion(version), ...
    'AdditionalFiles',     addFiles, ...
    'AutoDetectDataFiles', true, ...
    'OutputDir',           appDir, ...
    'Verbose',             false};
% Optional .exe icon: drop a PNG here to use one.
iconFile = fullfile(repoRoot, 'LesionGUI', 'LesionApp_icon.png');
if isfile(iconFile)
    nameValue = [nameValue, {'ExecutableIcon', iconFile}];
end
if opt.Console
    results = compiler.build.standaloneApplication(appFile, nameValue{:});
else
    results = compiler.build.standaloneWindowsApplication(appFile, nameValue{:});
end

reportExcluded(appDir);

%% ---- Installer --------------------------------------------------------------------
if opt.Installer
    fprintf('Packaging installer...\n');
    compiler.package.installer(results, ...
        'InstallerName',   sprintf('%s_v%s_Installer', exeName, vTag), ...
        'ApplicationName', appName, ...
        'Version',         normaliseVersion(version, 3), ...
        'AuthorName',      author, ...
        'AuthorCompany',   'University of Oxford', ...
        'Summary',         appSumm, ...
        'Description',     sprintf(['%s. Standalone build (no MATLAB licence needed). ' ...
                           'Requires the MATLAB Runtime R2026b, downloaded by this installer if missing.'], appDesc), ...
        'RuntimeDelivery', 'web', ...
        'OutputDir',       instDir);
end

fprintf('\nDone. Output in:\n  %s\n', outRoot);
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

function v = normaliseVersion(v, n)
% Compiler wants purely numeric dotted versions: '2.1' -> '2.1.0.0'.
if nargin < 2, n = 4; end
parts = regexp(v, '\d+', 'match');
parts = [parts, repmat({'0'}, 1, n)];
v = strjoin(parts(1:n), '.');
end

function reportExcluded(appDir)
% The compiler silently drops files that cannot be deployed and lists them in
% mccExcludedFiles.log: surface that list.
logFile = fullfile(appDir, 'mccExcludedFiles.log');
if isfile(logFile)
    txt = strtrim(fileread(logFile));
    % The log always has a two-line header; only rows after it are exclusions.
    if numel(splitlines(txt)) > 2
        warning('buildStandalone:excluded', ...
            'Files excluded from the standalone build (see %s):\n%s', logFile, txt);
    end
end
prodFile = fullfile(appDir, 'requiredMCRProducts.txt');
if isfile(prodFile)
    fprintf('Runtime product IDs required: %s\n', strtrim(fileread(prodFile)));
end
end

function removeStaging(stageDir, keep)
if keep || ~isfolder(stageDir), return; end
try
    rmdir(stageDir, 's');
catch
    fprintf('  (staging still locked, buildToolbox removes it on its next run: %s)\n', stageDir);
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
