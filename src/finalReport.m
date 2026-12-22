function htmlFile = finalReport(A, rec, opts, testResults, figureFiles)
% Task 10: writes methods.csv, report.txt and report.html to the results folder.
    d = opts.resultsDir;
    if ~exist(d, 'dir')
        mkdir(d);
    end
    if nargin < 4
        testResults = [];
    end
    if nargin < 5
        figureFiles = [];
    end
    writeCsv(fullfile(d, 'methods.csv'), rec);
    writeText(fullfile(d, 'report.txt'), A, rec, opts, testResults);
    htmlFile = fullfile(d, 'report.html');
    writeHtml(htmlFile, A, rec, testResults, figureFiles);
end

function writeCsv(file, rec)
    fid = fopen(file, 'w');
    fprintf(fid, 'method,features,parameters,validation_accuracy,test_accuracy,official_test_accuracy,train_time_s,predict_time_s\n');
    for i = 1:numel(rec)
        fprintf(fid, '%s,%s,"%s",%.4f,%.4f,%.4f,%.3f,%.3f\n', rec(i).name, rec(i).features, paramString(rec(i).params), ...
                rec(i).valAcc, rec(i).testAcc, rec(i).officialAcc, rec(i).trainTime, rec(i).predictTime);
    end
    fclose(fid);
end

