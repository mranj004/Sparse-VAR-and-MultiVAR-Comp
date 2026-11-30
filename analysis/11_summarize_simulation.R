# Rebuild the evaluation summary data.

source("R/settings.R")
source("R/simulation_metrics.R")
scenarios <- simulation_design()
raw <- read.csv(file.path(simulation_dir, "replicate_metrics.csv"))
metrics <- setdiff(names(raw), c("scenario", "replication", "seed", "method"))
write.csv(summarize_results(raw, metrics, scenarios),
          file.path(simulation_dir, "summary.csv"), row.names = FALSE)
