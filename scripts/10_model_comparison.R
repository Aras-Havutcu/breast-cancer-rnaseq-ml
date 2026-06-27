# 10_model_comparison.R
# Purpose: Compare Logistic Regression and Random Forest performance
# Input: Saved metrics from scripts 02 and 07
# Output: Comparison table and bar chart figure

library(ggplot2)
library(tidyr)

# ── 1. Load logistic regression metrics ──────────────────────────────────────
lr_metrics  <- read.csv("results/tables/logistic_regression_metrics.csv")
lr_auc_file <- read.csv("results/tables/logistic_regression_auc.csv")

# ── 2. Extract values ─────────────────────────────────────────────────────────
lr_accuracy    <- lr_metrics$Accuracy
lr_sensitivity <- lr_metrics$Sensitivity
lr_specificity <- lr_metrics$Specificity
lr_auc         <- lr_auc_file$AUC

# RF values from confusion matrix output in script 07
rf_accuracy    <- 1.0000
rf_sensitivity <- 1.0000
rf_specificity <- 1.0000

# ── 3. Build comparison table ─────────────────────────────────────────────────
comparison_table <- data.frame(
  Model            = c("Logistic Regression", "Random Forest"),
  Accuracy         = c(lr_accuracy,    rf_accuracy),
  Sensitivity      = c(lr_sensitivity, rf_sensitivity),
  Specificity      = c(lr_specificity, rf_specificity),
  AUC              = c(lr_auc,         rf_auc),
  Top_Features_Also_DEG = c(9, 15),
  Interpretability = c("High (coefficients)", "Moderate (importance scores)")
)

print(comparison_table)

# ── 4. Save table ─────────────────────────────────────────────────────────────
write.csv(
  comparison_table,
  "results/tables/model_comparison_lr_vs_rf.csv",
  row.names = FALSE
)

# ── 5. Build comparison figure ────────────────────────────────────────────────
comparison_long <- pivot_longer(
  comparison_table[, c("Model", "Accuracy", "Sensitivity", "Specificity", "AUC")],
  cols      = c("Accuracy", "Sensitivity", "Specificity", "AUC"),
  names_to  = "Metric",
  values_to = "Value"
)

comparison_long$Metric <- factor(
  comparison_long$Metric,
  levels = c("Accuracy", "Sensitivity", "Specificity", "AUC")
)

p_comparison <- ggplot(comparison_long, aes(x = Metric, y = Value, fill = Model)) +
  geom_bar(stat = "identity", position = "dodge", width = 0.6) +
  geom_text(
    aes(label = round(Value, 3)),
    position = position_dodge(width = 0.6),
    vjust = -0.5,
    size  = 3.5,
    fontface = "bold"
  ) +
  scale_fill_manual(values = c("Logistic Regression" = "steelblue",
                                "Random Forest"       = "darkgreen")) +
  scale_y_continuous(limits = c(0, 1.15), breaks = seq(0, 1, 0.2)) +
  geom_hline(yintercept = 1.0, linetype = "dashed", color = "gray50") +
  labs(
    title    = "Model Comparison: Logistic Regression vs Random Forest",
    subtitle = "TCGA-BRCA RNA-seq Classification (n=40)",
    x        = "Metric",
    y        = "Value",
    fill     = "Model"
  ) +
  theme_classic() +
  theme(
    plot.title    = element_text(hjust = 0.5, size = 13),
    plot.subtitle = element_text(hjust = 0.5, size = 10, color = "gray40"),
    legend.position = "top"
  )

png("results/figures/model_comparison_publication.png", width = 800, height = 600)
print(p_comparison)
dev.off()

cat("Script 10 complete.
")

