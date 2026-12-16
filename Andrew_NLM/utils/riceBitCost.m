function [bestBits, bestK, bitsPerSample] = riceBitCost(e, maxK, maxPartitionOrder)
% riceBitCost: Calculate minimum partitioned Rice encoding bit cost
%
% e                  : Signed integer residual vector
% maxK               : Maximum Rice parameter to test
% maxPartitionOrder  : Maximum partition order to test
% bestBits           : Minimum total encoded bits
% bestK              : Rice parameters for the best partition order
% bitsPerSample      : Average bits per residual sample

    assert(iscolumn(e), 'e must be a column vector');
    assert(all(isfinite(e)), 'Residuals must be finite');
    assert(all(e == fix(e)), 'Residuals must be integers');

    N = numel(e);

    bestBits = inf;
    bestK = [];

    % Map signed residuals to unsigned integers
    u = zeros(size(e), 'uint64');

    pos = e >= 0;
    u(pos) = uint64(e(pos)) * 2;
    u(~pos) = uint64(-int64(e(~pos))) * 2 - 1;

    % Test partition orders
    for p = 0:maxPartitionOrder

        numPartitions = 2^p;

        % Cannot have more partitions than samples
        if numPartitions > N
            break;
        end

        partitionSize = ceil(N / numPartitions);

        totalCost = 0;
        partitionKs = zeros(numPartitions, 1);

        % Optimize each partition independently
        for j = 1:numPartitions

            first = (j-1)*partitionSize + 1;
            last = min(j*partitionSize, N);

            up = u(first:last);

            costs = zeros(maxK+1, 1);

            for k = 0:maxK
                costs(k+1) = sum(double(bitshift(up, -k)) + 1 + k);
            end

            [partitionBits, idx] = min(costs);

            partitionKs(j) = idx - 1;

            % Add 4 bits for Rice parameter
            totalCost = totalCost + partitionBits + 4;

        end

        % Add coding method and partition order fields
        totalCost = totalCost + 6;

        if totalCost < bestBits
            bestBits = totalCost;
            bestK = partitionKs;
        end

    end

    bitsPerSample = bestBits / N;

end