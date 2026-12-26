# Stata replication scripts

Run from the repository root:

```stata
do "03_Do_Files/00_master.do"
```

Optional archived-cleaned-data route: `do "03_Do_Files/00_master.do" clean`.

| Script | Purpose |
| --- | --- |
| 00_master.do | Runs the steps in order, selecting the input route. |
| 01_data_cleaning.do | Imports the original WDI file, excludes aggregates, constructs the economy-year panel and annual unemployment differences, and saves the common sample indicator. |
| 02_descriptive_analysis.do | Generates Table 1 and Figures 1–2. |
| 03_econometric_analysis.do | Estimates the original 11 models and stores the results. |
| 04_results_export.do | Restores stored results and exports Tables 2–4. |

The four supplied scripts retain their estimation and export commands. Only the project-heading comments and directory handling were adapted; the master script is new. The output paths point to `Replication_Output/`, not the archived result folders. Stata/SE 18.0 and the SSC `estout` package are recommended. The scripts were not executed in the packaging environment.
