function drawCNN(ax, net)
% Draws the configured network: one block per step, its height follows the image
% size and its depth the number of maps.
    s = uiStyle();
    [vol, names] = stages(net);
    n = numel(names);
    hold(ax, 'on');
    x = 0;
    mid = 0;
    for i = 1:n
        [H, W, C] = deal(vol(i, 1), vol(i, 2), vol(i, 3));
        if H > 1 || W > 1
            h = 0.5 + 1.7 * H / vol(1, 1);
            depth = 0.12 + 0.13 * log2(C + 1);
            front = 0.42 * h;
            color = s.blue;
            if i == 1
                color = s.muted;
            elseif ~isempty(strfind(names{i}{1}, 'pooling'))
                color = s.aqua;
            end
            box3(ax, x, mid, front, h, depth, color);
            w = front + depth;
            size1 = sprintf('%dx%dx%d', H, W, C);
        else
            h = 0.6 + 0.2 * log2(C);
            w = 0.22;
            rectangle('Parent', ax, 'Position', [x, mid - h / 2, w, h], 'FaceColor', s.orange, 'EdgeColor', 'none', 'Curvature', 0.3);
            size1 = sprintf('%d', C);
        end
        text(x + w / 2, mid - 1.62, [names{i}, {size1}], 'Parent', ax, 'HorizontalAlignment', 'center', ...
             'VerticalAlignment', 'top', 'FontSize', 11, 'Color', s.ink, 'Interpreter', 'none');
        if i < n
            plot(ax, [x + w + 0.12, x + w + 0.5], [mid mid], '-', 'Color', s.muted, 'LineWidth', 1.5);
            plot(ax, x + w + 0.5, mid, '>', 'Color', s.muted, 'MarkerFaceColor', s.muted, 'MarkerSize', 6);
        end
        x = x + w + 0.75;
    end
    hold(ax, 'off');
    set(ax, 'DataAspectRatio', [1 1 1], 'XLim', [-0.3 x], 'YLim', [-2.6 1.8]);
    axis(ax, 'off');
end

function [vol, names] = stages(net)
    v = net.inSize;
    vol = v;
    names = {{'Input image'}};
    for l = 1:numel(net.layers)
        L = net.layers{l};
        switch L.type
            case 'conv'
                v = [v(1) - L.k + 1, v(2) - L.k + 1, L.F];
                names{end+1} = {'Convolution', sprintf('%d filters %dx%d', L.F, L.k, L.k)};
                vol(end+1, :) = v;
            case 'pool'
                v = [floor(v(1) / L.p), floor(v(2) / L.p), v(3)];
                names{end+1} = {'Max pooling', sprintf('%dx%d', L.p, L.p)};
                vol(end+1, :) = v;
            case 'fc'
                v = [1 1 size(L.W, 1)];
                if l == numel(net.layers)
                    names{end+1} = {'Classes', 'softmax'};
                else
                    names{end+1} = {'Fully connected', 'neurons'};
                end
                vol(end+1, :) = v;
        end
    end
end

function box3(ax, x, mid, w, h, d, color)
    y = mid - h / 2;
    e = 0.45 * d;
    patch([x x+w x+w x], [y y y+h y+h], color, 'Parent', ax, 'EdgeColor', 'w');
    patch([x x+w x+w+d x+d], [y+h y+h y+h+e y+h+e], 0.55 * color + 0.45, 'Parent', ax, 'EdgeColor', 'w');
    patch([x+w x+w+d x+w+d x+w], [y y+e y+h+e y+h], 0.75 * color, 'Parent', ax, 'EdgeColor', 'w');
end
