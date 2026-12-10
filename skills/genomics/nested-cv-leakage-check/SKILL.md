---
name: nested-cv-leakage-check
description: Test whether a cross-validated AUC is inflated because features were selected on all training samples before cross-validation. Use for any biomarker classifier that has a feature-selection step.
---

# Nested cross-validation leakage check

## Inputs
Normalized training matrix, binary labels, the published feature list, and an optional independent validation set. Here: `results/section1.rds`.

## Workflow
1. Run `Rscript analysis/02_extend.R` from the repository root (about 2 minutes on 4 cores).
2. On 5 random stratified 10-fold splits, compare on identical folds: features picked once on all training data vs re-picked inside each training fold. Use random forest and LASSO.
3. Record per-fold significant gene counts and overlap with the published list.

## Output
Mean and SD AUC per method, validation AUC, genes kept by LASSO, saved in `results/section2.rds`.

## Human review points
- Folds with fewer than 2 significant genes fall back to the top 29 by p-value. Report how often this happened.
- Decide with the researcher which AUC (nested CV or independent validation) to present as the honest estimate.

## Final checks
- The held-out fold never touched gene selection, SMOTE or tuning.

