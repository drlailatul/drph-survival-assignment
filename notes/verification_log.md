# Verification log

## Step 2a (Read), 20 December 2026

**Method.** `lung_synthetic.csv` was counted with `awk`, without R, and compared with the prepared data. `report.qmd` also compares prepared and raw counts, and stops the render if they differ.

| Check | Raw file (awk) | Prepared data (R) | Match |
|---|---:|---:|---|
| Patients | 228 | 228 | Yes |
| Deaths | 159 | 159 | Yes |
| Censored | 69 | 69 | Yes |
| ECOG 0 | 68 | 68 | Yes |
| ECOG 1 | 104 | 104 | Yes |
| ECOG 2-3 | 55 | 55 | Yes |
| ECOG missing | 1 | 1 | Yes |
| ECOG 0, deaths | 41 | 41 | Yes |
| ECOG 1, deaths | 71 | 71 | Yes |
| ECOG 2-3, deaths | 46 | 46 | Yes |
| ECOG missing, deaths | 1 | 1 | Yes |
| ECOG 0, censored | 27 | 27 | Yes |
| ECOG 1, censored | 33 | 33 | Yes |
| ECOG 2-3, censored | 9 | 9 | Yes |
| ECOG missing, censored | 0 | 0 | Yes |
| Male | 133 | 133 | Yes |
| Female | 95 | 95 | Yes |
| Under 60 | 89 | 89 | Yes |
| 60-69 | 80 | 80 | Yes |
| 70 and over | 59 | 59 | Yes |

The raw ECOG 2-3 count is 51 patients with ECOG 2 (42 deaths) plus 4 with ECOG 3 (4 deaths).

**Data dictionary claims checked**

| Claim | Result |
|---|---|
| Missing: inst 1, ph.ecog 1, ph.karno 1, pat.karno 3, meal.cal 47, wt.loss 14, others 0 | Confirmed |
| Ranges and 18 institutions | Confirmed |
| No complete row matches `survival::lung` | Confirmed (0 matches) |
| Irregular Karnofsky values belong to the ECOG 3 patients | Confirmed: every value that is not a multiple of 5 is in one of these four patients |

**Problems found**

| Problem | Effect | Action |
|---|---|---|
| ECOG 3 patients have implausible scores: one has physician Karnofsky 54 but patient Karnofsky 16 | May affect correlations and the Karnofsky models | Values kept. Review at Step 2c |
| One-line R check failed to run because of command quoting | None on the report | Rerun from a script file |
| `survminer` and `ggpubr` were built under R 4.6.2; this computer has R 4.6.1 | Warning only; the report renders | Watch the plots from Step 2b onwards |

## Step 2b (Explore), 20 December 2026

**Method.** The Kaplan-Meier estimates were recalculated from the raw file with the product-limit and Greenwood formulas (log-transformed CI), without the `survival` package.

| Measure | Report | By hand | Match |
|---|---|---|---|
| Median survival, months (95% CI) | 11.1 (9.1 to 12.8) | 11.10 (9.13 to 12.81) | Yes |
| Survival at 6 months, % | 70.4 (64.6 to 76.7) | 70.38 (64.62 to 76.65) | Yes |
| Survival at 12 months, % | 46.8 (40.5 to 54.1) | 46.78 (40.48 to 54.07) | Yes |
| Survival at 24 months, % | 15.0 (9.8 to 23.0) | 15.03 (9.82 to 22.99) | Yes |
| Number at risk at 6, 12 and 24 months | 150, 88, 13 | 150, 88, 13 | Yes |

Descriptive table: counts match the Step 2a raw counts; means, SDs, medians and IQRs match a separate summary of the raw file. Both summaries were calculated in R.

**Choice of summary.** Skewness: age -0.25 (mean, SD used); physician Karnofsky -0.92, patient Karnofsky -0.88, meal calories 1.35, weight loss 1.10 (median, IQR used).

**Problems found**

