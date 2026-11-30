function tests = testLesionReferenceScans
%TESTLESIONREFERENCESCANS  The new pipeline must reproduce r6 on the real reference scans.
%   runtests('testLesionReferenceScans')
%   Needs the scans in tests/reference/images and the *_r6.mat outputs
%   from debug/lesion_reference_harness (neither is in git); each test is
%   skipped (assumption) when they are missing. About 1 minute per scan.
%   Results per scan are also written to debug/harness_logs.
    tests = functiontests(localfunctions);
end

function testAllReferenceScans(tc)
    root = fileparts(fileparts(mfilename('fullpath')));
    d = dir(fullfile(root, 'tests', 'reference', '*_r6.mat'));
    tc.assumeNotEmpty(d, 'No reference outputs in tests/reference (not in git).');
    summary = table();
    for k = 1:numel(d)
        s = load(fullfile(d(k).folder, d(k).name), 'ref');
        if ~isfile(s.ref.info.image)
            tc.verifyFail(['Scan missing: ' s.ref.info.image]);
            continue
        end
        t0 = tic;
        r = lesionPipelineRun(s.ref.info.image, s.ref.p);
        seconds = toc(t0);
        T = lesionCompareToLegacy(s.ref, r);
        ok = all(T.Match);
        tc.verifyTrue(ok, sprintf('%s differs from r6:\n%s', d(k).name, ...
            formattedDisplayText(T(~T.Match, :))));
        summary = [summary; table(string(d(k).name), height(T), nnz(~T.Match), seconds, ...
            sum([s.ref.steps.seconds]), max(r.steps.MemMB), ...
            'VariableNames', {'Reference', 'Outputs', 'Differ', 'NewSeconds', 'R6Seconds', 'NewPeakMemMB'})]; %#ok<AGROW>
        clear r s
    end
    disp(summary);
    writetable(summary, fullfile(root, 'debug', 'harness_logs', ...
        ['pipeline_vs_r6_' char(datetime('now', 'Format', 'yyyyMMdd_HHmmss')) '.csv']));
end
