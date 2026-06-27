# 04_roc_auc_analysis.R
# Project: Machine Learning-Based Classification of Breast Cancer Tumor and Normal Samples
# Purpose: Generate ROC curve and calculate AUC for logistic regression model

setwd("C:/Users/arass/Desktop/ml-tcga-brca-classification")

library(tidyverse)
library(pROC)
library(ggplot2)

# Read logistic regression test predictions
predictions <- read.csv(
  "results/tables/logistic_regression_test_predictions.csv",
  check.names = FALSE
)

# Make actual condition a factor
predictions$actual_condition <- factor(
  predictions$actual_condition,
  levels = c("Normal", "Tumor")
)

# Create ROC object
roc_obj <- roc(
  response = predictions$actual_condition,
  predictor = predictions$tumor_probability,
  levels = c("Normal", "Tumor"),
  direction = "<"
)

# Calculate AUC
auc_value <- auc(roc_obj)

# Prepare ROC data for ggplot
roc_data <- data.frame(
  specificity = roc_obj$specificities,
  sensitivity = roc_obj$sensitivities
)

roc_data <- roc_data %>%
  mutate(
    false_positive_rate = 1 - specificity
  )

# Create ROC plot
p <- ggplot(roc_data, aes(x = false_positive_rate, y = sensitivity)) +
  geom_line(linewidth = 1.2) +
  geom_abline(
    intercept = 0,
    slope = 1,
    linetype = "dashed"
  ) +
  labs(
    title = paste0("ROC Curve - Logistic Regression, AUC = ", round(auc_value, 3)),
    x = "False Positive Rate",
    y = "True Positive Rate / Sensitivity"
  ) +
  theme_minimal(base_size = 14)

# Save ROC plot
ggsave(
  filename = "results/figures/logistic_regression_roc_curve.png",
  plot = p,
  width = 7,
  height = 6,
  dpi = 300
)

ggsave(
  filename = "results/figures/logistic_regression_roc_curve.pdf",
  plot = p,
  width = 7,
  height = 6
)

# Save AUC table
auc_table <- data.frame(
  Model = "Logistic Regression",
  AUC = as.numeric(auc_value)
)

write.csv(
  auc_table,
  file = "results/tables/logistic_regression_auc.csv",
  row.names = FALSE
)

# Print results
print(p)
print(auc_table)
print("ROC and AUC analysis completed successfully.")
