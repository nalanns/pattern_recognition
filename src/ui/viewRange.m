function r = viewRange(I)
% Gray scale for showing a sign: fitted to the middle of the image, so that a
% bright sky does not hide a dark sign.
    [h, w] = size(I);
    c = double(I(round(0.2 * h):round(0.8 * h), round(0.2 * w):round(0.8 * w)));
    r = [min(c(:)), max(c(:))];
    if r(1) == r(2)
        r = [min(double(I(:))), max(double(I(:))) + 1];
    end
end
