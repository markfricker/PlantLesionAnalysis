function cat = appViewCatalogue(app)
%APPVIEWCATALOGUE  Images the views can show, given the results so far.
%   cat is a struct array with fields name (shown in the dropdowns), field
%   (of app.r), space ('scan' = the loaded image, 'crop' = the cropped
%   image; aligned images have the crop's size), kind ('rgb', 'hsv',
%   'mask', 'label', 'scalar') and aligned (true when the image shows the
%   leaves straightened by alignment, so crop coordinates do not apply:
%   lesionAlignPoints maps between them).

    list = {
        'Scan',                 'image',           'scan', 'rgb',       false
        'Crop',                 'crop',            'crop', 'rgb',       false
        'HSV',                  'hsv',             'crop', 'hsv',       false
        'Shading',              'shading',         'crop', 'scalar',    false
        'Leaf mask (unedited)', 'leafMaskUnedited','crop', 'mask',      false
        'Leaf mask',            'leafMask',        'crop', 'mask',      false
        'Aligned',              'cropAligned',     'crop', 'rgb',       true
        'Aligned HSV',          'hsvAligned',      'crop', 'hsv',       true
        'Deveined HSV',         'hsvDeveined',     'crop', 'hsv',       true
        'Analysis mask',        'analysisMask',    'crop', 'mask',      true
        'Leaves',               'leafLabel',       'crop', 'label',     true
        'Enhanced',             'enhanced',        'crop', 'hsv',       true
        'Lesion response',      'lesionResponse',  'crop', 'scalar',    true
        'Lesion scale',         'lesionScale',     'crop', 'scalar',    true
        'Lesion peaks',         'lesionPeak',      'crop', 'scalar',    true
        'Lesion mask',          'lesionMask',      'crop', 'mask',      true
        'Overlay',              'overlay',         'crop', 'rgb',       true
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
    cat = cell2struct(list, {'name', 'field', 'space', 'kind', 'aligned'}, 2);
end
