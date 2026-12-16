function plotCnnHistory(ax, history)
    ep = 1:numel(history.loss);
    [axs, h1, h2] = plotyy(ax, ep, history.loss, ep, history.valAcc);
    set(h1, 'Marker', 'o');
    set(h2, 'Marker', 's');
    ylabel(axs(1), 'Training loss');
    ylabel(axs(2), 'Validation accuracy');
    xlabel(axs(1), 'Epoch');
    title(axs(1), 'CNN training');
    grid(axs(1), 'on');
end
