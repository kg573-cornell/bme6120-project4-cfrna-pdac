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
3. Check: 18,090 genes after the variance filter; 29 genes at FDR < 0.05; BCC validation AUCs near the published 0.896 to 0.937.

## Output
A table of AUCs for PDAC vs benign, vs non-cancer and vs all, for 10-fold CV and validation, saved in `results/section1.rds`.

## Human review points
- If the DE gene count is not 29, stop and ask the researcher before continuing.
- AUC differences larger than 0.03 from the paper need a written explanation.

## Final checks
- Training used only the training cohort. Raw data files were not modified.
- `R/authors/` differs from the authors' code only at the marked SMOTE line.

