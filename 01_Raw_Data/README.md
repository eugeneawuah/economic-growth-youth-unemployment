# Raw data

The two CSV files are the author's unchanged World Development Indicators export and companion metadata, with the original filenames used by the Stata cleaning script. The raw file contains observations from 2009 through 2024; 2009 is needed to compute the first annual unemployment change in 2010.

| WDI indicator | Description |
| --- | --- |
| NY.GDP.MKTP.KD.ZG | GDP growth (annual %) |
| SL.UEM.1524.ZS | Youth unemployment (% of labor force ages 15–24), modeled ILO estimate |
| SL.UEM.TOTL.ZS | Total unemployment (% of total labor force), modeled ILO estimate |

The raw table contains regional and aggregate identifiers; the original cleaning script removes these and converts missing `..` entries to Stata missing values. The companion metadata includes data and a series-information block identifying the indicator definitions and licenses. The archive retains the exact extract rather than refreshing it. New WDI downloads may revise historical values and may not reproduce the archived estimates. Source and license links: [06_References](../06_References/README.md).
