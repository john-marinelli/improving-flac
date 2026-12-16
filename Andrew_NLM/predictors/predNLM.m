function [xhat, residual, pCount] = predNLM(x, K, M, h)
% predNLM: 1D non-local means predictor for lossless audio compression
% second implementation changing to use all previous neighbors
%
% x        : integer-valued input signal (column vector)
% K        : patch length
% M        : number of patches in prediction
% h        : weight decay parameter
%
% xhat     : predicted signal
% residual : prediction error

assert(iscolumn(x), 'NonLocalMeans: x must be a column vector');
N = numel(x);

R_max = N-(K+1);

xhat = zeros(N,1);
residual = zeros(N,1);
SAD = NaN(R_max,1);

pCount = 0;
pCount = pCount + K + 1; % NAN values in preds
pCount = pCount + 3; % number of parameters

for n=1:N
    % Initialization
    if n <= K + 1
        xhat(n) = 0;
        residual(n) = nan;
        continue;
    end
    % Number of available reference samples
    r = n-(K+1);

    % Number of patches in prediction
    m = min(r,M);

    % Current neighborhood
    Pi = x(n-K:n-1);
    for j = 1:r
        % Reference neighborhood
        Pj = x(n-j-K:n-j-1);
        SAD(j) = norm(Pi-Pj, 1)/K;
    end

    % get m closest patches
    [smallestSAD, indices] = mink(SAD(1:r), m);

    % Normalize distances
    D = smallestSAD - min(smallestSAD);
    
    % Calculate weights
    w = exp(-smallestSAD/h);

    % reference samples
    refSamples = x(n-indices);

    % Calculate prediction
    valid = w > 0;

    if any(valid)
        w_valid = w(valid);
        refSamples_valid = refSamples(valid);
    
        xhat(n) = round(sum(w_valid .* refSamples_valid) / sum(w_valid));
    else
        xhat(n) = 0;
    end

    % Calculate residual
    residual(n) = x(n) - xhat(n);
end
end