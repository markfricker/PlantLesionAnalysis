"""generateLesionApp.py -- ONE-OFF generator of the first LesionApp.

Writes LesionGUI/LesionApp.xml (layout) and LesionGUI/LesionApp.m (code) in
MATLAB R2026b's plain-text App Designer format, the same format as
AnalyzER_app. The .m holds only what App Designer itself generates: the
component property block, one-line callbacks (all logic is in
LesionGUI/private/*.m) and the constructor. Conventions follow AnalyzER's
utils/checkAppDesignerFormat.py, which must pass on the result:

    python <AnalyzER>/utils/checkAppDesignerFormat.py  (see checkLesionApp.py)

DO NOT rerun once the app has been edited in App Designer: it overwrites
both files. Later layout changes go through App Designer (Design View);
code changes go in LesionGUI/private.

Usage:  python utils/generateLesionApp.py
"""
import os, uuid

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'LesionGUI')

TYPES = {
    'UIFigure': 'matlab.ui.Figure', 'TabGroup': 'matlab.ui.container.TabGroup',
    'Tab': 'matlab.ui.container.Tab', 'Panel': 'matlab.ui.container.Panel',
    'Button': 'matlab.ui.control.Button', 'Label': 'matlab.ui.control.Label',
    'CheckBox': 'matlab.ui.control.CheckBox', 'DropDown': 'matlab.ui.control.DropDown',
    'NumericEditField': 'matlab.ui.control.NumericEditField',
    'Table': 'matlab.ui.control.Table', 'UIAxes': 'matlab.ui.control.UIAxes',
}
PARAM_CB = 'ParameterValueChanged'      # shared by every control bound to a parameter


class C:
    """A component: tag, name, properties, children."""
    def __init__(self, tag, name, children=None, **props):
        self.tag, self.name, self.props, self.children = tag, name, props, children or []


def mat(v):
    """MATLAB literal for an xml property value."""
    if isinstance(v, bool):
        return 'true' if v else 'false'
    if isinstance(v, str):
        return "'" + v.replace("'", "''") + "'"
    if isinstance(v, (list, tuple)):
        if v and isinstance(v[0], str):
            return '{' + '; '.join(mat(x) for x in v) + '}'
        return '[' + ' '.join(fmtnum(x) for x in v) + ']'
    return fmtnum(v)


def fmtnum(x):
    if isinstance(x, float) and x.is_integer():
        x = int(x)
    return 'Inf' if x == float('inf') else str(x)


# ---- component helpers ------------------------------------------------------
def button(name, text, pos, cb=None):
    return C('Button', name, Text=text, Position=pos, FontSize=11,
             ButtonPushedFcn=cb or name + 'Pushed')

def label(name, text, pos, align=None):
    p = dict(Text=text, Position=pos, FontSize=11)
    if align: p['HorizontalAlignment'] = align
    return C('Label', name, **p)

def check(name, text, pos, param=True, value=None, cb=None):
    p = dict(Text=text, Position=pos, FontSize=11,
             ValueChangedFcn=PARAM_CB if param else (cb or name + 'ValueChanged'))
    if value is not None: p['Value'] = value
    return C('CheckBox', name, **p)

def drop(name, pos, param=True, cb=None):
    return C('DropDown', name, Position=pos, FontSize=11,
             ValueChangedFcn=PARAM_CB if param else (cb or name + 'ValueChanged'))

def num(name, pos, fmt='%.4g', limits=None, param=True):
    p = dict(Position=pos, FontSize=11, ValueDisplayFormat=fmt,
             ValueChangedFcn=PARAM_CB if param else name + 'ValueChanged')
    if limits: p['Limits'] = limits
    return C('NumericEditField', name, **p)

def panel(name, title, pos, kids):
    return C('Panel', name, kids, Title=title, Position=pos, FontSize=11)

def tab(name, title, kids):
    return C('Tab', name, kids, Title=title)

def axes(name, pos, title=''):
    return C('UIAxes', name, Position=pos, FontSize=10)


