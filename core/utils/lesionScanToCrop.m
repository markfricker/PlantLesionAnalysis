function xy = lesionScanToCrop(xy, p, inverse)
%LESIONSCANTOCROP  Convert [x y] points between scan and crop pixel coordinates.
%   xy = lesionScanToCrop(xyScan, p)         scan -> crop
%   xy = lesionScanToCrop(xyCrop, p, true)   crop -> scan
%   p is the parameter struct (process.main.crop, file.main.load.rotate).
%   Pixel centres are integers, as in MATLAB images. The crop starts at
%   round(roi(1:2)) (lesionCropRun); with sub-sampling, crop pixels are
%   (kernel+1)/2 scan pixels wide. Hand scores are stored in scan
%   coordinates so they stay valid if the crop changes.

    if nargin < 3, inverse = false; end
    if p.file.main.load.rotate
        error('lesionScanToCrop:rotate', 'Scans rotated by 90 degrees are not supported.');
    end
    c = p.process.main.crop;
    offset = [0 0];
    if ~isempty(c.roi)
        offset = round(c.roi(1:2)) - 1;
    end
    step = 1;
    if c.subsampleUse
        step = (c.subsampleKernel + 1) / 2;
    end
    if inverse
        xy = (xy - 0.5) .* step + 0.5 + offset;
    else
        xy = (xy - offset - 0.5) ./ step + 0.5;
    end
end
