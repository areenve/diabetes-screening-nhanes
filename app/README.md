# Shiny app

This Shiny app is an educational demo for the NHANES undiagnosed diabetes screening project.

The app trains the baseline logistic regression model from the processed feature data in `data/processed/analytic_cohort_features.rds` and estimates undiagnosed diabetes screening risk from non-laboratory inputs only:

- age
- sex
- BMI
- waist circumference
- income-to-poverty ratio

The selected screening threshold is `0.03`. People with predicted risk greater than or equal to this threshold are flagged for HbA1c follow-up.

Run the app locally from the project root:

```r
shiny::runApp("app")
```

This app is educational only and is not a diagnostic medical tool.