# ---- layout ---------------------------------------------------------------------
file_tab = tab('FileTab', '1 File', [
    panel('ImageFilePanel', 'Image', [10 , 745, 390, 130], [
        button('LoadImageButton', 'Load image...', [10, 75, 110, 23]),
        label('ImageFileLabel', '', [130, 75, 250, 22]),
        check('RotateCheckBox', 'Rotate 90', [10, 45, 100, 22]),
        label('ImageSizeLabel', '', [130, 45, 250, 22]),
        button('RunAllButton', 'Run all steps', [10, 10, 110, 23]),
        label('RunAllLabel', 'crop to lesions with the settings shown', [130, 10, 250, 22]),
    ]),
    panel('ParametersPanel', 'Parameters', [10, 595, 390, 140], [
        label('ProfileLabel', 'Profile', [10, 90, 50, 22]),
        drop('ProfileDropDown', [65, 90, 220, 22], param=False),
        button('ParametersLoadButton', 'Load...', [10, 55, 75, 23]),
        button('ParametersSaveButton', 'Save for scan', [90, 55, 100, 23]),
        button('ParametersSaveAsButton', 'Save as...', [195, 55, 80, 23]),
        button('ParametersResetButton', 'Defaults', [280, 55, 80, 23]),
        button('ParametersEditButton', 'Edit all...', [10, 20, 75, 23]),
        label('ParametersSourceLabel', '', [90, 20, 290, 22]),
    ]),
    panel('CalibrationPanel', 'Calibration', [10, 455, 390, 130], [
        check('CalibrationUseCheckBox', 'Use', [10, 80, 50, 22]),
        button('CalibrationDrawButton', 'Draw line', [70, 80, 90, 23]),
        button('CalibrationDpiButton', 'From image dpi', [170, 80, 110, 23]),
        label('CalibrationLengthLabel', 'Length (mm)', [10, 45, 80, 22]),
        num('CalibrationLengthEditField', [95, 45, 70, 22], limits=[0, float('inf')]),
        label('CalibrationResultLabel', '', [10, 10, 370, 22]),
    ]),
    panel('BatchPanel', 'Batch', [10, 285, 390, 160], [
        button('BatchFolderButton', 'Folder...', [10, 110, 80, 23]),
        label('BatchFolderLabel', '', [95, 110, 285, 22]),
        label('BatchNoteLabel', "Profile above + each scan's _parameters.mat", [10, 80, 370, 22]),
        check('BatchOverlayCheckBox', 'Save overlay images', [10, 50, 160, 22], param=False, value=True),
        button('BatchRunButton', 'Run batch', [10, 15, 90, 23]),
        label('BatchStatusLabel', '', [105, 15, 275, 22]),
    ]),
])

seg_rows = []
for k in (1, 2, 3):
    y = 140 - 30 * k
    seg_rows += [
        check('SegmentC%dUseCheckBox' % k, '', [10, y, 25, 22]),
        drop('SegmentC%dChannelDropDown' % k, [40, y, 100, 22]),
        drop('SegmentC%dMethodDropDown' % k, [145, y, 85, 22]),
        num('SegmentC%dValueEditField' % k, [235, y, 65, 22]),
        label('SegmentC%dThresholdLabel' % k, '', [305, y, 75, 22]),
    ]

