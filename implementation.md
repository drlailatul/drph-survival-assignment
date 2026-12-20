# Implementation plan

**Status:** Steps 1 to 3 are done. Step 4 files are prepared and cross-checked against two textbooks and the course notes; publishing waits for the group's approval.

**Change after the analysis (21 December 2026):** age now enters the final model as a natural spline with 3 df, as in the original data dictionary, because it fits better than age groups. Secondary tables and figures moved to a supplement. Wherever the plan below says age group in a Cox model, read the spline.

The plan below was written before the analysis, when only the brief, the data dictionary and the dataset's structure had been read.

## 1. What was found before planning

**Event coding.** There is no separate event column. `status` holds 1 or 2 with none missing. By the data dictionary, 1 = censored (alive) and 2 = dead. The agreed recoding is `event = 1` for died and `event = 0` for censored.

**Conflicts and how they are settled**

| Issue | Decision |
|---|---|
| The prompt uses age groups in the final model; the dictionary says `ns(age, 3)` | Age groups. The dictionary is corrected |
| The dictionary lists patient Karnofsky as descriptive and simple Cox only; the prompt makes it a candidate | Candidate. The dictionary is corrected |
| The dictionary already says weight loss is not in the final model | Left open until Step 2d, then the dictionary is updated to match |
| The Step 3 prompt states some findings in advance (age not linear, physician Karnofsky excluded) | Written only if the output and the Step 2c decisions support them |
| ECOG 3 is merged in Step 2a, but small categories are checked in Step 2c | Merge in 2a as instructed. Step 2c reports the original counts and confirms or questions the merge |
| `meal.cal` has 47 missing values | Candidate if p < 0.25 or clinically important. Its effect on the sample size is reported first |
| The GitHub link is a profile | New public repository `drph-survival-assignment` |

**Deadline.** The brief says 20 December 2026, 4:00 pm (MYT). The group should confirm its submission arrangement.

## 2. Files

| File | Created in | Pushed |
|---|---|---|
| `AGENTS.md`, `implementation.md` | Now | Yes |
| `report.qmd` | Step 1 | Yes |
| `report.html` | Step 2a onwards | Yes |
| `notes/verification_log.md` | Step 2a | Yes |
| `references.bib` | Step 3 | Yes |
| `appendices/appendix_a_ai_workflow.qmd`, `appendices/appendix_b_evaluation.qmd`, and their HTML | Step 4 | Yes |
| `notes/prompts.md` (full prompts) | Step 4 | Yes, after a privacy check |
| `README.md`, `.gitignore` | Step 4 | Yes |
| `data/lung_synthetic.csv`, `data/data_dictionary.md` | Already here | Yes |
| `brief/drph_survival_ai_assignment.pdf` | Already here | **No** |

## 3. Word budget (limit 1,000)

| Section | Words |
|---|---:|
| Objectives | 130 |
| Analysis (six paragraphs, about 50 each) | 300 |
| Results | 300 |
| Interpretation | 190 |
| Summary | 70 |
| **Total** | **990** |

Definitions, exposures and hypotheses go in tables, which do not count. The Analysis paragraphs say what was done; Results says what was found.

## 4. Steps

Each step ends with a render, a check, and a stop for your go-ahead.

### Step 1. Reason

Create `report.qmd` with five sections: Objectives, Analysis, Results, Interpretation, Summary. HTML output is self-contained. Draft Objectives:

- **Research question:** Which baseline characteristics predict time to death among patients with advanced lung cancer?
- **General objective:** To determine the prognostic factors for survival among patients with advanced lung cancer.
- **Specific objectives:**
  1. To estimate the median survival time.
  2. To compare survival between groups using the Kaplan-Meier method and log-rank test.
  3. To identify prognostic factors using multiple Cox proportional hazards regression.

| Element | Definition |
|---|---|
| Outcome (event) | Death from any cause |
| Time origin | Study entry |
| Time unit | Months (days / 30.4375) |
| Censoring | Alive at last contact |
| Exposures | Age, sex, ECOG, physician Karnofsky, patient Karnofsky, meal calories, weight loss |
| Not an exposure | Institution, used only for clustering in a sensitivity analysis |

| Test | Null hypothesis | Alternative hypothesis |
|---|---|---|
| Log-rank (sex, ECOG, age group) | The survival functions are the same in all groups | At least one group's survival function differs |
| Cox model, each variable | Adjusted for the others, the variable is not associated with the hazard of death (all its β = 0; HR = 1) | At least one of its β ≠ 0 (HR ≠ 1) |
| Cox model, overall | All β = 0 | At least one β ≠ 0 |

Significance level: 0.05, two-sided.

### Step 2a. Read

