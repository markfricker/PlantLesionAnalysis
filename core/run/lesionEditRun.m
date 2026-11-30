function leafMask = lesionEditRun(leafMask, p)
%LESIONEDITRUN  Apply manual edits to the leaf mask (r6 'apply edit').
%   leafMask = lesionEditRun(leafMask, p) with p = parameters
%   leaf.segmentation.edit, in r6's order: add lines, delete lines, add
%   areas, delete areas.
%     lines  each vertex list is traced pixel by pixel (improfile,
%            nearest) and thickened with a disk of radius lineThickness-1
%     areas  each vertex list is filled as a polygon (poly2mask)

    if ~p.use
        return
    end
    sz = size(leafMask);
    se = strel('disk', p.lineThickness - 1);
    for k = 1:numel(p.addLine)
        leafMask = leafMask | linePixels(leafMask, p.addLine{k}, se, sz);
    end
    for k = 1:numel(p.delLine)
        leafMask = leafMask & ~linePixels(leafMask, p.delLine{k}, se, sz);
    end
    for k = 1:numel(p.addArea)
        leafMask = leafMask | poly2mask(p.addArea{k}(:, 1), p.addArea{k}(:, 2), sz(1), sz(2));
    end
    for k = 1:numel(p.delArea)
        leafMask = leafMask & ~poly2mask(p.delArea{k}(:, 1), p.delArea{k}(:, 2), sz(1), sz(2));
    end
end

function line = linePixels(bw, pos, se, sz)
    [cx, cy, ~] = improfile(bw, pos(:, 1), pos(:, 2), 'nearest');   % improfile needs 1 or 3+ outputs
    line = false(sz);
    line(sub2ind(sz, round(cy), round(cx))) = true;
    line = imdilate(line, se);
end
