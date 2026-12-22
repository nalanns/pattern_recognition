function best = bestPerMethod(rec)
% For every method the result with the better validation accuracy.
    names = {rec.name};
    best = [];
    for i = 1:numel(rec)
        k = find(strcmp(names, rec(i).name));
        [~, j] = max([rec(k).valAcc]);
        if ~any(best == k(j))
            best(end+1) = k(j);
        end
    end
end
