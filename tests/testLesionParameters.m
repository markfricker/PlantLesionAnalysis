function tests = testLesionParameters
%TESTLESIONPARAMETERS  Schema, metadata, validation and override round trip.
%   runtests('testLesionParameters')
    tests = functiontests(localfunctions);
end

function testDefaultsAreValid(tc)
    problems = lesionParameterValidate(lesionParameterSchema());
    tc.verifyEmpty(problems, strjoin(problems, newline));
end

function testEveryMetaKeyIsAParameter(tc)
    paths = lesionParameterLeafPaths(lesionParameterSchema());
    keys = lesionParameterSchemaMeta().keys;
    missing = setdiff(keys, paths);
    tc.verifyEmpty(missing, ['Meta entries with no parameter: ' strjoin(missing, ', ')]);
end

function testEnumDefaultsAreOptions(tc)
    s = lesionParameterSchema();
    m = lesionParameterSchemaMeta();
    for k = m.keys
        e = m(k{1});
        if strcmp(e.type, 'enum')
            parts = strsplit(k{1}, '.');
            v = getfield(s, parts{:}); %#ok<GFLD>
            if isnumeric(v), v = num2str(v); end
            tc.verifyTrue(any(strcmp(v, e.options)), sprintf('%s default ''%s'' not in options', k{1}, v));
        end
    end
end

function testValidationCatchesErrors(tc)
    bad = struct();
    bad.leaf.segmentation.criterion1.channel = 'purple';
    bad.leaf.process.mask.border = -1;
    bad.lesion.detection.scale.min = 6;
    bad.leaf.segmentation.cleanup.minAreaUse = 2;
    bad.process.main.crop.roi = [1 2 3];
    bad.leaf.segmentation.edit.addLine = {[1 2 3]};
    bad.leaf.nonsense.step.field = 1;
    problems = lesionParameterValidate(bad);
    tc.verifyNumElements(problems, 7, strjoin(problems, newline));
end

function testSaveLoadRoundTrip(tc)
    p = lesionParameterSchema();
    p.leaf.process.mask.border = 8;
    p.process.main.crop.roi = [10 20 300 400];
    p.leaf.segmentation.edit.addLine = {[1 1; 50 60]};
    f = [tempname '.mat'];
    cleanup = onCleanup(@() delete(f));
    ov = lesionParameterSave(f, p);
    tc.verifyEqual(sort(lesionParameterLeafPaths(ov)), sort({'leaf.process.mask.border'; ...
        'process.main.crop.roi'; 'leaf.segmentation.edit.addLine'}));
    tc.verifyEqual(lesionParameters(f), p);
end

function testLayeringLaterSourceWins(tc)
    a = struct(); a.leaf.process.mask.border = 8; a.lesion.detection.scale.aspect = 4;
    b = struct(); b.leaf.process.mask.border = 2;
    [p, layers] = lesionParameters(a, [], b);
    tc.verifyEqual(p.leaf.process.mask.border, 2);
    tc.verifyEqual(p.lesion.detection.scale.aspect, 4);
    tc.verifyNumElements(layers, 2);
end

function testInvalidSourceErrors(tc)
    a = struct(); a.leaf.process.mask.boarder = 8;
    tc.verifyError(@() lesionParameters(a), 'lesionParameters:invalid');
end
