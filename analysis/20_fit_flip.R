# Refit the real data models and write the summary, forecast accuracy table and figures.

source("R/settings.R")
source("R/flip_data.R")
source("R/regression_design.R")
source("R/fit_var_models.R")
source("R/tune_var_models.R")
source("R/flip_evaluation.R")
source("R/display_table.R")
source("R/flip_displays.R")

raw <- read_flip_data(flip_data_path, flip_protocol$last_day)
end <- flip_protocol$development_end
development <- lapply(raw$series, function(x) x[seq_len(end), , drop = FALSE])
origins <- seq.int(flip_protocol$initial_end, end - 1L)
fits <- fit_methods(development, origins, config, center = TRUE,
                    lasso_path_tol = 1e-12, lasso_final_tol = 1e-12)
fits <- fits[names(method_names)]
ids <- raw$selected_ids
variables <- raw$variables
means <- fits$individual_lasso$means

selected_data <- raw$data
for (id in ids) {
  selected_data[selected_data$id == id, variables] <- sweep(raw$series[[id]], 2L, means[[id]], "-")
}
write.csv(selected_data, file.path(dirname(flip_data_path), "selected_data.csv"), row.names = FALSE)

test_days <- seq.int(end + 1L, flip_protocol$last_day)
predictions <- lapply(names(fits), function(method) {
  flip_predictions(raw$series, fits[[method]]$B, means, test_days, method)
})
for (baseline in c("training_mean", "persistence")) {
  predictions[[baseline]] <- flip_predictions(raw$series, NULL, means, test_days, baseline)
}
predictions <- do.call(rbind, predictions)
metrics <- flip_forecast_metrics(predictions)
metrics <- metrics[order(metrics$RMSFE), ]

figure_dir <- file.path(flip_dir, "figures")
table_dir <- file.path(flip_dir, "tables")
dir.create(table_dir, recursive = TRUE, showWarnings = FALSE)
summary_data <- flip_summary(metrics, fits, variables)
write.csv(summary_data, file.path(flip_dir, "summary.csv"), row.names = FALSE, na = "")
flip_figures(summary_data, figure_dir)
flip_tables(metrics, table_dir)
write_run_info(flip_dir, list(config = config, protocol = flip_protocol))
