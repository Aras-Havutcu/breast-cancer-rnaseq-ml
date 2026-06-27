# 03_annotate_ml_features.R
# Project: Machine Learning-Based Classification of Breast Cancer Tumor and Normal Samples
# Purpose: Annotate top logistic regression features with gene symbols and DESeq2 results

setwd("C:/Users/arass/Desktop/ml-tcga-brca-classification")

library(tidyverse)

# Read top logistic regression features
ml_features <- read.csv(
  "results/tables/logistic_regression_top10_features.csv",
  check.names = FALSE
)

# Read annotated DESeq2 results from previous project
deseq_annotated <- read.csv(
  "results/tables/deseq2_results_tumor_vs_normal_full_annotated.csv",
  check.names = FALSE
)

# Join ML features with DESeq2 annotation
ml_features_annotated <- ml_features %>%
  left_join(
    deseq_annotated %>%
      dplyr::select(
        gene_id,
        ensembl_id_clean,
        gene_symbol,
        gene_name,
        baseMean,
        log2FoldChange,
        padj
      ),
    by = "gene_id"
  )

# Add interpretation of direction based on DESeq2 log2 fold change
ml_features_annotated <- ml_features_annotated %>%
  mutate(
    direction_in_tumor = case_when(
      log2FoldChange > 1 ~ "Upregulated in Tumor",
      log2FoldChange < -1 ~ "Downregulated in Tumor",
      TRUE ~ "Not strongly changed"
    )
  )

# Save annotated ML features
write.csv(
  ml_features_annotated,
  file = "results/tables/logistic_regression_top10_features_annotated.csv",
  row.names = FALSE
)

# Print result
print(ml_features_annotated[, c(
  "feature_name",
  "gene_id",
  "gene_symbol",
  "gene_name",
  "log2FoldChange",
  "padj",
  "direction_in_tumor"
)])

print("ML feature annotation completed successfully.")
