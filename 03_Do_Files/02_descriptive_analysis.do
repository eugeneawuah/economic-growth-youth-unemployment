*==========================================================
* PROJECT: Economic Growth and Youth Unemployment:
*          A Descriptive Cross-Country Analysis of Okun's Law
* AUTHOR:  Eugene Awuah
* DO-FILE: 02_descriptive_analysis.do
* PURPOSE: Descriptive statistics and graphical analysis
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

* 2. Load cleaned panel dataset

use "$clean/WDI_cleaned_panel.dta", clear

* 3. Verify panel structure and estimation sample

isid country_id year

xtset country_id year

count if main_estimation_sample == 1

assert r(N) == 2735

* 4. Define variables for descriptive analysis

global descvars gdp_growth youth_unemployment ///
    total_unemployment d_youth_unemployment ///
    d_total_unemployment

*==========================================================
* SECTION 1: DESCRIPTIVE STATISTICS
*==========================================================

* 5. Examine descriptive statistics

tabstat $descvars if main_estimation_sample == 1, ///
    statistics(n mean sd min max) ///
    columns(statistics) format(%12.3f)

* 6. Check availability of esttab

capture which esttab

if _rc {
    ssc install estout
}

* 7. Store descriptive statistics

estpost summarize $descvars ///
    if main_estimation_sample == 1

* 8. Export Table 1 to Word-compatible RTF

esttab using "$tables/Table_1_Descriptive_Statistics.rtf", ///
    replace rtf ///
    cells("count(fmt(0)) mean(fmt(3)) sd(fmt(3)) min(fmt(3)) max(fmt(3))") ///
    collabels("Observations" "Mean" "Std. dev." "Minimum" "Maximum") ///
    label nonumber nomtitle noobs ///
    title("Table 1. Descriptive Statistics") ///
    addnotes("Sample: 186 economies, 2010-2024." ///
    "Statistics are based on the common estimation sample." ///
    "Annual unemployment changes are measured in percentage points.")

* 9. Export Table 1 to CSV

esttab using "$tables/Table_1_Descriptive_Statistics.csv", ///
    replace csv ///
    cells("count(fmt(0)) mean(fmt(3)) sd(fmt(3)) min(fmt(3)) max(fmt(3))") ///
    label nonumber nomtitle noobs

* 10. Examine pairwise correlations

pwcorr $descvars if main_estimation_sample == 1, obs

*==========================================================
* SECTION 2: GRAPHICAL ANALYSIS
*==========================================================

set scheme s2color

* 11. Figure 1: Growth and youth unemployment changes

twoway ///
    (scatter d_youth_unemployment gdp_growth ///
        if main_estimation_sample == 1, ///
        mcolor(navy%25) msize(vsmall)) ///
    (lfit d_youth_unemployment gdp_growth ///
        if main_estimation_sample == 1, ///
        lcolor(maroon) lwidth(medthick)), ///
    yline(0, lcolor(gs10) lpattern(dash)) ///
    xline(0, lcolor(gs10) lpattern(dash)) ///
    xtitle("Real GDP growth (%)") ///
    ytitle("Change in youth unemployment (pp)") ///
    title("Economic Growth and Youth Unemployment", ///
        size(medium)) ///
    subtitle("186 economies, 2010-2024", size(medsmall)) ///
    legend(order(1 "Country-year observations" ///
                 2 "Linear fitted relationship") ///
        rows(1) position(6) size(small)) ///
    graphregion(color(white)) ///
    plotregion(color(white)) ///
    name(Figure1, replace)

* 12. Export Figure 1

graph export "$figures/Figure_1_Growth_Youth_Unemployment.png", ///
    width(3000) replace

graph export "$figures/Figure_1_Growth_Youth_Unemployment.pdf", ///
    replace

graph save "$figures/Figure_1_Growth_Youth_Unemployment.gph", ///
    replace

* 13. Figure 2: Average unemployment trends

preserve

keep if main_estimation_sample == 1

collapse (mean) youth_unemployment total_unemployment, ///
    by(year)

twoway ///
    (line youth_unemployment year, ///
        sort lcolor(navy) lwidth(medthick)) ///
    (line total_unemployment year, ///
        sort lcolor(maroon) lwidth(medthick) lpattern(dash)), ///
    xlabel(2010(2)2024, labsize(small)) ///
    xtitle("Year") ///
    ytitle("Mean unemployment rate (%)") ///
    title("Youth and Overall Unemployment", size(medium)) ///
    subtitle("Average rates across sampled economies") ///
    legend(order(1 "Youth unemployment" ///
                 2 "Overall unemployment") ///
        rows(1) position(6) size(small)) ///
    note("Unweighted annual means; sample composition may vary by year.", ///
        size(vsmall)) ///
    graphregion(color(white)) ///
    plotregion(color(white)) ///
    name(Figure2, replace)

* 14. Export Figure 2

graph export "$figures/Figure_2_Unemployment_Trends.png", ///
    width(3000) replace

graph export "$figures/Figure_2_Unemployment_Trends.pdf", ///
    replace

graph save "$figures/Figure_2_Unemployment_Trends.gph", ///
    replace

restore

* 15. Verify exported files

dir "$tables/Table_1*"

dir "$figures/Figure_*"

display "DESCRIPTIVE ANALYSIS COMPLETED SUCCESSFULLY"
