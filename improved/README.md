# Exposure of US workers to AI: a free re-computation of the United States row

For "The Exposure of Workers to Artificial Intelligence in Low- and Middle-Income Countries" (Demombynes, Langbein and Weber, World
Bank Policy Research Working Paper 11057, 2025). The authors' code needs Stata and survey files open only to World Bank staff. This
folder translates the United States part to R and runs it on the public Current Population Survey (CPS). See [the report](../IMPROVEMENT-REPORT.md).

| File | What it does |
|---|---|
| `code/01_scores.R` | Gives each occupation its score on the 0 to 100 index (translation of `ISCO SOC.do`). Writes `out/scores_*.csv` |
| `code/02_us_mean.R` | Averages the score over US workers and compares with the authors' figures. Writes `out/us_main.csv`, `out/checks.csv` and, with `versions`, `out/us_versions.csv` |
| `test/second_check.py` | Second check by a separate agent: scores and averages computed again, and what each choice gives. Writes nothing; its result is kept in `out/second_check.txt` |
| `test/independent_mean.py` | The main number again, in Python |
| `test/weights_july.R`, `test/groups_july.R` | How the weight and the groups were identified |
| `out/choices.tsv`, `out/checks.txt` | Choices the authors' files do not state, and the checks |

## Inputs (none is kept in this repository)
`inputs/SOURCES.tsv` lists each file with its address and sha256.
- `inputs/package/`: `ISCO_SOC_Crosswalk.xls`, `SOCAIOE.dta` (from `Data/Excel`) and `All.xls` (from `Tables`), from the authors'
  package, https://reproducibility.worldbank.org/catalog/255 . No sign-in.
- `inputs/cps/`: `jul18pub.zip` from https://www2.census.gov/programs-surveys/cps/datasets/2018/basic/ . No sign-in. The `versions`
  switch also needs the other 11 months and `asec2018_pubuse.zip` from the `march` folder beside it.

## Run
R 4.4 with data.table, readxl and haven; `unzip` and `awk` on the path; Python 3 for the tests.

    Rscript code/01_scores.R .
    Rscript code/02_us_mean.R .            # under a minute
    Rscript code/02_us_mean.R . versions   # other months and weights
    python3 -I test/independent_mean.py .
    python3 -I test/second_check.py .      # needs pandas
