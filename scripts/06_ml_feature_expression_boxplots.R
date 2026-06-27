# 06_ml_feature_expression_boxplots.R
# Project: Machine Learning-Based Classification of Breast Cancer Tumor and Normal Samples
# Purpose: Visualize expression of top logistic regression features by condition

setwd("C:/Users/arass/Desktop/ml-tcga-brca-classification")

library(tidyverse)
library(ggplot2)

# Read ML input matrix
ml_input <- read.csv(
  "data/processed/ml_input_top500_variable_genes.csv",
  check.names = FALSE
)

# Read annotated ML features
ml_features <- read.csv(
  "results/tables/logistic_regression_top10_features_annotated.csv",
  check.names = FALSE
)

# Get selected gene IDs
selected_genes <- ml_features$gene_id

# Create long-format expression table
expr_long <- ml_input %>%
  dplyr::select(sample_id, condition, all_of(selected_genes)) %>%
  pivot_longer(
    cols = all_of(selected_genes),
    names_to = "gene_id",
    values_to = "expression"
  )

# Add gene symbols
expr_long <- expr_long %>%
  left_join(
    ml_features %>%
      dplyr::select(gene_id, gene_symbol, gene_name, log2FoldChange, direction_in_tumor),
    by = "gene_id"
  )

# Create clean gene label
expr_long <- expr_long %>%
  mutate(
    gene_label = ifelse(
      is.na(gene_symbol) | gene_symbol == "",
      gene_id,
      gene_symbol
    ),
    condition = factor(condition, levels = c("Normal", "Tumor"))
  )

# Save expression table
write.csv(
  expr_long,
  file = "results/tables/logistic_regression_top10_feature_expression_long.csv",
  row.names = FALSE
)

# Create boxplot
p <- ggplot(expr_long, aes(x = condition, y = expression, fill = condition)) +
  geom_boxplot(alpha = 0.7, outlier.shape = NA) +
  geom_jitter(width = 0.15, alpha = 0.7, size = 1.8) +
  facet_wrap(~ gene_label, scales = "free_y", ncol = 5) +
  labs(
    title = "Expression of Top Logistic Regression Features",
    x = "Condition",
    y = "Log2 normalized expression"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    strip.text = element_text(face = "bold")
  )

# Save plot
ggsave(
  filename = "results/figures/logistic_regression_top10_feature_expression_boxplots.png",
  plot = p,
  width = 11,
  height = 7,
  dpi = 300
)

ggsave(
  filename = "results/figures/logistic_regression_top10_feature_expression_boxplots.pdf",
  plot = p,
  width = 11,
  height = 7
)

# Print plot and summary
print(p)
print(expr_long %>%
  group_by(gene_label, condition) %>%
  summarise(mean_expression = mean(expression), .groups = "drop"))

print("ML feature expression boxplots created successfully.")
