function X = sample_dimensions(spec, n)
%SAMPLE_DIMENSIONS Draw n random parts for Monte Carlo simulation.
%   Each dimension is normally distributed, centred in its tolerance zone,
%   with the tolerance zone equal to +/- 3 sigma (99.73 % of parts inside).
[lo, hi] = tol_limits(spec);
mu    = (lo + hi)' / 2;
sigma = (hi - lo)' / 6;
X = repmat(mu, n, 1) + randn(n, numel(mu)) .* repmat(sigma, n, 1);
end
