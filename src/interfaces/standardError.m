function se = standardError(acc, n)
% Standard error of an accuracy measured on n samples.
    se = sqrt(acc * (1 - acc) / n);
end
