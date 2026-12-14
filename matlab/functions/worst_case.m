function [Su, So] = worst_case(KC, spec)
%WORST_CASE Arithmetic (worst-case) tolerance analysis.
%   Evaluates the key characteristic at every corner of the tolerance box and
%   returns its lowest (Su) and highest (So) value. Exact for monotonic KCs.
[lo, hi] = tol_limits(spec);
n = numel(lo);
corners = dec2bin(0:2^n-1) - '0';            % every lo/hi combination
X = repmat(lo', 2^n, 1) + corners .* repmat((hi - lo)', 2^n, 1);
Y = KC(X);
Su = min(Y);
So = max(Y);
end
