#!/usr/bin/env bash
# Run the whole analysis from the repository root: data, analyses, figures, report.
set -euo pipefail
cd "$(dirname "$0")"
[ -f data/pdac_genecount.csv.gz ] || ./get_data.sh
for s in 01_reproduce 06_tpm 02_extend 04_sex_check 05_ca19_stage 03_figures; do
  echo "== analysis/$s.R"
  # hide pROC's per-curve "Setting levels/direction" messages
  Rscript "analysis/$s.R" 2>&1 | { grep -vE '^Setting (levels|direction):' || true; }
done
Rscript -e 'writeLines(capture.output(sessionInfo()), "results/sessionInfo.txt")'
Rscript -e 'rmarkdown::render("report/report.Rmd", output_dir = "report", quiet = TRUE)'
