# nested-cv-leakage-check

**Purpose:** test whether a published cross-validated AUC is inflated by feature selection done before cross-validation.
**Users:** anyone reviewing a biomarker classifier.
**Inputs:** normalized training matrix, labels, published feature list, optional validation set.
**Outputs:** paired AUCs (published vs nested selection) for random forest and LASSO over 5 fold splits.
**Limitations:** with few positive cases (18 PDAC per training fold here) per-fold gene selection is unstable, so nested CV can also underestimate performance.
**Dependencies:** R 4.3, randomForest, pROC, glmnet.
**Testing status:** experimental. Author-tested once with Claude on 2026-12-10 in the class container.
**Maintainers:** kg573-cornell
