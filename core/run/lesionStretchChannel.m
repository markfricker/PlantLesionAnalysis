function out = lesionStretchChannel(hsvDeveined, channel, leafMaxInt, hueScale)
%LESIONSTRETCHCHANNEL  H or V of the deveined image stretched to 0..1 for lesion filtering.
%   out = lesionStretchChannel(hsvDeveined, 1, leafMaxInt, hueScale):
%       H stretched from hueScale.min..max to 0..1 (imadjust, clipped).
%   out = lesionStretchChannel(hsvDeveined, 3, leafMaxInt, hueScale):
%       V stretched from 0..mean(leafMaxInt) to 0..1 (mean brightest
%       tissue of the leaves = 1).
%   Used by lesionEnhanceRun and lesionEnhancedImage, so both use exactly
%   r6's values.

    switch channel
        case 1
            out = imadjust(hsvDeveined(:, :, 1), [hueScale.min; hueScale.max], [0; 1]);
        case 3
            out = imadjust(hsvDeveined(:, :, 3), [0; mean(leafMaxInt)], [0; 1]);
        otherwise
            error('lesionStretchChannel:channel', 'Only H (1) and V (3) are stretched.');
    end
end
