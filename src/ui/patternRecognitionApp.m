function fig = patternRecognitionApp()
% Task 9: graphical user interface for the data analysis and all methods.
    S.opts = defaultOptions();
    S.A = [];
    S.results = struct([]);
    S.k = 0;                        % result shown by the views of a single method
    S.testImage = 1;
    S.folder = '';
    if exist(S.opts.dataFolder, 'dir')
        S.folder = S.opts.dataFolder;
    end
    S.catalog = figureCatalog();
    S.menu = struct('text', {}, 'item', {}, 'g', {});

    fig = figure('Name', 'Project 4: Pattern Recognition System', 'NumberTitle', 'off', 'Color', 'w', ...
                 'MenuBar', 'none', 'Units', 'normalized', 'Position', [0.05 0.07 0.9 0.85]);
    try
        theme(fig, 'light');
    catch
    end

    left = uipanel('Parent', fig, 'Units', 'normalized', 'Position', [0 0 0.24 1], 'Title', 'Controls');
    S.h.folderBtn = button(left, 'Select dataset folder (Train)', [0.05 0.935 0.9 0.045], @onSelectFolder);
    folderLabel = 'No folder selected';
    if ~isempty(S.folder)
        folderLabel = S.folder;
    end
    S.h.folderTxt = caption(left, folderLabel, [0.05 0.885 0.9 0.045]);
    S.h.analysisBtn = button(left, '1. Run data analysis (Tasks 1-5, 7, 8)', [0.05 0.835 0.9 0.045], @onAnalysis);

    caption(left, 'Recognition method', [0.05 0.785 0.42 0.035]);
    S.h.method = uicontrol(left, 'Style', 'popupmenu', 'String', S.opts.methods, 'Units', 'normalized', ...
                           'Position', [0.45 0.785 0.5 0.04], 'Callback', @onMethod);
    caption(left, 'Features', [0.05 0.74 0.42 0.035]);
    S.h.features = uicontrol(left, 'Style', 'popupmenu', 'String', {'gradient + LDA', 'region means'}, 'Units', 'normalized', ...
                             'Position', [0.45 0.74 0.5 0.04]);

    labels = {'KNN: K', 'Mahalanobis: reg.', 'SVM: lambda', 'CNN layers', 'CNN epochs'};
    values = {'5', '1', '1e-3', suggestCnnConfig(32), num2str(S.opts.cnnEpochs)};
    for i = 1:numel(labels)
        y0 = 0.69 - (i - 1) * 0.047;
        caption(left, labels{i}, [0.05 y0 0.4 0.035]);
        S.h.param(i) = uicontrol(left, 'Style', 'edit', 'String', values{i}, 'Units', 'normalized', 'Position', [0.45 y0 0.5 0.04]);
    end
    S.h.tune = uicontrol(left, 'Style', 'checkbox', 'String', 'Tune parameters on validation set', 'Value', 1, ...
                         'Units', 'normalized', 'Position', [0.05 0.455 0.9 0.035]);
    S.h.runBtn = button(left, '2. Train and test this method', [0.05 0.405 0.9 0.045], @onRun);
    S.h.runAllBtn = button(left, '2. Train and test all methods', [0.05 0.355 0.9 0.045], @onRunAll);
    S.h.imageBtn = button(left, 'Random test image', [0.05 0.305 0.9 0.045], @onRandomImage);
    S.h.loadBtn = button(left, 'Load results', [0.05 0.255 0.43 0.045], @onLoad);
    S.h.saveBtn = button(left, 'Save results', [0.52 0.255 0.43 0.045], @onSave);
    S.h.status = uicontrol(left, 'Style', 'edit', 'Max', 2, 'Enable', 'inactive', 'String', {'Ready.', 'Start with 1, or load results.'}, ...
                           'Units', 'normalized', 'Position', [0.05 0.015 0.9 0.23], 'HorizontalAlignment', 'left', 'BackgroundColor', 'w');

    uicontrol(fig, 'Style', 'text', 'String', 'Show:', 'Units', 'normalized', 'Position', [0.25 0.945 0.04 0.03], ...
              'HorizontalAlignment', 'left', 'BackgroundColor', 'w');
    S.h.plotSel = uicontrol(fig, 'Style', 'popupmenu', 'String', {'(nothing to show yet)'}, 'Units', 'normalized', ...
                            'Position', [0.29 0.945 0.45 0.035], 'Callback', @onPlot);
    S.h.prevBtn = uicontrol(fig, 'Style', 'pushbutton', 'String', '< previous', 'Units', 'normalized', ...
                            'Position', [0.75 0.945 0.07 0.035], 'Callback', @(src, ev) step(src, -1));
    S.h.nextBtn = uicontrol(fig, 'Style', 'pushbutton', 'String', 'next >', 'Units', 'normalized', ...
                            'Position', [0.825 0.945 0.07 0.035], 'Callback', @(src, ev) step(src, 1));
    S.h.plotPanel = uipanel('Parent', fig, 'Units', 'normalized', 'Position', [0.24 0.05 0.76 0.89], 'BorderType', 'none', 'BackgroundColor', 'w');
    S.h.caption = uicontrol(fig, 'Style', 'text', 'String', '', 'Units', 'normalized', 'Position', [0.25 0.005 0.74 0.045], ...
                            'HorizontalAlignment', 'left', 'BackgroundColor', 'w');
    guidata(fig, S);
