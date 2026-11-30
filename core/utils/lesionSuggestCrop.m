function [roi, info] = lesionSuggestCrop(imageFile, varargin)
%LESIONSUGGESTCROP  Crop rectangle around the leaves of a scan.
%   roi = lesionSuggestCrop(imageFile) finds the green / yellow leaf
%   pixels in a scan and returns the rectangle around them plus a margin,
%   as process.main.crop.roi ([x y w h], used as r6 does: rows y:y+h,
%   columns x:x+w of the loaded image).
%
%   Made for the reference scans (leaves taped on the left, colour card on
%   the right): only the part of the scan left of 'MaxX' is searched, so
%   the green patches of the colour card are never included. Check the
%   result (info.preview) before relying on it; it replaces drawing the
%   crop rectangle by hand in r6, nothing more.
%
%   Name-value options:
%     'MaxX'      search columns left of this fraction of the width (0.46)
%     'Margin'    margin around the leaves, pixels (40)
%     'Reduce'    sub-sampling used for the search (4)
%     'MinArea'   smallest leaf piece kept, full-resolution pixels (20000)
%
%   info: image size, the leaf mask at reduced size and an RGB preview
%   with the rectangle drawn on it.

    o = inputParser;
    o.addParameter('MaxX', 0.46);
    o.addParameter('Margin', 40);
    o.addParameter('Reduce', 4);
    o.addParameter('MinArea', 20000);
    o.parse(varargin{:});
    o = o.Results;

    in = imfinfo(imageFile);
    nr = in(1).Height; nc = in(1).Width;
    r = o.Reduce;
    small = imread(imageFile, 'PixelRegion', {[1 r nr], [1 r nc]});
    hsv = rgb2hsv(small);
    % dark green leaves have saturation of only ~0.2; the cream tape is
    % excluded by hue (~0.08-0.12) rather than by saturation
    leaf = hsv(:,:,2) > 0.12 & hsv(:,:,1) > 0.14 & hsv(:,:,1) < 0.45 & hsv(:,:,3) < 0.95;
    leaf(:, ceil(o.MaxX * size(leaf, 2)):end) = false;
    % no opening: thin dark leaves are only a few pixels wide at this size
    leaf = bwareaopen(leaf, round(o.MinArea / r^2));
    if ~any(leaf(:))
        error('lesionSuggestCrop:noLeaves', 'No leaf pixels found in %s.', imageFile);
    end
    rows = find(any(leaf, 2));
    cols = find(any(leaf, 1));
    % reduced pixel i covers full-resolution pixels (i-1)*r+1 .. i*r
    y1 = max(1, (rows(1) - 1) * r + 1 - o.Margin);
    y2 = min(nr, rows(end) * r + o.Margin);
    x1 = max(1, (cols(1) - 1) * r + 1 - o.Margin);
    x2 = min(nc, cols(end) * r + o.Margin);
    roi = [x1 y1 x2 - x1 y2 - y1];

    if nargout > 1
        preview = insertShape(small, 'Rectangle', ...
            [(x1 - 1) / r + 1, (y1 - 1) / r + 1, (x2 - x1) / r, (y2 - y1) / r], ...
            'ShapeColor', 'red', 'LineWidth', 3);
        info = struct('size', [nr nc], 'leafMask', leaf, 'preview', preview);
    end
end
