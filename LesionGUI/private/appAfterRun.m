function appAfterRun(app, lastStep)
%APPAFTERRUN  Update labels, views and results after steps have run.
    appLabels(app);
    if appScoring(app, 'active')
        % scoring: keep the views on the crop (no detections while scoring)
        appViewItems(app);
        appResults(app);
        return
    end
    switch lastStep
        case {'crop', 'reference', 'shading'}
            appViewItems(app, 'Scan', 'Crop');
        case {'segment', 'edit'}
            appViewItems(app, 'Crop', 'Leaf mask');
        case {'colour', 'process'}
            appViewItems(app, 'Aligned', 'Leaves');
        case 'lesions'
            appViewItems(app, 'Overlay', 'Lesion response');
    end
    appResults(app);
end
