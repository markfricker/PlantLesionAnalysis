function appInvalidate(app, step)
%APPINVALIDATE  Mark step and every later step as needing to be rerun.
%   'edit' only invalidates what follows the leaf mask (the edit itself
%   is re-applied straight away by the caller).

    if strcmp(step, 'edit')
        later = lesionPipelineSteps('colour');
    else
        later = lesionPipelineSteps(step);
    end
    stale = later(ismember(later, app.state.done));
    app.state.done = setdiff(app.state.done, later, 'stable');
    if ~isempty(stale)
        appStatus(app, sprintf('Settings changed: results from ''%s'' on need rerunning.', stale{1}));
    end
end
