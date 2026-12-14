# BreastCancerPrediction

## Overview

BreastCancerPrediction is an R package for predicting breast cancer using ten worst-case tumor features.

The package provides a prediction function that validates input data and uses a trained model to predict whether a tumor is benign (B) or malignant (M).

## Installation

Install the development version from GitHub:

```r
install.packages("pak")
pak::pak("JialiuMa/BreastCancerPrediction")
```

## Load the Package and Model

```r
library(BreastCancerPrediction)

model_path <- system.file(
  "extdata",
  "final_worst10.rds",
  package = "BreastCancerPrediction"
)

model_bundle <- readRDS(model_path)
```

The trained model is included in the package.

## Example

The package includes an example CSV file containing two samples: one benign and one malignant.

```r
input_path <- system.file(
  "extdata",
  "acceptance_input.csv",
  package = "BreastCancerPrediction"
)

new_data <- read.csv(input_path, check.names = FALSE)

predictions <- predict_breast_cancer(
  new_data,
  model_bundle
)

print(predictions)
```

Expected output:

```text
  Probability_M Predicted_Class
1    0.04466616               B
2    0.99785013               M
```

## Required Input Features

The input data must contain the following ten numeric features:

1. `radius_worst`
2. `texture_worst`
3. `perimeter_worst`
4. `area_worst`
5. `smoothness_worst`
6. `compactness_worst`
7. `concavity_worst`
8. `concave.points_worst`
9. `symmetry_worst`
10. `fractal_dimension_worst`

## Input Validation

The package checks that:

- Input is a non-empty data frame.
- All ten required features are present.
- Feature names are valid and not duplicated.
- All features contain numeric values.
- Missing, non-finite, and negative values are not allowed.
- Input columns are arranged according to the model's required feature order.

Invalid inputs produce informative error messages.

## Output

The prediction function returns a data frame containing:

- `Probability_M`: predicted probability of malignancy.
- `Predicted_Class`: predicted class, either `B` (benign) or `M` (malignant).

## Data and Model Source

The project uses the Wisconsin Breast Cancer Diagnostic dataset from the UCI Machine Learning Repository.

DOI: [10.24432/C5DW2B](https://doi.org/10.24432/C5DW2B)
