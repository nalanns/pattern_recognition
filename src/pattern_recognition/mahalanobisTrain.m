function model = mahalanobisTrain(X, y, p)
    d = size(X, 2);
    model.classes = unique(y);
    C = numel(model.classes);
    X0 = X - mean(X, 1);
    scale = mean(diag(X0' * X0 / size(X, 1)));
    model.mu = zeros(C, d);
    model.R = cell(C, 1);
    for c = 1:C
        Xc = X(y == model.classes(c), :);
        model.mu(c, :) = mean(Xc, 1);
        Z = Xc - model.mu(c, :);
        S = Z' * Z / size(Xc, 1) + p.reg * scale * eye(d);
        model.R{c} = chol(S);
    end
end
