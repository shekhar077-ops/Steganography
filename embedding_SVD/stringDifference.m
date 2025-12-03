function result = stringDifference(str1, str2)
    minLength = min(length(str1), length(str2));
    idx = 1;

    % Find index where strings start to differ
    while idx <= minLength && str1(idx) == str2(idx)
        idx = idx + 1;
    end

    % Return the part of str1 that is different
    result = str1(idx:end);
end
