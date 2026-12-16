function H = calcEntropy(x)

    % Count occurrences of each unique value
    [~, ~, idx] = unique(x);

    counts = accumarray(idx, 1);
    probabilities = counts / numel(x);

    % Shannon entropy
    H = -sum(probabilities .* log2(probabilities));

end