function writeText(file, A, rec, opts, testResults)
    g = A.grids(A.chosen);
    origBits = A.ent.origMeanPixels * 8;
    imgBits = A.ent.Rstar ^ 2 * log2(A.dr.Bstar);
    fid = fopen(file, 'w');
    fprintf(fid, 'Project 4: Data Analysis and Pattern Recognition System - final report\n');
    fprintf(fid, 'Generated: %s\n\n', datestr(now));
    fprintf(fid, 'DATA\n');
    fprintf(fid, '  Folder: %s\n', A.dataFolder);
    fprintf(fid, '  Images: %d, classes: %d, tracks (physical signs): %d\n', numel(A.y), numel(A.classNames), A.nTracks);
    fprintf(fid, '  Split by track (seed %d): %d train, %d validation, %d test\n', opts.seed, ...
            numel(A.split.train), numel(A.split.val), numel(A.split.test));
    if opts.cropBorder
        fprintf(fid, '  The margin around the sign is removed: max(5, size/12) pixels on each side\n');
    end
    fprintf(fid, '\nTASK 1 RESOLUTION\n');
    for i = 1:numel(A.ent.resList)
        fprintf(fid, '  %3dx%-3d  mean entropy %.3f bits, %3.0f %% of the images have that many pixels\n', ...
                A.ent.resList(i), A.ent.resList(i), A.ent.meanEnt(i), 100 * A.ent.realShare(i));
    end
    fprintf(fid, '  Selected: %dx%d, the first resolution whose next doubling adds less than %.2f bits\n', A.ent.Rstar, A.ent.Rstar, A.ent.tolerance);
    fprintf(fid, '  1NN check on the validation set:');
    for i = 1:numel(A.ent.checkRes)
        fprintf(fid, ' %dx%d %.4f', A.ent.checkRes(i), A.ent.checkRes(i), A.ent.checkAcc(i));
    end
    fprintf(fid, '\n\nTASK 2 DYNAMIC RANGE\n');
    fprintf(fid, '  An average image uses %.0f of the 256 gray values. Its 1st to 99th percentile is spread over the full range.\n', mean(A.dr.range));
    for i = 1:numel(A.dr.binCounts)
        fprintf(fid, '  %3d bins  %5.1f occupied, entropy %.3f bits, 1NN %.4f\n', ...
                A.dr.binCounts(i), A.dr.occupied(i), A.dr.meanEnt(i), A.dr.acc(i));
    end
    fprintf(fid, '  Selected: %d levels, the smallest count within one standard error of the difference to 256 levels (%.4f)\n', A.dr.Bstar, A.dr.allowedDrop(A.dr.chosen));
    fprintf(fid, '  Mapping: level = floor(stretched value / %d). Afterwards every image gets zero mean and unit variance.\n', A.dr.wStar);
    fprintf(fid, '\nTASKS 3, 4, 5, 8 REGION MEANS (1NN on the validation set, required %.2f)\n', opts.requiredAccuracy);
    for i = 1:numel(A.grids)
        q = A.grids(i).sel;
        fprintf(fid, '  %dx%d: all %d features %.4f, best subset %.4f, chosen %d features %.4f (%s)\n', ...
                A.grids(i).G, A.grids(i).G, A.grids(i).G ^ 2, q.refAcc, q.bestAcc, numel(q.chosen), q.chosenAcc, q.chosenMethod);
    end
    fprintf(fid, '  Selected: %dx%d, features %s\n', A.G, A.G, mat2str(A.selected));
    fprintf(fid, '\nTASK 8 REFINEMENT: region means of %d edge-direction maps + LDA\n', A.grad.nBins);
    for i = 1:numel(A.grad.grids)
        if ~isnan(A.grad.acc(i))
            fprintf(fid, '  %dx%d: %d region means -> %d LDA features, 1NN %.4f\n', A.grad.grids(i), A.grad.grids(i), ...
                    A.grad.rawCount(i), size(A.grad.X, 2), A.grad.acc(i));
        end
    end
    fprintf(fid, '  Selected: %dx%d. LDA is fitted on the training images only.\n', A.grad.G, A.grad.G);
    fprintf(fid, '\nTASK 7 SEPARABILITY\n');
    fprintf(fid, '  Rule: vectors are equal when every feature falls into the same of Q equal bins.\n');
    fprintf(fid, '  %4s  %-36s %-36s\n', 'Q', 'selected region means', 'gradient + LDA');
    for i = 1:numel(g.sep)
        a = g.sep(i);
        b = A.grad.sep(i);
        fprintf(fid, '  %4d  %.4f (one-image groups %.4f)       %.4f (one-image groups %.4f)\n', ...
                a.Q, a.ratioGroups, a.singleShare, b.ratioGroups, b.singleShare);
    end
    fprintf(fid, '\nTASK 6 RECOGNITION (test set)\n');
    for i = 1:numel(rec)
        fprintf(fid, '  %-12s %-12s acc %.4f  train %.2f s  predict %.2f s  %s\n', rec(i).name, rec(i).features, ...
                rec(i).testAcc, rec(i).trainTime, rec(i).predictTime, paramString(rec(i).params));
        if isfield(rec(i).extra, 'bruteTime')
            fprintf(fid, '               brute force %.2f s, ordered search %.1fx faster with %.1f%% of the distances, agreement %.4f\n', ...
                    rec(i).extra.bruteTime, rec(i).extra.speedup, 100 * rec(i).extra.distFraction, rec(i).extra.agreement);
        end
    end
    if any(~isnan([rec.officialAcc]))
        fprintf(fid, '\nOFFICIAL GTSRB TEST SET (12630 further images, same models)\n');
        for i = 1:numel(rec)
            fprintf(fid, '  %-12s %-12s acc %.4f\n', rec(i).name, rec(i).features, rec(i).officialAcc);
        end
    end
    fprintf(fid, '\nTASK 10 DATA SIZE PER IMAGE\n');
    fprintf(fid, '  Original grayscale: %.0f bits\n', origBits);
    fprintf(fid, '  Resized and quantized image: %.0f bits (%.1fx smaller)\n', imgBits, origBits / imgBits);
    fprintf(fid, '  Selected region means: %d numbers, %d bits (%.1fx smaller)\n', numel(A.selected), 32 * numel(A.selected), origBits / (32 * numel(A.selected)));
    fprintf(fid, '  Gradient + LDA: %d numbers, %d bits (%.1fx smaller)\n', size(A.grad.X, 2), 32 * size(A.grad.X, 2), origBits / (32 * size(A.grad.X, 2)));
    if ~isempty(testResults)
        fprintf(fid, '\nTASK 10 TESTS\n');
        for i = 1:numel(testResults)
            verdict = 'FAIL';
            if testResults(i).pass
                verdict = 'PASS';
            end
            fprintf(fid, '  %-4s %s\n', verdict, testResults(i).name);
        end
    end
    fprintf(fid, '\nLIMITATIONS\n');
    lines = limitations();
    for i = 1:size(lines, 1)
        fprintf(fid, '  - %s\n', lines{i, 1});
    end
    fclose(fid);
end

function lines = limitations()
    lines = {
        'Resolution, gray levels, features and method parameters are chosen on the validation set. While the program was written, the mistakes on our test set were looked at once (this led to the range stretching in Task 2), so the official test set is the independent number.', ...
        'Çözünürlük, gri seviye, özellikler ve yöntem parametreleri doğrulama setinde seçildi. Program yazılırken kendi test setimizdeki hatalara bir kez bakıldı (Task 2''deki yayma buradan çıktı), bu yüzden tam bağımsız sayı resmî test setininki.';
        'Frames of one physical sign are similar, so the test set holds about 200 independent signs, not thousands. Differences of one or two points between methods are not meaningful.', ...
        'Aynı tabelanın kareleri birbirine benziyor; yani test setinde binlerce değil yaklaşık 200 bağımsız tabela var. Yöntemler arasındaki bir iki puanlık fark anlamlı değil.';
        'Classes with few signs have only one or two signs in the test set, so their single-class accuracy can jump.', ...
        'Az örneği olan sınıfların test setinde bir iki tabelası var, bu yüzden tek sınıf doğrulukları oynak.';
        'Images are used in gray; color would be an additional source of information.', ...
        'Görüntüler gri kullanıldı; renk ek bir bilgi kaynağı olurdu.'};
