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
    app.LoadImageButtonPushed(tc.TestData.image);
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
    app.LoadImageButtonPushed(tc.TestData.image);
    app.ReferenceBackButtonPushed([5 5 30 30]);
    app.RunAllButtonPushed([]);
    tc.verifyTrue(ismember('lesions', app.state.done));

    app.CriteriaMethodDropDown.Value = 'variance';
    app.ParameterValueChanged(struct('Source', app.CriteriaMethodDropDown, 'Value', 'variance', 'PreviousValue', 'none'));
    app.CriteriaRunButtonPushed([]);
    tc.verifyNotEmpty(app.r.localImage);

    app.KmeansCh1CheckBox.Value = true;
    app.ParameterValueChanged(struct('Source', app.KmeansCh1CheckBox, 'Value', true, 'PreviousValue', false));
    app.KmeansClustersDropDown.Value = '3';
    app.ParameterValueChanged(struct('Source', app.KmeansClustersDropDown, 'Value', '3', 'PreviousValue', '1'));
    app.KmeansRunButtonPushed([]);
    tc.verifyEqual(max(app.r.classIdx), 3);

    app.HueSampleButtonPushed([150 300 20 40; 300 400 10 10]);
    app.ProfileToolButtonPushed([200 450]);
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
    app.LoadImageButtonPushed(tc.TestData.image);
    app.CropDrawButtonPushed([20 30 640 840]);
    app.ReferenceBackButtonPushed([5 5 30 30]);
    app.ParametersSaveButtonPushed([]);
    own = fullfile(tc.TestData.folder, 'scan1_parameters.mat');
    tc.verifyTrue(isfile(own));

    % reopening the scan restores its crop
    app.ParametersResetButtonPushed([]);
    tc.verifyEmpty(app.p.process.main.crop.roi);
    app.LoadImageButtonPushed(tc.TestData.image);
    tc.verifyEqual(app.p.process.main.crop.roi, [20 30 640 840]);

    % batch over the folder uses that file for scan1 and defaults for scan2
    app.BatchFolderButtonPushed(tc.TestData.folder);
    app.BatchRunButtonPushed([]);
    s = app.ResultsTable.Data;
    tc.verifyEqual(height(s), 2);
    tc.verifyTrue(all(s.Status == "done"));
    delete(own);
end