1. Load `survival`, `survminer`, `dplyr` and `knitr`. Read the CSV.
2. Create `event`, `time_m`, `sex`, `ecog` and `age_group`.
3. Check deaths, censored cases and patients per ECOG group (with missing) against the raw file. The code stops with an error if they differ.
4. Check for impossible values, and check the dictionary's missing counts and its claim that no row matches `survival::lung`.
5. Write the data preparation paragraph.

### Step 2b. Explore

1. Descriptive table: n (%) for categorical variables; mean (SD) for roughly symmetric numerical variables, otherwise median (IQR); number missing for each.
2. Overall Kaplan-Meier curve in months with number at risk and median line.
3. Median survival (95% CI), and survival at 6, 12 and 24 months (95% CI).
4. Write the methods paragraph.

### Step 2c. Assume

| Check | Method |
|---|---|
| Small categories | Patients and deaths per category, before and after merging ECOG 3 |
| Missing data | Missing per candidate; complete-case sample with and without `meal.cal` |
| Correlation | Spearman, ECOG against both Karnofsky scores and between the two scores |
| Linearity of age | Martingale residual plot with a smoother, and a spline against a linear term (likelihood-ratio test) |
| Log-minus-log | Plots for sex and ECOG |

Give recommendations and wait. **Your decisions here:** keep the ECOG merge or not, exclude physician Karnofsky or not, whether `meal.cal` is clinically important enough to include regardless of p, and confirm the form of age.

### Step 2d. Apply

1. Kaplan-Meier curves by sex, ECOG and age group with log-rank tests. Pairwise log-rank for ECOG, Bonferroni-corrected for three comparisons.
2. Simple Cox for every variable: B, Wald, crude HR (95% CI), p-value.
3. Fix the candidates: age group, sex, ECOG, patient Karnofsky and weight loss, plus any other variable with p < 0.25, subject to the Step 2c decisions. Age enters once, as age group.
4. Make one complete-case dataset for these candidates, so every model compared uses the same patients.
5. Backward and forward selection by likelihood-ratio test (enter p < 0.05, remove p > 0.10). ECOG and age group enter or leave as whole variables. If the two methods disagree, stop and ask.
6. If `meal.cal` is a candidate, repeat selection without it and report whether the choice changes.
7. Refit the chosen model on all patients with complete data for those variables.
8. Test each two-way interaction with a likelihood-ratio test. If any has p ≤ 0.05, stop and ask.
9. Table of each variable with the reason it stayed or was dropped.

### Step 2e. Assess

1. Proportional hazards: `cox.zph` per variable and overall; scaled Schoenfeld plot per coefficient.
2. Martingale residuals against the linear predictor; dfbeta, with influential cases listed.
3. Fit: likelihood-ratio test and C-index.
4. Final table: B, Wald (df), adjusted HR (95% CI), p-value.
5. Model equation, h(t) = h0(t) × exp(...), with coefficients filled from R.
6. Sensitivity table of the final HRs against:
   - (a) age as a spline
   - (b) linear age
   - (c) weight loss added (you expect n = 213; the code will confirm)
   - (d) Breslow ties instead of Efron
   - (e) robust standard errors clustered by `inst` (one patient has no institution code)
7. State whether the assumptions are met. If proportional hazards fails, propose options such as stratification and wait.
8. Render to HTML and log any bugs.

If selection already keeps weight loss, analysis (c) becomes redundant and I will suggest a replacement.

### Step 3. Present

1. Write Results: about 300 words in four labelled paragraphs (Explore, Assume, Apply, Assess), findings only, inline R throughout, every table and figure cross-referenced.
2. Render. Check each number in the text against the tables. Report the word count for Objectives + Analysis + Results.
3. Stop for your review.
4. Draft Interpretation (plain-language meaning, public health meaning, limitations including that the data are synthetic) and Summary. State the total word count at the end of the report.

### Step 4. Publish

1. **Appendix A** (at most 800 words): environment, context, 3-5 key prompts, workflow diagram, data protection.
2. **Appendix B:** verification strategy, findings from the log, self-assessment against the rubric, reflection. Your group writes or confirms the scores and the reflection.
3. Correct `data/data_dictionary.md`. Write `README.md` with members, dataset description and steps to reproduce.
4. Search every file for personal information and secrets. Re-render from a clean copy.
5. Show the file list. After your yes, create the public repository and push.

## 5. How the numbers will be verified

- Raw-data counts compared with the prepared data (Step 2a).
- Kaplan-Meier median and one log-rank statistic recalculated without the `survival` package.
- The final Cox model refitted in a separate script from the raw CSV, then compared with the report.
- Every number in the text compared with its table.
- All checks and errors recorded in `notes/verification_log.md`.

## 6. Still needed from you

| Needed | By |
|---|---|
| Approval of this plan, including the draft Objectives | Step 1 |
| The four decisions listed under Step 2c | Step 2d |
| Names and matric numbers of all group members, and the group number | Step 4 |
| Course code and name | Step 4 |
| Self-assessment scores and reflection | Step 4 |