leaves_tab = tab('LeavesTab', '2 Leaves', [
    panel('CropPanel', 'Crop', [10, 765, 390, 110], [
        button('CropDrawButton', 'Draw', [10, 60, 65, 23]),
        button('CropAutoButton', 'Auto', [80, 60, 65, 23]),
        button('CropWholeButton', 'Whole image', [150, 60, 90, 23]),
        button('CropRunButton', 'Crop', [300, 60, 80, 23]),
        check('CropSubsampleCheckBox', 'Sub-sample', [10, 25, 90, 22]),
        label('CropKernelLabel', 'Kernel', [100, 25, 45, 22]),
        drop('CropKernelDropDown', [145, 25, 55, 22]),
        label('CropRoiLabel', '', [205, 25, 175, 22]),
    ]),
    panel('ReferencePanel', 'Colour reference', [10, 595, 390, 160], [
        button('ReferenceBackButton', 'Background', [10, 110, 85, 23]),
        button('ReferenceLeafButton', 'Leaf', [100, 110, 55, 23]),
        button('ReferenceLesionButton', 'Lesion', [160, 110, 60, 23]),
        button('ReferenceClearButton', 'Clear', [225, 110, 55, 23]),
        check('ShadingCheckBox', 'Shading', [295, 110, 85, 22]),
        C('Table', 'ReferenceTable', Position=[10, 8, 370, 97], FontSize=10),
    ]),
    panel('SegmentPanel', 'Leaf segmentation', [10, 410, 390, 175],
          [label('SegmentUseLabel', 'Use', [8, 125, 30, 22]),
           label('SegmentChannelLabel', 'Channel', [40, 125, 100, 22]),
           label('SegmentMethodLabel', 'Method', [145, 125, 85, 22]),
           label('SegmentValueLabel', 'Value', [235, 125, 65, 22]),
           label('SegmentThresholdHeadLabel', 'Used', [305, 125, 75, 22])] + seg_rows + [
           label('SegmentSDLabel', 'SD x', [10, 12, 35, 22]),
           drop('SegmentSDDropDown', [45, 12, 50, 22]),
           check('SegmentMinAreaCheckBox', 'Min area', [105, 12, 75, 22]),
           num('SegmentMinAreaEditField', [180, 12, 70, 22], fmt='%.0f', limits=[0, float('inf')]),
           button('SegmentRunButton', 'Segment', [300, 12, 80, 23]),
    ]),
    panel('EditPanel', 'Edit leaf mask', [10, 275, 390, 125], [
        button('EditAddLineButton', 'Add line', [10, 75, 85, 23]),
        button('EditDelLineButton', 'Erase line', [100, 75, 85, 23]),
        button('EditAddAreaButton', 'Add area', [190, 75, 85, 23]),
        button('EditDelAreaButton', 'Erase area', [280, 75, 95, 23]),
        button('EditUndoButton', 'Undo', [10, 42, 70, 23]),
        button('EditClearButton', 'Clear all', [85, 42, 75, 23]),
        label('EditThicknessLabel', 'Line width', [170, 42, 65, 22]),
        drop('EditThicknessDropDown', [235, 42, 50, 22]),
        button('EditLoadButton', 'Load r6 edits...', [10, 10, 110, 23]),
        label('EditCountLabel', '', [125, 10, 255, 22]),
    ]),
])

lesions_tab = tab('LesionsTab', '3 Lesions', [
    panel('ColourPanel', 'Leaf colour (hue)', [10, 735, 390, 140], [
        label('HueRangeLabel', 'Range', [10, 90, 75, 22]),
        num('HueMinEditField', [90, 90, 60, 22], limits=[0, 1]),
        num('HueMaxEditField', [155, 90, 60, 22], limits=[0, 1]),
        label('HueStepLabel', 'step', [220, 90, 30, 22]),
        num('HueStepEditField', [255, 90, 60, 22], limits=[0, 1]),
        label('YellowLabel', 'Yellow band', [10, 60, 75, 22]),
        num('YellowMinEditField', [90, 60, 60, 22], limits=[0, 1]),
        num('YellowMaxEditField', [155, 60, 60, 22], limits=[0, 1]),
        label('GreenLabel', 'Green band', [10, 30, 75, 22]),
        num('GreenMinEditField', [90, 30, 60, 22], limits=[0, 1]),
        num('GreenMaxEditField', [155, 30, 60, 22], limits=[0, 1]),
        button('HueSampleButton', 'Sample hue', [255, 45, 100, 23]),
    ]),
    panel('ProcessPanel', 'Pre-processing', [10, 645, 390, 80], [
        check('AlignCheckBox', 'Align leaves', [10, 30, 100, 22]),
        check('VeinsCheckBox', 'Remove veins', [115, 30, 105, 22]),
        label('BorderLabel', 'Border', [235, 30, 45, 22]),
        num('BorderEditField', [285, 30, 60, 22], fmt='%.0f', limits=[0, float('inf')]),
    ]),
    panel('DetectPanel', 'Lesion detection', [10, 400, 390, 235], [
        check('HueUseCheckBox', 'Hue', [10, 185, 60, 22]),
        drop('HueSignDropDown', [75, 185, 60, 22]),
        check('SatUseCheckBox', 'Saturation', [150, 185, 85, 22]),
        drop('SatSignDropDown', [240, 185, 60, 22]),
        check('IntUseCheckBox', 'Value', [10, 155, 60, 22]),
        drop('IntSignDropDown', [75, 155, 60, 22]),
        label('ScaleMinLabel', 'Scale', [10, 120, 40, 22]),
        drop('ScaleMinDropDown', [55, 120, 55, 22]),
        label('ScaleMaxLabel', 'to', [115, 120, 20, 22]),
        drop('ScaleMaxDropDown', [140, 120, 55, 22]),
        label('AspectLabel', 'Aspect', [210, 120, 45, 22]),
        num('AspectEditField', [260, 120, 60, 22], limits=[0, float('inf')]),
        label('CorrLabel', 'Min response', [10, 85, 85, 22]),
        num('CorrEditField', [95, 85, 60, 22], limits=[0, float('inf')]),
        label('PeakLabel', 'Peak fraction', [170, 85, 85, 22]),
        num('PeakEditField', [260, 85, 60, 22], limits=[0, 1]),
        button('ProfileToolButton', 'Lesion profile', [10, 45, 110, 23]),
        label('DetectInfoLabel', '', [10, 12, 230, 22]),
        button('DetectRunButton', 'Detect lesions', [250, 10, 130, 28]),
    ]),
])

