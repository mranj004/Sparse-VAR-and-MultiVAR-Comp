# Run once on each computer: Rscript --vanilla setup.R
local({
  arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
  root <- if (length(arg)) dirname(normalizePath(sub("^--file=", "", arg[1L]))) else getwd()
  source(file.path(root, "R", "project.R"))
  verify_data()
  options(repos = c(CRAN = "https://cloud.r-project.org"), timeout = 600)
  # Bootstrap renv separately; the analysis packages are restored at locked versions.
  bootstrap <- project_path(".bootstrap")
  dir.create(bootstrap, recursive = TRUE, showWarnings = FALSE)
  .libPaths(c(bootstrap, .libPaths()))
  if (!requireNamespace("renv", quietly = TRUE)) {
    install.packages("renv", lib = bootstrap)
  }
  if (!requireNamespace("renv", quietly = TRUE)) stop("Could not install renv. Check CRAN connectivity and rerun setup.R.")
  # Keep downloads and cache inside this checkout, without changing user libraries.
  Sys.setenv(RENV_PATHS_ROOT = project_path(".renv"), RENV_CONFIG_CACHE_ENABLED = "FALSE")
  dir.create(project_library(), recursive = TRUE, showWarnings = FALSE)
  renv::restore(project = root, library = project_library(),
                lockfile = project_path("renv.lock"), prompt = FALSE)
  message("Setup complete. Restart R, then run from the repository root:\n",
          'source("R/project.R")\n',
          "check_environment()\n",
          "See README.md for the analysis commands.")
})
