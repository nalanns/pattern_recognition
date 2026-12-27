function [net, history] = cnnTrain(net, Xtr, ytr, Xva, yva, p)
% Mini-batch gradient descent with momentum. Keeps the network of the epoch with
% the best validation accuracy.
% p.shift: every batch is moved by up to this many pixels, so the network does
%          not depend on the exact position of the sign
% p.decay: the learning rate is multiplied by this factor after every epoch
    if ~isfield(p, 'shift')
        p.shift = 0;
    end
    if ~isfield(p, 'decay')
        p.decay = 1;
    end
    N = size(Xtr, 4);
    nL = numel(net.layers);
    vel = cell(nL, 1);
    for l = 1:nL
        if isfield(net.layers{l}, 'W')
            net.layers{l}.W = cast(net.layers{l}.W, class(Xtr));
            net.layers{l}.b = cast(net.layers{l}.b, class(Xtr));
            vel{l} = struct('W', zeros(size(net.layers{l}.W), class(Xtr)), 'b', zeros(size(net.layers{l}.b), class(Xtr)));
        end
    end
    history.loss = zeros(1, p.epochs);
    history.trainAcc = zeros(1, p.epochs);
    history.valAcc = zeros(1, p.epochs);
    history.lr = p.lr * p.decay .^ (0:p.epochs-1);
    best = net;
    bestAcc = -1;
    for ep = 1:p.epochs
        lr = history.lr(ep);
        order = randperm(N);
        total = 0;
        correct = 0;
        nb = 0;
        for s = 1:p.batch:N
            idx = order(s:min(s + p.batch - 1, N));
            X = shiftImages(Xtr(:, :, :, idx), p.shift);
            [Z, caches] = cnnForward(net, X);
            [loss, dZ] = cnnLoss(Z, ytr(idx));
            grads = cnnBackward(net, caches, dZ);
            for l = 1:nL
                if ~isempty(grads{l})
                    vel{l}.W = p.momentum * vel{l}.W - lr * grads{l}.W;
                    vel{l}.b = p.momentum * vel{l}.b - lr * grads{l}.b;
                    net.layers{l}.W = net.layers{l}.W + vel{l}.W;
                    net.layers{l}.b = net.layers{l}.b + vel{l}.b;
                end
            end
            [~, guess] = max(Z, [], 1);
            correct = correct + sum(guess(:) == reshape(ytr(idx), [], 1));
            total = total + double(loss);
            nb = nb + 1;
        end
        history.loss(ep) = total / nb;
        history.trainAcc(ep) = correct / N;
        history.valAcc(ep) = mean(cnnPredict(net, Xva) == yva(:));
        fprintf('    CNN epoch %d/%d: loss %.4f, validation accuracy %.4f\n', ep, p.epochs, history.loss(ep), history.valAcc(ep));
        if history.valAcc(ep) > bestAcc
            bestAcc = history.valAcc(ep);
            history.bestEpoch = ep;
            best = net;
        end
    end
    net = best;
end

function X = shiftImages(X, s)
% Moves the batch by a random number of pixels; the edge pixels are repeated.
    if s == 0
        return;
    end
    d = randi([-s s], 1, 2);
    H = size(X, 1);
    W = size(X, 2);
    X = X(min(max((1:H) + d(1), 1), H), min(max((1:W) + d(2), 1), W), :, :);
end
