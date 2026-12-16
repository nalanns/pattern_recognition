function [images, dr] = dynamicRange(images)
    N = numel(images);
    total = sum(cellfun(@numel, images));
    pixels = zeros(total, 1);
    pos = 0;
    for n = 1:N
        v = double(images{n}(:));
        pixels(pos+1:pos+numel(v)) = v;
        pos = pos + numel(v);
    end

    dr.wList = 2 .^ (0:7);
    nW = numel(dr.wList);
    dr.histEnt = zeros(1, nW);
    dr.filled = false(1, nW);
    dr.occFrac = zeros(1, nW);
    for i = 1:nW
        w = dr.wList(i);
        B = 256 / w;
        h = accumarray(floor(pixels / w) + 1, 1, [B 1]);
        dr.filled(i) = all(h > 0);
        p = h / sum(h);
        p = p(p > 0);
        dr.histEnt(i) = -sum(p .* log2(p));
        occ = zeros(N, 1);
        for n = 1:N
            occ(n) = numel(unique(floor(double(images{n}(:)) / w))) / B;
        end
        dr.occFrac(i) = mean(occ);
    end

    dr.wStar = dr.wList(find(dr.filled, 1));
    if isempty(dr.wStar)
        dr.wStar = dr.wList(end);
    end
    dr.Bstar = 256 / dr.wStar;

    for n = 1:N
        images{n} = floor(double(images{n}) / dr.wStar);
    end
end
