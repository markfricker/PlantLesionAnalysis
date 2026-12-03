function dpi = lesionImageDpi(file)
%LESIONIMAGEDPI  The resolution recorded in an image file, in dots per inch.
%   dpi = lesionImageDpi(file) reads the horizontal resolution from the
%   file's header (imfinfo: TIFF, JPEG, PNG). Returns [] when the file has
%   none or its unit is not a length (a JPEG's 'none' only gives the
%   aspect ratio).

    dpi = [];
    try
        info = imfinfo(file);
    catch
        return
    end
    info = info(1);
    if ~isfield(info, 'XResolution') || isempty(info.XResolution) || ~(info.XResolution > 0)
        return
    end
    unit = '';
    if isfield(info, 'ResolutionUnit'), unit = lower(char(info.ResolutionUnit)); end
    switch unit
        case 'inch',       dpi = double(info.XResolution);
        case 'centimeter', dpi = double(info.XResolution) * 2.54;
        case 'meter',      dpi = double(info.XResolution) * 0.0254;
    end
end
