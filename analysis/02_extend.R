# Section 2: is the cross-validated AUC inflated by choosing genes on all of CEDAR?
# Paired comparison on identical folds: genes picked once on all CEDAR (as in the
# paper) vs genes re-picked inside each training fold (nested). Random forest and
# LASSO logistic regression. 5 repeats with different fold splits.
suppressPackageStartupMessages({library(randomForest); library(pROC); library(glmnet); library(parallel)})
source("R/authors/DE_wilcox.R"); source("R/smote.R")
s1 = readRDS("results/section1.rds")
tr = s1$tr; va = s1$va; y = s1$lab_tr; yv = s1$lab_va; params = s1$params
X = log(tr + 1); Xv = log(va + 1)

fit_predict = function(Xtr, ytr, Xte, model) {
  if (model == "RF") {
    sm = multi_smote(Xtr, ytr)
    m = do.call(randomForest, c(list(x = t(sm[[1]]), y = factor(sm[[2]])), params))
    predict(m, t(Xte), type = "prob")[, "PDAC"]
  } else {
    w = ifelse(ytr == "PDAC", sum(ytr != "PDAC") / sum(ytr == "PDAC"), 1)
    m = cv.glmnet(t(Xtr), factor(ytr, levels = c("notPDAC", "PDAC")), family = "binomial",
                  alpha = 1, weights = w, nfolds = 5)
    as.numeric(predict(m, t(Xte), s = "lambda.min", type = "response"))
  }
}
pick_genes = function(cols) {
  d = DE_wilcox(tr[, cols], y[cols] == "PDAC"); fdr = as.numeric(d$FDR)
  g = d$genes[fdr < 0.05]
  if (length(g) < 2) g = d$genes[order(as.numeric(d$PValue))][1:29]  # fallback: top 29
  list(genes = g, n_fdr = sum(fdr < 0.05))
}

one_repeat = function(seed) {
  set.seed(seed)
  fold = integer(length(y))
  for (l in unique(y)) fold[y == l] = sample(rep(1:10, length.out = sum(y == l)))
  pred = list(); for (k in c("RF_paper", "RF_nested", "LASSO_paper", "LASSO_nested")) pred[[k]] = numeric(length(y))
  ngenes = integer(10); overlap = integer(10)
  for (i in 1:10) {
    te = fold == i; trn = !te
    pg = pick_genes(which(trn)); g = pg$genes
    ngenes[i] = pg$n_fdr; overlap[i] = length(intersect(g, s1$DE_genes))
    set.seed(seed * 100 + i)
    pred$RF_paper[te]     = fit_predict(X[s1$DE_genes, trn], y[trn], X[s1$DE_genes, te, drop = FALSE], "RF")
    pred$RF_nested[te]    = fit_predict(X[g, trn], y[trn], X[g, te, drop = FALSE], "RF")
    pred$LASSO_paper[te]  = fit_predict(X[s1$DE_genes, trn], y[trn], X[s1$DE_genes, te, drop = FALSE], "LASSO")
    pred$LASSO_nested[te] = fit_predict(X[g, trn], y[trn], X[g, te, drop = FALSE], "LASSO")
  }
  aucs = sapply(pred, function(p) as.numeric(auc(roc(y == "PDAC", p, quiet = TRUE))))
  list(seed = seed, auc = aucs, ngenes = ngenes, overlap = overlap, pred = pred)
}
reps = mclapply(1:5, one_repeat, mc.cores = 4)
cv = do.call(rbind, lapply(reps, function(r) data.frame(seed = r$seed, method = names(r$auc), AUC = r$auc)))
print(aggregate(AUC ~ method, cv, function(a) round(c(mean = mean(a), sd = sd(a)), 3)))
cat("DE genes per fold (FDR<0.05):", unlist(lapply(reps, `[[`, "ngenes")), "\n")
cat("Overlap with the 29:", unlist(lapply(reps, `[[`, "overlap")), "\n")

# Independent validation on BCC, trained on all CEDAR with the 29 genes
set.seed(50)
val = data.frame(method = c("RF", "LASSO"), AUC = sapply(c("RF", "LASSO"), function(m)
  as.numeric(auc(roc(yv == "PDAC", fit_predict(X[s1$DE_genes, ], y, Xv[s1$DE_genes, ], m), quiet = TRUE)))))
print(val)
# genes LASSO keeps on full CEDAR
w = ifelse(y == "PDAC", sum(y != "PDAC") / sum(y == "PDAC"), 1)
set.seed(7)
lm_full = cv.glmnet(t(X[s1$DE_genes, ]), factor(y, levels = c("notPDAC", "PDAC")), family = "binomial", weights = w, nfolds = 5)
cf = as.matrix(coef(lm_full, s = "lambda.min")); lasso_genes = setdiff(rownames(cf)[cf[, 1] != 0], "(Intercept)")
cat("LASSO keeps", length(lasso_genes), "genes:", lasso_genes, "\n")
saveRDS(list(cv = cv, reps = reps, val = val, lasso_genes = lasso_genes, lasso_coef = cf), "results/section2.rds")
write.csv(cv, "results/section2_nested_cv_auc.csv", row.names = FALSE)
write.csv(val, "results/section2_validation_auc.csv", row.names = FALSE)