results_tab = tab('ResultsTab', '4 Results', [
    drop('ResultsTableDropDown', [10, 850, 150, 22], param=False),
    label('ResultsCountLabel', '', [170, 850, 220, 22]),
    C('Table', 'ResultsTable', Position=[10, 365, 390, 475], FontSize=10),
    panel('PlotPanel', 'Plots', [10, 245, 390, 110], [
        button('PlotLeavesButton', 'Leaves', [10, 55, 80, 23]),
        button('PlotLesionSizeButton', 'Lesion sizes', [95, 55, 90, 23]),
        button('PlotLesionDarkButton', 'Lesion darkness', [190, 55, 110, 23]),
        button('PlotHueButton', 'Hue histograms', [10, 15, 110, 23]),
        check('PlotLogCheckBox', 'log', [310, 55, 60, 22], param=False),
        check('PlotMmCheckBox', 'mm', [310, 15, 60, 22], param=False, value=True),
    ]),
    panel('ExportPanel', 'Export', [10, 125, 390, 110], [
        button('ExportExcelButton', 'Results to Excel...', [10, 55, 125, 23]),
        button('ExportImagesButton', 'Save images...', [140, 55, 105, 23]),
        button('ExportWorkspaceButton', 'To workspace', [250, 55, 105, 23]),
        label('ExportStatusLabel', '', [10, 15, 370, 22]),
    ]),
])

cluster_tab = tab('ClusterTab', '5 Cluster', [
    panel('CriteriaPanel', 'Local criteria', [10, 755, 390, 120], [
        check('CriteriaUseCheckBox', 'Use', [10, 70, 50, 22]),
        label('CriteriaMethodLabel', 'Method', [70, 70, 50, 22]),
        drop('CriteriaMethodDropDown', [125, 70, 100, 22]),
        label('CriteriaChannelLabel', 'Channel', [10, 40, 50, 22]),
        drop('CriteriaChannelDropDown', [65, 40, 100, 22]),
        label('CriteriaSizeLabel', 'Size', [175, 40, 30, 22]),
        drop('CriteriaSizeDropDown', [210, 40, 60, 22]),
        button('CriteriaRunButton', 'Run', [300, 10, 80, 23]),
    ]),
    panel('KmeansPanel', 'k-means', [10, 545, 390, 200], [
        check('KmeansUseCheckBox', 'Use', [10, 150, 50, 22]),
        label('KmeansModeLabel', 'Mode', [70, 150, 45, 22]),
        drop('KmeansModeDropDown', [120, 150, 100, 22]),
        label('KmeansClustersLabel', 'Clusters', [10, 120, 60, 22]),
        drop('KmeansClustersDropDown', [120, 120, 60, 22]),
        label('KmeansDistanceLabel', 'Distance', [10, 90, 60, 22]),
        drop('KmeansDistanceDropDown', [120, 90, 120, 22]),
        label('KmeansSamplingLabel', 'Every nth pixel', [10, 60, 100, 22]),
        drop('KmeansSamplingDropDown', [120, 60, 80, 22]),
        check('KmeansCh1CheckBox', 'Ch 1', [10, 32, 55, 22]),
        check('KmeansCh2CheckBox', 'Ch 2', [70, 32, 55, 22]),
        check('KmeansCh3CheckBox', 'Ch 3', [130, 32, 55, 22]),
        check('KmeansLesionCheckBox', 'Lesion', [190, 32, 65, 22]),
        check('KmeansCriteriaCheckBox', 'Criteria', [260, 32, 75, 22]),
        button('KmeansPlotButton', 'Plots', [215, 5, 80, 23]),
        button('KmeansRunButton', 'Run', [300, 5, 80, 23]),
    ]),
])

