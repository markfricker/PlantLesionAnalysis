function [bw, threshold] = lesionCriterionDispatcher(crop, hsv, colourRef, colourSd, c, sdFactor)
%LESIONCRITERIONDISPATCHER  One leaf-segmentation threshold criterion.
%   [bw, threshold] = lesionCriterionDispatcher(crop, hsv, colourRef, colourSd, c, sdFactor)
%     crop, hsv    cropped RGB (uint8) and its HSV (double)
%     colourRef/Sd colour reference means / SDs (lesionReferenceRun);
%                  only the background column is used
%     c            one criterion, parameters leaf.segmentation.criterionN
%                  (channel, method, value)
%     sdFactor     leaf.segmentation.criteria.sdFactor
%   bw is the logical image of pixels meeting the criterion; threshold is
%   the value compared with.
%
%   c.channel: 'red' | 'green' | 'blue' (crop, 0-255) or 'hue' |
%   'saturation' | 'intensity' (HSV, 0-1). ('area' is listed by r6 but was
%   never implemented.)
%   c.method:
%     'auto'     channel <  Otsu level (graythresh) x 255 or x 1
%     'bk - SD'  channel <  background mean - sdFactor x background SD
%     'bk + SD'  channel >  background mean + sdFactor x background SD
%     '>' '<' '==' '>=' '<=' '~='   channel <op> c.value
%
%   As r6, the computed thresholds ('auto', 'bk - SD', 'bk + SD') are
%   rounded to the 4-5 significant digits num2str gives, because r6
%   passes them through its edit box as text. That rounding is kept so
%   results match r6 exactly.

    switch c.channel
        case 'red',        im = crop(:, :, 1); row = 1; scale = 255;
        case 'green',      im = crop(:, :, 2); row = 2; scale = 255;
        case 'blue',       im = crop(:, :, 3); row = 3; scale = 255;
        case 'hue',        im = hsv(:, :, 1);  row = 4; scale = 1;
        case 'saturation', im = hsv(:, :, 2);  row = 5; scale = 1;
        case 'intensity',  im = hsv(:, :, 3);  row = 6; scale = 1;
        otherwise
            error('lesionCriterionDispatcher:channel', ...
                'Leaf criterion channel ''%s'' is not implemented.', c.channel);
    end
    bk = colourRef(row, 1);
    sd = colourSd(row, 1);

    switch c.method
        case 'auto'
            threshold = asText(graythresh(im) .* scale);
            op = '<';
        case 'bk - SD'
            threshold = asText(bk - sdFactor * sd);
            op = '<';
        case 'bk + SD'
            threshold = asText(bk + sdFactor * sd);
            op = '>';
        otherwise
            threshold = c.value;
            op = c.method;
    end

    switch op
        case '<',  bw = im <  threshold;
        case '>',  bw = im >  threshold;
        case '==', bw = im == threshold;
        case '>=', bw = im >= threshold;
        case '<=', bw = im <= threshold;
        case '~=', bw = im ~= threshold;
        otherwise
            error('lesionCriterionDispatcher:method', 'Unknown criterion method ''%s''.', c.method);
    end
end

function v = asText(v)
% the value r6 gets back after writing it to an edit box with num2str
    v = str2double(num2str(v));
end
