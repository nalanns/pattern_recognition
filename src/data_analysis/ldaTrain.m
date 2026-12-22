function model = ldaTrain(X, y, k, reg)
% Linear discriminant analysis: finds the k directions in which the classes are
% far apart compared with the spread inside the classes.
    X = double(X);
    classes = unique(y);
    C = numel(classes);
    [n, d] = size(X);
    model.mean = mean(X, 1);
    X = X - model.mean;
    Sb = zeros(d);
    for c = 1:C
        idx = y == classes(c);
        mu = mean(X(idx, :), 1);
        X(idx, :) = X(idx, :) - mu;
        Sb = Sb + sum(idx) / n * (mu' * mu);
    end
    Sw = X' * X / n;
    Sw = Sw + reg * trace(Sw) / d * eye(d);
    R = chol(Sw);
    M = R' \ Sb / R;
    [U, D] = eig((M + M') / 2);
    [ratio, ord] = sort(diag(D), 'descend');
    k = min([k, d, C - 1]);
    model.W = R \ U(:, ord(1:k));
    model.ratio = ratio(1:k)';
end
