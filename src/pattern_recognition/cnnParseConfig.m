function config = cnnParseConfig(str)
    items = strsplit(str, ',');
    config = {};
    for i = 1:numel(items)
        tok = strsplit(strtrim(lower(items{i})));
        tok = tok(~cellfun(@isempty, tok));
        if isempty(tok)
            continue;
        end
        v = str2double(tok(2:end));
        switch tok{1}
            case 'conv'
                if numel(v) ~= 2 || any(isnan(v))
                    error('Use "conv <filters> <kernel size>", e.g. conv 8 3');
                end
                config{end+1} = struct('type', 'conv', 'filters', v(1), 'size', v(2));
            case 'pool'
                if numel(v) ~= 1 || isnan(v)
                    error('Use "pool <size>", e.g. pool 2');
                end
                config{end+1} = struct('type', 'pool', 'size', v(1));
            case 'fc'
                if numel(v) ~= 1 || isnan(v)
                    error('Use "fc <units>", e.g. fc 64');
                end
                config{end+1} = struct('type', 'fc', 'units', v(1));
            otherwise
                error('Unknown layer "%s". Use conv, pool or fc.', tok{1});
        end
    end
end
