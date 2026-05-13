library(tidyverse)
library(tidymodels)
library(here)
library(xgboost)

nhanes <- readRDS(here("data", "processed", "analytic_cohort_features.rds"))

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
  )%>%
  drop_na() %>%
  mutate(
    undx_dm = factor(undx_dm, levels = c(0,1)),
    RIAGENDR = as.factor(RIAGENDR),
    age_group = as.factor(age_group),
    bmi_category = as.factor(bmi_category)
  )

set.seed(123)

split <- initial_split(model_data, prop = 0.7, strata = undx_dm)
train_data <- training(split)
test_data  <- testing(split)

# -------------------
# Random Forest
# -------------------
rf_model <- rand_forest(trees = 300) %>%
  set_engine("ranger") %>%
  set_mode("classification") %>%
  fit(undx_dm ~ ., data = train_data)

rf_preds <- predict(rf_model, test_data, type = "prob") %>%
  bind_cols(test_data %>% select(undx_dm))

roc_auc(rf_preds, truth = undx_dm, .pred_1, event_level = "second")
pr_auc(rf_preds, truth = undx_dm, .pred_1, event_level = "second")

# -------------------
# XGBoost
# -------------------
xgb_model <- boost_tree(
  trees = 800,
  learn_rate = 0.03,
  tree_depth = 6,
  min_n = 10
) %>%
  set_engine("xgboost") %>%
  set_mode("classification") %>%
  fit(undx_dm ~ ., data = train_data)

xgb_preds <- predict(xgb_model, test_data, type = "prob") %>%
  bind_cols(test_data %>% select(undx_dm))

roc_auc(xgb_preds, truth = undx_dm, .pred_1, event_level = "second")
pr_auc(xgb_preds, truth = undx_dm, .pred_1, event_level = "second")
