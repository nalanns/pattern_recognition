function drawCNN(ax, net)
    n = numel(net.desc);
    cla(ax);
    hold(ax, 'on');
    w = 0.8;
    h = 1.6;
    for i = 1:n
        x = (i - 1) * 1.2;
        rectangle('Parent', ax, 'Position', [x, 0, w, h], 'FaceColor', [0.85 0.9 1], 'EdgeColor', [0.2 0.3 0.6]);
        text(x + w / 2, h / 2, strsplit(net.desc{i}, sprintf('\n')), 'Parent', ax, ...
             'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'FontSize', 10);
        if i < n
            plot(ax, [x + w, x + 1.2], [h / 2, h / 2], 'k-');
            plot(ax, x + 1.2, h / 2, 'k>', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
        end
    end
    hold(ax, 'off');
    axis(ax, 'equal');
    axis(ax, [-0.2, (n - 1) * 1.2 + w + 0.2, -0.3, h + 0.3]);
    axis(ax, 'off');
    title(ax, 'CNN architecture');
end
