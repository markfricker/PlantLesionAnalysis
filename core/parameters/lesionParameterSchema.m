function s = lesionParameterSchema()
%LESIONPARAMETERSCHEMA  Factory default values for every pipeline parameter.
%   s = lesionParameterSchema() returns the nested parameter struct
%   s.<strand>.<module>.<step>.<field>, the same layout as AnalyzER's
%   funcParameterSchema. Constraints (option lists, bounds) for the fields
%   that need them are in lesionParameterSchemaMeta; everything else is
%   inferred from the default value.
%
%   Values reproduce the legacy GUIDE program legacy/Mgpathv1r6.m: its
%   OpeningFcn settings where it sets a control, otherwise the value saved
%   in Mgpathv1r6.fig. Numbers that r6 hard-codes inside its callbacks are
%   listed here too, marked "fixed in r6", so every number the analysis
%   uses is visible and editable. The legacy driver (debug/lesionLegacyRun)
%   refuses to run if one of those is changed, since r6 cannot honour it.
%
%   Interactive inputs (crop rectangle, colour reference rectangles,
%   calibration line, mask edits) are stored in the tree as well, so a
%   saved parameter set reproduces a whole analysis. Rectangles are
%   [x y width height] in pixels of the image they are drawn on (the
%   loaded image for the crop, the cropped image for everything else);
%   [] means "not set".
%
%   Live parameters are built by lesionParameters (defaults + profile +
%   per-dataset overrides).

s = struct();

% ===================== FILE =====================
% r6 Load panel: chk_rotate. When ticked, r6 complements the loaded image
% for display and rotates the crop by 90 degrees.
s.file.main.load.rotate = false;

% r6 Calibrate button: a line drawn on the image and its length in mm.
% With use = false the calibration stays at r6's default of 1 mm/pixel.
s.file.main.calibration.use = false;
s.file.main.calibration.line = [];          % 2x2 [x1 y1; x2 y2], pixels
s.file.main.calibration.lengthMm = 1;

% ===================== PROCESS =====================
% r6 Crop button. roi = [] uses the whole image.
s.process.main.crop.roi = [];
s.process.main.crop.subsampleUse = false;   % chk_subsample
s.process.main.crop.subsampleKernel = 3;    % pop_kernel: median filter size; image shrinks by (kernel+1)/2
% Not in r6: smooth the colour (Cb, Cr) of scans that went through JPEG
% compression, whose colour is stored at reduced resolution in 8x8 blocks
% and leaves small false lesions. Brightness (Y) is untouched.
s.process.main.crop.colourSmoothUse = false;
s.process.main.crop.colourSmoothSigma = 1.5; % Gaussian sigma, pixels of the loaded image

% r6 colour calibration buttons (Back / Leaf / Lesion). Each rectangle
% gives the mean and SD of R,G,B,H,S,V used by the 'bk - SD' / 'bk + SD'
% leaf criteria (background only) and as reference lines on the plots.
s.process.main.reference.backRoi = [];
s.process.main.reference.leafRoi = [];
s.process.main.reference.lesionRoi = [];

% r6 Shading button: flat-field correction of the intensity (V) channel.
s.process.background.shading.use = false;
s.process.background.shading.subsample = 5;     % fixed in r6
s.process.background.shading.erodeSize = 5;     % fixed in r6
s.process.background.shading.smoothSize = 15;   % fixed in r6

% ===================== LEAF =====================
% r6 Segment button: up to three threshold criteria, combined with AND.
s.leaf.segmentation.criterion1.use = true;          % chk_C1
s.leaf.segmentation.criterion1.channel = 'blue';    % pop_criteria1
s.leaf.segmentation.criterion1.method = 'auto';     % pop_C1
s.leaf.segmentation.criterion1.value = 1;           % txt_C1 (used by the comparison methods)
s.leaf.segmentation.criterion2.use = false;
s.leaf.segmentation.criterion2.channel = 'red';
s.leaf.segmentation.criterion2.method = 'auto';
s.leaf.segmentation.criterion2.value = 1;
s.leaf.segmentation.criterion3.use = false;
s.leaf.segmentation.criterion3.channel = 'red';
s.leaf.segmentation.criterion3.method = 'auto';
s.leaf.segmentation.criterion3.value = 1;
s.leaf.segmentation.criteria.sdFactor = 3;          % pop_SD: multiplier for 'bk - SD' / 'bk + SD'
s.leaf.segmentation.cleanup.medianSize = 5;         % fixed in r6
s.leaf.segmentation.cleanup.minAreaUse = true;      % chk_area
s.leaf.segmentation.cleanup.minArea = 10000;        % txt_area, pixels

