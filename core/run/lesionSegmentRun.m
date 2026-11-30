function [leafMask, thresholds] = lesionSegmentRun(crop, hsv, colourRef, colourSd, p)
%LESIONSEGMENTRUN  Leaf mask from up to three threshold criteria (r6 Segment button).
%   [leafMask, thresholds] = lesionSegmentRun(crop, hsv, colourRef, colourSd, p)
%   with p = parameters leaf.segmentation. Pixels meeting every criterion
%   in use (lesionCriterionDispatcher) are leaf; holes are filled, the
%   mask is median filtered (cleanup.medianSize) and, if cleanup.minAreaUse,
%   pieces smaller than cleanup.minArea pixels (8-connected) are removed.
%   No criterion in use gives an empty mask, as in r6.
%
%   thresholds(k) is the value criterion k compared with (NaN if unused).

    leafMask = true(size(crop, 1), size(crop, 2));
    thresholds = nan(1, 3);
    nUsed = 0;
    for k = 1:3
        c = p.(sprintf('criterion%d', k));
        if ~c.use
            continue
        end
        [bw, thresholds(k)] = lesionCriterionDispatcher(crop, hsv, colourRef, colourSd, c, ...
            p.criteria.sdFactor);
        leafMask = leafMask & bw;
        nUsed = nUsed + 1;
    end
    if nUsed == 0
        leafMask(:) = false;
    end

    leafMask = imfill(leafMask, 'holes');
    leafMask = medfilt2(leafMask, [1 1] * p.cleanup.medianSize);
    if p.cleanup.minAreaUse
        leafMask = bwareaopen(leafMask, p.cleanup.minArea, 8);
    end
end
