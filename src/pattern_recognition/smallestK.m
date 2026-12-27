function [V, J] = smallestK(D, K)
% The K smallest values of every row, in ascending order, with their columns.
    m = size(D, 1);
    V = zeros(m, K);
    J = zeros(m, K);
    for k = 1:K
        [V(:, k), J(:, k)] = min(D, [], 2);
        D((1:m)' + (J(:, k) - 1) * m) = inf;
    end
end
