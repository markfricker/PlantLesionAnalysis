function tests = testLesionApp
%TESTLESIONAPP  Drive LesionApp headless through the whole workflow.
%   runtests('testLesionApp')
%   The app is created with its window hidden and driven through its
%   callbacks, using the scripting hook (file names and drawn positions
%   passed in place of the UI events; see LesionGUI/private/appAction).
%   Checks that every step runs, that edits, parameters and exports work,
%   and that the app's results are identical to lesionPipelineRun with
%   the same parameters.
    tests = functiontests(localfunctions);
end

function setupOnce(tc)
    d = tempname;
    mkdir(d);
    tc.TestData.folder = d;
    tc.TestData.image = fullfile(d, 'scan1.png');
    makeSyntheticLeafScan(tc.TestData.image);
    makeSyntheticLeafScan(fullfile(d, 'scan2.png'), 'Seed', 3);
    tc.addTeardown(@() rmdir(d, 's'));
end

function setup(tc)
    app = LesionApp;
    app.MainScreen.Visible = 'off';
    tc.TestData.app = app;
    tc.addTeardown(@() delete(app));
    app.ProfileDropDown.Value = 'defaults';
    app.ProfileDropDownValueChanged([]);
end

function testWorkflowMatchesPipeline(tc)
    app = tc.TestData.app;
    app.ImageSelectedListBoxValueChanged(tc.TestData.image);
    tc.verifyEqual(size(app.r.image, 3), 3);

    app.CropDrawButtonPushed([20 30 640 840]);
    app.CropRunButtonPushed([]);
    tc.verifyTrue(all(ismember({'crop', 'reference', 'shading'}, app.state.done)));
    app.ReferenceBackButtonPushed([5 5 30 30]);
    tc.verifyGreaterThan(app.r.colourRef(1, 1), 200);          % white paper

    app.SegmentRunButtonPushed([]);
    nLeaf = nnz(app.r.leafMask);
    app.EditDelLineButtonPushed([100 100; 600 100]);
    tc.verifyLessThan(nnz(app.r.leafMask), nLeaf);
    app.EditUndoButtonPushed([]);
    tc.verifyEqual(nnz(app.r.leafMask), nLeaf);
    app.EditAddAreaButtonPushed([10 10; 40 10; 40 40; 10 40]);
    tc.verifyTrue(app.p.leaf.segmentation.edit.use);

    % a parameter change through its control marks later steps out of date
    app.BorderEditField.Value = 3;
    app.ParameterValueChanged(struct('Source', app.BorderEditField, 'Value', 3, 'PreviousValue', 5));
    tc.verifyEqual(app.p.leaf.process.mask.border, 3);

    app.DetectRunButtonPushed([]);
    tc.verifyTrue(ismember('lesions', app.state.done));
    tc.verifyGreaterThan(height(app.r.lesionTable), 0);

    % identical to the headless pipeline with the app's parameters
    r = lesionPipelineRun(tc.TestData.image, app.p, 'Until', 'lesions');
    for f = {'leafMask', 'leafMaskAligned', 'analysisMask', 'lesionResponse', 'lesionMask'}
        tc.verifyEqual(app.r.(f{1}), r.(f{1}), f{1});
    end
    tc.verifyEqual(app.r.leafTable, r.leafTable);
    tc.verifyEqual(app.r.lesionTable, r.lesionTable);
end

