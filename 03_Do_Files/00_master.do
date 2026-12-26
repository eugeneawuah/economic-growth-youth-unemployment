* Economic Growth and Youth Unemployment: replication entry point
* First cd to the repository root. Run the script from there.
* Default: rebuild the panel from the original WDI extract.
* Optional: use the archived cleaned panel: do "03_Do_Files/00_master.do" clean
version 18.0
set more off
args input_mode
if !inlist("`input_mode'", "", "raw", "clean") {
    display as error "Input mode must be raw or clean."
    exit 198
}
capture confirm file "03_Do_Files/01_data_cleaning.do"
if _rc {
    display as error "Change the working directory to the repository root first."
    exit 601
}
if "`input_mode'" == "clean" {
    capture mkdir "Replication_Output"
    capture mkdir "Replication_Output/02_Cleaned_Data"
    copy "02_Cleaned_Data/WDI_cleaned_panel.dta" ///
        "Replication_Output/02_Cleaned_Data/WDI_cleaned_panel.dta", replace
}
else {
    do "03_Do_Files/01_data_cleaning.do"
}
do "03_Do_Files/02_descriptive_analysis.do"
do "03_Do_Files/03_econometric_analysis.do"
do "03_Do_Files/04_results_export.do"
display "Replication complete. Compare Replication_Output/ with the archived outputs."
