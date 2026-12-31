# Improvement report: exposure of US workers to AI

| | |
|---|---|
| Study | The Exposure of Workers to Artificial Intelligence in Low- and Middle-Income Countries |
| Authors | Gabriel Demombynes, Jörg Langbein and Michael Weber, 2025 |
| Version used | World Bank Policy Research Working Paper 11057, update of March 2025, https://doi.org/10.1596/1813-9450-11057 |
| Census score before | 3 of 6: the survey microdata are restricted to World Bank staff, and the code needs Stata |
| Census score after | 5 of 6 since 31 December 2026: the exposure scores come finished from another study and enter as an input, which counts as processed data; level 6 needs raw data. Before that date: 6 of 6: the main output comes out from public raw data. Marks "our translation", "public survey files in place of the World Bank's copy", "month and weight found with the authors' figures", "United States only" |
| Date | 23 December 2026 |
| Done by | Claude Opus 5.6 (plan, translation, checks, report; second check by a separate agent on the same model), under the census project's improvement protocol |
| Cost | 3.56 dollars at API list prices: 2.12 for the searches, the code and its checks and 1.44 for the second check and this repository |

## 1. Summary
The authors published their code, but it runs only in Stata and on survey files that outsiders cannot get. This improvement translates
the United States part to R and runs it on the public Current Population Survey (CPS) of July 2018. The average exposure of US workers
comes out at 62.7502, against 62.7501 in the authors' own result file (63 in their Table 3). The survey month and the weight are not stated
by the authors. They were found by comparing versions with the authors' figures, so the closeness is partly a result of that search. The
other months, weights and ways to keep occupations give 61.2 to 63.8 (sections 5 and 6).

## 2. What the authors published
A verified package in the World Bank's Reproducible Research Repository (https://doi.org/10.60572/7qr1-am34): the Stata code, the two
public inputs on occupations, the figures and a workbook of results. The surveys are not in it.

Searched on 23 December 2026:
- GitHub: https://github.com/Michael-Weber-1/Exposure-of-Workers-to-AI--RR_WLD_2025_276, a partial copy of the same package (July and
  August 2026). 86 files are identical, one program is empty, and it holds no data and no results. It adds nothing to the package.
- The World Bank catalogue entry: unchanged since 22 December 2026.
- DataCite (Harvard Dataverse, openICPSR, Zenodo, Dryad) and Zenodo: nothing for this study.
- Crossref: refused the request (too many requests), so a journal version was not looked for. OSF refuses scripts and was not asked.

## 3. What was improved
- **The occupation scores** (`code/01_scores.R`). A translation of the authors' program that carries the AI exposure scores of Felten, Raj
  and Seamans (2021) from US occupations to the international classification, and back to the US Census codes.
- **The United States average** (`code/02_us_mean.R`). It reads the public CPS file, gives each employed person the score of the
  occupation, and takes the weighted average for ages 15 to 64, in total and by sex, place, age and education.
- **Which survey file and weight.** The paper says only "2018", and the file name says CPS. The authors' numbers identify the file as
  July 2018 and the weight as the household weight. The month is stated nowhere. On the weight, the paper says only that "individual
  weights" are used (section 2.3), which does not suggest the household weight.

## 4. How it was checked
By the agent that wrote the code:
- Sample size: 40,426, the same as the authors'.
- The average and its eleven breakdowns: all twelve within 0.0004 of the authors' result file.
- Four occupation scores typed in the authors' figure code: equal to the printed digits.
- The lowest and highest occupations are the two the paper names.
- The main number computed a second time in Python: the same.

By a second agent, which computed the scores and the averages again from the raw files, without the output of the first programs
(`test/second_check.py`, result in `out/second_check.txt`):
- All 285 occupation scores are equal, and so are the sample size and the averages.
- No figure of the authors enters the calculation. Their result file is read after the average is written, for the comparison only. With
  that file removed, the average is the same.
- The small gaps have a cause. The public file gives the weight with four decimals. With the decimals cut off, all twelve averages are
  within 0.000003 of the authors' file, and the main one is 62.750122 in both. So the authors' survey file is the July 2018 file with the
  household weight cut to a whole number. The main result above keeps the weight as published.

**What was chosen after seeing the authors' figures.**
- The survey month. The plan said to compare sample sizes and never the average. Its limit was 1 percent, and five months pass it (March,
  June, July, August and December). July was taken because its count is exactly the authors' 40,426.
- The weight, by comparing eight versions with the authors' averages.
- The rural group and two of the education groups, in the same way. They do not enter the main number.

