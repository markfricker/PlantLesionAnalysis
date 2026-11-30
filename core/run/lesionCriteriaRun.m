function localImage = lesionCriteriaRun(cropAligned, hsvAligned, analysisMask, p)
%LESIONCRITERIARUN  Local texture / intensity image inside the leaves (r6 Criteria button).
%   localImage = lesionCriteriaRun(cropAligned, hsvAligned, analysisMask, p)
%   with p = parameters cluster.main.criteria: the chosen channel
%   (Red/Green/Blue scaled to 0-1, or Hue/Saturation/Intensity) filtered
%   over a size x size neighbourhood, kept inside analysisMask, 0 outside.
%     'variance'   local standard deviation (stdfilt)
%     'range'      local max - min (rangefilt)
%     'entropy'    local entropy (entropyfilt)
%     'intensity'  local mean (replicate padding)
%     'none'       all zeros
%
%   Fixed from r6: r6's menu offered 'variance' etc. but its code tested
%   for 'local variance' etc., so every method except 'none' crashed.
%   There is no r6 output to compare with.

    localImage = zeros(size(analysisMask));
    if strcmp(p.method, 'none')
        return
    end
    switch p.channel
        case 'Red',        im = double(cropAligned(:, :, 1)) ./ 255;
        case 'Green',      im = double(cropAligned(:, :, 2)) ./ 255;
        case 'Blue',       im = double(cropAligned(:, :, 3)) ./ 255;
        case 'Hue',        im = hsvAligned(:, :, 1);
        case 'Saturation', im = hsvAligned(:, :, 2);
        case 'Intensity',  im = hsvAligned(:, :, 3);
    end
    nhood = ones(p.size);
    switch p.method
        case 'variance',  f = stdfilt(im, nhood);
        case 'range',     f = rangefilt(im, nhood);
        case 'entropy',   f = entropyfilt(im, nhood);
        case 'intensity', f = imfilter(im, nhood ./ (p.size .^ 2), 'replicate');
    end
    localImage(analysisMask) = f(analysisMask);
end
