function [lesionResponse, lesionScale, enhanced] = lesionEnhanceRun(hsvDeveined, analysisMask, leafMaxInt, p, hueScale)
%LESIONENHANCERUN  Multi-scale lesion filter response (r6 Lesions button, first part).
%   [lesionResponse, lesionScale, enhanced] =
%       lesionEnhanceRun(hsvDeveined, analysisMask, leafMaxInt, p, hueScale)
%     hsvDeveined   lesionVeinRun output
%     analysisMask  lesionVeinRun output; responses outside it are 0
%     leafMaxInt    leafTable.MaxInt of the aligned leaves; their mean is
%                   the V that maps to 1 when V is stretched
%     p             parameters lesion.detection
%     hueScale      parameters leaf.colour.hueScale (H is stretched from
%                   min..max to 0..1)
%
%   Each channel in use (H, S, V) is prepared - H and V stretched to 0..1
%   as above, S as it is - and inverted when its sign is 'neg' (lesions
%   darker / lower). It is then correlated (replicate padding) with a
%   Mexican-hat kernel at each scale s = scale.min:scale.step:scale.max:
%       k = del2(-gaussian(3s x 3s, sigma 3s/6.67)), resized (bicubic)
%           to 3s rows x 3s/aspect columns, and divided by the sum of its
%           positive values,
%   so lesions elongated down the (vertical, aligned) leaf respond most.
%   The response at a scale is the mean over the channels in use, with
%   negative values set to 0; lesionResponse is the maximum over scales
%   (single) and lesionScale the radius (s/2) of the scale giving it.
%   enhanced is the deveined image with H and V replaced by 1 - their
%   stretched values (for display and k-means 'enhanced' mode).
%
%   Kept from r6 so results match: the per-channel responses are held in
%   single precision; the radius formula assumes scale.step = 2.

    [nr, nc, ~] = size(hsvDeveined);
    use = [p.hue.use p.saturation.use p.intensity.use];
    signs = {p.hue.sign, p.saturation.sign, p.intensity.sign};
    scales = p.scale.min:p.scale.step:p.scale.max;

    % channel images (do not depend on the scale)
    enhanced = hsvDeveined;
    chan = cell(1, 3);
    if use(1)
        h = imadjust(hsvDeveined(:, :, 1), [hueScale.min; hueScale.max], [0; 1]);
        enhanced(:, :, 1) = 1 - h;
        chan{1} = h;
    end
    if use(2)
        chan{2} = hsvDeveined(:, :, 2);
    end
    if use(3)
        v = imadjust(hsvDeveined(:, :, 3), [0; mean(leafMaxInt)], [0; 1]);
        enhanced(:, :, 3) = 1 - v;
        chan{3} = v;
    end
    for c = find(use)
        if strcmp(signs{c}, 'neg')
            chan{c} = 1 - chan{c};
        end
    end

    best = zeros(nr, nc, 'single');
    bestIdx = ones(nr, nc);
    response = zeros(nr, nc, 3, 'single');
    for n = 1:numel(scales)
        ksize = scales(n) .* 3;
        kernel = del2(-fspecial('gaussian', [ksize ksize], ksize ./ 6.67));
        kernel = imresize(kernel, [ksize ksize ./ p.scale.aspect], 'bicubic');
        kernel = kernel ./ sum(sum(kernel(kernel > 0)));
        for c = find(use)
            response(:, :, c) = imfilter(chan{c}, kernel, 'replicate', 'corr');
        end
        match = sum(response, 3) ./ sum(double(use));
        match(match < 0) = 0;
        % running maximum; ties keep the first (smallest) scale, as max(...,[],3)
        better = match > best;
        best(better) = match(better);
        bestIdx(better) = n;
    end
    radius = (((bestIdx - 1) .* 2) + p.scale.min) ./ 2;

    lesionResponse = zeros(nr, nc, 'single');
    lesionScale = zeros(nr, nc, 'single');
    lesionResponse(analysisMask) = best(analysisMask);
    lesionScale(analysisMask) = radius(analysisMask);
end
