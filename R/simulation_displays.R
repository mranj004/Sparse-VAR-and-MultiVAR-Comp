# FIGURES AND TABLES

# Input: Metric summaries and destination folder.
# Output: Four PNG figures saved in the folder.
plot_results <- function(summary, out_dir, replications) {
  factors <- c("innovation_scale", "dimension", "density",
               "contemporaneous_correlation", "serial_correlation", "measurement_noise",
               "series_length", "shared_fraction")
  columns <- c("sigma", "d", "density", "cross_rho", "serial_rho", "measurement_sd",
               "T", "common_fraction")
  labels <- c("Innovation SD", "Number of variables d", "Nonzero fraction",
              "Contemporaneous correlation", "Serial error correlation", "Measurement error SD",
              "Time points per subject", "Shared fraction")
  methods <- c("multiVAR_FISTA", "adaptive_multiVAR", "individual_lasso", "pooled_lasso")
  legend_labels <- unname(method_names[methods])
  colors <- c("#0072B2", "#D55E00", "#009E73", "#CC79A7")
  for (metric in c("relative_frobenius", "rmsfe_h1", "sensitivity", "specificity")) {
    png(file.path(out_dir, paste0(metric, ".png")), width = 1800, height = 2100, res = 150)
    title <- switch(metric, relative_frobenius = "Relative Frobenius error",
                    rmsfe_h1 = "One-step RMSFE", sensitivity = "Sensitivity", specificity = "Specificity")
    layout(matrix(c(1:8, 9, 9), nrow = 5, byrow = TRUE), heights = c(1, 1, 1, 1, .24))
    par(mar = c(2.7, 3.5, 2.2, 1.2), oma = c(2, 0, 3, 0), las = 1, mgp = c(2, .65, 0))
    for (i in seq_along(factors)) {
      z <- summary[summary$metric == metric & summary$factor %in% c("baseline", factors[i]), ]
      yr <- range(c(z$lower, z$upper, z$mean), na.rm = TRUE)
      ticks <- sort(unique(z[[columns[i]]]))
      plot(range(ticks), yr, type = "n", xlab = "", ylab = "", main = labels[i],
           cex.main = 1.15, xaxt = "n", bty = "l")
      axis(1, at = ticks, labels = format(ticks, trim = TRUE))
      abline(h = axTicks(2), col = "#E6E6E6")
      for (m in seq_along(methods)) {
        zz <- z[z$method == methods[m], ]
        zz <- zz[order(zz[[columns[i]]]), ]
        x <- zz[[columns[i]]]
        lines(x, zz$mean, col = colors[m], lwd = 1.8, type = "b", pch = 14 + m)
        ok <- is.finite(zz$lower) & zz$upper > zz$lower
        if (any(ok)) arrows(x[ok], zz$lower[ok], x[ok], zz$upper[ok],
                            angle = 90, code = 3, length = .035, col = colors[m])
      }
    }
    par(mar = rep(0, 4))
    plot.new()
    label_widths <- strwidth(legend_labels, cex = 1.1)
    legend("center", legend = legend_labels, col = colors, pch = 15:18,
           lty = 1, horiz = TRUE, bty = "n", cex = 1.1,
           text.width = label_widths + strwidth("MM"))
    mtext(title, outer = TRUE, side = 3, line = .7, font = 2, cex = 1.45)
    mtext(sprintf("Means of %d replications with pointwise 95%% Monte Carlo t intervals.",
                  replications), outer = TRUE,
          side = 1, line = .5, cex = .9)
    dev.off()
  }
}

# Short column headings for the simulation tables.
table_labels <- c(multiVAR_FISTA = "Multi-VAR", adaptive_multiVAR = "Adaptive",
                  individual_lasso = "Individual", pooled_lasso = "Pooled")

# Input: Scenario table with factor names and values.
# Output: One display label per scenario.
scenario_labels <- function(scenarios) {
  labels <- c(baseline = "Baseline", innovation_scale = "Innovation SD",
              dimension = "Variables", density = "Density",
              contemporaneous_correlation = "Cross correlation",
              serial_correlation = "Serial correlation",
              measurement_noise = "Measurement SD", series_length = "Time points",
              shared_fraction = "Shared fraction")
  ifelse(scenarios$factor == "baseline", "Baseline",
         paste(unname(labels[scenarios$factor]), scenarios$value))
}

# Input: Metric summaries, scenarios to display, and metric name.
# Output: Display table of estimates and SEs by scenario and method.
metric_table <- function(values, scenarios, metric) {
  table <- data.frame(Condition = scenario_labels(scenarios))
  for (method in names(table_labels)) {
    z <- values[values$metric == metric & values$method == method, ]
    z <- z[match(scenarios$scenario, z$scenario), ]
    table[[table_labels[[method]]]] <- sprintf(
      "%.3f (%.3f)", z$mean, z$mcse
    )
  }
  table
}
