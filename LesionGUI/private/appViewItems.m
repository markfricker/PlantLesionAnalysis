function appViewItems(app, showA, showB)
%APPVIEWITEMS  Refresh the view dropdowns and redraw both views.
%   appViewItems(app) keeps the current choices where still available.
%   appViewItems(app, showA, showB) switches the views to those images
%   ('' = keep).

    cat = appViewCatalogue(app);
    names = {cat.name};
    if isempty(names)
        names = {'(none)'};
    end
    pairs = {app.ViewADropDown, 'Scan'; app.ViewBDropDown, 'Scan'};
    wants = {'', ''};
    if nargin > 1, wants{1} = showA; end
    if nargin > 2, wants{2} = showB; end
    for k = 1:2
        dd = pairs{k, 1};
        old = dd.Value;
        dd.Items = names;
        if ~isempty(wants{k}) && any(strcmp(names, wants{k}))
            dd.Value = wants{k};
        elseif any(strcmp(names, old))
            dd.Value = old;
        else
            dd.Value = names{end};
        end
    end
    appView(app);
end
