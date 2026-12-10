#!/usr/bin/env bash
# Download the Moore et al. 2025 data used here. The counts and metadata live in the
# authors' GitHub repo (no login, ~62 MB). Pinned to the commit used for this report.
# Downloaded data stay out of git (see .gitignore). Raw reads (SRA) are not needed.
set -euo pipefail
cd "$(dirname "$0")"
REPO=https://github.com/ohsu-cedar-comp-hub/2024_ngolab_cfRNA
COMMIT=$(cat data/SOURCE_COMMIT)
mkdir -p data
if [ ! -d data/2024_ngolab_cfRNA/.git ]; then
  git clone --depth 1 "$REPO" data/2024_ngolab_cfRNA
fi
HEAD=$(git -C data/2024_ngolab_cfRNA rev-parse HEAD)
[ "$HEAD" = "$COMMIT" ] || echo "Warning: authors' repo is at $HEAD, report used $COMMIT"
for f in pdac_genecount.csv.gz pdac_meta.csv updated_intrinsic.csv g_to_e.csv; do
  cp "data/2024_ngolab_cfRNA/Analysis_Scripts/$f" "data/$f"
done
gzip -t data/pdac_genecount.csv.gz
echo "Data ready in data/:"; ls -lh data/*.csv*
