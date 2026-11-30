**FLIP real-data design**

### Participants and measurements

The FLIP diary data (`data/flip/0002_nestler_ts.tsv`) contains 85 participants. The analysis includes the 21 with exactly one record on every day from 1 through 82 and finite values for all 6 measures (1722 participant-days).

The daily measures are `sociable`, `creative`, `friendly`, `organised`, `self_esteem`, `nervous`.

### Models and penalty selection

- **Predictors and centering.** Each VAR(1) uses all of the previous day's measures to predict each next-day measure for the same participant. Each measure is centered.
- **Four models.** Individual LASSO, Pooled LASSO, Multi-VAR and Adaptive Multi-VAR are fitted.
- **Rolling validation.** At each of 16 origins, fit on days 1 through the origin and predict the following day. Choose the settings with the lowest one-step mean squared error, averaged across variables and origins.
- **Penalty grid.** All four models try 25 log-spaced fractions of the training window's maximum penalty, from 1 down to 1e-08. Both multi-VAR models also try deviation-to-shared penalty ratios of `c(0.5, 2, 8) / 21`. The final refit applies the selected fraction to the maximum penalty recomputed on days 1–66.
- **Solvers.** Individual and pooled LASSO use `glmnet` with tolerance `1e-12` for tuning and refitting. Both multi-VAR models use `glmnet` with tolerance `1e-7` during tuning. The ordinary multi-VAR refit uses FISTA with relative optimality tolerance `1e-6` and a 12,000-iteration limit. The adaptive refit uses weighted `glmnet` with tolerance `1e-11`.

### Held-out forecasts and networks

- **One-step forecasts.** Freeze the day 1–66 coefficients and participant means. For each test day, center the previous day's observed ratings, apply the fitted matrix, and add the means back to score on the supplied diary scale.
- **Two baselines.** The training-mean forecast repeats each participant's mean for each variable over days 1–66. The previous-day forecast repeats that participant's last observed ratings.
- **Forecast accuracy.** For each participant-day, take the square root of the mean squared error across the 6 variables. Average those errors over 21 participants and 16 test days (336 participant-day forecasts per method). Lower RMSFE indicates better forecasts.
- **Networks.** For each fitted model, average each signed lag coefficient across participants, including self-lags. Each heatmap shows 36 coefficients, with previous-day predictors in columns and next-day responses in rows.

### Training, validation and test days

|Stage              |Days  |
|:------------------|:-----|
|Initial training   |1–50  |
|Validation origins |50–65 |
|Validation targets |51–66 |
|Final refit        |1–66  |
|Held-out targets   |67–82 |

