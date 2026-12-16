function yhat = cnnPredict(net, X)
    N = size(X, 4);
    yhat = zeros(N, 1);
    chunk = 1000;
    for s = 1:chunk:N
        idx = s:min(s + chunk - 1, N);
        Z = cnnForward(net, X(:, :, :, idx));
        [~, yhat(idx)] = max(Z, [], 1);
    end
end
