function finalReport(A, rec, opts, testResults)
    d = opts.resultsDir;
    fid = fopen(fullfile(d, 'methods.csv'), 'w');
    fprintf(fid, 'method,parameters,validation_accuracy,test_accuracy,train_time_s,predict_time_s\n');
    for i = 1:numel(rec)
        fprintf(fid, '%s,"%s",%.4f,%.4f,%.3f,%.3f\n', rec(i).name, paramString(rec(i).params), ...
                rec(i).valAcc, rec(i).testAcc, rec(i).trainTime, rec(i).predictTime);
    end
    fclose(fid);

    g = A.grids(A.chosen);
    origBits = A.ent.origMeanPixels * 8;
    imgBits = A.ent.Rstar ^ 2 * log2(A.dr.Bstar);
    featBits = numel(A.selected) * 8;

    fid = fopen(fullfile(d, 'report.txt'), 'w');
    fprintf(fid, 'Project 4: Data Analysis and Pattern Recognition System - final report\n');
    fprintf(fid, 'Generated: %s\n\n', datestr(now));
    fprintf(fid, 'DATA\n');
    fprintf(fid, '  Folder: %s\n', A.dataFolder);
    fprintf(fid, '  Images: %d, classes: %d\n', numel(A.y), numel(A.classNames));
    fprintf(fid, '  Split by track (seed %d): %d train, %d validation, %d test\n\n', opts.seed, ...
            numel(A.split.train), numel(A.split.val), numel(A.split.test));
    fprintf(fid, 'SELECTED SETTINGS\n');
    fprintf(fid, '  Task 1 resolution: %dx%d (first resolution whose next doubling adds less than half the gain of the previous doubling)\n', A.ent.Rstar, A.ent.Rstar);
    fprintf(fid, '  Task 2 bin size: %d (%d gray levels, smallest size with all bins filled)\n', A.dr.wStar, A.dr.Bstar);
    fprintf(fid, '  Each image is standardized (zero mean, unit variance) before feature extraction and CNN training\n');
    fprintf(fid, '  Task 8 grid: %dx%d\n', A.G, A.G);
    fprintf(fid, '  Task 5 features: %d of %d, %s: %s\n', numel(A.selected), A.G ^ 2, g.sel.chosenMethod, mat2str(A.selected));
    fprintf(fid, '  1NN validation accuracy: all features %.4f, best top-k %.4f (k=%d), selected %.4f (allowed drop %.4f from best)\n\n', ...
            g.sel.refAcc, g.sel.bestAcc, g.sel.bestK, g.sel.chosenAcc, g.sel.allowedDrop);
    fprintf(fid, 'DATA SIZE PER IMAGE\n');
    fprintf(fid, '  Original grayscale: %.0f bits\n', origBits);
    fprintf(fid, '  Resized and quantized image: %.0f bits (%.1fx smaller)\n', imgBits, origBits / imgBits);
    fprintf(fid, '  Selected feature vector: %d bits (%.1fx smaller)\n\n', featBits, origBits / featBits);
    fprintf(fid, 'TASK 7 SEPARABILITY (selected features)\n');
    for i = 1:numel(g.sep)
        fprintf(fid, '  Q=%d: %.4f of %d distinct groups are single-class (%.4f of images)\n', ...
                g.sep(i).Q, g.sep(i).ratioGroups, g.sep(i).nGroups, g.sep(i).ratioImages);
    end
    fprintf(fid, '\nTASK 6 RECOGNITION (test set)\n');
    for i = 1:numel(rec)
        fprintf(fid, '  %-12s acc %.4f  train %.2f s  predict %.2f s  params %s\n', rec(i).name, ...
                rec(i).testAcc, rec(i).trainTime, rec(i).predictTime, paramString(rec(i).params));
        if isfield(rec(i).extra, 'bruteTime')
            fprintf(fid, '               brute-force KNN %.2f s, accelerated %.1fx faster, agreement %.4f\n', ...
                    rec(i).extra.bruteTime, rec(i).extra.speedup, rec(i).extra.agreement);
        end
    end
    if nargin >= 4 && ~isempty(testResults)
        fprintf(fid, '\nTASK 10 UNIT TESTS\n');
        for i = 1:numel(testResults)
            fprintf(fid, '  %-4s %s\n', ternary(testResults(i).pass, 'PASS', 'FAIL'), testResults(i).name);
        end
    end
    fprintf(fid, '\nLIMITATIONS\n');
    fprintf(fid, '  - Feature ranking and selection use the validation set; the test set is used only for the final numbers.\n');
    fprintf(fid, '  - Classical methods use the selected region-mean features; the CNN uses the resized, quantized images.\n');
    fprintf(fid, '  - The CNN configuration and number of epochs are not tuned.\n');
    fprintf(fid, '  - Task 2 requires every bin to be filled over all images together, not in every image.\n');
    fclose(fid);
end

function s = paramString(p)
    f = fieldnames(p);
    parts = {};
    for i = 1:numel(f)
        if any(strcmp(f{i}, {'numClasses'}))
            continue;
        end
        v = p.(f{i});
        if ischar(v)
            parts{end+1} = sprintf('%s=%s', f{i}, v);
        else
            parts{end+1} = sprintf('%s=%g', f{i}, v);
        end
    end
    s = strjoin(parts, '; ');
end

function out = ternary(c, a, b)
    if c
        out = a;
    else
        out = b;
    end
end
