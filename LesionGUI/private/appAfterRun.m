function appAfterRun(app, lastStep)
%APPAFTERRUN  Update labels, views and results after steps have run.
    appLabels(app);
    switch lastStep
        case {'crop', 'reference', 'shading'}
            appViewItems(app, 'Scan', 'Crop');
        case {'segment', 'edit'}
            appViewItems(app, 'Crop', 'Leaf mask');
        case {'colour', 'process'}
            appViewItems(app, 'Aligned', 'Leaves');
        case 'lesions'
            appViewItems(app, 'Overlay', 'Lesion response');
        case 'criteria'
            appViewItems(app, 'Aligned', 'Local criteria');
        case 'kmeans'
            appViewItems(app, 'Aligned', 'Clusters');
    end
    appResults(app);
end