end

function h = button(parent, str, pos, callback)
    h = uicontrol(parent, 'Style', 'pushbutton', 'String', str, 'Units', 'normalized', 'Position', pos, 'Callback', callback);
end

function h = caption(parent, str, pos)
    h = uicontrol(parent, 'Style', 'text', 'String', str, 'Units', 'normalized', 'Position', pos, 'HorizontalAlignment', 'left');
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
    datasetPath(S.opts.root, d);
    set(S.h.folderTxt, 'String', d);
    guidata(fig, S);
    classes = dir(d);
    classes = classes([classes.isdir] & ~ismember({classes.name}, {'.', '..'}));
    if isempty(classes)
        setStatus(fig, {'This folder has no class folders.', 'Choose the folder that contains 0, 1, ..., 42.'});
    else
        setStatus(fig, {sprintf('%d class folders found.', numel(classes)), 'Now run the data analysis.'});
    end
end

function onAnalysis(src, ~)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    if isempty(S.folder)
        setStatus(fig, {'Select a dataset folder first.'});
        return;
    end
    setStatus(fig, {'Running the data analysis...', 'This takes a few minutes.', 'Progress is printed in the Command Window.'});
    try
        if ~exist(S.opts.resultsDir, 'dir')
            mkdir(S.opts.resultsDir);
        end
        S.A = runAnalysis(S.folder, S.opts);
        S.results = struct([]);
        S.k = 0;
        set(S.h.param(4), 'String', suggestCnnConfig(S.A.ent.Rstar));
        guidata(fig, S);
        setStatus(fig, analysisLines(S.A));
        refreshMenu(fig, 'entropy');
    catch err
        setStatus(fig, {'Error:', err.message});
    end
end

function lines = analysisLines(A)
    lines = {sprintf('%d images, %d classes', numel(A.y), numel(A.classNames)), ...
             sprintf('Resolution %dx%d, %d gray levels', A.ent.Rstar, A.ent.Rstar, A.dr.Bstar), ...
             sprintf('Region means: %dx%d grid, %d features', A.G, A.G, numel(A.selected)), ...
             sprintf('Gradient + LDA: %dx%d grid, %d features', A.grad.G, A.grad.G, size(A.grad.X, 2)), ...
             sprintf('Suggested CNN: %s', suggestCnnConfig(A.ent.Rstar))};
end

function onMethod(src, ~)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    name = selectedMethod(S);
    if strcmp(name, 'CNN')
        set(S.h.features, 'Enable', 'off');
        if ~isempty(S.A)
            setStatus(fig, {'The CNN works on the images, not on features.', ...
                            sprintf('The data analysis chose %dx%d images.', S.A.ent.Rstar, S.A.ent.Rstar), ...
                            sprintf('Suggested layers: %s', suggestCnnConfig(S.A.ent.Rstar)), ...
                            'Format: conv <filters> <size>, pool <size>, fc <neurons>'});
            refreshMenu(fig, 'cnn_architecture');
        end
    else
        set(S.h.features, 'Enable', 'on');
    end
end

function name = selectedMethod(S)
    names = get(S.h.method, 'String');
    name = names{get(S.h.method, 'Value')};
end

function key = selectedFeatures(S)
    sets = {'gradientLDA', 'regionMeans'};
    key = sets{get(S.h.features, 'Value')};
end

