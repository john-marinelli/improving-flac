root = fileparts(mfilename('fullpath'));

addpath(fullfile(root, 'utils'), ...
    fullfile(root, 'predictors'), ...
    fullfile(root, 'metrics'), ...
    fullfile(root, 'data'));

file = 'twinkle_ideal_square.wav';
N = 65536;
N = 4096;
max_blocks = 1000;
max_rice = 15;
max_partition = 10;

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

alleF = [];
alleLPC = [];

entropyX = zeros(1, n_blocks);
bitsX = zeros(1, n_blocks);
bitsPerSampleX = zeros(1, n_blocks);

entropyF = zeros(1, n_blocks);
bitsF = zeros(1, n_blocks);
bitsPerSampleF = zeros(1, n_blocks);

entropyLPC = zeros(1, n_blocks);
bitsLPC = zeros(1, n_blocks);
bitsPerSampleLPC = zeros(1, n_blocks);

for b = 1:n_blocks
    blk = blocks{b};
    [xhatF, eF,pF] = predFixed(blk);
    eF = eF(~isnan(eF));
    alleF = [alleF(:); eF(:)];

    [xhatLPC, eLPC,pLPC] = predLPC(blk);
    eLPC = eLPC(~isnan(eLPC));
    alleLPC = [alleLPC(:); eLPC(:)];
    % [xhatNLM, eNLM] = predNonLocalMeans(blk,4,255,4,2);
    
    % Find optimal Rice parameter for raw audio (no prediction)
    [bestBitsX, bestKX, bestBitsPerSampleX] = riceBitCost(blk, max_rice, max_partition);
    
    entropyX(b) = calcEntropy(blk);
    bitsX(b) = bestBitsX;
    bitsPerSampleX(b) = bestBitsPerSampleX;

    % Find optimal Rice parameter for fixed predictor
    [bestBitsF, bestKF, bestBitsPerSampleF] = riceBitCost(eF, max_rice, max_partition);
    
    entropyF(b) = calcEntropy(eF);
    bitsF(b) = bestBitsF+ 16*pF;
    bitsPerSampleF(b) = bestBitsPerSampleF+ 16*pF/N;

    % Find optimal Rice parameter for LPC predictor
    [bestBitsLPC, bestKLPC, bestBitsPerSampleLPC] = riceBitCost(eLPC, max_rice, max_partition);
    
    entropyLPC(b) = calcEntropy(eLPC);
    bitsLPC(b) = bestBitsLPC+ 16*pLPC;
    bitsPerSampleLPC(b) = bestBitsPerSampleLPC+ 16*pLPC/N;

    % Find optimal Rice parameter for NLM predictor
    % [bestBitsNLM, bestKNLM, bestBitsPerSampleNLM] = riceBitCost(eNLM, max_rice, max_partition);
    % 
    % entropyNLM(b) = calcEntropy(eNLM);
    % bitsNLM(b) = bestBitsNLM;
    % bitsPerSampleNLM(b) = bestBitsPerSampleNLM;
end

% Maximum total bits across blocks
maxBitsX   = sum(bitsX);
maxBitsF   = sum(bitsF);
maxBitsLPC = sum(bitsLPC);
% maxBitsNLM = sum(bitsNLM);

% Average bits per sample
avgBitsPerSampleX   = maxBitsX/length(vertcat(blocks{1:n_blocks}));
avgBitsPerSampleF   = maxBitsF/length(vertcat(blocks{1:n_blocks}));
avgBitsPerSampleLPC = maxBitsLPC/length(vertcat(blocks{1:n_blocks}));

% Average Entropy 
avgEntropyX = calcEntropy(x);
avgEntropyF = calcEntropy(alleF);
avgEntropyLPC = calcEntropy(alleLPC);

% Display results
fprintf('\n--- Rice Coding Results ---\n');
fprintf('Method       Bits     Avg Bits/Sample    Avg Entropy\n');
fprintf('Raw          %9.0f   %9.4f   %9.4f\n', maxBitsX, avgBitsPerSampleX,avgEntropyX);
fprintf('Fixed        %9.0f   %9.4f   %9.4f\n', maxBitsF, avgBitsPerSampleF,avgEntropyF);
fprintf('LPC          %9.0f   %9.4f   %9.4f\n', maxBitsLPC, avgBitsPerSampleLPC,avgEntropyLPC);