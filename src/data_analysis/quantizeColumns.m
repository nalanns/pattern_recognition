function Xq = quantizeColumns(X, Q, lo, hi)
    if nargin < 3
        lo = min(X, [], 1);
        hi = max(X, [], 1);
    end
    span = hi - lo;
    span(span == 0) = 1;
    Xq = floor((X - lo) ./ span * Q) + 1;
    Xq(Xq > Q) = Q;
    Xq(Xq < 1) = 1;
end
