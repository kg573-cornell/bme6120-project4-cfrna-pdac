# BME 6120 Project 4: cfRNA detection of pancreatic cancer

Reproduction and extension of Moore et al. 2025, *Cell free RNA detection of pancreatic cancer in pre diagnostic high risk and symptomatic patients*, Nature Communications ([doi:10.1038/s41467-025-62685-y](https://doi.org/10.1038/s41467-025-62685-y)).

**Report:** [`report/report.html`](report/report.html) (download and open in a browser). Figures: [`figures/figure_page.pdf`](figures/figure_page.pdf).

## Main findings
- Reproduced the 29 biomarker genes exactly and validation AUCs of 0.887 to 0.936 (paper: 0.896 to 0.937).
- The published cross-validated AUC (about 0.96) is inflated: re-picking genes inside each CV fold drops it to about 0.65. The independent validation cohort (about 0.89) is the reliable estimate.

## Run it
Needs R 4.3 with edgeR, randomForest, pROC, glmnet, ggplot2, ggpubr, rmarkdown. From the repository root:

```bash
Rscript analysis/01_reproduce.R   # Section 1, ~30 s
Rscript analysis/02_extend.R      # Section 2, ~2 min on 4 cores
Rscript analysis/03_figures.R     # figure page
Rscript -e 'rmarkdown::render("report/report.Rmd")'
```

## Layout
| Path | Contents |
| --- | --- |
| `data/` | Public counts, metadata and normalization factors from the authors' repository (commit in `data/SOURCE_COMMIT`) |
| `R/authors/` | The authors' normalization, Wilcoxon and classifier functions (GPL-3), one line changed to use `R/smote.R` |
| `R/smote.R` | Two-class SMOTE written to replace the `smotefamily` package |
| `analysis/` | Section 1, Section 2 and figure scripts |
| `report/` | R Markdown source and knitted HTML report |
| `skills/genomics/` | Agent skills for this workflow, in the CoPAIR layout |
| `templates/skill-template/` | CoPAIR skill template |

Data and code from [ohsu-cedar-comp-hub/2024_ngolab_cfRNA](https://github.com/ohsu-cedar-comp-hub/2024_ngolab_cfRNA), used under GPL-3 (see `LICENSE`).
