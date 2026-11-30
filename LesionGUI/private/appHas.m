function tf = appHas(app, steps)
%APPHAS  True for each step whose results are up to date with app.p.
    if ischar(steps), steps = {steps}; end
    tf = ismember(steps, app.state.done);
end
