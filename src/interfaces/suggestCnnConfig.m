function config = suggestCnnConfig(R)
% The data analysis helps the user to configure the CNN: the resolution chosen
% in Task 1 decides how many convolution + pooling stages fit.
    if R >= 28
        config = 'conv 16 5, pool 2, conv 32 5, pool 2, fc 128';
    elseif R >= 12
        config = 'conv 16 3, conv 32 3, pool 2, fc 128';
    else
        config = 'conv 16 3, fc 64';
    end
end
