function r = runMethod(A, name, opts, params)
    m = getMethod(name, opts);
    s = A.split;
    if strcmp(m.input, 'images')
        Xtr = A.T(:, :, :, s.train); Xva = A.T(:, :, :, s.val); Xte = A.T(:, :, :, s.test);
    else
        Xtr = A.X(s.train, :); Xva = A.X(s.val, :); Xte = A.X(s.test, :);
    end
    ytr = A.y(s.train); yva = A.y(s.val); yte = A.y(s.test);

    p = m.defaults;
    r.tuning = [];
    if nargin >= 4 && ~isempty(params)
        p = mergeParams(p, params);
    elseif ~isempty(m.grid)
        bestAcc = -1;
        for g = 1:numel(m.grid)
            pg = mergeParams(p, m.grid{g});
            model = m.train(Xtr, ytr, Xva, yva, pg);
            acc = mean(m.predict(model, Xva) == yva);
            r.tuning(g).params = m.grid{g};
            r.tuning(g).valAcc = acc;
            if acc > bestAcc
                bestAcc = acc;
                best = pg;
            end
        end
        p = best;
    end

    tic;
    model = m.train(Xtr, ytr, Xva, yva, p);
    r.trainTime = toc;
    tic;
    if strcmp(name, 'KNN')
        [yhat, nDist] = knnPredict(model, Xte);
    else
        yhat = m.predict(model, Xte);
    end
    r.predictTime = toc;

    r.name = name;
    r.params = p;
    r.valAcc = mean(m.predict(model, Xva) == yva);
    r.testAcc = mean(yhat == yte);
    r.confusion = confusionMatrix(yte, yhat, numel(A.classNames));
    r.yhat = yhat;
    r.model = model;
    r.extra = struct();
    if strcmp(name, 'KNN')
        tic;
        yb = knnPredictBrute(model, Xte);
        r.extra.bruteTime = toc;
        r.extra.agreement = mean(yb == yhat);
        r.extra.distFraction = nDist / (numel(yte) * numel(ytr));
    end
end
