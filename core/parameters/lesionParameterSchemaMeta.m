function m = lesionParameterSchemaMeta()
%LESIONPARAMETERSCHEMAMETA  Metadata for parameters that need a constraint.
%   m = lesionParameterSchemaMeta() returns a containers.Map keyed by the
%   dotted parameter path (matching lesionParameterSchema), e.g.
%   'leaf.segmentation.criterion1.channel'. Each value is a struct with any of
%       .type    'enum' | 'numeric' | 'logical' | 'string' | 'roi' | 'polylines'
%       .class   'integer' | 'floating' | 'logical'   (numeric refinement)
%       .min     lower bound (numeric, inclusive) or []
%       .max     upper bound (numeric, inclusive) or []
%       .options cell array of allowed strings (enum)
%       .tooltip help text
%   The same fields and helper as AnalyzER's funcParameterSchemaMeta, plus
%   two types for drawn inputs: 'roi' (a rectangle [x y w h] or a 2x2
%   line) and 'polylines' (a cell array of N x 2 vertex arrays). Those are
%   set by drawing on the image, not typed into the parameter editor.
%
%   Option lists are the popup strings of legacy/Mgpathv1r6.fig, in the
%   same order. Numeric popups (kernel size, SD factor, scales, ...) are
%   stored as numbers with class 'integer', as AnalyzER does for its
%   level / channel dropdowns.
%
%   Parameters with no entry here have their type inferred from the
%   default value (see lesionParameterMetaResolve).

    m = containers.Map('KeyType', 'char', 'ValueType', 'any');

    % ---- shared option lists (from Mgpathv1r6.fig) ------------------------
    critChannel = {'red','green','blue','hue','saturation','intensity','area'};
    critMethod  = {'auto','bk - SD','bk + SD','>','<','==','>=','<=','~='};
    signs       = {'neg','pos'};
    sampling    = {'1','5','10','50','100','500','1000'};

    % ===== FILE =====
    m('file.main.load.rotate') = mk('logical', 'tooltip', ...
        'Rotate the cropped image by 90 degrees (r6: rot 90).');
    m('file.main.calibration.line') = mk('roi', 'tooltip', ...
        'Calibration line [x1 y1; x2 y2] drawn on the loaded image, pixels.');
    m('file.main.calibration.lengthMm') = mk('numeric', 'class', 'floating', 'min', 0, 'tooltip', ...
        'Length of the calibration line in mm.');

    % ===== PROCESS =====
    m('process.main.crop.roi') = mk('roi', 'tooltip', ...
        'Region analysed, [x y width height] on the loaded image. Empty = whole image.');
    m('process.main.crop.subsampleKernel') = mk('enum', 'class', 'integer', ...
        'options', {'3','5','7','9','11','13','15'}, 'tooltip', ...
        'Median filter size before sub-sampling; the image shrinks by (kernel+1)/2.');
    m('process.main.crop.colourSmoothUse') = mk('logical', 'tooltip', ...
        ['Smooth the colour (not the brightness) of the crop before analysis. For scans that ' ...
         'went through JPEG compression: removes block artefacts that show as tiny false lesions.']);
    m('process.main.crop.colourSmoothSigma') = mk('numeric', 'class', 'floating', 'min', 0.3, 'max', 10, ...
        'tooltip', 'Gaussian sigma of the colour smoothing, pixels of the loaded image (1.5 suits 4:2:2 / 4:2:0 JPEG).');
    m('process.main.reference.backRoi') = mk('roi', 'tooltip', ...
        'Background sample rectangle on the cropped image.');
    m('process.main.reference.leafRoi') = mk('roi', 'tooltip', ...
        'Healthy leaf sample rectangle on the cropped image.');
    m('process.main.reference.lesionRoi') = mk('roi', 'tooltip', ...
        'Necrotic lesion sample rectangle on the cropped image.');
    m('process.background.shading.subsample')  = mk('numeric', 'class', 'integer', 'min', 1, 'tooltip', ...
        'Sub-sampling of the intensity image used to estimate shading.');
    m('process.background.shading.erodeSize')  = mk('numeric', 'class', 'integer', 'min', 1, 'tooltip', ...
        'Erosion applied to the background mask before filling the leaves.');
    m('process.background.shading.smoothSize') = mk('numeric', 'class', 'integer', 'min', 1, 'tooltip', ...
        'Mean filter size for the shading estimate (sub-sampled pixels).');

    % ===== LEAF =====
    for k = 1:3
        c = sprintf('leaf.segmentation.criterion%d', k);
        m([c '.channel']) = mk('enum', 'options', critChannel, 'tooltip', ...
            'Image channel tested by this criterion (RGB 0-255, HSV 0-1).');
        m([c '.method'])  = mk('enum', 'options', critMethod, 'tooltip', ...
            ['auto: below the Otsu level; bk - SD / bk + SD: below / above the background ' ...
             'mean by sdFactor SDs; otherwise compare with value.']);
        m([c '.value'])   = mk('numeric', 'class', 'floating', 'tooltip', ...
            'Threshold for the comparison methods.');
    end
    m('leaf.segmentation.criteria.sdFactor') = mk('enum', 'class', 'integer', ...
        'options', {'0','1','2','3','4','5','6'}, 'tooltip', ...
        'Number of background SDs for the bk - SD / bk + SD criteria.');
    m('leaf.segmentation.cleanup.medianSize') = mk('numeric', 'class', 'integer', 'min', 1, 'tooltip', ...
        'Median filter applied to the leaf mask after hole filling.');
    m('leaf.segmentation.cleanup.minArea') = mk('numeric', 'class', 'integer', 'min', 0, 'tooltip', ...
        'Smallest leaf kept, pixels.');
    m('leaf.segmentation.edit.lineThickness') = mk('enum', 'class', 'integer', ...
        'options', {'1','2','3','4','5','6'}, 'tooltip', 'Width of drawn or erased lines, pixels.');
    for f = {'addLine','delLine','addArea','delArea'}
        m(['leaf.segmentation.edit.' f{1}]) = mk('polylines', 'tooltip', ...
            'Manual mask edits drawn on the cropped image.');
    end

    m('leaf.colour.hueScale.min')       = mk('numeric', 'class', 'floating', 'min', 0, 'max', 1);
    m('leaf.colour.hueScale.max')       = mk('numeric', 'class', 'floating', 'min', 0, 'max', 1);
    m('leaf.colour.hueScale.increment') = mk('numeric', 'class', 'floating', 'min', 0, 'max', 1);
    m('leaf.colour.bands.yellowMin')    = mk('numeric', 'class', 'floating', 'min', 0, 'max', 1);
    m('leaf.colour.bands.yellowMax')    = mk('numeric', 'class', 'floating', 'min', 0, 'max', 1);
    m('leaf.colour.bands.greenMin')     = mk('numeric', 'class', 'floating', 'min', 0, 'max', 1);
    m('leaf.colour.bands.greenMax')     = mk('numeric', 'class', 'floating', 'min', 0, 'max', 1);
    m('leaf.colour.maxIntensity.nPixels') = mk('numeric', 'class', 'integer', 'min', 1, 'tooltip', ...
        'Number of brightest pixels averaged for each leaf''s maximum intensity.');
    m('leaf.process.veins.medianLength') = mk('numeric', 'class', 'integer', 'min', 1, 'tooltip', ...
        'Length of the median filter along the leaf used to remove veins.');
    m('leaf.process.veins.smoothSize')   = mk('numeric', 'class', 'integer', 'min', 1);
    m('leaf.process.mask.border')        = mk('numeric', 'class', 'integer', 'min', 0, 'tooltip', ...
        'Erosion of the leaf mask before lesion detection, pixels.');

    % ===== LESION =====
    m('lesion.detection.hue.sign')        = mk('enum', 'options', signs);
    m('lesion.detection.saturation.sign') = mk('enum', 'options', signs);
    m('lesion.detection.intensity.sign')  = mk('enum', 'options', signs);
    m('lesion.detection.scale.min') = mk('enum', 'class', 'integer', ...
        'options', arrayfun(@num2str, 5:2:25, 'UniformOutput', false), ...
        'tooltip', 'Smallest lesion scale (filter width), pixels.');
    m('lesion.detection.scale.max') = mk('enum', 'class', 'integer', ...
        'options', arrayfun(@num2str, 5:2:51, 'UniformOutput', false), ...
        'tooltip', 'Largest lesion scale (filter width), pixels.');
    m('lesion.detection.scale.step')   = mk('numeric', 'class', 'integer', 'min', 1);
    m('lesion.detection.scale.aspect') = mk('numeric', 'class', 'floating', 'min', 0, 'tooltip', ...
        'Length-to-width ratio of the lesion filter (lesions are elongated along the leaf).');
    m('lesion.detection.threshold.correlation') = mk('numeric', 'class', 'floating', 'min', 0, 'tooltip', ...
        'Minimum filter response kept as lesion.');
    m('lesion.detection.threshold.intensity')   = mk('numeric', 'class', 'floating', 'min', 0, 'max', 1, 'tooltip', ...
        'Fraction of each watershed region''s peak response kept as lesion.');

    % ===== CLUSTER =====
    m('cluster.main.criteria.method')  = mk('enum', 'options', {'none','variance','range','entropy','intensity'});
    m('cluster.main.criteria.channel') = mk('enum', 'options', {'Red','Green','Blue','Hue','Saturation','Intensity'});
    m('cluster.main.criteria.size')    = mk('enum', 'class', 'integer', ...
        'options', {'3','5','7','9','11','13','15','23','31','47'});
    m('cluster.main.kmeans.mode')      = mk('enum', 'options', {'RGB','HSI','enhanced'});
    m('cluster.main.kmeans.nClusters') = mk('enum', 'class', 'integer', 'options', {'1','2','3','4','5'});
    m('cluster.main.kmeans.distance')  = mk('enum', 'options', {'sqEuclidean','cityblock','cosine','correlation'});
    m('cluster.main.kmeans.sampling')  = mk('enum', 'class', 'integer', 'options', sampling);
end

function e = mk(type, varargin)
    e = struct('type', type, 'class', '', 'min', [], 'max', [], 'options', {{}}, 'tooltip', '');
    for k = 1:2:numel(varargin)
        e.(varargin{k}) = varargin{k+1};
    end
end
