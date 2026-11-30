function overlay = lesionOverlayImage(cropAligned, lesionMask, analysisMask)
%LESIONOVERLAYIMAGE  Aligned image with lesion and leaf outlines (r6's 'final').
%   overlay = lesionOverlayImage(cropAligned, lesionMask, analysisMask)
%   draws lesion outlines in blue and the analysed leaf area's outline in
%   magenta (red + blue) on the aligned RGB image (uint8).

    overlay = cropAligned;
    lesionEdge = uint8(bwperim(lesionMask)) .* 255;
    maskEdge = uint8(bwperim(analysisMask)) .* 255;
    overlay(:, :, 3) = max(overlay(:, :, 3), lesionEdge);
    overlay(:, :, 3) = max(overlay(:, :, 3), maskEdge);
    overlay(:, :, 1) = max(overlay(:, :, 1), maskEdge);
end
