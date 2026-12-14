function [ppm, Y] = monte_carlo(KC, spec, n, LSL, USL)
%MONTE_CARLO Statistical tolerance analysis by Monte Carlo simulation.
%   Returns the non-conformance rate in ppm (parts per million outside
%   [LSL, USL]) and the simulated key characteristic values Y.
X = sample_dimensions(spec, n);
Y = KC(X);
ppm = mean(Y < LSL | Y > USL) * 1e6;
end
