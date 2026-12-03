"""Copied from AnalyzERproject_sandbox/utils/checkAppDesignerFormat.py, pointed at
LesionGUI/LesionApp. Check that the App Designer-generated parts of AnalyzER_app.m match what
App Designer (R2026b plain-text format) would write from AnalyzER_app.xml.

App Designer regenerates these parts when it opens the app and compares them
with the file; any difference raises "This app was edited outside App Designer
and contains MATLAB code that cannot be opened in App Designer". Callback
bodies and helper methods are copied verbatim, so only these are checked:
  1. the component property block (properties (Access = public)): order is
     the runtime .Children order -- depth first, children reversed, except a
     TabGroup's tabs in tab order; name padded to column 32, min 2 spaces;
  2. the comment header above each callback;
  3. orphan callbacks (a callback-headed function no component uses), which
     App Designer also rejects.

Run after any scripted edit of LesionApp.m/.xml (e.g. cloneAppPanel.py):
    python utils/checkAppDesignerFormat.py            # working copy
    python utils/checkAppDesignerFormat.py <git-rev>  # a commit
Exit code 0 = no differences.
"""
import io, re, subprocess, sys, os
import xml.etree.ElementTree as ET

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
rev = sys.argv[1] if len(sys.argv) > 1 else None

def get(path):
    if rev is None:
        with io.open(os.path.join(REPO, *path.split('/')), encoding='utf-8') as f:
            return f.read()
    return subprocess.run(['git', '-C', REPO, 'show', rev + ':' + path],
                          capture_output=True, check=True).stdout.decode('utf-8')

L = get('LesionGUI/LesionApp.m').replace('\r\n', '\n').split('\n')
root = ET.fromstring(get('LesionGUI/LesionApp.xml'))
problems = 0

# ---- 1. component property block ------------------------------------------
i0 = next(i for i, l in enumerate(L) if l.startswith('    properties (Access = public)'))
i1 = next(i for i in range(i0 + 1, len(L)) if L[i].strip() == 'end')
written = L[i0 + 1:i1]
typeOf = {}
for l in written:
    m = re.match(r'^        (\w+)\s+(\S+)$', l)
    if m: typeOf[m.group(1)] = m.group(2)

def children(el):
    out, kids = [], el.find('Children')
    if kids is None: return out
    seq = list(kids) if el.tag == 'TabGroup' else list(reversed(list(kids)))
    for c in seq:
        if c.get('name'): out.append(c.get('name'))
        out += children(c)
    return out

fig = next(e for e in root.iter() if e.get('name') and e.find('Children') is not None)
names = [fig.get('name')] + children(fig)
# UIAxes follow the same depth-first order as everything else: App
# Designer's own save (2026-12-03) declares PlotAxes1-3 right after their
# panel, Panel_2. (An earlier 'UIAxes last' rule only held for ViewA/B,
# whose panel is the figure's first child, so comes last; it moved the
# plot axes and App Designer rejected the file, 2026-12-03 report.)
fmt = lambda n: '        ' + n + ' ' * max(2, 32 - len(n)) + typeOf.get(n, '<undeclared>')
expected = [fmt(n) for n in names]
diffs = [(k, a, b) for k, (a, b) in enumerate(zip(written, expected)) if a != b]
if len(written) != len(expected):
    print('property block: %d declared, %d components in the .xml' % (len(written), len(expected)))
    problems += 1
for k, a, b in diffs[:10]:
    print('property line %d\n   file: %s\n   want: %s' % (k + 1, a.strip(), b.strip()))
problems += len(diffs)

# ---- 2. callback comment headers ------------------------------------------
users = {}
for e in root.iter():
    n = e.get('name')
    for c in list(e):
        if c.tag.endswith('Fcn') and c.text and n and c.tag != 'StartupFcn':
            users.setdefault(c.text.strip(), []).append((e.tag, c.tag, n))

def kind_text(tag, fcn):
    if tag == 'ColorPicker':
        return 'Callback function'
    if fcn == 'SelectionChangedFcn':
        return 'Selection change function' if tag == 'TabGroup' else 'Selection changed function'
    return {'ValueChangedFcn': 'Value changed function', 'ButtonPushedFcn': 'Button pushed function',
            'CloseRequestFcn': 'Close request function'}.get(fcn)

def header_lines(pieces, width=75):
    # greedy word wrap at 75 chars; a broken line keeps its trailing space
    lines, cur = [], '        % '
    for p in pieces:
        if len(cur + p.rstrip()) > width and cur.strip() != '%':
            lines.append(cur)
            cur = '        % '
        cur += p
    lines.append(cur)
    return lines

nChecked = 0
for k, l in enumerate(L):
    m = re.match(r'^        function (\w+)\(app, event\)$', l)
    if not m: continue
    if m.group(1) not in users:
        # Orphan: a callback-headed function no component uses ("Callback
        # function: not associated with a component", e.g. a component whose
        # ValueChangedFcn was never set or was removed). Nothing in the .xml
        # refers to it, so App Designer reads it as code added outside it
        # and refuses to open the app (2026-10-04, 2026-10-07, 2026-10-15).
        j = k - 1
        while j >= 0 and L[j].startswith('        %'): j -= 1
        isCallback = j + 1 < k and ' function' in L[j + 1]
        if isCallback and m.group(1) != 'startupFcn':
            problems += 1
            print('orphan callback %s (no component uses it): delete it, or set it as a '
                  'component callback in Design View' % m.group(1))
        continue
    us = users[m.group(1)]
    kinds = {kind_text(t, f) for t, f, _ in us}
    if len(kinds) != 1 or None in kinds:
        continue                                   # mixed/unknown event kinds: not modelled
    kind = kinds.pop()
    # LesionApp version of the rule (App Designer's comparison report,
    # 2026-11-30): a shared callback's header lists its components in
    # ALPHABETICAL order, as many as fit on the first line (<= 75 chars,
    # at least one), then '...and N other component(s)'. AnalyzER's
    # 'DisplayView3DFitButton, ...and 5 other' (2026-10-07) fits this too.
    cbNames = sorted(u[2] for u in us)
    first = '        % ' + kind + ': '
    shown = [cbNames[0]]
    for n in cbNames[1:]:
        # the name's ', ' counts, trailing space included (2026-12-03 report:
        # '...ImageExtAllCheckBox, ImageExtJpgCheckBox, ' is 76, too long)
        if len(first + ''.join(s + ', ' for s in shown) + n + ', ') > 75:
            break
        shown.append(n)
    rest = len(cbNames) - len(shown)
    if rest == 0:
        pieces = [kind + ': '] + [s + ', ' for s in shown[:-1]] + [shown[-1]]
    else:
        pieces = [kind + ': '] + [s + ', ' for s in shown] + \
                 ['...and %d other component%s' % (rest, 's' if rest > 1 else '')]
    want = header_lines(pieces)
    j = k - 1
    while L[j].startswith('        %'): j -= 1
    got = L[j + 1:k]
    nChecked += 1
    if got != want:
        problems += 1
        print('header of %s\n   file: %r\n   want: %r' % (m.group(1), got, want))

print('%s: %d components, %d callback headers checked, %d problem(s)'
      % (rev or 'working copy', len(names), nChecked, problems))
sys.exit(1 if problems else 0)
