function folder = datasetPath(root, newFolder)
% Where the Train folder is: data/Train, or the folder chosen last time
% (remembered in data/dataset_path.txt). With two inputs the choice is saved.
    folder = fullfile(root, 'data', 'Train');
    memo = fullfile(root, 'data', 'dataset_path.txt');
    if nargin >= 2
        folder = newFolder;
        if ~exist(fullfile(root, 'data'), 'dir')
            mkdir(fullfile(root, 'data'));
        end
        fid = fopen(memo, 'w');
        fprintf(fid, '%s', newFolder);
        fclose(fid);
        return;
    end
    if ~exist(folder, 'dir') && exist(memo, 'file')
        saved = strtrim(fileread(memo));
        if exist(saved, 'dir')
            folder = saved;
        end
    end
end
