function out = exportFigures(A, rec, opts)
% Draws every figure of the catalog off screen and saves it as PNG.
% out lists the files with their task, title and captions for the report.
    if ~exist(opts.figuresDir, 'dir')
        mkdir(opts.figuresDir);
    end
    list = figureCatalog();
    out = struct('file', {}, 'task', {}, 'title', {}, 'en', {}, 'tr', {});
    hasCnn = ~isempty(rec) && any(strcmp({rec.name}, 'CNN'));
    fprintf('Drawing figures\n');
    for i = 1:numel(list)
        f = list(i);
        if (strcmp(f.needs, 'results') && isempty(rec)) || (strcmp(f.needs, 'cnn') && ~hasCnn) ...
                || (strcmp(f.needs, 'official') && (isempty(rec) || all(isnan([rec.officialAcc]))))
            continue;
        end
        ctx = struct('A', A, 'rec', rec, 'opts', opts, 'g', A.chosen, 'k', 1);
        switch f.loop
            case ''
                out(end+1) = saveOne(f, ctx, f.id, f.title, opts);
            case 'grid'
                for g = 1:numel(A.grids)
                    ctx.g = g;
                    G = A.grids(g).G;
                    out(end+1) = saveOne(f, ctx, sprintf('%s_%dx%d', f.id, G, G), sprintf('%s, %dx%d grid', f.title, G, G), opts);
                end
            otherwise
                for k = bestPerMethod(rec)
                    if strcmp(f.loop, 'method') || strcmp(f.loop, rec(k).name)
                        ctx.k = k;
                        t = f.title;
                        if strcmp(f.loop, 'method')
                            t = sprintf('%s, %s', f.title, prettyName(rec(k).name));
                        end
                        out(end+1) = saveOne(f, ctx, sprintf('%s_%s', f.id, rec(k).name), t, opts);
                    end
                end
        end
    end
    fprintf('  %d figures saved in %s\n', numel(out), opts.figuresDir);
end

function o = saveOne(f, ctx, id, titleText, opts)
    fig = figure('Visible', 'off', 'Color', 'w', 'Units', 'pixels', 'Position', [50 50 1400 800], ...
                 'PaperPositionMode', 'auto', 'InvertHardcopy', 'off');
    if exist('theme', 'file') || exist('theme', 'builtin')
        try
            theme(fig, 'light');
        catch
        end
    end
    file = sprintf('task%02d_%s.png', f.task, id);
    try
        f.draw(fig, ctx);
        print(fig, fullfile(opts.figuresDir, file), '-dpng', '-r110');
    catch err
        close(fig);
        error('Figure %s: %s', id, err.message);
    end
    close(fig);
    o = struct('file', file, 'task', f.task, 'title', titleText, 'en', f.en, 'tr', f.tr);
end
