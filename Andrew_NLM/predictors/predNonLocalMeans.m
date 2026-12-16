function [xhat, residual] = predNonLocalMeans(x, K, a, R, h)
% predNLM: 1D non-local means predictor for lossless audio compression
%
% x        : integer-valued input signal (column vector)
% K        : patch length
% a        : weight scaling parameter
% R        : number of reference samples
% h        : weight decay parameter
%
% xhat     : predicted signal
% residual : prediction error

a_max = 2^(31-2-16); % assuming 16 bit depth
assert(iscolumn(x), 'NonLocalMeans: x must be a column vector');
assert(a<=a_max, 'a cannot exceed a_max');
N = numel(x);

xhat = zeros(N,1);
residual = zeros(N,1);
SAD = NaN(R,1);

for n=1:N
    % Initialization
    if n <= K + 1
        xhat(n) = 0;
        residual(n) = x(n);
        continue;
    end
    % Number of available reference samples
    r = min(R,n-(K+1));

    % Current neighborhood
    Pi = x(n-K:n-1);
    for j = 1:r
        % Reference neighborhood
        Pj = x(n-j-K:n-j-1);
        SAD(j) = sum(abs(Pi-Pj));
    end

    % calculate weights
    w = round(a*2.^(-SAD(1:r)/h));

    % Reference center samples
    referenceSamples = double(x(n-(1:r)));

    % Calculate prediction
    if sum(w) == 0
        xhat(n) = 0;
    else
        xhat(n) = round(sum(w .* referenceSamples) / sum(w));
    end

    % Calculate residual
    residual(n) = x(n) - xhat(n);
end
end