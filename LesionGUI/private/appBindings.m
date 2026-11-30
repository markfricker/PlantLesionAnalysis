function b = appBindings()
%APPBINDINGS  Which app control shows which parameter.
%   b = appBindings() returns an N x 3 cell: component name, parameter path
%   (lesionParameterSchema), and the analysis step that has to be rerun
%   when it changes (lesionPipelineSteps). Every control listed uses the
%   shared ParameterValueChanged callback; dropdown items come from the
%   parameter's option list (lesionParameterSchemaMeta).

    b = {
        'RotateCheckBox',             'file.main.load.rotate',                 'crop'
        'CalibrationUseCheckBox',     'file.main.calibration.use',             'crop'
        'CalibrationLengthEditField', 'file.main.calibration.lengthMm',        'crop'
        'CropSubsampleCheckBox',      'process.main.crop.subsampleUse',        'crop'
        'CropKernelDropDown',         'process.main.crop.subsampleKernel',     'crop'
        'ShadingCheckBox',            'process.background.shading.use',        'shading'
        'SegmentSDDropDown',          'leaf.segmentation.criteria.sdFactor',   'segment'
        'SegmentMinAreaCheckBox',     'leaf.segmentation.cleanup.minAreaUse',  'segment'
        'SegmentMinAreaEditField',    'leaf.segmentation.cleanup.minArea',     'segment'
        'EditThicknessDropDown',      'leaf.segmentation.edit.lineThickness',  'edit'
        'HueMinEditField',            'leaf.colour.hueScale.min',              'colour'
        'HueMaxEditField',            'leaf.colour.hueScale.max',              'colour'
        'HueStepEditField',           'leaf.colour.hueScale.increment',        'colour'
        'YellowMinEditField',         'leaf.colour.bands.yellowMin',           'colour'
        'YellowMaxEditField',         'leaf.colour.bands.yellowMax',           'colour'
        'GreenMinEditField',          'leaf.colour.bands.greenMin',            'colour'
        'GreenMaxEditField',          'leaf.colour.bands.greenMax',            'colour'
        'AlignCheckBox',              'leaf.process.align.use',                'process'
        'VeinsCheckBox',              'leaf.process.veins.use',                'process'
        'BorderEditField',            'leaf.process.mask.border',              'process'
        'HueUseCheckBox',             'lesion.detection.hue.use',              'lesions'
        'HueSignDropDown',            'lesion.detection.hue.sign',             'lesions'
        'SatUseCheckBox',             'lesion.detection.saturation.use',       'lesions'
        'SatSignDropDown',            'lesion.detection.saturation.sign',      'lesions'
        'IntUseCheckBox',             'lesion.detection.intensity.use',        'lesions'
        'IntSignDropDown',            'lesion.detection.intensity.sign',       'lesions'
        'ScaleMinDropDown',           'lesion.detection.scale.min',            'lesions'
        'ScaleMaxDropDown',           'lesion.detection.scale.max',            'lesions'
        'AspectEditField',            'lesion.detection.scale.aspect',         'lesions'
        'CorrEditField',              'lesion.detection.threshold.correlation', 'lesions'
        'PeakEditField',              'lesion.detection.threshold.intensity',  'lesions'
        'CriteriaUseCheckBox',        'cluster.main.criteria.use',             'criteria'
        'CriteriaMethodDropDown',     'cluster.main.criteria.method',          'criteria'
        'CriteriaChannelDropDown',    'cluster.main.criteria.channel',         'criteria'
        'CriteriaSizeDropDown',       'cluster.main.criteria.size',            'criteria'
        'KmeansUseCheckBox',          'cluster.main.kmeans.use',               'kmeans'
        'KmeansModeDropDown',         'cluster.main.kmeans.mode',              'kmeans'
        'KmeansClustersDropDown',     'cluster.main.kmeans.nClusters',         'kmeans'
        'KmeansDistanceDropDown',     'cluster.main.kmeans.distance',          'kmeans'
        'KmeansSamplingDropDown',     'cluster.main.kmeans.sampling',          'kmeans'
        'KmeansCh1CheckBox',          'cluster.main.kmeans.channel1Use',       'kmeans'
        'KmeansCh2CheckBox',          'cluster.main.kmeans.channel2Use',       'kmeans'
        'KmeansCh3CheckBox',          'cluster.main.kmeans.channel3Use',       'kmeans'
        'KmeansLesionCheckBox',       'cluster.main.kmeans.lesionUse',         'kmeans'
        'KmeansCriteriaCheckBox',     'cluster.main.kmeans.criteriaUse',       'kmeans'
        };
    for k = 1:3
        c = sprintf('leaf.segmentation.criterion%d', k);
        b(end+1:end+4, :) = {
            sprintf('SegmentC%dUseCheckBox', k),     [c '.use'],     'segment'
            sprintf('SegmentC%dChannelDropDown', k), [c '.channel'], 'segment'
            sprintf('SegmentC%dMethodDropDown', k),  [c '.method'],  'segment'
            sprintf('SegmentC%dValueEditField', k),  [c '.value'],   'segment'};
    end
end
