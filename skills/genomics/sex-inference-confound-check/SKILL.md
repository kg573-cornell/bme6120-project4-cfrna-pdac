---
name: sex-inference-confound-check
description: Infer patient sex from Y-chromosome genes and XIST in RNA-seq or cfRNA data, then test whether sex is imbalanced between groups and whether a classifier depends on sex-linked genes. Use when metadata lacks sex or before trusting an expression-based classifier.
---

## Inputs
Normalized expression (genes x samples), group labels, the classifier's gene list, and `results/section1.rds` in this repo.

## Workflow
1. Run `Rscript analysis/04_sex_check.R` from the repository root (a few seconds).
2. Sum log2 expression of 8 Y-chromosome genes (RPS4Y1, DDX3Y, KDM5D, UTY, EIF1AY, USP9Y, ZFY, TXLNGY). Call male above 6, female at or below 3, and unclear between.
3. Check that the Y score is bimodal and anti-correlated with XIST before using the calls.
4. Test sex vs group per cohort (Fisher), list classifier genes correlated with the Y score (|Spearman rho| > 0.5), and retrain without them.

## Output
Inferred sex per sample, contingency tables with p-values, sex-linked classifier genes, validation AUC with and without them (`results/ext_sex.rds`).

## Human review points
- Samples with an unclear call need a researcher's decision; never impute them silently.
- Inferred sex is a biological signal, not gender identity. Do not report it per patient.

## Final checks
- Calls are made from expression only, and no external metadata was joined.
