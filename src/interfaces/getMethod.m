function m = getMethod(name, opts)
% Common interface of all methods: model = m.train(Xtr, ytr, Xva, yva, params),
% yhat = m.predict(model, X). m.grid lists the parameter values to try on the
% validation set, m.input says whether the method needs features or images.
    m.name = name;
    m.input = 'features';
    m.grid = {};
    switch name
        case 'KNN'
            m.defaults = struct('K', 1);
            m.grid = {struct('K', 1), struct('K', 3), struct('K', 5), struct('K', 7), struct('K', 9)};
            m.train = @(Xtr, ytr, Xva, yva, p) knnTrain(Xtr, ytr, p);
            m.predict = @knnPredict;
        case 'Mahalanobis'
            m.defaults = struct('reg', 1e-2);
            m.grid = {struct('reg', 1e-3), struct('reg', 1e-2), struct('reg', 1e-1), struct('reg', 1), struct('reg', 10)};
            m.train = @(Xtr, ytr, Xva, yva, p) mahalanobisTrain(Xtr, ytr, p);
            m.predict = @mahalanobisPredict;
        case 'SVM'
            m.defaults = struct('lambda', 1e-3, 'lr', 0.1, 'momentum', 0.9, 'epochs', 400);
            m.grid = {struct('lambda', 1e-4), struct('lambda', 1e-3), struct('lambda', 1e-2)};
            m.train = @(Xtr, ytr, Xva, yva, p) svmTrain(Xtr, ytr, p);
            m.predict = @svmPredict;
        case 'NaiveBayes'
            m.defaults = struct();
            m.train = @(Xtr, ytr, Xva, yva, p) naiveBayesTrain(Xtr, ytr, p);
            m.predict = @naiveBayesPredict;
        case 'CNN'
            m.input = 'images';
            m.defaults = struct('config', opts.cnnConfig, 'epochs', opts.cnnEpochs, 'lr', 0.01, ...
                                'momentum', 0.9, 'batch', 64, 'shift', opts.cnnShift, ...
                                'decay', opts.cnnDecay, 'numClasses', opts.numClasses);
            m.train = @cnnTrainWrapper;
            m.predict = @(model, X) cnnPredict(model.net, X);
        otherwise
            error('Unknown method %s', name);
    end
end

function model = cnnTrainWrapper(Xtr, ytr, Xva, yva, p)
    net = cnnInit(cnnParseConfig(p.config), [size(Xtr, 1) size(Xtr, 2) size(Xtr, 3)], p.numClasses);
    [model.net, model.history] = cnnTrain(net, Xtr, ytr, Xva, yva, p);
end
