#' Predict breast cancer using the trained model
#'
#' @param new_data A data.frame containing the 10 required features.
#' @param model_bundle The trained model bundle.
#'
#' @return A data.frame containing malignant probabilities and
#' predicted classes.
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
