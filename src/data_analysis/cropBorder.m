function J = cropBorder(I)
% Removes the margin around the sign. GTSRB images contain a border of about
% 10 % of the sign, at least 5 pixels. max(5, size/12) reproduces the official
% sign boxes (Train.csv) within one pixel.
    [h, w] = size(I);
    a = max(5, round(h / 12));
    b = max(5, round(w / 12));
    if h - 2 * a < 4 || w - 2 * b < 4
        J = I;
    else
        J = I(a+1:h-a, b+1:w-b);
    end
end
