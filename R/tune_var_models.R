# ROLLING-ORIGIN TUNING

# Calculate validation MSE.
# Input: Subject coefficients B, observed series, and forecast origin.
# Output: One-step mean squared forecast error for each subject.
prediction_loss <- function(B, series, origin) {
  vapply(seq_along(B), function(k) {
    err <- series[[k]][origin + 1L, ] - drop(series[[k]][origin, ] %*% B[[k]])
    mean(err^2)
  }, numeric(1))
}

# Penalty selection and final refit. (For Multi-VAR and Adaptive Multi-VAR)
# Input: Series, origins, penalty fractions and ratios, adaptive and solver/centering options.
# Output: Fitted coefficients, selected penalty settings, and validation MSE.
tune_multivar <- function(series, origins, fractions, ratios, adaptive = FALSE,
                          custom_final = FALSE, center = FALSE) {
  d <- ncol(series[[1]])
  K <- length(series)
  stopifnot(length(origins) > 0L, all(origins >= 2L),
            all(origins < min(vapply(series, nrow, integer(1)))))
  score <- matrix(0, length(ratios), length(fractions))
  validation_losses <- list()
  for (origin in origins) {
    window <- regression_window(series, origin, center)
    dat <- window$dat
    aug <- augmented_design(dat)
    aw <- if (adaptive) adaptive_weights(dat) else NULL
    for (r in seq_along(ratios)) {
      W <- penalty_weights(d, K, ratios[r], aw)
      lam <- lambda_max(aug$Z, aug$Y, W) * fractions
      path <- glmnet_path(aug$Z, aug$Y, W, lam)
      losses <- vapply(seq_along(fractions), function(ell) mean(prediction_loss(
        theta_to_B(path[, , ell], d, K), window$series, origin)), numeric(1))
      score[r, ] <- score[r, ] + losses / length(origins)
      validation_losses[[length(validation_losses) + 1L]] <- data.frame(
        origin = origin, target_day = origin + 1L, ratio = ratios[r],
        fraction = fractions, lambda = lam, validation_MSE = losses)
    }
  }
  best <- arrayInd(which.min(score), dim(score))
  r <- best[1L]
  ell <- best[2L]
  window <- regression_window(series, nrow(series[[1]]), center)
  dat <- window$dat
  aug <- augmented_design(dat)
  aw <- if (adaptive) adaptive_weights(dat) else NULL
  W <- penalty_weights(d, K, ratios[r], aw)
  lam <- lambda_max(aug$Z, aug$Y, W) * fractions[ell]
  if (custom_final) {
    theta <- fit_fista(dat, lam, W)$theta
  } else {
    theta <- glmnet_path(aug$Z, aug$Y, W, lam, thresh = 1e-11)[, , 1L]
  }
  cv_scores <- expand.grid(ratio = ratios, fraction = fractions)
  cv_scores$validation_MSE <- as.vector(score)
  cv_scores$selected <- seq_len(nrow(cv_scores)) == which.min(score)
  list(B = theta_to_B(theta, d, K), theta = theta,
       lambda = lam, ratio = ratios[r], fraction = fractions[ell],
       cv_mse = score[r, ell], means = window$means, weights = W,
       cv_scores = cv_scores, validation_losses = do.call(rbind, validation_losses),
       center = center)
}

# Tune individual or pooled LASSO with expanding-window, one-step prediction losses.
# Inputs: Equal-length series, origins, descending penalty fractions, pooling/centering
# flags and glmnet tolerances. Outputs: B matrices (predictor rows), final means,
# selected penalties, candidate scores, and validation losses for every group.
tune_lasso <- function(series, origins, fractions, pooled = FALSE, center = FALSE,
                       path_tol = 1e-7, final_tol = 1e-11) {
  K <- length(series)
  d <- ncol(series[[1]])
  ids <- names(series)
  if (is.null(ids)) ids <- as.character(seq_len(K))
  groups <- if (pooled) list(pooled = seq_len(K)) else setNames(as.list(seq_len(K)), ids)
  B <- vector("list", K)
  W <- matrix(1, d, d)
  selected <- tuning <- losses <- list()
  for (group in names(groups)) {
    members <- groups[[group]]
    scores <- numeric(length(fractions))
    for (origin in origins) {
      window <- regression_window(series[members], origin, center)
      X <- do.call(rbind, window$dat$X)
      Y <- do.call(rbind, window$dat$Y)
      lambdas <- lambda_max(X, Y, W) * fractions
      path <- glmnet_path(X, Y, W, lambdas, thresh = path_tol)
      errors <- vapply(seq_along(fractions), function(ell) {
        mean(prediction_loss(rep(list(path[, , ell]), length(members)), window$series, origin))
      }, numeric(1))
      scores <- scores + errors / length(origins)
      losses[[length(losses) + 1L]] <- data.frame(group = group, origin = origin,
        target_day = origin + 1L, candidate = seq_along(fractions), fraction = fractions,
        lambda = lambdas, validation_MSE = errors)
    }
    best <- which.min(scores)
    dat <- regression_window(series[members], nrow(series[[1]]), center)$dat
    X <- do.call(rbind, dat$X)
    Y <- do.call(rbind, dat$Y)
    lambdas <- lambda_max(X, Y, W) * fractions
    coefs <- glmnet_path(X, Y, W, lambdas[best], thresh = final_tol)[, , 1L]
    for (k in members) B[[k]] <- coefs
    tuning[[group]] <- data.frame(group = group, candidate = seq_along(fractions),
      fraction = fractions, final_lambda = lambdas, validation_MSE = scores,
      selected = seq_along(fractions) == best)
    selected[[group]] <- data.frame(group = group, fraction = fractions[best],
      lambda = lambdas[best], ratio = NA_real_, validation_MSE = scores[best])
  }
  names(B) <- ids
  list(B = B, means = regression_window(series, nrow(series[[1]]), center)$means,
       selected = do.call(rbind, selected), cv_scores = do.call(rbind, tuning),
       validation_losses = do.call(rbind, losses))
}

# Fit all four methods to the identical training series and validation targets.
# Input: Training matrices, forecast origins, archived tuning settings and centering flag.
# Output: A named list of model fits and their validation results.
fit_methods <- function(training, origins, config, center = FALSE,
                        lasso_path_tol = 1e-7, lasso_final_tol = 1e-11) {
  ratios <- config$ratio_multipliers / length(training)
  fractions <- config$fractions
  list(
    multiVAR_FISTA = tune_multivar(training, origins, fractions, ratios,
                                   custom_final = TRUE, center = center),
    adaptive_multiVAR = tune_multivar(training, origins, fractions, ratios,
                                      adaptive = TRUE, center = center),
    individual_lasso = tune_lasso(training, origins, fractions, center = center,
                                  path_tol = lasso_path_tol, final_tol = lasso_final_tol),
    pooled_lasso = tune_lasso(training, origins, fractions, pooled = TRUE, center = center,
                              path_tol = lasso_path_tol, final_tol = lasso_final_tol)
  )
}
