function [clusterLabel, classIdx, centres, features] = lesionKmeansRun(cropAligned, hsvAligned, enhanced, lesionResponse, localImage, analysisMask, p)
%LESIONKMEANSRUN  k-means clustering of the pixels inside the leaves (r6 kmeans button).
%   [clusterLabel, classIdx, centres, features] = lesionKmeansRun(cropAligned,
%       hsvAligned, enhanced, lesionResponse, localImage, analysisMask, p)
%   with p = parameters cluster.main.kmeans.
%
%   Every p.sampling-th pixel of analysisMask (in column order) is
%   described by the channels ticked (channel1-3 of RGB, HSV or the
%   enhanced image, per p.mode; lesionUse adds the lesion response,
%   criteriaUse the local criteria image) and clustered into p.nClusters
%   groups with p.distance, nClusters + 1 replicates. clusterLabel (uint8)
%   holds the cluster of each sampled pixel, 0 elsewhere - as r6, only the
%   sampled pixels are labelled.
%
%   features is the sampled table of all three mode channels plus the
%   extra features, for plotting.
%
%   Fixed from r6: r6 took the lesion and criteria features from every
%   masked pixel but the colour channels from the sampled ones only, so
%   with sampling > 1 the arrays did not match and k-means crashed.
%   Results depend on the random number generator; the pipeline seeds it.

    idx = find(analysisMask);
    idx = idx(1:p.sampling:end);
    switch p.mode
        case 'RGB',      src = double(cropAligned);
        case 'HSI',      src = hsvAligned;
        case 'enhanced', src = enhanced;
    end
    offset = numel(analysisMask);
    km = [src(idx) src(idx + offset) src(idx + 2*offset)];
    use = [p.channel1Use p.channel2Use p.channel3Use];
    x = km(:, use);
    features = struct('channels', km, 'lesion', [], 'criteria', []);
    if p.lesionUse
        features.lesion = double(lesionResponse(idx));
        x = [x features.lesion];
    end
    if p.criteriaUse
        features.criteria = localImage(idx);
        x = [x features.criteria];
    end
    [classIdx, centres] = kmeans(x, p.nClusters, 'distance', p.distance, ...
        'Replicates', p.nClusters + 1);
    clusterLabel = zeros(size(analysisMask), 'uint8');
    clusterLabel(idx) = classIdx;
end
