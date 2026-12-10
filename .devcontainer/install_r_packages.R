# R packages for this project, as Linux binaries from Posit Package Manager (Debian 12).
cran = "https://packagemanager.posit.co/cran/__linux__/bookworm/latest"
bioc = "https://packagemanager.posit.co/bioconductor/packages/3.23/bioc"
options(repos = c(CRAN = cran, BioCsoft = bioc),
        HTTPUserAgent = sprintf("R/%s R (%s)", getRversion(), paste(getRversion(), R.version$platform, R.version$arch, R.version$os)))
pkgs = c("edgeR", "randomForest", "pROC", "e1071", "glmnet", "smotefamily", "ggplot2", "gridExtra",
         "rmarkdown", "knitr", "MASS")
install.packages(pkgs, Ncpus = max(2L, parallel::detectCores()))
missing = pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Failed to install: ", paste(missing, collapse = ", "))
cat("All R packages installed.\n")
