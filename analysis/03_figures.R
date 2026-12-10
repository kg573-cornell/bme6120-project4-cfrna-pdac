suppressPackageStartupMessages({library(ggplot2); library(pROC); library(ggpubr)})
s1 = readRDS("results/section1.rds"); s2 = readRDS("results/section2.rds")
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
  labs(title = "C  Cross-validated AUC depends on where genes were picked", y = NULL, x = "AUC, PDAC vs all") +
  theme(legend.position = "bottom")

g = ggarrange(ggarrange(pA, pB, ncol = 2), pC, nrow = 2, heights = c(1, 0.8))
ggsave("figures/figure_page.png", g, width = 8.5, height = 8, dpi = 200)
ggsave("figures/figure_page.pdf", g, width = 8.5, height = 8)
