function t = prettyName(key)
% Text shown for method and feature-set names.
    keys = {'NaiveBayes', 'regionMeans', 'gradientLDA', 'images'};
    names = {'Naive Bayes', 'region means', 'gradient + LDA', 'images'};
    k = find(strcmp(key, keys), 1);
    if isempty(k)
        t = key;
    else
        t = names{k};
    end
end
