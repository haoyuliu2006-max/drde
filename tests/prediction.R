library(wdbcPrediction)
example <- function(name) {
  read.csv(system.file("extdata", name, package = "wdbcPrediction"),
           check.names = FALSE)
}
x <- example("example_input.csv")
expected <- example("example_output.csv")
result <- prediction_multiple(x)
stopifnot(identical(wdbc_features(), names(x)), identical(result$prediction, expected$prediction),
          isTRUE(all.equal(result$prob_M, expected$prob_M, tolerance = 1e-12)),
          identical(prediction_single(x), result),
          identical(prediction_multiple(x[, rev(names(x))]), result),
          identical(prediction_multiple(rbind(x, x))$prediction, rep(result$prediction, 2)),
          identical(prediction_multiple(x, threshold = result$prob_M)$prediction, "M"),
          identical(prediction_multiple(x, threshold = 1)$prediction, "B"))
bad <- x
bad[[1]] <- Inf
stopifnot(inherits(try(prediction_multiple(bad), silent = TRUE), "try-error"),
          inherits(try(prediction_multiple(x[, -1]), silent = TRUE), "try-error"))
