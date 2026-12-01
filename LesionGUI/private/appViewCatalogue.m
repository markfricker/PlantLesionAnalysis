function cat = appViewCatalogue(app)
%APPVIEWCATALOGUE  Images the views can show, given the results so far.
%   cat is a struct array with fields name (shown in the dropdowns), field
%   (of app.r), space ('scan' = the loaded image, 'crop' = the cropped
%   image; aligned images have the crop's size) and kind ('rgb', 'hsv',
%   'mask', 'label', 'scalar').

    list = {
        'Scan',                 'image',           'scan', 'rgb'
        'Crop',                 'crop',            'crop', 'rgb'
        'HSV',                  'hsv',             'crop', 'hsv'
        'Shading',              'shading',         'crop', 'scalar'
        'Leaf mask (unedited)', 'leafMaskUnedited','crop', 'mask'
        'Leaf mask',            'leafMask',        'crop', 'mask'
        'Aligned',              'cropAligned',     'crop', 'rgb'
        'Aligned HSV',          'hsvAligned',      'crop', 'hsv'
        'Deveined HSV',         'hsvDeveined',     'crop', 'hsv'
        'Analysis mask',        'analysisMask',    'crop', 'mask'
        'Leaves',               'leafLabel',       'crop', 'label'
        'Enhanced',             'enhanced',        'crop', 'hsv'
        'Lesion response',      'lesionResponse',  'crop', 'scalar'
        'Lesion scale',         'lesionScale',     'crop', 'scalar'
        'Lesion peaks',         'lesionPeak',      'crop', 'scalar'
        'Lesion mask',          'lesionMask',      'crop', 'mask'
        'Overlay',              'overlay',         'crop', 'rgb'
        'Local criteria',       'localImage',      'crop', 'scalar'
        'Clusters',             'clusterLabel',    'crop', 'label'
        };
    r = app.r;
    keep = false(size(list, 1), 1);
    for k = 1:size(list, 1)
        f = list{k, 2};
        if strcmp(f, 'overlay')
            keep(k) = isfield(r, 'lesionMask');
        elseif strcmp(f, 'enhanced')            % made on demand (lesionEnhancedImage)
            keep(k) = isfield(r, 'hsvDeveined') && isfield(r, 'leafTable');
        else
            keep(k) = isfield(r, f) && ~isempty(r.(f));
        end
    end
    list = list(keep, :);
    cat = cell2struct(list, {'name', 'field', 'space', 'kind'}, 2);
end
