The main program runs our implementation of FLAC and produces bits and entropy values

In predictors, predNonLocalMeans.m is the old version of SWP. It is replaced by the predNLM.m, then the execution speed was optimized with vectorized operations in predNLM_optimized.m

The Sweep NLM runs the non-local means final implementation, allowing parameter and block control. The best parameters were found for a single block.
Then the whole signal was compressed with those parameters. Otherwise, the computation would be too long.

The best results from testing for each sample audio ae saved as .mat files for the NLM method. 

Compile_Results.m loads each .mat file and runs the FLAC method to save bits and entropy in FLAC_avgResults.mat.

The plot_NLM_results.m script plots the entropy and bits from the FLAC_avgResults.mat.