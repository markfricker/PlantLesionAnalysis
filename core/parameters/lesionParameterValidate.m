function problems = lesionParameterValidate(p, defaults, meta)
%LESIONPARAMETERVALIDATE  Check a parameter struct against the schema.
%   problems = lesionParameterValidate(p) returns a cellstr, one line per
%   problem (empty when p is valid):
%     - a leaf that is not in lesionParameterSchema (misspelt / obsolete);
%     - an enum value not in its option list;
%     - a number outside its min / max, or not whole for class 'integer';
%     - a logical that is not true/false/0/1;
%     - a rectangle that is not [] or 1x4, a line not [] or 2x2;
%     - an edit list that is not a cell array of N x 2 arrays.
%   p may be complete or sparse (an override).
%
%   problems = lesionParameterValidate(p, defaults, meta) uses the given
%   schema and metadata instead of the factory ones.

    if nargin < 2 || isempty(defaults), defaults = lesionParameterSchema(); end
    if nargin < 3 || isempty(meta),     meta = lesionParameterSchemaMeta(); end

    problems = {};
    paths = lesionParameterLeafPaths(p);
    for k = 1:numel(paths)
        path = paths{k};
        parts = strsplit(path, '.');
        try
            def = getfield(defaults, parts{:}); %#ok<GFLD>
        catch
            problems{end+1, 1} = sprintf('%s: not a parameter', path); %#ok<AGROW>
            continue
        end
        v = getfield(p, parts{:}); %#ok<GFLD>
        e = lesionParameterMetaResolve(meta, path, def);
        msg = checkValue(v, e);
        if ~isempty(msg)
            problems{end+1, 1} = sprintf('%s: %s', path, msg); %#ok<AGROW>
        end
    end
end

function msg = checkValue(v, e)
    msg = '';
    switch e.type
        case 'enum'
            if isnumeric(v)
                s = num2str(v);
            else
                s = v;
            end
            if ~(ischar(s) || isstring(s)) || ~any(strcmp(char(s), e.options))
                msg = sprintf('''%s'' is not one of {%s}', char(string(s)), strjoin(e.options, ', '));
            end
        case 'logical'
            if ~(isscalar(v) && (islogical(v) || (isnumeric(v) && ismember(v, [0 1]))))
                msg = 'must be true or false';
            end
        case 'numeric'
            if ~isnumeric(v) || ~isscalar(v) || ~isreal(v) || isnan(v)
                msg = 'must be a single real number';
            elseif ~isempty(e.min) && v < e.min
                msg = sprintf('%g is below the minimum %g', v, e.min);
            elseif ~isempty(e.max) && v > e.max
                msg = sprintf('%g is above the maximum %g', v, e.max);
            elseif strcmp(e.class, 'integer') && v ~= round(v)
                msg = sprintf('%g must be a whole number', v);
            end
        case 'roi'
            if ~(isempty(v) || (isnumeric(v) && (isequal(size(v), [1 4]) || isequal(size(v), [2 2]))))
                msg = 'must be [], a rectangle [x y w h] or a line [x1 y1; x2 y2]';
            end
        case 'polylines'
            ok = iscell(v) && all(cellfun(@(x) isnumeric(x) && size(x, 2) == 2, v));
            if ~ok
                msg = 'must be a cell array of N x 2 [x y] vertex arrays';
            end
        case 'string'
            if ~(ischar(v) || isstring(v))
                msg = 'must be text';
            end
    end
end
