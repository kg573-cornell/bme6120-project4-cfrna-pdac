# Section 1: reproduce Moore et al. 2025 (Nat Commun) gene selection and
# random-forest classifier, following the authors' main_script.R.
suppressPackageStartupMessages({library(edgeR); library(randomForest); library(pROC)})
source("R/authors/normalization.R"); source("R/authors/DE_wilcox.R")
source("R/authors/classification_functions.R"); source("R/smote.R")

rna  = read.csv("data/pdac_genecount.csv.gz", row.names = 1)
meta = read.csv("data/pdac_meta.csv")
meta$Group[meta$Group %in% c("Islet Cell Tumor", "Cancer_other")] = "Other Cancer"
meta$Group[meta$Group == "Benign Pancreas"] = "Benign"
ids_train = meta$Cohort == "CEDAR"; ids_val = meta$Cohort == "BCC"

f = read.csv("data/updated_intrinsic.csv"); f = f[!is.na(f$Intrinsic), ]
norm = tmm(cf_norm(rna, f))

tr = norm[, ids_train]; va = norm[, ids_val]
keep = apply(tr, 1, var) > 1
tr = tr[keep, ]; va = va[keep, ]
lab_tr = ifelse(meta$Group[ids_train] == "PDAC", "PDAC", "notPDAC")
lab_va = ifelse(meta$Group[ids_val] == "PDAC", "PDAC", "notPDAC")

DE = DE_wilcox(tr, meta$Group[ids_train] == "PDAC")
DE$LogFC = as.numeric(DE$LogFC); DE$PValue = as.numeric(DE$PValue); DE$FDR = as.numeric(DE$FDR)
DE_genes = DE$genes[DE$FDR < 0.05]
cat("Genes after variance filter:", nrow(tr), " DE genes (FDR<0.05):", length(DE_genes), "\n")

params = list(mtry = 1, replace = TRUE, nodesize = 1, ntree = 250)
set.seed(1)
res = classifier_suite(tr[DE_genes, ], lab_tr, meta[ids_train, ],
                       va[DE_genes, ], lab_va, meta[ids_val, ], params)
names(res) = c("cv_b_vs_p", "cv_nc_vs_p", "cv_all", "val_b_vs_p", "val_nc_vs_p", "val_all")
auc_tab = data.frame(
  comparison = rep(c("PDAC vs benign", "PDAC vs non-cancer", "PDAC vs all"), 2),
  setting = rep(c("10-fold CV (CEDAR)", "Validation (BCC)"), each = 3),
  AUC = sapply(res, function(r) unname(r[[1]]["PDAC"])))
print(auc_tab)

saveRDS(list(meta = meta, norm = norm, tr = tr, va = va, lab_tr = lab_tr, lab_va = lab_va,
             DE = DE, DE_genes = DE_genes, res = res, auc_tab = auc_tab, params = params),
        "results/section1.rds")
write.csv(auc_tab, "results/section1_auc.csv", row.names = FALSE)
write.csv(DE[order(DE$PValue), ], "results/section1_DE_wilcox.csv", row.names = FALSE)
cat("SMOTE:", SMOTE_IMPL, "\n")
