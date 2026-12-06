# Sparse VAR and Multi-VAR Comparisons

**Authors:** Mihir Ranjan and Ruijie Liu  
**STAT 293 — Final Project, Fall 2026**  
University of California, Riverside

## Project Overview

This project investigates penalized estimation and forecasting
of multiple-subject time series using sparse vector
autoregressive models of order one (VAR(1)):

$$
Y_t^{(k)} = A^{(k)}Y_{t-1}^{(k)} + \epsilon_t^{(k)},
\qquad k = 1,\ldots,K.
$$

The multi-VAR framework decomposes each subject-specific
transition matrix into a shared component and an individual
deviation:

$$
A^{(k)} = A^{(0)} + \Delta^{(k)},
$$

where $A^{(0)}$ represents the shared dynamics across subjects
and $\Delta^{(k)}$ represents subject-specific deviations.

We compare four penalized estimation methods:

- **Individual LASSO:** estimates a separate sparse transition
  matrix for each subject.
- **Pooled LASSO:** estimates a common sparse transition matrix
  across all subjects.
- **Multi-VAR:** jointly estimates shared and subject-specific
  transition matrices.
- **Adaptive Multi-VAR:** incorporates coefficient-specific
  penalty weights constructed from pilot estimates.

The estimators are evaluated through Monte Carlo simulations
and an application to the FLIP intensive longitudinal diary
dataset. The objective is to investigate how sparsity, temporal
dependence, subject heterogeneity, and information sharing
affect coefficient estimation, support recovery, and
out-of-sample forecasting.

## Repository Structure

| File | Description |
|---|---|
| `setup.R` | Restores the required R package environment |
| `renv.lock` | Records package versions and dependencies |
| `package-versions.csv` | Records required package versions |
| `R/project.R` | Resolves project paths and verifies the computing environment |
| `R/00_requirements.R` | Loads the required R packages |
| `R/settings.R` | Defines simulation settings, tuning parameters, and random seeds |
| `R/generate_var_data.R` | Generates shared and subject-specific transition matrices and simulated VAR(1) observations |
| `R/regression_design.R` | Constructs lagged regression design matrices |
| `R/fit_var_models.R` | Implements individual LASSO, pooled LASSO, multi-VAR, and adaptive multi-VAR |
| `R/tune_var_models.R` | Selects penalty parameters using expanding-window validation |
| `R/simulation_metrics.R` | Calculates coefficient estimation, support recovery, and forecasting metrics |
| `R/simulation_displays.R` | Generates simulation figures |
| `R/flip_data.R` | Preprocesses the FLIP diary dataset and selects participants |
| `R/flip_evaluation.R` | Evaluates forecasting performance on the FLIP dataset |
| `R/flip_displays.R` | Generates real-data figures and tables |
| `R/display_table.R` | Formats performance tables |
| `analysis/10_fit_simulation.R` | Runs the Monte Carlo simulation |
| `analysis/11_summarize_simulation.R` | Aggregates simulation results |
| `analysis/12_simulation_figures_tables.R` | Generates simulation figures and performance tables |
| `analysis/20_fit_flip.R` | Runs the FLIP real-data analysis |
| `data/flip/` | Original and processed FLIP diary data |
| `results/simulation_summary/` | Saved simulation results, figures, and tables |
| `results/real_data_summary/` | Saved real-data results, figures, and tables |
| `FinalProj.Rproj` | RStudio project file |

## Reproducing the Reported Results

Run the commands below **from the root of the cloned repository**
in R or RStudio.

### 1. Install required packages

R 4.6.1 is recommended to match the computing environment
recorded in `renv.lock`.

Open `FinalProj.Rproj` in RStudio or manually set the working
directory to the root of the cloned repository:

```r
setwd("path/to/Sparse-VAR-and-MultiVAR-Comp")
```

Restore the required R packages:

```r
source("setup.R")
```

The setup script uses `renv` to restore the package versions
and dependencies recorded in `renv.lock`.

After installation, restart the R session and verify the
computing environment:

```r
source("R/project.R")
check_environment()
```

> **Note:** Internet access is required for the initial package
> installation. Some packages may require platform-specific
> compilation tools. Once the environment is configured, the
> analyses can be executed offline using the bundled data.

### 2. Run the Monte Carlo simulation

The simulation compares the four estimators across 18
simulation conditions with 10 Monte Carlo replications
per condition.

The baseline simulation uses the following settings:

| Parameter | Baseline Value |
|---|---:|
| Number of variables ($d$) | 20 |
| Number of subjects ($K$) | 10 |
| Time-series length ($T$) | 100 |
| Coefficient density | 0.05 |
| Shared coefficient fraction | 0.50 |
| Innovation standard deviation | 1 |
| Cross-sectional innovation correlation | 0 |
| Serial innovation correlation | 0 |
| Measurement error standard deviation | 0 |
| Target spectral radius | 0.80 |
| Burn-in period | 500 |
| Monte Carlo replications | 10 |

The remaining simulation conditions modify individual
parameters relative to the baseline to investigate their
effects on estimation and forecasting performance.

The complete experimental design is available in the
[Simulation Design](results/simulation_summary/tables/00_scenario_design.md).

To reproduce the simulation used in the report:

```r
source("analysis/10_fit_simulation.R")
source("analysis/11_summarize_simulation.R")
source("analysis/12_simulation_figures_tables.R")
```

