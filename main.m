root = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(root, 'src')));
addpath(fullfile(root, 'tests'));
opts = defaultOptions();
dataFolder = opts.dataFolder;
if ~exist(dataFolder, 'dir')
    dataFolder = uigetdir(root, 'Select the GTSRB Train folder (class folders 0 ... 42)');
    if isequal(dataFolder, 0)
        error('No dataset folder selected');
    end
end
if ~exist(opts.resultsDir, 'dir')
    mkdir(opts.resultsDir);
end

fprintf('Task 10: unit tests\n');
testResults = runTests();

A = runAnalysis(dataFolder, opts);
opts.numClasses = numel(A.classNames);
rec = runRecognition(A, opts);

g = A.grids(A.chosen);
figs = {};
figs{end+1} = {figure, 'task1_entropy'};
plotEntropy(axes('Parent', figs{end}{1}), A.ent);
figs{end+1} = {figure, 'task2_dynamic_range'};
plotDynamicRange(axes('Parent', figs{end}{1}), A.dr);
for i = 1:numel(A.grids)
    gi = A.grids(i);
    figs{end+1} = {figure, sprintf('task4_ranking_%dx%d', gi.G, gi.G)};
    plotFeatureRanking(subplot(2, 2, 1), subplot(2, 2, 2), gi.rank.score, gi.G, '1NN accuracy');
    plotFeatureRanking(subplot(2, 2, 3), subplot(2, 2, 4), gi.rank.MI, gi.G, 'MI (bits)');
    figs{end+1} = {figure, sprintf('task5_selection_%dx%d', gi.G, gi.G)};
    plotSelection(axes('Parent', figs{end}{1}), gi.sel);
end
figs{end+1} = {figure, 'task7_separability'};
plotSeparability(axes('Parent', figs{end}{1}), A.grids, A.sepLevels);
figs{end+1} = {figure, 'task6_comparison'};
plotRecognition(subplot(1, 2, 1), subplot(1, 2, 2), rec);
for i = 1:numel(rec)
    figs{end+1} = {figure, sprintf('task6_confusion_%s', rec(i).name)};
    plotConfusion(axes('Parent', figs{end}{1}), rec(i).confusion, rec(i).name, A.classNames);
end
k = find(strcmp({rec.name}, 'CNN'));
if ~isempty(k)
    figs{end+1} = {figure, 'cnn_architecture'};
    drawCNN(axes('Parent', figs{end}{1}), rec(k).model.net);
    figs{end+1} = {figure, 'cnn_training'};
    plotCnnHistory(axes('Parent', figs{end}{1}), rec(k).model.history);
end
for i = 1:numel(figs)
    print(figs{i}{1}, fullfile(opts.resultsDir, [figs{i}{2} '.png']), '-dpng', '-r150');
end

finalReport(A, rec, opts, testResults);
save(fullfile(opts.resultsDir, 'results.mat'), 'A', 'rec', 'opts', 'testResults');
fprintf('Results, figures and report saved in %s\n', opts.resultsDir);
