function paths = lesionParameterLeafPaths(s, prefix)
%LESIONPARAMETERLEAFPATHS  Dotted paths of every leaf in a parameter struct.
%   paths = lesionParameterLeafPaths(s) returns a column cellstr such as
%   {'file.main.load.rotate'; ...}. Recurses into scalar structs only; any
%   other value (numbers, strings, cell arrays of edits, []) is a leaf.

    if nargin < 2, prefix = ''; end
    paths = cell(0, 1);
    fn = fieldnames(s);
    for k = 1:numel(fn)
        v = s.(fn{k});
        if isempty(prefix)
            p = fn{k};
        else
            p = [prefix '.' fn{k}];
        end
        if isstruct(v) && isscalar(v)
            paths = [paths; lesionParameterLeafPaths(v, p)]; %#ok<AGROW>
        else
            paths{end+1, 1} = p; %#ok<AGROW>
        end
    end
end
