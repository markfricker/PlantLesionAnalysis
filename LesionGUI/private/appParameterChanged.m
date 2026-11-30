function appParameterChanged(app, event)
%APPPARAMETERCHANGED  A bound control changed: update app.p and mark steps to rerun.
%   Shared callback of every control in appBindings. Mask edits (line
%   width) are applied straight away; anything else marks its step and the
%   later ones as out of date, to be rerun by the next Run button.

    name = findName(app, event.Source);
    b = appBindings();
    k = find(strcmp(b(:, 1), name), 1);
    path = b{k, 2};
    v = event.Value;
    if isa(event.Source, 'matlab.ui.control.DropDown')
        defaults = lesionParameterSchema();
        parts = strsplit(path, '.');
        if isnumeric(getfield(defaults, parts{:})) %#ok<GFLD>
            v = str2double(v);
        end
    end
    ov = setPath(struct(), path, v);
    problems = lesionParameterValidate(ov);
    if ~isempty(problems)
        uialert(app.MainScreen, strjoin(problems, newline), 'Invalid value');
        event.Source.Value = event.PreviousValue;
        return
    end
    app.p = lesionMergeParamStructsSparse(app.p, ov);
    appInvalidate(app, b{k, 3});
    if strcmp(b{k, 3}, 'edit') && appHas(app, 'segment')
        appRunTo(app, 'edit');
    end
    appLabels(app);
end

function name = findName(app, h)
    props = properties(app);
    for k = 1:numel(props)
        if isequal(app.(props{k}), h)
            name = props{k};
            return
        end
    end
    error('appParameterChanged:unknown', 'Control not found.');
end

function s = setPath(s, path, v)
    parts = strsplit(path, '.');
    s = setfield(s, parts{:}, v); %#ok<SFLD>
end