The simulation settings, random seeds, penalty grids, and
validation parameters are defined in `R/settings.R`.

### 3. Inspect saved simulation outputs

The simulation writes the following outputs to
`results/simulation_summary/`:

- `replicate_metrics.csv` — evaluation metrics for each
  estimator, simulation condition, and Monte Carlo replication
- `summary.csv` — aggregated simulation results
- `figures/` — visualization of estimation and forecasting
  performance
- `tables/` — condition-level performance summaries

The simulation evaluates the estimators using relative
Frobenius error, one-step-ahead root mean squared forecast
error (RMSFE), sensitivity, and specificity.

The saved figures include:

- [Relative Frobenius Error](results/simulation_summary/figures/relative_frobenius.png)
- [One-Step-Ahead RMSFE](results/simulation_summary/figures/rmsfe_h1.png)
- [Sensitivity](results/simulation_summary/figures/sensitivity.png)
- [Specificity](results/simulation_summary/figures/specificity.png)

The complete numerical results are available in the
[Simulation Tables](results/simulation_summary/tables/).

If the replicate-level simulation results are already
available, the summary tables and figures can be regenerated
without refitting the models:

```r
source("analysis/11_summarize_simulation.R")
source("analysis/12_simulation_figures_tables.R")
```

> **Note:** Running the full Monte Carlo simulation will
> overwrite existing simulation results and may require
> substantial computation time.

## FLIP Real-Data Analysis

The FLIP dataset consists of intensive longitudinal diary
measurements. Our analysis uses 21 selected participants
with six diary measures observed over 82 days.

We compare the forecasting performance of individual LASSO,
pooled LASSO, multi-VAR, and adaptive multi-VAR alongside
two baseline forecasting methods:

- Training mean
- Previous-day observation (persistence)

The data are partitioned chronologically:

| Partition | Days |
|---|---|
| Initial training | 1–50 |
| Validation | 51–66 |
| Testing | 67–82 |

Penalty parameters are selected using expanding-window
validation, and forecasting performance is evaluated
on the held-out testing period.

The complete experimental design is available in the
[Real-Data Design](results/real_data_summary/tables/00_real_data_design.md).

### 1. Reproduce the real-data analysis

The original dataset is bundled with the repository:

`data/flip/0002_nestler_ts.tsv`

To reproduce the real-data analysis:

```r
source("analysis/20_fit_flip.R")
```

This script preprocesses the diary data, selects participants,
fits the four penalized VAR estimators, evaluates
one-step-ahead forecasting performance, and generates
the corresponding figures and tables.

### 2. Inspect saved real-data outputs

The analysis writes the following outputs to
`results/real_data_summary/`:

- `summary.csv` — forecasting errors and estimated mean
  network coefficients
- `figures/` — forecasting and network visualizations
- `tables/` — forecast accuracy summaries

The processed participant data are saved in:

`data/flip/selected_data.csv`

The saved figures and forecast accuracy table are available here:

- [Forecasting Performance](results/real_data_summary/figures/forecast_rmsfe.png)
- [Estimated Mean Network Coefficients](results/real_data_summary/figures/mean_network_coefficients.png)
- [Forecast Accuracy Table](results/real_data_summary/tables/01_forecast_accuracy.md)

### Data Source

The FLIP diary dataset originates from the study by
Nestler and Humberg (2022).

- [Original Study](https://doi.org/10.1007/s11336-021-09787-w)
- [openESM Data Release](https://doi.org/10.5281/zenodo.22952931)
- [Original Data Repository](https://osf.io/53scf/files/gmz7e)

The bundled dataset is distributed under the
CC BY-NC 4.0 license.

## Reproducibility

To support reproducibility across computing environments:

- Random seeds and simulation settings are specified in
  `R/settings.R`.
- Package versions and dependencies are recorded in
  `renv.lock` and `package-versions.csv`.
- The random number generators are explicitly configured
  using Mersenne-Twister, Inversion, and Rejection.
- Training, validation, and testing partitions are fixed.
- The integrity of the original FLIP dataset is verified
  using an MD5 checksum.
- Computing environment information and analysis settings
  are recorded in `sessionInfo.txt` and `run_info.rds`
  when fitting the models.

The original comparison results were generated using:

| Software | Version |
|---|---|
| R | 4.4.2 |
| Matrix | 1.7-1 |
| glmnet | 4.1-8 |
| knitr | 1.51 |

The current lockfile records a newer computing environment.
Minor numerical differences may occur across package
versions, operating systems, and numerical libraries.

## References

Basu, S., & Michailidis, G. (2015).
Regularized estimation in sparse high-dimensional time
series models.
*The Annals of Statistics, 43*(4), 1535–1567.
https://doi.org/10.1214/15-AOS1315

Fisher, Z. F., Kim, Y., Fredrickson, B. L., & Pipiras, V.
(2022). Penalized estimation and forecasting of multiple
subject intensive longitudinal data.
*Psychometrika, 87*, 403–431.
https://doi.org/10.1007/s11336-021-09825-7

Nestler, S., & Humberg, S. (2022).
A lasso and a regression tree mixed-effect model with
random effects for the level, the residual variance,
and the autocorrelation.
*Psychometrika, 87*, 506–532.
https://doi.org/10.1007/s11336-021-09787-w

openESM. (2026). Original data source.
https://osf.io/53scf/files/gmz7e