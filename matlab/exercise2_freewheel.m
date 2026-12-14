%% Exercise 2: Freewheel
% Tolerance analysis of a non-linear geometric key characteristic:
% the clamping angle Y1 of a freewheel.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'functions'));
figDir = fullfile(here, '..', 'figures');
resDir = fullfile(here, '..', 'results');
rng(42);

%% Key characteristic (clamping angle in degrees)
% From the freewheel geometry: cos(Y1) = (X1 + X2) / (X3 - X2)
KC = @(X) acosd((X(:,1) + X(:,2)) ./ (X(:,3) - X(:,2)));

% Specification limits of Y1 from the task sheet, in degrees.
% Set them here to also compute the non-conformance rate.
LSL = NaN;
USL = NaN;

% Final tolerance design [nominal, lower dev, upper dev] in mm
spec = [ 55.29   -0.04    0.04 ;          % X1
         22.86   -0.025   0.025;          % X2
        101.60   -0.04    0.04 ];         % X3

fprintf('Nominal Y1 = %.3f deg\n', KC(spec(:,1)'));

%% Worst-case method
[Su, So] = worst_case(KC, spec);
fprintf('Worst case: Y1 from %.3f to %.3f deg (TA = %.3f deg)\n', Su, So, So - Su);

%% Monte Carlo simulation
X = sample_dimensions(spec, 1e6);
Y = KC(X);
fprintf('Monte Carlo (n = 1e6): mean %.3f deg, std %.4f deg, mean +/- 3 std = [%.3f, %.3f] deg\n', ...
    mean(Y), std(Y), mean(Y) - 3 * std(Y), mean(Y) + 3 * std(Y));
if ~isnan(LSL)
    ppm = mean(Y < LSL | Y > USL) * 1e6;
    fprintf('Non-conformance rate: %.0f ppm\n', ppm);
end
plot_histogram(Y, LSL, USL, 'Freewheel clamping angle Y1, final design', ...
    'Y1 in degrees', fullfile(figDir, 'freewheel_histogram_final.png'));

%% Sensitivity analysis
S = sensitivity(KC, spec);
fprintf('Variance share, final design: %s\n', mat2str(round(S * 1000) / 1000));
plot_sensitivity(S, 'Freewheel: sensitivity, final design', ...
    fullfile(figDir, 'freewheel_sensitivity_final.png'));

% Same tolerance on every dimension: shows the effect of the geometry alone
specEqual = [spec(:,1), -0.04 * ones(3,1), 0.04 * ones(3,1)];
Seq = sensitivity(KC, specEqual);
fprintf('Variance share, equal tolerances: %s\n', mat2str(round(Seq * 1000) / 1000));
plot_sensitivity(Seq, 'Freewheel: sensitivity, all tolerances +/- 0.04 mm', ...
    fullfile(figDir, 'freewheel_sensitivity_equal_tolerances.png'));
