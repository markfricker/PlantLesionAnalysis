function [colourRef, colourSd] = lesionReferenceRun(crop, hsv, p)
%LESIONREFERENCERUN  Mean and SD of R,G,B,H,S,V in the colour reference rectangles.
%   [colourRef, colourSd] = lesionReferenceRun(crop, hsv, p) with p =
%   parameters process.main.reference (backRoi, leafRoi, lesionRoi) on
%   the cropped image. Rows are R,G,B (0-255), H,S,V (0-1); columns are
%   background, leaf, lesion. As r6: the matrices start as 6 x 1 zeros and
%   only grow to the columns that are set; rectangles cover rows y:y+h and
%   columns x:x+w after rounding.

    colourRef = zeros(6, 1);
    colourSd = zeros(6, 1);
    rois = {p.backRoi, p.leafRoi, p.lesionRoi};
    for idx = 1:3
        if isempty(rois{idx})
            continue
        end
        pos = round(rois{idx});
        rows = pos(2):pos(2) + pos(4);
        cols = pos(1):pos(1) + pos(3);
        for c = 1:3
            colourRef(c, idx) = mean2(crop(rows, cols, c));
            colourSd(c, idx) = std2(crop(rows, cols, c));
            colourRef(c + 3, idx) = mean2(hsv(rows, cols, c));
            colourSd(c + 3, idx) = std2(hsv(rows, cols, c));
        end
    end
end
