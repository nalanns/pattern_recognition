function maxRelErr = cnnGradCheck(config, inSize)
% Compares backpropagation with the numerical derivative of the loss.
    rng(0);
    net = cnnInit(cnnParseConfig(config), inSize, 4);
    X = randn([inSize 5]);
    y = [1 2 3 4 2];
    [Z, caches] = cnnForward(net, X);
    [~, dZ] = cnnLoss(Z, y);
    grads = cnnBackward(net, caches, dZ);
    h = 1e-5;
    maxRelErr = 0;
    for l = 1:numel(net.layers)
        if isempty(grads{l})
            continue;
        end
        for name = {'W', 'b'}
            P = net.layers{l}.(name{1});
            G = grads{l}.(name{1});
            for t = randperm(numel(P), min(10, numel(P)))
                netP = net;
                netM = net;
                netP.layers{l}.(name{1})(t) = P(t) + h;
                netM.layers{l}.(name{1})(t) = P(t) - h;
                num = (cnnLoss(cnnForward(netP, X), y) - cnnLoss(cnnForward(netM, X), y)) / (2 * h);
                err = abs(num - G(t)) / max(1e-8, abs(num) + abs(G(t)));
                maxRelErr = max(maxRelErr, err);
            end
        end
    end
end
