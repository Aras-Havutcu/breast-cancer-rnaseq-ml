# 09_annotate_rf_features.R
# Purpose: Annotate top Random Forest features with gene symbols
#          and cross-reference with DESeq2 results
# Input: rf_importance from script 07, DESeq2 results
# Output: Annotated top 15 RF features table

library(biomaRt)
library(dplyr)

# ── 1. Convert importance to dataframe ────────────────────────────────────────
rf_imp_df <- as.data.frame(rf_importance)
rf_imp_df$ensembl_version <- rownames(rf_imp_df)

# ── 2. Sort by MeanDecreaseAccuracy ──────────────────────────────────────────
rf_imp_df <- rf_imp_df[order(rf_imp_df$MeanDecreaseAccuracy, decreasing = TRUE), ]

# ── 3. Strip version numbers ──────────────────────────────────────────────────
rf_imp_df$ensembl_id <- sub("\..*", "", rf_imp_df$ensembl_version)

# ── 4. Take top 15 ───────────────────────────────────────────────────────────
top15_rf <- head(rf_imp_df, 15)

# ── 5. Query biomaRt ─────────────────────────────────────────────────────────
mart <- useMart("ensembl", dataset = "hsapiens_gene_ensembl")

rf_annotation <- getBM(
  attributes = c("ensembl_gene_id", "hgnc_symbol", "description"),
  filters = "ensembl_gene_id",
  values = top15_rf$ensembl_id,
  mart = mart
)

# ── 6. Merge annotation with importance ──────────────────────────────────────
top15_rf_annotated <- merge(
  top15_rf,
  rf_annotation,
  by.x = "ensembl_id",
  by.y = "ensembl_gene_id",
  all.x = TRUE
)

# ── 7. Replace empty symbols with Ensembl ID ─────────────────────────────────
top15_rf_annotated$hgnc_symbol[top15_rf_annotated$hgnc_symbol == ""] <-
  top15_rf_annotated$ensembl_id[top15_rf_annotated$hgnc_symbol == ""]

# ── 8. Load DESeq2 results and merge ─────────────────────────────────────────
deseq2_results <- read.csv("results/tables/deseq2_results_tumor_vs_normal_full_annotated.csv")

top15_rf_final <- merge(
  top15_rf_annotated,
  deseq2_results[, c("ensembl_id_clean", "log2FoldChange", "padj")],
  by.x = "ensembl_id",
  by.y = "ensembl_id_clean",
  all.x = TRUE
)

# ── 9. Sort and view ──────────────────────────────────────────────────────────
top15_rf_final <- top15_rf_final[
  order(top15_rf_final$MeanDecreaseAccuracy, decreasing = TRUE),
]

print(top15_rf_final[, c("hgnc_symbol", "MeanDecreaseAccuracy", "log2FoldChange", "padj")])

# ── 10. Save table ────────────────────────────────────────────────────────────
dir.create("results/tables", recursive = TRUE, showWarnings = FALSE)

write.csv(
  top15_rf_final,
  "results/tables/random_forest_top15_features_annotated.csv",
  row.names = FALSE
)

cat("Script 09 complete.
")

