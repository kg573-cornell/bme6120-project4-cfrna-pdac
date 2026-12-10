# BME 6120 Project 4: cfRNA detection of pancreatic cancer

Reproduction and extension of Moore et al. 2025, *Cell free RNA detection of pancreatic cancer in pre diagnostic high risk and symptomatic patients*, Nature Communications ([doi:10.1038/s41467-025-62685-y](https://doi.org/10.1038/s41467-025-62685-y)).

**Report:** [`report/report.html`](report/report.html) (download and open in a browser). Figures: [`figures/figure_page.pdf`](figures/figure_page.pdf).

## Main findings
- Reproduced the 29 biomarker genes exactly and validation AUCs of 0.887 to 0.936 (paper: 0.896 to 0.937).
- The published cross-validated AUC (about 0.96) is inflated: re-picking genes inside each CV fold drops it to about 0.65. The independent validation cohort (about 0.89) is the reliable estimate.
- cfRNA beats CA19-9 in validation (AUC 0.87 vs 0.80, not significant with 14 cases), and holds up better in stage 1-2 PDAC (0.82 vs 0.61, 7 cases).
- Sex inferred from Y-chromosome genes is a confounder: 19 of 20 training PDAC patients are male, and two of the 29 biomarkers are Y genes.

## Run it
Needs R 4.3 with edgeR, randomForest, pROC, glmnet, ggplot2, ggpubr, rmarkdown. From the repository root:

```bash
Rscript analysis/01_reproduce.R   # Section 1, ~30 s
Rscript analysis/02_extend.R      # Section 2, ~2 min on 4 cores
Rscript analysis/04_sex_check.R   # inferred-sex confounder check
Rscript analysis/05_ca19_stage.R  # CA19-9 and early-stage comparison
Rscript analysis/03_figures.R     # figure page (run after 04 and 05)
Rscript -e 'rmarkdown::render("report/report.Rmd")'
```

## Layout
| Path | Contents |
| --- | --- |
| `data/` | Public counts, metadata and normalization factors from the authors' repository (commit in `data/SOURCE_COMMIT`) |
| `R/authors/` | The authors' normalization, Wilcoxon and classifier functions (GPL-3), one line changed to use `R/smote.R` |
| `R/smote.R` | Two-class SMOTE written to replace the `smotefamily` package |
| `analysis/` | 01 reproduction, 02 nested CV + LASSO, 04 sex check, 05 CA19-9 and stage, 03 figures |
| `report/` | R Markdown source and knitted HTML report |
| `skills/genomics/` | Agent skills for this workflow, in the CoPAIR layout |
| `templates/skill-template/` | CoPAIR skill template |

Data and code from [ohsu-cedar-comp-hub/2024_ngolab_cfRNA](https://github.com/ohsu-cedar-comp-hub/2024_ngolab_cfRNA), used under GPL-3 (see `LICENSE`).
