# Simulation and Real Data Settings

source("R/project.R")
check_environment()
source(project_path("R", "00_requirements.R"))
RNGkind("Mersenne-Twister", "Inversion", "Rejection")
simulation_dir <- file.path("results", "simulation_summary")
flip_dir <- file.path("results", "real_data_summary")
flip_data_path <- file.path("data", "flip", "0002_nestler_ts.tsv")

# Common settings to all 18 conditions. 
first_fractions <- exp(seq(0, log(1e-3), length.out = 10))
config <- list(
  profile = "extended", reps = 10L, seed = 20261111L,
  fractions = c(first_fractions, min(first_fractions) * 10^(-(1:15) / 3)),
  cv_origins = 10L, ratio_multipliers = c(0.5, 2, 8),
  burn = 500L, support_threshold = 1e-5
)

# The 17 alternatives each change one parameter of the baseline.
simulation_design <- function() {
  baseline <- data.frame(
    scenario = "baseline", factor = "baseline", value = 0,
    d = 20L, K = 10L, T = 100L, density = 0.05, common_fraction = 0.5,
    sigma = 1, cross_rho = 0, serial_rho = 0, measurement_sd = 0, target_radius = 0.8
  )
  vary <- function(factor_name, parameter, values) {
    rows <- baseline[rep(1L, length(values)), ]
    rows$scenario <- paste(factor_name, values, sep = "_")
    rows$factor <- factor_name
    rows$value <- values
    rows[[parameter]] <- values
    rows
  }
  design <- rbind(
    baseline,
    vary("innovation_scale", "sigma", c(0.5, 2)),
    vary("dimension", "d", c(10L, 30L, 40L)),
    vary("density", "density", c(0.025, 0.1, 0.15)),
    vary("contemporaneous_correlation", "cross_rho", c(0.3, 0.6)),
    vary("serial_correlation", "serial_rho", c(0.3, 0.6)),
    vary("measurement_noise", "measurement_sd", c(0.5, 1)),
    vary("series_length", "T", 50L),
    vary("shared_fraction", "common_fraction", c(0.25, 0.75))
  )
  rownames(design) <- NULL
  design
}

flip_protocol <- list(initial_end = 50L, development_end = 66L, last_day = 82L)
method_names <- c(individual_lasso = "Individual LASSO", pooled_lasso = "Pooled LASSO",
                  multiVAR_FISTA = "Multi-VAR", adaptive_multiVAR = "Adaptive multi-VAR")
flip_labels <- c(method_names, training_mean = "Training mean", persistence = "Previous day")