| Problem | Effect | Action |
|---|---|---|
| Number-at-risk values did not line up with the time axis | The figure could be misread | First blamed on `theme_cleantable()`, which was incomplete: `survminer` does not equalise the panel widths. Fixed with the `draw_km()` helper and checked by eye |
| One render stopped with an R `inDL()` error (a package library failed to load) | That render failed; the cause was not found | The same file then rendered without error, and five repeat renders passed. Rerun the render if it recurs |

## Step 2c (Assume), 20 December 2026

**Method.** Sample sizes were counted with `awk`. Spearman correlations were recalculated from ranks. The likelihood-ratio test for age was recalculated with the Efron partial likelihood written out by hand, at the fitted coefficients.

| Check | Report | Independent | Match |
|---|---|---|---|
| Complete cases, five planned candidates (deaths) | 210 (142) | 210 (142) | Yes |
| Complete cases with meal calories added (deaths) | 171 (113) | 171 (113) | Yes |
| Spearman, ECOG and physician Karnofsky | -0.84 | -0.836 | Yes |
| Spearman, ECOG and patient Karnofsky | -0.55 | -0.549 | Yes |
| Spearman, both Karnofsky scores | 0.48 | 0.475 | Yes |
| Non-linearity of age, chi-square (2 df) | 9.12, p = 0.010 | 9.12 | Yes |

**Point to weigh.** AIC with sex and ECOG in the model: spline 1443.5, linear age 1448.7, age groups 1450.0. Age groups solve the linearity problem but fit less well than the spline, because risk keeps rising after 70. The age sensitivity analyses in Step 2e will show whether the sex and ECOG results depend on this.

**Problems found.** No new bugs. Decisions are pending from the group.

**Decisions by the group (before any simple Cox model was run):** keep ECOG 2 and 3 merged; leave physician Karnofsky out of the multiple model; meal calories is not added as clinically important and enters only if p < 0.25; age enters as three groups, with the spline as a sensitivity analysis.

## Step 2d (Apply), 20 December 2026

**Method.** Log-rank statistics were recalculated from observed and expected deaths. The final Cox model was refitted by maximising a hand-written Efron partial likelihood. Neither used the `survival` package.

| Check | Report | Independent | Match |
|---|---|---|---|
| Log-rank, sex | 17.00, df 1 | 17.00 | Yes |
| Log-rank, ECOG | 10.50, df 2, p = 0.005 | 10.50, p = 0.0053 | Yes |
| Log-rank, age group | 2.39, df 2, p = 0.303 | 2.39, p = 0.3027 | Yes |
| ECOG 0 vs 1, 0 vs 2-3, 1 vs 2-3 (chi-square) | 4.12, 10.67, 2.19 | 4.12, 10.67, 2.19 | Yes |
| Final model, patients (deaths) | 227 (158) | 227 (158) | Yes |
| HR age 60-69 | 0.99 (0.68 to 1.44) | 0.987 (0.677 to 1.440) | Yes |
| HR age 70 and over | 1.54 (1.03 to 2.29) | 1.539 (1.033 to 2.293) | Yes |
| HR female | 0.45 (0.32 to 0.63) | 0.446 (0.315 to 0.630) | Yes |
| HR ECOG 1 | 1.44 (0.98 to 2.12) | 1.439 (0.978 to 2.116) | Yes |
| HR ECOG 2-3 | 2.33 (1.50 to 3.61) | 2.331 (1.504 to 3.613) | Yes |

The "Report" hazard ratios are from the model stored in `report.qmd`. They are printed in the final table in Step 2e.

**Decision by the group.** Backward selection kept age group (p = 0.062) and forward selection did not add it. The group chose to keep it as a known confounder (reason corrected in Step 4 below). The refitted p-value for age group as a whole is 0.064, so it is not significant at 0.05 and must not be described as if it were.

**Problems found**

| Problem | Effect | Action |
|---|---|---|
| Pairwise log-rank table printed its row labels twice | Confusing table | Fixed with `row.names = FALSE` |
| Scratch script stopped at `drop1()` | None on the report | Replaced with explicit model comparisons |

