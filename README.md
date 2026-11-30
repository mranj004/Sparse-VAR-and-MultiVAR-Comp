# Sparse VAR and multi-VAR comparisons

The project compares individual LASSO, pooled LASSO, multi-VAR and adaptive multi-VAR in simulations and in the FLIP diary data.

## Set up on another computer

1. Copy or clone the entire project, including `R/`, `analysis/`, `tests/`, `data/`, `results/`, `renv.lock`, `package-versions.csv`, `setup.R`, and `run.R`. Keep the folder structure. No paths contain the original computer's username. The old `dataset/` folder is not needed.
2. Install **R 4.6.1**, the version recorded in `renv.lock`, for the closest match to this revision. Add `Rscript` to your PATH or use its full installed path. RStudio is optional; open `FinalProj.Rproj` to disable workspace restoration. Do not load the old `.RData` or `.Rhistory` files.
3. Open a terminal in the project folder and run:

   ```sh
   Rscript --vanilla setup.R
   Rscript --vanilla run.R check
   Rscript --vanilla run.R var
   ```

`setup.R` uses renv to restore the exact analysis package versions and their dependencies from `renv.lock` into `.library/`, with separate libraries for each R version and operating system. Internet access to CRAN is required for setup; analyses use bundled data and run offline afterward. Some archived packages may require compilation: install the matching Rtools on Windows, Xcode command-line tools and a Fortran compiler on macOS, or C/C++/Fortran build tools on Linux if requested by installation errors. Never copy `.library/`, `.bootstrap/`, or `.renv/` to a different computer; recreate them with setup.

`run.R check` verifies package versions, the input checksum, participant selection, repeatable simulation/fitting, all four estimators, both VAR modes, and PNG creation using a small example. It does not run the full simulation. The runner also works with an absolute path to `run.R` from another working directory. The individual scripts below should be run from the project root.

## Individual and pooled VAR(1)

```sh
Rscript --vanilla run.R var
```

This runs every code chunk in `R/004_RunVAR.Rmd` without requiring Pandoc. Outputs go to `result_VAR_1/`: fitted results in `var_results.rds`, CSV metrics/predictions/tuning/coefficients, five ggplot PNGs in `figures/`, and session/settings metadata. Running again replaces those generated outputs.

For an HTML report, use **Knit** on `R/004_RunVAR.Rmd` in RStudio, or install Pandoc on PATH (or set `RSTUDIO_PANDOC` to its containing folder) and run:

```sh
Rscript --vanilla run.R report
```

The report is saved as `result_VAR_1/004_RunVAR.html`. Pandoc is only required for HTML, not for model fitting or PNGs.

## Reproducibility details

- `renv.lock` and `package-versions.csv` capture this revision's installed environment, including transitive dependencies. The runner refuses mismatched package versions rather than silently using different solvers. renv restores packages, not R or Pandoc.
- The canonical input is `data/flip/0002_nestler_ts.tsv`, with MD5 `c4813c952158dbf154b980b88e822052`, matching the bundled `zenodo_record.json`. `.gitattributes` preserves its bytes on checkout. Keep the data citation and license metadata with the dataset.
- Simulation settings and seeds are in `R/settings.R`. The random number generators are explicitly fixed to Mersenne-Twister, Inversion, and Rejection. The VAR fits are deterministic and use the same training/validation/test split on every run.
- Fitting tasks save `sessionInfo.txt` and `run_info.rds` beside their results, recording settings, the input checksum, and RNG configuration. Small floating-point differences can still occur across operating systems and BLAS implementations.
- The pre-existing comparison results were originally produced with R 4.4.2, Matrix 1.7-1, and glmnet 4.1-8; tables used knitr 1.51. The new lockfile captures the current environment, not that historical environment. Recomputed values may therefore differ slightly from archived outputs.

## Simulation

The full [simulation design](results/simulation_summary/tables/00_scenario_design.md) contains the seed, replication count, tuning grid, validation origins, burn-in and support threshold. The design table lists the conditions and explains each column. 

