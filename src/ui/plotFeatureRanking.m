function plotFeatureRanking(axBar, axMap, values, G, label)
    if ~isempty(axBar)
        bar(axBar, values);
        xlabel(axBar, 'Feature index');
        ylabel(axBar, label);
        title(axBar, sprintf('Task 4: %s per feature (%dx%d)', label, G, G));
    end
    imagesc(axMap, reshape(values, G, G)');
    axis(axMap, 'image');
    colorbar(axMap);
    set(axMap, 'XTick', 1:G, 'YTick', 1:G);
    title(axMap, sprintf('%s on the image grid', label));
end