figure = C('UIFigure', 'MainScreen', [
    C('TabGroup', 'WorkflowTabGroup', [file_tab, leaves_tab, lesions_tab, results_tab, cluster_tab],
      Position=[10, 40, 410, 910]),
    drop('ViewADropDown', [430, 925, 200, 22], param=False, cb='ViewDropDownValueChanged'),
    drop('ViewALayerDropDown', [635, 925, 90, 22], param=False, cb='ViewDropDownValueChanged'),
    check('OverlayCheckBox', 'Outlines', [735, 925, 75, 22], param=False, value=True,
          cb='ViewDropDownValueChanged'),
    check('LinkCheckBox', 'Link views', [815, 925, 85, 22], param=False, value=True),
    button('FitButton', 'Fit', [905, 925, 50, 23]),
    drop('ViewBDropDown', [1015, 925, 200, 22], param=False, cb='ViewDropDownValueChanged'),
    drop('ViewBLayerDropDown', [1220, 925, 90, 22], param=False, cb='ViewDropDownValueChanged'),
    axes('ViewAAxes', [430, 330, 580, 590]),
    axes('ViewBAxes', [1015, 330, 575, 590]),
    axes('PlotAxes1', [430, 35, 380, 285]),
    axes('PlotAxes2', [815, 35, 380, 285]),
    axes('PlotAxes3', [1200, 35, 390, 285]),
    label('StatusLabel', 'Load an image to start', [10, 8, 1580, 22]),
], Name='Plant Lesion Analysis', Position=[0, 0, 1600, 960],
   CloseRequestFcn='MainScreenCloseRequest')


# ---- xml ------------------------------------------------------------------------
def xml(c, ind):
    pad = ' ' * ind
    out = ["%s<%s name='%s'>" % (pad, c.tag, c.name)]
    for k in sorted(c.props):
        v = c.props[k]
        if k.endswith('Fcn'):
            out.append('%s    <%s>%s</%s>' % (pad, k, v, k))
        else:
            out.append('%s    <%s>%s</%s>' % (pad, k, mat(v), k))
    if c.children:
        out.append('%s    <Children>' % pad)
        for ch in c.children:
            out += xml(ch, ind + 8)
        out.append('%s    </Children>' % pad)
    out.append('%s</%s>' % (pad, c.tag))
    return out


def write_xml():
    lines = ["<?xml version='1.0' encoding='UTF-8' standalone='yes'?>",
             "<MATLABApp schemaVersion='1.0.0' release='R2026b.0' minRelease='R2026b'>"]
    lines += xml(figure, 4)
    lines += ['    <RunConfiguration>',
              '        <SingleRunningInstance>true</SingleRunningInstance>',
              '        <StartupFcn>startupFcn</StartupFcn>',
              '    </RunConfiguration>',
              '    <AppDetails>',
              '        <Author>Mark Fricker</Author>',
              '        <Description>Quantifies Magnaporthe lesions and leaf colour on scanned rice and barley leaves</Description>',
              '        <Name>Plant Lesion Analysis</Name>',
              '        <Summary>Leaf segmentation, colour and multi-scale lesion detection on leaf scans</Summary>',
              '        <Version>2.0</Version>',
              '    </AppDetails>',
              '    <InternalData>',
              '        <AppId>%s</AppId>' % app_id(),
              '    </InternalData>',
              '</MATLABApp>', '']
    # App Designer writes CRLF, ending with a CRLF after </MATLABApp>
    with open(os.path.join(OUT, 'LesionApp.xml'), 'w', encoding='utf-8', newline='') as f:
        f.write('\r\n'.join(lines))


def app_id():
    """keep the app's id if the xml already exists"""
    path = os.path.join(OUT, 'LesionApp.xml')
    if os.path.isfile(path):
        import re
        m = re.search(r'<AppId>([^<]+)</AppId>', open(path, encoding='utf-8').read())
        if m:
            return m.group(1)
    return str(uuid.uuid4())


