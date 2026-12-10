# BME 6120 Project 4: cfRNA detection of pancreatic cancer

Reproduction and extension of Moore et al. 2025, *Cell free RNA detection of pancreatic cancer in pre diagnostic high risk and symptomatic patients*, Nature Communications ([doi:10.1038/s41467-025-62685-y](https://doi.org/10.1038/s41467-025-62685-y)).


## Main findings
- Reproduced the paper exactly in the class container: 29 biomarker genes, CV AUCs 0.945/0.965/0.956 and validation AUCs 0.904/0.937/0.896, the TPM comparison (validation 0.682) and CA19-9 PPV/NPV.
- The published cross-validated AUC (about 0.96) is inflated: re-picking genes inside each CV fold drops it to about 0.67. The independent validation cohort (about 0.89) is the reliable estimate.
- cfRNA beats CA19-9 in validation (AUC 0.88 vs 0.80, not significant with 14 cases), and holds up better in stage 1-2 PDAC (0.84 vs 0.61, 7 cases).
- Sex inferred from Y-chromosome genes is a confounder: 19 of 20 training PDAC patients are male, and two of the 29 biomarkers are Y genes.

## Run it

```bash
./get_data.sh     # clones the authors' repo (commit ea83463) and copies 4 input files to data/
./run_all.sh      # all analyses, figure page and report, ~3 min
```

## Layout
| Path | Contents |
| --- | --- |
| `get_data.sh`, `data/` | Download script; data land in `data/` (git-ignored). `data/SOURCE_COMMIT` pins the authors' commit |
| `run_all.sh` | Runs every step in order |
| `notebooks/compile_results.ipynb` | Compiles results and figures, compared with the paper |
| `.devcontainer/`, `requirements.txt` | Class Codespace setup (TA template + R) |
| `R/authors/` | The authors' normalization, Wilcoxon, SMOTE and classifier functions (GPL-3), one line changed to load SMOTE via `R/smote.R` |
| `R/smote.R` | Uses the authors' `smotefamily` SMOTE, with a minimal fallback if that package is missing |
| `analysis/` | 01 reproduction, 06 TPM comparison, 02 nested CV + LASSO, 04 sex check, 05 CA19-9 and stage, 03 figures |
| `report/` | R Markdown source and knitted HTML report |
| `skills/genomics/` | Agent skills for this workflow, in the CoPAIR layout |
| `templates/skill-template/` | CoPAIR skill template |

Data and code from [ohsu-cedar-comp-hub/2024_ngolab_cfRNA](https://github.com/ohsu-cedar-comp-hub/2024_ngolab_cfRNA), used under GPL-3. 
