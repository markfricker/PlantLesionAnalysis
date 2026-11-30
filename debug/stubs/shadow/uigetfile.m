function varargout = uigetfile(varargin) %#ok<STOUT,INUSD>
%UIGETFILE  Headless stub of uigetfile for debug/lesionLegacyRun (see debug/stubs/README.md; copied into private/ beside r6 at run time).
    f = lesionStubNext('file');
    [folder, name, ext] = fileparts(f);
    varargout{1} = [name ext];
    varargout{2} = [folder filesep];
    varargout{3} = 1;
end
