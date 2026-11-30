# Recreate evaluation figures and tables.

source("R/settings.R")
source("R/display_table.R")
source("R/simulation_displays.R")
scenarios <- simulation_design()
summary <- read.csv(file.path(simulation_dir, "summary.csv"))
replications <- unique(summary$n[summary$metric == "relative_frobenius"])

figure_dir <- file.path(simulation_dir, "figures")
table_dir <- file.path(simulation_dir, "tables")
dir.create(figure_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(table_dir, recursive = TRUE, showWarnings = FALSE)
plot_results(summary, figure_dir, replications)

titles <- c(relative_frobenius = "Relative Frobenius error",
            rmsfe_h1 = "One-step RMSFE", sensitivity = "Sensitivity",
            specificity = "Specificity")
note <- sprintf("Values are mean (Monte Carlo SE) over %d replications per condition.", replications)
for (i in seq_along(titles)) {
  metric <- names(titles)[i]
  write_display_table(
    metric_table(summary, scenarios, metric), titles[[metric]], note,
    file.path(table_dir, sprintf("%02d_%s.md", i, metric))
  )
}

focus <- c("relative_frobenius", "rmsfe_h1")
sharing <- scenarios[match(c("shared_fraction_0.25", "baseline", "shared_fraction_0.75"),
                           scenarios$scenario), ]
for (i in seq_along(focus)) {
  metric <- focus[i]
  table <- metric_table(summary, sharing, metric)
  table$Condition <- c("25% shared", "50% shared (baseline)", "75% shared")
  write_display_table(table, paste(titles[[metric]], "by shared fraction"), note,
                      file.path(table_dir, sprintf("%02d_sharing_%s.md", length(titles) + i, metric)))
}
