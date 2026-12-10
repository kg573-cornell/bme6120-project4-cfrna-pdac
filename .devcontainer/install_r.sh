#!/usr/bin/env bash
# Adds R to the BME 6120 class container (python:3.12-bookworm), following the TA's notes in
# bme6120-candidate-papers.md: CRAN's Debian repo key expired on Nov 15, 2026, so R comes from
# Posit's Debian 12 build and CRAN packages come as binaries from Posit Package Manager.
set -euo pipefail
R_VERSION=4.6.0
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends curl ca-certificates gdebi-core pandoc \
  libcurl4-openssl-dev libssl-dev libxml2-dev libfontconfig1-dev
curl -fsSL -o /tmp/r.deb "https://cdn.posit.co/r/debian-12/pkgs/r-${R_VERSION}_1_amd64.deb"
gdebi -n /tmp/r.deb && rm /tmp/r.deb
ln -sf /opt/R/${R_VERSION}/bin/R /usr/local/bin/R
ln -sf /opt/R/${R_VERSION}/bin/Rscript /usr/local/bin/Rscript
Rscript .devcontainer/install_r_packages.R
