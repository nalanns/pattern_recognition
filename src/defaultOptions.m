function opts = defaultOptions()
    root = fileparts(fileparts(mfilename('fullpath')));
    opts.resultsDir = fullfile(root, 'results');
    opts.dataFolder = fullfile(root, 'data', 'Train');
    opts.useCache = true;
    opts.splitRatios = [0.70 0.15 0.15];
    opts.seed = 1;
    opts.gridSizes = [4 5 6];
    opts.requiredAccuracy = [];
    opts.methods = {'KNN', 'Mahalanobis', 'SVM', 'NaiveBayes', 'CNN'};
    opts.cnnConfig = 'conv 8 3, pool 2, fc 64';
    opts.cnnEpochs = 10;
    opts.numClasses = 0;
end
