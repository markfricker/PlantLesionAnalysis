function tests = testLesionAppFileFormat
%TESTLESIONAPPFILEFORMAT  LesionApp.m/.xml are byte-for-byte as App Designer writes them.
%   App Designer (R2026b plain-text apps) regenerates the generated parts
%   of LesionApp.m and compares them with the file exactly; any difference
%   gives "This app was edited outside App Designer and contains MATLAB
%   code that cannot be opened in App Designer". Checked here:
%     - CRLF line endings, no lone LF, no BOM, no tabs (.m and .xml);
%     - the .m ends with the final 'end' and NO newline after it;
%     - App Designer's parser finds exactly the callbacks the .xml uses
%       (no orphan or missing callbacks).
%   The component property order and callback headers are checked by
%   python utils/checkAppDesignerFormat.py. Run both after any scripted
%   edit of the app files; then open the app in App Designer.
    tests = functiontests(localfunctions);
end

function testBytes(tc)
    root = fileparts(fileparts(mfilename('fullpath')));
    for f = {'LesionApp.m', 'LesionApp.xml'}
        b = fileread(fullfile(root, 'LesionGUI', f{1}));
        nLF = nnz(b == newline);
        nCRLF = numel(strfind(b, sprintf('\r\n')));
        tc.verifyEqual(nCRLF, nLF, [f{1} ': every line must end in CRLF']);
        tc.verifyFalse(startsWith(b, char([239 187 191])), [f{1} ': no BOM']);
        tc.verifyFalse(contains(b, sprintf('\t')), [f{1} ': no tabs']);
    end
    m = fileread(fullfile(root, 'LesionGUI', 'LesionApp.m'));
    tc.verifyTrue(endsWith(m, sprintf('\r\nend')), 'LesionApp.m must end with ''end'' and no newline');
end

function testCallbacksMatchLayout(tc)
    root = fileparts(fileparts(mfilename('fullpath')));
    f = fullfile(root, 'LesionGUI', 'LesionApp.m');
    des = appdesigner.internal.serialization.PlainTextDeserializer(f, {});
    code = des.getAppData().code;
    cb = {code.Callbacks.Name};
    x = fileread(strrep(f, '.m', '.xml'));
    t = regexp(x, '<(\w+Fcn)>(\w+)</\w+Fcn>', 'tokens');
    refs = unique(cellfun(@(c) c{2}, t(~cellfun(@(c) strcmp(c{1}, 'StartupFcn'), t)), 'UniformOutput', false));
    tc.verifyEmpty(setdiff(cb, refs), 'callbacks no component uses (orphans)');
    tc.verifyEmpty(setdiff(refs, cb), 'callbacks the layout uses but the code lacks');
end
