# 08_random_forest_roc.R
# Purpose: ROC curve and AUC for Random Forest classifier
# Input: rf_model object from script 07
# Output: ROC curve figure, AUC value saved to environment

library(pROC)

# ── 1. Get class probabilities ────────────────────────────────────────────────
rf_prob <- predict(rf_model, x_test, type = "prob")

# ── 2. Build ROC curve ────────────────────────────────────────────────────────
rf_roc <- roc(
  response = y_test,
  predictor = rf_prob[, "Tumor"],
  levels = c("Normal", "Tumor"),
  direction = "<"
)

cat("Random Forest AUC:", auc(rf_roc), "
")

# ── 3. Save AUC value ─────────────────────────────────────────────────────────
rf_auc <- as.numeric(auc(rf_roc))

# ── 4. Save ROC curve plot ────────────────────────────────────────────────────
png("results/figures/random_forest_roc_curve.png", width = 700, height = 600)

plot(
  rf_roc,
  col = "darkgreen",
  lwd = 2,
  main = "ROC Curve - Random Forest (TCGA-BRCA)",
  print.auc = TRUE,
  print.auc.x = 0.4,
  print.auc.y = 0.2
)

dev.off()

cat("Script 08 complete.
")

