function distance = getHammingDistance(a, b)
%GETHAMMINGDISTANCE Calculates the Hamming distance between two binary sequences.
% Accepts both character strings ('0101') and numeric vectors ([0 1 0 1]).

    % Convert strings to numeric vectors if needed
    if ischar(a)
        a = a - '0';
    elseif ~isnumeric(a)
        error('Input A must be a binary string or numeric vector.');
    end

    if ischar(b)
        b = b - '0';
    elseif ~isnumeric(b)
        error('Input B must be a binary string or numeric vector.');
    end

    % Validate length
    if length(a) ~= length(b)
        error('Inputs must be of equal length.');
    end

    % Validate binary content (only 0s and 1s)
    if any(~ismember(a, [0 1])) || any(~ismember(b, [0 1]))
        error('Inputs must contain only binary values (0 and 1).');
    end

    % Calculate Hamming distance
    distance = sum(a ~= b);
end
