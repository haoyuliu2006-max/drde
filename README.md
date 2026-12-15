# wdbcPrediction

An R package for scoring Wisconsin Diagnostic Breast Cancer (WDBC) measurements with an 18-feature ridge logistic regression model. It was built for the BIO215 group project.

## Install

Install `remotes` once, then install the package from GitHub.

```r
install.packages("remotes")
remotes::install_github("haoyuliu2006-max/drde")
```

## Example

```r
library(wdbcPrediction)

file <- system.file("extdata", "example_input.csv", package = "wdbcPrediction")
cases <- read.csv(file, check.names = FALSE)

prediction_multiple(cases)
prediction_single(cases[1, , drop = FALSE])
```

`wdbc_features()` lists the 18 input columns. Use `check.names = FALSE` to keep spaces in the original column names. The functions return the model score `prob_M` and the predicted class `M` (malignant) or `B` (benign). The default classification threshold is 0.50.

## Model performance

These results use out-of-fold predictions from five-fold nested cross-validation on the WDBC data (212 malignant and 357 benign samples). The package includes the model fitted on the full dataset for new predictions.

| Threshold | Sensitivity | Specificity | False negatives | False positives |
| --- | --- | --- | --- | --- |
| 0.50 | 93.4% | 99.7% | 14 | 1 |
| 0.10 | 98.6% | 87.7% | 3 | 44 |

Lowering the threshold caught more malignant samples and flagged more benign samples. The results are from one dataset and the package is for teaching and research.

[Shiny website](https://yuexuan.shinyapps.io/BIO215_Breast-Cancer-Prediction/) | [WDBC dataset, UCI Machine Learning Repository](https://doi.org/10.24432/C5DW2B) | [Dataset licence, CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
