feature_name_mapping <- c(
  "concave points_worst" = "concave.points_worst"
)

validate_prediction_input <- function(new_data, model_bundle) {

  if (!is.data.frame(new_data)) {
    stop("Input must be a data.frame.")
  }

  if (nrow(new_data) == 0) {
    stop("Input data must contain at least one row.")
  }

  if (anyDuplicated(names(new_data))) {
    stop("Input contains duplicated column names.")
  }

  if (is.null(model_bundle$features) ||
      !is.character(model_bundle$features) ||
      length(model_bundle$features) == 0 ||
      anyDuplicated(model_bundle$features)) {
    stop("Model bundle must contain a valid feature list.")
  }

  input_names <- names(new_data)

  matched_names <- input_names %in% names(feature_name_mapping)

  input_names[matched_names] <- unname(
    feature_name_mapping[input_names[matched_names]]
  )

  names(new_data) <- input_names

  if (anyDuplicated(names(new_data))) {
    stop("Input contains duplicated columns after name mapping.")
  }

  missing_features <- setdiff(
    model_bundle$features,
    names(new_data)
  )

  if (length(missing_features) > 0) {
    stop(
      paste(
        "Missing required features:",
        paste(missing_features, collapse = ", ")
      )
    )
  }
  extra_features <- setdiff(
    names(new_data),
    model_bundle$features
  )

  if (length(extra_features) > 0) {
    stop(
      paste(
        "Unexpected extra features:",
        paste(extra_features, collapse = ", ")
      )
    )
  }
  new_data <- new_data[, model_bundle$features, drop = FALSE]

  if (!all(vapply(new_data, is.numeric, logical(1)))) {
    stop("All model features must be numeric.")
  }

  if (anyNA(new_data)) {
    stop("Input contains missing values (NA).")
  }

  if (any(!is.finite(as.matrix(new_data)))) {
    stop("Input contains infinite or non-finite values.")
  }

  if (any(as.matrix(new_data) < 0)) {
    stop("Input contains negative values.")
  }

  return(new_data)
}
