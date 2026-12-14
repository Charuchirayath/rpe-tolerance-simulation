# Tolerance Simulation: Pulley System and Freewheel

Worst-case analysis, Monte Carlo simulation, sensitivity analysis and tolerance redesign for two mechanical assemblies, written in MATLAB.

This project was completed as part of the laboratory course **Computer-aided Product Design Methods (RPE)** in the M.Sc. Electromobility (ACES) program at Friedrich-Alexander-Universität Erlangen-Nürnberg, 2026. The code in this repository is a clean, self-contained reimplementation of the lab work; it reproduces the results of the original submission.

## Key results

**Pulley system (linear dimension chain).** The initial tolerances fail the requirement of 0 to 1 mm with at most 2,700 ppm non-conformance (±3σ). Worst-case analysis gives −0.50 to 1.25 mm, and Monte Carlo simulation gives about 5,900 ppm. Sensitivity analysis shows that X2 causes 61% of the variance. Tightening only X2 from ±0.35 mm to ±0.28 mm brings the rate down to about 2,150 ppm, which meets the requirement without touching the other five dimensions.

**Freewheel (non-linear geometry).** The clamping angle depends on the dimensions through an arccos relation. With equal tolerances on all three dimensions, X2 still causes two thirds of the variance, because it appears in both the numerator and the denominator. In a linear chain, equal tolerances give equal contributions; here, the geometry alone decides which dimension matters most.

| | Initial design | Final design |
|---|---|---|
| Pulley: worst-case range | −0.50 to 1.25 mm | |
| Pulley: non-conformance rate | about 5,900 ppm | 2,158 ppm (n = 10⁶) |
| Pulley: requirement ≤ 2,700 ppm met | No | **Yes** |
| Freewheel: nominal angle | | 7.02° |
| Freewheel: mean ± 3σ | | 6.57° to 7.47° |

## Exercise 1: Pulley system

**Key characteristic.** The gap of the assembly is a linear chain of six dimensions:

```
KC = X4 − X3 − X2 − X1 + X5 − X6
```

| Dimension | Initial | Final |
|---|---|---|
| X1 | 13 ± 0.05 | 13 ± 0.05 |
| X2 | 20 ± 0.35 | **20 ± 0.28** |
| X3 | 36 ± 0.225 | 36 ± 0.225 |
| X4 | 69 ± 0.125 | 69 ± 0.125 |
| X5 | 2.5 −0.15 | 2.5 −0.15 |
| X6 | 2 +0.1 | 2 +0.1 |

**Worst-case method.** Assuming every dimension sits at its most unfavourable limit at the same time gives Su = −0.50 mm and So = 1.25 mm (TA = 1.75 mm), outside the limits of 0 and 1 mm. This method is very conservative: the probability that all six dimensions hit their limits together is practically zero, so designing to it leads to unnecessarily tight and expensive tolerances.

**Monte Carlo simulation and sample size.** Each dimension is modelled as normally distributed with its tolerance zone equal to ±3σ. Ten repetitions at two sample sizes:

| Sample size | Mean | Range over 10 runs | Std. dev. |
|---|---|---|---|
| n = 1,000 | 5,300 ppm | 3,000 to 8,000 ppm | 1,567 ppm |
| n = 30,000 | 5,720 ppm | 4,733 to 6,600 ppm | 578 ppm |

With n = 1,000, only about six failing parts are expected per run, so the estimate jumps in steps of 1,000 ppm. n = 30,000 is a sensible minimum for a stable estimate at this failure level, and the final check here uses n = 10⁶.

![Pulley KC histogram, initial design](figures/pulley_histogram_initial.png)

**Sensitivity analysis.** The share of the KC variance caused by each dimension:

![Pulley sensitivity, initial design](figures/pulley_sensitivity_initial.png)

**Redesign.** X2 has both the widest tolerance and the largest share, so it is the most effective place to tighten. ±0.28 mm is enough to reach about 2,150 ppm, confirmed both by simulation and by the analytical normal distribution (the chain is linear, so the KC is exactly normal).

![Pulley KC histogram, final design](figures/pulley_histogram_final.png)

## Exercise 2: Freewheel

**Key characteristic.** From the freewheel geometry, the clamping angle Y1 follows from

```
cos(Y1) = (X1 + X2) / (X3 − X2)      →      Y1 = arccos((X1 + X2) / (X3 − X2))
```

Final tolerances: X1 = 55.29 ± 0.04 mm, X2 = 22.86 ± 0.025 mm, X3 = 101.60 ± 0.04 mm.

**Why the sensitivity differs from the pulley.** With the same tolerance on every dimension, the pulley gives each dimension exactly the same share, because every term in the chain has a coefficient of ±1. The freewheel does not: X2 increases the numerator and decreases the denominator at the same time, so its partial derivative is about twice that of X1 or X3 and its variance share about four times larger.

<p float="left">
  <img src="figures/pulley_sensitivity_equal_tolerances.png" width="49%" />
  <img src="figures/freewheel_sensitivity_equal_tolerances.png" width="49%" />
</p>

![Freewheel angle histogram, final design](figures/freewheel_histogram_final.png)

## Repository structure

```
├── matlab/
│   ├── run_all.m                 runs both exercises
│   ├── exercise1_pulley.m
│   ├── exercise2_freewheel.m
│   └── functions/
│       ├── tol_limits.m          tolerance zones from [nominal, lower dev, upper dev]
│       ├── worst_case.m          arithmetic analysis over all tolerance corners
│       ├── sample_dimensions.m   normal sampling, tolerance zone = ±3σ
│       ├── monte_carlo.m         non-conformance rate in ppm
│       ├── sensitivity.m         first-order variance shares (numerical gradient)
│       ├── plot_histogram.m
│       └── plot_sensitivity.m
├── figures/                      generated plots
├── results/                      generated tables
└── lab-submission-figures/       plots from the original lab submission
```

## How to run

In MATLAB (no toolboxes required) or GNU Octave:

```matlab
cd matlab
run_all
```

The random seed is fixed (`rng(42)`), so the numbers above are reproducible. `results/pulley_mc_repetitions_ppm.csv` holds the ten repetitions (rows) for n = 1,000 and n = 30,000 (columns).

## Notes

- The sensitivity index here is the first-order share of the KC variance, which sums to 1. The course tool used a different normalisation (its bars for the pulley read about 0.37 for X2), so the bar heights differ from the plots in `lab-submission-figures/`, but the ranking of the dimensions is the same.
- The angle specification for the freewheel is not included. Set `LSL` and `USL` in `exercise2_freewheel.m` to also compute its non-conformance rate.

## Tools

MATLAB / GNU Octave
