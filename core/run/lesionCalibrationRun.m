function mmPerPixel = lesionCalibrationRun(p, dpi)
%LESIONCALIBRATIONRUN  Image scale in mm per pixel.
%   mmPerPixel = lesionCalibrationRun(p, dpi) with p = parameters
%   file.main.calibration and dpi = the resolution recorded in the image
%   file (lesionImageDpi; [] if none):
%     use = false         1 (sizes in pixels, r6's default)
%     source = 'dpi'      25.4 / dpi, or 1 when the file has no dpi
%     source = 'line'     lengthMm divided by the length of the drawn line
%                         (r6's Calibrate button), or 1 with no line
%
%   Note: the scale is per pixel of the loaded image, so with sub-sampling
%   on (process.main.crop.subsampleUse) it no longer matches the cropped
%   image. r6 does the same; kept for now.

    if nargin < 2, dpi = []; end
    mmPerPixel = 1;
    if ~p.use
        return
    end
    if strcmp(p.source, 'dpi')
        if ~isempty(dpi) && dpi > 0
            mmPerPixel = 25.4 / dpi;
        end
    elseif ~isempty(p.line)
        d = p.line(1, :) - p.line(2, :);
        mmPerPixel = p.lengthMm / sqrt(d(1)^2 + d(2)^2);
    end
end
