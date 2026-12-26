# Economic Growth and Youth Unemployment: A Descriptive Cross-Country Analysis of Okun’s Law

**Author:** Eugene Kwesi Awuah  
**Year:** 2026  
**Status:** Independent working paper (not peer-reviewed)  
**Software:** Stata/SE 18.0; `estout`

[Read the working paper (PDF)](07_Manuscript/Eugene_Awuah_Economic_Growth_and_Youth_Unemployment_2026.pdf)

## Overview

This study compares the contemporaneous association between real GDP growth and annual changes in youth and overall unemployment rates. It uses a common unweighted panel of 186 economies over 2010–2024 and estimates pooled OLS, economy fixed effects, and economy and year fixed effects with standard errors clustered by economy. A regression of the change in the youth–overall unemployment gap provides a direct comparison of the two coefficients. Robustness checks exclude 2020–2021 and restrict real GDP growth to [−20%, 20%].

The source data are the World Bank's World Development Indicators (WDI), including modeled unemployment estimates from the International Labour Organization (ILO).

| Sample | Economy-year observations | Economies |
| --- | ---: | ---: |
| Cleaned panel, 2009–2024 | 3,472 | 217 |
| Common estimation sample, 2010–2024 | 2,735 | 186 |
| Excluding 2020–2021 | 2,369 | 186 |
| Growth restricted to [−20%, 20%] | 2,699 | 186 |

## Main findings

- In the preferred two-way fixed-effects models, the estimated coefficients are −0.0844 for youth unemployment and −0.0418 for overall unemployment. A one-percentage-point higher GDP growth rate is associated with 0.0844 and 0.0418 percentage-point lower annual changes in the respective unemployment rates.
- The estimated difference is −0.0426 (equality test: p = 0.0003). This is a comparison of absolute percentage-point responses; it does not establish a larger proportional response among young workers.
- Excluding 2020–2021 gives coefficients of −0.0896 and −0.0426. Restricting GDP growth to [−20%, 20%] gives −0.1627 and −0.0789, respectively. The magnitude is sensitive to the treatment of extreme growth observations.
- The estimates are descriptive associations, not causal or structural parameters. Overall unemployment includes youth; ILO modeled estimates, possible cross-economy dependence, and contemporaneous specifications limit interpretation.

![Real GDP growth and change in youth unemployment](05_Figures/Figure_1_Growth_Youth_Unemployment.png)

*Original Stata figure: common estimation sample, 2010–2024.*

## Repository structure

| Directory | Contents |
| --- | --- |
| [01_Raw_Data](01_Raw_Data/) | Frozen WDI extract and original companion metadata; source instructions. |
| [02_Cleaned_Data](02_Cleaned_Data/) | Archived Stata panel and variable descriptions. |
| [03_Do_Files](03_Do_Files/) | Master script and four original analysis scripts, with portable output paths. |
| [04_Tables](04_Tables/) | Four original Stata tables (RTF and CSV), 11 stored regression models. |
| [05_Figures](05_Figures/) | Two original figures (PNG, PDF, GPH). |
| [06_References](06_References/) | Source links, attribution and data terms. Full bibliography in the paper. |
| [07_Manuscript](07_Manuscript/) | Author's final formatted working-paper PDF, unchanged. |
| [CITATION.cff](CITATION.cff) | Citation information. |

## Replication

### Requirements

Stata 18 is recommended. The `estout` package from SSC (includes `esttab`, `estpost` and `estadd`) is installed by the existing do-files if it is absent. Internet access is required only for that installation. Close generated RTF files before rerunning the exports.

Download or clone the repository and change the working directory in Stata to the repository root, replacing the example path with your actual location.

```stata
cd "C:/path/to/economic-growth-youth-unemployment"
do "03_Do_Files/00_master.do"
```

This runs the original cleaning, descriptive analysis, econometric analysis and table export scripts in order using the frozen WDI extract. Alternatively, start from the archived cleaned panel:

```stata
do "03_Do_Files/00_master.do" clean
```

Both routes create `Replication_Output/` alongside the archived data and results, keeping the original files unchanged. The raw route fully reconstructs the panel; the clean route skips the import and cleaning. See [03_Do_Files](03_Do_Files/README.md) for the script order. The archived regression tables can be read directly without Stata.

### Verification and limitations

The archive was checked against the original WDI extract and the cleaned Stata dataset: economy-year keys, all three source series, annual unemployment changes and the common sample match. The sample-size and robustness-restriction counts match the original table exports. The original tables, stored estimates, figures and manuscript are preserved byte for byte. The portable scripts were checked statically; Stata was not available to execute them in the packaging environment. The original estimates have not been rerun or modified.

## Data attribution and citation

World Bank, World Development Indicators (database update December 16, 2026; accessed December 26, 2026 in the paper). Unemployment indicators: ILO Modelled Estimates (ILOEST). The accompanying original indicator metadata identifies CC BY 4.0 for the three included series. See [06_References/README.md](06_References/README.md) for the source links and terms. The data-source license is distinct from any license for the author's manuscript and scripts; no new blanket repository license has been assigned.

Suggested citation:

Awuah, E. K. (2026). *Economic Growth and Youth Unemployment: A Descriptive Cross-Country Analysis of Okun’s Law* [Independent working paper].
