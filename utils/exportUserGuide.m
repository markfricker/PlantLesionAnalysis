function files = exportUserGuide(varargin)
% exportUserGuide  Make docs/UserGuide.pdf and docs/UserGuide.docx from UserGuide.md.
%
%   files = exportUserGuide
%   files = exportUserGuide('Formats', {'pdf'})      % one format only
%
%   Run by buildToolbox and buildStandalone after refreshUserGuide, so the
%   PDF and Word copies that ship match the Markdown guide.
%
%   Needs pandoc (https://pandoc.org) and, for the PDF, XeLaTeX (MiKTeX or
%   TeX Live) with the Calibri and Consolas fonts. pandoc is looked for on
%   the PATH and in %LOCALAPPDATA%\Pandoc.
%
%   The PDF is made from a temporary copy of the guide whose settings
%   glossary gives the Setting column more width: its long names cannot
%   wrap and would otherwise run into the next column. Other tables wrap
%   by pandoc's relative widths (--columns=60). TeX ligatures are off so
%   that the button names >> and << are not printed as guillemets.
%
%   Returns the files written. Never errors, so a build is not lost to the
%   docs: a format that fails is reported in a warning and skipped.

p = inputParser;
p.addParameter('Formats', {'pdf', 'docx'}, @(c) iscellstr(c) || isstring(c));
p.parse(varargin{:});
formats = cellstr(p.Results.Formats);

repoRoot = fileparts(fileparts(mfilename('fullpath')));
docsDir  = fullfile(repoRoot, 'docs');
guide    = fullfile(docsDir, 'UserGuide.md');
files    = {};
problems = {};

pandoc = findPandoc();
if isempty(pandoc)
    warning('exportUserGuide:noPandoc', ['pandoc was not found, so UserGuide.pdf/.docx ' ...
        'were not updated. Install it from https://pandoc.org.']);
    return
end

fprintf('Exporting the user guide...\n');
from = 'markdown-tex_math_dollars+gfm_auto_identifiers';   % GitHub-style heading links
for k = 1:numel(formats)
    fmt = lower(formats{k});
    out = fullfile(docsDir, ['UserGuide.' fmt]);
    src = guide;
    switch fmt
        case 'pdf'
            src = [tempname '.md'];
            cleanup = onCleanup(@() deleteIfThere(src)); %#ok<NASGU>
            try
                writeUtf8(src, widenGlossary(fileread(guide)));
            catch me
                problems{end+1} = sprintf('PDF: %s', me.message); %#ok<AGROW>
                continue
            end
            opts = ['--pdf-engine=xelatex --columns=60 -V geometry:margin=2cm -V fontsize=10pt ' ...
                '-V mainfont=Calibri -V mainfontoptions=Ligatures=TeXOff -V monofont=Consolas ' ...
                '-V monofontoptions=Scale=0.85 -V colorlinks=true'];
        case 'docx'
            opts = '--columns=60';
        otherwise
            problems{end+1} = sprintf('unknown format ''%s''', fmt); %#ok<AGROW>
            continue
    end
    % pandoc runs in docs/ so links relative to the guide resolve
    cmd = sprintf('cd /d "%s" && "%s" "%s" -f %s %s -o "%s"', docsDir, pandoc, src, from, opts, out);
    [status, msg] = system(cmd);
    if status == 0 && isfile(out)
        fprintf('  Wrote %s\n', out);
        files{end+1} = out; %#ok<AGROW>
    else
        problems{end+1} = sprintf('%s: %s', upper(fmt), strtrim(lastLines(msg, 6))); %#ok<AGROW>
    end
end

if ~isempty(problems)
    warning('exportUserGuide:failed', 'The user guide was not exported:\n  - %s', ...
        strjoin(problems, sprintf('\n  - ')));
end
if nargout == 0, clear files; end
end


function exe = findPandoc()
exe = '';
[status, out] = system('where pandoc');
if status == 0
    first = strtrim(strtok(out, newline));
    if isfile(first), exe = first; return, end
end
local = fullfile(getenv('LOCALAPPDATA'), 'Pandoc', 'pandoc.exe');
if isfile(local), exe = local; end
end

function txt = widenGlossary(txt)
% Give the glossary's Setting column most of the width: replace the
% separator row under its header with dashes in proportion 44:25:9:23.
hdr = '| Setting | Control | Default | Allowed |';
sep = ['|' repmat('-', 1, 44) '|' repmat('-', 1, 25) '|' repmat('-', 1, 9) '|' repmat('-', 1, 23) '|'];
txt = regexprep(txt, ['(' regexptranslate('escape', hdr) '\r?\n)\|[-|: ]+\|'], ['$1' sep], 'once');
end

function writeUtf8(f, txt)
fid = fopen(f, 'w', 'n', 'UTF-8');
fwrite(fid, unicode2native(txt, 'UTF-8'));
fclose(fid);
end

function deleteIfThere(f)
if isfile(f), delete(f); end
end

function s = lastLines(s, n)
l = splitlines(strtrim(s));
s = strjoin(l(max(1, end - n + 1):end), newline);
end
