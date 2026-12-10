# Minimal two-class SMOTE (Chawla et al. 2002), a fallback for smotefamily::SMOTE. Each minority sample spawns
# floor((n_major - n_minor) / n_minor) synthetic samples, each placed at a random
# point between it and one of its K nearest minority neighbours (Euclidean).
# With 20 PDAC vs 133 others this gives 100 synthetic PDAC, as in the paper.
smote_two_class = function(X, Y, K = 5) {
  # X: features x samples; Y: labels (two classes)
  tab = table(Y)
  minor = names(which.min(tab)); major = names(which.max(tab))
  if (minor == major) return(list(X, Y))
  Xm = t(X[, Y == minor, drop = FALSE])
  n_min = nrow(Xm)
  dup = floor((max(tab) - n_min) / n_min)
  if (dup < 1 || n_min < 2) return(list(X, Y))
  K = min(K, n_min - 1)
  D = as.matrix(dist(Xm)); diag(D) = Inf
  syn = matrix(0, nrow = n_min * dup, ncol = ncol(Xm))
  r = 1
  for (i in seq_len(n_min)) {
    nn = order(D[i, ])[1:K]
    for (d in seq_len(dup)) {
      j = nn[sample.int(K, 1)]
      syn[r, ] = Xm[i, ] + runif(1) * (Xm[j, ] - Xm[i, ])
      r = r + 1
    }
  }
  Xs = t(syn); rownames(Xs) = rownames(X)
  colnames(Xs) = paste0("syn", seq_len(ncol(Xs)))
  list(cbind(X, Xs), c(Y, rep(minor, ncol(Xs))))
}
# Use the authors' multi_smote() (smotefamily) when the package is installed, as in the
# class container; otherwise fall back to the minimal version above.
if (requireNamespace("smotefamily", quietly = TRUE)) {
  source("R/authors/multi_smote.R")
  SMOTE_IMPL = "smotefamily (authors' multi_smote.R)"
} else {
  multi_smote = function(X, Y) smote_two_class(X, Y)
  SMOTE_IMPL = "minimal reimplementation (R/smote.R)"
}
