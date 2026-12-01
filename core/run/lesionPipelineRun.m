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
%     lesionResponse, lesionScale               [lesion_max, lesion_size]
%                       (r6's enhanced image: lesionEnhancedImage, on demand)
%     lesionMask, lesionPeak                    [bwlesions, lesions]
%     lesionTable                               [lesion_properties]
%     localImage                                [local]
%     clusterLabel, classIdx, clusterCentres, clusterFeatures   [kmeans, ClassIdx, Ccentre]
%     steps             table: Step, Seconds, MemMB (MATLAB memory after the step)
%
%   r = lesionPipelineRun(..., 'Until', step) stops after that step
%   ('crop', 'segment', 'colour', 'process', 'lesions', ...).
%
%   r = lesionPipelineRun(..., 'Keep', 'results') frees each large
%   intermediate image as soon as no later step needs it, and keeps only
%   the tables, cropAligned, analysisMask, lesionMask, leafLabel,
%   lesionResponse and the clustering results: about half the peak memory,
%   for batch runs. 'Keep', 'all' (default) keeps everything (the app and
%   the r6 comparison need it).
%
%   When im is a TIFF file name and a crop is set, only the crop region
%   is read from the file (same pixels, less time and memory); r.steps
%   then has a 'load' row for the reading.
%
%   Each step is lesionPipelineStep, which the app also uses, in the order
%   lesionPipelineSteps gives. k-means seeds the random generator
%   (rng(0,'twister')) so it repeats.

    o = inputParser;
    o.addParameter('Until', '');
    o.addParameter('Keep', 'all', @(x) any(strcmp(x, {'all', 'results'})));
    o.parse(varargin{:});
    until = o.Results.Until;
    keepAll = strcmp(o.Results.Keep, 'all');

    log = cell(0, 3);
    t0 = tic;
    if ischar(im) || isstring(im)
        [im, p] = readScan(char(im), p);
        log(end+1, :) = {'load', toc(t0), memUsedMB()};
    end
    r = struct('image', im);
    clear im
    for step = lesionPipelineSteps()
        t0 = tic;
        r = lesionPipelineStep(r, p, step{1});
        if strcmp(step{1}, 'crop')
            r = rmfield(r, 'image');        % only the crop is needed from here on
        end
        if ~keepAll
            r = rmfield(r, intersect(fieldnames(r), notNeededAfter(step{1}, p)));
        end
        log(end+1, :) = {step{1}, toc(t0), memUsedMB()}; %#ok<AGROW>
        if strcmp(step{1}, until)
            break
        end
    end
    r.steps = cell2table(log, 'VariableNames', {'Step', 'Seconds', 'MemMB'});
end

function f = notNeededAfter(step, p)
% fields no later step reads (for 'Keep', 'results')
    km = p.cluster.main.kmeans;
    switch step
        case 'segment'
            f = {'leafMaskUnedited'};
        case 'process'
            f = {'hsv', 'crop', 'leafMask', 'leafStatsOriginal', 'shading'};
        case 'lesions'
            f = {'lesionScale', 'lesionPeak'};
            if ~(km.use && strcmp(km.mode, 'enhanced'))
                f{end+1} = 'hsvDeveined';
            end
        case 'kmeans'
            f = {'hsvDeveined', 'hsvAligned', 'leafMaskAligned'};
        otherwise
            f = {};
    end
end

function [im, p] = readScan(file, p)
% read the scan; for a TIFF with a crop set, only the crop region
    roi = p.process.main.crop.roi;
    [~, ~, ext] = fileparts(file);
    if ~isempty(roi) && any(strcmpi(ext, {'.tif', '.tiff'}))
        info = imfinfo(file);
        pos = round(roi);
        rows = [pos(2), pos(2) + pos(4)];
        cols = [pos(1), pos(1) + pos(3)];
        if rows(1) >= 1 && cols(1) >= 1 && rows(2) <= info(1).Height && cols(2) <= info(1).Width
            im = imread(file, 'PixelRegion', {rows, cols});
            % the crop is now the whole of im; the calibration line is
            % only used for its length, so it needs no change
            p.process.main.crop.roi = [1 1 pos(3) pos(4)];
            return
        end
    end
    im = imread(file);
end

function mb = memUsedMB()
    mb = NaN;
    try
        u = memory;
        mb = u.MemUsedMATLAB / 2^20;
    catch
    end
end
