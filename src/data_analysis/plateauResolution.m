function R = plateauResolution(resList, meanEnt, tolerance)
% First resolution whose next doubling adds less than "tolerance" bits.
    k = find(diff(meanEnt) < tolerance, 1);
    if isempty(k)
        R = resList(end);
    else
        R = resList(k);
    end
end
