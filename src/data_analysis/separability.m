function sep = separability(X, y, Q)
% Task 7: two vectors are treated as equal when every feature falls into the same
% of Q equal bins between its minimum and maximum.
% ratioGroups  = groups with a single class / all distinct groups (pseudocode)
% singleShare  = groups that contain only one image: they are single-class by
%                definition, so a high ratioGroups with a high singleShare says little
% ratioShared  = the same ratio counted only over groups with at least two images
    Xq = quantizeColumns(double(X), Q);
    [~, ~, g] = unique(Xq, 'rows');
    g = g(:);
    pairs = unique([g y(:)], 'rows');
    classesPerGroup = accumarray(pairs(:, 1), 1);
    groupSize = accumarray(g, 1);
    shared = groupSize > 1;
    sep.Q = Q;
    sep.nGroups = numel(classesPerGroup);
    sep.ratioGroups = mean(classesPerGroup == 1);
    sep.ratioImages = mean(classesPerGroup(g) == 1);
    sep.singleShare = mean(~shared);
    sep.ratioShared = 1;
    if any(shared)
        sep.ratioShared = mean(classesPerGroup(shared) == 1);
    end
    overlap = find(classesPerGroup > 1);
    [~, ord] = sortrows([-classesPerGroup(overlap), -groupSize(overlap)]);
    overlap = overlap(ord(1:min(5, numel(ord))));
    sep.collisions = cell(numel(overlap), 1);
    for i = 1:numel(overlap)
        members = find(g == overlap(i));
        sep.collisions{i} = struct('vector', Xq(members(1), :), 'classes', unique(y(members))', ...
                                   'count', groupSize(overlap(i)), 'members', members(:)');
    end
end
