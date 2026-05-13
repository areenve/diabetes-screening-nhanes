library(tidyverse)
library(here)

nhanes <- readRDS(here("data", "processed", "analytic_cohort.rds"))

nhanes_features <- nhanes %>%
  mutate(
    age_group = case_when(
      RIDAGEYR < 40 ~ "20-39",
      RIDAGEYR < 60 ~ "40-59",
      RIDAGEYR >= 60 ~ "60+",
      TRUE ~ NA_character_
    ),
    
    obese = if_else(BMXBMI >= 30, 1, 0, missing = NA_real_),
    
    bmi_category = case_when(
      BMXBMI < 25 ~ "normal_or_underweight",
      BMXBMI < 30 ~ "overweight",
      BMXBMI >= 30 ~ "obese",
      TRUE ~ NA_character_
    ),
    
    waist_risk = case_when(
      RIAGENDR == "Male" & BMXWAIST >= 102 ~ 1,
      RIAGENDR == "Female" & BMXWAIST >= 88 ~ 1,
      !is.na(BMXWAIST) ~ 0,
      TRUE ~ NA_real_
    ),
    
    income_low = if_else(INDFMPIR < 1.3, 1, 0, missing = NA_real_),
    
    age_bmi_risk = if_else(RIDAGEYR >= 45 & BMXBMI >= 30, 1, 0, missing = NA_real_)
  )

saveRDS(nhanes_features, here("data", "processed", "analytic_cohort_features.rds"))

nhanes_features <- nhanes_features %>%
  drop_na(age_group, bmi_category, age_bmi_risk)
