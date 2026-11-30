# Portable entry point: Rscript --vanilla run.R <task>
local({
  arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
  root <- if (length(arg)) dirname(normalizePath(sub("^--file=", "", arg[1L]))) else getwd()
  source(file.path(root, "R", "project.R"))
  previous <- setwd(root)
  on.exit(setwd(previous), add = TRUE)
  args <- commandArgs(trailingOnly = TRUE)
  task <- if (length(args)) args[1L] else "help"
  tasks <- c("check", "var", "report", "flip", "simulation", "summarize", "figures")
  if (task == "help") {
    cat("Usage: Rscript --vanilla run.R <task>\nTasks:", paste(tasks, collapse = ", "), "\n")
  } else {
    if (!task %in% tasks) stop("Unknown task: ", task)
    check_environment()
    RNGkind("Mersenne-Twister", "Inversion", "Rejection")
    if (task == "check") {
      source(project_path("tests", "smoke.R"))
    } else if (task %in% c("var", "report")) {
      output <- project_path("result_VAR_1")
      dir.create(output, recursive = TRUE, showWarnings = FALSE)
      if (task == "report") {
        if (!rmarkdown::pandoc_available()) {
          stop("HTML reports need Pandoc. Knit R/004_RunVAR.Rmd in RStudio, install Pandoc, or use the 'var' task for tables and PNGs.")
        }
        rmarkdown::render(project_path("R", "004_RunVAR.Rmd"), output_dir = output,
                          envir = new.env(parent = globalenv()))
      } else {
        code <- tempfile(fileext = ".R")
        on.exit(unlink(code), add = TRUE)
        knitr::purl(project_path("R", "004_RunVAR.Rmd"), output = code, quiet = TRUE)
        # ggsave writes each figure; direct execution must not create Rplots.pdf.
        grDevices::pdf(NULL)
        on.exit(grDevices::dev.off(), add = TRUE)
        source(code, local = new.env(parent = globalenv()))
      }
    } else {
      scripts <- switch(task,
        flip = "20_fit_flip.R",
        simulation = c("10_fit_simulation.R", "11_summarize_simulation.R", "12_simulation_figures_tables.R"),
        summarize = "11_summarize_simulation.R",
        figures = "12_simulation_figures_tables.R")
      for (script in scripts) source(project_path("analysis", script), local = new.env(parent = globalenv()))
    }
  }
})
