# Extension A: the public metadata has no sex. Infer it from chrY genes and XIST,
# then ask whether sex differs by diagnosis and whether the classifier leans on it.
suppressPackageStartupMessages({library(randomForest); library(pROC)})
source("R/smote.R")
s1 = readRDS("results/section1.rds"); n = s1$norm; m = s1$meta
ygenes = c("RPS4Y1","DDX3Y","KDM5D","UTY","EIF1AY","USP9Y","ZFY","TXLNGY")
L = log2(n[c("XIST", ygenes), ] + 1)
yscore = colSums(L[ygenes, ]); xist = L["XIST", ]
sex = ifelse(yscore > 6, "M", ifelse(yscore <= 3, "F", "unclear"))
m$sex = sex; m$yscore = yscore; m$xist = xist
print(table(sex))
m$PDAC = ifelse(m$Group == "PDAC", "PDAC", "other")
tabs = lapply(c("CEDAR","BCC"), function(c) table(m$PDAC[m$Cohort==c & sex!="unclear"], sex[m$Cohort==c & sex!="unclear"]))
names(tabs) = c("CEDAR","BCC"); print(tabs)
fish = sapply(tabs, function(t) fisher.test(t)$p.value); print(fish)
sex_by_group = as.data.frame.matrix(table(m$Group, m$sex))

# Which of the 29 genes are on chrY, and how much do they track sex?
yin29 = intersect(s1$DE_genes, c(ygenes, "XIST"))
cat("chrY/XIST genes among the 29:", yin29, "\n")
cor29 = sapply(s1$DE_genes, function(g) cor(log2(n[g, ] + 1), yscore, method = "spearman"))
cat("Genes among the 29 with |rho| > 0.5 vs Y score:", names(cor29)[abs(cor29) > 0.5], "\n")

# Sex alone as a "classifier" in each cohort
auc_sex = sapply(c("CEDAR","BCC"), function(c) { i = m$Cohort == c
  as.numeric(auc(roc(m$PDAC[i] == "PDAC", yscore[i], quiet = TRUE))) })
print(auc_sex)

# Retrain without sex-linked genes and validate on BCC (same recipe as the paper)
params = s1$params; X = log(s1$tr + 1); Xv = log(s1$va + 1); y = s1$lab_tr; yv = s1$lab_va
val_auc = function(genes, reps = 10) mean(sapply(1:reps, function(r) { set.seed(r)
  sm = multi_smote(X[genes, ], y)
  mod = do.call(randomForest, c(list(x = t(sm[[1]]), y = factor(sm[[2]])), params))
  as.numeric(auc(roc(yv == "PDAC", predict(mod, t(Xv[genes, ]), type = "prob")[, "PDAC"], quiet = TRUE))) }))
drop = names(cor29)[abs(cor29) > 0.5]
res = data.frame(genes = c("all 29", paste0("29 minus sex-linked (", length(drop), ")")),
                 BCC_AUC = c(val_auc(s1$DE_genes), val_auc(setdiff(s1$DE_genes, drop))))
print(res)
saveRDS(list(meta = m, tabs = tabs, fisher = fish, sex_by_group = sex_by_group, cor29 = cor29,
             yin29 = yin29, auc_sex = auc_sex, drop = drop, res = res), "results/ext_sex.rds")
sx_tab = function(t) c(PDAC_M = t["PDAC","M"], PDAC_F = t["PDAC","F"], other_M = t["other","M"], other_F = t["other","F"])
write.csv(as.data.frame(rbind(CEDAR = c(sx_tab(tabs$CEDAR), p = fish[["CEDAR"]]), BCC = c(sx_tab(tabs$BCC), p = fish[["BCC"]]))), "results/ext_sex_by_group.csv")
write.csv(res, "results/ext_sex_drop_genes_auc.csv", row.names = FALSE)
