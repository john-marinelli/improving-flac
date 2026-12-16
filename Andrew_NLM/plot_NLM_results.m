
% Load results
load('FLAC_avgResults.mat');

% Labels
label = ["Ideal Square" "Sin" "Ideal Triangle" "Triangle" "Square" ...
    "Sin Laplace" "Sin Gauss" "Triangle Laplace" "Triangle Gauss" ...
    "Ideal Triangle Laplace" "Ideal Triangle Gauss" ...
    "Square Laplace" "Square Gauss" ...
    "Ideal Square Laplace" "Ideal Square Gauss"];

%% Average Entropy Plot

figure;

bar(label, yEntropy);

legend("NLM", "LPC", "Fixed");
ylabel("Entropy (bits/sample)");
grid on;
title("NLM vs FLAC Predictors - Entropy");

%% Average Bits per Sample Plot

figure;

bar(label, y);

legend("NLM", "LPC", "Fixed");
ylabel("Avg. Compressed Bits per Sample");
grid on;
title("NLM vs FLAC Predictors - Compressed Bits");
