function rec = officialTest(A, rec, opts)
% Optional last check with the official GTSRB test set: 12630 images that are not
% part of the Train folder. Used only if data/Test and data/Test.csv exist (or
% data/official_test.zip, which is unpacked once). The trained models are applied
% as they are; nothing is chosen with these images.
    folder = fullfile(opts.root, 'data');
    archive = fullfile(folder, 'official_test.zip');
    if ~exist(fullfile(folder, 'Test.csv'), 'file') && exist(archive, 'file')
        fprintf('Unpacking the official test set\n');
        unzip(archive, folder);
    end
    if ~exist(fullfile(folder, 'Test.csv'), 'file') || isempty(rec)
        return;
    end
    fid = fopen(fullfile(folder, 'Test.csv'), 'r');
    T = textscan(fid, '%f%f%f%f%f%f%f%s', 'Delimiter', ',', 'HeaderLines', 1);
    fclose(fid);
    [known, y] = ismember(T{7}, str2double(A.classNames(:)));
    files = T{8};
    if ~all(known)
        fprintf('Official test set skipped: its classes do not match the training classes\n');
        return;
    end
    n = numel(files);
    fprintf('Official GTSRB test set: %d images\n', n);
    R = A.ent.Rstar;
    P = zeros(R, R, n, 'uint8');
    for i = 1:n
        I = imread(fullfile(folder, files{i}));
        if size(I, 3) == 3
            I = rgb2gray(I);
        end
        I = im2uint8(I);
        if opts.cropBorder
            I = cropBorder(I);
        end
        P(:, :, i) = imresize(I, [R R]);
    end
    Z = normalizeImages(floor(double(stretchRange(P)) / A.dr.wStar));
    region = extractFeatures(Z, A.G);
    region = double(region(:, A.selected));
    gradient = ldaApply(A.grad.lda, gradientFeatures(Z, A.grad.G, A.grad.nBins));
    for i = 1:numel(rec)
        switch rec(i).features
            case 'regionMeans'
                X = region;
            case 'gradientLDA'
                X = gradient;
            otherwise
                X = reshape(Z, R, R, 1, n);
        end
        m = getMethod(rec(i).name, opts);
        rec(i).officialAcc = mean(m.predict(rec(i).model, X) == y);
        fprintf('  %-12s %-12s %.4f\n', rec(i).name, rec(i).features, rec(i).officialAcc);
    end
end
