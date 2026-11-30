function [lesionMask, lesionPeak, lesionResponse] = lesionDetectRun(lesionResponse, p)
%LESIONDETECTRUN  Lesion mask from the filter response (r6 Lesions button, second part).
%   [lesionMask, lesionPeak, lesionResponse] = lesionDetectRun(lesionResponse, p)
%   with p = parameters lesion.detection.threshold.
%
%   Responses below p.correlation are set to 0 (returned lesionResponse);
%   the rest is split into regions by a watershed of the inverted response
%   (one region per response peak), and in each region the pixels above
%   p.intensity x its peak are kept as lesion. lesionPeak holds each lesion
%   pixel's region peak (single).

    lesionResponse(lesionResponse < p.correlation) = 0;
    L = watershed(imcomplement(lesionResponse));
    stats = regionprops(L, lesionResponse, 'PixelValues', 'PixelIdxList', 'MaxIntensity');
    lesionMask = false(size(lesionResponse));
    lesionPeak = zeros(size(lesionResponse), 'single');
    for k = 1:numel(stats)
        peak = stats(k).MaxIntensity;
        idx = stats(k).PixelIdxList(stats(k).PixelValues > peak .* p.intensity);
        lesionPeak(idx) = peak;
        lesionMask(idx) = true;
    end
end
