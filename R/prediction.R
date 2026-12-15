#' List the model's input columns
#'
#' @return A character vector of the 18 required column names.
#' @export
#' @examples
#' wdbc_features()
wdbc_features <- function() {
  readRDS(system.file("extdata", "model.rds",
                      package = "wdbcPrediction", mustWork = TRUE))$features
}

#' Score a table of WDBC measurements
#'
#' Use the included ridge model for coursework. Give the function the original
#' measurements. It applies the training means and standard deviations.
#'
#' @param data A data frame with one case per row. Use the exact column names
#'   from \code{wdbc_features()}, including the spaces. Values in those
#'   columns must be finite numbers. Other columns are ignored.
#' @param threshold A number from 0 to 1. Scores at or above this number
#'   get label M. Lower scores get label B.
#' @return A data frame with \code{prob_M}, the model score, and
#'   \code{prediction}, the label M or B, in the input row order.
#' @export
#' @examples
#' file <- system.file("extdata", "example_input.csv", package = "wdbcPrediction")
#' cases <- read.csv(file, check.names = FALSE)
#' prediction_multiple(cases)
prediction_multiple <- function(data, threshold = 0.5) {
  if (!is.data.frame(data) || nrow(data) == 0L || anyDuplicated(names(data))) {
    stop("Use a nonempty data frame with unique column names.", call. = FALSE)
  }
  if (!is.numeric(threshold) || length(threshold) != 1L ||
      !is.finite(threshold) || threshold < 0 || threshold > 1) {
    stop("Threshold must be a number from 0 to 1.", call. = FALSE)
  }
  fit <- readRDS(system.file("extdata", "model.rds",
                            package = "wdbcPrediction", mustWork = TRUE))
  missing <- setdiff(fit$features, names(data))
  if (length(missing)) {
    stop("Missing columns: ", paste(missing, collapse = ", "), call. = FALSE)
  }
  x <- data[, fit$features, drop = FALSE]
  if (!all(vapply(x, is.numeric, logical(1))) ||
      any(!is.finite(as.matrix(x)))) {
    stop("All 18 measurements must be finite numbers.", call. = FALSE)
  }
  z <- scale(as.matrix(x), fit$model$center, fit$model$scale)
  prob <- stats::plogis(drop(cbind(1, z) %*% fit$model$beta))
  data.frame(prob_M = prob, prediction = ifelse(prob >= threshold, "M", "B"))
}

#' Score one case
#'
#' @param data A one-row data frame with the 18 model columns.
#' @inheritParams prediction_multiple
#' @return A one-row data frame with the score and label.
#' @export
#' @examples
#' file <- system.file("extdata", "example_input.csv", package = "wdbcPrediction")
#' prediction_single(read.csv(file, check.names = FALSE))
prediction_single <- function(data, threshold = 0.5) {
  if (!is.data.frame(data) || nrow(data) != 1L) {
    stop("Give prediction_single() a one-row data frame.", call. = FALSE)
  }
  prediction_multiple(data, threshold)
}
