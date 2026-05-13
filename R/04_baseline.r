library(tidyverse)
library(here)
library(tidymodels)

nhanes <- readRDS(here("data", "processed", "analytic_cohort.rds"))

model_data <- nhanes %>%
  select(
    undx_dm,
    RIDAGEYR,
    RIAGENDR,
    BMXBMI,
    BMXWAIST,
    INDFMPIR
  ) %>%
  drop_na()

model_data <- model_data %>%
  mutate(
    undx_dm = factor(undx_dm, levels = c(0, 1)),
  )

set.seed(123)

split <- initial_split(
  model_data,
  prop = 0.7,
  strata = undx_dm
)

train_data <- training(split)
test_data  <- testing(split)

baseline_fit <- logistic_reg() %>%
  set_engine("glm") %>%
  set_mode("classification") %>%
  fit(
    undx_dm ~ RIDAGEYR + RIAGENDR + BMXBMI + BMXWAIST + INDFMPIR,
    data = train_data
  )

preds <- predict(baseline_fit, test_data, type = "prob") %>%
  bind_cols(test_data %>% select(undx_dm))

roc_auc(preds, truth = undx_dm, .pred_1, event_level = "second")
pr_auc(preds, truth = undx_dm, .pred_1, event_level = "second")

rule_pred <- test_data %>%
  mutate(
    rule = if_else(BMXBMI > 30 & RIDAGEYR > 45, 1, 0)
  )

roc_auc(rule_pred, truth = undx_dm, rule, event_level = "second")

class_preds <- preds %>%
  mutate(
    .pred_class = if_else(.pred_1 > 0.05, 1, 0) %>% factor(levels = c(0,1))
  )

conf_mat(class_preds, truth = undx_dm, estimate = .pred_class)

sens(class_preds, truth = undx_dm, estimate = .pred_class, event_level = "second")

spec(class_preds, truth = undx_dm, estimate = .pred_class, event_level = "second")
