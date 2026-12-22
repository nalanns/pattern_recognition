function yhat = knnVote(L)
% L(i, k) is the class of the k-th nearest neighbor of sample i. The most
% frequent class wins; a tie goes to the class of the nearer neighbor.
    [q, K] = size(L);
    votes = zeros(q, K);
    for k = 1:K
        votes(:, k) = sum(L == L(:, k), 2);
    end
    [~, k] = max(votes, [], 2);
    yhat = L((1:q)' + (k - 1) * q);
end
