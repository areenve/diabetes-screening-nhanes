library(shiny)
library(tidyverse)
library(tidymodels)
library(here)

threshold <- 0.03

model_data <- readRDS(here("data", "processed", "analytic_cohort_features.rds")) %>%
  select(
    undx_dm,
    RIDAGEYR,
    RIAGENDR,
    BMXBMI,
    BMXWAIST,
    INDFMPIR
  ) %>%
  drop_na() %>%
  mutate(
    undx_dm = factor(undx_dm, levels = c(0, 1)),
    RIAGENDR = factor(RIAGENDR, levels = c("Male", "Female"))
  )

baseline_fit <- logistic_reg() %>%
  set_engine("glm") %>%
  set_mode("classification") %>%
  fit(
    undx_dm ~ RIDAGEYR + RIAGENDR + BMXBMI + BMXWAIST + INDFMPIR,
    data = model_data
  )

ui <- fluidPage(
  tags$head(
    tags$style(HTML("
      body {
        background: #f7f9fb;
        color: #1f2933;
      }
      .container-fluid {
        max-width: 980px;
      }
      .app-header {
        margin: 28px 0 18px;
      }
      .app-header h1 {
        font-size: 30px;
        font-weight: 700;
        margin-bottom: 8px;
      }
      .app-header p {
        color: #52606d;
        font-size: 16px;
        line-height: 1.45;
        max-width: 780px;
      }
      .panel {
        background: #ffffff;
        border: 1px solid #d9e2ec;
        border-radius: 8px;
        padding: 20px;
        margin-bottom: 18px;
      }
      .metric-label {
        color: #627d98;
        font-size: 14px;
        font-weight: 600;
        margin-bottom: 4px;
      }
      .risk-value {
        font-size: 42px;
        font-weight: 700;
        color: #102a43;
        line-height: 1.1;
      }
      .threshold-value {
        font-size: 24px;
        font-weight: 700;
        color: #243b53;
      }
      .recommendation {
        border-radius: 8px;
        font-size: 18px;
        font-weight: 700;
        margin-top: 16px;
        padding: 14px 16px;
      }
      .recommendation.flag {
        background: #fff4e5;
        border: 1px solid #f0b429;
        color: #8d2b0b;
      }
      .recommendation.clear {
        background: #e3f9e5;
        border: 1px solid #57ae5b;
        color: #1b5e20;
      }
      .disclaimer {
        color: #627d98;
        font-size: 14px;
        margin-top: 12px;
      }
    "))
  ),
  div(
    class = "app-header",
    h1("Undiagnosed Diabetes Screening Demo"),
    p(
      "This demo uses a baseline logistic regression model trained on NHANES processed data. ",
      "The model uses age, sex, BMI, waist circumference, and income-to-poverty ratio only; ",
      "no laboratory values are used as inputs."
    )
  ),
  fluidRow(
    column(
      width = 5,
      div(
        class = "panel",
        h3("Screening inputs"),
        numericInput(
          "age",
          "Age",
          value = 50,
          min = 20,
          max = 80,
          step = 1
        ),
        selectInput(
          "sex",
          "Sex",
          choices = c("Male", "Female"),
          selected = "Female"
        ),
        numericInput(
          "bmi",
          "BMI",
          value = 30,
          min = 10,
          max = 100,
          step = 0.1
        ),
        numericInput(
          "waist",
          "Waist circumference (cm)",
          value = 100,
          min = 40,
          max = 220,
          step = 0.1
        ),
        numericInput(
          "income",
          "Income-to-poverty ratio",
          value = 2.5,
          min = 0,
          max = 5,
          step = 0.1
        )
      )
    ),
    column(
      width = 7,
      div(
        class = "panel",
        div(class = "metric-label", "Predicted risk"),
        div(class = "risk-value", textOutput("risk_pct", inline = TRUE)),
        hr(),
        div(class = "metric-label", "Selected threshold"),
        div(class = "threshold-value", textOutput("threshold", inline = TRUE)),
        uiOutput("recommendation"),
        div(
          class = "disclaimer",
          "This is an educational screening demo, not a diagnostic medical tool."
        )
      )
    )
  )
)

server <- function(input, output, session) {
  new_person <- reactive({
    tibble(
      RIDAGEYR = input$age,
      RIAGENDR = factor(input$sex, levels = c("Male", "Female")),
      BMXBMI = input$bmi,
      BMXWAIST = input$waist,
      INDFMPIR = input$income
    )
  })

  predicted_risk <- reactive({
    predict(baseline_fit, new_person(), type = "prob") %>%
      pull(.pred_1)
  })

  output$risk_pct <- renderText({
    scales::percent(predicted_risk(), accuracy = 0.1)
  })

  output$threshold <- renderText({
    scales::percent(threshold, accuracy = 0.1)
  })

  output$recommendation <- renderUI({
    risk <- predicted_risk()

    if (risk >= threshold) {
      div(class = "recommendation flag", "Flag for HbA1c follow-up")
    } else {
      div(class = "recommendation clear", "Not flagged at selected threshold")
    }
  })
}

shinyApp(ui = ui, server = server)
