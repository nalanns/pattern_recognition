function model = svmTrain(X, y, p)
% Linear SVM, one class against the rest, trained together for all classes by
% gradient descent with momentum on: lambda/2 |w|^2 + mean(max(0, 1 - t s)).
    X = single(X);
    model.mean = mean(X, 1);
    model.std = std(X, 1, 1) + 1e-6;
    Xs = (X - model.mean) ./ model.std;
    model.classes = unique(y);
    [n, d] = size(Xs);
    C = numel(model.classes);
    [~, yi] = ismember(y, model.classes);
    T = -ones(n, C, 'single');
    T(sub2ind([n C], (1:n)', yi(:))) = 1;
    W = zeros(d, C, 'single');
    b = zeros(1, C, 'single');
    vW = W;
    vb = b;
    model.loss = zeros(1, p.epochs);
    for ep = 1:p.epochs
        margin = 1 - T .* (Xs * W + b);
        active = margin > 0;
        model.loss(ep) = p.lambda / 2 * sum(W(:) .^ 2) + sum(margin(active)) / n;
        G = -T .* active;
        vW = p.momentum * vW - p.lr * (p.lambda * W + Xs' * G / n);
        vb = p.momentum * vb - p.lr * sum(G, 1) / n;
        W = W + vW;
        b = b + vb;
    end
    model.W = W;
    model.b = b;
end
