*==========================================================
* PROJECT: Economic Growth and Youth Unemployment:
*          A Descriptive Cross-Country Analysis of Okun's Law
* AUTHOR:  Eugene Awuah
* DO-FILE: 04_results_export.do
* PURPOSE: Export final regression tables
*==========================================================

clear all
set more off

* 1. Define project directories

global root "."

global clean "$root/Replication_Output/02_Cleaned_Data"
global dofiles "$root/03_Do_Files"
global tables "$root/Replication_Output/04_Tables"
global figures "$root/Replication_Output/05_Figures"

* Keep archived inputs and original exports unchanged.
capture mkdir "$root/Replication_Output"
capture mkdir "$clean"
capture mkdir "$tables"
capture mkdir "$figures"
global models "$tables/Stored_Models"

* 2. Load cleaned dataset

use "$clean/WDI_cleaned_panel.dta", clear

xtset country_id year

count if main_estimation_sample == 1

assert r(N) == 2735

* 3. Verify availability of esttab

capture which esttab

if _rc {
    ssc install estout
}

* 4. Restore saved estimation results

foreach model in y_pool y_fe y_twfe ///
    t_pool t_fe t_twfe gap_twfe ///
    y_nocovid t_nocovid y_trim t_trim {

    quietly estimates use "$models/`model'.ster"

    if inlist("`model'", "y_pool", "t_pool") {

        estadd local country_fe "No", replace
        estadd local year_fe "No", replace
    }
    else if inlist("`model'", "y_fe", "t_fe") {

        estadd local country_fe "Yes", replace
        estadd local year_fe "No", replace
    }
    else {

        estadd local country_fe "Yes", replace
        estadd local year_fe "Yes", replace
    }

    estimates store `model'
}

estimates dir

* 5. Define common table formatting

local common ///
    keep(gdp_growth) ///
    coeflabels(gdp_growth "Real GDP growth (%)") ///
    b(4) se(4) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    stats(country_fe year_fe N N_clust r2_w, ///
        fmt(0 0 0 0 4) ///
        labels("Economy fixed effects" ///
        "Year fixed effects" ///
        "Observations" ///
        "Economies" ///
        "Within R-squared"))

*==========================================================
* SECTION 1: TABLE 2 - BASELINE RESULTS
*==========================================================

* 6. Display baseline regression results

esttab y_pool y_fe y_twfe t_pool t_fe t_twfe, ///
    `common' ///
    mtitles("Youth OLS" "Youth FE" "Youth TWFE" ///
            "Overall OLS" "Overall FE" "Overall TWFE") ///
    title("Table 2. Baseline Okun's Law Estimates") ///
    compress

* 7. Export Table 2 to RTF

esttab y_pool y_fe y_twfe t_pool t_fe t_twfe ///
    using "$tables/Table_2_Baseline_Results.rtf", ///
    replace rtf ///
    `common' ///
    mtitles("Youth OLS" "Youth FE" "Youth TWFE" ///
            "Overall OLS" "Overall FE" "Overall TWFE") ///
    title("Table 2. Baseline Okun's Law Estimates") ///
    addnotes("Dependent variables: Annual unemployment changes (percentage points)." ///
    "Standard errors are clustered by economy." ///
    "All models use the common estimation sample, 2010-2024." ///
    "Within R-squared is reported for fixed-effects models.")

* 8. Export Table 2 to CSV

esttab y_pool y_fe y_twfe t_pool t_fe t_twfe ///
    using "$tables/Table_2_Baseline_Results.csv", ///
    replace csv ///
    `common' ///
    mtitles("Youth OLS" "Youth FE" "Youth TWFE" ///
            "Overall OLS" "Overall FE" "Overall TWFE")

*==========================================================
* SECTION 2: TABLE 3 - COEFFICIENT COMPARISON
*==========================================================

* 9. Recover equality test p-value

estimates restore gap_twfe

quietly test gdp_growth

local gap_p : display %6.4f r(p)

* 10. Display coefficient comparison

esttab y_twfe t_twfe gap_twfe, ///
    `common' ///
    mtitles("Youth" "Overall" "Difference") ///
    title("Table 3. Comparison of Okun Coefficients")

* 11. Export Table 3 to RTF

esttab y_twfe t_twfe gap_twfe ///
    using "$tables/Table_3_Coefficient_Comparison.rtf", ///
    replace rtf ///
    `common' ///
    mtitles("Youth" "Overall" "Difference") ///
    title("Table 3. Comparison of Okun Coefficients") ///
    addnotes("All models include economy and year fixed effects." ///
    "Standard errors are clustered by economy." ///
    "Difference is estimated using the change in the youth-overall unemployment gap." ///
    "Coefficient equality test: p-value = `gap_p'.")

* 12. Export Table 3 to CSV

esttab y_twfe t_twfe gap_twfe ///
    using "$tables/Table_3_Coefficient_Comparison.csv", ///
    replace csv ///
    `common' ///
    mtitles("Youth" "Overall" "Difference") ///
    addnotes("Coefficient equality test: p-value = `gap_p'.")

*==========================================================
* SECTION 3: TABLE 4 - ROBUSTNESS CHECKS
*==========================================================

* 13. Display robustness results

esttab y_twfe y_nocovid y_trim ///
    t_twfe t_nocovid t_trim, ///
    `common' ///
    mtitles("Youth base" "Youth no COVID" "Youth restricted" ///
            "Overall base" "Overall no COVID" "Overall restricted") ///
    title("Table 4. Robustness of Okun Coefficients") ///
    compress

* 14. Export Table 4 to RTF

esttab y_twfe y_nocovid y_trim ///
    t_twfe t_nocovid t_trim ///
    using "$tables/Table_4_Robustness_Checks.rtf", ///
    replace rtf ///
    `common' ///
    mtitles("Youth base" "Youth no COVID" "Youth restricted" ///
            "Overall base" "Overall no COVID" "Overall restricted") ///
    title("Table 4. Robustness of Okun Coefficients") ///
    addnotes("All models include economy and year fixed effects." ///
    "Standard errors are clustered by economy." ///
    "The no-COVID specifications exclude 2020 and 2021." ///
    "Restricted specifications retain GDP growth between -20% and 20%.")

* 15. Export Table 4 to CSV

esttab y_twfe y_nocovid y_trim ///
    t_twfe t_nocovid t_trim ///
    using "$tables/Table_4_Robustness_Checks.csv", ///
    replace csv ///
    `common' ///
    mtitles("Youth base" "Youth no COVID" "Youth restricted" ///
            "Overall base" "Overall no COVID" "Overall restricted")

*==========================================================
* SECTION 4: FINAL VERIFICATION
*==========================================================

* 16. Verify exported tables and figures

dir "$tables/Table_*"

dir "$figures/Figure_*"

* 17. Confirm completion

display "ALL REGRESSION TABLES EXPORTED SUCCESSFULLY"
display "EMPIRICAL ANALYSIS COMPLETED"
