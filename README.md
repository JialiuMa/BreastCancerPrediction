BreastCancerPrediction
================

# BreastCancerPrediction

**BreastCancerPrediction** is an R package that applies a frozen ridge
logistic regression model to classify breast tumour samples as benign
(B) or malignant (M), using Worst summaries of ten nuclear
characteristics. For each nuclear characteristic, the Worst summary is
calculated as the mean of its three largest measurements.

The package provides a reusable prediction function, input validation,
and a trained model distributed with the package. The deployed model is
the **Worst-10 ridge logistic regression model**. It uses ten predictors
and a probability threshold of 0.5, with malignant (M) treated as the
positive class.

## Installation

Install the package directly from GitHub:

``` r
install.packages("remotes")
remotes::install_github("JialiuMa/BreastCancerPrediction")
```

## Quick start

Load the package and read the model bundle included in the installation:

``` r
library(BreastCancerPrediction)

model_path <- system.file(
  "extdata",
  "final_worst10.rds",
  package = "BreastCancerPrediction"
)
model_bundle <- readRDS(model_path)
```

The example data included with the package contains one benign and one
malignant sample:

``` r
input_path <- system.file(
  "extdata",
  "acceptance_input.csv",
  package = "BreastCancerPrediction"
)
new_data <- read.csv(input_path, check.names = FALSE)

predictions <- predict_breast_cancer(
  new_data = new_data,
  model_bundle = model_bundle
)
predictions
```

Expected output:

``` text
  Probability_M Predicted_Class
1    0.04466616               B
2    0.99785013               M
```

These two rows are software acceptance examples used to verify the
prediction interface. They are not an estimate of overall model
accuracy.

## Required input

Supply a non-empty data.frame containing the following ten numeric
features. Values must be on the original measurement scale used by the
Wisconsin Diagnostic Breast Cancer dataset; do not provide standardised
or normalised values.

| Feature                 | Description             |
|-------------------------|-------------------------|
| radius_worst            | Worst radius            |
| texture_worst           | Worst texture           |
| perimeter_worst         | Worst perimeter         |
| area_worst              | Worst area              |
| smoothness_worst        | Worst smoothness        |
| compactness_worst       | Worst compactness       |
| concavity_worst         | Worst concavity         |
| concave.points_worst    | Worst concave points    |
| symmetry_worst          | Worst symmetry          |
| fractal_dimension_worst | Worst fractal dimension |

The function checks that all required columns are present, rejects
unexpected or duplicated columns, and validates that feature values are
numeric, finite, non-missing and non-negative. Columns are reordered
internally to match the model’s feature order. The alternative column
name `concave points_worst` is also mapped to `concave.points_worst`.

## Prediction output

predict_breast_cancer() returns a data.frame with one row per input
sample:

- Probability_M: predicted probability that the sample is malignant.
- Predicted_Class: predicted class, either B (benign) or M (malignant).

A probability greater than or equal to 0.5 is classified as malignant.

## Held-out test performance

The frozen Worst-10 model was evaluated on a held-out test set of 115
samples, including 43 malignant and 72 benign samples. At the fixed
probability threshold of 0.5, it achieved:

| Metric                   | Worst-10 |
|--------------------------|---------:|
| AUROC                    |   0.9745 |
| AUPRC                    |   0.9757 |
| Accuracy                 |   94.78% |
| Sensitivity              |   90.70% |
| Specificity              |   97.22% |
| Classification threshold |      0.5 |

Malignant samples were treated as the positive class. The ROC and
precision-recall curves are reported in the accompanying research
report. The two acceptance examples above serve only to check software
behaviour and must not be confused with these held-out performance
estimates.

<figure>
<img src="README_figs/test_ROC.png"
alt="ROC curve of the Worst-10 model" />
<figcaption aria-hidden="true">ROC curve of the Worst-10
model</figcaption>
</figure>

## Model interpretation

The following figures illustrate the contribution and importance of the
selected features in the Worst-10 model.

### Feature importance

<figure>
<img src="README_figs/feature_importance.png"
alt="Feature importance of the Worst-10 model" />
<figcaption aria-hidden="true">Feature importance of the Worst-10
model</figcaption>
</figure>

### Grouped SHAP importance

<figure>
<img src="README_figs/grouped_shap_importance.png"
alt="Grouped SHAP importance" />
<figcaption aria-hidden="true">Grouped SHAP importance</figcaption>
</figure>

### SHAP summary

<figure>
<img src="README_figs/shap_summary.png" alt="SHAP summary plot" />
<figcaption aria-hidden="true">SHAP summary plot</figcaption>
</figure>

## Model details and intended use

The model is a ridge-regularised logistic regression model with an L2
penalty. The selected regularisation parameter is approximately 0.062,
and the classification threshold is 0.5. The fitted model and its
feature configuration are bundled in inst/extdata/final_worst10.rds, so
users do not need to retrain the model.

This package is intended for educational, research and exploratory use.
It has not been externally validated for clinical use and is **not a
medical device or a clinical diagnostic system**. Predictions must not
be used as a substitute for assessment by a qualified healthcare
professional.

## Data source

The model was developed using the Wisconsin Diagnostic Breast Cancer
dataset, available from the UCI Machine Learning Repository.

- Dataset DOI: [10.24432/C5DW2B](https://doi.org/10.24432/C5DW2B)

## License

MIT.
