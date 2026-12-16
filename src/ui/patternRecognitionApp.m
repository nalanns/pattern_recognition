function patternRecognitionApp()
    S.opts = defaultOptions();
    S.A = [];
    S.results = struct([]);
    S.folder = '';
    if exist(S.opts.dataFolder, 'dir')
        S.folder = S.opts.dataFolder;
    end

    fig = figure('Name', 'Project 4: Pattern Recognition System', 'NumberTitle', 'off', ...
                 'MenuBar', 'none', 'Units', 'normalized', 'Position', [0.1 0.1 0.8 0.8]);

    left = uipanel('Parent', fig, 'Units', 'normalized', 'Position', [0 0 0.28 1], 'Title', 'Controls');
    S.h.folderBtn = uicontrol(left, 'Style', 'pushbutton', 'String', 'Select dataset folder (Train)', ...
                              'Units', 'normalized', 'Position', [0.05 0.93 0.9 0.05], 'Callback', @onSelectFolder);
    folderLabel = 'No folder selected';
    if ~isempty(S.folder)
        folderLabel = S.folder;
    end
    S.h.folderTxt = uicontrol(left, 'Style', 'text', 'String', folderLabel, ...
                              'Units', 'normalized', 'Position', [0.05 0.87 0.9 0.05], 'HorizontalAlignment', 'left');
    S.h.analysisBtn = uicontrol(left, 'Style', 'pushbutton', 'String', 'Run data analysis (Tasks 1-5, 7, 8)', ...
                                'Units', 'normalized', 'Position', [0.05 0.81 0.9 0.05], 'Callback', @onAnalysis);

    uicontrol(left, 'Style', 'text', 'String', 'Recognition method', 'Units', 'normalized', ...
              'Position', [0.05 0.75 0.9 0.04], 'HorizontalAlignment', 'left');
    S.h.method = uicontrol(left, 'Style', 'popupmenu', 'String', {'KNN', 'Mahalanobis', 'SVM', 'NaiveBayes', 'CNN'}, ...
                           'Units', 'normalized', 'Position', [0.05 0.71 0.9 0.04]);

    labels = {'KNN: K', 'Mahalanobis reg.', 'SVM: lambda', 'CNN layers', 'CNN epochs'};
    values = {'1', '1e-3', '1e-3', S.opts.cnnConfig, num2str(S.opts.cnnEpochs)};
    for i = 1:numel(labels)
        y0 = 0.65 - (i - 1) * 0.06;
        uicontrol(left, 'Style', 'text', 'String', labels{i}, 'Units', 'normalized', ...
                  'Position', [0.05 y0 0.4 0.04], 'HorizontalAlignment', 'left');
        S.h.param(i) = uicontrol(left, 'Style', 'edit', 'String', values{i}, 'Units', 'normalized', ...
                                 'Position', [0.45 y0 0.5 0.04]);
    end
    S.h.tune = uicontrol(left, 'Style', 'checkbox', 'String', 'Tune parameters on validation set', 'Value', 1, ...
                         'Units', 'normalized', 'Position', [0.05 0.34 0.9 0.04]);
    S.h.runBtn = uicontrol(left, 'Style', 'pushbutton', 'String', 'Train and test (Task 6)', ...
                           'Units', 'normalized', 'Position', [0.05 0.28 0.9 0.05], 'Callback', @onRun);
    S.h.runAllBtn = uicontrol(left, 'Style', 'pushbutton', 'String', 'Train and test all methods', ...
                              'Units', 'normalized', 'Position', [0.05 0.22 0.9 0.05], 'Callback', @onRunAll);
    S.h.loadBtn = uicontrol(left, 'Style', 'pushbutton', 'String', 'Load results', ...
                            'Units', 'normalized', 'Position', [0.05 0.16 0.43 0.05], 'Callback', @onLoad);
    S.h.saveBtn = uicontrol(left, 'Style', 'pushbutton', 'String', 'Save results', ...
                            'Units', 'normalized', 'Position', [0.52 0.16 0.43 0.05], 'Callback', @onSave);
    S.h.status = uicontrol(left, 'Style', 'edit', 'Max', 2, 'Enable', 'inactive', 'String', {'Ready.'}, ...
                           'Units', 'normalized', 'Position', [0.05 0.02 0.9 0.13], 'HorizontalAlignment', 'left');

    uicontrol(fig, 'Style', 'text', 'String', 'Show:', 'Units', 'normalized', ...
              'Position', [0.30 0.94 0.05 0.03], 'HorizontalAlignment', 'left');
    S.plotNames = {'Task 1: entropy vs resolution', 'Task 2: dynamic range', ...
                   'Task 4: feature ranking (1NN score)', 'Task 4: feature ranking (MI)', ...
                   'Task 5: feature selection', 'Task 7: separability', ...
                   'Task 6: confusion matrix (last run)', 'Task 6: method comparison', ...
                   'CNN architecture', 'CNN training'};
    S.h.plotSel = uicontrol(fig, 'Style', 'popupmenu', 'String', S.plotNames, 'Units', 'normalized', ...
                            'Position', [0.35 0.94 0.4 0.03], 'Callback', @onPlot);
    S.h.plotPanel = uipanel('Parent', fig, 'Units', 'normalized', 'Position', [0.29 0.02 0.7 0.9], 'BorderType', 'none');
    S.lastRun = [];
    guidata(fig, S);