## Step 2e (Assess), 20 December 2026

| Check | Report | Independent | Match |
|---|---|---|---|
| Likelihood-ratio test, df 5 | 36.02 | 36.02 (hand-written Efron likelihood) | Yes |
| C-index | 0.62 | 0.615 (pairs counted directly) | Yes |
| Proportional hazards, global | `cox.zph` p = 0.802 | p = 0.788 (likelihood-ratio test of covariate × log time) | Same conclusion |
| Global PH test on other time scales | KM scale: 0.80 | Rank 0.79, untransformed 0.66 | Same conclusion |
| Sample with weight loss added | 213 | 213 (expected in the instructions) | Yes |

Final hazard ratios were verified in Step 2d.

**Points to carry into the Interpretation**

- Five men aged 70 and over with ECOG 2 are the highest-risk group. All died within 3 months, sooner than the model predicted. The model underestimates risk for them.
- The C-index is 0.62: the model separates higher-risk from lower-risk patients only modestly.
- The largest change in any sex or ECOG hazard ratio across the five sensitivity analyses is 7% (ECOG 2-3 with linear age).
- Robust standard errors make the ECOG 1 interval exclude 1 (1.14 to 1.82). With only 18 institutions these errors can be too small, so this is not treated as evidence for ECOG 1.
- Removing the two most influential patients also moves the ECOG 1 interval to just above 1 (1.03 to 2.24). ECOG 1 is borderline.
- Age group as a whole: p = 0.054 (Wald, final table) and 0.064 (likelihood-ratio). Not significant at 0.05 by either.

**Problems found**

| Problem | Effect | Action |
|---|---|---|
| The spline's overall p-value was first a Wald test (p < 0.001) | Inconsistent with the likelihood-ratio tests used elsewhere | Replaced with the likelihood-ratio test (p = 0.003) |
| Cluster-robust model failed in a scratch script | None on the report | Caused by a wrapper function; it runs when called directly |

`report.qmd` renders to HTML without errors or warnings.

## Step 3 (Present): Results text, 20 December 2026

**Method.** All numbers come from inline R. A script read the rendered HTML, listed every decimal number in the Results text and searched for it in the tables. Each number was then compared by eye with the table it cites, because the script only shows that a value appears somewhere.

| Check | Result |
|---|---|
| Decimal numbers in the text | 48; 46 found in the tables |
| Two numbers not in a table | p = 0.010 for non-linear age (hand-checked in Step 2c: 0.0105); 7.0% largest HR change (2.168 / 2.331 = -7.0%, ECOG 2-3 with linear age) |
| Tables and figures cross-referenced | All 19 tables and 9 figures; no broken links |
| Statements made in words (such as "only ECOG 0 and 2-3 differed") | Tested in `report.qmd`; the render stops if one is no longer true |

**Word count so far (rendered text, equation excluded):** Objectives 81, Analysis 268, Results 342 (four paragraphs 324, notes on the equation 18). Total 691, leaving 309 for Interpretation and Summary.

**Problems found**

| Problem | Effect | Action |
|---|---|---|
| First draft was 345 words | Over the 300-word target | Trimmed to 324 |
| First draft left out ECOG 1 (HR 1.44, 0.98 to 2.12) | Selective reporting | Added |
| First draft rounded a 7.0% change up to "8%" | Misleading | Now shows the value |

## Step 3 (Present): Interpretation and Summary, 20 December 2026

| Check | Result |
|---|---|
| Interpretation numbers against the tables | 11 months (11.1), 15% at two years (15.0%), 55% lower hazard for women (1 - 0.446), 2.3 times for ECOG 2-3 (2.33). All match |
| Claims against earlier findings | Age group described as not significant overall; ECOG 1 as inconclusive; associations not described as causes |
| References | Packages: from `citation()`. Loprinzi 1994: from the `survival::lung` help page. Hosmer 2008: details from the assignment brief; the book itself was not opened |
| Main text word count | 994 of 1,000, with in-text citations counted and the equation excluded |

**Problems found**

