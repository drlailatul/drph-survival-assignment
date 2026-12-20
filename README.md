# Prognostic factors for survival in advanced lung cancer

Group assignment for **GDT 500/3 Multivariable Analysis**, DrPH programme: an AI-assisted survival analysis using Kaplan-Meier curves and the Cox proportional hazards model.

## Group members

| Name | Matric number |
|---|---|
| Dr. Mohd Sharif bin Mohd Ali | 24203196 |
| Dr. Nurul Nadjwa binti Mohamed Shokri | 24203297 |
| Dr. Lailatul Nur binti Noor Azmi | 24203200 |
| Dr. Nur Ainatun Nadrah binti Mizam | 24203207 |

## Dataset

`lung_synthetic.csv` contains 228 simulated patients and 10 variables. It has the same columns and coding as `survival::lung`, the public, de-identified North Central Cancer Treatment Group lung cancer data in the R package `survival`. No complete row matches a row in that dataset. The repository contains no real patient data.

The outcome is death from any cause. Time runs from study entry to death or last contact, in months. Every variable is described in [data_dictionary.md](data_dictionary.md).

**The results come from simulated patients and must not be used to guide care.**

## Contents

| File | Content |
|---|---|
| `report.qmd`, `report.html` | Analytic report with supplementary tables and figures (source and rendered) |
| `appendix_a_ai_workflow.qmd`, `.html` | Appendix A: how AI was used |
| `appendix_b_evaluation.qmd`, `.html` | Appendix B: verification, findings, self-assessment, reflection |
| `lung_synthetic.csv`, `data_dictionary.md` | Data and variable descriptions |
| `AGENTS.md`, `implementation.md` | Instructions and plan given to the AI |
| `notes/prompts.md` | Full prompts and decisions |
| `notes/verification_log.md` | Checks made and problems found at each step |
| `notes/verify_independent.R`, `notes/verify_output.txt` | Main results recalculated in base R, and the output |
| `notes/verify_textbook.R`, `notes/verify_textbook_output.txt` | Our methods run on a published textbook example, and the output |
| `notes/spss_check.sps`, `notes/spss_comparison.md` | SPSS syntax for the final model, and the R values to compare with it |
| `references.bib` | References |

GitHub shows `.html` files as code. Download them and open them in a browser to read them.

## Reproduce the analysis

1. Install [R](https://www.r-project.org/) and [Quarto](https://quarto.org/). We used R 4.6.1 and Quarto 1.11.9.
2. Install the packages in R:

   ```r
   install.packages(c("survival", "survminer", "dplyr", "knitr", "rmarkdown"))
   ```

3. Download this repository and open a terminal in its folder.
4. Render the report and appendices:

   ```
   quarto render report.qmd
   quarto render appendix_a_ai_workflow.qmd
   quarto render appendix_b_evaluation.qmd
   ```

   Use Render, not "Run All": some results quoted early in the text are calculated by chunks that appear later.

5. Optional: recalculate the main results without the `survival` package, and test the methods on a textbook example:

   ```
   Rscript notes/verify_independent.R
   Rscript notes/verify_textbook.R
   ```

Versions used: survival 3.8-6, survminer 0.5.2, dplyr 1.2.1, knitr 1.52.

## Use of AI

The analysis and text were produced with Claude Opus 5.5 in Claude Code, under the group's direction. Appendix A describes the workflow and Appendix B the evaluation.
