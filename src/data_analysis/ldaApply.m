function F = ldaApply(model, X)
    F = (double(X) - model.mean) * model.W;
end
