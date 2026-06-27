# 05_logistic_regression_coefficients.R
# Project: Machine Learning-Based Classification of Breast Cancer Tumor and Normal Samples
# Purpose: Visualize logistic regression coefficients and annotate features

setwd("C:/Users/arass/Desktop/ml-tcga-brca-classification")

library(tidyverse)
library(ggplot2)

# Load trained logistic regression model
logistic_model <- readRDS(
  "results/models/logistic_regression_model.rds"
)

# Read annotated ML features
ml_features_annotated <- read.csv(
  "results/tables/logistic_regression_top10_features_annotated.csv",
  check.names = FALSE
)

# Extract model coefficients
coef_df <- data.frame(
  feature_name = names(coef(logistic_model)),
  coefficient = as.numeric(coef(logistic_model))
)

# Remove intercept
coef_df <- coef_df %>%
  filter(feature_name != "(Intercept)")

# Add gene annotation
coef_annotated <- coef_df %>%
  left_join(
    ml_features_annotated,
    by = "feature_name"
  )

# Create clean label
coef_annotated <- coef_annotated %>%
  mutate(
    gene_label = ifelse(
      is.na(gene_symbol) | gene_symbol == "",
      gene_id,
      gene_symbol
    ),
    model_direction = ifelse(
      coefficient > 0,
      "Pushes prediction toward Tumor",
      "Pushes prediction toward Normal"
    )
  )

# Save coefficient table
write.csv(
  coef_annotated,
  file = "results/tables/logistic_regression_coefficients_annotated.csv",
  row.names = FALSE
)

# Create coefficient plot
p <- ggplot(
  coef_annotated,
  aes(
    x = reorder(gene_label, coefficient),
    y = coefficient,
    fill = model_direction
  )
) +
  geom_col() +
  coord_flip() +
  labs(
    title = "Logistic Regression Feature Coefficients",
    x = "Gene",
    y = "Model Coefficient",
    fill = "Model Direction"
  ) +
  theme_minimal(base_size = 13)

# Save plot
ggsave(
  filename = "results/figures/logistic_regression_feature_coefficients.png",
  plot = p,
  width = 8,
  height = 6,
  dpi = 300
)

ggsave(
  filename = "results/figures/logistic_regression_feature_coefficients.pdf",
  plot = p,
  width = 8,
  height = 6
)

# Print outputs
print(p)
print(coef_annotated[, c(
  "gene_label",
  "coefficient",
  "model_direction",
  "log2FoldChange",
  "direction_in_tumor"
)])

print("Logistic regression coefficient analysis completed successfully.")
