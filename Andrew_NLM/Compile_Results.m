
root = fileparts(mfilename('fullpath'));

addpath(fullfile(root, 'utils'), ...
    fullfile(root, 'predictors'), ...
    fullfile(root, 'metrics'), ...
    fullfile(root, 'data'));

files = {
    'twinkle_ideal_square.wav'
    'twinkle_sin.wav'
    'twinkle_ideal_triangle.wav'
    'twinkle_triangle.wav'
    'twinkle_square.wav'
    'twinkle_sin_laplace.wav'
    'twinkle_sin_gauss.wav'
    'twinkle_triangle_laplace.wav'
    'twinkle_triangle_gauss.wav'
    'twinkle_ideal_triangle_laplace.wav'
    'twinkle_ideal_triangle_gauss.wav'
    'twinkle_square_laplace.wav'
    'twinkle_square_gauss.wav'
    'twinkle_ideal_square_laplace.wav'
    'twinkle_ideal_square_gauss.wav'
};

nlmFiles = {
    'twinkle_ideal_square.mat'
    'twinkle_sin.mat'
    'twinkle_ideal_triangle.mat'
    'twinkle_triangle.mat'
    'twinkle_square.mat'
    'twinkle_sin_laplace.mat'
    'twinkle_sin_gauss.mat'
    'twinkle_triangle_laplace.mat'
    'twinkle_triangle_gauss.mat'
    'twinkle_ideal_triangle_laplace.mat'
    'twinkle_ideal_triangle_gauss.mat'
    'twinkle_square_laplace.mat'
    'twinkle_square_gauss.mat'
    'twinkle_ideal_square_laplace.mat'
    'twinkle_ideal_square_gauss.mat'
};

% Configuration
N = 4096;
max_blocks = 1000;
max_rice = 15;
max_partition = 10;

% Initialize results
avgEntropyNLM = zeros(length(files), 1);
avgEntropyF = zeros(length(files), 1);
avgEntropyLPC = zeros(length(files), 1);

avgBitsPerSampleNLM = zeros(length(files), 1);
avgBitsPerSampleF = zeros(length(files), 1);
avgBitsPerSampleLPC = zeros(length(files), 1);

for f = 1:length(files)

    fprintf('\nProcessing %s\n', files{f});

    %% Load audio
    [x, fs] = loadAudio(fullfile(root, 'data', files{f}));
    x = x(:, 1);

    %% Split into blocks
    blocks = splitBlocks(x, N);
    n_blocks = min(max_blocks, numel(blocks));

    alleF = [];
    alleLPC = [];

    bitsF = zeros(1, n_blocks);
    bitsLPC = zeros(1, n_blocks);

    %% Process blocks
    for b = 1:n_blocks

        blk = blocks{b};

        % Fixed predictor
        [xhatF, eF, pF] = predFixed(blk);
        eF = eF(~isnan(eF));

        alleF = [alleF(:); eF(:)];

        [bestBitsF, bestKF, bestBitsPerSampleF] = ...
            riceBitCost(eF, max_rice, max_partition);

        bitsF(b) = bestBitsF + 16*pF;

        % LPC predictor
        [xhatLPC, eLPC, pLPC] = predLPC(blk);
        eLPC = eLPC(~isnan(eLPC));

        alleLPC = [alleLPC(:); eLPC(:)];

        [bestBitsLPC, bestKLPC, bestBitsPerSampleLPC] = ...
            riceBitCost(eLPC, max_rice, max_partition);

        bitsLPC(b) = bestBitsLPC + 16*pLPC;

    end

    %% Calculate bits per sample
    totalSamples = length(vertcat(blocks{1:n_blocks}));

    avgBitsPerSampleF(f) = sum(bitsF) / totalSamples;
    avgBitsPerSampleLPC(f) = sum(bitsLPC) / totalSamples;

    %% Calculate entropy
    avgEntropyF(f) = calcEntropy(alleF);
    avgEntropyLPC(f) = calcEntropy(alleLPC);

    %% Load NLM results
    nlmData = load(nlmFiles{f}, ...
        'avgBitsPerSample', 'avgEntropy');

    avgBitsPerSampleNLM(f) = nlmData.avgBitsPerSample;
    avgEntropyNLM(f) = nlmData.avgEntropy;

    %% Display results
    fprintf('\n--- Results for %s ---\n', files{f});
    fprintf('Method       Bits/Sample    Avg Entropy\n');
    fprintf('NLM          %10.4f    %10.4f\n', ...
        avgBitsPerSampleNLM(f), avgEntropyNLM(f));
    fprintf('Fixed        %10.4f    %10.4f\n', ...
        avgBitsPerSampleF(f), avgEntropyF(f));
    fprintf('LPC          %10.4f    %10.4f\n', ...
        avgBitsPerSampleLPC(f), avgEntropyLPC(f));

end

%% Display final vectors

disp('Average Entropy - NLM:')
disp(avgEntropyNLM.')

disp('Average Entropy - Fixed:')
disp(avgEntropyF.')

disp('Average Entropy - LPC:')
disp(avgEntropyLPC.')

disp('Average Bits/Sample - NLM:')
disp(avgBitsPerSampleNLM.')

disp('Average Bits/Sample - Fixed:')
disp(avgBitsPerSampleF.')

disp('Average Bits/Sample - LPC:')
disp(avgBitsPerSampleLPC.')

%% Construct comparison matrices

% Column order: NLM, LPC, Fixed
y = [avgBitsPerSampleNLM, ...
     avgBitsPerSampleLPC, ...
     avgBitsPerSampleF];

yEntropy = [avgEntropyNLM, ...
            avgEntropyLPC, ...
            avgEntropyF];

%% Save results

save('FLAC_avgResults.mat', ...
    'avgEntropyNLM', 'avgEntropyF', 'avgEntropyLPC', ...
    'avgBitsPerSampleNLM', ...
    'avgBitsPerSampleF', 'avgBitsPerSampleLPC', ...
    'y', 'yEntropy');

fprintf('\nResults saved to FLAC_avgResults.mat\n');
