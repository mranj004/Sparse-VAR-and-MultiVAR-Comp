# Small deterministic checks, deliberately separate from the full simulation.
source(project_path("R", "settings.R"))
for (file in c("generate_var_data.R", "regression_design.R", "fit_var_models.R",
               "tune_var_models.R", "flip_data.R", "003_VAR_real.R")) {
  source(project_path("R", file))
}
local({
  make_example <- function() {
    set.seed(20261111L)
    truth <- make_truth(4L, 2L, density = 0.2)
    simulate_data(truth, T = 30L, burn = 30L)$observed
  }
  example <- make_example()
  stopifnot(identical(example, make_example()))
  small_config <- list(fractions = c(1, 0.1, 0.01), ratio_multipliers = c(0.5, 2))
  fits <- fit_methods(example, c(12L, 20L), small_config)
  again <- fit_methods(example, c(12L, 20L), small_config)
  stopifnot(length(fits) == 4L)
  for (name in names(fits)) {
    stopifnot(isTRUE(all.equal(fits[[name]]$B, again[[name]]$B, tolerance = 1e-10)),
              all(vapply(fits[[name]]$B, function(x) all(is.finite(x)), logical(1))))
  }
  raw <- read_flip_data(verify_data())
  stopifnot(normalizePath(eval(formals(run_var_lasso)$data_path)) == normalizePath(verify_data()))
  stopifnot(length(raw$selected_ids) == 21L)
  sample_file <- tempfile(fileext = ".tsv")
  on.exit(unlink(sample_file), add = TRUE)
  sample_data <- raw$data[raw$data$id %in% raw$selected_ids[1:2], ]
  write.table(sample_data, sample_file, sep = "\t", row.names = FALSE, quote = FALSE)
  for (mode in c("individual", "pooled")) {
    result <- run_var_lasso(sample_file, mode = mode, n_lambda = 4L, expected_n = 2L)
    stopifnot(nrow(result$metrics) == 3L, all(is.finite(result$metrics$MSFE)),
              all(result$predictions$predictor_day == result$predictions$day - 1L),
              all(result$predictions$day > result$settings$validation_end))
  }
  # Exercise the plotting dependency without requiring Pandoc or a display.
  figure <- tempfile(fileext = ".png")
  on.exit(unlink(figure), add = TRUE)
  plot <- ggplot2::ggplot(result$metrics, ggplot2::aes(model, RMSE)) + ggplot2::geom_col()
  ggplot2::ggsave(figure, plot, width = 5, height = 3, dpi = 72)
  stopifnot(file.info(figure)$size > 0)
  message("Smoke checks passed: input checksum, 21 participants, reproducible simulation, all four estimators, both VAR modes, and PNG output.")
})
