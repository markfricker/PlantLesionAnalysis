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
%
%   Speed (Phase 3): r6 ran the watershed over the whole image, where it
%   spends most of its time on the zero background. Only pixels with a
%   response can become lesion, and the zero background separates groups
%   of them, so the watershed is run on each 8-connected group of non-zero
%   pixels in its own small box (the group's values, zeros elsewhere, one
%   pixel of zero margin). The result is identical to r6's (checked on all
%   reference scans) and 5-15x faster.

    lesionResponse(lesionResponse < p.correlation) = 0;
    [nr, nc] = size(lesionResponse);
    lesionMask = false(nr, nc);
    lesionPeak = zeros(nr, nc, 'single');
    CC = bwconncomp(lesionResponse > 0, 8);
    for k = 1:CC.NumObjects
        idx = CC.PixelIdxList{k};
        [rows, cols] = ind2sub([nr nc], idx);
        r0 = max(1, min(rows) - 1);
        c0 = max(1, min(cols) - 1);
        boxSize = [min(nr, max(rows) + 1) - r0 + 1, min(nc, max(cols) + 1) - c0 + 1];
        box = zeros(boxSize, 'like', lesionResponse);
        box(sub2ind(boxSize, rows - r0 + 1, cols - c0 + 1)) = lesionResponse(idx);
        L = watershed(imcomplement(box));
        stats = regionprops(L, box, 'PixelValues', 'PixelIdxList', 'MaxIntensity');
        for j = 1:numel(stats)
            peak = stats(j).MaxIntensity;
            keep = stats(j).PixelIdxList(stats(j).PixelValues > peak .* p.intensity);
            if isempty(keep)
                continue
            end
            [a, b] = ind2sub(boxSize, keep);
            g = sub2ind([nr nc], a + r0 - 1, b + c0 - 1);
            lesionPeak(g) = peak;
            lesionMask(g) = true;
        end
    end
end
