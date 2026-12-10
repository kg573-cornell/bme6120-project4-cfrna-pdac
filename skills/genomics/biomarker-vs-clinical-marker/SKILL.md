---
name: biomarker-vs-clinical-marker
description: Compare a new biomarker score with an existing clinical marker (e.g. CA19-9) by AUC with DeLong tests, a combined model, matched-specificity cutoffs and early- vs late-stage subgroups. Use when judging whether a new diagnostic adds value over the standard test.
---

## Inputs
Per-patient new score (from validation, not training), clinical marker values, diagnosis, stage, cohort. Here: `results/section1.rds`.

## Workflow
1. Run `Rscript analysis/05_ca19_stage.R` from the repository root.
2. Restrict to patients with the clinical marker measured. Report AUC with 95% DeLong CI for the marker, the new score, and a logistic model of both (fit on the training cohort, applied unchanged to validation).
3. Compare AUCs with paired DeLong tests.
4. Fix a threshold for the new score on the training cohort at the marker's clinical-cutoff specificity, then apply it to validation.
5. Repeat AUCs for early-stage (1-2) and late-stage (3-4) cases against all controls.

## Output
AUC tables, DeLong p-values, sensitivity and specificity at cutoffs, stage subgroup AUCs (`results/ext_ca19_stage.rds`).

## Human review points
- Subgroups with fewer than 10 cases: report CIs and say the result is exploratory.
- If the threshold's specificity shifts between cohorts, flag calibration, not just discrimination.

## Final checks
- Training-cohort scores came from cross-validation, never from a model that saw them.