function testOptionalToolsAndExport(tc)
    app = tc.TestData.app;
    app.ImageSelectedListBoxValueChanged(tc.TestData.image);
    app.ReferenceBackButtonPushed([5 5 30 30]);
    app.RunCurrentButtonPushed([]);
    tc.verifyTrue(ismember('lesions', app.state.done));

    app.HueSampleButtonPushed([150 300 20 40; 300 400 10 10]);
    app.ProfileToolButtonPushed([200 450]);
    % the profile samples the image view A shows: crop, or aligned leaves
    for v = {'Crop', 'crop'; 'Overlay', 'cropAligned'}'
        app.ViewADropDown.Value = v{1};
        app.ProfileToolButtonPushed([200 450]);
        half = round(app.p.lesion.detection.scale.max * 1.5);
        im = findobj(app.PlotAxes1, 'Type', 'image');
        tc.verifyEqual(im.CData, app.r.(v{2})(450 - half:450 + half, 200 - half:200 + half, :), v{1});
    end
    for b = {'PlotLeavesButtonPushed', 'PlotLesionSizeButtonPushed', 'PlotLesionDarkButtonPushed', 'PlotHueButtonPushed'}
        app.(b{1})([]);
    end
    for v = {'Leaves', 'Lesions', 'Steps'}
        app.ResultsTableDropDown.Value = v{1};
        app.ResultsTableDropDownValueChanged([]);
        tc.verifyGreaterThan(height(app.ResultsTable.Data), 0, v{1});
    end

    xlsx = fullfile(tc.TestData.folder, 'out.xlsx');
    app.ExportExcelButtonPushed(xlsx);
    tc.verifyEqual(sort(cellstr(sheetnames(xlsx)))', sort({'Summary', 'Leaves', 'Lesions', 'Parameters'}));
    app.ExportImagesButtonPushed(tc.TestData.folder);
    tc.verifyTrue(isfile(fullfile(tc.TestData.folder, 'scan1_overlay.png')));

    % views: every available image can be shown in both layers
    for v = app.ViewADropDown.Items
        app.ViewADropDown.Value = v{1};
        app.ViewALayerDropDown.Value = 'channel 1';
        app.ViewDropDownValueChanged([]);
    end
end

function testParametersSavedForScanAndBatch(tc)
    app = tc.TestData.app;
    app.ImageSelectedListBoxValueChanged(tc.TestData.image);
    app.CropDrawButtonPushed([20 30 640 840]);
    app.ReferenceBackButtonPushed([5 5 30 30]);
    app.ParametersSaveButtonPushed([]);
    own = fullfile(tc.TestData.folder, 'scan1_parameters.mat');
    tc.verifyTrue(isfile(own));

    % reopening the scan restores its crop
    app.ParametersResetButtonPushed([]);
    tc.verifyEmpty(app.p.process.main.crop.roi);
    app.ImageSelectedListBoxValueChanged(tc.TestData.image);
    tc.verifyEqual(app.p.process.main.crop.roi, [20 30 640 840]);

    % the image lists: the folder's two scans; loading added scan1 to Selected
    app.ImageFolderButtonPushed(tc.TestData.folder);
    tc.verifyEqual(app.ImageInFolderListBox.Items, {'scan1.png', 'scan2.png'});
    tc.verifyEqual(app.ImageSelectedListBox.Items, {'scan1.png'});
    tc.verifyEqual(app.ImageSelectedListBox.Value, tc.TestData.image);
    % file types: without *.png the folder lists no scans; *.tif comes back
    % when nothing is ticked
    app.ImageExtPngCheckBox.Value = false;
    app.ImageExtCheckBoxValueChanged([]);
    tc.verifyEmpty(app.ImageInFolderListBox.Items);
    [app.ImageExtTifCheckBox.Value, app.ImageExtJpgCheckBox.Value] = deal(false);
    app.ImageExtCheckBoxValueChanged([]);
    tc.verifyTrue(app.ImageExtTifCheckBox.Value);
    app.ImageExtAllCheckBox.Value = true;
    app.ImageExtCheckBoxValueChanged([]);
    tc.verifyEqual(app.ImageInFolderListBox.Items, {'scan1.png', 'scan2.png'});
    app.ImageExtAllCheckBox.Value = false;
    app.ImageExtPngCheckBox.Value = true;
    app.ImageExtCheckBoxValueChanged([]);
    app.ImageRemoveAllButtonPushed([]);
    app.ImageAddButtonPushed({'scan2.png'});
    tc.verifyEqual(app.ImageSelectedListBox.Items, {'scan2.png'});
    app.ImageAddAllButtonPushed([]);
    tc.verifyEqual(app.ImageSelectedListBox.Items, {'scan2.png', 'scan1.png'});
    % a click in Selected loads that scan
    app.ImageSelectedListBox.Value = app.ImageSelectedListBox.ItemsData{1};
    app.ImageSelectedListBoxValueChanged([]);
    tc.verifyEqual(app.state.imageFile, fullfile(tc.TestData.folder, 'scan2.png'));
    app.ImageSelectedListBox.Value = app.ImageSelectedListBox.ItemsData{2};
    app.ImageRemoveButtonPushed([]);
    tc.verifyEqual(app.ImageSelectedListBox.Items, {'scan2.png'});
    app.ImageAddAllButtonPushed([]);

    % batch over the Selected scans uses that file for scan1 and defaults for scan2
    app.RunAllButtonPushed([]);
    s = app.ResultsTable.Data;
    tc.verifyEqual(height(s), 2);
    tc.verifyTrue(all(s.Status == "done"));
    delete(own);
end

function testScoringTab(tc)
    % hand scoring: marks in the detail view, save and reload, comparison
    app = tc.TestData.app;
    scores = fullfile(tc.TestData.folder, 'scan1_scores.mat');
    tc.addTeardown(@() deleteIfThere(scores));
    app.ImageSelectedListBoxValueChanged(tc.TestData.image);
    app.CropDrawButtonPushed([20 30 640 840]);
    app.ReferenceBackButtonPushed([5 5 30 30]);
    app.WorkflowTabGroup.SelectedTab = app.GroundTruthTab;
    app.WorkflowTabGroupSelectionChanged([]);
    tc.verifyEqual({app.ViewADropDown.Value, app.ViewBDropDown.Value}, {'Crop', 'Crop'});

    app.ScoreAddRegionButtonPushed([100 100 200 300]);           % crop pixels
    clickDetail(app, [150 150], 'lesion');
    clickDetail(app, [160 200], 'uncertain');
    clickDetail(app, [500 800], 'lesion');                       % outside the region: ignored
    clickDetail(app, [500 700], 'leaf', 'Stroke', [500 700]);    % painted dots need no region
    clickDetail(app, [5 5], 'background', 'Stroke', [5 5]);
    app.ScoreOutlineButtonPushed([140 140; 160 140; 160 160; 140 160]);   % round the first mark
    s = app.state.score.S;
    tc.verifyEqual(size(s.regions), [1 4]);
    tc.verifyEqual(s.lesions.Type, {'lesion'; 'uncertain'});
    tc.verifyEqual(s.lesions.Region, [1; 1]);
    tc.verifyEqual(s.strokes.Type, {'leaf'; 'background'});
    tc.verifyNotEmpty(s.lesions.Outline{1});
    tc.verifyEqual(lesionScanToCrop([s.lesions.X(1) s.lesions.Y(1)], app.p), [150 150], 'AbsTol', 1e-9);
    tc.verifyNotEmpty(findobj(app.ViewBAxes, 'Tag', 'score'));    % marks drawn
    h = findobj(app.ViewBAxes, 'Type', 'image');
    before = mean(double(h.CData(:)));
    app.BrightenSlider.Value = 2;                                % display only: brighter
    app.ViewDropDownValueChanged([]);
    h = findobj(app.ViewBAxes, 'Type', 'image');
    tc.verifyGreaterThan(mean(double(h.CData(:))), before + 5);
    tc.verifyNotEmpty(findobj(app.ViewBAxes, 'Tag', 'score'));    % marks redrawn
    tc.verifyEqual(app.r.crop, lesionPipelineRun(tc.TestData.image, app.p, 'Until', 'crop').crop);
    app.BrightenSlider.Value = 0;
    app.ViewDropDownValueChanged([]);
    tc.verifyEqual(app.ScoreFileLabel.Text, 'unsaved changes');

    % region in the detail view; overview click moves the detail view
    app.ScoreShowRegionButtonPushed([]);
    b = app.ViewBAxes;
    tc.verifyTrue(b.XLim(1) < 100 && b.XLim(2) > 300 && b.YLim(1) < 100 && b.YLim(2) > 400 && diff(b.YLim) < 500);
    h = findobj(app.ViewAAxes, 'Type', 'image');
    h.ButtonDownFcn(h, struct('IntersectionPoint', [400 600 0]));
    tc.verifyEqual(mean(b.XLim), 400, 'AbsTol', 1);

    % delete, undo, delete
    clickDetail(app, [152 151], 'delete');
    tc.verifyEqual(height(app.state.score.S.lesions), 1);
    app.ScoreUndoButtonPushed([]);
    tc.verifyEqual(height(app.state.score.S.lesions), 2);
    clickDetail(app, [152 151], 'delete');

    app.ScoreSaveButtonPushed([]);
    tc.verifyTrue(isfile(scores));
    tc.verifySubstring(app.ScoreFileLabel.Text, 'saved');

    % comparison: runs the analysis without leaving the crop views
    app.ScoreEvaluateButtonPushed([]);
    tc.verifyTrue(ismember('lesions', app.state.done));
    tc.verifyEqual({app.ViewADropDown.Value, app.ViewBDropDown.Value}, {'Crop', 'Crop'});
    tc.verifyEqual(height(app.ScoreSummaryTable.Data), 28);
    app.ScoreShowCheckBox.Value = true;
    app.ScoreShowCheckBoxValueChanged([]);
    tc.verifySubstring(app.ScoreEvalLabel.Text, 'found');
    clickDetail(app, [170 250], 'lesion');                       % a new mark: out of date
    tc.verifySubstring(app.ScoreEvalLabel.Text, 'Out of date');

    % painted strokes, Shift+click delete, erase area
    clickDetail(app, [400 500], 'leaf', 'Stroke', [400 500; 450 520; 500 560]);
    clickDetail(app, [30 40], 'background', 'Stroke', [30 40]);          % a click: a dot
    s = app.state.score.S;
    tc.verifyEqual(s.strokes.Type(3:4), {'leaf'; 'background'});
    tc.verifyEqual(s.strokes.Width(3:4), [15; 15]);
    tc.verifyEqual(lesionScanToCrop(s.strokes.Points{3}, app.p), [400 500; 450 520; 500 560], 'AbsTol', 1e-9);
    clickDetail(app, [31 41], 'lesion', 'SelectionType', 'extend');      % deletes the dot, not [5 5]
    tc.verifyEqual(height(app.state.score.S.strokes), 3);
    app.ScoreEraseButtonPushed([440 490 20 40]);                          % cuts the stroke at its middle vertex
    s = app.state.score.S;
    tc.verifyEqual(height(s.strokes), 4);
    tc.verifyEqual(cellfun(@(v) size(v, 1), s.strokes.Points(3:4)), [1; 1]);
    app.ScoreUndoButtonPushed([]);
    tc.verifyEqual(height(app.state.score.S.strokes), 3);
    app.ScoreEvaluateButtonPushed([]);
    tc.verifyTrue(any(strcmp(app.ScoreSummaryTable.Data.Measure, 'Healthy leaf painted (px)')));
    tc.verifyGreaterThan(app.state.score.eval.summary.LeafStrokePixels, 100);

    % saved scores come back with the scan; leaving the tab clears the marks
    app.ImageSelectedListBoxValueChanged(tc.TestData.image);
    tc.verifyEqual(height(app.state.score.S.lesions), 1);
    tc.verifyEqual(height(app.state.score.S.strokes), 2);
    app.WorkflowTabGroup.SelectedTab = app.ResultsTab;
    app.WorkflowTabGroupSelectionChanged([]);
    tc.verifyEmpty(findobj(app.ViewBAxes, 'Tag', 'score'));
end

function clickDetail(app, xy, type, varargin)
% a click on the detail view's image, as the scoring tab receives it;
% extra fields: 'Stroke' (the drag), 'SelectionType'
    app.ScoreClickDropDown.Value = type;
    h = findobj(app.ViewBAxes, 'Type', 'image');
    ev = struct('IntersectionPoint', [xy 0], varargin{:});
    h.ButtonDownFcn(h, ev);
end

function testAddOpensFirstScan(tc)
    % with no scan open, adding scans to Selected opens the first;
    % Run current then runs every step on it
    app = tc.TestData.app;
    app.ImageFolderButtonPushed(tc.TestData.folder);
    app.ImageAddAllButtonPushed([]);
    tc.verifyEqual(app.state.imageFile, tc.TestData.image);
    tc.verifyEqual(app.ImageSelectedListBox.Value, tc.TestData.image);
    app.RunCurrentButtonPushed([]);
    tc.verifyTrue(ismember('lesions', app.state.done));
end

function deleteIfThere(f)
    if isfile(f), delete(f); end
end

function testColourSmoothingControls(tc)
    % the Crop panel's colour smoothing controls set the parameters and
    % mark the crop step (and everything after it) out of date
    app = tc.TestData.app;
    app.ImageSelectedListBoxValueChanged(tc.TestData.image);
    app.CropRunButtonPushed([]);
    tc.verifyFalse(app.CropColourSmoothCheckBox.Value);
    app.CropColourSmoothCheckBox.Value = true;
    app.CropColourSmoothCheckBoxValueChanged(struct('Source', app.CropColourSmoothCheckBox, ...
        'Value', true, 'PreviousValue', false));
    app.CropColourSigmaEditField.Value = 2;
    app.CropColourSigmaEditFieldValueChanged(struct('Source', app.CropColourSigmaEditField, ...
        'Value', 2, 'PreviousValue', 1.5));
    tc.verifyTrue(app.p.process.main.crop.colourSmoothUse);
    tc.verifyEqual(app.p.process.main.crop.colourSmoothSigma, 2);
    tc.verifyFalse(ismember('crop', app.state.done));
    app.CropRunButtonPushed([]);
    r = lesionPipelineRun(tc.TestData.image, app.p, 'Until', 'crop');
    tc.verifyEqual(app.r.crop, r.crop);
end
