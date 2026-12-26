*==========================================================
* PROJECT: Economic Growth and Youth Unemployment:
*          A Descriptive Cross-Country Analysis of Okun's Law
* AUTHOR:  Eugene Awuah
* SOURCE:  World Development Indicators (World Bank)
* PURPOSE: Data import and cleaning
*==========================================================

clear all
set more off

* 1. Define project directory

global root "."

* 2. Define subdirectories

global raw "$root/01_Raw_Data"
global clean "$root/Replication_Output/02_Cleaned_Data"
global dofiles "$root/03_Do_Files"
global tables "$root/Replication_Output/04_Tables"
global figures "$root/Replication_Output/05_Figures"

* Keep archived inputs and original exports unchanged.
capture mkdir "$root/Replication_Output"
capture mkdir "$clean"
capture mkdir "$tables"
capture mkdir "$figures"

* 3. Output directories are created above.

* 4. Import raw WDI dataset

insheet using "$raw/WDI_raw.csv", comma clear

* 5. Examine dataset structure

describe

count

list in 1/6, clean noobs
*==========================================================
* SECTION 2: DATA CLEANING AND PANEL CONSTRUCTION
*==========================================================

* 6. Rename country and indicator identifiers

rename v1 country_name
rename v2 country_code
rename v3 series_name
rename v4 series_code

* 7. Rename annual observations

forvalues y = 2009/2024 {
    local j = `y' - 2004
    rename v`j' y`y'
}

* 8. Remove headings and metadata rows

keep if inlist(series_code, "SL.UEM.1524.ZS", ///
    "NY.GDP.MKTP.KD.ZG", "SL.UEM.TOTL.ZS")

assert _N == 798

isid country_code series_code

* 9. Remove regional and income-group aggregates

local aggregates AFE AFW ARB CSS CEB EAR EAS EAP TEA ///
    EMU ECS ECA TEC EUU FCV HPC HIC IBD IBT IDB IDX ///
    IDA LTE LCN LAC TLA LDC LMY LIC LMC MEA MNA TMN ///
    MIC NAC INX OED OSS PSS PST PRE SST SAS TSA SSF ///
    SSA TSS UMC WLD

foreach code of local aggregates {
    quietly drop if country_code == "`code'"
}

assert _N == 651

* 10. Convert annual values to numeric format

foreach var of varlist y2009-y2024 {
    quietly replace `var' = "" if strtrim(`var') == ".."
    quietly destring `var', replace
}

* 11. Transform annual columns into country-year observations

* Manual transformation avoids the reshape error encountered
* in the previous research project.

expand 16

bysort country_code series_code: gen int year = 2008 + _n

gen double value = .

forvalues y = 2009/2024 {
    quietly replace value = y`y' if year == `y'
}

drop y2009-y2024

isid country_code series_code year

* 12. Construct the three economic variables

bysort country_code year: egen double youth_unemployment = ///
    max(cond(series_code == "SL.UEM.1524.ZS", value, .))

bysort country_code year: egen double gdp_growth = ///
    max(cond(series_code == "NY.GDP.MKTP.KD.ZG", value, .))

bysort country_code year: egen double total_unemployment = ///
    max(cond(series_code == "SL.UEM.TOTL.ZS", value, .))

* 13. Retain one observation per economy and year

keep if series_code == "NY.GDP.MKTP.KD.ZG"

drop series_code series_name value

isid country_code year

assert _N == 3472

* 14. Define panel structure

encode country_code, gen(country_id)

xtset country_id year

*==========================================================
* SECTION 3: VARIABLE CONSTRUCTION AND SAMPLE SELECTION
*==========================================================

* 15. Calculate annual changes in unemployment

gen double d_youth_unemployment = D.youth_unemployment

gen double d_total_unemployment = D.total_unemployment

* 16. Define common estimation sample

gen byte main_estimation_sample = ///
    inrange(year, 2010, 2024) & ///
    !missing(gdp_growth, d_youth_unemployment, ///
    d_total_unemployment)

* 17. Label variables

label variable country_id "Economy identifier"
label variable year "Calendar year"
label variable gdp_growth "Real GDP growth (%)"
label variable youth_unemployment "Youth unemployment rate (%)"
label variable total_unemployment "Total unemployment rate (%)"

label variable d_youth_unemployment ///
    "Annual change in youth unemployment (percentage points)"

label variable d_total_unemployment ///
    "Annual change in total unemployment (percentage points)"

label variable main_estimation_sample ///
    "Common estimation sample, 2010-2024"

* 18. Examine missing values

misstable summarize gdp_growth youth_unemployment ///
    total_unemployment d_youth_unemployment ///
    d_total_unemployment

* 19. Verify estimation sample

count if main_estimation_sample == 1

egen byte country_tag = tag(country_id) ///
    if main_estimation_sample == 1

count if country_tag == 1

drop country_tag

* 20. Examine preliminary descriptive statistics

summarize gdp_growth youth_unemployment ///
    total_unemployment d_youth_unemployment ///
    d_total_unemployment if main_estimation_sample == 1

* 21. Examine Ghana's observations

list country_code year gdp_growth youth_unemployment ///
    d_youth_unemployment if country_code == "GHA", ///
    noobs clean

* 22. Save cleaned panel dataset

order country_id country_code country_name year

sort country_id year

compress

save "$clean/WDI_cleaned_panel.dta", replace

display "DATA CLEANING COMPLETED SUCCESSFULLY"
