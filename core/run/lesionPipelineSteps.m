function steps = lesionPipelineSteps(from)
%LESIONPIPELINESTEPS  The analysis steps in order (see lesionPipelineStep).
%   steps = lesionPipelineSteps() returns all steps.
%   steps = lesionPipelineSteps(from) returns from and the steps after it:
%   what has to be rerun when a parameter of step 'from' changes.
%   ('edit' is part of 'segment' in the order.)

    steps = {'crop', 'reference', 'shading', 'segment', 'colour', 'process', ...
             'lesions', 'criteria', 'kmeans'};
    if nargin > 0
        if strcmp(from, 'edit')
            from = 'segment';
        end
        k = find(strcmp(steps, from), 1);
        if isempty(k)
            error('lesionPipelineSteps:step', 'Unknown step ''%s''.', from);
        end
        steps = steps(k:end);
    end
end
