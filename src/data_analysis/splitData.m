function split = splitData(y, groups, ratios, seed)
    rng(seed);
    tr = [];
    va = [];
    te = [];
    for c = unique(y)'
        g = unique(groups(y == c));
        g = g(randperm(numel(g)));
        n = numel(g);
        nVa = round(ratios(2) * n);
        nTe = round(ratios(3) * n);
        if n >= 3
            nVa = max(nVa, 1);
            nTe = max(nTe, 1);
        end
        nTr = n - nVa - nTe;
        tr = [tr; g(1:nTr)];
        va = [va; g(nTr+1:nTr+nVa)];
        te = [te; g(nTr+nVa+1:end)];
    end
    split.train = find(ismember(groups, tr));
    split.val = find(ismember(groups, va));
    split.test = find(ismember(groups, te));
end
