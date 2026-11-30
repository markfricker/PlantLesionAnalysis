function d = lesionParameterSparseDiff(base, p)
%LESIONPARAMETERSPARSEDIFF  Sparse struct of the leaves where p differs from base.
%   d = lesionParameterSparseDiff(base, p) returns the parameterOverride
%   that turns base into p: lesionMergeParamStructsSparse(base, d) equals p.
%   Leaves present in p but not in base are included. Used to save only
%   what a dataset or profile changes, as AnalyzER does.

    d = struct();
    fn = fieldnames(p);
    for k = 1:numel(fn)
        v = p.(fn{k});
        if isfield(base, fn{k}) && isstruct(v) && isscalar(v) ...
                && isstruct(base.(fn{k})) && isscalar(base.(fn{k}))
            sub = lesionParameterSparseDiff(base.(fn{k}), v);
            if ~isempty(fieldnames(sub))
                d.(fn{k}) = sub;
            end
        elseif ~isfield(base, fn{k}) || ~isequal(base.(fn{k}), v)
            d.(fn{k}) = v;
        end
    end
end
