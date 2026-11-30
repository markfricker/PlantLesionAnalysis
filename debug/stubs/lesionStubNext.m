function v = lesionStubNext(kind)
%LESIONSTUBNEXT  Take the next scripted answer for an interactive call.
%   v = lesionStubNext(kind) removes and returns the first entry of the
%   queue that debug/lesionLegacyRun sets up, checking it is of the
%   expected kind ('rect', 'line', 'poly', 'file', 'text'). Errors if
%   the legacy GUI asks for something the script did not provide, so a
%   headless run can never hang waiting for a mouse click.
%
%   Only on the path while lesionLegacyRun is running (see debug/stubs).

    q = getappdata(0, 'lesionStubQueue');
    if isempty(q)
        error('lesionStub:empty', ...
            'Legacy GUI asked for a %s input but no scripted input is queued.', kind);
    end
    item = q{1};
    if ~strcmp(item.kind, kind)
        error('lesionStub:kind', ...
            'Legacy GUI asked for a %s input but the next scripted input is a %s.', kind, item.kind);
    end
    v = item.value;
    setappdata(0, 'lesionStubQueue', q(2:end));
end
