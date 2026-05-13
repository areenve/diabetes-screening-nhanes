# NHANES Undiagnosed Diabetes Screening

This project uses NHANES 2017-March 2020 pre-pandemic data to explore whether simple, non-laboratory primary care variables can identify adults who may have undiagnosed diabetes.

The project is educational and is not a diagnostic medical tool.

## Clinical Question

Can non-laboratory primary care variables identify individuals with likely undiagnosed diabetes?

The screening model focuses on variables that could be collected without lab testing:

- age
- sex
- BMI
- waist circumference
- income-to-poverty ratio

## Data

The analysis uses NHANES 2017-March 2020 pre-pandemic cycles. Processed project data are stored in `data/processed/`.

Key processed files:

- `data/processed/analytic_cohort.rds`
- `data/processed/analytic_cohort_features.rds`

Adults aged 20 and older were included in the analytic cohort.

## Target Definition

Undiagnosed diabetes was defined as:

- HbA1c >= 6.5%
- no self-reported diabetes diagnosis
- not taking diabetes medication

Using this HbA1c-based definition, 284 adults met criteria for undiagnosed diabetes in the analytic data. The survey-weighted prevalence was approximately 2.4%.

## Modeling

The baseline model is a logistic regression using:

```r
undx_dm ~ RIDAGEYR + RIAGENDR + BMXBMI + BMXWAIST + INDFMPIR
```

Baseline performance from the analysis:

- Logistic regression ROC AUC: 0.704
- Logistic regression PR AUC: 0.062
- Rule-based baseline ROC AUC: 0.653, using BMI > 30 and age > 45

The logistic regression model performed better than the simple clinical heuristic and remained the strongest practical model for this screening demo.

## Threshold Selection

Because undiagnosed diabetes is rare, the default classification threshold of 0.50 is not useful for screening. The selected threshold is:

```r
0.03
```

At threshold 0.03, the analysis estimated:

- sensitivity: approximately 85.9%
- specificity: approximately 47.2%

This threshold prioritizes sensitivity, which is appropriate for a screening context where missed cases are more costly than additional follow-up testing.

## Shiny Demo

A simple Shiny demo is available in `app/`. It trains the baseline logistic regression model from `data/processed/analytic_cohort_features.rds` and applies the selected screening threshold of 0.03.

Run the app locally from the project root:

```r
shiny::runApp("app")
```

The app uses only non-laboratory inputs and does not use HbA1c as a model feature. HbA1c is referenced only as the recommended follow-up test for people flagged by the screening threshold.

## Project Structure

- `R/`: data preparation, feature engineering, baseline modeling, model comparison, and threshold scripts
- `analysis/`: Quarto analysis reports
- `data/raw/`: source NHANES extracts used by the project
- `data/processed/`: analytic datasets used for modeling and the Shiny app
- `app/`: Shiny screening demo
- `figures/`: generated figures

## Important Note

This project is an educational screening demonstration. It should not be used to diagnose diabetes or make clinical decisions without appropriate clinical evaluation and confirmatory testing.
