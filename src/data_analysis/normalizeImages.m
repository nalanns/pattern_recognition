function images = normalizeImages(images)
    for n = 1:numel(images)
        I = double(images{n});
        s = std(I(:), 1);
        if s == 0
            s = 1;
        end
        images{n} = (I - mean(I(:))) / s;
    end
end
