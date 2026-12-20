# Independent check of the main results in report.qmd.
# Uses base R only: no survival, survminer or dplyr functions.
# Run from the project folder:  Rscript checks/verify_independent.R

d <- read.csv("data/lung_synthetic.csv")
month <- d$time / 30.4375
dead  <- d$status == 2
ecog  <- pmin(d$ph.ecog, 2)                 # 3 merged into 2
age3  <- findInterval(d$age, c(60, 70))     # 0 under 60, 1 = 60-69, 2 = 70 and over

cat("== Counts ==\n")
cat("Patients", nrow(d), " deaths", sum(dead), " censored", sum(!dead), "\n")
print(table(ECOG = d$ph.ecog, Died = dead, useNA = "ifany"))

cat("\n== Kaplan-Meier (product limit, Greenwood, log CI) ==\n")
tt <- sort(unique(month[dead]))
n  <- sapply(tt, function(u) sum(month >= u))
k  <- sapply(tt, function(u) sum(month == u & dead))
s  <- cumprod(1 - k / n)
se <- sqrt(cumsum(k / (n * (n - k))))
lo <- s * exp(-1.96 * se)
hi <- pmin(1, s * exp(1.96 * se))
cat(sprintf("Median %.2f (%.2f to %.2f) months\n",
  tt[which(s <= 0.5)[1]], tt[which(lo <= 0.5)[1]], tt[which(hi <= 0.5)[1]]))
for (u in c(6, 12, 24)) {
  i <- max(which(tt <= u))
  cat(sprintf("%2d months: %.2f%% (%.2f to %.2f), at risk %d\n",
    u, 100 * s[i], 100 * lo[i], 100 * hi[i], sum(month >= u)))
}

cat("\n== Log-rank tests (observed minus expected) ==\n")
logrank <- function(g, keep = !is.na(g)) {
  t <- d$time[keep]; e <- dead[keep]; g <- factor(g[keep]); G <- levels(g); m <- length(G)
  O <- E <- numeric(m); V <- matrix(0, m, m)
  for (u in unique(t[e])) {
    N <- sum(t >= u); D <- sum(t == u & e)
    p <- sapply(G, function(j) sum(t >= u & g == j)) / N
    O <- O + sapply(G, function(j) sum(t == u & e & g == j))
    E <- E + D * p
    if (N > 1) V <- V + D * (N - D) / (N - 1) * (diag(p, m) - outer(p, p))
  }
  i <- seq_len(m - 1); x <- (O - E)[i]
  q <- drop(x %*% solve(V[i, i, drop = FALSE]) %*% x)
  sprintf("chi-square %.2f, df %d, p = %.4g", q, m - 1L, pchisq(q, m - 1, lower.tail = FALSE))
}
cat("Sex         ", logrank(d$sex), "\n")
cat("ECOG        ", logrank(ecog), "\n")
cat("Age group   ", logrank(age3), "\n")
cat("ECOG 0 v 1  ", logrank(ecog, ecog %in% 0:1), "\n")
cat("ECOG 0 v 2-3", logrank(ecog, ecog %in% c(0, 2)), "\n")
cat("ECOG 1 v 2-3", logrank(ecog, ecog %in% 1:2), "\n")

cat("\n== Final Cox model (hand-written Efron partial likelihood) ==\n")
ok <- !is.na(ecog)
t <- d$time[ok]; e <- dead[ok]
# Natural cubic spline written out by hand: knots at the tertiles, linear beyond the range of age
kn <- c(min(d$age), quantile(d$age, c(1, 2) / 3), max(d$age))
cube <- function(x) pmax(x, 0)^3
term <- function(x, j) (cube(x - kn[j]) - cube(x - kn[3]) * (kn[4] - kn[j]) / (kn[4] - kn[3]) +
  cube(x - kn[4]) * (kn[3] - kn[j]) / (kn[4] - kn[3])) / (kn[4] - kn[1])^2
spline3 <- function(x) cbind(age1 = x, age2 = term(x, 1), age3 = term(x, 2))
cat("Knots:", kn, "\n")
X <- cbind(scale(spline3(d$age), scale = FALSE), "Female" = d$sex == 2, "ECOG 1" = ecog == 1, "ECOG 2-3" = ecog == 2)[ok, ] + 0
nll <- function(b) {
  h <- drop(X %*% b); out <- 0
  for (u in unique(t[e])) {
    D <- t == u & e; m <- sum(D)
    out <- out + sum(h[D]) - sum(log(sum(exp(h[t >= u])) - (0:(m - 1)) / m * sum(exp(h[D]))))
  }
  -out
}
fit <- optim(rep(0, ncol(X)), nll, method = "BFGS", hessian = TRUE, control = list(reltol = 1e-14, maxit = 1000))
b <- fit$par; V <- solve(fit$hessian); seb <- sqrt(diag(V))
cat("Patients", length(t), " deaths", sum(e), "\n")
print(round(data.frame(B = b, HR = exp(b), lower = exp(b - 1.96 * seb), upper = exp(b + 1.96 * seb),
  row.names = colnames(X)), 3))
for (a in c(50, 70, 75)) {
  g <- c(spline3(a) - spline3(60), 0, 0, 0); l <- sum(g * b); s1 <- sqrt(drop(g %*% V %*% g))
  cat(sprintf("Age %d against 60: HR %.2f (%.2f to %.2f)\n", a, exp(l), exp(l - 1.96 * s1), exp(l + 1.96 * s1)))
}
X0 <- X; X <- X[, 4:6]; noage <- optim(rep(0, 3), nll, method = "BFGS", control = list(reltol = 1e-14)); X <- X0
cat(sprintf("Age overall: likelihood-ratio chi-square %.2f, df 3, p = %.4f\n", 2 * (noage$value - fit$value),
  pchisq(2 * (noage$value - fit$value), 3, lower.tail = FALSE)))
cat(sprintf("Likelihood-ratio chi-square %.2f, df %d\n", 2 * (nll(rep(0, ncol(X))) - fit$value), ncol(X)))

lp <- drop(X %*% b); con <- dis <- tie <- 0
for (i in which(e)) {
  j <- which(t > t[i] | (t == t[i] & !e)); z <- lp[i] - lp[j]
  con <- con + sum(z > 1e-6); dis <- dis + sum(z < -1e-6); tie <- tie + sum(abs(z) <= 1e-6)
}
cat(sprintf("C-index %.3f\n", (con + tie / 2) / (con + dis + tie)))
