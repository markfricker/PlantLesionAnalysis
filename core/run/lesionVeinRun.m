function [hsvDeveined, analysisMask] = lesionVeinRun(hsvAligned, leafMaskAligned, p)
%LESIONVEINRUN  Remove veins and shrink the mask (r6 Process button).
%   [hsvDeveined, analysisMask] = lesionVeinRun(hsvAligned, leafMaskAligned, p)
%   with p = parameters leaf.process.
%
%   analysisMask is the aligned leaf mask eroded by p.mask.border pixels;
%   lesions are only looked for inside it.
%
%   With p.veins.use, the S and V channels have their structure along the
%   leaf removed: each is median filtered down the columns (window
%   veins.medianLength; leaves are vertical after alignment, so veins run
%   down the columns), and
%       deveined = channel - median + mean(median over smoothSize^2)
%   H is left as it is.

    analysisMask = bwmorph(leafMaskAligned, 'erode', p.mask.border);
    hsvDeveined = hsvAligned;
    if p.veins.use
        s = p.veins.smoothSize;
        for c = 2:3
            med = medfilt1(hsvAligned(:, :, c), p.veins.medianLength, [], 1);
            smooth = imfilter(med, ones(s) ./ (s^2));
            hsvDeveined(:, :, c) = imlincomb(1, hsvAligned(:, :, c), 1, smooth, -1, med);
        end
    end
end
