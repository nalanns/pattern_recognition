function rec = runRecognition(A, opts)
    rec = struct([]);
    for i = 1:numel(opts.methods)
        name = opts.methods{i};
        fprintf('Task 6: %s\n', name);
        r = runMethod(A, name, opts);
        fprintf('  test accuracy %.4f, train %.2f s, predict %.2f s\n', r.testAcc, r.trainTime, r.predictTime);
        if strcmp(name, 'KNN')
            fprintf('  K = %d; brute force %.2f s, accelerated computes %.1f%% of distances, agreement %.4f\n', ...
                    r.params.K, r.extra.bruteTime, 100 * r.extra.distFraction, r.extra.agreement);
        end
        if isempty(rec)
            rec = r;
        else
            rec(end+1) = r;
        end
    end
end
