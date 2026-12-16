function plotConfusion(ax, M, name)
    rowSum = sum(M, 2);
    rowSum(rowSum == 0) = 1;
    imagesc(ax, M ./ rowSum);
    axis(ax, 'image');
    colorbar(ax);
    xlabel(ax, 'Predicted class');
    ylabel(ax, 'True class');
    title(ax, sprintf('%s: confusion matrix (row-normalized)', name));
end
