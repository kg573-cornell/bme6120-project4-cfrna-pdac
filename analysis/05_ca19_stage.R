# Extension B: does cfRNA add to CA19-9, and does it detect early-stage (1-2) PDAC?
# cfRNA score = random-forest PDAC probability from Section 1:
#   CEDAR: 10-fold CV predictions (optimistic, see Section 2); BCC: independent validation.
suppressPackageStartupMessages({library(pROC)})
s1 = readRDS("results/section1.rds"); m = s1$meta
m$score = NA
m$score[m$Cohort == "CEDAR"] = s1$res$cv_all[[2]][, "PDAC"]
m$score[m$Cohort == "BCC"]   = s1$res$val_all[[2]][, "PDAC"]
m$pdac = m$Group == "PDAC"
m$stage_grp = ifelse(!m$pdac, "non-PDAC", ifelse(m$Stage %in% c(1, 2), "Stage 1-2", "Stage 3-4"))
m$logca = log(m$CA19_9 + 1)

ci = function(r) { c = as.numeric(ci.auc(r, method = "delong")); sprintf("%.2f (%.2f-%.2f)", c[2], c[1], c[3]) }
rocq = function(y, x) roc(y, x, quiet = TRUE, direction = "<")

## B1. CA19-9 vs cfRNA vs combined (patients with CA19-9 measured)
# Combined model: logistic regression of cfRNA score + log CA19-9, fit on CEDAR, applied to BCC
tr = m[m$Cohort == "CEDAR" & !is.na(m$logca), ]; va = m[m$Cohort == "BCC" & !is.na(m$logca), ]
fit = glm(pdac ~ score + logca, data = tr, family = binomial)
va$combo = predict(fit, va, type = "response")
# CEDAR combined score by 10-fold CV of the logistic model
set.seed(3); fold = sample(rep(1:10, length.out = nrow(tr))); tr$combo = NA
for (k in 1:10) tr$combo[fold == k] = predict(glm(pdac ~ score + logca, data = tr[fold != k, ], family = binomial), tr[fold == k, ], type = "response")
ca_tab = do.call(rbind, lapply(list(CEDAR = tr, BCC = va), function(d) {
  r1 = rocq(d$pdac, d$logca); r2 = rocq(d$pdac, d$score); r3 = rocq(d$pdac, d$combo)
  data.frame(n = nrow(d), n_PDAC = sum(d$pdac), CA19_9 = ci(r1), cfRNA = ci(r2), combined = ci(r3),
             p_cfRNA_vs_CA = roc.test(r1, r2, method = "delong")$p.value,
             p_combined_vs_CA = roc.test(r1, r3, method = "delong")$p.value) }))
print(ca_tab)
print(summary(fit)$coefficients)

# Clinical cutoff: CA19-9 >= 37 U/mL; cfRNA threshold set on CEDAR to give the same specificity
op = do.call(rbind, lapply(list(CEDAR = tr, BCC = va), function(d) {
  ca_pos = d$CA19_9 >= 37
  spec_ca = mean(!ca_pos[!d$pdac])
  thr = quantile(tr$score[!tr$pdac], spec_ca)  # threshold fixed on CEDAR
  cf_pos = d$score > thr
  data.frame(CA_sens = mean(ca_pos[d$pdac]), CA_spec = spec_ca,
             cf_sens = mean(cf_pos[d$pdac]), cf_spec = mean(!cf_pos[!d$pdac]),
             PDAC_missed_by_CA_caught_by_cf = sum(d$pdac & !ca_pos & cf_pos),
             PDAC_missed_by_CA = sum(d$pdac & !ca_pos)) }))
print(round(op, 2))
# Paper Fig. 6a-b: CA19-9 at 37 U/ml, PPV and NPV per cohort (paper: NPV 0.942/0.935, PPV 0.364/0.417)
ppv_npv = do.call(rbind, lapply(c("CEDAR", "BCC"), function(c) { d = m[m$Cohort == c & !is.na(m$CA19_9), ]
  pos = d$CA19_9 >= 37
  data.frame(cohort = c, PPV = sum(d$pdac & pos) / sum(pos), NPV = sum(!d$pdac & !pos) / sum(!pos)) }))
print(ppv_npv)

## B2. Early vs late stage: PDAC subgroup vs all non-PDAC
st_rows = list()
for (coh in c("CEDAR", "BCC", "Both")) for (sg in c("Stage 1-2", "Stage 3-4")) {
  d = m[(coh == "Both" | m$Cohort == coh) & m$stage_grp %in% c("non-PDAC", sg), ]
  r = rocq(d$pdac, d$score)
  dc = d[!is.na(d$logca), ]; rc = rocq(dc$pdac, dc$logca)
  st_rows[[length(st_rows) + 1]] = data.frame(cohort = coh, PDAC = sg, n_PDAC = sum(d$pdac),
      cfRNA_AUC = ci(r), n_PDAC_with_CA = sum(dc$pdac), CA19_9_AUC = ci(rc))
}
st_tab = do.call(rbind, st_rows); print(st_tab)
# Without liver metastasis (liver-derived genes might just reflect liver mets)
d = m[m$Cohort == "BCC" & !(m$pdac & m$Met_Site == "liver"), ]
cat("BCC AUC excluding PDAC with liver metastasis:", ci(rocq(d$pdac, d$score)), "\n")
liver_auc = ci(rocq(d$pdac, d$score))
saveRDS(list(ppv_npv = ppv_npv, meta = m, ca_tab = ca_tab, fit = fit, op = op, st_tab = st_tab, liver_auc = liver_auc,
             tr = tr, va = va), "results/ext_ca19_stage.rds")
write.csv(ca_tab, "results/ext_ca19_auc.csv")
write.csv(st_tab, "results/ext_stage_auc.csv", row.names = FALSE)
write.csv(ppv_npv, "results/ext_ca19_ppv_npv.csv", row.names = FALSE)
