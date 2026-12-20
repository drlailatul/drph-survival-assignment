# Data dictionary

**File:** `lung_synthetic.csv`, with 228 simulated patients and 10 variables. All results in the report come from this file.

**Source of the structure:** `survival::lung`, the North Central Cancer Treatment Group (NCCTG) advanced lung cancer study (Loprinzi et al., *J Clin Oncol* 1994;12(3):601–607), shipped with the R package `survival`. That dataset is public and de-identified. The simulated file uses the same columns, types and coding. No complete row matches a row in the original.

## Raw variables

| Variable | Type | Description | Values / units | Missing | Used in analysis |
|---|---|---|---|---:|---|
| `inst` | integer | Institution code | 1–33 (18 institutions) | 1 | Sensitivity analysis (clustering) |
| `time` | integer | Survival time from study entry to death or last contact | days (8–1,022) | 0 | Yes → `time_m` |
| `status` | integer | Status at last contact | 1 = censored (alive), 2 = dead | 0 | Yes → `event`, `outcome` |
| `age` | integer | Age at entry | years (39–82) | 0 | Yes → `age_ns`, `age_group` |
| `sex` | integer | Sex | 1 = male, 2 = female | 0 | Yes |
| `ph.ecog` | integer | ECOG performance score, physician-rated | 0 = asymptomatic; 1 = symptomatic but ambulatory; 2 = in bed < 50% of day; 3 = in bed > 50%; 4 = bedbound (none in this file) | 1 | Yes → `ecog` |
| `ph.karno` | integer | Karnofsky performance score, physician-rated | 0 (bad) – 100 (good) | 1 | Descriptive, correlation and simple Cox; left out of the multiple model (Spearman −0.84 with ECOG) |
| `pat.karno` | integer | Karnofsky performance score, patient-rated | 0 (bad) – 100 (good) | 3 | Candidate in the multiple model; not in the final model |
| `meal.cal` | integer | Calories consumed at meals | kcal (100–2,700) | 47 | Descriptive and simple Cox only (simple Cox p above 0.25) |
| `wt.loss` | integer | Weight loss in the last six months | pounds (−20 to 69; negative = weight gain) | 14 | Candidate in the multiple model and sensitivity analysis; not in the final model |

**Data quality note.** Four patients scored ECOG 3. They have irregular Karnofsky values (such as 22 or 54, when the scale goes in tens), probably a product of the simulation. The values were kept.

## Derived variables (created in `report.qmd`)

| Variable | Derivation | Values |
|---|---|---|
| `time_m` | `time / 30.4375` | months |
| `event` | `status == 2` | 1 = died, 0 = censored |
| `outcome` | labelled copy of `status` | Censored, Died |
| `sex` | labelled copy of `sex` | Male (reference), Female |
| `ecog` | `ph.ecog`, with 3 merged into 2 (four patients scored 3) | "0" (reference), "1", "2-3" |
| `ecog_raw` | renamed copy of `ph.ecog` | 0–3 |
| `I(age/10)` | `age / 10`, calculated inside the models | decades, for the simple Cox model and the linear-age sensitivity analysis |
| `age_ns` | natural cubic spline of `age` with 3 df (knots at 39, 58, 68 and 82 years) | three spline terms, for the Cox models |
| `age_group` | `age` in three groups, for Kaplan-Meier curves and a sensitivity analysis | Under 60 (reference), 60-69, 70 and over |
| `ph_karno`, `pat_karno`, `meal_cal`, `wt_loss` | renamed copies | as above |

The final Cox model contains age as a natural spline with 3 degrees of freedom (`age_ns`), `sex` and `ecog`. In the simple Cox models, Karnofsky scores and weight loss are divided by 10 and meal calories by 100, so that each hazard ratio refers to a meaningful difference.

## Analysis definitions

- **Event:** death from any cause.
- **Time origin:** study entry (enrolment).
- **Censoring:** alive at last contact (end of follow-up or loss to follow-up).
- **Time scale:** months since entry.
