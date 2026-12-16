function [xhat, residual, pCount] = predNLM_optimized(x, K, M, h)

assert(iscolumn(x), 'predNLM: x must be a column vector');
N = numel(x);

xhat = zeros(N,1);
residual = nan(N,1);

pCount = K + 1 + 3;

xd = double(x);

% Each row contains a consecutive length-K patch
Patches = hankel(xd(1:K), xd(K:end)).';

for n = K+2:N

    r = n-(K+1);
    m = min(r,M);

    % Current patch
    Pi = xd(n-K:n-1);

    % Reference patches, ordered by original reference offset j
    refRows = (n-K-1:-1:n-K-r).';

    % Calculate SAD exactly as in original implementation
    SAD = sum(abs(Patches(refRows,:) - Pi.'), 2);

    % Get m closest patches
    [smallestSAD, indices] = mink(SAD, m);

    % Preserve original distance scaling
    smallestSAD = smallestSAD / K;
%     disp(min(smallestSAD))
    % exactMatches = find(SAD(1:r) == 0);
    % matchingSamples = length(exactMatches);
    % exactValues = x(n-exactMatches);
    % fprintf('match = %d\n', matchingSamples);

    % Normalize distances
    D = smallestSAD - min(smallestSAD);

    % Calculate weights
    w = exp(-D/h);
    % disp(w');
    % disp(exactValues')
    % if ~isfinite(sum(w)) || sum(w) == 0
    % fprintf('Invalid weight sum at n = %d\n', n);
    % end

    % Reference samples
    refSamples = xd(n-indices);

    % Calculate prediction
    valid = w > 0;

    if any(valid)
        w_valid = w(valid);
        refSamples_valid = refSamples(valid);
    
        xhat(n) = round(sum(w_valid .* refSamples_valid) / sum(w_valid));
    else
        xhat(n) = 0;
    end

    % disp(xhat(n));
    % disp(n);

    % % Prediction
    % xhat(n) = round(sum(w .* refSamples) / sum(w));

    % Residual
    residual(n) = xd(n) - xhat(n);

    if ~isfinite(xhat(n)) || ~isfinite(residual(n))
        fprintf('Invalid prediction at n = %d\n', n);
    end

end
end