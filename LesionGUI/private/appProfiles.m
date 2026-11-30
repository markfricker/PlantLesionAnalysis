function out = appProfiles(name)
%APPPROFILES  Parameter profiles in the project's configs folder.
%   names = appProfiles() lists the profile names (configs/*.mat).
%   file = appProfiles(name) returns the profile's file, '' for 'defaults'.

    folder = fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'configs');
    if nargin == 0
        d = dir(fullfile(folder, '*.mat'));
        out = erase({d.name}, '.mat');
    elseif strcmp(name, 'defaults')
        out = '';
    else
        out = fullfile(folder, [name '.mat']);
    end
end
