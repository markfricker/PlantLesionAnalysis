function lesionTable = lesionMeasureRun(lesionMask, hsvAligned, cropAligned, leafLabel, leafMaxInt, mmPerPixel)
%LESIONMEASURERUN  Per-lesion measurements (r6 Lesions button, last part).
%   lesionTable = lesionMeasureRun(lesionMask, hsvAligned, cropAligned,
%                                  leafLabel, leafMaxInt, mmPerPixel)
%   One row per 8-connected lesion (r6's lesion_properties):
%     ID, Leaf (label of the leaf it lies on), Area, Area_mm, X, Y
%     (centroid weighted by darkness, 1 - V), MajorAx, MajorAx_mm,
%     MinorAx, MinorAx_mm,
%     Max/Mean/Min of Red, Green, Blue (0-255; Max and Min uint8),
%     Hue, Sat (0-1) and Int (= 1 - V, so darker is higher),
%     Max/Mean/MinNormInt = Int - 1 + the leaf's MaxInt (darkness relative
%     to that leaf's brightest tissue).
%
%   Kept from r6: the NormInt columns are filled leaf by leaf, so if the
%   lesions on the last leaves are missing they are shorter than the
%   table; they are then padded with NaN here (r6 left them short).

    CC = bwconncomp(lesionMask);
    I = regionprops(CC, imcomplement(hsvAligned(:, :, 3)), 'Area', 'WeightedCentroid', ...
        'MaxIntensity', 'MeanIntensity', 'MinIntensity', 'MajorAxisLength', 'MinorAxisLength');
    S = regionprops(CC, hsvAligned(:, :, 2), 'MaxIntensity', 'MeanIntensity', 'MinIntensity');
    H = regionprops(CC, hsvAligned(:, :, 1), 'MaxIntensity', 'MeanIntensity', 'MinIntensity');
    R = regionprops(CC, cropAligned(:, :, 1), 'MaxIntensity', 'MeanIntensity', 'MinIntensity');
    G = regionprops(CC, cropAligned(:, :, 2), 'MaxIntensity', 'MeanIntensity', 'MinIntensity');
    B = regionprops(CC, cropAligned(:, :, 3), 'MaxIntensity', 'MeanIntensity', 'MinIntensity');
    L = regionprops(CC, leafLabel, 'MaxIntensity');
    n = CC.NumObjects;

    cent = reshape(cat(1, I.WeightedCentroid), [], 2);
    t = table((1:n)', col(L, 'MaxIntensity'), col(I, 'Area'), ...
        'VariableNames', {'ID', 'Leaf', 'Area'});
    t.Area_mm = t.Area .* mmPerPixel^2;
    t.X = cent(:, 1);
    t.Y = cent(:, 2);
    t.MajorAx = col(I, 'MajorAxisLength');
    t.MajorAx_mm = t.MajorAx .* mmPerPixel;
    t.MinorAx = col(I, 'MinorAxisLength');
    t.MinorAx_mm = t.MinorAx .* mmPerPixel;
    names = {'Red', R; 'Green', G; 'Blue', B; 'Hue', H; 'Sat', S; 'Int', I};
    for k = 1:size(names, 1)
        st = names{k, 2};
        t.(['Max' names{k, 1}]) = col(st, 'MaxIntensity');
        t.(['Mean' names{k, 1}]) = col(st, 'MeanIntensity');
        t.(['Min' names{k, 1}]) = col(st, 'MinIntensity');
    end

    % darkness relative to the leaf's brightest tissue
    norm = nan(n, 3);
    for leaf = 1:numel(leafMaxInt)
        idx = t.Leaf == leaf;
        norm(idx, :) = [t.MaxInt(idx) t.MeanInt(idx) t.MinInt(idx)] - 1 + leafMaxInt(leaf);
    end
    t.MaxNormInt = norm(:, 1);
    t.MeanNormInt = norm(:, 2);
    t.MinNormInt = norm(:, 3);
    lesionTable = t;
end

function v = col(s, f)
    v = reshape(cat(1, s.(f)), [], 1);
    if isempty(v)
        v = zeros(0, 1);
    end
end
