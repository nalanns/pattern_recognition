function rec = runRecognition(A, opts)
% Task 6: every method on the same split. The CNN gets the images, the other
% methods get the region means chosen in Task 5.
    rec = struct([]);
    for i = 1:numel(opts.methods)
        name = opts.methods{i};
        fprintf('Task 6: %s\n', name);
        r = runMethod(A, name, opts);
        fprintf('  test accuracy %.4f, train %.2f s, predict %.2f s\n', r.testAcc, r.trainTime, r.predictTime);
        if strcmp(name, 'KNN')
            fprintf('  K = %d; brute force %.2f s, ordered search %.1fx faster with %.1f%% of the distances, agreement %.4f\n', ...
                    r.params.K, r.extra.bruteTime, r.extra.speedup, 100 * r.extra.distFraction, r.extra.agreement);
        end
        if isempty(rec)
            rec = r;
        else
            rec(end+1) = r;
        end
    end
end
