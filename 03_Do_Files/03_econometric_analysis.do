*==========================================================
* PROJECT: Economic Growth and Youth Unemployment:
*          A Descriptive Cross-Country Analysis of Okun's Law
* AUTHOR:  Eugene Awuah
* DO-FILE: 03_econometric_analysis.do
* PURPOSE: Panel regression analysis and robustness checks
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

capture mkdir "$models"

* 2. Load cleaned dataset

use "$clean/WDI_cleaned_panel.dta", clear

* 3. Verify panel structure and common estimation sample

isid country_id year

xtset country_id year

count if main_estimation_sample == 1

assert r(N) == 2735

*==========================================================
* SECTION 1: BASELINE YOUTH UNEMPLOYMENT MODELS
*==========================================================

* 4. Pooled OLS

reg d_youth_unemployment gdp_growth ///
    if main_estimation_sample == 1, ///
    vce(cluster country_id)

estimates store y_pool

* 5. Country fixed effects

xtreg d_youth_unemployment gdp_growth ///
    if main_estimation_sample == 1, ///
    fe vce(cluster country_id)

estimates store y_fe

* 6. Country and year fixed effects (preferred model)

xtreg d_youth_unemployment gdp_growth i.year ///
    if main_estimation_sample == 1, ///
    fe vce(cluster country_id)

estimates store y_twfe

*==========================================================
* SECTION 2: OVERALL UNEMPLOYMENT MODELS
*==========================================================

* 7. Pooled OLS

reg d_total_unemployment gdp_growth ///
    if main_estimation_sample == 1, ///
    vce(cluster country_id)

estimates store t_pool

* 8. Country fixed effects

xtreg d_total_unemployment gdp_growth ///
    if main_estimation_sample == 1, ///
    fe vce(cluster country_id)

estimates store t_fe

* 9. Country and year fixed effects

xtreg d_total_unemployment gdp_growth i.year ///
    if main_estimation_sample == 1, ///
    fe vce(cluster country_id)

estimates store t_twfe

*==========================================================
* SECTION 3: COMPARISON OF OKUN COEFFICIENTS
*==========================================================

* 10. Calculate difference in unemployment changes

gen double d_unemployment_gap = ///
    d_youth_unemployment - d_total_unemployment

label variable d_unemployment_gap ///
    "Change in youth-overall unemployment gap (pp)"

* 11. Test whether the coefficients differ

xtreg d_unemployment_gap gdp_growth i.year ///
    if main_estimation_sample == 1, ///
    fe vce(cluster country_id)

estimates store gap_twfe

* 12. Test equality of youth and overall Okun coefficients

test gdp_growth

*==========================================================
* SECTION 4: ROBUSTNESS CHECKS
*==========================================================

* 13. Exclude COVID-19 crisis years: youth unemployment

xtreg d_youth_unemployment gdp_growth i.year ///
    if main_estimation_sample == 1 & ///
    !inlist(year, 2020, 2021), ///
    fe vce(cluster country_id)

estimates store y_nocovid

* 14. Exclude COVID-19 crisis years: overall unemployment

xtreg d_total_unemployment gdp_growth i.year ///
    if main_estimation_sample == 1 & ///
    !inlist(year, 2020, 2021), ///
    fe vce(cluster country_id)

estimates store t_nocovid

* 15. Examine extreme GDP growth observations

count if main_estimation_sample == 1 & ///
    abs(gdp_growth) > 20

list country_code year gdp_growth ///
    if main_estimation_sample == 1 & ///
    abs(gdp_growth) > 20, noobs clean

* 16. Restrict GDP growth to -20% through 20%: youth

xtreg d_youth_unemployment gdp_growth i.year ///
    if main_estimation_sample == 1 & ///
    inrange(gdp_growth, -20, 20), ///
    fe vce(cluster country_id)

estimates store y_trim

* 17. Restrict GDP growth to -20% through 20%: overall

xtreg d_total_unemployment gdp_growth i.year ///
    if main_estimation_sample == 1 & ///
    inrange(gdp_growth, -20, 20), ///
    fe vce(cluster country_id)

estimates store t_trim

*==========================================================
* SECTION 5: RESULTS COMPARISON AND STORAGE
*==========================================================

* 18. Compare baseline youth unemployment models

estimates table y_pool y_fe y_twfe, ///
    keep(gdp_growth) ///
    b(%9.4f) se(%9.4f) ///
    stats(N N_clust r2_w)

* 19. Compare overall unemployment models

estimates table t_pool t_fe t_twfe, ///
    keep(gdp_growth) ///
    b(%9.4f) se(%9.4f) ///
    stats(N N_clust r2_w)

* 20. Compare preferred Okun coefficients

estimates table y_twfe t_twfe gap_twfe, ///
    keep(gdp_growth) ///
    b(%9.4f) se(%9.4f) ///
    stats(N N_clust r2_w)

* 21. Compare youth unemployment robustness results

estimates table y_twfe y_nocovid y_trim, ///
    keep(gdp_growth) ///
    b(%9.4f) se(%9.4f) ///
    stats(N N_clust r2_w)

* 22. Compare overall unemployment robustness results

estimates table t_twfe t_nocovid t_trim, ///
    keep(gdp_growth) ///
    b(%9.4f) se(%9.4f) ///
    stats(N N_clust r2_w)

* 23. Save all estimated regression models

foreach model in y_pool y_fe y_twfe ///
    t_pool t_fe t_twfe gap_twfe ///
    y_nocovid t_nocovid y_trim t_trim {

    quietly estimates restore `model'

    estimates save "$models/`model'.ster", replace
}

* 24. Verify saved models

dir "$models/*.ster"

estimates restore y_twfe

display "ECONOMETRIC ANALYSIS COMPLETED SUCCESSFULLY"
