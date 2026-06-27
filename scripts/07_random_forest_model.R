# 07_random_forest_model.R
# Purpose: Train a Random Forest classifier on TCGA-BRCA RNA-seq data
# Input: ml_input_top500_variable_genes.csv
# Output: RF model, confusion matrix, importance plot

library(randomForest)
library(caret)

# ── 1. Load ML matrix ──────────────────────────────────────────────────────────
ml_matrix <- read.csv("data/processed/ml_input_top500_variable_genes.csv",
                      row.names = 1)

# ── 2. Prepare features and labels ────────────────────────────────────────────
X <- ml_matrix[, !colnames(ml_matrix) %in% "condition"]
y <- factor(ml_matrix$condition)

# ── 3. Train/test split (same seed as logistic regression) ────────────────────
set.seed(42)
train_idx <- createDataPartition(y, p = 0.7, list = FALSE)

x_train <- X[train_idx, ]
x_test  <- X[-train_idx, ]
y_train <- y[train_idx]
y_test  <- y[-train_idx]

cat("Training samples:", nrow(x_train), "
")
cat("Test samples:", nrow(x_test), "
")
cat("Training class distribution:
")
print(table(y_train))

# ── 4. Train Random Forest ────────────────────────────────────────────────────
set.seed(123)
rf_model <- randomForest(
  x = x_train,
  y = y_train,
  ntree = 500,
  importance = TRUE
)

print(rf_model)

# ── 5. Predict on test set ────────────────────────────────────────────────────
rf_pred <- predict(rf_model, x_test)

# ── 6. Confusion matrix ───────────────────────────────────────────────────────
rf_conf_matrix <- confusionMatrix(
  data = rf_pred,
  reference = y_test,
  positive = "Tumor"
)

print(rf_conf_matrix)

# ── 7. Feature importance ─────────────────────────────────────────────────────
rf_importance <- importance(rf_model)

# ── 8. Save importance plot ───────────────────────────────────────────────────
dir.create("results/figures", recursive = TRUE, showWarnings = FALSE)

png("results/figures/random_forest_top15_importance.png", width = 800, height = 600)
varImpPlot(
  rf_model,
  n.var = 15,
  main = "Top 15 Important Genes (Random Forest)"
)
dev.off()

cat("Script 07 complete.
")

