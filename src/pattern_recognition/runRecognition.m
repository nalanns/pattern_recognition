function rec = runRecognition(A, opts)
% Task 6: every method on the same split. The feature-based methods run on both
% feature sets, the CNN runs on the images.
    rec = struct([]);
    for i = 1:numel(opts.methods)
        name = opts.methods{i};
        sets = opts.featureSets;
        if strcmp(name, 'CNN')
            sets = {'images'};
        end
        for f = 1:numel(sets)
            fprintf('Task 6: %s, %s\n', name, sets{f});
            r = runMethod(A, name, opts, [], sets{f});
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
end
