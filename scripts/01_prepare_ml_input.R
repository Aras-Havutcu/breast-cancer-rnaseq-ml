# 01_prepare_ml_input.R
# Project: Machine Learning-Based Classification of Breast Cancer Tumor and Normal Samples
# Purpose: Prepare RNA-seq expression matrix for machine learning

setwd("C:/Users/arass/Desktop/ml-tcga-brca-classification")

library(tidyverse)

# Read normalized RNA-seq counts
norm_counts <- read.csv(
  "data/processed/tcga_brca_40_normalized_counts.csv",
  row.names = 1,
  check.names = FALSE
)

# Read metadata
metadata <- read.csv(
  "data/processed/tcga_brca_40_metadata_deseq2.csv",
  row.names = 1,
  check.names = FALSE
)

# Check dimensions
print(dim(norm_counts))
print(dim(metadata))

# Match metadata order with expression matrix columns
metadata <- metadata[colnames(norm_counts), , drop = FALSE]

# Check sample matching
print(all(colnames(norm_counts) == rownames(metadata)))

# Create condition column if needed
if (!("condition" %in% colnames(metadata))) {
  metadata$condition <- ifelse(
    metadata$sample_type == "Primary Tumor",
    "Tumor",
    "Normal"
  )
}

# Make condition a factor
metadata$condition <- factor(metadata$condition, levels = c("Normal", "Tumor"))

# Check class labels
print(table(metadata$condition))

# Log2 transform normalized counts
expr_log2 <- log2(norm_counts + 1)

# Transpose matrix: samples as rows, genes as columns
ml_matrix_all <- as.data.frame(t(expr_log2))

# Add sample ID and condition label
ml_matrix_all$sample_id <- rownames(ml_matrix_all)
ml_matrix_all$condition <- metadata$condition

# Move sample_id and condition to the first columns
ml_matrix_all <- ml_matrix_all %>%
  dplyr::select(sample_id, condition, everything())

# Save full ML matrix
write.csv(
  ml_matrix_all,
  file = "data/processed/ml_input_all_genes_log2_normalized.csv",
  row.names = FALSE
)

# Calculate gene variance across samples
gene_variance <- apply(expr_log2, 1, var)

# Select top 500 most variable genes
top500_genes <- names(sort(gene_variance, decreasing = TRUE))[1:500]

# Create top 500 feature matrix
ml_matrix_top500 <- as.data.frame(t(expr_log2[top500_genes, ]))

# Add sample ID and condition
ml_matrix_top500$sample_id <- rownames(ml_matrix_top500)
ml_matrix_top500$condition <- metadata$condition

# Move sample_id and condition to first columns
ml_matrix_top500 <- ml_matrix_top500 %>%
  dplyr::select(sample_id, condition, everything())

# Save top 500 ML matrix
write.csv(
  ml_matrix_top500,
  file = "data/processed/ml_input_top500_variable_genes.csv",
  row.names = FALSE
)

# Save top 500 gene list
top500_gene_table <- data.frame(
  gene_id = top500_genes,
  variance = gene_variance[top500_genes]
)

write.csv(
  top500_gene_table,
  file = "results/tables/top500_variable_genes.csv",
  row.names = FALSE
)

# Print final checks
print(dim(ml_matrix_all))
print(dim(ml_matrix_top500))
print(table(ml_matrix_top500$condition))
print(head(ml_matrix_top500[, 1:6]))

print("ML input preparation completed successfully.")
