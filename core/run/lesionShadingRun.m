function [hsv, shading] = lesionShadingRun(hsv, backgroundV, p)
%LESIONSHADINGRUN  Flat-field correction of the V channel (r6 Shading button).
%   [hsv, shading] = lesionShadingRun(hsv, backgroundV, p)
%     hsv          rgb2hsv of the crop (double)
%     backgroundV  background V from the colour reference (colourRef(6,1),
%                  0 if no background rectangle was drawn)
%     p            parameters process.background.shading
%   Returns hsv with V corrected, and the estimated background (shading)
%   at the sub-sampled size.
%
%   As r6: V is sub-sampled, thresholded at Otsu's level, the leaves
%   (below the level, grown by erosion of the background) are filled in
%   from the surrounding background with roifill and the result smoothed.
%   The correction factor is 2 - background/max(background), a linear
%   approximation to max/background, resized back up (bicubic) and
%   multiplied into V.
%
%   roifill is kept (MATLAB no longer recommends it; regionfill gives
%   different values) so the result matches r6 exactly.

    s = p.subsample;
    v = hsv(1:s:end, 1:s:end, 3);
    level = graythresh(v);
    mask = ~imerode(v > level, ones(p.erodeSize));
    v(1, :) = backgroundV;
    v(:, 1) = backgroundV;
    v(end, :) = backgroundV;
    v(:, end) = backgroundV;
    filled = roifill(v, mask); %#ok<ROIFILL>
    shading = imfilter(filled, ones(p.smoothSize) ./ p.smoothSize^2, 'symmetric');
    factor = imlincomb(-1 ./ max(shading(:)), shading, 2);
    factor = imresize(factor, [size(hsv, 1) size(hsv, 2)], 'bicubic');
    hsv(:, :, 3) = immultiply(hsv(:, :, 3), factor);
end
