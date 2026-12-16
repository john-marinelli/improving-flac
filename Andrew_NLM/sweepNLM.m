clear all; close all;
root = fileparts(mfilename('fullpath'));

addpath(fullfile(root, 'utils'), ...
    fullfile(root, 'predictors'), ...
    fullfile(root, 'metrics'), ...
    fullfile(root, 'data'));

file = 'twinkle_ideal_square.wav';
N = 65536;
N = 4096;
max_blocks = 999;
max_rice = 15;
max_partition = 12;

[x, fs] = loadAudio(fullfile(root, 'data', file));
x = x(:, 1);

% SNR = 0; % Desired signal-to-noise ratio in dB
% rng(1);
% noise = randn(size(x));
% noise = noise / rms(noise) * rms(x) * 10^(-SNR/20);
% 
% x_noisy = x + noise;
% x_noisy = round(x_noisy);
% 
% x = x_noisy;

blocks = splitBlocks(x(:,1), N);
n_blocks = min(max_blocks,numel(blocks));

K_values = [2 3 4 5 6 7 8 16 32 64]; % length of neighborhoods
M_values = [1 2 4 6 8 16 32 64 128]; % patches to check
h_values = [ 0.1, 0.3, 1, 3, 10, 30, 100, 300, 1000, 3000,10000,30000]; % weighting factor

% K_values = [3 10 ]; % length of neighborhoods
% M_values = [1 2 ]; % patches to check
% h_values = [ 0.1, 0.3, 1, 3, 10, 30, 100, 300, 1000, 3000]; % weighting factor
K_values = [5  ]; % length of neighborhoods
M_values = [2 ]; % patches to check
h_values = [1]; % weighting factor

bestBits = Inf(1,n_blocks);
bestEntropy = zeros(1, n_blocks);
besth = zeros(1, n_blocks);
bestK = zeros(1, n_blocks);
bestM = zeros(1,n_blocks);
beste = zeros(N,n_blocks-1);
bestxhat = zeros(N,n_blocks-1);
iterations = length(K_values) * length(h_values) * length(M_values) * n_blocks;
iter = 0;

for b = 1:n_blocks
    for M_ind = 1:length(M_values)
    for K_ind = 1:length(K_values)
    for h_ind=1:length(h_values)
        blk = blocks{b};
        [xhatNLM, eNLM, pNLM] = predNLM_optimized(blk, K_values(K_ind), M_values(M_ind), h_values(h_ind));
        numSamples = sum(isnan(x));
        fulle = eNLM;
        eNLM = eNLM(~isnan(eNLM));
    
        % Find optimal Rice parameter for NLM predictor
        [bestBitsNLM, bestKNLM, bestBitsPerSampleNLM] = riceBitCost(eNLM, max_rice,max_partition);
        if isnan(bestBitsNLM) || isnan(bestBitsPerSampleNLM)
            continue
        end
    
        bitsNLM = bestBitsNLM + 16*pNLM;
    
        if bitsNLM < bestBits(b)
            bestBits(b) = bitsNLM;
            bestEntropy(b) = calcEntropy(eNLM);
            besth(b) = h_values(h_ind);
            bestK(b) = K_values(K_ind);
            bestM(b) = M_values(M_ind);
            if b~=n_blocks
            beste(:,b) = fulle;
            bestxhat(:,b) = xhatNLM;
            else
                laste = fulle;
                lastxhat = xhatNLM;
            end
        
        end
        iter = iter + 1;
        if mod(iter,10)==0
            fprintf('%9.0f/%9.0f\n', iter,iterations);
        end
    end
    end
    end


end

totalBits = sum(bestBits);
totalSamples = length([bestxhat(:);lastxhat(:)]);
avgBitsPerSample = totalBits/totalSamples;
alle = [beste(:);laste(:)];
avgEntropy = calcEntropy(alle(~isnan(alle)));

% Display results
fprintf('\n--- Rice Coding Results ---\n');
fprintf('Method       Bits      Avg Bits/Sample    Avg Entropy\n');
fprintf('NLM          %9.0f   %9.4f   %9.4f\n', totalBits, avgBitsPerSample,avgEntropy);
% disp(bestK)
% disp(bestM)
% disp(besth)