function ok = appRunTo(app, target)
%APPRUNTO  Run every out-of-date step up to and including target.
%   ok = appRunTo(app, target) runs, in order, the steps up to target
%   that are not up to date with app.p (appHas), using the same
%   lesionPipelineStep as the headless pipeline, with a progress dialog.
%   target 'edit' re-applies the mask edits only. Errors are shown in a
%   dialog (or rethrown when the app is hidden, e.g. in tests); ok is
%   false if a step failed or there is no image.

    ok = false;
    if ~isfield(app.r, 'image')
        appAlert(app, 'Load an image first.');
        return
    end
    if strcmp(target, 'edit')
        steps = {'edit'};
    else
        order = lesionPipelineSteps();
        steps = order(1:find(strcmp(order, target)));
        first = find(~appHas(app, steps), 1);
        steps = steps(first:end);
    end
    if isempty(steps)
        ok = true;
        return
    end

    visible = strcmp(app.MainScreen.Visible, 'on');
    dlg = [];
    if visible
        dlg = uiprogressdlg(app.MainScreen, 'Title', 'Working', 'Indeterminate', 'on');
        cleanup = onCleanup(@() delete(dlg));
    end
    for k = 1:numel(steps)
        msg = sprintf('Step %d of %d: %s ...', k, numel(steps), steps{k});
        if ~isempty(dlg), dlg.Message = msg; end
        appStatus(app, msg);
        t0 = tic;
        try
            app.r = lesionPipelineStep(app.r, app.p, steps{k});
        catch err
            appAlert(app, sprintf('Step ''%s'' failed:\n%s', steps{k}, err.message), err);
            appInvalidate(app, steps{k});
            return
        end
        if ~strcmp(steps{k}, 'edit')
            app.state.done = union(app.state.done, steps(k), 'stable');
        end
        app.state.seconds.(steps{k}) = toc(t0);
    end
    ok = true;
    appStatus(app, sprintf('Done: %s (%.1f s)', strjoin(steps, ', '), ...
        sum(cellfun(@(s) app.state.seconds.(s), steps))));
    appAfterRun(app, steps{end});
end
