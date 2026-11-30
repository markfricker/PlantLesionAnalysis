function e = lesionParameterMetaResolve(meta, path, defaultValue)
%LESIONPARAMETERMETARESOLVE  Resolve a parameter's metadata (explicit + inferred).
%   e = lesionParameterMetaResolve(meta, path, defaultValue)
%     meta         - containers.Map from lesionParameterSchemaMeta() (or [])
%     path         - dotted parameter path, e.g. 'leaf.process.mask.border'
%     defaultValue - the schema default for this leaf; used to infer the
%                    type / class where meta has no explicit entry.
%
%   Returns a struct always carrying .type, .class, .min, .max, .options,
%   .tooltip, as AnalyzER's funcParameterMetaResolve: a logical default or
%   a 0/1 number named *Use gives 'logical', other numbers 'numeric'
%   (integer when whole), anything else 'string'.
%
%   See also lesionParameterSchemaMeta, lesionParameterValidate.

    if ~isempty(meta) && isa(meta, 'containers.Map') && isKey(meta, path)
        e = meta(path);
    else
        e = struct();
    end
    for f = {'type','class','tooltip'}
        if ~isfield(e, f{1}), e.(f{1}) = ''; end
    end
    for f = {'min','max'}
        if ~isfield(e, f{1}), e.(f{1}) = []; end
    end
    if ~isfield(e, 'options'), e.options = {}; end

    name = regexp(path, '[^.]+$', 'match', 'once');
    if isempty(e.type)
        if islogical(defaultValue)
            e.type = 'logical';
        elseif isnumeric(defaultValue) && isscalar(defaultValue) ...
                && ~isempty(regexpi(name, 'use$', 'once')) && ismember(defaultValue, [0 1])
            e.type = 'logical';
        elseif isnumeric(defaultValue)
            e.type = 'numeric';
        else
            e.type = 'string';
        end
    end
    if isempty(e.class)
        switch e.type
            case 'logical'
                e.class = 'logical';
            case {'numeric', 'enum'}
                if isnumeric(defaultValue) && ~isempty(defaultValue) ...
                        && all(defaultValue(:) == round(defaultValue(:)))
                    e.class = 'integer';
                elseif isnumeric(defaultValue)
                    e.class = 'floating';
                end
        end
    end
end
