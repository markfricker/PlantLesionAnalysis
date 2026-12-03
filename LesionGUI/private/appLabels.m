function appLabels(app)
%APPLABELS  Refresh the labels and small tables that summarise settings and results.

    p = app.p;
    r = app.r;

    % calibration
    c = p.file.main.calibration;
    dpi = [];
    if isstruct(r) && isfield(r, 'dpi'), dpi = r.dpi; end
    mm = lesionCalibrationRun(c, dpi);
    if c.use && strcmp(c.source, 'dpi') && ~isempty(dpi)
        app.CalibrationResultLabel.Text = sprintf('%.5g mm per pixel (%.0f dpi, from the file)', mm, dpi);
    elseif c.use && strcmp(c.source, 'line') && ~isempty(c.line)
        app.CalibrationResultLabel.Text = sprintf('%.5g mm per pixel (%.0f dpi, drawn line)', mm, 25.4 / mm);
    elseif c.use && strcmp(c.source, 'dpi') && isstruct(r) && isfield(r, 'image')
        app.CalibrationResultLabel.Text = 'No dpi in the file: draw a line of known length';
    elseif c.use && strcmp(c.source, 'dpi')
        app.CalibrationResultLabel.Text = 'Scale from the image dpi';
    elseif c.use
        app.CalibrationResultLabel.Text = 'Draw a line of known length, or use the image dpi';
    else
        app.CalibrationResultLabel.Text = 'Off: sizes in pixels (1 mm per pixel)';
    end

    % crop
    roi = p.process.main.crop.roi;
    if isempty(roi)
        app.CropRoiLabel.Text = 'whole image';
    else
        app.CropRoiLabel.Text = sprintf('[%d %d %d %d]', round(roi));
    end

    % colour reference table
    names = {'background', 'leaf', 'lesion'};
    rois = {p.process.main.reference.backRoi, p.process.main.reference.leafRoi, p.process.main.reference.lesionRoi};
    data = cell(3, 7);
    for k = 1:3
        data{k, 1} = names{k};
        if ~isempty(rois{k}) && isfield(r, 'colourRef') && size(r.colourRef, 2) >= k
            for j = 1:6
                if j <= 3, f = '%.0f'; else, f = '%.3f'; end
                data{k, j + 1} = sprintf([f ' ' char(177) ' ' f], r.colourRef(j, k), r.colourSd(j, k));
            end
        elseif ~isempty(rois{k})
            data(k, 2:7) = {'(crop)'};
        else
            data(k, 2:7) = {''};
        end
    end
    app.ReferenceTable.Data = data;

    % thresholds used by the leaf criteria
    for k = 1:3
        t = '';
        if isfield(r, 'thresholds') && ~isnan(r.thresholds(k)) && appHas(app, 'segment')
            t = sprintf('%.4g', r.thresholds(k));
        end
        app.(sprintf('SegmentC%dThresholdLabel', k)).Text = t;
    end

    % edits
    e = p.leaf.segmentation.edit;
    n = [numel(e.addLine) numel(e.delLine) numel(e.addArea) numel(e.delArea)];
    if any(n)
        app.EditCountLabel.Text = sprintf('%d lines added, %d erased; %d areas added, %d erased', n);
    else
        app.EditCountLabel.Text = 'no edits';
    end

    % lesions
    if isfield(r, 'lesionTable') && appHas(app, 'lesions')
        L = r.leafTable;
        S = r.lesionTable;
        app.DetectInfoLabel.Text = sprintf('%d leaves, %d lesions, %.2f%% of leaf area', ...
            height(L), height(S), 100 * sum(S.Area) / sum(L.Area));
    else
        app.DetectInfoLabel.Text = '';
    end
end
