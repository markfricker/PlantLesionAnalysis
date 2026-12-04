function issues = refreshUserGuide(version, varargin)
% refreshUserGuide  Bring docs/UserGuide.md in step with the code.
%
%   issues = refreshUserGuide('2.0')
%   issues = refreshUserGuide('2.0', 'Write', false)   % check only
%
%   Run by buildToolbox and buildStandalone before staging, so the guide
%   that ships is the updated one.
%
%   Updates (text between <!-- BEGIN GENERATED: name --> and
%   <!-- END GENERATED: name --> markers; everything else is hand-written
%   and left alone):
%     version    the version line under the title (App Details version)
%     settings   the glossary table: every parameter in
%                lesionParameterSchema with its control on the tabs
%                (appBindings + the label beside it in LesionApp.xml),
%                default and allowed values (lesionParameterSchemaMeta)
%
%   Checks (reported, not fixed: they need a person to rewrite prose):
%     columns    §7 documents every Leaves / Lesions table column the
%                pipeline produces (run on a synthetic scan), and no others
%     toolboxes  §2 names every toolbox the app's code needs
%     controls   every button and tick box in LesionApp.xml is mentioned
%     links      Contents links match headings; linked and quoted files
%                exist; every configs/ profile is mentioned
%
%   Returns the issues found (string array; empty when the guide is
%   current) and warns once with the list. Never errors, so a build is not
%   lost to the docs. Commit the updated guide with the release.

p = inputParser;
p.addParameter('Write', true, @islogical);
p.parse(varargin{:});
doWrite = p.Results.Write;

repoRoot  = fileparts(fileparts(mfilename('fullpath')));
guideFile = fullfile(repoRoot, 'docs', 'UserGuide.md');
appXml    = fullfile(repoRoot, 'LesionGUI', 'LesionApp.xml');
version   = char(version);
issues    = strings(0, 1);

fprintf('Refreshing the user guide for v%s...\n', version);
txt  = fileread(guideFile);
orig = txt;

%% ---- Generated sections ---------------------------------------------------------
[txt, issues] = runPart(@() replaceBlock(txt, 'version', sprintf( ...
    '*Version %s. Needs MATLAB R2026b or later.*', version)), txt, issues, 'version line');
[txt, issues] = runPart(@() replaceBlock(txt, 'settings', settingsTable(repoRoot, appXml)), ...
    txt, issues, 'settings glossary');

if ~strcmp(txt, orig)
    if doWrite
        fid = fopen(guideFile, 'w', 'n', 'UTF-8');
        fwrite(fid, unicode2native(txt, 'UTF-8'));
        fclose(fid);
        fprintf('  Updated %s\n', guideFile);
    else
        issues(end+1, 1) = "Generated sections are out of date (run refreshUserGuide with 'Write', true).";
    end
else
    fprintf('  Generated sections already current.\n');
end

%% ---- Checks -----------------------------------------------------------------------
checks = {@checkColumns, @checkToolboxes, @checkControls, @checkLinks};
names  = {'results columns', 'toolboxes', 'controls', 'links'};
for k = 1:numel(checks)
    try
        issues = [issues; checks{k}(txt, repoRoot, appXml)]; %#ok<AGROW>
    catch me
        issues(end+1, 1) = sprintf('Could not check %s: %s', names{k}, me.message); %#ok<AGROW>
    end
end

if isempty(issues)
    fprintf('  User guide checks passed.\n');
else
    warning('refreshUserGuide:issues', 'The user guide needs attention (%s):\n  - %s', ...
        guideFile, strjoin(issues, sprintf('\n  - ')));
end
if nargout == 0, clear issues; end
end


%% =================================================================================
%  Generated sections
%  =================================================================================
function [txt, issues] = runPart(fn, txt, issues, what)
try
    [txt, msg] = fn();
    if strlength(msg) > 0, issues(end+1, 1) = msg; end
catch me
    issues(end+1, 1) = sprintf('Could not update the %s: %s', what, me.message);
end
end

function [txt, msg] = replaceBlock(txt, name, body)
% Replace the text between the BEGIN/END GENERATED markers for name.
msg = "";
b = sprintf('<!-- BEGIN GENERATED: %s', name);
e = sprintf('<!-- END GENERATED: %s -->', name);
i1 = strfind(txt, b);
i2 = strfind(txt, e);
if isscalar(i1) && isscalar(i2) && i2 > i1
    head = txt(1:i1-1);
    r = strfind(txt(i1:end), '-->');
    endOfBegin = i1 + r(1) + 1;                        % index of the '>' of the BEGIN marker
    txt = [head txt(i1:endOfBegin) newline body newline txt(i2:end)];
else
    msg = sprintf('Markers for the generated "%s" section not found (or not once each).', name);
