# Resolve paths from this source file, independent of the checkout's location.
.project_root <- local({
  files <- Filter(function(x) is.character(x) && length(x) == 1L,
                  lapply(sys.frames(), function(frame) frame$ofile))
  if (!length(files)) stop("Load R/project.R with source().")
  dirname(dirname(normalizePath(tail(files, 1L)[[1L]], winslash = "/")))
})
project_path <- function(...) file.path(.project_root, ...)
project_library <- function() {
  file.path(.project_root, ".library", paste(R.version$major,
    strsplit(R.version$minor, ".", fixed = TRUE)[[1L]][1L], sep = "."), R.version$platform)
}
if (dir.exists(project_library())) .libPaths(c(project_library(), .Library))

require_packages <- function(packages) {
  missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
  if (length(missing)) stop("Missing packages: ", paste(missing, collapse = ", "),
                            ". Run Rscript --vanilla setup.R from the project folder.")
}

verify_data <- function() {
  path <- project_path("data", "flip", "0002_nestler_ts.tsv")
  if (!file.exists(path)) stop("Missing data/flip/0002_nestler_ts.tsv. Copy the entire project, including data/.")
  expected <- "c4813c952158dbf154b980b88e822052"
  if (unname(tools::md5sum(path)) != expected) {
    stop("The FLIP input differs from the archived dataset (MD5 mismatch).")
  }
  invisible(path)
}

check_environment <- function() {
  versions <- read.csv(project_path("package-versions.csv"), stringsAsFactors = FALSE)
  require_packages(versions$Package)
  installed <- vapply(versions$Package, function(p) as.character(utils::packageVersion(p)), character(1))
  different <- versions$Package[package_version(installed) != package_version(versions$Version)]
  if (length(different)) stop("Package versions differ from renv.lock: ",
    paste(different, collapse = ", "), ". Run Rscript --vanilla setup.R.")
  verify_data()
  invisible(TRUE)
}

write_run_info <- function(out_dir, settings = list()) {
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  capture.output(sessionInfo(), file = file.path(out_dir, "sessionInfo.txt"))
  saveRDS(list(settings = settings, rng = RNGkind(),
               input_md5 = tools::md5sum(verify_data())),
          file.path(out_dir, "run_info.rds"))
}
