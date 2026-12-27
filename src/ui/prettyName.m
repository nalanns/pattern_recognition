function t = prettyName(key)
% Text shown for a method name.
    keys = {'NaiveBayes'};
    names = {'Naive Bayes'};
    k = find(strcmp(key, keys), 1);
    if isempty(k)
        t = key;
    else
        t = names{k};
    end
end
