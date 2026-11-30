function mmPerPixel = lesionCalibrationRun(p)
%LESIONCALIBRATIONRUN  Image scale in mm per pixel.
%   mmPerPixel = lesionCalibrationRun(p) with p = parameters
%   file.main.calibration: lengthMm divided by the length of the drawn
%   line, or 1 when calibration is off (r6's default).
%
%   Note: the line is drawn on the loaded image, so with sub-sampling on
%   (process.main.crop.subsampleUse) the scale no longer matches the
%   cropped image. r6 does the same; kept for now.

    if ~p.use || isempty(p.line)
        mmPerPixel = 1;
        return
    end
    d = p.line(1, :) - p.line(2, :);
    mmPerPixel = p.lengthMm / sqrt(d(1)^2 + d(2)^2);
end
