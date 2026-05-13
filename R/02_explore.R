library(tidyverse)
library(here)
library(janitor)
library(survey)
library(naniar)

demo <- readRDS(here("data", "raw", "P_DEMO.rds"))
ghb  <- readRDS(here("data", "raw", "P_GHB.rds"))
diq  <- readRDS(here("data", "raw", "P_DIQ.rds"))
bmx  <- readRDS(here("data", "raw", "P_BMX.rds"))

# Combine tables 
nhanes <- demo %>%
  left_join(ghb, by = "SEQN") %>%
  left_join(diq, by = "SEQN") %>%
  left_join(bmx, by = "SEQN")

nhanes <- nhanes %>%
  mutate(
    diabetes_prelim = if_else(
      LBXGH >= 6.5 | DIQ010 == 1,
      1,
      0,
      missing = NA_real_
    ),
    
    has_diabetes_lab = if_else(LBXGH >= 6.5, 1, 0, missing = NA_real_),
    
    diagnosed = case_when(
      DIQ010 == "Yes" ~ 1,
      DIQ010 %in% c("No", "Borderline") ~ 0,
      DIQ010 == "Don't know" ~ NA_real_,
      TRUE ~ NA_real_
    ),
    
    on_diabetes_meds = case_when(
      DIQ050 == 1 | DIQ070 == 1 ~ 1,
      TRUE ~ 0
    )
  ) %>%
  filter(
    RIDAGEYR >= 20,
    !is.na(LBXGH)
  ) %>%
  mutate(
    undx_dm = if_else(
      has_diabetes_lab == 1 &
        diagnosed == 0 &
        on_diabetes_meds == 0,
      1,
      0
    )
  )
design <- svydesign(
  ids = ~SDMVPSU,
  strata = ~SDMVSTRA,
  weights = ~WTMECPRP,
  data = nhanes,
  nest = TRUE
)

# nhanes <- readRDS(here("data", "processed", "analytic_cohort.rds"))