Before that search, the plan's first choice (the March supplement of 2018 with its own weight) gave 63.18. The figures for women, men,
the three age groups, no education and post-secondary education involved no choice of their own. They match too.

## 5. What it does not do
- It covers the United States only. The other 24 countries, the averages by income group and the regressions need surveys that are not
  public to outsiders. The 12 and 15 percent of the abstract are not computed.
- It does not say whether the index is a good measure of exposure.
- It keeps a rule of the authors' code that leaves out many workers. The code keeps one US occupation for each international code, so 285
  Census occupations have a score instead of 534. Of 58,809 employed people in the file, 18,383 (31 percent) are left out: 17,210 (29
  percent) by this rule, and 1,173 (2 percent) because their occupation code has no score at all. Retail salespersons and truck drivers
  are among those left out. With every scored occupation kept, the average is 62.33 when each takes the score of its international group,
  as in the authors' program, and 61.39 when each takes its own US score. The rule affects the United States only: the other surveys use
  the international codes.

## 6. Choices the paper does not state
Details in `out/choices.tsv`. The authors' average is 62.7501. Every version is in `out/us_versions.csv` or `out/second_check.txt`.

| Choice | Taken | Average | What the others give |
|---|---|---|---|
| Survey file | July 2018 (40,426 people) | 62.75 | January 63.80, February 63.71, March 63.53, April 63.58, May 63.35, June 62.76, August 62.85, September 63.04, October 63.22, November 63.19, December 63.56 (40,394 to 41,252 people); March supplement 63.18 (57,962 people) |
| Weight | household | 62.75 | final person 62.48, composited person 62.53, family 62.53, longitudinal 62.61, outgoing rotation 63.34, veterans 62.56, none 62.81 |
| People | employed | 62.75 | everyone with a job code 62.40 (42,377 people) |
| Ends of the 0 to 100 scale | lowest and highest occupation | 62.75 | the ends printed in the paper 65.57 |

These choices change a group only, not the average:

| Group | Taken | Ours | Authors | What the others give |
|---|---|---|---|---|
| Rural | no metropolitan size class | 56.69 | 56.69 | outside a metropolitan area 56.38 |
| Primary education | grades 1 to 6 | 28.48 | 28.48 | up to grade 4 30.47, up to grade 8 30.44 |
| Secondary education | grades 7 to 12 | 46.83 | 46.83 | from grade 5 46.18, from grade 9 47.31 |

- Ends of the scale: the authors take them from all 25 countries together. Here they come from the list of occupations. The paper prints
  -2.67 and 1.58 as the ends, but the scale in the results runs from -2.12 to 1.45.

## 7. How to get the data
- CPS, July 2018: public, US Census Bureau, https://www2.census.gov/programs-surveys/cps/datasets/2018/basic/ , no sign-in. Obtained.
- Occupation scores and crosswalk: in the authors' package, https://reproducibility.worldbank.org/catalog/255 , no sign-in. Obtained.
- The World Bank's harmonized surveys (GLD and I2D2): World Bank staff and consultants only. Not obtained, not needed for this result.

The repository holds no data.

## 8. How to run it
R 4.4 with data.table, readxl and haven, and `unzip` and `awk` on the path. Python 3 for the two tests (pandas for the second). From the
folder `improved/`, with the inputs of section 7 in `inputs/package/` and `inputs/cps/`:

    Rscript code/01_scores.R .
    Rscript code/02_us_mean.R .                 # the main number and the checks, under a minute
    Rscript code/02_us_mean.R . versions        # other months and weights; needs all the CPS files
    python3 -I test/independent_mean.py .
    python3 -I test/second_check.py .

## 9. Files
All in `improved/`. The authors' package is at the address in section 2.
- `code/`: the two programs.
- `test/`: the second check, the short second computation, and the two scripts that found the weight and the groups.
- `out/`: occupation scores, results, checks and choices.
- `inputs/SOURCES.tsv`: the address and sha256 of each input. The inputs are not in the repository.

## Note of 31 December 2026: the level of the study

Some levels of the census changed on this date, after a second assessment of its studies. Nothing in the code or the results of this repository changed. The level with this improvement went from 6 to 5: the exposure scores come finished from another study and enter only as an input, which counts as processed data, and level 6 needs raw data. The code still runs on the raw public survey file. The exposure score of each occupation comes finished from an earlier study (Felten, Raj and Seamans, 2021).

31 December 2026: as published 3 of 6, unchanged; with this improvement 6 to 5 of 6.
