function sep = separability(X, y, Q)
    Xq = quantizeColumns(X, Q);
    [~, ~, g] = unique(Xq, 'rows');
    pairs = unique([g y(:)], 'rows');
    classesPerGroup = accumarray(pairs(:, 1), 1);
    sep.Q = Q;
    sep.nGroups = numel(classesPerGroup);
    sep.ratioGroups = mean(classesPerGroup == 1);
    sep.ratioImages = mean(classesPerGroup(g) == 1);
    overlap = find(classesPerGroup > 1);
    groupSize = accumarray(g, 1);
    [~, ord] = sort(groupSize(overlap), 'descend');
    overlap = overlap(ord(1:min(5, numel(ord))));
    sep.collisions = cell(numel(overlap), 1);
    for i = 1:numel(overlap)
        sep.collisions{i} = struct('vector', Xq(find(g == overlap(i), 1), :), ...
                                   'classes', unique(y(g == overlap(i)))', ...
                                   'count', groupSize(overlap(i)));
    end
end
