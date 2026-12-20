* Independent check of the final Cox model in SPSS.
* Change the file path below to where lung_synthetic.csv is saved, then Run > All.
* NA entries are read as system-missing; SPSS may show a warning for each, which is expected.
* SPSS uses the Breslow method for ties, so compare with checks/spss_comparison.md.

GET DATA
  /TYPE=TXT
  /FILE='C:\CHANGE\THIS\PATH\lung_synthetic.csv'
  /DELIMITERS=","
  /QUALIFIER='"'
  /ARRANGEMENT=DELIMITED
  /FIRSTCASE=2
  /VARIABLES=inst F3.0 time F5.0 status F1.0 age F3.0 sex F1.0 ph_ecog F1.0
    ph_karno F3.0 pat_karno F3.0 meal_cal F5.0 wt_loss F4.0.

COMPUTE time_m = time / 30.4375.
RECODE age (LO THRU 59=1) (60 THRU 69=2) (70 THRU HI=3) INTO age_group.
RECODE ph_ecog (0=0) (1=1) (2 THRU 3=2) INTO ecog.

* Natural cubic spline for age, knots at 39, 58, 68 and 82 years (same model as ns(age, 3) in R).
COMPUTE age1 = age.
COMPUTE age2 = (MAX(age - 39, 0)**3 - MAX(age - 68, 0)**3 * (82 - 39) / (82 - 68)
  + MAX(age - 82, 0)**3 * (68 - 39) / (82 - 68)) / (82 - 39)**2.
COMPUTE age3 = (MAX(age - 58, 0)**3 - MAX(age - 68, 0)**3 * (82 - 58) / (82 - 68)
  + MAX(age - 82, 0)**3 * (68 - 58) / (82 - 68)) / (82 - 39)**2.

VALUE LABELS status 1 'Censored' 2 'Died'
  /sex 1 'Male' 2 'Female'
  /age_group 1 'Under 60' 2 '60-69' 3 '70 and over'
  /ecog 0 '0' 1 '1' 2 '2-3'.
EXECUTE.

* Check the counts first: 228 patients, 159 deaths; age groups 89, 80, 59; ECOG 68, 104, 55, 1 missing.
FREQUENCIES VARIABLES=status sex age_group ecog.

* Median survival overall, then log-rank tests.
KM time_m /STATUS=status(2) /PRINT=MEAN.
KM time_m BY sex /STATUS=status(2) /PRINT=MEAN /TEST=LOGRANK /COMPARE=OVERALL POOLED.
KM time_m BY ecog /STATUS=status(2) /PRINT=MEAN /TEST=LOGRANK /COMPARE=OVERALL POOLED.
KM time_m BY age_group /STATUS=status(2) /PRINT=MEAN /TEST=LOGRANK /COMPARE=OVERALL POOLED.

* Final model. The first category of each variable is the reference.
* Block 1 has sex and ECOG; Block 2 adds the three age terms, so the change from the
* previous block is the overall test of age.
COXREG time_m
  /STATUS=status(2)
  /CATEGORICAL=sex ecog
  /CONTRAST(sex)=INDICATOR(1)
  /CONTRAST(ecog)=INDICATOR(1)
  /METHOD=ENTER sex ecog
  /METHOD=ENTER age1 age2 age3
  /PRINT=CI(95).