To **view the results**, open `results/simulation_summary/` and browse the `figures/` and `tables/` folders.

To **recompute all simulation results**, run `Rscript --vanilla run.R simulation`. This is the full 18-condition, 10-replication study and can take substantially longer than the smoke test. To run its stages separately from the project root:

```sh
Rscript --vanilla analysis/10_fit_simulation.R
Rscript --vanilla analysis/11_summarize_simulation.R
Rscript --vanilla analysis/12_simulation_figures_tables.R
```

The scripts are in the `analysis/` folder. The simulation outputs are in the `results/simulation_summary/` folder.

| Script | Input | Output |
|---|---|---|
| `10_fit_simulation.R`  | Settings and scenario design | A full simulation refit and the file `replicate_metrics.csv` that records the results of each run.|
| `11_summarize_simulation.R` | Replicate metrics and scenario design | The evaluation summary file `summary.csv`. |
| `12_simulation_figures_tables.R` | Scenario design and saved summary | Four figures in `figures/` and six performance tables in `tables/`. |

## FLIP real data

The full [FLIP real-data design](results/real_data_summary/tables/00_real_data_design.md) explains how the 21 participants were selected, how the six diary measures were centered, and how the four VAR models and two baselines were evaluated. The design table lists the training, validation and test days.

To **view the results**, open `results/real_data_summary/` and browse the `figures/` and `tables/` folders.

To **reproduce the results**, run

```sh
Rscript --vanilla run.R flip
```

The script is in the `analysis/` folder. The forecast and network results are in the `results/real_data_summary/` folder.

| Script | Input | Output |
|---|---|---|
| `20_fit_flip.R` | FLIP data (`data/flip/0002_nestler_ts.tsv`) and analysis settings. [Original study](https://doi.org/10.1007/s11336-021-09787-w) · [openESM data release, CC BY-NC 4.0](https://doi.org/10.5281/zenodo.22952931) | Selected participant data in `data/flip/selected_data.csv`, forecast errors and mean network coefficients in `summary.csv`, two figures in `figures/`, and one forecast accuracy table in `tables/`. |

## Function files

| Files | Role |
|---|---|
| `R/project.R`, `R/00_requirements.R`, `R/settings.R` | Resolve project paths, load packages, verify inputs, and define study settings and labels. |
| `R/generate_var_data.R` | Generate shared and subject-specific coefficients, innovations and observed series. |
| `R/regression_design.R`, `R/fit_var_models.R`, `R/tune_var_models.R` | Make lagged designs, fit the estimators and select penalties by expanding-window validation. |
| `R/simulation_metrics.R` | Compute coefficient recovery, support and forecast errors, and Monte Carlo summaries. |
| `R/flip_data.R`, `R/flip_evaluation.R` | Read the diary, select complete participants and score one-step forecasts. |
| `R/simulation_displays.R`, `R/flip_displays.R`, `R/display_table.R` | Plot results and format display tables for scripts 12 and 20. |

## References

Basu, S., & Michailidis, G. (2015). Regularized estimation in sparse high-dimensional time series models. *The Annals of Statistics, 43*(4), 1535–1567. [https://doi.org/10.1214/15-AOS1315](https://doi.org/10.1214/15-AOS1315)

Fisher, Z. F., Kim, Y., Fredrickson, B. L., & Pipiras, V. (2022). Penalized estimation and forecasting of multiple subject intensive longitudinal data. *Psychometrika, 87*, 403–431. [https://doi.org/10.1007/s11336-021-09825-7](https://doi.org/10.1007/s11336-021-09825-7)

Nestler, S., & Humberg, S. (2022). A lasso and a regression tree mixed-effect model with random effects for the level, the residual variance, and the autocorrelation. *Psychometrika, 87*, 506–532. [https://doi.org/10.1007/s11336-021-09787-w](https://doi.org/10.1007/s11336-021-09787-w)

openESM. (2026). Original data source. [https://osf.io/53scf/files/gmz7e](https://osf.io/53scf/files/gmz7e)
