# Final model: R against SPSS

SPSS uses the Breslow method for tied survival times, so its output is compared with Breslow values from R. The report uses Efron; the hazard ratios differ by less than 0.01. The R columns are complete. **The SPSS columns are empty until a group member runs `spss_check.sps`.**

Age is a natural cubic spline with knots at 39, 58, 68 and 82 years. SPSS has no spline command in Cox regression, so the syntax calculates the three spline terms by formula. Single age coefficients have no direct meaning; the hazard ratios at chosen ages are in the third table.

| Term | SPSS row | B (R) | SE (R) | p (R) | HR (95% CI) (R) | SPSS B | SPSS HR | SPSS p |
|---|---|---|---|---|---|---|---|---|
| Age term 1 | age1 | 0.023 | 0.047 | 0.624 | – | | | |
| Age term 2 | age2 | -0.068 | 0.087 | 0.433 | – | | | |
| Age term 3 | age3 | 0.702 | 0.422 | 0.096 | – | | | |
| Female | sex | -0.810 | 0.177 | < 0.001 | 0.445 (0.314 to 0.629) | | | |
| ECOG 1 | ecog(1) | 0.344 | 0.197 | 0.081 | 1.411 (0.959 to 2.076) | | | |
| ECOG 2-3 | ecog(2) | 0.857 | 0.220 | < 0.001 | 2.355 (1.530 to 3.625) | | | |

| Other values | R | SPSS |
|---|---|---|
| Patients (deaths) in the model | 227 (158) | |
| -2 log likelihood, sex and ECOG only (Block 1) | 1445.785 | |
| -2 log likelihood, final model (Block 2) | 1431.862 | |
| Change when age is added (likelihood-ratio test, 3 df) | 13.923, p = 0.003 | |
| Median survival, months | 11.1 | |
| Log-rank chi-square: sex, ECOG, age group | 17.00, 10.50, 2.39 | |

| Age against 60 | HR (R, Breslow) | 95% CI |
|---|---|---|
| 50 years | 1.059 | 0.766 to 1.465 |
| 70 years | 1.132 | 0.816 to 1.570 |
| 75 years | 1.910 | 1.294 to 2.820 |

Agreement means the values match to about two decimal places. If they do not, first check the counts, then the reference categories, then that status 2 is the event.

Checked by: ____________  Date: ____________  SPSS version: ____________
