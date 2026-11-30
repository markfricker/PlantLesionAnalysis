function parameterOverride = lesionParameterSave(file, p, base)
%LESIONPARAMETERSAVE  Save parameters as a sparse override .mat file.
%   lesionParameterSave(file, p) saves the leaves of p that differ from
%   the factory defaults as the variable 'parameterOverride', the format
%   lesionParameters reads back and AnalyzER uses for profiles and
%   per-dataset parameters.
%
%   lesionParameterSave(file, p, base) saves the difference from base
%   instead (e.g. a dataset's changes on top of its profile).
%
%   Returns the saved struct.

    if nargin < 3 || isempty(base)
        base = lesionParameterSchema();
    end
    problems = lesionParameterValidate(p);
    if ~isempty(problems)
        error('lesionParameterSave:invalid', 'Not saved, invalid parameters:\n  %s', ...
            strjoin(problems, '\n  '));
    end
    parameterOverride = lesionParameterSparseDiff(base, p);
    save(file, 'parameterOverride');
end