end

function setStatus(fig, lines)
    S = guidata(fig);
    set(S.h.status, 'String', lines);
    drawnow;
end

function onSelectFolder(src, ~)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    d = uigetdir(pwd, 'Select the GTSRB Train folder');
    if isequal(d, 0)
        return;
    end
    S.folder = d;
    set(S.h.folderTxt, 'String', d);
    guidata(fig, S);
end

function onAnalysis(src, ~)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    if isempty(S.folder)
        setStatus(fig, {'Select a dataset folder first.'});
        return;
    end
    setStatus(fig, {'Running data analysis...', 'Progress is printed in the Command Window.'});
    try
        S.A = runAnalysis(S.folder, S.opts);
        S.results = struct([]);
        guidata(fig, S);
        A = S.A;
        setStatus(fig, {sprintf('%d images, %d classes', numel(A.y), numel(A.classNames)), ...
                        sprintf('Resolution %dx%d, %d gray levels', A.ent.Rstar, A.ent.Rstar, A.dr.Bstar), ...
                        sprintf('Grid %dx%d, %d selected features', A.G, A.G, numel(A.selected)), ...
                        sprintf('Features: %s', mat2str(A.selected))});
        set(S.h.plotSel, 'Value', 1);
        showPlot(fig);
    catch err
        setStatus(fig, {'Error:', err.message});
    end
end

function onRun(src, ~)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    if isempty(S.A)
        setStatus(fig, {'Run the data analysis first.'});
        return;
    end
    names = get(S.h.method, 'String');
    name = names{get(S.h.method, 'Value')};
    [opts, params] = guiSettings(S, name);
    setStatus(fig, {sprintf('Training %s...', name)});
    try
        r = runMethod(S.A, name, opts, params);
        S = storeResult(S, r);
        guidata(fig, S);
        lines = {sprintf('%s', name), sprintf('Test accuracy: %.4f', r.testAcc), ...
                 sprintf('Validation accuracy: %.4f', r.valAcc), ...
                 sprintf('Training time: %.2f s', r.trainTime), sprintf('Prediction time: %.2f s', r.predictTime)};
        if strcmp(name, 'KNN')
            lines{end+1} = sprintf('K = %d, brute force %.2f s, agreement %.4f', r.params.K, r.extra.bruteTime, r.extra.agreement);
        end
        setStatus(fig, lines);
        if strcmp(name, 'CNN')
            set(S.h.plotSel, 'Value', find(strcmp(S.plotNames, 'CNN architecture')));
        else
            set(S.h.plotSel, 'Value', find(strcmp(S.plotNames, 'Task 6: confusion matrix (last run)')));
        end
        showPlot(fig);
    catch err
        setStatus(fig, {'Error:', err.message});
    end
end

function onRunAll(src, ~)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    if isempty(S.A)
        setStatus(fig, {'Run the data analysis first.'});
        return;
    end
    names = get(S.h.method, 'String');
    lines = {};
    try
        for i = 1:numel(names)
            setStatus(fig, [lines, {sprintf('Training %s...', names{i})}]);
            [opts, params] = guiSettings(S, names{i});
            r = runMethod(S.A, names{i}, opts, params);
            S = storeResult(S, r);
            guidata(fig, S);
            lines{end+1} = sprintf('%-12s test %.4f  train %.1f s', r.name, r.testAcc, r.trainTime);
        end
        setStatus(fig, [lines, {'Done. Use "Save results" to keep them.'}]);
        set(S.h.plotSel, 'Value', find(strcmp(S.plotNames, 'Task 6: method comparison')));
        showPlot(fig);
    catch err
        setStatus(fig, [lines, {'Error:', err.message}]);
    end
end

function onSave(src, ~)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    if isempty(S.A)
        setStatus(fig, {'Nothing to save yet.'});
        return;
    end
    if ~exist(S.opts.resultsDir, 'dir')
        mkdir(S.opts.resultsDir);
    end
    [f, d] = uiputfile(fullfile(S.opts.resultsDir, 'results.mat'), 'Save results');
    if isequal(f, 0)
        return;
    end
    A = S.A;
    rec = S.results;
    opts = S.opts;
    save(fullfile(d, f), 'A', 'rec', 'opts');
    setStatus(fig, {sprintf('Saved %s', fullfile(d, f))});
end

