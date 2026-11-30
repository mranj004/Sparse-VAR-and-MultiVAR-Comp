# REGRESSION DESIGN

# Form one-lag regression pairs.
# Input: Subject series and the last time point to include.
# Output: Lagged predictors X and next-step responses Y for each subject.
lagged <- function(series, end) {
  list(X = lapply(series, function(x) x[seq_len(end - 1L), , drop = FALSE]),
       Y = lapply(series, function(x) x[2:end, , drop = FALSE]))
}

# Prepare one training window.
# Input: Subject matrices, the last training day, and a centering flag.
# Output: Transformed series, per-subject means, and lagged training pairs.
regression_window <- function(series, end, center = FALSE) {
  stopifnot(length(series) > 0L, length(end) == 1L, is.finite(end),
            end == as.integer(end), end >= 2L,
            all(vapply(series, nrow, integer(1)) >= end))
  means <- lapply(series, function(x) {
    if (center) colMeans(x[seq_len(end), , drop = FALSE]) else rep(0, ncol(x))
  })
  values <- if (center) Map(function(x, mu) sweep(x, 2L, mu, "-"), series, means) else series
  list(series = values, means = means, dat = lagged(values, end))
}

# Build the block regression design.
# Input: Lagged predictors and responses for each subject.
# Output: Block design Z, stacked responses Y, and counts d and K.
augmented_design <- function(dat) {
  pooled <- do.call(rbind, dat$X)
  Z <- cbind(Matrix::Matrix(pooled, sparse = TRUE),
             Matrix::bdiag(lapply(dat$X, function(x) Matrix::Matrix(x, sparse = TRUE))))
  list(Z = Z, Y = do.call(rbind, dat$Y), d = ncol(pooled), K = length(dat$X))
}

# Build weight matrix.
# Input: Variable and subject counts, deviation penalty ratio, and optional adaptive weights.
# Output: Matrix of shared and subject-specific penalty weights.
penalty_weights <- function(d, K, ratio, adaptive = NULL) {
  W <- if (is.null(adaptive)) matrix(1, (K + 1L) * d, d) else adaptive
  W[-seq_len(d), ] <- W[-seq_len(d), ] * ratio
  W
}

# Find the training-window penalty bound for the all-zero solution.
# Input: Design matrix Z, responses Y, and positive penalty weights W.
# Output: Smallest penalty for which all coefficients can be zero.
lambda_max <- function(Z, Y, W) max(abs(as.matrix(crossprod(Z, Y))) / nrow(Z) / W)

# Combine shared and individual blocks.
# Input: Stacked coefficients theta, variable count d, and subject count K.
# Output: One fitted coefficient matrix per subject.
theta_to_B <- function(theta, d, K) {
  lapply(seq_len(K), function(k)
    theta[seq_len(d), , drop = FALSE] + theta[k * d + seq_len(d), , drop = FALSE])
}