function onRun(src, ~)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    if isempty(S.A)
        setStatus(fig, {'Run the data analysis first (button 1),', 'or load results.'});
        return;
    end
    name = selectedMethod(S);
    try
        [opts, params] = guiSettings(S, name);
        setStatus(fig, {sprintf('Training %s...', name)});
        r = runMethod(S.A, name, opts, params, selectedFeatures(S));
        S = storeResult(S, r);
        guidata(fig, S);
        lines = {sprintf('%s, %s', prettyName(name), prettyName(r.features)), sprintf('Test accuracy: %.2f %%', 100 * r.testAcc), ...
                 sprintf('Validation accuracy: %.2f %%', 100 * r.valAcc), ...
                 sprintf('Training time: %.2f s', r.trainTime), sprintf('Prediction time: %.2f s', r.predictTime)};
        if strcmp(name, 'KNN')
            lines{end+1} = sprintf('K = %d, ordered search %.1fx faster than brute force', r.params.K, r.extra.speedup);
        end
        setStatus(fig, lines);
        refreshMenu(fig, 'confusion');
    catch err
        setStatus(fig, {'Error:', err.message});
    end
end

function onRunAll(src, ~)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    if isempty(S.A)
        setStatus(fig, {'Run the data analysis first (button 1),', 'or load results.'});
        return;
    end
    lines = {};
    try
        for i = 1:numel(S.opts.methods)
            name = S.opts.methods{i};
            [opts, params] = guiSettings(S, name);
            sets = S.opts.featureSets;
            if strcmp(name, 'CNN')
                sets = {'images'};
            end
            for f = 1:numel(sets)
                setStatus(fig, [lines, {sprintf('Training %s...', name)}]);
                r = runMethod(S.A, name, opts, params, sets{f});
                S = storeResult(S, r);
                guidata(fig, S);
                lines{end+1} = sprintf('%.1f %%  %s, %s', 100 * r.testAcc, prettyName(r.name), prettyName(r.features));
            end
        end
        setStatus(fig, [lines, {'Done. "Save results" keeps them.'}]);
        refreshMenu(fig, 'accuracy');
    catch err
        setStatus(fig, [lines, {'Error:', err.message}]);
    end
end

function onRandomImage(src, ~)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    if isempty(S.results)
        setStatus(fig, {'Train at least one method first,', 'or load results.'});
        return;
    end
    S.testImage = randi(numel(S.A.split.test));
    guidata(fig, S);
    refreshMenu(fig, 'one_image');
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
    setStatus(fig, {sprintf('Saved %s', fullfile(d, f)), sprintf('%d trained methods included.', numel(rec))});
end

function onLoad(src, ~)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    [f, d] = uigetfile(fullfile(S.opts.resultsDir, '*.mat'), 'Load results');
    if isequal(f, 0)
        return;
    end
    loadResults(fig, fullfile(d, f));
end

