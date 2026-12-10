# Section 1 add-on: the paper's key methods result. Same pipeline with plain TPM
# instead of cf-normalization (authors' no_intrinsic_norm.R). Paper: training AUC 0.916,
# validation AUC 0.682 (Supp. Figs. S12-13).
suppressPackageStartupMessages({library(edgeR); library(randomForest); library(pROC)})
source("R/authors/normalization.R"); source("R/authors/DE_wilcox.R")
source("R/authors/classification_functions.R"); source("R/smote.R")
rna = read.csv("data/pdac_genecount.csv.gz", row.names = 1); meta = read.csv("data/pdac_meta.csv")
meta$Group[meta$Group %in% c("Islet Cell Tumor", "Cancer_other")] = "Other Cancer"
meta$Group[meta$Group == "Benign Pancreas"] = "Benign"
it = meta$Cohort == "CEDAR"; iv = meta$Cohort == "BCC"
owd = setwd("data"); X = tpm(rna); setwd(owd)          # tpm() reads g_to_e.csv from the working dir
tr = X[, it]; va = X[, iv]; keep = apply(tr, 1, var) > 1; tr = tr[keep, ]; va = va[keep, ]
DE = DE_wilcox(tr, meta$Group[it] == "PDAC"); g = DE$genes[as.numeric(DE$FDR) < 0.05]
cat("TPM: genes after filter", nrow(tr), " DE genes", length(g), "\n")
lt = ifelse(meta$Group[it] == "PDAC", "PDAC", "notPDAC"); lv = ifelse(meta$Group[iv] == "PDAC", "PDAC", "notPDAC")
set.seed(1)
res = classifier_suite(tr[g, ], lt, meta[it, ], va[g, ], lv, meta[iv, ], list(mtry = 1, replace = TRUE, nodesize = 1, ntree = 250))
tpm_tab = data.frame(comparison = rep(c("PDAC vs benign", "PDAC vs non-cancer", "PDAC vs all"), 2),
                     setting = rep(c("10-fold CV (CEDAR)", "Validation (BCC)"), each = 3),
                     AUC = sapply(res, function(r) unname(r[[1]]["PDAC"])))
print(tpm_tab)
saveRDS(list(tpm_tab = tpm_tab, n_genes = length(g), genes = g, overlap29 = length(intersect(g, readRDS("results/section1.rds")$DE_genes))), "results/ext_tpm.rds")
write.csv(tpm_tab, "results/section1_tpm_auc.csv", row.names = FALSE)
