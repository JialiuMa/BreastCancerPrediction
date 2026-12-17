#' Predict breast cancer using the bundled Worst-10 model
#'
#' Applies the frozen ridge logistic regression model to classify breast tumour
#' samples as benign or malignant using ten worst-case nuclear features.
#'
#' @param new_data A non-empty data frame containing exactly the ten required
#'   numeric predictors on the original measurement scale:
#'   radius_worst, texture_worst, perimeter_worst, area_worst,
#'   smoothness_worst, compactness_worst, concavity_worst,
#'   concave.points_worst, symmetry_worst, and fractal_dimension_worst.
#'   The columns may be supplied in any order. The alternative name
#'   concave points_worst is also accepted.
#' @param model_bundle A model bundle loaded from the package's
#'   extdata/final_worst10.rds file. Use
#'   readRDS(system.file("extdata", "final_worst10.rds",
#'   package = "BreastCancerPrediction")) to load the bundled model.
#'
#' @return A data frame with one row per input sample and two columns:
#'   Probability_M, the predicted probability of malignancy, and
#'   Predicted_Class, either "B" for benign or "M" for malignant.
#'   Samples with a predicted malignant probability greater than or equal to
#'   the model threshold of 0.5 are classified as "M".
#'
#' @details
#' The deployed model is a ridge logistic regression model using the ten
#' worst-case features. Supply measurements on the original scale; do not
#' standardise or normalise the input manually. The function reorders columns
#' to match the model feature order and rejects missing or unexpected columns,
#' duplicated names, non-numeric values, missing values, non-finite values,
#' and negative measurements.
#'
#' The model bundle is distributed with the package and can be loaded using
#' system.file("extdata", "final_worst10.rds",
#' package = "BreastCancerPrediction").
#'
#' @examples
#' model_path <- system.file(
#'   "extdata", "final_worst10.rds",
#'   package = "BreastCancerPrediction"
#' )
#' input_path <- system.file(
#'   "extdata", "acceptance_input.csv",
#'   package = "BreastCancerPrediction"
#' )
#' model_bundle <- readRDS(model_path)
#' example_data <- read.csv(input_path, check.names = FALSE)
#' predict_breast_cancer(example_data, model_bundle)
#'
#' @export

predict_breast_cancer <- function(new_data, model_bundle) {

  validated_data <- validate_prediction_input(
    new_data,
    model_bundle
  )

  predict_worst10(
    newdata = validated_data,
    bundle = model_bundle
  )
}
