function [leafMaskAligned, cropAligned, hsvAligned] = lesionAlignRun(leafMask, crop, hsv, leafStats, p)
%LESIONALIGNRUN  Rotate each leaf upright (r6 Process button, 'align').
%   [leafMaskAligned, cropAligned, hsvAligned] =
%       lesionAlignRun(leafMask, crop, hsv, leafStats, p)
%     leafStats  from lesionLeafStatsRun (Image, BoundingBox, Orientation)
%     p          parameters leaf.process.align
%   With p.use off, the inputs are returned unchanged.
%
%   As r6: each leaf is rotated about the centre of its own bounding box
%   by 90*sign(o) - o degrees (o = its orientation), keeping the box size
%   ('crop'), so only leaves that are already near-vertical are fully kept.
%   The mask uses nearest-neighbour rotation, the images bilinear; the
%   rotated leaves are combined with max where boxes overlap. Pixels
%   outside the leaves are 0 in the aligned images.

    if ~p.use
        leafMaskAligned = leafMask;
        cropAligned = crop;
        hsvAligned = hsv;
        return
    end
    [nr, nc] = size(leafMask);
    leafMaskAligned = false(nr, nc);
    cropAligned = zeros(nr, nc, 3, 'uint8');
    hsvAligned = zeros(nr, nc, 3);
    for k = 1:numel(leafStats)
        pos = round(leafStats(k).BoundingBox);
        rows = pos(2):pos(2) + pos(4) - 1;
        cols = pos(1):pos(1) + pos(3) - 1;
        o = leafStats(k).Orientation;
        ang = 90 .* sign(o) - o;
        img = leafStats(k).Image;
        leafMaskAligned(rows, cols) = leafMaskAligned(rows, cols) | imrotate(img, ang, 'nearest', 'crop');
        mask = repmat(img, [1 1 3]);
        h = imrotate(immultiply(hsv(rows, cols, :), mask), ang, 'bilinear', 'crop');
        hsvAligned(rows, cols, :) = max(hsvAligned(rows, cols, :), h);
        c = imrotate(immultiply(crop(rows, cols, :), mask), ang, 'bilinear', 'crop');
        cropAligned(rows, cols, :) = max(cropAligned(rows, cols, :), c);
    end
end
