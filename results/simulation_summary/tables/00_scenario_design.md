**Simulation design**

### Common settings for all 18 conditions

- **Simulation size.** Each condition uses 10 replications with 10 subjects per replication.
- **VAR(1) generation.** The largest spectral radius across subjects is scaled to 0.8. The first 500 time points per subject are discarded as burn-in.
- **Random seeds.** Replication `r` uses `20261111 + r` for the coefficients and a seed 100,000 higher for the time series.
- **Validation.** Penalties are chosen by one-step mean squared forecast error at 10 expanding-window forecast origins.
- **Penalty grid.** All four methods try 25 fractions of the training-window maximum penalty, from 1 down to 1e-08.
- **Multi-VAR penalties.** The candidate deviation-to-shared penalty ratios are `c(0.5, 2, 8) / K`, where `K` is the number of subjects.
- **Evaluation.** A coefficient is selected when its absolute estimate exceeds 1e-05. The final three time points are held out for recursive forecasts at horizons 1, 2, and 3.

### Different settings for 18 conditions

- **Condition** identifies the baseline or the single setting changed from it.
- **d** is the number of variables measured per subject.
- **T** is the number of time points retained per subject after burn-in.
- **Density** is the target fraction of nonzero entries in each subject's lag coefficient matrix.
- **Shared** is the target fraction of those nonzero coefficients common to all subjects.
- **SD** is the standard deviation of the process noise for each variable.
- **Cross** is the same-time process noise correlation between variables adjacent in index order.
- **Serial** is the lag-one correlation of the process noise within each variable.
- **Measurement** is the standard deviation of independent measurement noise added to each observation.

|Condition              |  d|   T| Density| Shared|  SD| Cross| Serial| Measurement|
|:----------------------|--:|---:|-------:|------:|---:|-----:|------:|-----------:|
|Baseline               | 20| 100|   0.050|   0.50| 1.0|   0.0|    0.0|         0.0|
|Innovation SD 0.5      | 20| 100|   0.050|   0.50| 0.5|   0.0|    0.0|         0.0|
|Innovation SD 2        | 20| 100|   0.050|   0.50| 2.0|   0.0|    0.0|         0.0|
|Variables 10           | 10| 100|   0.050|   0.50| 1.0|   0.0|    0.0|         0.0|
|Variables 30           | 30| 100|   0.050|   0.50| 1.0|   0.0|    0.0|         0.0|
|Variables 40           | 40| 100|   0.050|   0.50| 1.0|   0.0|    0.0|         0.0|
|Density 0.025          | 20| 100|   0.025|   0.50| 1.0|   0.0|    0.0|         0.0|
|Density 0.1            | 20| 100|   0.100|   0.50| 1.0|   0.0|    0.0|         0.0|
|Density 0.15           | 20| 100|   0.150|   0.50| 1.0|   0.0|    0.0|         0.0|
|Cross correlation 0.3  | 20| 100|   0.050|   0.50| 1.0|   0.3|    0.0|         0.0|
|Cross correlation 0.6  | 20| 100|   0.050|   0.50| 1.0|   0.6|    0.0|         0.0|
|Serial correlation 0.3 | 20| 100|   0.050|   0.50| 1.0|   0.0|    0.3|         0.0|
|Serial correlation 0.6 | 20| 100|   0.050|   0.50| 1.0|   0.0|    0.6|         0.0|
|Measurement SD 0.5     | 20| 100|   0.050|   0.50| 1.0|   0.0|    0.0|         0.5|
|Measurement SD 1       | 20| 100|   0.050|   0.50| 1.0|   0.0|    0.0|         1.0|
|Time points 50         | 20|  50|   0.050|   0.50| 1.0|   0.0|    0.0|         0.0|
|Shared fraction 0.25   | 20| 100|   0.050|   0.25| 1.0|   0.0|    0.0|         0.0|
|Shared fraction 0.75   | 20| 100|   0.050|   0.75| 1.0|   0.0|    0.0|         0.0|

