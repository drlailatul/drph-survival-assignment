# AGENTS.md

Instructions for any AI assistant working in this folder. Read this file, then `implementation.md`, before doing anything.

## Project

DrPH group assignment: a survival analysis report in Quarto, using R.

- **Research question:** Which baseline characteristics predict time to death among patients with advanced lung cancer?
- **Data:** `data/lung_synthetic.csv`, 228 synthetic patients and 10 variables, in the structure of `survival::lung`.
- **Brief:** `brief/drph_survival_ai_assignment.pdf` (local only, never pushed).

## Workflow: RREAAAPP

| Step | Name | Output |
|---|---|---|
| 1 | Reason | Objectives section, `report.qmd` skeleton |
| 2a | Read | Setup and data chunks, counts checked |
| 2b | Explore | Descriptive table, overall Kaplan-Meier curve |
| 2c | Assume | Pre-model checks and recommendations |
| 2d | Apply | Log-rank tests, simple and multiple Cox models |
| 2e | Assess | Diagnostics, final table, sensitivity analyses |
| 3 | Present | Results, then Interpretation and Summary |
| 4 | Publish | Appendices, README, GitHub |

**Stop after every step.** Show the output and wait for the user's go-ahead before starting the next one.

## Definitions agreed with the user

| Item | Definition |
|---|---|
| Event | `event = 1` if `status == 2` (died, any cause) |
| Censored | `event = 0` if `status == 1` (alive at last contact) |
| Time origin | Study entry |
| Time | `time_m = time / 30.4375`, in months |
| Sex | 1 = Male (reference), 2 = Female |
| ECOG | 0 (reference), 1, 2-3 |
| Age group | Under 60 (reference), 60-69, 70 and over. Used for Kaplan-Meier curves and log-rank tests only |
| Main model | Age enters as a natural spline with 3 df (changed from age groups on 21 December 2026). Age groups and linear age are sensitivity analyses |
| Selection | Likelihood-ratio tests: enter at p < 0.05, remove at p > 0.10 |
| `meal.cal` | Multiple-model candidate if simple Cox p < 0.25, or if the user judges it clinically important |

Where `data/data_dictionary.md` disagrees with this table, this table wins.

## Rules

1. **Ask before assuming.** If the data, brief and instructions disagree, say so and ask.
2. **Report what the output shows.** The user's prompts and the data dictionary mention expected findings (for example, that age is not linear). Treat them as expectations to check. If the output differs, tell the user and write the actual result.
3. **Never type a result by hand.** Every number in the text comes from inline R.
4. **Do not change data or model decisions silently.** Recommend, then wait for agreement.
5. **Do not edit `data/lung_synthetic.csv`.**
6. **Do not select variables with `step()`.** It uses AIC. Use likelihood-ratio tests on one fixed complete-case dataset.
7. **Keep findings apart from meaning.** Results has findings only; meaning goes in Interpretation.
8. **Do not invent references.** Cite only sources that have been checked, and packages through `citation()`.
9. **Log every bug, wrong number and correction** in `notes/verification_log.md` when it happens.

## Writing

- Plain English, short sentences, for public health readers.
- Main text at most 1,000 words; Appendix A at most 800. Tables, figures, captions, code and references do not count.
- Report HRs with 95% CI and p-value. Write p < 0.001, never p = 0.000.
- Label every chunk. Tables use `tbl-` and figures use `fig-`, each with a caption and a cross-reference in the text.

## Environment

- Windows 11, R 4.6.1, Quarto 1.11.9.
- `Rscript` is not on PATH. Use `C:\Program Files\R\R-4.6.1\bin\Rscript.exe`.
- Required packages: `survival`, `survminer`, `dplyr`, `knitr`. Ask before adding others.
- Render: `quarto render report.qmd`. A step is finished only when this runs without error.

## Privacy and publishing

- The repository will be public: `github.com/drlailatul/drph-survival-assignment`.
- Never push the assignment PDF, real data, identifiable information, passwords, keys or tokens.
- Do not expose the user's email address in commits. Use the GitHub no-reply address.
- Show the full file list and get a clear yes before creating the repository or pushing.
