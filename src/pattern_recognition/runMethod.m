function r = runMethod(A, name, opts, params, featureSet)
% Task 6 for one method: choose the parameters on the validation set, train,
% predict the test set, and measure accuracy, confusion matrix and times.
    if nargin < 4
        params = [];
    end
    if nargin < 5
        featureSet = 'gradientLDA';
    end
    if isempty(opts.cnnConfig)
        opts.cnnConfig = suggestCnnConfig(A.ent.Rstar);
    end
    opts.numClasses = numel(A.classNames);
    rng(opts.seed);
    m = getMethod(name, opts);
    if strcmp(m.input, 'images')
        featureSet = 'images';
    end
    s = A.split;
    Xtr = methodInput(A, m.input, featureSet, s.train);
    Xva = methodInput(A, m.input, featureSet, s.val);
    Xte = methodInput(A, m.input, featureSet, s.test);
    ytr = A.y(s.train); yva = A.y(s.val); yte = A.y(s.test);

    p = m.defaults;
    tuning = [];
    if ~isempty(params)
        p = mergeParams(p, params);
    elseif ~isempty(m.grid)
        bestAcc = -1;
        for g = 1:numel(m.grid)
            pg = mergeParams(p, m.grid{g});
            model = m.train(Xtr, ytr, Xva, yva, pg);
            acc = mean(m.predict(model, Xva) == yva);
            tuning(g).params = m.grid{g};
            tuning(g).valAcc = acc;
            if acc > bestAcc
                bestAcc = acc;
                best = pg;
            end
        end
        p = best;
    end

    r.name = name;
    r.features = featureSet;
    r.params = p;
    r.tuning = tuning;
    tic;
    model = m.train(Xtr, ytr, Xva, yva, p);
    r.trainTime = toc;
    tic;
    yhat = m.predict(model, Xte);
    r.predictTime = toc;
    r.valAcc = mean(m.predict(model, Xva) == yva);
    r.testAcc = mean(yhat == yte);
    r.officialAcc = NaN;            % filled by officialTest
    r.confusion = confusionMatrix(yte, yhat, numel(A.classNames));
    r.yhat = yhat;
    r.model = model;
    r.extra = struct();
    if strcmp(name, 'KNN')
        [~, r.extra.distFraction] = knnPredict(model, Xte);
        tic;
        yb = knnPredictBrute(model, Xte);
        r.extra.bruteTime = toc;
        r.extra.agreement = mean(yb == yhat);
        r.extra.speedup = r.extra.bruteTime / max(r.predictTime, eps);
    end
end
