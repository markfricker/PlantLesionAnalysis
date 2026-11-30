function [p, layers] = lesionParameters(varargin)
%LESIONPARAMETERS  Build the live parameter set from defaults and overrides.
%   p = lesionParameters() returns the factory defaults (lesionParameterSchema).
%
%   p = lesionParameters(src1, src2, ...) overlays each source in turn, so a
%   later source wins. Each source is either
%     - a sparse parameter struct (strand.module.step.field), or
%     - a .mat file holding one, saved as 'parameterOverride' (what the
%       parameter editor and lesionParameterSave write) or 'parameterProfile'.
%   [] and '' sources are skipped. The layering is AnalyzER's:
%
%       factory defaults  (+) profile (configs/*.mat)
%                         (+) per-dataset saved values
%                         (+) ad-hoc override
%
%   e.g.  p = lesionParameters('configs\rice.mat', 'leaf1_parameters.mat');
%
%   Every source is validated (lesionParameterValidate) and an error lists
%   all problems found, so a misspelt field never silently does nothing.
%
%   [p, layers] = lesionParameters(...) also returns the sparse struct
%   each source contributed, in order, for display in the parameter editor.

    defaults = lesionParameterSchema();
    meta = lesionParameterSchemaMeta();
    p = defaults;
    layers = {};
    for k = 1:numel(varargin)
        src = varargin{k};
        if isempty(src)
            continue
        end
        [ov, name] = readSource(src, k);
        problems = lesionParameterValidate(ov, defaults, meta);
        if ~isempty(problems)
            error('lesionParameters:invalid', 'Invalid parameters in %s:\n  %s', ...
                name, strjoin(problems, '\n  '));
        end
        p = lesionMergeParamStructsSparse(p, ov);
        layers{end+1} = ov; %#ok<AGROW>
    end
end

function [ov, name] = readSource(src, k)
    if isstruct(src)
        ov = src;
        name = sprintf('source %d (struct)', k);
        return
    end
    name = char(src);
    if ~isfile(name)
        error('lesionParameters:noFile', 'Parameter file not found: %s', name);
    end
    w = whos('-file', name);
    vars = {w.name};
    if any(strcmp(vars, 'parameterOverride'))
        t = load(name, 'parameterOverride');
        ov = t.parameterOverride;
    elseif any(strcmp(vars, 'parameterProfile'))
        t = load(name, 'parameterProfile');
        ov = t.parameterProfile;
    else
        error('lesionParameters:badFile', ...
            '%s holds neither ''parameterOverride'' nor ''parameterProfile''.', name);
    end
end
