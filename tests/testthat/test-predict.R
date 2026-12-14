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