% r6 edit controls. Each list is a cell array of N x 2 [x y] vertex
% arrays, the same as r6's handles.edits (and its saved edit .mat files).
% Applied in r6's order: add lines, delete lines, add areas, delete areas.
s.leaf.segmentation.edit.use = false;
s.leaf.segmentation.edit.lineThickness = 3;         % pop_line_thickness
s.leaf.segmentation.edit.addLine = {};
s.leaf.segmentation.edit.delLine = {};
s.leaf.segmentation.edit.addArea = {};
s.leaf.segmentation.edit.delArea = {};

% r6 Colour analysis panel: hue histogram range and the yellow / green
% hue bands used for the green-to-yellow ratio.
s.leaf.colour.hueScale.min = 0.08;          % txt_cs_min
s.leaf.colour.hueScale.max = 0.25;          % txt_cs_max
s.leaf.colour.hueScale.increment = 0.005;   % txt_cs_inc
s.leaf.colour.bands.yellowMin = 0.09;       % txt_T1
s.leaf.colour.bands.yellowMax = 0.16;       % txt_T2
s.leaf.colour.bands.greenMin = 0.17;        % txt_T3
s.leaf.colour.bands.greenMax = 0.24;        % txt_T4
s.leaf.colour.maxIntensity.nPixels = 1000;  % fixed in r6: brightest pixels averaged for each leaf's MaxInt

% r6 Pre-processing panel (Process button).
s.leaf.process.align.use = true;            % chk_align: rotate each leaf upright
s.leaf.process.veins.use = true;            % chk_veins
s.leaf.process.veins.medianLength = 50;     % fixed in r6: column median filter length
s.leaf.process.veins.smoothSize = 7;        % fixed in r6
s.leaf.process.mask.border = 5;             % txt_border: erosion of the leaf mask, pixels

% ===================== LESION =====================
% r6 Lesion detection panel (Lesions button): a Mexican-hat filter,
% stretched by 'aspect' along the leaf, applied at scales min:step:max to
% the enabled channels.
s.lesion.detection.hue.use = true;              % chk_lesion_H
s.lesion.detection.hue.sign = 'neg';            % pop_sign_H
s.lesion.detection.saturation.use = false;      % chk_lesion_S
s.lesion.detection.saturation.sign = 'neg';     % pop_sign_S
s.lesion.detection.intensity.use = true;        % chk_lesion_I
s.lesion.detection.intensity.sign = 'neg';      % pop_sign_I
s.lesion.detection.scale.min = 7;               % pop_scale_min, pixels
s.lesion.detection.scale.max = 13;              % pop_scale_max, pixels
s.lesion.detection.scale.step = 2;              % fixed in r6
s.lesion.detection.scale.aspect = 3;            % txt_aspect
s.lesion.detection.threshold.correlation = 0.05;    % txt_corr_thresh: minimum filter response
s.lesion.detection.threshold.intensity = 0.1;       % txt_int_thresh: fraction of each region's peak

% ===================== CLUSTER (optional) =====================
% r6 Criteria button: a local texture/intensity image inside the mask.
s.cluster.main.criteria.use = false;
s.cluster.main.criteria.method = 'none';        % pop_criteria
s.cluster.main.criteria.channel = 'Red';        % pop_criteria_channel
s.cluster.main.criteria.size = 3;               % pop_criteria_size, pixels

% r6 kmeans button.
s.cluster.main.kmeans.use = false;
s.cluster.main.kmeans.mode = 'RGB';             % pop_Kmode
s.cluster.main.kmeans.nClusters = 1;            % pop_nClust
s.cluster.main.kmeans.distance = 'sqEuclidean'; % pop_Kdistance
s.cluster.main.kmeans.sampling = 100;           % pop_kmeans_sample: every n-th masked pixel
s.cluster.main.kmeans.channel1Use = false;      % chk_Ch1_C
s.cluster.main.kmeans.channel2Use = false;      % chk_Ch2_C
s.cluster.main.kmeans.channel3Use = false;      % chk_Ch3_C
s.cluster.main.kmeans.lesionUse = false;        % chk_L
s.cluster.main.kmeans.criteriaUse = false;      % chk_C
end
