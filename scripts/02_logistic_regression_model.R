# 02_logistic_regression_model.R
# Project: Machine Learning-Based Classification of Breast Cancer Tumor and Normal Samples
# Purpose: Train/test split and first logistic regression model

setwd("C:/Users/arass/Desktop/ml-tcga-brca-classification")

library(tidyverse)

# Read ML input matrix
ml_input <- read.csv(
  "data/processed/ml_input_top500_variable_genes.csv",
  check.names = TRUE
)

# Check class labels
print(dim(ml_input))
print(table(ml_input$condition))

# Make condition a factor
ml_input$condition <- factor(ml_input$condition, levels = c("Normal", "Tumor"))

# Stratified train/test split
# 70% training, 30% testing
set.seed(123)

normal_idx <- which(ml_input$condition == "Normal")
tumor_idx <- which(ml_input$condition == "Tumor")

train_normal <- sample(normal_idx, size = 14)
train_tumor <- sample(tumor_idx, size = 14)

train_idx <- c(train_normal, train_tumor)
test_idx <- setdiff(seq_len(nrow(ml_input)), train_idx)

train_data <- ml_input[train_idx, ]
test_data <- ml_input[test_idx, ]

# Check split balance
print(table(train_data$condition))
print(table(test_data$condition))

# Define feature columns
feature_cols <- setdiff(colnames(ml_input), c("sample_id", "condition"))

# Feature selection using training data only
# This avoids using test data information during feature selection
gene_variance_train <- apply(train_data[, feature_cols], 2, var)
top10_features <- names(sort(gene_variance_train, decreasing = TRUE))[1:10]

# Save selected features
feature_mapping <- data.frame(
  feature_name = paste0("Feature_", seq_along(top10_features)),
  gene_id = top10_features,
  training_variance = gene_variance_train[top10_features]
)

write.csv(
  feature_mapping,
  file = "results/tables/logistic_regression_top10_features.csv",
  row.names = FALSE
)

# Prepare train and test matrices
train_x <- train_data[, top10_features]
test_x <- test_data[, top10_features]

# Scale using training data only
train_means <- apply(train_x, 2, mean)
train_sds <- apply(train_x, 2, sd)
train_sds[train_sds == 0] <- 1

train_x_scaled <- scale(train_x, center = train_means, scale = train_sds)
test_x_scaled <- scale(test_x, center = train_means, scale = train_sds)

# Rename features to simple names for modeling
colnames(train_x_scaled) <- feature_mapping$feature_name
colnames(test_x_scaled) <- feature_mapping$feature_name

# Create final train/test data frames
train_ml <- data.frame(
  condition = train_data$condition,
  train_x_scaled,
  check.names = FALSE
)

test_ml <- data.frame(
  condition = test_data$condition,
  test_x_scaled,
  check.names = FALSE
)

# Train logistic regression model
logistic_model <- glm(
  condition ~ .,
  data = train_ml,
  family = binomial
)

# Predict on test set
pred_prob <- predict(
  logistic_model,
  newdata = test_ml,
  type = "response"
)

pred_class <- ifelse(pred_prob >= 0.5, "Tumor", "Normal")
pred_class <- factor(pred_class, levels = c("Normal", "Tumor"))

# Confusion matrix
conf_matrix <- table(
  Predicted = pred_class,
  Actual = test_ml$condition
)

# Evaluation metrics
accuracy <- sum(diag(conf_matrix)) / sum(conf_matrix)
sensitivity <- conf_matrix["Tumor", "Tumor"] / sum(conf_matrix[, "Tumor"])
specificity <- conf_matrix["Normal", "Normal"] / sum(conf_matrix[, "Normal"])

metrics <- data.frame(
  Model = "Logistic Regression",
  Accuracy = accuracy,
  Sensitivity = sensitivity,
  Specificity = specificity
)

# Save results
write.csv(
  as.data.frame(conf_matrix),
  file = "results/tables/logistic_regression_confusion_matrix.csv",
  row.names = FALSE
)

write.csv(
  metrics,
  file = "results/tables/logistic_regression_metrics.csv",
  row.names = FALSE
)

predictions <- data.frame(
  sample_id = test_data$sample_id,
  actual_condition = test_ml$condition,
  predicted_condition = pred_class,
  tumor_probability = pred_prob
)

write.csv(
  predictions,
  file = "results/tables/logistic_regression_test_predictions.csv",
  row.names = FALSE
)

saveRDS(
  logistic_model,
  file = "results/models/logistic_regression_model.rds"
)

# Print results
print(conf_matrix)
print(metrics)
print(feature_mapping)
print("Logistic regression model completed successfully.")
