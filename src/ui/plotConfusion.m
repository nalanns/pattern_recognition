function plotConfusion(ax, M, name, classNames)
    rowSum = sum(M, 2);
    rowSum(rowSum == 0) = 1;
    imagesc(ax, M ./ rowSum);
    axis(ax, 'image');
    colorbar(ax);
    if nargin >= 4
        t = 1:5:numel(classNames);
        set(ax, 'XTick', t, 'XTickLabel', classNames(t), 'YTick', t, 'YTickLabel', classNames(t));
    end
    xlabel(ax, 'Predicted class');
    ylabel(ax, 'True class');
    title(ax, sprintf('%s: confusion matrix (row-normalized)', name));
end
