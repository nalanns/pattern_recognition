function [acc, hit] = nn1Accuracy(Xtr, ytr, Xte, yte)
% Accuracy of a 1-nearest-neighbor classifier (simple baseline of Tasks 1, 2, 4,
% 5 and 8). hit(i) tells whether test sample i is recognized.
    Xtr = single(Xtr);
    Xte = single(Xte);
    chunk = 1000;
    nTe = size(Xte, 1);
    trSq = sum(Xtr .^ 2, 2)';
    hit = false(nTe, 1);
    for s = 1:chunk:nTe
        idx = s:min(s + chunk - 1, nTe);
        D = trSq - 2 * (Xte(idx, :) * Xtr');
        [~, nearest] = min(D, [], 2);
        hit(idx) = ytr(nearest) == yte(idx);
    end
    acc = mean(hit);
end
