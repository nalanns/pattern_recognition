function M = confusionMatrix(yTrue, yPred, C)
    M = accumarray([yTrue(:) yPred(:)], 1, [C C]);
end
