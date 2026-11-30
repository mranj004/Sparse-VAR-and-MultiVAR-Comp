# REAL DATA FIGURES AND TABLES

# Forecast and network plots for the held-out FLIP block.
# Input: The FLIP summary data frame and figure directory.
# Output: Two PNG figures. Heatmap rows are responses and columns are lagged predictors.
flip_figures <- function(summary_data, output_dir) {
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  colors <- c(individual_lasso = "#708090", pooled_lasso = "#577590",
              multiVAR_FISTA = "#277DA8", adaptive_multiVAR = "#2A9D8F",
              training_mean = "#A68A64", persistence = "#C86B61")
  names(colors) <- unname(flip_labels[names(colors)])
  z <- subset(summary_data, metric == "RMSFE")
  z <- z[order(z$value), ]
  png(file.path(output_dir, "forecast_rmsfe.png"), width = 1600, height = 950, res = 150)
  par(mar = c(5, 11, 4, 3))
  positions <- barplot(rev(z$value), names.arg = rev(z$method), horiz = TRUE,
    las = 1, col = rev(unname(colors[z$method])), border = NA,
    xlim = c(0, max(z$value) * 1.18), xlab = "Mean one-step RMSFE (lower is better)",
    main = "One-step forecasts for 21 FLIP participants over 16 held-out days")
  text(rev(z$value), positions, sprintf(" %.4f", rev(z$value)), pos = 4)
  dev.off()
  methods <- unname(method_names)
  axis_labels <- c(sociable = "Sociable", creative = "Creative", friendly = "Friendly",
                   organised = "Organised", self_esteem = "Self-esteem", nervous = "Nervous")
  variables <- names(axis_labels)
  edges <- subset(summary_data, metric == "mean_network_coefficient")
  matrices <- lapply(methods, function(method) {
    z <- edges[edges$method == method, ]
    coefficients <- xtabs(value ~ response_next_day + predictor_previous_day, data = z)
    coefficients[variables, variables]
  })
  limit <- max(abs(unlist(matrices)))
  if (limit == 0) limit <- 1
  png(file.path(output_dir, "mean_network_coefficients.png"), width = 1900, height = 1650, res = 170)
  par(mfrow = c(2, 2), mar = c(8, 8, 4, 2), oma = c(0, 0, 2, 0))
  palette <- colorRampPalette(c("#2166AC", "#F7F7F7", "#B2182B"))(101)
  d <- length(variables)
  for (i in seq_along(methods)) {
    display <- t(matrices[[i]][d:1, , drop = FALSE])
    image(1:d, 1:d, display, col = palette, zlim = c(-limit, limit), axes = FALSE,
          xlab = "", ylab = "", main = methods[i])
    axis(1, at = 1:d, labels = axis_labels, las = 2, cex.axis = .85)
    axis(2, at = 1:d, labels = rev(axis_labels), las = 2, cex.axis = .85)
    values <- as.vector(display)
    text(rep(1:d, times = d), rep(1:d, each = d), sprintf("%.2f", round(values, 2) + 0),
         col = ifelse(abs(values) > .70 * limit, "white", "black"), cex = .85)
    box()
  }
  mtext("Mean coefficients from lagged predictors (columns) to next-day responses (rows)", outer = TRUE)
  dev.off()
}

# Write the held-out forecast accuracy table.
flip_tables <- function(metrics, table_dir) {
  forecasts <- data.frame(Method = unname(flip_labels[metrics$model]), RMSFE = metrics$RMSFE)
  write_display_table(
    forecasts, "Held-out one-step RMSFE",
    "For each participant-day, calculate the root mean squared forecast error across the six variables, then average over participant-days.",
    path = file.path(table_dir, "01_forecast_accuracy.md"), digits = 4
  )
}
