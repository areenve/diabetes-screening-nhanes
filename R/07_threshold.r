library(tidyverse)
library(tidymodels)
library(here)

##source("R/04_baseline.R")

thresholds <- c(0.03, 0.05, 0.07, 0.10, 0.15, 0.20)

threshold_results <- map_df(thresholds, function(t) {
  temp <- preds %>%
    mutate(
      pred_class = if_else(.pred_1 > t, 1, 0) %>%
        factor(levels = c(0, 1))
    )
  
  tibble(
    threshold = t,
    sensitivity = sens(temp, truth = undx_dm, estimate = pred_class, event_level = "second")$.estimate,
    specificity = spec(temp, truth = undx_dm, estimate = pred_class, event_level = "second")$.estimate
  )
})

threshold_results
