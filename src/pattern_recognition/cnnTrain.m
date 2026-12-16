function [net, history] = cnnTrain(net, Xtr, ytr, Xva, yva, p)
    N = size(Xtr, 4);
    nL = numel(net.layers);
    vel = cell(nL, 1);
    for l = 1:nL
        if isfield(net.layers{l}, 'W')
            vel{l} = struct('W', zeros(size(net.layers{l}.W)), 'b', zeros(size(net.layers{l}.b)));
        end
    end
    history.loss = zeros(1, p.epochs);
    history.valAcc = zeros(1, p.epochs);
    best = net;
    bestAcc = -1;
    for ep = 1:p.epochs
        order = randperm(N);
        total = 0;
        nb = 0;
        for s = 1:p.batch:N
            idx = order(s:min(s + p.batch - 1, N));
            [Z, caches] = cnnForward(net, Xtr(:, :, :, idx));
            [loss, dZ] = cnnLoss(Z, ytr(idx));
            grads = cnnBackward(net, caches, dZ);
            for l = 1:nL
                if ~isempty(grads{l})
                    vel{l}.W = p.momentum * vel{l}.W - p.lr * grads{l}.W;
                    vel{l}.b = p.momentum * vel{l}.b - p.lr * grads{l}.b;
                    net.layers{l}.W = net.layers{l}.W + vel{l}.W;
                    net.layers{l}.b = net.layers{l}.b + vel{l}.b;
                end
            end
            total = total + loss;
            nb = nb + 1;
        end
        history.loss(ep) = total / nb;
        history.valAcc(ep) = mean(cnnPredict(net, Xva) == yva(:));
        fprintf('    CNN epoch %d/%d: loss %.4f, validation accuracy %.4f\n', ep, p.epochs, history.loss(ep), history.valAcc(ep));
        if history.valAcc(ep) > bestAcc
            bestAcc = history.valAcc(ep);
            best = net;
        end
    end
    net = best;
end