end

function s = paramString(p)
    f = fieldnames(p);
    parts = {};
    for i = 1:numel(f)
        if strcmp(f{i}, 'numClasses')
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

function writeHtml(file, A, rec, testResults, figs)
% One page with all figures. Every text exists in Turkish and English; the
% button at the top switches the language.
    page = fileread(fullfile(fileparts(mfilename('fullpath')), 'ui', 'report_template.html'));
    [~, b] = max([rec.testAcc]);
    kpi = [card(sprintf('%.1f %%', 100 * rec(b).testAcc), ['En yüksek test doğruluğu (' prettyName(rec(b).name) ')'], ['Highest test accuracy (' prettyName(rec(b).name) ')']), ...
           card(sprintf('%dx%d', A.ent.Rstar, A.ent.Rstar), 'Seçilen çözünürlük', 'Selected resolution'), ...
           card(sprintf('%d', A.dr.Bstar), 'Seçilen gri seviye sayısı', 'Selected gray levels'), ...
           card(sprintf('%d', numel(A.y)), 'Görüntü sayısı', 'Images')];
    if ~isempty(testResults)
        kpi = [kpi, card(sprintf('%d / %d', sum([testResults.pass]), numel(testResults)), 'Geçen test', 'Tests passed')];
    end

    rows = '';
    for i = 1:numel(rec)
        official = '-';
        if ~isnan(rec(i).officialAcc)
            official = sprintf('%.1f', 100 * rec(i).officialAcc);
        end
        rows = [rows, sprintf('<tr><td>%s</td><td>%s</td><td class="n">%.1f</td><td class="n"><b>%.1f</b></td><td class="n">%s</td><td class="n">%.2f</td><td class="n">%.2f</td></tr>\n', ...
                prettyName(rec(i).name), prettyName(rec(i).features), 100 * rec(i).valAcc, 100 * rec(i).testAcc, official, rec(i).trainTime, rec(i).predictTime)];
    end

    heads = {0, 'Veri seti', 'Dataset'; 1, 'Task 1: Entropi ve çözünürlük', 'Task 1: Entropy and resolution'; ...
             2, 'Task 2: Dinamik aralık', 'Task 2: Dynamic range'; 3, 'Task 3: Özellik çıkarma', 'Task 3: Feature extraction'; ...
             4, 'Task 4: Özellik sıralama', 'Task 4: Feature ranking'; 5, 'Task 5: Özellik seçimi', 'Task 5: Feature selection'; ...
             7, 'Task 7: Ayrılabilirlik', 'Task 7: Separability'; 8, 'Task 8: Özellik iyileştirme', 'Task 8: Feature improvement'; ...
             6, 'Task 6: Tanıma yöntemleri', 'Task 6: Recognition methods'; 10, 'Task 10: Veri küçültme', 'Task 10: Data reduction'};
    body = '';
    menu = '';
    for h = 1:size(heads, 1)
        if isempty(figs)
            break;
        end
        k = find([figs.task] == heads{h, 1});
        if isempty(k)
            continue;
        end
        menu = [menu, sprintf('<a href="#t%d">%s</a>\n', heads{h, 1}, both(heads{h, 2}, heads{h, 3}))];
        body = [body, sprintf('<h2 id="t%d">%s</h2>\n', heads{h, 1}, both(heads{h, 2}, heads{h, 3}))];
        for i = k
            body = [body, sprintf('<figure><a href="figures/%s"><img loading="lazy" src="figures/%s" alt="%s"></a><figcaption>%s</figcaption></figure>\n', ...
                    figs(i).file, figs(i).file, figs(i).title, both(figs(i).tr, figs(i).en))];
        end
    end
    lim = '';
    lines = limitations();
    for i = 1:size(lines, 1)
        lim = [lim, sprintf('<li>%s</li>\n', both(lines{i, 2}, lines{i, 1}))];
    end
    page = strrep(page, '{{KPI}}', kpi);
    page = strrep(page, '{{ROWS}}', rows);
    page = strrep(page, '{{MENU}}', menu);
    page = strrep(page, '{{BODY}}', body);
    page = strrep(page, '{{LIMITS}}', lim);
    page = strrep(page, '{{DATE}}', datestr(now, 'yyyy-mm-dd HH:MM'));
    fid = fopen(file, 'w', 'n', 'UTF-8');
    fprintf(fid, '%s', page);
    fclose(fid);
end

function t = both(tr, en)
    t = sprintf('<span class="tr">%s</span><span class="en">%s</span>', escapeHtml(tr), escapeHtml(en));
end

function t = escapeHtml(t)
    t = strrep(strrep(strrep(t, '&', '&amp;'), '<', '&lt;'), '>', '&gt;');
end

function t = card(value, tr, en)
    t = sprintf('<div class="kpi"><b>%s</b>%s</div>\n', value, both(tr, en));
end
