function S = lesionMergeParamStructsSparse(S, T)
%LESIONMERGEPARAMSTRUCTSSPARSE  Recursive sparse-struct overlay.
%   S = lesionMergeParamStructsSparse(S, T) writes every leaf of T into S,
%   recursing into matching scalar sub-structs and otherwise replacing S's
%   value with T's whole value (a plain value, [] or a cell array of
%   edits). Same semantics as AnalyzER's funcMergeParamStructsSparse.

    if ~isstruct(T) || ~isscalar(T)
        return
    end
    fn = fieldnames(T);
    for k = 1:numel(fn)
        Tk = T.(fn{k});
        if isfield(S, fn{k}) && isstruct(S.(fn{k})) && isscalar(S.(fn{k})) ...
                && isstruct(Tk) && isscalar(Tk)
            S.(fn{k}) = lesionMergeParamStructsSparse(S.(fn{k}), Tk);
        else
            S.(fn{k}) = Tk;
        end
    end
end
