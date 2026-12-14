#' @importFrom stats predict
predict_worst10 <- function(newdata, bundle) {
    if (!is.data.frame(newdata) && !is.matrix(newdata)) {
        stop("Input must be a data frame or matrix.")
    }
    if (nrow(newdata) == 0) {
        stop("Input contains no samples.")
    }
    newdata <- as.data.frame(newdata, optional = TRUE)
    names(newdata)[names(newdata) == "concave points_worst"] <- "concave.points_worst"
    if (anyDuplicated(names(newdata))) {
        stop("Duplicate feature names detected.")
    }
    missing_cols <- setdiff(bundle$features, names(newdata))
    extra_cols <- setdiff(names(newdata), bundle$features)
    if (length(missing_cols) > 0) {
        stop(paste("Missing features:", paste(missing_cols, collapse = ", ")))
    }
    if (length(extra_cols) > 0) {
        stop(paste("Unexpected features:", paste(extra_cols, collapse = ", ")))
    }
    newdata <- newdata[, bundle$features, drop = FALSE]
    if (!all(vapply(newdata, function(x) is.numeric(x) && !is.complex(x), logical(1)))) {
        stop("All features must be numeric.")
    }
    x <- as.matrix(newdata)
    if (any(!is.finite(x))) {
        stop("NA, NaN or Inf values detected.")
    }
    if (any(x < 0)) {
        stop("Negative feature values are not allowed.")
    }
    if (!requireNamespace("glmnet", quietly = TRUE)) {
        stop("The glmnet package is required.")
    }
    prob <- as.numeric(predict(bundle$model, newx = x, s = bundle$lambda, type = "response"))
    if (length(prob) != nrow(x)) {
        stop("Unexpected number of predictions.")
    }
    if (any(!is.finite(prob)) || any(prob < 0 | prob > 1)) {
        stop("Invalid prediction probabilities.")
    }
    predicted_class <- ifelse(prob >= bundle$threshold, bundle$positive_class, bundle$negative_class)
    data.frame(Probability_M = prob, Predicted_Class = predicted_class)
}