end
end

function t = settingsTable(repoRoot, appXml)
% Markdown table of every parameter: path, control, default, allowed values.
s     = lesionParameterSchema();
meta  = lesionParameterSchemaMeta();
paths = lesionParameterLeafPaths(s);
ctrl  = controlLabels(repoRoot, appXml);

% Parameters set some other way than a bound control.
special = containers.Map( ...
    {'file.main.calibration.source', 'leaf.segmentation.edit.use'}, ...
    {'Calibration: Draw line / From image dpi', 'set by editing the leaf mask'});

rows = cell(numel(paths), 1);
for k = 1:numel(paths)
    pth = paths{k};
    parts = strsplit(pth, '.');
    v = getfield(s, parts{:}); %#ok<GFLD>
    e = lesionParameterMetaResolve(meta, pth, v);
    if isKey(ctrl, pth)
        c = ctrl(pth);
    elseif isKey(special, pth)
        c = special(pth);
    elseif any(strcmp(e.type, {'roi', 'polylines'}))
        c = 'drawn in view A';
    else
        c = '*Edit all...* only';
    end
    rows{k} = sprintf('| `%s` | %s | %s | %s |', pth, c, formatValue(v, e), formatAllowed(e));
end
t = strjoin([{'| Setting | Control | Default | Allowed |', '|---|---|---|---|'}, rows'], newline);
end

function m = controlLabels(repoRoot, appXml)
% Map parameter path -> 'Panel: Label' for each control in appBindings.
% appBindings is private to LesionGUI: run a renamed copy of it.
tmpDir = tempname;
mkdir(tmpDir);
src = fileread(fullfile(repoRoot, 'LesionGUI', 'private', 'appBindings.m'));
fid = fopen(fullfile(tmpDir, 'appBindingsForGuide.m'), 'w', 'n', 'UTF-8');
fwrite(fid, unicode2native(regexprep(src, '\<appBindings\>', 'appBindingsForGuide', 'once'), 'UTF-8'));
fclose(fid);
addpath(tmpDir);
restore = onCleanup(@() cleanTmp(tmpDir));
b = appBindingsForGuide();
clear restore

ui = readLayout(appXml);
m = containers.Map('KeyType', 'char', 'ValueType', 'char');
for k = 1:size(b, 1)
    i = find(strcmp({ui.name}, b{k, 1}), 1);
    if isempty(i), continue; end
    lab = ui(i).text;
    if isempty(lab)
        % nearest text (a Label or a tick box) to the left on the same row
        same = find(ismember({ui.type}, {'Label', 'CheckBox'}) & ~cellfun('isempty', {ui.text}) ...
            & [ui.parent] == ui(i).parent);
        best = []; bestX = -Inf;
        for j = same
            if abs(ui(j).pos(2) - ui(i).pos(2)) <= 6 && ui(j).pos(1) < ui(i).pos(1) && ui(j).pos(1) > bestX
                best = j; bestX = ui(j).pos(1);
            end
        end
        if isempty(best)
            % else a column heading above it (control grids)
            cx = ui(i).pos(1) + ui(i).pos(3) / 2;
            bestY = Inf;
            for j = same
                if strcmp(ui(j).type, 'Label') && ui(j).pos(2) > ui(i).pos(2) && ui(j).pos(2) < bestY ...
                        && cx >= ui(j).pos(1) - 5 && cx <= ui(j).pos(1) + ui(j).pos(3) + 5
                    best = j; bestY = ui(j).pos(2);
                end
            end
        end
        if ~isempty(best), lab = ui(best).text; end
    end
    if isempty(lab), lab = b{k, 1}; end
    panel = ui(i).panel;
    if ~isempty(panel)
        m(b{k, 2}) = sprintf('%s: %s', panel, lab);
    else
        m(b{k, 2}) = lab;
    end
end
end

function cleanTmp(d)
rmpath(d);
rmdir(d, 's');
end

function ui = readLayout(appXml)
% Flat list of named components: type, name, Text, Position, parent index
% and the title of the nearest enclosing panel/tab.
doc = xmlread(appXml);
ui = struct('type', {}, 'name', {}, 'text', {}, 'pos', {}, 'parent', {}, 'panel', {});
walk(doc.getDocumentElement(), 0, '');
    function walk(node, parentIdx, panel)
        kids = node.getChildNodes();
        for n = 0:kids.getLength()-1
            c = kids.item(n);
            if c.getNodeType() ~= c.ELEMENT_NODE, continue; end
            nm = char(c.getAttribute('name'));
            if isempty(nm)
                walk(c, parentIdx, panel);   % property element or wrapper
                continue
            end
            u.type   = char(c.getTagName());
            u.name   = nm;
            u.text   = unquote(childText(c, 'Text'));
            u.pos    = str2num(childText(c, 'Position')); %#ok<ST2NM>
            if numel(u.pos) < 4, u.pos = [0 0 0 0]; end
            u.parent = parentIdx;
            u.panel  = panel;
            ui(end+1) = u; %#ok<AGROW>
            title = unquote(childText(c, 'Title'));
            if isempty(title), title = panel; end
            walk(c, numel(ui), title);
        end
    end
end

function s = childText(node, tag)
s = '';
kids = node.getChildNodes();
for n = 0:kids.getLength()-1
    c = kids.item(n);
    if c.getNodeType() == c.ELEMENT_NODE && strcmp(char(c.getTagName()), tag)
        s = strtrim(char(c.getTextContent()));
        return
    end
end
end

function s = unquote(s)
if numel(s) >= 2 && s(1) == '''' && s(end) == ''''
    s = strrep(s(2:end-1), '''''', '''');
end
end

function s = formatValue(v, e)
if strcmp(e.type, 'logical') || islogical(v)
    if v, s = 'on'; else, s = 'off'; end
elseif isempty(v)
    s = 'none';
elseif ischar(v) || isstring(v)
    s = sprintf('`%s`', v);
elseif isnumeric(v) && isscalar(v)
    s = num2str(v);
elseif isnumeric(v)
    s = mat2str(v);
else
    s = class(v);
end
end

function s = formatAllowed(e)
switch e.type
    case 'logical'
        s = 'on / off';
    case 'enum'
        s = strjoin(strcat('`', cellstr(e.options), '`'), ', ');
    case {'roi', 'polylines'}
        s = 'drawn';
    case 'numeric'
        lo = e.min; hi = e.max;
        if isempty(lo) && isempty(hi)
            s = 'any number';
        elseif isempty(hi) || isinf(hi)
            s = sprintf('≥ %s', num2str(lo));
        elseif isempty(lo)
            s = sprintf('≤ %s', num2str(hi));
        else
            s = sprintf('%s–%s', num2str(lo), num2str(hi));
        end
        if strcmp(e.class, 'integer'), s = [s ', whole']; end
    otherwise
        s = 'text';
end
end


%% =================================================================================
%  Checks
%  =================================================================================
function issues = checkColumns(txt, ~, ~)
% §7 tables against the columns the pipeline produces.
issues = strings(0, 1);
r = lesionPipelineRun(makeSyntheticLeafScan(''), lesionParameters());
sec = section(txt, '## 7.', '## 8.');
tables = {'Leaves', r.leafTable; 'Lesions', r.lesionTable};
for k = 1:size(tables, 1)
    part = section(sec, sprintf('### %s table', tables{k, 1}), '###');
    documented = documentedNames(part);
    actual = tables{k, 2}.Properties.VariableNames;
    missing = setdiff(actual, documented, 'stable');
    extra   = setdiff(documented, actual, 'stable');
    if ~isempty(missing)
        issues(end+1, 1) = sprintf('Section 7 %s table: columns not documented: %s', ...
            tables{k, 1}, strjoin(missing, ', ')); %#ok<AGROW>
    end
    if ~isempty(extra)
        issues(end+1, 1) = sprintf('Section 7 %s table: documented columns that no longer exist: %s', ...
            tables{k, 1}, strjoin(extra, ', ')); %#ok<AGROW>
    end
end
end

function names = documentedNames(part)
% Column names quoted in the first cell of each table row, with the guide's
% shorthands expanded: `Max/Mean/MinRed`, `...Green` (same prefixes),
% `MajorAx(_mm)` (with and without _mm).
names = {};
prefixes = {''};
rows = regexp(part, '^\|([^|]*)\|', 'tokens', 'lineanchors');
for r = 1:numel(rows)
    for tok = regexp(rows{r}{1}, '`([^`]+)`', 'tokens')
        t = tok{1}{1};
        if startsWith(t, '...')
            base = t(4:end);
            forms = strcat(prefixes, base);
        else
            m = regexp(t, '^((?:[A-Z][a-z]*/)+[A-Z][a-z]*)([A-Z]\w*)$', 'tokens', 'once');
            if ~isempty(m)
                prefixes = strsplit(m{1}, '/');
                forms = strcat(prefixes, m{2});
            else
                prefixes = {''};
                forms = {t};
            end
        end
        for f = forms
            o = regexp(f{1}, '^(\w+)\((_\w+)\)$', 'tokens', 'once');
            if isempty(o)
                names{end+1} = f{1}; %#ok<AGROW>
            else
                names = [names, o(1), {[o{1} o{2}]}]; %#ok<AGROW>
            end
        end
    end
end
names = unique(names, 'stable');
end

function issues = checkToolboxes(txt, repoRoot, ~)
% §2 must name every toolbox the app's code needs.
issues = strings(0, 1);
% Products reached only by code paths the app does not use (keep short):
notNeeded = {'Computer Vision Toolbox'};   % lesionSuggestCrop's preview output only
seeds = {fullfile(repoRoot, 'LesionGUI', 'LesionApp.m')};
for d = {fullfile('LesionGUI', 'private'), 'core'}
    f = dir(fullfile(repoRoot, d{1}, '**', '*.m'));
    seeds = [seeds, fullfile({f.folder}, {f.name})]; %#ok<AGROW>
end
[~, pl] = matlab.codetools.requiredFilesAndProducts(seeds);
needed = setdiff({pl.Name}, [{'MATLAB'}, notNeeded]);
sec = section(txt, '## 2.', '## 3.');
for k = 1:numel(needed)
    if ~contains(sec, needed{k})
        issues(end+1, 1) = sprintf('Section 2 does not list the %s, which the code needs.', needed{k}); %#ok<AGROW>
    end
end
end

function issues = checkControls(txt, ~, appXml)
% Every button and tick box should be mentioned somewhere in the guide.
issues = strings(0, 1);
ui = readLayout(appXml);
isCtl = ismember({ui.type}, {'Button', 'StateButton', 'CheckBox'}) & ~cellfun('isempty', {ui.text});
labels = unique({ui(isCtl).text}, 'stable');
low = lower(regexprep(strrep(txt, '\', ''), '\s+', ' '));   % drop Markdown escapes (\*.tif) and line wraps
missing = labels(~cellfun(@(l) contains(low, lower(l)), labels));
if ~isempty(missing)
    issues(end+1, 1) = sprintf('Buttons / tick boxes not mentioned: %s', strjoin(strcat('"', missing, '"'), ', '));
end
end

function issues = checkLinks(txt, repoRoot, ~)
issues = strings(0, 1);
% Contents links -> headings (GitHub anchor rules)
heads = regexp(txt, '^#{2,3} +(.+?)\s*$', 'tokens', 'lineanchors', 'dotexceptnewline');
anchors = cellfun(@(h) slug(h{1}), heads, 'UniformOutput', false);
for a = regexp(txt, '\]\(#([^)]+)\)', 'tokens')
    if ~ismember(a{1}{1}, anchors)
        issues(end+1, 1) = sprintf('Link to #%s has no matching heading.', a{1}{1}); %#ok<AGROW>
    end
end
% Relative file links
docsDir = fullfile(repoRoot, 'docs');
for l = regexp(txt, '\]\((?!#|https?:)([^)#]+)', 'tokens')
    if ~isfile(fullfile(docsDir, l{1}{1})) && ~isfolder(fullfile(docsDir, l{1}{1}))
        issues(end+1, 1) = sprintf('Linked file not found: %s', l{1}{1}); %#ok<AGROW>
    end
end
% Quoted repository paths (`demos/x.m`, `tests/reference/images`)
tops = dir(repoRoot);
tops = {tops([tops.isdir] & ~startsWith({tops.name}, '.')).name};
for q = unique(cellfun(@(c) c{1}, regexp(txt, '`([^`\s*<>]+)`', 'tokens'), 'UniformOutput', false))
    pth = strrep(q{1}, '\', '/');
    parts = strsplit(pth, '/');
    if numel(parts) > 1 && ismember(parts{1}, tops) && ~any(contains(pth, {'(', '''', ','}))
        if ~isfile(fullfile(repoRoot, pth)) && ~isfolder(fullfile(repoRoot, pth))
            issues(end+1, 1) = sprintf('Quoted path not found: %s', q{1}); %#ok<AGROW>
        end
    end
end
% Every profile is mentioned
for f = dir(fullfile(repoRoot, 'configs', '*.mat'))'
    [~, n] = fileparts(f.name);
    if ~contains(txt, ['`' n '`'])
        issues(end+1, 1) = sprintf('Profile configs/%s is not mentioned.', f.name); %#ok<AGROW>
    end
end
end

function s = slug(h)
s = lower(strtrim(h));
s = regexprep(s, '[^\w\- ]', '');
s = strrep(s, ' ', '-');
end

function s = section(txt, startMark, endMark)
% Text from the line starting with startMark to the next line starting with
% endMark (or the end).
i = regexp(txt, ['^' regexptranslate('escape', startMark)], 'once', 'lineanchors');
if isempty(i), s = ''; return; end
rest = txt(i + numel(startMark):end);
j = regexp(rest, ['^' regexptranslate('escape', endMark)], 'once', 'lineanchors');
if isempty(j), s = rest; else, s = rest(1:j-1); end
end
