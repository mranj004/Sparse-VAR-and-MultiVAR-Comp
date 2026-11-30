# Refit full simulation. For saved results, start with analysis/11_summarize_simulation.R.

source("R/settings.R")
source("R/generate_var_data.R")
source("R/regression_design.R")
source("R/fit_var_models.R")
source("R/tune_var_models.R")
source("R/simulation_metrics.R")

scenarios <- simulation_design()
results <- list()
for (i in seq_len(nrow(scenarios))) {
  s <- scenarios[i, ]
  train_end <- s$T - 3L
  origins <- round(seq(max(5L, floor(s$T / 3)), train_end - 1L, length.out = config$cv_origins))

  for (replication in seq_len(config$reps)) {
    message(s$scenario, ", replication ", replication, "/", config$reps)
    seed <- config$seed + replication
    set.seed(seed)
    truth <- make_truth(s$d, s$K, s$density, s$common_fraction, s$target_radius)
    set.seed(seed + 100000L)
    sim <- simulate_data(truth, T = s$T, sigma = s$sigma, cross_rho = s$cross_rho,
                         serial_rho = s$serial_rho, measurement_sd = s$measurement_sd,
                         burn = config$burn)

    training <- lapply(sim$observed, function(x) x[seq_len(train_end), , drop = FALSE])
    fits <- fit_methods(training, origins, config)
    for (method in names(fits)) {
      metrics <- evaluate_fit(fits[[method]], truth, sim, s$sigma, config$support_threshold)
      results[[length(results) + 1L]] <- data.frame(
        scenario = s$scenario, replication = replication, seed = seed, method = method,
        as.list(metrics)
      )
    }
  }
}

dir.create(simulation_dir, recursive = TRUE, showWarnings = FALSE)
path <- tempfile(tmpdir = simulation_dir)
write.csv(do.call(rbind, results), path, row.names = FALSE)
# file.rename() cannot replace an existing destination on all operating systems.
stopifnot(file.copy(path, file.path(simulation_dir, "replicate_metrics.csv"), overwrite = TRUE))
unlink(path)
write_run_info(simulation_dir, list(config = config, scenarios = scenarios))
