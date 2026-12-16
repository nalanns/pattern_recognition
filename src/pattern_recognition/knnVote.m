function label = knnVote(labels)
    [u, ~, j] = unique(labels);
    cnt = accumarray(j(:), 1);
    best = u(cnt == max(cnt));
    if numel(best) == 1
        label = best;
    else
        label = labels(find(ismember(labels, best), 1));
    end
end
