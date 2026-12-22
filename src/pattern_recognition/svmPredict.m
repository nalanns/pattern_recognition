function yhat = svmPredict(model, X)
    Xs = (single(X) - model.mean) ./ model.std;
    [~, k] = max(Xs * model.W + model.b, [], 2);
    yhat = model.classes(k);
end
