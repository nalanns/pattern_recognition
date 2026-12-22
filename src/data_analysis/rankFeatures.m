function rk = rankFeatures(F, y, split, Q)
% Task 4: score every feature alone with a 1NN classifier; mutual information
% with the class label is the second measure.
    Xtr = F(split.train, :);
    ytr = y(split.train);
    Xva = F(split.val, :);
    yva = y(split.val);
    d = size(F, 2);
    rk.score = zeros(1, d);
    for k = 1:d
        rk.score(k) = nn1Accuracy(Xtr(:, k), ytr, Xva(:, k), yva);
    end
    rk.MI = mutualInformation(Xtr, ytr, Q);
    [~, rk.order] = sort(rk.score, 'descend');
    [~, rk.orderMI] = sort(rk.MI, 'descend');
end