function loadResults(fig, file)
    S = guidata(fig);
    L = load(file);
    if ~isfield(L, 'A') || ~isfield(L.A, 'version') || L.A.version ~= 2
        setStatus(fig, {'This file was not made by this version of the project.', 'Run main or the data analysis once to create new results.'});
        return;
    end
    S.A = L.A;
    S.results = struct([]);
    S.k = 0;
    if isfield(L, 'rec') && ~isempty(L.rec)
        S.results = L.rec;
        S.k = numel(L.rec);
    end
    S.folder = L.A.dataFolder;
    set(S.h.folderTxt, 'String', S.folder);
    set(S.h.param(4), 'String', suggestCnnConfig(S.A.ent.Rstar));
    guidata(fig, S);
    if isempty(S.results)
        setStatus(fig, [analysisLines(S.A), {'No trained methods in this file.', 'Next: "Train and test all methods".'}]);
        refreshMenu(fig, 'entropy');
    else
        lines = arrayfun(@(r) sprintf('%.1f %%  %s, %s', 100 * r.testAcc, prettyName(r.name), prettyName(r.features)), S.results, 'UniformOutput', false);
        setStatus(fig, [{'Loaded.'}, lines(:)']);
        refreshMenu(fig, 'accuracy');
    end
end

function [opts, params] = guiSettings(S, name)
% Reads and checks the values typed by the user.
    v = get(S.h.param, 'String');
    opts = S.opts;
    opts.cnnConfig = v{4};
    opts.cnnEpochs = number(v{5}, 'CNN epochs', 1, true);
    params = [];
    if strcmp(name, 'CNN')
        % building the network once finds layers that do not fit the images
        cnnInit(cnnParseConfig(v{4}), [S.A.ent.Rstar S.A.ent.Rstar 1], numel(S.A.classNames));
        params = struct('config', v{4}, 'epochs', opts.cnnEpochs);
    elseif ~get(S.h.tune, 'Value')
        switch name
            case 'KNN'
                params = struct('K', number(v{1}, 'K', 1, true));
            case 'Mahalanobis'
                params = struct('reg', number(v{2}, 'Mahalanobis reg.', 0, false));
            case 'SVM'
                params = struct('lambda', number(v{3}, 'SVM lambda', 0, false));
        end
    end
end

function x = number(str, what, low, whole)
    x = str2double(str);
    if isnan(x) || x < low || (whole && x ~= round(x))
        kind = 'a number';
        if whole
            kind = 'a whole number';
        end
        error('%s must be %s of at least %g', what, kind, low);
    end
end

function S = storeResult(S, r)
    if isempty(S.results)
        S.results = r;
        S.k = 1;
        return;
    end
    k = find(strcmp({S.results.name}, r.name) & strcmp({S.results.features}, r.features));
    if isempty(k)
        k = numel(S.results) + 1;
    end
    S.results(k) = r;
    S.k = k;
end

function refreshMenu(fig, wanted)
% Lists everything that can be shown now and jumps to the wanted figure.
    S = guidata(fig);
    menu = struct('text', {}, 'item', {}, 'g', {});
    go = 1;
    for i = 1:numel(S.catalog)
        f = S.catalog(i);
        ready = strcmp(f.needs, 'analysis') || (strcmp(f.needs, 'results') && ~isempty(S.results)) ...
                || (strcmp(f.needs, 'cnn') && (strcmp(f.id, 'cnn_architecture') || hasMethod(S, 'CNN')));
        if any(strcmp(f.loop, {'KNN', 'SVM'}))
            ready = hasMethod(S, f.loop);
        end
        if strcmp(f.needs, 'official')
            ready = ~isempty(S.results) && any(~isnan([S.results.officialAcc]));
        end
        if ~ready
            continue;
        end
        if strcmp(f.id, wanted)
            go = numel(menu) + 1;
        end
        if strcmp(f.loop, 'grid')
            for g = 1:numel(S.A.grids)
                menu(end+1) = struct('text', sprintf('%s (%dx%d)', f.title, S.A.grids(g).G, S.A.grids(g).G), 'item', i, 'g', g);
            end
        else
            menu(end+1) = struct('text', f.title, 'item', i, 'g', S.A.chosen);
        end
    end
    if ~isempty(S.results)
        menu(end+1) = struct('text', 'Task 9: one test image, all trained methods', 'item', 0, 'g', 0);
        if strcmp(wanted, 'one_image')
            go = numel(menu);
        end
    end
    S.menu = menu;
    guidata(fig, S);
    set(S.h.plotSel, 'Value', 1, 'String', {menu.text});
    set(S.h.plotSel, 'Value', go);
    showPlot(fig);
end

function yes = hasMethod(S, name)
    yes = ~isempty(S.results) && any(strcmp({S.results.name}, name));
end

function onPlot(src, ~)
    showPlot(ancestor(src, 'figure'));
end

function step(src, by)
    fig = ancestor(src, 'figure');
    S = guidata(fig);
    n = numel(S.menu);
    if n == 0
        return;
    end
    set(S.h.plotSel, 'Value', mod(get(S.h.plotSel, 'Value') - 1 + by, n) + 1);
    showPlot(fig);
end

function showPlot(fig)
    S = guidata(fig);
    if isempty(S.A) || isempty(S.menu)
        return;
    end
    delete(get(S.h.plotPanel, 'Children'));
    m = S.menu(get(S.h.plotSel, 'Value'));
    try
        if m.item == 0
            figOneImage(S.h.plotPanel, S.A, S.results, S.testImage);
            set(S.h.caption, 'String', 'Press "Random test image" for another one.');
            return;
        end
        f = S.catalog(m.item);
        k = S.k;
        if any(strcmp(f.loop, {'KNN', 'SVM'}))
            k = find(strcmp({S.results.name}, f.loop), 1);
        end
        ctx = struct('A', S.A, 'rec', S.results, 'opts', S.opts, 'g', m.g, 'k', k);
        if strcmp(f.id, 'cnn_architecture') && ~hasMethod(S, 'CNN')
            v = get(S.h.param, 'String');
            net = cnnInit(cnnParseConfig(v{4}), [S.A.ent.Rstar S.A.ent.Rstar 1], numel(S.A.classNames));
            headline(S.h.plotPanel, 'CNN: the configured network', 'Not trained yet.');
            drawCNN(axes('Parent', S.h.plotPanel, 'Position', [0.02 0.05 0.96 0.82]), net);
        else
            f.draw(S.h.plotPanel, ctx);
        end
        set(S.h.caption, 'String', f.en);
    catch err
        setStatus(fig, {'This figure could not be drawn:', err.message});
    end
end
