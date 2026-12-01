function r = lesionPipelineStep(r, p, step)
%LESIONPIPELINESTEP  Run one step of the lesion analysis on a results struct.
%   r = lesionPipelineStep(r, p, step) runs step on the results struct r
%   with parameters p and returns r with that step's outputs updated. The
%   app runs steps one at a time this way; lesionPipelineRun runs them all
%   in order. Steps, in order, and what each needs from r:
%
%     'crop'       r.image (loaded RGB)  ->  mmPerPixel, crop, hsv
%     'reference'  crop                  ->  colourRef, colourSd
%     'shading'    crop, colourRef       ->  hsv (recomputed from crop, then
%                                            shading-corrected if on), shading
%     'segment'    crop, hsv, colourRef  ->  leafMaskUnedited, leafMask (edited
%                                            if edits are on), thresholds
%     'edit'       leafMaskUnedited      ->  leafMask (re-applies all edits)
%     'colour'     leafMask, hsv         ->  leafTableOriginal, leafStatsOriginal
%     'process'    leafStatsOriginal ... ->  aligned images and masks, hsvDeveined,
%                                            analysisMask, leafTable, leafStats,
%                                            hueHistogram, hueBins, leafLabel
%     'lesions'    process outputs       ->  lesionResponse, lesionScale,
%                                            lesionMask, lesionPeak, lesionTable
%                                            (r6's 'enhanced': lesionEnhancedImage)
%     'criteria'   process outputs       ->  localImage ([] when off)
%     'kmeans'     lesions outputs       ->  clusterLabel, classIdx, clusterCentres,
%                                            clusterFeatures (removed when off)
%
%   Field meanings are listed in lesionPipelineRun. A step does not clear
%   the outputs of later steps; callers that change an early step should
%   rerun the later ones (lesionPipelineSteps gives the order).

    switch step
        case 'crop'
            r.mmPerPixel = lesionCalibrationRun(p.file.main.calibration);
            [r.crop, r.hsv] = lesionCropRun(r.image, p.process.main.crop, p.file.main.load.rotate);
            r.shading = [];

        case 'reference'
            % rectangles are measured on the uncorrected HSV
            hsv = r.hsv;
            if isfield(r, 'shading') && ~isempty(r.shading)
                hsv = rgb2hsv(r.crop);
            end
            [r.colourRef, r.colourSd] = lesionReferenceRun(r.crop, hsv, p.process.main.reference);

        case 'shading'
            if ~isempty(r.shading)
                r.hsv = rgb2hsv(r.crop);
            end
            r.shading = [];
            if p.process.background.shading.use
                [r.hsv, r.shading] = lesionShadingRun(r.hsv, r.colourRef(6, 1), p.process.background.shading);
            end

        case 'segment'
            [r.leafMaskUnedited, r.thresholds] = lesionSegmentRun(r.crop, r.hsv, r.colourRef, ...
                r.colourSd, p.leaf.segmentation);
            r = lesionPipelineStep(r, p, 'edit');

        case 'edit'
            r.leafMask = lesionEditRun(r.leafMaskUnedited, p.leaf.segmentation.edit);

        case 'colour'
            [r.leafTableOriginal, s] = lesionLeafStatsRun(r.leafMask, r.hsv, r.mmPerPixel, p.leaf.colour);
            % alignment needs only the boxes, angles and masks; drop the pixel lists
            r.leafStatsOriginal = rmfield(s, {'PixelIdxList', 'PixelValues'});

        case 'process'
            [r.leafMaskAligned, r.cropAligned, r.hsvAligned] = lesionAlignRun(r.leafMask, r.crop, ...
                r.hsv, r.leafStatsOriginal, p.leaf.process.align);
            [r.hsvDeveined, r.analysisMask] = lesionVeinRun(r.hsvAligned, r.leafMaskAligned, p.leaf.process);
            [r.leafTable, s, r.hueHistogram, r.hueBins, r.leafLabel] = ...
                lesionLeafStatsRun(r.leafMaskAligned, r.hsvAligned, r.mmPerPixel, p.leaf.colour);
            % pixel lists and masks are not used later (and are ~7 bytes per leaf pixel)
            r.leafStats = rmfield(s, {'PixelIdxList', 'PixelValues', 'Image'});

        case 'lesions'
            [response, r.lesionScale] = lesionEnhanceRun(r.hsvDeveined, r.analysisMask, ...
                r.leafTable.MaxInt, p.lesion.detection, p.leaf.colour.hueScale);
            [r.lesionMask, r.lesionPeak, r.lesionResponse] = lesionDetectRun(response, ...
                p.lesion.detection.threshold);
            r.lesionTable = lesionMeasureRun(r.lesionMask, r.hsvAligned, r.cropAligned, r.leafLabel, ...
                r.leafTable.MaxInt, r.mmPerPixel);

        case 'criteria'
            r.localImage = [];
            if p.cluster.main.criteria.use
                r.localImage = lesionCriteriaRun(r.cropAligned, r.hsvAligned, r.analysisMask, ...
                    p.cluster.main.criteria);
            end

        case 'kmeans'
            f = {'clusterLabel', 'classIdx', 'clusterCentres', 'clusterFeatures'};
            r = rmfield(r, intersect(fieldnames(r), f));
            if p.cluster.main.kmeans.use
                if ~isfield(r, 'localImage'), r.localImage = []; end
                enhanced = [];
                if strcmp(p.cluster.main.kmeans.mode, 'enhanced')
                    enhanced = lesionEnhancedImage(r.hsvDeveined, r.leafTable.MaxInt, ...
                        p.lesion.detection, p.leaf.colour.hueScale);
                end
                rng(0, 'twister');          % k-means replicates start from random seeds
                [r.clusterLabel, r.classIdx, r.clusterCentres, r.clusterFeatures] = lesionKmeansRun( ...
                    r.cropAligned, r.hsvAligned, enhanced, r.lesionResponse, r.localImage, ...
                    r.analysisMask, p.cluster.main.kmeans);
            end

        otherwise
            error('lesionPipelineStep:step', 'Unknown step ''%s''.', step);
    end
end
