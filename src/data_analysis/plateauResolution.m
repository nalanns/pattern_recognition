function R = plateauResolution(resList, meanEnt)
    gains = diff(meanEnt);
    k = find(gains(2:end) < 0.5 * gains(1:end-1), 1);
    if isempty(k)
        R = resList(end);
    else
        R = resList(k + 1);
    end
end
