# cfrna-biomarker-classifier

**Purpose:** rerun the Moore et al. 2025 (Nat Commun) plasma cfRNA pancreatic cancer classifier end to end and check the result against the paper.
**Users:** students and researchers reproducing cfRNA biomarker studies.
**Inputs:** raw count matrix, metadata with group and cohort, gene intrinsic/extrinsic factors.
**Outputs:** DE gene list, CV and validation AUCs (`results/section1.rds`).
**Limitations:** exact AUCs need `smotefamily`; without it `R/smote.R` falls back to a minimal SMOTE and AUCs shift by up to 0.02. Survival analysis is not included (public metadata lacks sex and exact age).
**Dependencies:** R 4.3+, edgeR, randomForest, pROC, smotefamily.
**Testing status:** experimental. Author-tested once with Claude on 2026-12-10: in the class container (R 4.6.0): 29 DE genes, all six AUCs equal to the paper's.
**Maintainers:** kg573-cornell
