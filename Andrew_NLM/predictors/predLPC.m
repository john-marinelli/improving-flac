function [xhat, residual,p] = predLPC(x)

    assert(iscolumn(x), 'predLPC: x must be a column vector');

    N = numel(x);
    maxOrder = min(32, N-1);

    % Cosine window
    w  = 0.5 - 0.5*cos(2*pi*(0:N-1).'/(N-1));
    xw = x .* w;

    % Calculate autocorrelation
    r = zeros(maxOrder+1, 1);

    for k = 0:maxOrder
        r(k+1) = xw(1:N-k).' * xw(1+k:N);
    end

    % Initialize
    p = 0;
    xhat = zeros(N, 1);
    residual = x;
    bestErr = mean(abs(x));

    if r(1) == 0
        return;
    end

    % Build regularized autocorrelation matrix
    R = toeplitz(r(1:maxOrder)) + 1e-9*r(1)*eye(maxOrder);

    for order = 1:maxOrder

        % Solve for LPC coefficients
        a = R(1:order, 1:order) \ r(2:order+1);

        % Construct prediction
        pred = filter([0; a], 1, x);

        % Calculate residual
        e = x(order+1:end) - round(pred(order+1:end));

        err = mean(abs(e));

        if err < bestErr
            bestErr = err;
            p = order;

            xhat = [nan(order,1); round(pred(order+1:end))];
            residual = [nan(order,1); e];
        end
    end

end