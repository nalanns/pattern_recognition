function model = knnTrain(X, y, p)
% KNN has nothing to learn, but the training samples are put in an order that
% shortens the search:
%   1. split the samples into M groups around M centers (k-means),
%   2. store the samples group by group,
%   3. inside a group, sort them by their distance to the center.
% knnPredict uses this order to skip samples that cannot be among the neighbors.
    X = double(X);
    n = size(X, 1);
    M = max(1, min(n, round(sqrt(n))));
    centers = X(round(linspace(1, n, M)), :);
    for it = 1:8
        [~, group] = min(squaredDistances(X, centers), [], 2);
        count = accumarray(group, 1, [M 1]);
        for j = 1:size(X, 2)
            s = accumarray(group, X(:, j), [M 1]);
            centers(count > 0, j) = s(count > 0) ./ count(count > 0);
        end
    end
    [d2, group] = min(squaredDistances(X, centers), [], 2);
    radius = sqrt(max(d2, 0));
    [~, ord] = sortrows([group radius (1:n)']);
    count = accumarray(group, 1, [M 1]);
    keep = count > 0;

    model.X = X(ord, :);
    model.y = y(ord);
    model.original = ord;               % position of each sample before ordering
    model.radius = radius(ord);
    model.centers = centers(keep, :);
    model.last = cumsum(count(keep));
    model.first = [1; model.last(1:end-1) + 1];
    model.K = p.K;
end
