function S = sensitivity(KC, spec)
%SENSITIVITY Share of the KC variance caused by each dimension (sums to 1).
%   First-order (linearised) variance contribution:
%       S_i = (dKC/dX_i * sigma_i)^2 / sum_j (dKC/dX_j * sigma_j)^2
%   The gradient is taken numerically at the centre of the tolerance zones,
%   so the same function works for linear chains and non-linear geometry.
[lo, hi] = tol_limits(spec);
mu    = (lo + hi)' / 2;
sigma = (hi - lo)' / 6;
n = numel(mu);
grad = zeros(1, n);
for i = 1:n
    h = 1e-6 * max(1, abs(mu(i)));
    Xp = mu; Xp(i) = Xp(i) + h;
    Xm = mu; Xm(i) = Xm(i) - h;
    grad(i) = (KC(Xp) - KC(Xm)) / (2 * h);
end
contrib = (grad .* sigma).^2;
S = contrib / sum(contrib);
end
