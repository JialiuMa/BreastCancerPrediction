features <- c(
  "radius_worst",
  "texture_worst",
  "perimeter_worst",
  "area_worst",
  "smoothness_worst",
  "compactness_worst",
  "concavity_worst",
  "concave.points_worst",
  "symmetry_worst",
  "fractal_dimension_worst"
)

model_bundle <- list(features = features)

make_test_data <- function() {
  data <- as.data.frame(
    matrix(1, nrow = 2, ncol = 10)
  )
  names(data) <- features
  data
}

test_that("valid input is accepted", {
  result <- validate_prediction_input(
    make_test_data(),
    model_bundle
  )

  expect_equal(nrow(result), 2)
  expect_identical(names(result), features)
})

test_that("column order is corrected", {
  data <- make_test_data()
  data <- data[, rev(features)]

  result <- validate_prediction_input(data, model_bundle)

  expect_identical(names(result), features)
})

test_that("missing features are rejected", {
  data <- make_test_data()
  data <- data[, -1]

  expect_error(
    validate_prediction_input(data, model_bundle),
    "Missing required features"
  )
})

test_that("NA values are rejected", {
  data <- make_test_data()
  data$radius_worst[1] <- NA

  expect_error(
    validate_prediction_input(data, model_bundle),
    "missing values"
  )
})

test_that("negative values are rejected", {
  data <- make_test_data()
  data$radius_worst[1] <- -1

  expect_error(
    validate_prediction_input(data, model_bundle),
    "negative values"
  )
})
test_that("prediction function calls standalone model interface", {

  testthat::local_mocked_bindings(
    predict_worst10 = function(newdata, bundle) {
      data.frame(
        Probability_M = c(0.2, 0.8),
        Predicted_Class = c("B", "M")
      )
    },
    .package = "BreastCancerPrediction"
  )

  result <- predict_breast_cancer(
    new_data = make_test_data(),
    model_bundle = model_bundle
  )

  expect_equal(nrow(result), 2)
  expect_named(
    result,
    c("Probability_M", "Predicted_Class")
  )
  expect_equal(result$Predicted_Class, c("B", "M"))
})
test_that("extra features are rejected", {
  data <- make_test_data()
  data$ID <- c(1, 2)

  expect_error(
    validate_prediction_input(data, model_bundle),
    "Unexpected extra features"
  )
})
test_that("non-numeric features are rejected", {
  data <- make_test_data()
  data$radius_worst[1] <- "invalid"

  expect_error(
    validate_prediction_input(data, model_bundle),
    "must be numeric"
  )
})
test_that("Inf and NaN values are rejected", {
  data_inf <- make_test_data()
  data_inf$radius_worst[1] <- Inf

  expect_error(
    validate_prediction_input(data_inf, model_bundle),
    "non-finite values"
  )

  data_nan <- make_test_data()
  data_nan$radius_worst[1] <- NaN

  expect_error(
    validate_prediction_input(data_nan, model_bundle),
    "missing values"
  )
})
test_that("empty input data is rejected", {
  data <- make_test_data()
  data <- data[0, ]

  expect_error(
    validate_prediction_input(data, model_bundle),
    "at least one row"
  )
})
test_that("duplicated column names are rejected", {
  data <- make_test_data()
  names(data)[2] <- names(data)[1]

  expect_error(
    validate_prediction_input(data, model_bundle),
    "duplicated column names"
  )
})
test_that("alternative feature name is mapped correctly", {
  data <- make_test_data()

  names(data)[names(data) == "concave.points_worst"] <-
    "concave points_worst"

  result <- validate_prediction_input(data, model_bundle)

  expect_true("concave.points_worst" %in% names(result))
  expect_false("concave points_worst" %in% names(result))
})
test_that("invalid model feature list is rejected", {
  data <- make_test_data()

  invalid_bundle <- list(features = NULL)

  expect_error(
    validate_prediction_input(data, invalid_bundle),
    "valid feature list"
  )
})
test_that("duplicated model features are rejected", {
  invalid_bundle <- list(
    features = c(features, "radius_worst")
  )

  expect_error(
    validate_prediction_input(
      make_test_data(),
      invalid_bundle
    ),
    "valid feature list"
  )
})
