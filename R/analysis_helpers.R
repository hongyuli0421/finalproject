# Helpers shared by the project reports. These functions are internal to the package.
waterborne_table <- function(events) {
  fields <- c("primary_mode", "water_exposure", "year", "month", "state", "illnesses")
  get_field <- function(event, field) {
    value <- event[[field]]
    if (is.null(value) || !length(value)) NA_character_ else as.character(value[[1L]])
  }
  result <- as.data.frame(setNames(lapply(fields, function(field)
    vapply(events, get_field, character(1), field = field)), fields),
    stringsAsFactors = FALSE)
  for (field in c("year", "month", "illnesses"))
    result[[field]] <- suppressWarnings(as.numeric(result[[field]]))
  result
}

median_iqr <- function(x) {
  x <- x[is.finite(x)]
  if (!length(x)) return("NA")
  sprintf("%.1f (%.1f\u2013%.1f)", median(x), unname(quantile(x, .25)),
          unname(quantile(x, .75)))
}

# Cluster-robust covariance for an OLS fit, with CR1 small-sample correction.
cluster_vcov <- function(model, cluster) {
  x <- model.matrix(model)
  stopifnot(length(cluster) == nrow(x), !anyNA(cluster))
  u <- residuals(model)
  score <- rowsum(x * as.vector(u), group = cluster, reorder = FALSE)
  bread <- solve(crossprod(x))
  g <- nrow(score); n <- nrow(x); p <- ncol(x)
  (g / (g - 1)) * ((n - 1) / (n - p)) * bread %*% crossprod(score) %*% bread
}
