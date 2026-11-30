function [im, truth] = makeSyntheticLeafScan(outFile, varargin)
%MAKESYNTHETICLEAFSCAN  Synthetic scan of detached leaves with lesions.
%   [im, truth] = makeSyntheticLeafScan(outFile) writes an RGB .png/.tif of
%   near-vertical green leaf strips on a white background, each carrying
%   elongated brown lesions with a yellow halo, and returns the image and
%   the ground truth (leaf and lesion masks, lesion centres and sizes).
%   outFile = '' skips writing.
%
%   For smoke tests of the legacy harness and the new pipeline; not a
%   substitute for real rice / barley scans.
%
%   Name-value options: 'Size' [rows cols] (default [900 700]),
%   'NLeaves' (4), 'NLesions' lesions per leaf (6), 'Tilt' max leaf tilt
%   in degrees (4), 'Seed' (1).

    o = inputParser;
    o.addParameter('Size', [900 700]);
    o.addParameter('NLeaves', 4);
    o.addParameter('NLesions', 6);
    o.addParameter('Tilt', 4);
    o.addParameter('Seed', 1);
    o.parse(varargin{:});
    o = o.Results;
    rng(o.Seed, 'twister');

    nr = o.Size(1); nc = o.Size(2);
    [X, Y] = meshgrid(1:nc, 1:nr);
    rgb = ones(nr, nc, 3) .* reshape([0.95 0.95 0.93], 1, 1, 3);    % white scanner background
    leafMask = false(nr, nc);
    lesionMask = false(nr, nc);
    lesions = zeros(0, 5);   % x, y, length, width, leaf

    spacing = nc / (o.NLeaves + 1);
    width = 0.45 * spacing;
    for L = 1:o.NLeaves
        x0 = L * spacing;
        tilt = (2*rand - 1) * o.Tilt * pi/180;
        % distance across and along the leaf axis
        across = (X - x0) * cos(tilt) - (Y - nr/2) * sin(tilt);
        along  = (X - x0) * sin(tilt) + (Y - nr/2) * cos(tilt);
        leaf = abs(across) < width/2 & abs(along) < 0.42 * nr;
        leafMask = leafMask | leaf;
        green = [0.25 0.55 0.18] + 0.03 * randn(1, 3);
        % faint parallel veins
        vein = 0.04 * cos(2*pi*across / 6);
        for c = 1:3
            ch = rgb(:, :, c);
            ch(leaf) = green(c) + vein(leaf);
            rgb(:, :, c) = ch;
        end
        for k = 1:o.NLesions
            ly = (rand - 0.5) * 0.7 * nr;
            lx = (rand - 0.5) * 0.4 * width;
            len = 12 + 18 * rand;
            wid = len / (2 + 2 * rand);
            r = sqrt(((across - lx) / (wid/2)).^2 + ((along - ly) / (len/2)).^2);
            core = r < 1 & leaf;
            halo = r >= 1 & r < 1.6 & leaf;
            lesionMask = lesionMask | core;
            cx = x0 + lx * cos(tilt) + ly * sin(tilt);
            cy = nr/2 - lx * sin(tilt) + ly * cos(tilt);
            lesions(end+1, :) = [cx cy len wid L]; %#ok<AGROW>
            for c = 1:3
                ch = rgb(:, :, c);
                ch(halo) = 0.5 * ch(halo) + 0.5 * [0.75 0.7 0.2] * (c == 1:3)';
                ch(core) = [0.45 0.3 0.15] * (c == 1:3)';
                rgb(:, :, c) = ch;
            end
        end
    end
    rgb = rgb + 0.015 * randn(size(rgb));
    im = im2uint8(min(max(rgb, 0), 1));

    truth = struct('leafMask', leafMask, 'lesionMask', lesionMask, ...
        'lesions', array2table(lesions, 'VariableNames', {'X','Y','Length','Width','Leaf'}));
    if nargin > 0 && ~isempty(outFile)
        imwrite(im, outFile);
    end
end