function onLoad(src, ~)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    [f, d] = uigetfile(fullfile(S.opts.resultsDir, '*.mat'), 'Load results');
    if isequal(f, 0)
        return;
    end
    L = load(fullfile(d, f));
    if ~isfield(L, 'A')
        setStatus(fig, {'This file does not contain analysis results (A).'});
        return;
    end
    S.A = L.A;
    S.results = struct([]);
    S.lastRun = [];
    if isfield(L, 'rec') && ~isempty(L.rec)
        S.results = L.rec;
        S.lastRun = L.rec(end);
    end
    S.folder = L.A.dataFolder;
    set(S.h.folderTxt, 'String', S.folder);
    guidata(fig, S);
    lines = {sprintf('Loaded %s', f), sprintf('%d images, %d classes, grid %dx%d, %d features', ...
             numel(S.A.y), numel(S.A.classNames), S.A.G, S.A.G, numel(S.A.selected))};
    for i = 1:numel(S.results)
        lines{end+1} = sprintf('%-12s test %.4f', S.results(i).name, S.results(i).testAcc);
    end
    setStatus(fig, lines);
    if isempty(S.results)
        set(S.h.plotSel, 'Value', 1);
    else
        set(S.h.plotSel, 'Value', find(strcmp(S.plotNames, 'Task 6: method comparison')));
    end
    showPlot(fig);
end

function [opts, params] = guiSettings(S, name)
    v = get(S.h.param, 'String');
    opts = S.opts;
    opts.cnnConfig = v{4};
    opts.cnnEpochs = str2double(v{5});
    opts.numClasses = numel(S.A.classNames);
    params = [];
    if ~get(S.h.tune, 'Value') || strcmp(name, 'CNN')
        switch name
            case 'KNN'
                params = struct('K', str2double(v{1}));
            case 'Mahalanobis'
                params = struct('reg', str2double(v{2}));
            case 'SVM'
                params = struct('lambda', str2double(v{3}));
            case 'NaiveBayes'
                params = struct();
            case 'CNN'
                params = struct('config', v{4}, 'epochs', str2double(v{5}));
        end
    end
end

function S = storeResult(S, r)
    S.lastRun = r;
    if isempty(S.results)
        S.results = r;
    else
        k = find(strcmp({S.results.name}, r.name));
        if isempty(k)
            S.results(end+1) = r;
        else
            S.results(k) = r;
        end
    end
end

function onPlot(src, ~)
    showPlot(ancestor(src, 'figure'));
end

function showPlot(fig)
    S = guidata(fig);
    delete(get(S.h.plotPanel, 'Children'));
    choice = S.plotNames{get(S.h.plotSel, 'Value')};
    A = S.A;
    if isempty(A)
        return;
    end
    g = A.grids(A.chosen);
    switch choice
        case 'Task 1: entropy vs resolution'
            plotEntropy(axes('Parent', S.h.plotPanel), A.ent);
        case 'Task 2: dynamic range'
            plotDynamicRange(axes('Parent', S.h.plotPanel), A.dr);
        case 'Task 4: feature ranking (1NN score)'
            plotFeatureRanking(subplot(1, 2, 1, 'Parent', S.h.plotPanel), subplot(1, 2, 2, 'Parent', S.h.plotPanel), g.rank.score, g.G, '1NN accuracy');
        case 'Task 4: feature ranking (MI)'
            plotFeatureRanking(subplot(1, 2, 1, 'Parent', S.h.plotPanel), subplot(1, 2, 2, 'Parent', S.h.plotPanel), g.rank.MI, g.G, 'MI (bits)');
        case 'Task 5: feature selection'
            plotSelection(axes('Parent', S.h.plotPanel), g.sel);
        case 'Task 7: separability'
            plotSeparability(axes('Parent', S.h.plotPanel), A.grids, A.sepLevels);
        case 'Task 6: confusion matrix (last run)'
            if ~isempty(S.lastRun)
                plotConfusion(axes('Parent', S.h.plotPanel), S.lastRun.confusion, S.lastRun.name, A.classNames);
            end
        case 'Task 6: method comparison'
            if ~isempty(S.results)
                plotRecognition(subplot(1, 2, 1, 'Parent', S.h.plotPanel), subplot(1, 2, 2, 'Parent', S.h.plotPanel), S.results);
            end
        case 'CNN architecture'
            if ~isempty(S.lastRun) && strcmp(S.lastRun.name, 'CNN')
                drawCNN(axes('Parent', S.h.plotPanel), S.lastRun.model.net);
            else
                v = get(S.h.param, 'String');
                try
                    net = cnnInit(cnnParseConfig(v{4}), [A.ent.Rstar A.ent.Rstar 1], numel(A.classNames));
                    drawCNN(axes('Parent', S.h.plotPanel), net);
                catch err
                    setStatus(fig, {'CNN configuration error:', err.message});
                end
            end
        case 'CNN training'
            k = [];
            if ~isempty(S.results)
                k = find(strcmp({S.results.name}, 'CNN'));
            end
            if ~isempty(k)
                plotCnnHistory(axes('Parent', S.h.plotPanel), S.results(k).model.history);
            end
    end
end
