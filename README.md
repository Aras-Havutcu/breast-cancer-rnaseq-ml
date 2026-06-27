# Machine Learning-Based Classification of Breast Cancer Tumor and Normal Samples Using TCGA-BRCA RNA-seq Data

A bioinformatics portfolio project demonstrating end-to-end RNA-seq analysis,
differential expression, and machine learning classification using real cancer genomics data.

## Overview

Breast cancer is one of the most common cancers worldwide. Distinguishing tumor tissue
from normal tissue at the molecular level is a fundamental step in understanding cancer biology
and developing diagnostic tools.

This project uses publicly available RNA-seq data from The Cancer Genome Atlas Breast Cancer
(TCGA-BRCA) dataset to:

- Perform differential expression analysis using DESeq2
- Build and compare two machine learning classifiers (Logistic Regression and Random Forest)
- Identify candidate informative genes selected by both statistical and machine learning approaches
- Evaluate model performance using Accuracy, Sensitivity, Specificity, and AUC

> **Note:** This is a proof-of-concept project using 40 samples (20 tumor, 20 normal).
> Results should not be interpreted as clinically validated findings.

> **Related project:** For the full differential expression analysis pipeline (DESeq2, PCA,
> volcano plot, heatmap, GO enrichment) see Project 1: [rnaseq-tcga-brca](your-link-here)

## Tools and Technologies

| Category | Tools |
|----------|-------|
| Language | R |
| Data Access | TCGAbiolinks |
| Differential Expression | DESeq2 |
| Gene Annotation | biomaRt |
| Machine Learning | caret, randomForest, glmnet |
| Visualization | ggplot2, pROC, pheatmap |
| Enrichment Analysis | clusterProfiler |

## Dataset

- **Source:** The Cancer Genome Atlas Breast Cancer (TCGA-BRCA)
- **Data type:** RNA-seq gene expression (STAR counts)
- **Samples:** 40 total
  - 20 Primary Tumor samples
  - 20 Solid Normal Tissue samples
- **Access:** Downloaded via TCGAbiolinks R package
- **Processing:** Raw counts normalized using DESeq2 variance stabilizing transformation (VST)
- **Feature selection:** Top 500 highest variance genes selected for machine learning

## Project Structure

```
ml-tcga-brca-classification/
|
|-- data/
|   |-- raw/                  # Raw TCGA download files
|   |-- processed/            # Normalized count matrix, metadata
|
|-- results/
|   |-- figures/              # All plots and visualizations
|   |-- tables/               # All CSV output files
|   |-- models/               # Saved model objects
|
|-- scripts/
|   |-- 00_setup_check.R
|   |-- 01_prepare_ml_dataset.R
|   |-- 02_logistic_regression_model.R
|   |-- 03_annotate_ml_features.R
|   |-- 04_roc_auc_analysis.R
|   |-- 05_logistic_regression_coefficients.R
|   |-- 06_ml_feature_expression_boxplots.R
|   |-- 07_random_forest_model.R
|   |-- 08_random_forest_roc.R
|   |-- 09_annotate_rf_features.R
|   |-- 10_model_comparison.R
|   |-- 11_publication_figures.R
|
|-- notes/                    # Personal learning notes
|-- README.md
```

## Results

### Differential Expression Analysis
- Identified thousands of differentially expressed genes between tumor and normal tissue
- Top upregulated genes in tumor included **COL10A1**, **MMP11**, and **KIFC1**
- Top downregulated genes in tumor included **ADH1B**, **ADIPOQ**, and **LEP**
- GO Biological Process enrichment revealed tumor samples were enriched for cell division,
  DNA replication, and mitotic processes

### Machine Learning Classification

| Model | Accuracy | Sensitivity | Specificity | AUC |
|-------|----------|-------------|-------------|-----|
| Logistic Regression | 0.917 | 0.833 | 1.000 | 0.889 |
| Random Forest | 1.000 | 1.000 | 1.000 | 1.000 |

### Key Findings
- Both models selected genes that were also statistically significant in DESeq2
- Random Forest identified 15 candidate informative genes, all with padj < 0.05
- Logistic Regression identified 10 candidate informative genes, 9 with padj < 0.05
- Top Random Forest features included **COL10A1**, **KIF20A**, **KIFC1**, and **INHBA** --
  genes with known roles in cancer cell proliferation and tumor microenvironment remodeling
- The convergence of machine learning feature selection and differential expression analysis
  suggests these genes capture a robust biological signal in this dataset

> **Important:** All results are based on a small sample (n=40) and represent a
> proof-of-concept analysis. These findings require validation in larger independent cohorts.

## Figures

### ROC Curves: Logistic Regression vs Random Forest
![ROC](results/figures/roc_curves_combined.png)

### Model Performance Comparison
![Comparison](results/figures/model_comparison_publication.png)

### Random Forest Feature Importance
![Importance](results/figures/random_forest_importance_annotated.png)

### Logistic Regression Coefficients
![Coefficients](results/figures/logistic_regression_feature_coefficients.png)

### Top Feature Expression by Condition
![Boxplots](results/figures/logistic_regression_top10_feature_expression_boxplots.png)

## Biological Interpretation

The candidate informative genes identified by Random Forest cluster around three
biological themes consistent with known breast cancer biology:

**Cell division and proliferation**
KIF20A and KIFC1 are kinesin motor proteins essential for mitotic spindle organization.
Both were significantly upregulated in tumor samples, consistent with the hyperproliferative
nature of cancer cells.

**Extracellular matrix remodeling**
COL10A1 (collagen type X) and ADAMTS5 (matrix metalloprotease) reflect extensive
remodeling of the tumor microenvironment. COL10A1 was among the most strongly
upregulated genes (log2FC = 6.95), suggesting active stromal reorganization.

**Metabolic and cytoskeletal changes**
PPP1R12B and PGM5 were downregulated in tumor tissue, reflecting metabolic
reprogramming and loss of normal cytoskeletal regulation -- hallmarks of cancer
cell transformation.

The convergence between machine learning feature selection and DESeq2 differential
expression analysis strengthens confidence that these genes represent meaningful
biological signal rather than statistical artifacts, even within the constraints
of a small sample size.

## Limitations and Future Directions

### Limitations
- Small sample size (n=40) limits generalizability of findings
- Results have not been validated in an independent cohort
- Machine learning models were not cross-validated due to sample size constraints
- Identified genes are referred to as candidate informative genes, not biomarkers,
  as biomarker status requires extensive clinical validation

### Future Directions
- Expand analysis to the full TCGA-BRCA cohort (1,000+ samples)
- Apply k-fold cross-validation for more robust performance estimates
- Integrate multi-omics data (methylation, copy number variation)
- Explore deep learning approaches using genomic foundation models
- Validate top candidate genes against independent datasets (GEO, METABRIC)

## Author

**Aras Havutcu**

Biology graduate with a strong interest in bioinformatics, transcriptomics, cancer biology, computational biology, and AI-driven analysis of omics data. This repository is part of my portfolio documenting hands-on projects in RNA-seq analysis, machine learning, and biological data science.

- GitHub: [https://github.com/Aras-Havutcu]
- LinkedIn: [https://www.linkedin.com/in/aras-h-9aba4a264/]

## Acknowledgements

- Data accessed from The Cancer Genome Atlas (TCGA) via TCGAbiolinks
- DESeq2 methodology: Love et al., 2014, Genome Biology
- Random Forest methodology: Breiman, 2001, Machine Learning
- Analysis conducted as part of a bioinformatics portfolio project
