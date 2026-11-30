function appParamsToControls(app)
%APPPARAMSTOCONTROLS  Show app.p in every bound control (appBindings).
%   Dropdowns get their items from the parameter's option list; numeric
%   options (kernel size, scales, ...) are shown as text and stored as
%   numbers. Also refreshes the labels that summarise drawn inputs.

    b = appBindings();
    meta = lesionParameterSchemaMeta();
    defaults = lesionParameterSchema();
    for k = 1:size(b, 1)
        c = app.(b{k, 1});
        parts = strsplit(b{k, 2}, '.');
        v = getfield(app.p, parts{:}); %#ok<GFLD>
        switch class(c)
            case 'matlab.ui.control.DropDown'
                e = lesionParameterMetaResolve(meta, b{k, 2}, getfield(defaults, parts{:})); %#ok<GFLD>
                c.Items = e.options;
                if isnumeric(v), v = num2str(v); end
                c.Value = v;
            case 'matlab.ui.control.CheckBox'
                c.Value = logical(v);
            otherwise
                c.Value = v;
        end
    end
    appLabels(app);
end
