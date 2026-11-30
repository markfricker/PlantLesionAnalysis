function r = lesionPipelineRun(im, p, varargin)
%LESIONPIPELINERUN  Run the whole lesion analysis on one image, without a window.
%   r = lesionPipelineRun(im, p) runs every step on image im (an RGB
%   uint8 array or an image file name) with parameters p (lesionParameters):
%
%     calibrate > crop > reference > shading > segment > edit >
%     colour > align/veins > lesions > criteria > kmeans
%
%   Steps that are switched off (shading, edit, criteria, kmeans) or have
%   no input (reference without rectangles) are skipped. The steps and
%   their order are r6's (legacy/Mgpathv1r6.m), and with the same
%   parameters the results are the same as r6's (tests/testLesionAgainstLegacy).
%
%   r fields (r6 names in brackets):
%     mmPerPixel        [calib]
%     crop, hsv         cropped RGB and its HSV (V shading-corrected if on) [crop, HSI]
%     colourRef/Sd      colour reference means / SDs [colour_ref/_sd]
%     shading           background estimate [shading]
%     thresholds        values the leaf criteria compared with
%     leafMask          leaf mask after edits [segmented]
%     leafMaskUnedited  leaf mask before edits (only when edits are on)
%     leafTableOriginal leaf measurements before alignment [colour step's leaf_properties]
%     leafMaskAligned, cropAligned, hsvAligned   [bwaligned, cropaligned, HSIaligned]
%     hsvDeveined, analysisMask                  [deveined, mask]
%     leafTable, leafStats, hueHistogram, hueBins, leafLabel
%                       leaf measurements of the aligned leaves
%                       [leaf_properties, leaf_stats, freq, hbins, leaves]
%     enhanced, lesionResponse, lesionScale     [enhanced, lesion_max, lesion_size]
%     lesionMask, lesionPeak                    [bwlesions, lesions]
%     lesionTable                               [lesion_properties]
%     localImage                                [local]
%     clusterLabel, classIdx, clusterCentres, clusterFeatures   [kmeans, ClassIdx, Ccentre]
%     steps             table: Step, Seconds, MemMB (MATLAB memory after the step)
%
%   r = lesionPipelineRun(..., 'Until', step) stops after that step
%   ('crop', 'segment', 'colour', 'process', 'lesions', ...).
%   The random generator is seeded (rng(0,'twister')) so k-means repeats.

    o = inputParser;
    o.addParameter('Until', '');
    o.parse(varargin{:});
    until = o.Results.Until;

    if ischar(im) || isstring(im)
        im = imread(im);
    end
    rng(0, 'twister');
    r = struct();
    log = cell(0, 3);
    t0 = tic;

    % --- calibrate, crop -------------------------------------------------
    r.mmPerPixel = lesionCalibrationRun(p.file.main.calibration);
    [r.crop, r.hsv] = lesionCropRun(im, p.process.main.crop, p.file.main.load.rotate);
    clear im
    mark('crop');
    if stop('crop'), return, end

    % --- colour reference, shading ----------------------------------------
    [r.colourRef, r.colourSd] = lesionReferenceRun(r.crop, r.hsv, p.process.main.reference);
    r.shading = [];
    if p.process.background.shading.use
        [r.hsv, r.shading] = lesionShadingRun(r.hsv, r.colourRef(6, 1), p.process.background.shading);
        mark('shading');
    end

    % --- leaf segmentation, edits -------------------------------------------
    [r.leafMask, r.thresholds] = lesionSegmentRun(r.crop, r.hsv, r.colourRef, r.colourSd, p.leaf.segmentation);
    if p.leaf.segmentation.edit.use
        r.leafMaskUnedited = r.leafMask;
        r.leafMask = lesionEditRun(r.leafMask, p.leaf.segmentation.edit);
    end
    mark('segment');
    if stop('segment'), return, end

    % --- leaf colour on the original leaves ---------------------------------
    [r.leafTableOriginal, leafStats] = lesionLeafStatsRun(r.leafMask, r.hsv, r.mmPerPixel, p.leaf.colour);
    mark('colour');
    if stop('colour'), return, end

    % --- align, veins, then leaf measurements on the aligned leaves --------
    [r.leafMaskAligned, r.cropAligned, r.hsvAligned] = lesionAlignRun(r.leafMask, r.crop, r.hsv, ...
        leafStats, p.leaf.process.align);
    clear leafStats
    [r.hsvDeveined, r.analysisMask] = lesionVeinRun(r.hsvAligned, r.leafMaskAligned, p.leaf.process);
    [r.leafTable, r.leafStats, r.hueHistogram, r.hueBins, r.leafLabel] = ...
        lesionLeafStatsRun(r.leafMaskAligned, r.hsvAligned, r.mmPerPixel, p.leaf.colour);
    mark('process');
    if stop('process'), return, end

    % --- lesions ----------------------------------------------------------------
    [response, r.lesionScale, r.enhanced] = lesionEnhanceRun(r.hsvDeveined, r.analysisMask, ...
        r.leafTable.MaxInt, p.lesion.detection, p.leaf.colour.hueScale);
    [r.lesionMask, r.lesionPeak, r.lesionResponse] = lesionDetectRun(response, p.lesion.detection.threshold);
    clear response
    r.lesionTable = lesionMeasureRun(r.lesionMask, r.hsvAligned, r.cropAligned, r.leafLabel, ...
        r.leafTable.MaxInt, r.mmPerPixel);
    mark('lesions');
    if stop('lesions'), return, end

    % --- optional clustering -------------------------------------------------------
    r.localImage = [];
    if p.cluster.main.criteria.use
        r.localImage = lesionCriteriaRun(r.cropAligned, r.hsvAligned, r.analysisMask, p.cluster.main.criteria);
        mark('criteria');
    end
    if p.cluster.main.kmeans.use
        [r.clusterLabel, r.classIdx, r.clusterCentres, r.clusterFeatures] = lesionKmeansRun( ...
            r.cropAligned, r.hsvAligned, r.enhanced, r.lesionResponse, r.localImage, ...
            r.analysisMask, p.cluster.main.kmeans);
        mark('kmeans');
    end
    finish();

    % ------------------------------------------------------------------------
    function mark(step)
        log(end+1, :) = {step, toc(t0), memUsedMB()};
        t0 = tic;
    end

    function tf = stop(step)
        tf = strcmp(until, step);
        if tf
            finish();
        end
    end

    function finish()
        r.steps = cell2table(log, 'VariableNames', {'Step', 'Seconds', 'MemMB'});
    end
end

function mb = memUsedMB()
    mb = NaN;
    try
        u = memory;
        mb = u.MemUsedMATLAB / 2^20;
    catch
    end
end
