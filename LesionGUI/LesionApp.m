classdef LesionApp < matlab.apps.App

    % Used to locate and load the app's XML configuration file
    properties (Access = public, Constant)
        AppConfigFilename = './LesionApp.xml'; % File path to the app configuration file containing component layout and settings
    end

    % Properties that correspond to app components
    properties (Access = public)
        MainScreen                      matlab.ui.Figure
        Panel_2                         matlab.ui.container.Panel
        ImagecontrolsPanel              matlab.ui.container.Panel
        BrightenSlider                  matlab.ui.control.Slider
        BrightenLabel                   matlab.ui.control.Label
        ViewBLayerDropDown              matlab.ui.control.DropDown
        ViewBDropDown                   matlab.ui.control.DropDown
        FitButton                       matlab.ui.control.Button
        LinkCheckBox                    matlab.ui.control.CheckBox
        OverlayCheckBox                 matlab.ui.control.CheckBox
        ViewALayerDropDown              matlab.ui.control.DropDown
        ViewADropDown                   matlab.ui.control.DropDown
        StatusLabel                     matlab.ui.control.Label
        WorkflowTabGroup                matlab.ui.container.TabGroup
        FileTab                         matlab.ui.container.Tab
        BatchPanel                      matlab.ui.container.Panel
        BatchStatusLabel                matlab.ui.control.Label
        BatchRunButton                  matlab.ui.control.Button
        BatchOverlayCheckBox            matlab.ui.control.CheckBox
        BatchNoteLabel                  matlab.ui.control.Label
        CalibrationPanel                matlab.ui.container.Panel
        CalibrationResultLabel          matlab.ui.control.Label
        CalibrationLengthEditField      matlab.ui.control.NumericEditField
        CalibrationLengthLabel          matlab.ui.control.Label
        CalibrationDpiButton            matlab.ui.control.Button
        CalibrationDrawButton           matlab.ui.control.Button
        CalibrationUseCheckBox          matlab.ui.control.CheckBox
        ParametersPanel                 matlab.ui.container.Panel
        ParametersSourceLabel           matlab.ui.control.Label
        ParametersEditButton            matlab.ui.control.Button
        ParametersResetButton           matlab.ui.control.Button
        ParametersSaveAsButton          matlab.ui.control.Button
        ParametersSaveButton            matlab.ui.control.Button
        ParametersLoadButton            matlab.ui.control.Button
        ProfileDropDown                 matlab.ui.control.DropDown
        ProfileLabel                    matlab.ui.control.Label
        ImageFilePanel                  matlab.ui.container.Panel
        RunAllLabel                     matlab.ui.control.Label
        RunAllButton                    matlab.ui.control.Button
        ImageSizeLabel                  matlab.ui.control.Label
        RotateCheckBox                  matlab.ui.control.CheckBox
        ImageFileLabel                  matlab.ui.control.Label
        LoadImageButton                 matlab.ui.control.Button
        ImageRemoveAllButton            matlab.ui.control.Button
        ImageRemoveButton               matlab.ui.control.Button
        ImageAddAllButton               matlab.ui.control.Button
        ImageAddButton                  matlab.ui.control.Button
        ImageSelectedListBox            matlab.ui.control.ListBox
        ImageInFolderListBox            matlab.ui.control.ListBox
        ImageSelectedLabel              matlab.ui.control.Label
        ImageInFolderLabel              matlab.ui.control.Label
        ImageExtAllCheckBox             matlab.ui.control.CheckBox
        ImageExtJpgCheckBox             matlab.ui.control.CheckBox
        ImageExtPngCheckBox             matlab.ui.control.CheckBox
        ImageExtTifCheckBox             matlab.ui.control.CheckBox
        ImageFolderLabel                matlab.ui.control.Label
        ImageFolderButton               matlab.ui.control.Button
        LeavesTab                       matlab.ui.container.Tab
        EditPanel                       matlab.ui.container.Panel
        EditCountLabel                  matlab.ui.control.Label
        EditLoadButton                  matlab.ui.control.Button
        EditThicknessDropDown           matlab.ui.control.DropDown
        EditThicknessLabel              matlab.ui.control.Label
        EditClearButton                 matlab.ui.control.Button
        EditUndoButton                  matlab.ui.control.Button
        EditDelAreaButton               matlab.ui.control.Button
        EditAddAreaButton               matlab.ui.control.Button
        EditDelLineButton               matlab.ui.control.Button
        EditAddLineButton               matlab.ui.control.Button
        SegmentPanel                    matlab.ui.container.Panel
        SegmentRunButton                matlab.ui.control.Button
        SegmentMinAreaEditField         matlab.ui.control.NumericEditField
        SegmentMinAreaCheckBox          matlab.ui.control.CheckBox
        SegmentSDDropDown               matlab.ui.control.DropDown
        SegmentSDLabel                  matlab.ui.control.Label
        SegmentC3ThresholdLabel         matlab.ui.control.Label
        SegmentC3ValueEditField         matlab.ui.control.NumericEditField
        SegmentC3MethodDropDown         matlab.ui.control.DropDown
        SegmentC3ChannelDropDown        matlab.ui.control.DropDown
        SegmentC3UseCheckBox            matlab.ui.control.CheckBox
        SegmentC2ThresholdLabel         matlab.ui.control.Label
        SegmentC2ValueEditField         matlab.ui.control.NumericEditField
        SegmentC2MethodDropDown         matlab.ui.control.DropDown
        SegmentC2ChannelDropDown        matlab.ui.control.DropDown
        SegmentC2UseCheckBox            matlab.ui.control.CheckBox
        SegmentC1ThresholdLabel         matlab.ui.control.Label
        SegmentC1ValueEditField         matlab.ui.control.NumericEditField
        SegmentC1MethodDropDown         matlab.ui.control.DropDown
        SegmentC1ChannelDropDown        matlab.ui.control.DropDown
        SegmentC1UseCheckBox            matlab.ui.control.CheckBox
        SegmentThresholdHeadLabel       matlab.ui.control.Label
        SegmentValueLabel               matlab.ui.control.Label
        SegmentMethodLabel              matlab.ui.control.Label
        SegmentChannelLabel             matlab.ui.control.Label
        SegmentUseLabel                 matlab.ui.control.Label
        ReferencePanel                  matlab.ui.container.Panel
        ReferenceTable                  matlab.ui.control.Table
        ShadingCheckBox                 matlab.ui.control.CheckBox
        ReferenceClearButton            matlab.ui.control.Button
        ReferenceLesionButton           matlab.ui.control.Button
        ReferenceLeafButton             matlab.ui.control.Button
        ReferenceBackButton             matlab.ui.control.Button
        CropPanel                       matlab.ui.container.Panel
        CropColourSmoothCheckBox        matlab.ui.control.CheckBox
        CropColourSigmaEditField        matlab.ui.control.NumericEditField
        CropColourSigmaEditFieldLabel   matlab.ui.control.Label
        CropRoiLabel                    matlab.ui.control.Label
        CropKernelDropDown              matlab.ui.control.DropDown
        CropKernelLabel                 matlab.ui.control.Label
        CropSubsampleCheckBox           matlab.ui.control.CheckBox
        CropRunButton                   matlab.ui.control.Button
        CropWholeButton                 matlab.ui.control.Button
        CropAutoButton                  matlab.ui.control.Button
        CropDrawButton                  matlab.ui.control.Button
        LesionsTab                      matlab.ui.container.Tab
        DetectPanel                     matlab.ui.container.Panel
        DetectRunButton                 matlab.ui.control.Button
        DetectInfoLabel                 matlab.ui.control.Label
        ProfileToolButton               matlab.ui.control.Button
        PeakEditField                   matlab.ui.control.NumericEditField
        PeakLabel                       matlab.ui.control.Label
        CorrEditField                   matlab.ui.control.NumericEditField
        CorrLabel                       matlab.ui.control.Label
        AspectEditField                 matlab.ui.control.NumericEditField
        AspectLabel                     matlab.ui.control.Label
        ScaleMaxDropDown                matlab.ui.control.DropDown
        ScaleMaxLabel                   matlab.ui.control.Label
        ScaleMinDropDown                matlab.ui.control.DropDown
        ScaleMinLabel                   matlab.ui.control.Label
        IntSignDropDown                 matlab.ui.control.DropDown
        IntUseCheckBox                  matlab.ui.control.CheckBox
        SatSignDropDown                 matlab.ui.control.DropDown
        SatUseCheckBox                  matlab.ui.control.CheckBox
        HueSignDropDown                 matlab.ui.control.DropDown
        HueUseCheckBox                  matlab.ui.control.CheckBox
        ProcessPanel                    matlab.ui.container.Panel
        BorderEditField                 matlab.ui.control.NumericEditField
        BorderLabel                     matlab.ui.control.Label
        VeinsCheckBox                   matlab.ui.control.CheckBox
        AlignCheckBox                   matlab.ui.control.CheckBox
        ColourPanel                     matlab.ui.container.Panel
        HueSampleButton                 matlab.ui.control.Button
        GreenMaxEditField               matlab.ui.control.NumericEditField
        GreenMinEditField               matlab.ui.control.NumericEditField
        GreenLabel                      matlab.ui.control.Label
        YellowMaxEditField              matlab.ui.control.NumericEditField
        YellowMinEditField              matlab.ui.control.NumericEditField
        YellowLabel                     matlab.ui.control.Label
        HueStepEditField                matlab.ui.control.NumericEditField
        HueStepLabel                    matlab.ui.control.Label
        HueMaxEditField                 matlab.ui.control.NumericEditField
        HueMinEditField                 matlab.ui.control.NumericEditField
        HueRangeLabel                   matlab.ui.control.Label
        ResultsTab                      matlab.ui.container.Tab
        ExportPanel                     matlab.ui.container.Panel
        ExportStatusLabel               matlab.ui.control.Label
        ExportWorkspaceButton           matlab.ui.control.Button
        ExportImagesButton              matlab.ui.control.Button
        ExportExcelButton               matlab.ui.control.Button
        PlotPanel                       matlab.ui.container.Panel
        PlotMmCheckBox                  matlab.ui.control.CheckBox
        PlotLogCheckBox                 matlab.ui.control.CheckBox
        PlotHueButton                   matlab.ui.control.Button
        PlotLesionDarkButton            matlab.ui.control.Button
        PlotLesionSizeButton            matlab.ui.control.Button
        PlotLeavesButton                matlab.ui.control.Button
        ResultsTable                    matlab.ui.control.Table
        ResultsCountLabel               matlab.ui.control.Label
        ResultsTableDropDown            matlab.ui.control.DropDown
        GroundTruthTab                  matlab.ui.container.Tab
        ScoreEvalPanel                  matlab.ui.container.Panel
        ScoreEvalLabel                  matlab.ui.control.Label
        ScoreSummaryTable               matlab.ui.control.Table
        ScoreEvaluateButton             matlab.ui.control.Button
        ScoreShowCheckBox               matlab.ui.control.CheckBox
        ScoreToleranceEditField         matlab.ui.control.NumericEditField
        ScoreToleranceLabel             matlab.ui.control.Label
        ScoreMarksPanel                 matlab.ui.container.Panel
        ScoreCountsLabel                matlab.ui.control.Label
        ScoreSaveButton                 matlab.ui.control.Button
        ScoreEraseButton                matlab.ui.control.Button
        ScoreUndoButton                 matlab.ui.control.Button
        ScoreOutlineButton              matlab.ui.control.Button
        ScoreClickHintLabel             matlab.ui.control.Label
        ScoreBrushEditField             matlab.ui.control.NumericEditField
        ScoreBrushLabel                 matlab.ui.control.Label
        ScoreClickDropDown              matlab.ui.control.DropDown
        ScoreClickLabel                 matlab.ui.control.Label
        ScoreWholeButton                matlab.ui.control.Button
        ScoreShowRegionButton           matlab.ui.control.Button
        ScoreDeleteRegionButton         matlab.ui.control.Button
        ScoreAddRegionButton            matlab.ui.control.Button
        ScoreRegionListBox              matlab.ui.control.ListBox
        ScoreRegionsLabel               matlab.ui.control.Label
        ScoreFileLabel                  matlab.ui.control.Label
        ScoreScorerEditField            matlab.ui.control.EditField
        ScoreScorerLabel                matlab.ui.control.Label
        Panel                           matlab.ui.container.Panel
        PlotAxes3                       matlab.ui.control.UIAxes
        PlotAxes2                       matlab.ui.control.UIAxes
        PlotAxes1                       matlab.ui.control.UIAxes
        ViewBAxes                       matlab.ui.control.UIAxes
        ViewAAxes                       matlab.ui.control.UIAxes
    end

    properties (Access = public)
        p % live parameters (lesionParameters)
        r % results so far (lesionPipelineStep)
        state % app state: file names, step status, undo, views
    end

    % Callbacks that handle component events
    methods

        % Code that executes after component creation
        function startupFcn(app)
            appStartup(app)
        end

        % Close request function: MainScreen
        function MainScreenCloseRequest(app, event)
            appClose(app)
            delete(app)
        end

        % Button pushed function: ImageFolderButton
        function ImageFolderButtonPushed(app, event)
            appAction(app, 'ImageFolderButtonPushed', event)
        end

        % Value changed function: ImageExtAllCheckBox, ImageExtJpgCheckBox, 
        % ...and 2 other components
        function ImageExtCheckBoxValueChanged(app, event)
            appAction(app, 'ImageExtCheckBoxValueChanged', event)
        end

        % Button pushed function: ImageAddButton
        function ImageAddButtonPushed(app, event)
            appAction(app, 'ImageAddButtonPushed', event)
        end

        % Button pushed function: ImageAddAllButton
        function ImageAddAllButtonPushed(app, event)
            appAction(app, 'ImageAddAllButtonPushed', event)
        end

        % Button pushed function: ImageRemoveButton
        function ImageRemoveButtonPushed(app, event)
            appAction(app, 'ImageRemoveButtonPushed', event)
        end

        % Button pushed function: ImageRemoveAllButton
        function ImageRemoveAllButtonPushed(app, event)
            appAction(app, 'ImageRemoveAllButtonPushed', event)
        end

        % Value changed function: ImageSelectedListBox
        function ImageSelectedListBoxValueChanged(app, event)
            appAction(app, 'ImageSelectedListBoxValueChanged', event)
        end

        % Button pushed function: LoadImageButton
        function LoadImageButtonPushed(app, event)
            appAction(app, 'LoadImageButtonPushed', event)
        end

        % Value changed function: AlignCheckBox, AspectEditField, 
        % ...and 41 other components
        function ParameterValueChanged(app, event)
            appParameterChanged(app, event)
        end

        % Button pushed function: RunAllButton
        function RunAllButtonPushed(app, event)
            appAction(app, 'RunAllButtonPushed', event)
        end

        % Value changed function: ProfileDropDown
        function ProfileDropDownValueChanged(app, event)
            appAction(app, 'ProfileDropDownValueChanged', event)
        end

        % Button pushed function: ParametersLoadButton
        function ParametersLoadButtonPushed(app, event)
            appAction(app, 'ParametersLoadButtonPushed', event)
        end

        % Button pushed function: ParametersSaveButton
        function ParametersSaveButtonPushed(app, event)
            appAction(app, 'ParametersSaveButtonPushed', event)
        end

        % Button pushed function: ParametersSaveAsButton
        function ParametersSaveAsButtonPushed(app, event)
            appAction(app, 'ParametersSaveAsButtonPushed', event)
        end

        % Button pushed function: ParametersResetButton
        function ParametersResetButtonPushed(app, event)
            appAction(app, 'ParametersResetButtonPushed', event)
        end

        % Button pushed function: ParametersEditButton
        function ParametersEditButtonPushed(app, event)
            appAction(app, 'ParametersEditButtonPushed', event)
        end

        % Button pushed function: CalibrationDrawButton
        function CalibrationDrawButtonPushed(app, event)
            appAction(app, 'CalibrationDrawButtonPushed', event)
        end

        % Button pushed function: CalibrationDpiButton
        function CalibrationDpiButtonPushed(app, event)
            appAction(app, 'CalibrationDpiButtonPushed', event)
        end

        % Value changed function: BatchOverlayCheckBox
        function BatchOverlayCheckBoxValueChanged(app, event)
            appAction(app, 'BatchOverlayCheckBoxValueChanged', event)
        end

        % Button pushed function: BatchRunButton
        function BatchRunButtonPushed(app, event)
            appAction(app, 'BatchRunButtonPushed', event)
        end

        % Button pushed function: CropDrawButton
        function CropDrawButtonPushed(app, event)
            appAction(app, 'CropDrawButtonPushed', event)
        end

        % Button pushed function: CropAutoButton
        function CropAutoButtonPushed(app, event)
            appAction(app, 'CropAutoButtonPushed', event)
        end

        % Button pushed function: CropWholeButton
        function CropWholeButtonPushed(app, event)
            appAction(app, 'CropWholeButtonPushed', event)
        end

        % Button pushed function: CropRunButton
        function CropRunButtonPushed(app, event)
            appAction(app, 'CropRunButtonPushed', event)
        end

        % Button pushed function: ReferenceBackButton
        function ReferenceBackButtonPushed(app, event)
            appAction(app, 'ReferenceBackButtonPushed', event)
        end

        % Button pushed function: ReferenceLeafButton
        function ReferenceLeafButtonPushed(app, event)
            appAction(app, 'ReferenceLeafButtonPushed', event)
        end

        % Button pushed function: ReferenceLesionButton
        function ReferenceLesionButtonPushed(app, event)
            appAction(app, 'ReferenceLesionButtonPushed', event)
        end

        % Button pushed function: ReferenceClearButton
        function ReferenceClearButtonPushed(app, event)
            appAction(app, 'ReferenceClearButtonPushed', event)
        end

        % Button pushed function: SegmentRunButton
        function SegmentRunButtonPushed(app, event)
            appAction(app, 'SegmentRunButtonPushed', event)
        end

        % Button pushed function: EditAddLineButton
        function EditAddLineButtonPushed(app, event)
            appAction(app, 'EditAddLineButtonPushed', event)
        end

        % Button pushed function: EditDelLineButton
        function EditDelLineButtonPushed(app, event)
            appAction(app, 'EditDelLineButtonPushed', event)
        end

        % Button pushed function: EditAddAreaButton
        function EditAddAreaButtonPushed(app, event)
            appAction(app, 'EditAddAreaButtonPushed', event)
        end

        % Button pushed function: EditDelAreaButton
        function EditDelAreaButtonPushed(app, event)
            appAction(app, 'EditDelAreaButtonPushed', event)
        end

        % Button pushed function: EditUndoButton
        function EditUndoButtonPushed(app, event)
            appAction(app, 'EditUndoButtonPushed', event)
        end

        % Button pushed function: EditClearButton
        function EditClearButtonPushed(app, event)
            appAction(app, 'EditClearButtonPushed', event)
        end

        % Button pushed function: EditLoadButton
        function EditLoadButtonPushed(app, event)
            appAction(app, 'EditLoadButtonPushed', event)
        end

        % Button pushed function: HueSampleButton
        function HueSampleButtonPushed(app, event)
            appAction(app, 'HueSampleButtonPushed', event)
        end

        % Button pushed function: ProfileToolButton
        function ProfileToolButtonPushed(app, event)
            appAction(app, 'ProfileToolButtonPushed', event)
        end

        % Button pushed function: DetectRunButton
        function DetectRunButtonPushed(app, event)
            appAction(app, 'DetectRunButtonPushed', event)
        end

        % Value changed function: ResultsTableDropDown
        function ResultsTableDropDownValueChanged(app, event)
            appAction(app, 'ResultsTableDropDownValueChanged', event)
        end

        % Button pushed function: PlotLeavesButton
        function PlotLeavesButtonPushed(app, event)
            appAction(app, 'PlotLeavesButtonPushed', event)
        end

        % Button pushed function: PlotLesionSizeButton
        function PlotLesionSizeButtonPushed(app, event)
            appAction(app, 'PlotLesionSizeButtonPushed', event)
        end

        % Button pushed function: PlotLesionDarkButton
        function PlotLesionDarkButtonPushed(app, event)
            appAction(app, 'PlotLesionDarkButtonPushed', event)
        end

        % Button pushed function: PlotHueButton
        function PlotHueButtonPushed(app, event)
            appAction(app, 'PlotHueButtonPushed', event)
        end

        % Value changed function: PlotLogCheckBox
        function PlotLogCheckBoxValueChanged(app, event)
            appAction(app, 'PlotLogCheckBoxValueChanged', event)
        end

        % Value changed function: PlotMmCheckBox
        function PlotMmCheckBoxValueChanged(app, event)
            appAction(app, 'PlotMmCheckBoxValueChanged', event)
        end

        % Button pushed function: ExportExcelButton
        function ExportExcelButtonPushed(app, event)
            appAction(app, 'ExportExcelButtonPushed', event)
        end

        % Button pushed function: ExportImagesButton
        function ExportImagesButtonPushed(app, event)
            appAction(app, 'ExportImagesButtonPushed', event)
        end

        % Button pushed function: ExportWorkspaceButton
        function ExportWorkspaceButtonPushed(app, event)
            appAction(app, 'ExportWorkspaceButtonPushed', event)
        end

        % Selection change function: WorkflowTabGroup
        function WorkflowTabGroupSelectionChanged(app, event)
            appAction(app, 'WorkflowTabGroupSelectionChanged', event)
        end

        % Value changed function: ScoreRegionListBox
        function ScoreRegionListBoxValueChanged(app, event)
            appAction(app, 'ScoreRegionListBoxValueChanged', event)
        end

        % Button pushed function: ScoreAddRegionButton
        function ScoreAddRegionButtonPushed(app, event)
            appAction(app, 'ScoreAddRegionButtonPushed', event)
        end

        % Button pushed function: ScoreDeleteRegionButton
        function ScoreDeleteRegionButtonPushed(app, event)
            appAction(app, 'ScoreDeleteRegionButtonPushed', event)
        end

        % Button pushed function: ScoreShowRegionButton
        function ScoreShowRegionButtonPushed(app, event)
            appAction(app, 'ScoreShowRegionButtonPushed', event)
        end

        % Button pushed function: ScoreWholeButton
        function ScoreWholeButtonPushed(app, event)
            appAction(app, 'ScoreWholeButtonPushed', event)
        end

        % Button pushed function: ScoreOutlineButton
        function ScoreOutlineButtonPushed(app, event)
            appAction(app, 'ScoreOutlineButtonPushed', event)
        end

        % Button pushed function: ScoreUndoButton
        function ScoreUndoButtonPushed(app, event)
            appAction(app, 'ScoreUndoButtonPushed', event)
        end

        % Button pushed function: ScoreSaveButton
        function ScoreSaveButtonPushed(app, event)
            appAction(app, 'ScoreSaveButtonPushed', event)
        end

        % Value changed function: ScoreShowCheckBox
        function ScoreShowCheckBoxValueChanged(app, event)
            appAction(app, 'ScoreShowCheckBoxValueChanged', event)
        end

        % Button pushed function: ScoreEvaluateButton
        function ScoreEvaluateButtonPushed(app, event)
            appAction(app, 'ScoreEvaluateButtonPushed', event)
        end

        % Button pushed function: ScoreEraseButton
        function ScoreEraseButtonPushed(app, event)
            appAction(app, 'ScoreEraseButtonPushed', event)
        end

        % Value changed function: BrightenSlider, OverlayCheckBox, 
        % ...and 4 other components
        function ViewDropDownValueChanged(app, event)
            appAction(app, 'ViewDropDownValueChanged', event)
        end

        % Value changed function: LinkCheckBox
        function LinkCheckBoxValueChanged(app, event)
            appAction(app, 'LinkCheckBoxValueChanged', event)
        end

        % Button pushed function: FitButton
        function FitButtonPushed(app, event)
            appAction(app, 'FitButtonPushed', event)
        end

        % Value changed function: CropColourSigmaEditField
        function CropColourSigmaEditFieldValueChanged(app, event)
            appParameterChanged(app, event)
        end

        % Value changed function: CropColourSmoothCheckBox
        function CropColourSmoothCheckBoxValueChanged(app, event)
            appParameterChanged(app, event)
        end
    end

    % App creation
    methods (Access = public)

        % Construct app
        function app = LesionApp(varargin)
            app = app@matlab.apps.App(varargin{:});

            if nargout == 0
                clear app
            end
        end
    end
end