library(tidymodels)
library(here)

nhanes <- readRDS(here("data","processed","analytic_cohort_features.rds"))

model_data <- nhanes %>%
  select(
    undx_dm,
    RIDAGEYR,
    RIAGENDR,
    BMXBMI,
    BMXWAIST,
    INDFMPIR,
    obese,
    age_group,
    bmi_category,
    waist_risk,
    income_low,
    age_bmi_risk
  ) %>%
  drop_na() %>%
  mutate(
    undx_dm = factor(undx_dm, levels = c(0, 1)),
    RIAGENDR = as.factor(RIAGENDR),
    age_group = as.factor(age_group),
    bmi_category = as.factor(bmi_category)
  )

# split again
set.seed(123)
split <- initial_split(model_data, prop = 0.7, strata = undx_dm)

train_data <- training(split)
test_data  <- testing(split)

# model
xgb_spec <- boost_tree(
  trees = tune(),
  tree_depth = tune(),
  learn_rate = tune(),
  min_n = tune()
) %>%
  set_engine("xgboost") %>%
  set_mode("classification")

workflow <- workflow() %>%
  add_model(xgb_spec) %>%
  add_formula(undx_dm ~ .)

folds <- vfold_cv(train_data, v = 5)

grid <- grid_regular(
  trees(range = c(200, 800)),
  tree_depth(range = c(3, 8)),
  learn_rate(range = c(-3, -1)),
  min_n(range = c(5, 20)),
  levels = 3
)

tuned <- tune_grid(
  workflow,
  resamples = folds,
  grid = grid,
  metrics = metric_set(roc_auc)
)

best <- select_best(tuned, metric = "roc_auc")

final_model <- finalize_workflow(workflow, best)

fit_model <- fit(final_model, data = train_data)

preds <- predict(fit_model, test_data, type = "prob") %>%
  bind_cols(test_data %>% select(undx_dm))

roc_auc(preds, truth = undx_dm, .pred_1, event_level = "second")

pr_auc(preds, truth = undx_dm, .pred_1, event_level = "second")
