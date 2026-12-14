%% Exercise 1: Pulley system
% Tolerance analysis of a linear dimension chain: worst-case analysis,
% Monte Carlo simulation, sensitivity analysis and tolerance redesign.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'functions'));
figDir = fullfile(here, '..', 'figures');
resDir = fullfile(here, '..', 'results');
rng(42);                                    % reproducible results

%% Key characteristic (gap of the pulley assembly, mm)
KC  = @(X) X(:,4) - X(:,3) - X(:,2) - X(:,1) + X(:,5) - X(:,6);
LSL = 0;                                    % mm
USL = 1;                                    % mm
maxPpm = 2700;                              % +/- 3 sigma requirement

% Initial tolerance specification [nominal, lower dev, upper dev] in mm
spec0 = [ 13   -0.05   0.05 ;               % X1
          20   -0.35   0.35 ;               % X2
          36   -0.225  0.225;               % X3
          69   -0.125  0.125;               % X4
          2.5  -0.15   0    ;               % X5
          2     0      0.1  ];              % X6

fprintf('Nominal KC = %.3f mm\n', KC(spec0(:,1)'));

%% Worst-case method
[Su, So] = worst_case(KC, spec0);
fprintf('Worst case: Su = %.2f mm, So = %.2f mm, TA = %.2f mm\n', Su, So, So - Su);
fprintf('Requirement [%g, %g] mm guaranteed: %s\n\n', LSL, USL, mat2str(Su >= LSL && So <= USL));

%% Monte Carlo: effect of sample size
reps = 10;
sizes = [1000 30000];
ppmRuns = zeros(reps, numel(sizes));
for j = 1:numel(sizes)
    for r = 1:reps
        ppmRuns(r, j) = monte_carlo(KC, spec0, sizes(j), LSL, USL);
    end
    fprintf('n = %5d: mean %5.0f ppm, range %5.0f to %5.0f ppm, std %4.0f ppm\n', ...
        sizes(j), mean(ppmRuns(:,j)), min(ppmRuns(:,j)), max(ppmRuns(:,j)), std(ppmRuns(:,j)));
end
csvwrite(fullfile(resDir, 'pulley_mc_repetitions_ppm.csv'), ppmRuns);

[ppm0, Y0] = monte_carlo(KC, spec0, 30000, LSL, USL);
plot_histogram(Y0, LSL, USL, 'Pulley KC, initial design (n = 30000)', 'KC in mm', ...
    fullfile(figDir, 'pulley_histogram_initial.png'));

%% Sensitivity analysis
S0 = sensitivity(KC, spec0);
fprintf('\nVariance share, initial design: %s\n', mat2str(round(S0 * 1000) / 1000));
plot_sensitivity(S0, 'Pulley: sensitivity, initial design', ...
    fullfile(figDir, 'pulley_sensitivity_initial.png'));

specEqual = [spec0(:,1), -0.1 * ones(6,1), 0.1 * ones(6,1)];
Seq = sensitivity(KC, specEqual);
plot_sensitivity(Seq, 'Pulley: sensitivity, all tolerances +/- 0.1 mm', ...
    fullfile(figDir, 'pulley_sensitivity_equal_tolerances.png'));

%% Tolerance redesign: tighten X2, the dominant contributor
spec1 = spec0;
spec1(2,:) = [20 -0.28 0.28];
[ppm1, Y1] = monte_carlo(KC, spec1, 1e6, LSL, USL);
fprintf('\nRedesign (X2 = 20 +/- 0.28 mm): %.0f ppm (limit %d ppm) -> %s\n', ...
    ppm1, maxPpm, mat2str(ppm1 <= maxPpm));
plot_histogram(Y1, LSL, USL, 'Pulley KC, final design', 'KC in mm', ...
    fullfile(figDir, 'pulley_histogram_final.png'));

% Analytical check: the chain is linear, so the KC is normally distributed
sig = @(s) sqrt(sum(((s(:,3) - s(:,2)) / 6).^2));
mu  = @(s) KC((s(:,1) + (s(:,2) + s(:,3)) / 2)');
pAna = @(s) (0.5 * erfc((mu(s) - LSL) / (sig(s) * sqrt(2))) + ...
             0.5 * erfc((USL - mu(s)) / (sig(s) * sqrt(2)))) * 1e6;
fprintf('Analytical: initial %.0f ppm, final %.0f ppm\n', pAna(spec0), pAna(spec1));
