function [crop, hsv] = lesionCropRun(im, p, rotate)
%LESIONCROPRUN  Crop, optionally rotate and sub-sample, and convert to HSV.
%   [crop, hsv] = lesionCropRun(im, p, rotate)
%     im      loaded RGB image (uint8)
%     p       parameters process.main.crop (roi, subsampleUse, subsampleKernel,
%             colourSmoothUse, colourSmoothSigma)
%     rotate  file.main.load.rotate: rotate the crop by 90 degrees
%   crop is uint8 RGB; hsv is rgb2hsv(crop) in double, which r6 calls HSI
%   (its third channel is V = max(R,G,B), not intensity).
%
%   As r6's Crop button: the rectangle [x y w h] is rounded and covers rows
%   y:y+h and columns x:x+w (w+1 by h+1 pixels); [] = whole image.
%   Sub-sampling median filters each channel with a kernel x kernel window
%   and resizes by 1/((kernel+1)/2).
%   Colour smoothing (not in r6; before sub-sampling): the crop goes to
%   YCbCr, Cb and Cr are Gaussian filtered with colourSmoothSigma, and it
%   comes back to RGB with Y unchanged. For JPEG-compressed scans.

    roi = p.roi;
    if isempty(roi)
        roi = [1 1 size(im, 2) - 1 size(im, 1) - 1];
    end
    pos = round(roi);
    crop = im(pos(2):pos(2) + pos(4), pos(1):pos(1) + pos(3), :);
    if rotate
        crop = imrotate(crop, 90);
    end

    if isfield(p, 'colourSmoothUse') && p.colourSmoothUse
        ycc = rgb2ycbcr(crop);
        for c = 2:3
            ycc(:, :, c) = imgaussfilt(ycc(:, :, c), p.colourSmoothSigma);
        end
        crop = ycbcr2rgb(ycc);
    end

    if p.subsampleUse
        kernel = p.subsampleKernel;
        step = (kernel + 1) / 2;
        nr = floor(size(crop, 1) / step);
        nc = floor(size(crop, 2) / step);
        small = zeros(nr, nc, size(crop, 3), 'uint8');
        for c = 1:3
            small(:, :, c) = imresize(medfilt2(crop(:, :, c), [kernel kernel]), [nr nc]);
        end
        crop = small;
    end

    hsv = rgb2hsv(crop);
end
