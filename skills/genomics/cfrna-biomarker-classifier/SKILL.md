---
name: cfrna-biomarker-classifier
description: Reproduce a plasma cell-free RNA cancer classifier (cf-normalization, Wilcoxon DE genes, random forest, cross-validation and independent validation AUCs), using Moore et al. 2025 as the reference. Use when rerunning or modifying a cfRNA biomarker classification analysis.
---

# Reproduce a cfRNA biomarker classifier

## Inputs
- Raw gene count matrix (genes x samples), sample metadata with diagnosis group and cohort, gene intrinsic/extrinsic factors.
- In this repo: `data/pdac_genecount.csv.gz`, `data/pdac_meta.csv`, `data/updated_intrinsic.csv` (public, from the authors' GitHub).

## Workflow
1. Confirm the inputs exist and that the training and validation cohorts are labelled (CEDAR and BCC here).
2. Run `Rscript analysis/01_reproduce.R` from the repository root (about 30 seconds).
3. Check: 18,090 genes after the variance filter; 29 genes at FDR < 0.05; CV AUCs 0.945, 0.965, 0.956 and BCC validation AUCs 0.904, 0.937, 0.896, as published.

## Output
A table of AUCs for PDAC vs benign, vs non-cancer and vs all, for 10-fold CV and validation, saved in `results/section1.rds`.

## Human review points
- If the DE gene count is not 29, stop and ask the researcher before continuing.
- Any AUC that differs from the paper by more than 0.005 needs a written explanation (check that `smotefamily` is installed first).

## Final checks
- Training used only the training cohort. Raw data files were not modified.
- `R/authors/` differs from the authors' code only at the marked SMOTE line.