# ---- m --------------------------------------------------------------------------
def prop_order(c):
    """property block order: runtime .Children order (depth first, children
    reversed, a TabGroup's tabs in order), then UIAxes moved to the end
    (App Designer's comparison report, 2026-11-30)"""
    def walk(c):
        out = []
        kids = c.children if c.tag == 'TabGroup' else list(reversed(c.children))
        for k in kids:
            out.append(k)
            out += walk(k)
        return out
    order = walk(c)
    return [k for k in order if k.tag != 'UIAxes'] + [k for k in order if k.tag == 'UIAxes']


def all_components(c):
    out = [c]
    for k in c.children:
        out += all_components(k)
    return out


def header_lines(pieces, width=75):
    lines, cur = [], '        % '
    for p in pieces:
        if len(cur + p.rstrip()) > width and cur.strip() != '%':
            lines.append(cur)
            cur = '        % '
        cur += p
    lines.append(cur)
    return lines


def callback_header(kind, names, width=75):
    """Comment header of a callback, as App Designer writes it: the
    components in alphabetical order, as many as fit on the first line
    (at least one), then '...and N other component(s)', wrapped at 75."""
    names = sorted(names)
    first = '        % ' + kind + ': '
    shown = [names[0]]
    for n in names[1:]:
        if len(first + ''.join(s + ', ' for s in shown) + n + ',') > width:
            break
        shown.append(n)
    rest = len(names) - len(shown)
    if rest == 0:
        pieces = [kind + ': '] + [s + ', ' for s in shown[:-1]] + [shown[-1]]
    else:
        pieces = [kind + ': '] + [s + ', ' for s in shown] + \
                 ['...and %d other component%s' % (rest, 's' if rest > 1 else '')]
    return header_lines(pieces, width)


KIND = {'ButtonPushedFcn': 'Button pushed function', 'ValueChangedFcn': 'Value changed function',
        'CloseRequestFcn': 'Close request function'}

def write_m():
    comps = [figure] + prop_order(figure)
    L = ['classdef LesionApp < matlab.apps.App', '',
         "    % Used to locate and load the app's XML configuration file",
         '    properties (Access = public, Constant)',
         "        AppConfigFilename = './LesionApp.xml'; % File path to the app configuration file containing component layout and settings",
         '    end', '',
         '    % Properties that correspond to app components',
         '    properties (Access = public)']
    for c in comps:
        L.append('        ' + c.name + ' ' * max(2, 32 - len(c.name)) + TYPES[c.tag])
    L += ['    end', '',
          '    properties (Access = public)',
          '        p % live parameters (lesionParameters)',
          '        r % results so far (lesionPipelineStep)',
          '        state % app state: file names, step status, undo, views',
          '    end', '',
          '    % Callbacks that handle component events',
          '    methods', '',
          '        % Code that executes after component creation',
          '        function startupFcn(app)',
          '            appStartup(app)',
          '        end']
    # callbacks in component (xml) order, each once
    users = {}
    order = []
    for c in all_components(figure):
        for k, v in c.props.items():
            if k.endswith('Fcn'):
                if v not in users:
                    users[v] = []
                    order.append(v)
                users[v].append((k, c.name))
    for cb in order:
        us = users[cb]
        kind = KIND[us[0][0]]
        L.append('')
        L += callback_header(kind, [u[1] for u in us])
        L.append('        function %s(app, event)' % cb)
        if cb == 'MainScreenCloseRequest':
            L.append('            appClose(app)')
            L.append('            delete(app)')
        elif cb == PARAM_CB:
            L.append('            appParameterChanged(app, event)')
        else:
            L.append("            appAction(app, '%s', event)" % cb)
        L.append('        end')
    L += ['    end', '',
          '    % App creation',
          '    methods (Access = public)', '',
          '        % Construct app',
          '        function app = LesionApp(varargin)',
          '            app = app@matlab.apps.App(varargin{:});', '',
          '            if nargout == 0',
          '                clear app',
          '            end',
          '        end',
          '    end',
          'end']
    # App Designer compares the file byte for byte: CRLF line endings, no
    # BOM, no tabs, and NO newline after the final 'end' (a trailing
    # newline alone triggers "edited outside App Designer")
    with open(os.path.join(OUT, 'LesionApp.m'), 'w', encoding='utf-8', newline='') as f:
        f.write('\r\n'.join(L))
    return order


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    write_xml()
    cbs = write_m()
    print('LesionApp: %d components, %d callbacks' % (len(all_components(figure)), len(cbs)))
    print('\n'.join(c for c in cbs))
