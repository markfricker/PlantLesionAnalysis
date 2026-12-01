function [xyOut, leaf] = lesionAlignPoints(xy, r, p, direction)
%LESIONALIGNPOINTS  Map [x y] points between the crop and the aligned leaves.
%   [xyAligned, leaf] = lesionAlignPoints(xyCrop, r, p, 'forward')
%   [xyCrop, leaf]    = lesionAlignPoints(xyAligned, r, p, 'inverse')
%     xy    N x 2 points, pixel coordinates (x = column, y = row)
%     r     pipeline results with leafMask and leafStatsOriginal
%           (lesionPipelineStep 'colour')
%     p     parameters (leaf.process.align.use)
%   lesionAlignRun rotates each leaf about the centre of its own bounding
%   box (imrotate 'crop' convention: centre ((w+1)/2, (h+1)/2), counter-
%   clockwise as displayed). 'forward' applies that rotation to points on
%   a leaf; 'inverse' undoes it. leaf(k) is the leaf the point was mapped
%   with (index into leafStatsOriginal), 0 if it lies on no leaf; such
%   points are returned unchanged. With alignment off both directions
%   return the points unchanged (leaf still assigned for 'forward').
%
%   Used to compare hand scores (marked on the scan) with lesions found in
%   the aligned images (lesionScoreEvaluate).

    n = size(xy, 1);
    xyOut = xy;
    leaf = zeros(n, 1);
    if n == 0
        return
    end
    s = r.leafStatsOriginal;
    [nr, nc] = size(r.leafMask);
    align = p.leaf.process.align.use;

    for k = 1:numel(s)
        pos = round(s(k).BoundingBox);
        img = s(k).Image;
        [h, w] = size(img);
        origin = [pos(1) - 1, pos(2) - 1];
        centre = [(w + 1) / 2, (h + 1) / 2];
        o = s(k).Orientation;
        t = (90 .* sign(o) - o) * pi / 180;
        if ~align, t = 0; end
        cs = cos(t); sn = sin(t);
        local = xy - origin;                                 % point in the leaf's box
        inBox = local(:, 1) >= 0.5 & local(:, 1) <= w + 0.5 & local(:, 2) >= 0.5 & local(:, 2) <= h + 0.5;
        cand = find(inBox & leaf == 0);
        if isempty(cand)
            continue
        end
        d = local(cand, :) - centre;
        switch direction
            case 'forward'
                % the point must be on this leaf in the crop
                rc = round(local(cand, :));
                rc = min(max(rc, 1), [w h]);
                on = img(sub2ind([h w], rc(:, 2), rc(:, 1)));
                mapped = [cs .* d(:, 1) + sn .* d(:, 2), -sn .* d(:, 1) + cs .* d(:, 2)] + centre + origin;
            case 'inverse'
                back = [cs .* d(:, 1) - sn .* d(:, 2), sn .* d(:, 1) + cs .* d(:, 2)] + centre;
                rc = round(back);
                ok = rc(:, 1) >= 1 & rc(:, 1) <= w & rc(:, 2) >= 1 & rc(:, 2) <= h;
                on = false(size(ok));
                on(ok) = img(sub2ind([h w], rc(ok, 2), rc(ok, 1)));
                % allow a pixel of slack at the leaf edge (nearest-neighbour rotation)
                if any(~on & ok)
                    grown = imdilate(img, ones(3));
                    on(~on & ok) = grown(sub2ind([h w], rc(~on & ok, 2), rc(~on & ok, 1)));
                end
                mapped = back + origin;
            otherwise
                error('lesionAlignPoints:direction', 'direction must be ''forward'' or ''inverse''.');
        end
        hit = cand(on);
        xyOut(hit, :) = mapped(on, :);
        leaf(hit) = k;
    end
    % keep mapped points inside the image
    xyOut(:, 1) = min(max(xyOut(:, 1), 1), nc);
    xyOut(:, 2) = min(max(xyOut(:, 2), 1), nr);
end
