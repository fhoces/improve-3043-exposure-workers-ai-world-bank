# Improvement of "The Exposure of Workers to Artificial Intelligence in Low- and Middle-Income Countries" (Demombynes, Langbein and Weber)

World Bank Policy Research Working Paper 11057, 2025 (update of March 2025).

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

**Level since 31 December 2026.** The study as published: 3 of 6. With this improvement: 5 of 6. The level with this improvement went from 6 to 5: the exposure scores come finished from another study and enter only as an input, which counts as processed data, and level 6 needs raw data. See the note of that date at the end of the report.

This repository holds one improvement made by the census of quantitative analyses of AI and the US economy. It is the United States part of
the authors' Stata code translated to R and run on the public Current Population Survey (CPS), in place of a World Bank copy that outsiders
cannot get. Everything is in `improved/`. It holds none of the authors' materials and no input data.

## Where to get the original materials

- **The paper**: https://doi.org/10.1596/1813-9450-11057
- **The authors' package** (Stata code, occupation inputs, result workbook): https://reproducibility.worldbank.org/catalog/255 , no sign-in.
  Three of its files are needed here: `ISCO_SOC_Crosswalk.xls` and `SOCAIOE.dta` from `Data/Excel`, and `All.xls` from `Tables`. The last is
  used for the comparison only.
- **CPS, July 2018** (US Census Bureau, public): https://www2.census.gov/programs-surveys/cps/datasets/2018/basic/jul18pub.zip
- **CPS, other months and March supplement of 2018** (public, only for the other versions): addresses in `improved/inputs/SOURCES.tsv`.
- **The harmonized surveys the authors read** (Global Labor Database, I2D2): World Bank staff and consultants only. Not needed here.

## Running

R 4.4 with data.table, readxl and haven, and Python 3 with pandas for the second check. From `improved/`, with the authors' three files in
`inputs/package/` and the CPS file in `inputs/cps/`:

    Rscript code/01_scores.R .
    Rscript code/02_us_mean.R .                 # the main number and the checks, under a minute
    Rscript code/02_us_mean.R . versions        # other months and weights; needs all the CPS files
    python3 -I test/independent_mean.py .
    python3 -I test/second_check.py .
