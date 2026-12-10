# cfrna-biomarker-classifier

**Purpose:** rerun the Moore et al. 2025 (Nat Commun) plasma cfRNA pancreatic cancer classifier end to end and check the result against the paper.
**Users:** students and researchers reproducing cfRNA biomarker studies.
**Inputs:** raw count matrix, metadata with group and cohort, gene intrinsic/extrinsic factors.
**Outputs:** DE gene list, CV and validation AUCs (`results/section1.rds`).
**Limitations:** SMOTE is reimplemented in `R/smote.R` because `smotefamily` was not installable, so AUCs differ from the paper by up to about 0.01. Survival analysis is not included (public metadata lacks sex and exact age).
**Dependencies:** R 4.3, edgeR, randomForest, pROC.
**Testing status:** experimental. Author-tested once with Claude on 2026-12-10: 29 DE genes, validation AUCs 0.894, 0.936, 0.887.
**Maintainers:** kg573-cornell