| Problem | Effect | Action |
|---|---|---|
| First draft was 1,006 words | Over the limit | Trimmed |
| "R" became "r" in a reference title | Wrong title | Protected with braces in `references.bib` |

## Step 4 (Publish): preparation, 20 December 2026

| Check | Result |
|---|---|
| `checks/verify_independent.R` (base R only) | Runs; output saved in `checks/verify_output.txt` and agrees with the report |
| Data dictionary corrected | Age, Karnofsky scores, meal calories, weight loss and final model now match the report |
| Clean copy of the files to be published | Report and both appendices render; the verification script gives identical output |
| Scan for email addresses, keys, tokens and local user paths | None of ours. One copyright line from a bundled library contains its author's address |

## Step 4: cross-check with textbooks and course notes, 20 December 2026

Sources: Kleinbaum and Klein (2012), Musa et al. (2024), and the course lecture and practical notes. Relevant pages were read, not the whole books.

| Check | Result |
|---|---|
| Our methods on the leukaemia remission data (Kleinbaum and Klein, p. 30) | 16 of 18 values match; two differ by 0.001 because the book subtracts rounded numbers or rounds. The Cox models needed Breslow ties to match; our report uses Efron |
| Proportional hazards test on the same data | p = 0.993 and 0.916 against 0.917 and 0.944 in the book, which uses other versions of the test. Same conclusion |
| Peto-Peto tests | Sex p < 0.001, ECOG p = 0.018, age group p = 0.366. Same conclusions as log-rank |
| Screening at p < 0.20 by likelihood-ratio test | Same variables as our p < 0.25. Age group is a planned candidate in both |
| `cox.zph` on the log-time scale | Global p = 0.785; smallest p for a variable 0.381 |
| Grønnesby-Borgan test | p = 0.201, 0.059, 0.089, 0.256 and 0.080 for 4, 5, 6, 8 and 10 requested groups. Deciles reported. Ten requested groups give nine, because only 18 distinct risk scores exist |
| Influence, sum of squared dfbetas above mean + 3 SD | Three patients. Without them: women 0.39 (0.27 to 0.56), ECOG 1 1.62 (1.10 to 2.39), ECOG 2-3 2.55 (1.65 to 3.97), age 70 and over 1.40 (0.94 to 2.08) |
| Re-run by a friend in Positron | Reported to the group as similar. Not seen by the AI; values compared were not recorded |

**Problems found**

| Problem | Effect | Action |
|---|---|---|
| Age group was called a confounder | Removing it changes the sex and ECOG coefficients by at most 9.8%, below the 20% in the course notes | Reason changed to clinically important. Model unchanged |
| "Proportional hazards held" | A test cannot prove the assumption | Changed to "no violation found" |
| Hosmer 2008 was cited for selection cut-offs but never opened | Unsupported citation | Removed; replaced by sources that were read |
| Influence was first judged by removing only two patients | ECOG 1 and age 70 and over depend on three patients | Course rule adopted; reported in Results |

Main text after these changes: 996 of 1,000 words.

## Step 4: age, literature and SPSS preparation, 21 December 2026

| Check | Result |
|---|---|
| Blanchard 2011, two SWOG trials, 616 patients (full text) | Age 70 and over: median survival 7 against 9 months, p = 0.04; similar after adjusting for treatment, stage, performance status and weight loss |
| Gu 2020, SEER, 34,882 patients with metastases (full text) | Age 80 and over against 59 and under: HR 1.76 (1.63 to 1.92), adjusted |
| Feliciano 2018, three trials, 730 patients (abstract) | Age 65 and over: HR 1.096 (0.94 to 1.28), adjusted and stratified by performance score; similar with a cut-off of 70 |
| Kawaguchi 2010, 26,957 patients (abstract) | Good performance status and female sex were independent favourable factors |
| Our data | Age 60-69 HR 0.99, age 70 and over HR 1.54 (p = 0.034), age group overall p = 0.064. Linear age, per 10 years: HR 1.24 (1.02 to 1.50) |
| Breslow against Efron ties | All hazard ratios agree to within 0.002 |
| SPSS | Syntax written but not run by the AI, because SPSS is not installed on this computer |
| Workflow in Appendix A | Confirmed as accurate by the group |

