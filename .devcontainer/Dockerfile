# BME 6120 Project 4 class container (TA template: python:3.12-bookworm + pinned Python
# packages), with R added as the TA's notes describe.
ARG BASE=python:3.12-bookworm
FROM ${BASE}
WORKDIR /opt/setup
COPY requirements.txt requirements.txt
RUN pip install --no-cache-dir -r requirements.txt
COPY .devcontainer/install_r.sh .devcontainer/install_r_packages.R .devcontainer/
RUN bash .devcontainer/install_r.sh
WORKDIR /workspaces
