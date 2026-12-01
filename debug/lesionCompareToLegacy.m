function T = lesionCompareToLegacy(ref, r)
%LESIONCOMPARETOLEGACY  Compare new pipeline results with an r6 reference.
%   T = lesionCompareToLegacy(ref, r)
%     ref  reference from debug/lesionLegacyRun (or the 'ref' in a
%          tests/reference/*_r6.mat file)
%     r    lesionPipelineRun result for the same image and parameters
%   T has one row per r6 output: Step, Legacy (r6 name), New (field of r),
%   Match (identical: same class, size and values, NaN = NaN), MaxAbsDiff,
%   NDiff (elements that differ) and Note.
%
%   Tables are compared column by column against r6's struct of columns.
%   r6's NormInt columns can be shorter than the table (see
%   lesionMeasureRun); the extra rows must then be NaN.

    map = {
        'calibrate', 'calib',             @(r) r.mmPerPixel
        'crop',      'crop',              @(r) r.crop
        'crop',      'HSI',               @(r) r.hsv          % before shading: skipped when shading ran
        'reference', 'colour_ref',        @(r) r.colourRef
        'reference', 'colour_sd',         @(r) r.colourSd
        'shading',   'HSI',               @(r) r.hsv
        'shading',   'shading',           @(r) r.shading
        'segment',   'segmented',         @(r) unedited(r)
        'segment',   'thresholdText',     @(r) r.thresholds
        'edit',      'segmented',         @(r) r.leafMask
        'colour',    'leaf_properties',   @(r) r.leafTableOriginal
        'process',   'bwaligned',         @(r) r.leafMaskAligned
        'process',   'cropaligned',       @(r) r.cropAligned
        'process',   'HSIaligned',        @(r) r.hsvAligned
        'process',   'deveined',          @(r) r.hsvDeveined
        'process',   'mask',              @(r) r.analysisMask
        'process',   'leaf_properties',   @(r) r.leafTable
        'process',   'leaf_stats',        @(r) r.leafStats
        'process',   'freq',              @(r) r.hueHistogram
        'process',   'hbins',             @(r) r.hueBins
        'process',   'leaves',            @(r) r.leafLabel
        'lesions',   'enhanced',          @(r) lesionEnhancedImage(r.hsvDeveined, r.leafTable.MaxInt, ref.p.lesion.detection, ref.p.leaf.colour.hueScale)
        'lesions',   'lesion_max',        @(r) r.lesionResponse
        'lesions',   'lesion_size',       @(r) r.lesionScale
        'lesions',   'lesions',           @(r) r.lesionPeak
        'lesions',   'bwlesions',         @(r) r.lesionMask
        'lesions',   'final',             @(r) lesionOverlayImage(r.cropAligned, r.lesionMask, r.analysisMask)
        'lesions',   'lesion_properties', @(r) r.lesionTable
        'criteria',  'local',             @(r) r.localImage
        'kmeans',    'kmeans',            @(r) r.clusterLabel
        'kmeans',    'ClassIdx',          @(r) r.classIdx
        'kmeans',    'Ccentre',           @(r) r.clusterCentres
        };
    rows = cell(0, 7);
    ranShading = isfield(ref.data, 'shading');
    for k = 1:size(map, 1)
        step = map{k, 1};
        f = map{k, 2};
        if ~isfield(ref.data, step) || ~isfield(ref.data.(step), f)
            continue
        end
        if strcmp(step, 'crop') && strcmp(f, 'HSI') && ranShading
            continue
        end
        a = ref.data.(step).(f);
        newName = regexprep(func2str(map{k, 3}), '^@\(r\)\s*', '');
        try
            b = map{k, 3}(r);
        catch err
            rows(end+1, :) = {step, f, newName, false, NaN, NaN, ['missing: ' err.message]}; %#ok<AGROW>
            continue
        end
        if strcmp(f, 'thresholdText')
            [a, b] = thresholdPair(a, b);
        end
        if strcmp(f, 'leaf_stats')
            b = rmfield(b, intersect(fieldnames(b), {'PixelIdxList', 'PixelValues', 'Image'}));
        end
        if istable(b)
            sub = compareColumns(a, b);
            for j = 1:size(sub, 1)
                rows(end+1, :) = [{step, [f '.' sub{j, 1}], [newName '.' sub{j, 1}]}, sub(j, 2:end)]; %#ok<AGROW>
            end
        else
            [m, d, n, note] = compareValues(a, b);
            rows(end+1, :) = {step, f, newName, m, d, n, note}; %#ok<AGROW>
        end
    end
    T = cell2table(rows, 'VariableNames', {'Step', 'Legacy', 'New', 'Match', 'MaxAbsDiff', 'NDiff', 'Note'});
end

function m = unedited(r)
    if isfield(r, 'leafMaskUnedited')
        m = r.leafMaskUnedited;
    else
        m = r.leafMask;
    end
end

function [a, b] = thresholdPair(text, thresholds)
% compare only the criteria that were used
    used = ~isnan(thresholds);
    a = str2double(text(used));
    b = thresholds(used);
end

function rows = compareColumns(s, t)
    rows = cell(0, 5);
    names = unique([fieldnames(s); t.Properties.VariableNames'], 'stable');
    for k = 1:numel(names)
        f = names{k};
        if ~isfield(s, f)
            rows(end+1, :) = {f, false, NaN, NaN, 'not in r6'}; %#ok<AGROW>
            continue
        end
        if ~ismember(f, t.Properties.VariableNames)
            rows(end+1, :) = {f, false, NaN, NaN, 'missing in new table'}; %#ok<AGROW>
            continue
        end
        a = s.(f);
        b = t.(f);
        note = '';
        if size(a, 1) < size(b, 1) && endsWith(f, 'NormInt')
            extra = b(size(a, 1)+1:end, :);
            b = b(1:size(a, 1), :);
            if all(isnan(extra(:)))
                note = sprintf('r6 column %d rows short; extra rows NaN', size(extra, 1));
            else
                note = 'extra rows not NaN';
            end
        end
        [m, d, n, note2] = compareValues(a, b);
        rows(end+1, :) = {f, m && ~strcmp(note, 'extra rows not NaN'), d, n, strtrim([note ' ' note2])}; %#ok<AGROW>
    end
end

function [match, maxDiff, nDiff, note] = compareValues(a, b)
    note = '';
    maxDiff = 0;
    nDiff = 0;
    if isstruct(a) || isstruct(b)
        match = isequaln(a, b);
        if ~match
            note = structDifference(a, b);
        end
        return
    end
    match = isequaln(a, b) && strcmp(class(a), class(b));
    if match
        return
    end
    if ~strcmp(class(a), class(b))
        note = sprintf('class %s vs %s', class(a), class(b));
    end
    if ~isequal(size(a), size(b))
        note = strtrim(sprintf('%s size %s vs %s', note, mat2str(size(a)), mat2str(size(b))));
        maxDiff = NaN;
        nDiff = NaN;
        return
    end
    if (isnumeric(a) || islogical(a)) && (isnumeric(b) || islogical(b))
        da = double(a);
        db = double(b);
        differ = ~(da == db | (isnan(da) & isnan(db)));
        nDiff = nnz(differ);
        if nDiff
            maxDiff = max(abs(da(differ) - db(differ)));
        else
            match = isempty(note);
        end
    end
end

function note = structDifference(a, b)
    note = 'struct differs';
    if ~isstruct(a) || ~isstruct(b)
        return
    end
    if numel(a) ~= numel(b)
        note = sprintf('%d vs %d elements', numel(a), numel(b));
        return
    end
    fa = fieldnames(a);
    fb = fieldnames(b);
    if ~isempty(setxor(fa, fb))
        note = ['fields differ: ' strjoin(setxor(fa, fb)', ', ')];
        return
    end
    for k = 1:numel(fa)
        if ~isequaln({a.(fa{k})}, {b.(fa{k})})
            note = ['first differing field: ' fa{k}];
            return
        end
    end
end
