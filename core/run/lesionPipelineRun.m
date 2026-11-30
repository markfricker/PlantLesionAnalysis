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
%     leafMaskUnedited  leaf mask before edits
%     leafTableOriginal, leafStatsOriginal
%                       leaf measurements before alignment [colour step's leaf_properties]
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
%   Each step is lesionPipelineStep, which the app also uses, in the order
%   lesionPipelineSteps gives. k-means seeds the random generator
%   (rng(0,'twister')) so it repeats.

    o = inputParser;
    o.addParameter('Until', '');
    o.parse(varargin{:});
    until = o.Results.Until;

    if ischar(im) || isstring(im)
        im = imread(im);
    end
    r = struct('image', im);
    clear im
    log = cell(0, 3);
    for step = lesionPipelineSteps()
        t0 = tic;
        r = lesionPipelineStep(r, p, step{1});
        if strcmp(step{1}, 'crop')
            r = rmfield(r, 'image');        % only the crop is needed from here on
        end
        log(end+1, :) = {step{1}, toc(t0), memUsedMB()}; %#ok<AGROW>
        if strcmp(step{1}, until)
            break
        end
    end
    r.steps = cell2table(log, 'VariableNames', {'Step', 'Seconds', 'MemMB'});
end

function mb = memUsedMB()
    mb = NaN;
    try
        u = memory;
        mb = u.MemUsedMATLAB / 2^20;
    catch
    end
end
