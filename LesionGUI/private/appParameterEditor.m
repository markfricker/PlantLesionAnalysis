function appParameterEditor(app)
%APPPARAMETEREDITOR  Table of every parameter: current value, default, constraint.
%   Opens a window listing every parameter path (lesionParameterSchema)
%   with its value, the profile's value and its constraint
%   (lesionParameterSchemaMeta). The Value column can be edited; each edit
%   is validated, and Apply copies the changes to the app and marks the
%   affected steps out of date. Drawn inputs (rectangles, lines, edits)
%   are shown but changed by drawing in the app.
%   Includes the numbers r6 hard-coded (filter sizes etc.).

    defaults = lesionParameters(app.state.profileFile);
    meta = lesionParameterSchemaMeta();
    factory = lesionParameterSchema();
    paths = lesionParameterLeafPaths(app.p);
    n = numel(paths);
    data = cell(n, 4);
    kinds = cell(n, 1);
    for k = 1:n
        parts = strsplit(paths{k}, '.');
        v = getfield(app.p, parts{:}); %#ok<GFLD>
        e = lesionParameterMetaResolve(meta, paths{k}, getfield(factory, parts{:})); %#ok<GFLD>
        kinds{k} = e.type;
        data{k, 1} = paths{k};
        data{k, 2} = show(v);
        data{k, 3} = show(getfield(defaults, parts{:})); %#ok<GFLD>
        data{k, 4} = constraint(e);
    end

    fig = uifigure('Name', 'All parameters', 'Position', [200 150 900 650]);
    t = uitable(fig, 'Position', [10 50 880 590], 'Data', data, ...
        'ColumnName', {'Parameter', 'Value', 'Profile', 'Allowed'}, ...
        'ColumnWidth', {300, 170, 170, 'auto'}, 'ColumnEditable', [false true false false], ...
        'RowName', {});
    pending = struct();
    t.CellEditCallback = @edited;
    uibutton(fig, 'Text', 'Apply', 'Position', [690 12 90 26], 'ButtonPushedFcn', @apply);
    uibutton(fig, 'Text', 'Close', 'Position', [790 12 90 26], 'ButtonPushedFcn', @(~, ~) delete(fig));
    uilabel(fig, 'Position', [10 12 660 26], 'Text', ...
        'Edit the Value column, then Apply. Rectangles, lines and edits are set by drawing in the app.');

    function edited(~, ev)
        k = ev.Indices(1);
        if any(strcmp(kinds{k}, {'roi', 'polylines'}))
            t.Data{k, 2} = ev.PreviousData;
            uialert(fig, 'Set this by drawing in the app.', 'Drawn input');
            return
        end
        v = parse(ev.NewData, kinds{k});
        ov = struct();
        parts = strsplit(paths{k}, '.');
        ov = setfield(ov, parts{:}, v); %#ok<SFLD>
        problems = lesionParameterValidate(ov);
        if ~isempty(problems)
            t.Data{k, 2} = ev.PreviousData;
            uialert(fig, strjoin(problems, newline), 'Invalid value');
            return
        end
        pending = lesionMergeParamStructsSparse(pending, ov);
    end

    function apply(~, ~)
        changed = lesionParameterLeafPaths(pending);
        if isempty(changed), return, end
        app.p = lesionMergeParamStructsSparse(app.p, pending);
        % rerun from the earliest step any change belongs to
        steps = cellfun(@stepOf, changed, 'UniformOutput', false);
        order = lesionPipelineSteps();
        [~, idx] = ismember(strrep(steps, 'edit', 'segment'), order);
        appInvalidate(app, order{min(idx)});
        appParamsToControls(app);
        pending = struct();
        appStatus(app, sprintf('%d parameter(s) changed in the editor', numel(changed)));
    end
end

function s = show(v)
    if iscell(v)
        s = sprintf('(%d drawn)', numel(v));
    elseif ischar(v)
        s = v;
    elseif islogical(v)
        s = mat2str(v);
    else
        s = mat2str(v, 6);
    end
end

function s = constraint(e)
    switch e.type
        case 'enum', s = strjoin(e.options, ' | ');
        case 'logical', s = 'true | false';
        case 'numeric'
            s = e.class;
            if ~isempty(e.min), s = sprintf('%s >= %g', s, e.min); end
            if ~isempty(e.max), s = sprintf('%s <= %g', s, e.max); end
        case 'roi', s = 'drawn rectangle / line';
        case 'polylines', s = 'drawn edits';
        otherwise, s = e.type;
    end
end

function v = parse(text, kind)
    text = strtrim(char(text));
    switch kind
        case 'logical'
            v = any(strcmpi(text, {'true', '1', 'on', 'yes'}));
        case 'numeric'
            v = str2double(text);
        case 'enum'
            d = str2double(text);
            if ~isnan(d) && ~isempty(regexp(text, '^[\d.]+$', 'once'))
                v = d;      % numeric option lists are stored as numbers
            else
                v = text;
            end
        otherwise
            v = text;
    end
end

function step = stepOf(path)
    b = appBindings();
    k = find(strcmp(b(:, 2), path), 1);
    if ~isempty(k)
        step = b{k, 3};
        return
    end
    % parameters without a control: by their place in the tree
    rules = {'file.', 'crop'; 'process.main.crop', 'crop'; 'process.main.reference', 'reference';
             'process.background', 'shading'; 'leaf.segmentation.edit', 'edit';
             'leaf.segmentation', 'segment'; 'leaf.colour', 'colour'; 'leaf.process', 'process';
             'lesion.', 'lesions'; 'cluster.main.criteria', 'criteria'; 'cluster.main.kmeans', 'kmeans'};
    for k = 1:size(rules, 1)
        if startsWith(path, rules{k, 1})
            step = rules{k, 2};
            return
        end
    end
    step = 'crop';
end
