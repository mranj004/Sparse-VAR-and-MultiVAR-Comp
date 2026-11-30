# REAL DATA PREPROCESSING

# Read the harmonized FLIP TSV and identify complete participants.
# Input: TSV path, scheduled days, and expected eligible participant count.
# Output: Selected rows and matrices in day order, variables, and IDs.
read_flip_data <- function(data_path, total_days = 82L, expected_n = 21L) {
  variables <- c("sociable", "creative", "friendly", "organised", "self_esteem", "nervous")
  data <- utils::read.delim(data_path, check.names = FALSE, stringsAsFactors = FALSE)
  required <- c("id", "day", variables)
  if (!all(required %in% names(data)))
    stop("Missing columns: ", paste(setdiff(required, names(data)), collapse = ", "))
  if (anyNA(data$id) || anyNA(data$day) || !is.numeric(data$day) ||
      any(!is.finite(data$day)) || any(data$day != floor(data$day)))
    stop("IDs must be present and days must be finite integers.")
  if (!all(vapply(data[variables], is.numeric, logical(1))))
    stop("All six measurement columns must be numeric.")
  data$id <- as.character(data$id)
  ids <- unique(data$id)
  complete <- vapply(ids, function(id) {
    z <- data[data$id == id & data$day %in% seq_len(total_days), required]
    nrow(z) == total_days && setequal(z$day, seq_len(total_days)) &&
      all(is.finite(as.matrix(z[variables])))
  }, logical(1))
  selected_ids <- ids[complete]
  if (!length(selected_ids)) stop("No participants have complete daily records.")
  if (!is.null(expected_n) && length(selected_ids) != expected_n)
    stop("Expected ", expected_n, " complete participants; found ", length(selected_ids),
         ". Set expected_n = NULL to allow a different count.")
  selected <- data[data$id %in% selected_ids & data$day %in% seq_len(total_days), required]
  selected <- selected[order(match(selected$id, selected_ids), selected$day), ]
  rownames(selected) <- NULL
  series <- setNames(lapply(selected_ids, function(id)
    as.matrix(selected[selected$id == id, variables])), selected_ids)
  list(data = selected, series = series, selected_ids = selected_ids, variables = variables)
}

