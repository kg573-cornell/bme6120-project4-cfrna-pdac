suppressPackageStartupMessages({library(ggplot2); library(pROC); library(gridExtra)})
s1 = readRDS("results/section1.rds"); s2 = readRDS("results/section2.rds")
sx = readRDS("results/ext_sex.rds"); cs = readRDS("results/ext_ca19_stage.rds")
theme_set(theme_classic(base_size = 10))

# A: volcano of PDAC vs all (CEDAR)
DE = s1$DE; DE$sig = DE$FDR < 0.05
pA = ggplot(DE, aes(LogFC, -log10(PValue), colour = sig)) + geom_point(size = 0.6, alpha = 0.6) +
  scale_colour_manual(values = c(`FALSE` = "grey70", `TRUE` = "firebrick"), labels = c("n.s.", "FDR < 0.05"), name = NULL) +
  labs(title = "A  Wilcoxon test, PDAC vs all (CEDAR)", x = "log2 fold change", y = "-log10 p") +
  theme(legend.position = c(0.15, 0.85))

# B: ROC, PDAC vs all, CV and validation
r_cv = roc(s1$lab_tr == "PDAC", s1$res$cv_all[[2]][, "PDAC"], quiet = TRUE)
r_va = roc(s1$lab_va == "PDAC", s1$res$val_all[[2]][, "PDAC"], quiet = TRUE)
rd = rbind(data.frame(fpr = 1 - r_cv$specificities, tpr = r_cv$sensitivities, set = sprintf("10-fold CV, CEDAR (AUC %.2f)", auc(r_cv))),
           data.frame(fpr = 1 - r_va$specificities, tpr = r_va$sensitivities, set = sprintf("Validation, BCC (AUC %.2f)", auc(r_va))))
pB = ggplot(rd, aes(fpr, tpr, colour = set)) + geom_abline(lty = 2, colour = "grey60") + geom_path(linewidth = 0.8) +
  scale_colour_manual(values = c("#1f77b4", "#d62728"), name = NULL) + coord_equal() +
  labs(title = "B  Reproduced random forest, PDAC vs all", x = "False positive rate", y = "True positive rate") +
  theme(legend.position = c(0.6, 0.15))

# C: AUC comparison
cv = s2$cv
lab = c(RF_paper = "RF, genes from all CEDAR", RF_nested = "RF, genes re-picked per fold",
        LASSO_paper = "LASSO, genes from all CEDAR", LASSO_nested = "LASSO, genes re-picked per fold")
cv$label = factor(lab[cv$method], levels = rev(lab)); cv$type = "10-fold CV (5 repeats)"
vv = data.frame(label = factor(c("RF, genes from all CEDAR", "LASSO, genes from all CEDAR"), levels = rev(lab)),
                AUC = c(s1$auc_tab$AUC[6], s2$val$AUC[2]), type = "Validation, BCC")
pC = ggplot(cv, aes(AUC, label)) + geom_vline(xintercept = 0.5, lty = 2, colour = "grey60") +
  geom_point(aes(colour = type), position = position_jitter(height = 0.1, seed = 1), alpha = 0.7) +
  geom_point(data = vv, aes(colour = type), shape = 18, size = 4) +
  scale_colour_manual(values = c("#1f77b4", "#d62728"), name = NULL) + xlim(0.4, 1) +
  labs(title = "C  Gene selection and CV AUC", y = NULL, x = "AUC, PDAC vs all") +
  theme(legend.position = "bottom")


# D: ROC in BCC, CA19-9 vs cfRNA vs combined
va = cs$va
rr = list(`CA19-9` = roc(va$pdac, va$logca, quiet = TRUE, direction = "<"),
          cfRNA = roc(va$pdac, va$score, quiet = TRUE, direction = "<"),
          `cfRNA + CA19-9` = roc(va$pdac, va$combo, quiet = TRUE, direction = "<"))
rdD = do.call(rbind, lapply(names(rr), function(k) data.frame(fpr = 1 - rr[[k]]$specificities, tpr = rr[[k]]$sensitivities,
        set = sprintf("%s (AUC %.2f)", k, auc(rr[[k]])))))
pD = ggplot(rdD, aes(fpr, tpr, colour = set)) + geom_abline(lty = 2, colour = "grey60") + geom_path(linewidth = 0.8) +
  scale_colour_manual(values = c("#7f7f7f", "#d62728", "#9467bd"), name = NULL) + coord_equal() +
  labs(title = sprintf("D  BCC, patients with CA19-9 (n = %d)", nrow(va)), x = "False positive rate", y = "True positive rate") +
  theme(legend.position = c(0.62, 0.17))

# E: AUC by stage, BCC validation, with 95% CI
st = cs$st_tab[cs$st_tab$cohort == "BCC", ]
parse = function(x) as.numeric(regmatches(x, gregexpr("[0-9.]+", x))[[1]])
pe = do.call(rbind, lapply(seq_len(nrow(st)), function(i) rbind(
  data.frame(PDAC = st$PDAC[i], marker = "cfRNA", t(setNames(parse(st$cfRNA_AUC[i]), c("auc", "lo", "hi")))),
  data.frame(PDAC = st$PDAC[i], marker = "CA19-9", t(setNames(parse(st$CA19_9_AUC[i]), c("auc", "lo", "hi")))))))
pe$PDAC = paste0(pe$PDAC, " PDAC")
pE = ggplot(pe, aes(auc, PDAC, colour = marker)) + geom_vline(xintercept = 0.5, lty = 2, colour = "grey60") +
  geom_pointrange(aes(xmin = lo, xmax = hi), position = position_dodge(width = 0.5)) +
  scale_colour_manual(values = c(`CA19-9` = "#7f7f7f", cfRNA = "#d62728"), name = NULL) + xlim(0.2, 1) +
  labs(title = "E  AUC by stage, BCC (95% CI)", x = "AUC", y = NULL) + theme(legend.position = "bottom")

# F: inferred sex by group and cohort
sm = sx$meta; sm$grp = ifelse(sm$Group == "PDAC", "PDAC", "Other diagnoses")
fd = aggregate(cbind(male = sex == "M") ~ grp + Cohort, data = sm, FUN = mean)
fd$n = aggregate(sex ~ grp + Cohort, data = sm, FUN = length)$sex
pF = ggplot(fd, aes(Cohort, male * 100, fill = grp)) + geom_col(position = position_dodge(0.8), width = 0.7) +
  geom_text(aes(label = sprintf("%.0f%%\nn=%d", male * 100, n)), position = position_dodge(0.8), vjust = -0.2, size = 2.6) +
  scale_fill_manual(values = c(PDAC = "#d62728", `Other diagnoses` = "#7f7f7f"), name = NULL) + ylim(0, 115) +
  labs(title = "F  Sex inferred from chrY genes", y = "% male", x = NULL) + theme(legend.position = "bottom")

g = arrangeGrob(pA, pB, pC, pD, pE, pF, ncol = 2, nrow = 3)
ggsave("figures/figure_page.png", g, width = 8.5, height = 11, dpi = 200)
ggsave("figures/figure_page.pdf", g, width = 8.5, height = 11)
