# biomarker-vs-clinical-marker

**Purpose:** judge whether a new diagnostic score adds value over the standard clinical marker, overall and in early-stage disease.
**Users:** anyone evaluating a candidate diagnostic biomarker.
**Inputs:** new score, clinical marker values, diagnosis, stage, cohort.
**Outputs:** AUCs with CIs, DeLong tests, combined model, cutoff performance, stage subgroups.
**Limitations:** small subgroups give wide CIs; pooled-cohort results mix CV and validation scores.
**Dependencies:** R 4.3, pROC.
**Testing status:** experimental. Author-tested once with Claude on 2026-12-10 (BCC: cfRNA 0.88 vs CA19-9 0.80, p = 0.30).
**Maintainers:** kg573-cornell
