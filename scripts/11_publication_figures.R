# 11_publication_figures.R
# Purpose: Generate publication-quality figures for portfolio
# Input: Saved model objects and data from previous scripts
# Output: Combined ROC curve, annotated RF importance plot

library(ggplot2)
library(pROC)
library(dplyr)

# ── 1. Reload LR predictions and rebuild ROC ──────────────────────────────────
lr_predictions <- read.csv("results/tables/logistic_regression_test_predictions.csv")

lr_roc <- roc(
  response  = lr_predictions$actual_condition,
  predictor = lr_predictions$tumor_probability,
  levels    = c("Normal", "Tumor"),
  direction = "<"
)

# ── 2. RF ROC should be in environment from script 08 ─────────────────────────
# If not, rebuild from saved probabilities
rf_prob <- predict(rf_model, x_test, type = "prob")

rf_roc <- roc(
  response  = y_test,
  predictor = rf_prob[, "Tumor"],
  levels    = c("Normal", "Tumor"),
  direction = "<"
)

# ── 3. Combined ROC curve ─────────────────────────────────────────────────────
png("results/figures/roc_curves_combined.png", width = 700, height = 650)

plot(
  lr_roc,
  col  = "steelblue",
  lwd  = 2.5,
  main = "ROC Curves: Logistic Regression vs Random Forest
TCGA-BRCA RNA-seq Classification (n=40)",
  cex.main = 1.1
)

plot(rf_roc, col = "darkgreen", lwd = 2.5, add = TRUE)

abline(a = 0, b = 1, lty = 2, col = "gray60")

legend(
  "bottomright",
  legend = c(
    paste("Logistic Regression (AUC =", round(auc(lr_roc), 3), ")"),
    paste("Random Forest (AUC =",       round(auc(rf_roc), 3), ")")
  ),
  col = c("steelblue", "darkgreen"),
  lwd = 2.5,
  bty = "n",
  cex = 1.0
)

dev.off()

# ── 4. Annotated RF importance plot ───────────────────────────────────────────
top15_rf_final <- read.csv("results/tables/random_forest_top15_features_annotated.csv")

imp_labeled <- top15_rf_final[, c("hgnc_symbol", "MeanDecreaseAccuracy")]
imp_labeled <- imp_labeled[order(imp_labeled$MeanDecreaseAccuracy, decreasing = FALSE), ]
imp_labeled$hgnc_symbol <- factor(imp_labeled$hgnc_symbol, levels = imp_labeled$hgnc_symbol)

p_importance <- ggplot(imp_labeled, aes(x = MeanDecreaseAccuracy, y = hgnc_symbol)) +
  geom_point(color = "darkgreen", size = 3.5) +
  geom_segment(
    aes(x    = min(MeanDecreaseAccuracy) - 0.02,
        xend = MeanDecreaseAccuracy,
        y    = hgnc_symbol,
        yend = hgnc_symbol),
    color = "gray70"
  ) +
  labs(
    title    = "Top 15 Important Genes - Random Forest",
    subtitle = "TCGA-BRCA RNA-seq Classification (n=40)",
    x        = "Mean Decrease Accuracy",
    y        = "Gene"
  ) +
  theme_classic() +
  theme(
    plot.title    = element_text(hjust = 0.5, size = 13),
    plot.subtitle = element_text(hjust = 0.5, size = 10, color = "gray40"),
    axis.text.y   = element_text(size = 10)
  )

png("results/figures/random_forest_importance_annotated.png", width = 750, height = 650)
print(p_importance)
dev.off()

cat("Script 11 complete.
")

