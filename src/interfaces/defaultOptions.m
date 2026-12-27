function opts = defaultOptions()
% All settings of the project in one place.
    root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
    opts.root = root;
    opts.resultsDir = fullfile(root, 'results');
    opts.figuresDir = fullfile(opts.resultsDir, 'figures');
    opts.dataFolder = datasetPath(root);
    opts.useCache = true;

    % Split by track: all frames of one physical sign go to one subset
    opts.splitRatios = [0.70 0.15 0.15];
    opts.seed = 1;

    % Preprocessing: GTSRB images have a margin around the sign
    opts.cropBorder = true;

    % Task 1: plateau = first resolution whose next doubling adds less than this (bits)
    opts.plateauTolerance = 0.1;

    % Task 2: candidate histogram bin counts
    opts.binCounts = 2 .^ (8:-1:1);

    % Tasks 4, 5, 8: region grids and the required validation accuracy.
    % 8x8 is the last grid: 32x32 images divide evenly into it, and finer grids
    % need many more features for a small gain.
    opts.gridSizes = [4 5 6 8];
    opts.requiredAccuracy = 0.98;
    opts.searchStride = 3;          % quick searches use every 3rd image

    % Task 6
    opts.methods = {'KNN', 'Mahalanobis', 'SVM', 'NaiveBayes', 'CNN'};
    opts.cnnConfig = '';            % empty = suggestion from the data analysis (suggestCnnConfig)
    opts.cnnEpochs = 10;
    opts.cnnShift = 2;              % random shift in pixels during training (0 = off)
    opts.cnnDecay = 0.8;            % learning rate factor per epoch
    opts.numClasses = 0;

    opts.saveProcessedImages = true;
end
