# Benchmark against a published example.
# Kleinbaum DG, Klein M. Survival Analysis: A Self-Learning Text, 3rd ed. Springer; 2012.
# Leukaemia remission data (Freireich et al., 1963), printed on p. 30.
# The same R functions used in report.qmd, and the hand-written formulas in
# verify_independent.R, are run on these data and compared with the printed answers.
# Run from the project folder:  Rscript checks/verify_textbook.R

library(survival)

trt_t <- c(6, 6, 6, 7, 10, 13, 16, 22, 23, 6, 9, 10, 11, 17, 19, 20, 25, 32, 32, 34, 35)
trt_w <- c(2.31, 4.06, 3.28, 4.43, 2.96, 2.88, 3.60, 2.32, 2.57, 3.20, 2.80, 2.70, 2.60,
  2.16, 2.05, 2.01, 1.78, 2.20, 2.53, 1.47, 1.45)
pla_t <- c(1, 1, 2, 2, 3, 4, 4, 5, 5, 8, 8, 8, 8, 11, 11, 12, 12, 15, 17, 22, 23)
pla_w <- c(2.80, 5.00, 4.91, 4.48, 4.01, 4.36, 2.42, 3.49, 3.97, 3.52, 3.05, 2.32, 3.26,
  3.49, 2.12, 1.50, 3.06, 2.30, 2.95, 2.73, 1.97)
d <- data.frame(
  t = c(trt_t, pla_t), e = c(rep(1, 9), rep(0, 12), rep(1, 21)),
  rx = rep(0:1, each = 21), w = c(trt_w, pla_w)
)

# R functions used in the report
km   <- survfit(Surv(t, e) ~ rx, data = d)
med  <- summary(km)$table[, "median"]
s_tr <- summary(km[1], times = c(6, 7, 10, 13, 16, 22, 23))$surv
lr0  <- survdiff(Surv(t, e) ~ rx, data = d)$chisq
m1   <- coxph(Surv(t, e) ~ rx, data = d, ties = "breslow")      # the book uses Breslow ties
m2   <- coxph(Surv(t, e) ~ rx + w, data = d, ties = "breslow")
m3   <- coxph(Surv(t, e) ~ rx * w, data = d, ties = "breslow")

# Hand-written log-rank, as in verify_independent.R
O <- E <- V <- 0
for (u in unique(d$t[d$e == 1])) {
  n <- sum(d$t >= u); n1 <- sum(d$t >= u & d$rx == 1); D <- sum(d$t == u & d$e == 1)
  O <- O + sum(d$t == u & d$e == 1 & d$rx == 1); E <- E + D * n1 / n
  if (n > 1) V <- V + D * (n - D) / (n - 1) * n1 / n * (1 - n1 / n)
}

check <- function(what, page, book, ours, digits) {
  data.frame(Result = what, Page = page, Book = book, Ours = round(ours, digits),
    Match = ifelse(abs(round(ours, digits) - book) < 0.5 * 10^-digits, "Yes", ifelse(abs(ours - book) <= 0.0015, "Rounding", "NO")))
}
s2 <- summary(m2)$coefficients
tab <- rbind(
  check("Median, treatment (weeks)", 30, 23, med[[1]], 0),
  check("Median, placebo (weeks)", 30, 8, med[[2]], 0),
  check(paste0("Survival, treatment, week ", c(6, 7, 10, 13, 16, 22, 23)), 65,
    c(.8571, .8067, .7529, .6902, .6275, .5378, .4482), s_tr, 4),
  check("Log-rank chi-square, survdiff", 70, 16.79, lr0, 2),
  check("Log-rank chi-square, hand-written", 70, 16.79, (O - E)^2 / V, 2),
  check("Model 1, treatment coefficient", 102, 1.509, coef(m1)[[1]], 3),
  check("Model 2, treatment coefficient", 102, 1.294, s2[1, 1], 3),
  check("Model 2, treatment SE", 102, 0.422, s2[1, 3], 3),
  check("Model 2, log WBC coefficient", 102, 1.604, s2[2, 1], 3),
  check("Model 2, log WBC SE", 102, 0.329, s2[2, 3], 3),
  check("Model 2, log likelihood", 102, -72.280, m2$loglik[2], 3),
  check("Interaction, likelihood-ratio chi-square", 104, 0.428, anova(m2, m3)[2, "Chisq"], 3)
)
print(tab, row.names = FALSE)
cat("\nProportional hazards test, model 2 (the book, p. 182, reports p = 0.917 and 0.944;\n",
  "it uses Stata/SAS versions of the test, so exact agreement is not expected):\n", sep = "")
print(round(cox.zph(m2, transform = "rank")$table, 3))
