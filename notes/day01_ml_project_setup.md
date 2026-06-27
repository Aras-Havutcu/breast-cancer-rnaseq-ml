# Day 1 - Machine Learning Project Setup

## Project Title
Machine Learning-Based Classification of Breast Cancer Tumor and Normal Samples Using TCGA-BRCA RNA-seq Data

## Main Goal
The goal of this project is to build a beginner-friendly machine learning workflow using RNA-seq gene expression data to classify breast cancer tumor and normal samples.

## Background
This project builds on my previous TCGA-BRCA RNA-seq differential expression analysis project.

In the previous project, I performed:
- TCGA-BRCA data access
- DESeq2 differential expression analysis
- PCA
- volcano plot
- heatmap
- gene annotation
- GO enrichment analysis

## New Project Direction
This second project will combine bioinformatics, cancer biology, transcriptomics, and machine learning.

## Research Question
Can breast cancer tumor and normal breast tissue samples be classified using RNA-seq gene expression profiles?

## Important ML Rule
The model must be evaluated on data that it has not seen during training.

## Important Limitation
The initial dataset contains only 40 samples, so this will first be treated as a prototype machine learning pipeline. A larger dataset should be used later for stronger conclusions.

## Files Copied from Project 1
- tcga_brca_40_normalized_counts.csv
- tcga_brca_40_metadata_deseq2.csv
- tcga_brca_40_counts_filtered.csv
- deseq2_results_tumor_vs_normal_full_annotated.csv
- deseq2_results_tumor_vs_normal_significant_annotated.csv

## Day 1 Result
The new machine learning project folder was created and the required input files were copied from the previous RNA-seq project.

## Next Step
Day 2 will focus on reading the expression matrix and metadata, checking sample labels, and preparing the machine learning input table.
