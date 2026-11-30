# REAL DATA EVALUATION

# Construct one-step predictions on the supplied rating scale.
# Input: Named series, predictor-by-response coefficients, training means, target days and model label.
# Output: One observed/predicted pair per participant, day, and variable.
flip_predictions <- function(series, B, means, days, model, baseline = model) {
  stopifnot(length(means) == length(series), is.null(B) || length(B) == length(series))
  rows <- lapply(seq_along(series), function(k) {
    x <- series[[k]]
    previous <- x[days - 1L, , drop = FALSE]
    predicted <- if (identical(baseline, "persistence")) previous else if (
      identical(baseline, "training_mean")) {
      matrix(means[[k]], length(days), ncol(x), byrow = TRUE)
    } else sweep(sweep(previous, 2L, means[[k]], "-") %*% B[[k]], 2L, means[[k]], "+")
    data.frame(mode = "comparison", model = model,
      id = rep(names(series)[k], each = length(days) * ncol(x)),
      day = rep(days, each = ncol(x)), predictor_day = rep(days - 1L, each = ncol(x)),
      variable = rep(colnames(x), times = length(days)),
      actual = as.vector(t(x[days, , drop = FALSE])), predicted = as.vector(t(predicted)))
  })
  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  out
}

# Average the six-variable root mean squared forecast error over participant-days.
flip_forecast_metrics <- function(predictions) {
  rows <- lapply(split(predictions, predictions$model), function(z) {
    error <- z$actual - z$predicted
    forecast_key <- interaction(z$id, z$day, drop = TRUE)
    per_forecast <- sqrt(vapply(split(error^2, forecast_key), mean, numeric(1)))
    data.frame(model = z$model[1L], RMSFE = mean(per_forecast))
  })
  result <- do.call(rbind, rows)
  rownames(result) <- NULL
  result
}

# One row per forecast method or directed network coefficient plotted.
flip_summary <- function(metrics, fits, variables) {
  forecasts <- data.frame(metric = "RMSFE", method = unname(flip_labels[metrics$model]),
                          predictor_previous_day = NA_character_, response_next_day = NA_character_,
                          value = metrics$RMSFE)
  pairs <- expand.grid(predictor_previous_day = variables, response_next_day = variables,
                       KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  networks <- lapply(names(fits), function(method) {
    # B has previous-day predictors in rows and next-day responses in columns.
    mean_B <- apply(simplify2array(fits[[method]]$B), c(1, 2), mean)
    data.frame(metric = "mean_network_coefficient", method = unname(method_names[method]),
               pairs, value = as.vector(mean_B))
  })
  do.call(rbind, c(list(forecasts), networks))
}
