function enhanced = lesionEnhancedImage(hsvDeveined, leafMaxInt, p, hueScale)
%LESIONENHANCEDIMAGE  r6's 'enhanced' image: deveined HSV with H and V stretched and inverted.
%   enhanced = lesionEnhancedImage(hsvDeveined, leafMaxInt, p, hueScale)
%     p         parameters lesion.detection (which channels are in use)
%     hueScale  parameters leaf.colour.hueScale
%   H (when in use) becomes 1 - H stretched over the hue range, V (when in
%   use) 1 - V stretched to the leaves' brightest tissue; S is unchanged.
%   Lesions are bright in it. Shown in the app and used by k-means
%   'enhanced' mode. Made on demand (Phase 3) rather than stored: it is as
%   large as the HSV image. Identical to r6's handles.enhanced.

    enhanced = hsvDeveined;
    if p.hue.use
        enhanced(:, :, 1) = 1 - lesionStretchChannel(hsvDeveined, 1, leafMaxInt, hueScale);
    end
    if p.intensity.use
        enhanced(:, :, 3) = 1 - lesionStretchChannel(hsvDeveined, 3, leafMaxInt, hueScale);
    end
end
