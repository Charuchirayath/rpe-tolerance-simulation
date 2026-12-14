function [lo, hi] = tol_limits(spec)
%TOL_LIMITS Lower and upper limits of each dimension.
%   spec is an n-by-3 matrix [nominal, lower deviation, upper deviation],
%   e.g. 20 +/- 0.35 is [20 -0.35 0.35] and 2.5 -0.15 is [2.5 -0.15 0].
lo = spec(:,1) + spec(:,2);
hi = spec(:,1) + spec(:,3);
end
