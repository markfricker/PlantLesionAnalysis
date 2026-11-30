function appEdit(app, what, event)
%APPEDIT  Manual leaf-mask edits: draw, undo, clear, or load r6 edits.
%   Edits are stored in the parameters (leaf.segmentation.edit), so they
%   are saved with 'Save for scan' and reapplied by batch runs. Each edit
%   is applied straight away to the segmented mask.

    e = app.p.leaf.segmentation.edit;
    switch what
        case {'EditAddLineButtonPushed', 'EditDelLineButtonPushed', 'EditAddAreaButtonPushed', 'EditDelAreaButtonPushed'}
            if ~segmented(app), return, end
            spec = struct( ...
                'EditAddLineButtonPushed', {{'addLine', 'polyline', 'Click points along a line to add (double-click to end)'}}, ...
                'EditDelLineButtonPushed', {{'delLine', 'polyline', 'Click points along a line to erase (double-click to end)'}}, ...
                'EditAddAreaButtonPushed', {{'addArea', 'polygon', 'Click round an area to add (double-click to close)'}}, ...
                'EditDelAreaButtonPushed', {{'delArea', 'polygon', 'Click round an area to erase (double-click to close)'}});
            s = spec.(what);
            pos = appDraw(app, s{2}, 'crop', event, s{3});
            if isempty(pos), return, end
            app.state.editUndo{end+1} = e;
            e.(s{1}){end+1} = pos;
        case 'undo'
            if isempty(app.state.editUndo)
                appStatus(app, 'Nothing to undo');
                return
            end
            e = app.state.editUndo{end};
            app.state.editUndo(end) = [];
        case 'clear'
            app.state.editUndo{end+1} = e;
            [e.addLine, e.delLine, e.addArea, e.delArea] = deal({});
        case 'load'
            % r6 edit file: a struct 'edits' with addline, delline, addarea, delarea
            try
                t = load(event, 'edits');
                old = t.edits;
            catch err
                appAlert(app, sprintf('Not an r6 edit file:\n%s', err.message));
                return
            end
            app.state.editUndo{end+1} = e;
            map = {'addline', 'addLine'; 'delline', 'delLine'; 'addarea', 'addArea'; 'delarea', 'delArea'};
            for k = 1:4
                v = {};
                if isfield(old, map{k, 1}) && iscell(old.(map{k, 1}))
                    v = old.(map{k, 1});
                end
                e.(map{k, 2}) = v;
            end
    end
    e.use = ~isempty(e.addLine) || ~isempty(e.delLine) || ~isempty(e.addArea) || ~isempty(e.delArea);
    app.p.leaf.segmentation.edit = e;
    appInvalidate(app, 'edit');
    if appHas(app, 'segment')
        appRunTo(app, 'edit');
    else
        appLabels(app);
        appView(app);
    end
end

function ok = segmented(app)
    ok = appHas(app, 'segment') || appRunTo(app, 'segment');
end
