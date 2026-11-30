function counts = lesionHistCounts(values, centres)
%LESIONHISTCOUNTS  Histogram counts at bin centres, identical to hist(values, centres).
%   counts = lesionHistCounts(values, centres) returns a row vector of
%   counts with exactly the binning of MATLAB's hist (which r6 uses and
%   MATLAB no longer recommends): edges half-way between centres, each
%   edge nudged up by eps so a value on an edge falls in the lower bin,
%   and values beyond the first / last centre counted in the end bins.
%   NaNs are ignored.

    centres = centres(:)';
    edges = [-Inf, centres(1:end-1) + diff(centres)/2, Inf];
    edges = edges + eps(edges);
    edges(1) = -Inf;
    edges(end) = Inf;
    counts = histcounts(values(:), edges);
end
