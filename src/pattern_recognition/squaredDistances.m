function D = squaredDistances(A, B)
% Squared Euclidean distances between the rows of A and the rows of B.
    D = max(sum(A .^ 2, 2) + sum(B .^ 2, 2)' - 2 * (A * B'), 0);
end
