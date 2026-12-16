function [images, y, classNames, groups] = loadImages(folder)
    folder = regexprep(folder, '[\\/]+$', '');
    files = [dir(fullfile(folder, '**', '*.ppm')); dir(fullfile(folder, '**', '*.png')); dir(fullfile(folder, '**', '*.pgm'))];
    N = numel(files);
    if N == 0
        error('No .png, .pgm or .ppm images found in %s', folder);
    end
    images = cell(N, 1);
    labels = cell(N, 1);
    groupNames = cell(N, 1);
    for n = 1:N
        I = imread(fullfile(files(n).folder, files(n).name));
        if size(I, 3) == 3
            I = rgb2gray(I);
        end
        images{n} = im2uint8(I);
        [labels{n}, groupNames{n}] = fileInfo(folder, files(n));
        if mod(n, 2000) == 0
            fprintf('  loaded %d / %d images\n', n, N);
        end
    end
    [classNames, ~, y] = unique(labels);
    [~, ~, groups] = unique(groupNames);
end

function [label, group] = fileInfo(root, file)
    [~, parent] = fileparts(file.folder);
    [~, rootName] = fileparts(root);
    [~, name] = fileparts(file.name);
    parts = strsplit(name, '_');
    if ~strcmp(parent, rootName)
        label = parent;
    else
        label = parts{1};
    end
    numeric = all(cellfun(@(s) ~isempty(s) && all(isstrprop(s, 'digit')), parts));
    if numeric && numel(parts) >= 2
        group = [label '_' parts{end-1}];
    else
        group = [label '_' name];
    end
end
