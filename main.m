% Runs the whole project: tests, data analysis, recognition, figures and report.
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
    datasetPath(root, dataFolder);
end
if ~exist(opts.resultsDir, 'dir')
    mkdir(opts.resultsDir);
end

fprintf('Task 10: unit and integration tests\n');
testResults = [runTests(), runIntegrationTest()];

A = runAnalysis(dataFolder, opts);
rec = runRecognition(A, opts);
rec = officialTest(A, rec, opts);
save(fullfile(opts.resultsDir, 'results.mat'), 'A', 'rec', 'opts', 'testResults');

figureFiles = exportFigures(A, rec, opts);
reportFile = finalReport(A, rec, opts, testResults, figureFiles);
fprintf('\nDone. Open the report: %s\n', reportFile);
try
    web(reportFile, '-browser');
catch
end
