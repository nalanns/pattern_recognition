function results = runIntegrationTest()
% Task 10: the complete pipeline on a small artificial dataset that is written to
% disk as image files: load, analysis, all methods, figures, report.
    folder = tempname();
    cleaner = onCleanup(@() removeFolder(folder));
    writeDataset(fullfile(folder, 'Train'));
    opts = defaultOptions();
    opts.resultsDir = fullfile(folder, 'results');
    opts.figuresDir = fullfile(opts.resultsDir, 'figures');
    opts.gridSizes = [4 5];
    opts.gradientGrids = 4;
    opts.searchStride = 1;
    opts.cnnEpochs = 3;
    mkdir(opts.resultsDir);
    results = struct('name', {}, 'pass', {});
    try
        A = runAnalysis(fullfile(folder, 'Train'), opts);
        results(end+1) = check('Integration: labels, images and features are aligned', ...
                               size(A.images, 3) == numel(A.y) && size(A.X, 1) == numel(A.y) && size(A.grad.X, 1) == numel(A.y));
        rec = runRecognition(A, opts);
        results(end+1) = check('Integration: every method runs on the same test set', ...
                               numel(rec) == 9 && all(arrayfun(@(r) numel(r.yhat) == numel(A.split.test), rec)));
        results(end+1) = check('Integration: the shapes are recognized', max([rec.testAcc]) > 0.9);
        figs = exportFigures(A, rec, opts);
        html = finalReport(A, rec, opts, results, figs);
        results(end+1) = check('Integration: figures and report are written', ...
                               numel(figs) > 25 && exist(html, 'file') == 2 && exist(fullfile(opts.figuresDir, figs(end).file), 'file') == 2);
    catch err
        fprintf('%s\n', err.message);
        results(end+1) = check('Integration: the pipeline runs without errors', false);
    end
end

function writeDataset(folder)
% Three classes (horizontal bar, vertical bar, cross), 8 tracks with 6 frames.
    rng(3);
    for c = 1:3
        d = fullfile(folder, num2str(c - 1));
        mkdir(d);
        for track = 0:7
            side = randi([30 44]);
            shade = 60 + 120 * rand();
            for frame = 0:5
                I = shade + 8 * randn(side);
                a = round(side * 0.42);
                b = round(side * 0.58);
                m = round(side * 0.25);
                if c ~= 2
                    I(a:b, m:end-m) = I(a:b, m:end-m) + 60;
                end
                if c ~= 1
                    I(m:end-m, a:b) = I(m:end-m, a:b) + 60;
                end
                imwrite(uint8(I), fullfile(d, sprintf('%05d_%05d_%05d.png', c - 1, track, frame)));
            end
        end
    end
end

function removeFolder(folder)
    if exist(folder, 'dir')
        rmdir(folder, 's');
    end
end

function r = check(name, ok)
    r.name = name;
    r.pass = logical(ok);
    verdict = 'FAIL';
    if ok
        verdict = 'PASS';
    end
    fprintf('%s  %s\n', verdict, name);
end
