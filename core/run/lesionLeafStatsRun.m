function [leafTable, leafStats, hueHistogram, hueBins, leafLabel] = lesionLeafStatsRun(leafMask, hsv, mmPerPixel, p)
%LESIONLEAFSTATSRUN  Per-leaf shape and colour measurements (r6 Analyse button).
%   [leafTable, leafStats, hueHistogram, hueBins, leafLabel] =
%       lesionLeafStatsRun(leafMask, hsv, mmPerPixel, p)
%     leafMask    logical leaf mask (each 8-connected piece is one leaf)
%     hsv         HSV image (double)
%     mmPerPixel  lesionCalibrationRun
%     p           parameters leaf.colour (hueScale, bands, maxIntensity)
%
%   leafTable, one row per leaf (r6's leaf_properties):
%     ID, Area, Area_mm, Perimeter, Perimeter_mm, X, Y (centroid, pixels),
%     IDColour (the leaf's display colour at its centroid, 0-255),
%     MeanHue, MaxInt (mean V of the nPixels brightest pixels),
%     GYRatio ((green - yellow) / (green + yellow) pixel counts in the
%     hue bands), MeanColour (mean hue), ModeColour (hue bin with most
%     pixels), Kurtosis, Skew.
%   Note (kept from r6): Kurtosis and Skew are of the hue histogram counts
%   (hueHistogram column), not of the hue values themselves.
%
%   leafStats   regionprops of each leaf (incl. Image, BoundingBox,
%               Orientation for lesionAlignRun) plus Spectrum = its histogram
%   hueHistogram  counts per hue bin (rows) and leaf (columns)
%   hueBins     bin centres hueScale.min:increment:max
%   leafLabel   label image of the leaves

    CC = bwconncomp(leafMask);
    leafStats = regionprops(CC, hsv(:, :, 1), 'Area', 'Perimeter', 'Centroid', ...
        'ConvexHull', 'MajorAxisLength', 'MinorAxisLength', 'BoundingBox', ...
        'MeanIntensity', 'PixelIdxList', 'PixelValues', 'Orientation', 'Image');
    vStats = regionprops(CC, hsv(:, :, 3), 'PixelValues');
    leafLabel = labelmatrix(CC);
    n = CC.NumObjects;

    maxInt = zeros(n, 1);
    for k = 1:n
        v = sort(vStats(k).PixelValues, 'descend');
        maxInt(k) = mean(v(1:min(p.maxIntensity.nPixels, numel(v))));
    end

    hueBins = p.hueScale.min:p.hueScale.increment:p.hueScale.max;
    b = p.bands;
    centroid = cat(1, leafStats.Centroid);
    area = cat(1, leafStats.Area);
    perimeter = cat(1, leafStats.Perimeter);
    idColour = impixel(label2rgb(leafLabel, 'hsv'), round(centroid(:, 1)), round(centroid(:, 2)));

    hueHistogram = zeros(numel(hueBins), n);
    gyRatio = zeros(n, 1);
    meanColour = zeros(n, 1);
    modeColour = zeros(n, 1);
    kurt = zeros(n, 1);
    skew = zeros(n, 1);
    for k = 1:n
        hue = leafStats(k).PixelValues;
        counts = lesionHistCounts(hue, hueBins);
        yellow = nnz(hue >= b.yellowMin & hue <= b.yellowMax);
        green = nnz(hue >= b.greenMin & hue <= b.greenMax);
        gyRatio(k) = (green - yellow) ./ (green + yellow);
        hueHistogram(:, k) = counts;
        meanColour(k) = mean(hue);
        [~, md] = max(counts);
        modeColour(k) = hueBins(md);
        kurt(k) = kurtosis(counts);
        skew(k) = skewness(counts);
        leafStats(k).Spectrum = counts;
    end

    leafTable = table((1:n)', area, area .* mmPerPixel^2, perimeter, perimeter .* mmPerPixel, ...
        centroid(:, 1), centroid(:, 2), idColour, cat(1, leafStats.MeanIntensity), maxInt, ...
        gyRatio, meanColour, modeColour, kurt, skew, ...
        'VariableNames', {'ID', 'Area', 'Area_mm', 'Perimeter', 'Perimeter_mm', 'X', 'Y', ...
        'IDColour', 'MeanHue', 'MaxInt', 'GYRatio', 'MeanColour', 'ModeColour', 'Kurtosis', 'Skew'});
end