**Conclusion.** The literature mostly supports worse survival in older patients, but not every study agrees. Our data show a higher hazard from age 70, not a steady rise across the age groups. The report says so.

## Self-assessment rechecked against the brief, 21 December 2026

Interpretation raised from 12 to 13 and Evaluation from 12 to 13; total 87. Evaluation is held at 13 until the SPSS check is done. One sentence on the survival curves was added to the Interpretation because the brief asks for it, and a repeated statement of the 0.05 level was removed. Appendix A now discloses the literature search, SPSS syntax and drafting by the AI.

## Final model changed to a spline for age, 21 December 2026

**Decision by the group.** Age enters the final model as a natural spline (3 df, knots at 39, 58, 68 and 82 years), because it fits better. This returns to the form in the original data dictionary. It was decided after both results had been seen, which Appendix B states. Entries above this line describe the earlier model with age groups.

| Check | Result |
|---|---|
| AIC, adjusted for sex and ECOG | Linear 1448.7, age groups 1450.0, spline 3 df 1443.5, spline 4 df 1444.8 |
| Selection | Backward and forward now agree on age, sex and ECOG (p = 0.008, < 0.001, 0.001) |
| Final model, 227 patients, 158 deaths | Women 0.44 (0.31 to 0.63), ECOG 1 1.41 (0.96 to 2.08), ECOG 2-3 2.36 (1.53 to 3.63), age 75 against 60 1.91 (1.29 to 2.82); age overall p = 0.003 |
| Recalculated in base R with a hand-written spline and Efron likelihood | Identical to two decimals, including the C-index (0.632) and the overall test of age (13.94, 3 df) |
| Proportional hazards | Global p = 0.475, 0.470, 0.337 and 0.615 on the km, rank, identity and log scales. The smoothed curve for the first age term moves away from the constant line at about 4 to 7 months, but its own test gives p = 0.172 |
| Grønnesby-Borgan test | p = 1.000, 0.661, 0.388, 0.627 and 0.680 for 4, 5, 6, 8 and 10 groups |
| Influence | Three patients flagged (ages 82, 45 and 39). Without them, age 75 against 60 2.11 (1.40 to 3.16), ECOG 1 1.55 (1.05 to 2.29) |
| Men aged 70 and over with ECOG 2-3 | Still underestimated: 5 deaths observed, 1.0 expected (1.1 with age groups). The AI first wrote that the spline had fixed this; checking showed it had not, and the limitation was restored |
| Limitation added | Only three patients were aged 80 or over |
| Layout | Four tables and four figures in Results; the rest in a supplement. `tbl-ph` and `tbl-fit` joined as `tbl-assess`; curves for sex and ECOG joined as `fig-km-groups` |
| Main text | 998 of 1,000 words |

## Folder reorganised, 21 December 2026

Data moved to `data/`, the appendices to `appendices/`, and the checking scripts and SPSS files from `notes/` to `checks/`. File paths were updated. No data, analysis or result changed. Older entries and prompts may show the earlier locations.

## Comparison with the group's submitted report, 21 December 2026

Compared with `nadjwashokri/Survival-Analysis`. This repository is a separate practice version.

| Check | Result |
|---|---|
| Data | Identical files |
| Group's final model (age groups), refitted | Matches their report: women 0.45, ECOG 1 1.44, ECOG 2-3 2.33, age 70 and over 1.54; AIC 1450.0 |
| Age 75 against 55, spline | 1.78 (1.17 to 2.71) in both reports |
| Test of non-linear age | p = 0.010 here (227 patients), p = 0.028 in theirs, which also adjusts for weight loss (213 patients) |
| Gap found here | 17 of the 18 patients excluded from variable selection died (94%), against 142 of 210 included (68%). Limitation added; other sentences shortened to keep the word limit |
