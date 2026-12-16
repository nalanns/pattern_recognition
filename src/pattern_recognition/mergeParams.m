function p = mergeParams(p, q)
    f = fieldnames(q);
    for i = 1:numel(f)
        p.(f{i}) = q.(f{i});
    end
end
