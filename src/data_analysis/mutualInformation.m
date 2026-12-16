function MI = mutualInformation(F, y, Q)
    N = numel(y);
    Hy = labelEntropy(y);
    Fq = quantizeColumns(F, Q);
    MI = zeros(1, size(F, 2));
    for k = 1:size(F, 2)
        Hcond = 0;
        for v = unique(Fq(:, k))'
            S = Fq(:, k) == v;
            Hcond = Hcond + sum(S) / N * labelEntropy(y(S));
        end
        MI(k) = Hy - Hcond;
    end
end
