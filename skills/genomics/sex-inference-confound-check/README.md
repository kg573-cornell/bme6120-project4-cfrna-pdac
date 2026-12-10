# sex-inference-confound-check

**Purpose:** recover patient sex from expression data and check whether it confounds a classifier.
**Users:** anyone validating an RNA-based diagnostic where sex is missing from metadata.
**Inputs:** normalized expression, group labels, classifier gene list.
**Outputs:** inferred sex, imbalance tests, AUC with and without sex-linked genes.
**Limitations:** cutoffs (6 and 3) were set on this cfRNA dataset. Check the Y score distribution on new data first.
**Dependencies:** R 4.3, randomForest, pROC.
**Testing status:** experimental. Author-tested once with Claude on 2026-12-10: 151 M, 97 F, 0 unclear; 19 of 20 CEDAR PDAC male.
**Maintainers:** kg573-cornell
