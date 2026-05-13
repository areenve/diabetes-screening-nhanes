library(tidyverse)
library(nhanesA)
library(here)

dir.create(here("data", "raw"), recursive = TRUE, showWarnings = FALSE)

# NHANES tables to download (2017–2020 pre-pandemic)
tables <- c(
  "P_DEMO",  # demographics
  "P_GHB",   # HbA1c
  "P_DIQ",   # diabetes questionnaire
  "P_BMX",    # body measurements (BMI, etc.)
  "P_RXQ_RX", # medications
  "P_RHQ"  #pregnancy
)

# Loop through tables and download
for (table in tables) {
  message("Downloading: ", table)
  
  data <- nhanes(table)
  
  saveRDS(data, here("data", "raw", paste0(table, ".rds")))
}