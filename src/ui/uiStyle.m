function s = uiStyle()
% Colors and fonts shared by all figures.
    s.blue = [37 125 224] / 255;
    s.orange = [244 114 48] / 255;
    s.aqua = [0 184 148] / 255;
    s.good = [10 172 35] / 255;
    s.bad = [220 60 61] / 255;
    s.ink = [25 25 25] / 255;
    s.muted = [102 102 102] / 255;
    s.grid = [225 225 225] / 255;
    s.soft = [205 205 205] / 255;
    steps = [255 255 255; 204 227 253; 157 200 247; 106 171 241; 51 140 237; 35 112 205; 23 87 172; 14 61 126] / 255;
    s.ramp = interp1(linspace(0, 1, size(steps, 1)), steps, linspace(0, 1, 256));
    s.font = 11;
end
