function net = cnnInit(config, inSize, numClasses)
    H = inSize(1);
    W = inSize(2);
    C = inSize(3);
    layers = {};
    desc = {sprintf('Input\n%dx%dx%d', H, W, C)};
    flat = false;
    D = 0;
    for i = 1:numel(config)
        L = config{i};
        switch L.type
            case 'conv'
                if flat
                    error('A conv layer cannot follow an fc layer');
                end
                k = L.size;
                F = L.filters;
                if k > H || k > W
                    error('Conv kernel %dx%d does not fit the %dx%d input', k, k, H, W);
                end
                fanIn = k * k * C;
                layers{end+1} = struct('type', 'conv', 'k', k, 'F', F, ...
                                       'W', randn(F, fanIn) * sqrt(2 / fanIn), 'b', zeros(F, 1));
                layers{end+1} = struct('type', 'relu');
                H = H - k + 1;
                W = W - k + 1;
                C = F;
                desc{end+1} = sprintf('Conv %dx%d\n%d filters\nReLU\n%dx%dx%d', k, k, F, H, W, C);
            case 'pool'
                if flat
                    error('A pool layer cannot follow an fc layer');
                end
                p = L.size;
                if p > H || p > W
                    error('Pool %dx%d does not fit the %dx%d input', p, p, H, W);
                end
                layers{end+1} = struct('type', 'pool', 'p', p);
                H = floor(H / p);
                W = floor(W / p);
                desc{end+1} = sprintf('MaxPool %dx%d\n%dx%dx%d', p, p, H, W, C);
            case 'fc'
                if ~flat
                    layers{end+1} = struct('type', 'flatten');
                    D = H * W * C;
                    flat = true;
                end
                U = L.units;
                layers{end+1} = struct('type', 'fc', 'W', randn(U, D) * sqrt(2 / D), 'b', zeros(U, 1));
                layers{end+1} = struct('type', 'relu');
                D = U;
                desc{end+1} = sprintf('FC\n%d units\nReLU', U);
        end
    end
    if ~flat
        layers{end+1} = struct('type', 'flatten');
        D = H * W * C;
    end
    layers{end+1} = struct('type', 'fc', 'W', randn(numClasses, D) * sqrt(1 / D), 'b', zeros(numClasses, 1));
    desc{end+1} = sprintf('FC\n%d classes\nSoftmax', numClasses);
    net.layers = layers;
    net.desc = desc;
    net.inSize = inSize;
end
