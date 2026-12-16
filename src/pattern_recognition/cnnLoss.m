function [loss, dZ] = cnnLoss(Z, y)
    Z = Z - max(Z, [], 1);
    E = exp(Z);
    P = E ./ sum(E, 1);
    N = size(Z, 2);
    idx = sub2ind(size(P), y(:)', 1:N);
    loss = -mean(log(P(idx) + 1e-12));
    dZ = P;
    dZ(idx) = dZ(idx) - 1;
    dZ = dZ / N;
end
