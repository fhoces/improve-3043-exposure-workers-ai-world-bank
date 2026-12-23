# Step 2. Average AI exposure of workers in the United States, from the public Current Population Survey (CPS), July 2018.
# Translation of "ISCO.do" lines 92 to 104 and of the United States part of "Analysis_AIOE_last.do" (lines 26 to 48, 258 to 354).
# The authors read USA_2018_I2D2_CPS.dta, a World Bank copy of the CPS that is not public. out/choices.tsv says how the month,
# the weight and the groups were identified.
# Run after 01_scores.R:  Rscript code/02_us_mean.R <folder>            main result and checks
#                         Rscript code/02_us_mean.R <folder> versions   also other months, weights and the March supplement
suppressPackageStartupMessages({library(data.table); library(readxl)})
arg <- commandArgs(TRUE); W <- arg[1]; versions <- length(arg) > 1 && arg[2] == "versions"
out <- file.path(W, "out"); cps <- file.path(W, "inputs/cps"); pkg <- file.path(W, "inputs/package")
rd <- function(f) fread(file.path(out, f), colClasses = c(CensusCode = "character"))[, .(occ = CensusCode, index)]
sc <- rd("scores_census.csv"); sca <- rd("scores_census_all.csv")
fixed <- function(zip, pos) {                       # columns by position (first column, width)
  f <- paste(sprintf("substr($0,%d,%d)", sapply(pos, `[`, 1), sapply(pos, `[`, 2)), collapse = "\",\"")
  d <- fread(cmd = sprintf("unzip -p '%s' | LC_ALL=C awk '{print %s}'", file.path(cps, zip), f), header = FALSE,
             colClasses = "character", strip.white = TRUE)
  setnames(d, names(pos)); d[, (names(d)) := lapply(.SD, as.numeric)]; d }
four <- function(v) fifelse(is.na(v) | v <= 0, "", sprintf("%04d", as.integer(v)))      # ISCO.do line 96: four digits
stats <- function(d) {
  a <- d[age > 14 & age < 65]; m <- function(i) a[i, sum(index * w) / sum(w)]
  data.table(sample_size = nrow(d), average = m(a$age > 0), women = m(a$sex == 2), men = m(a$sex == 1), urban = m(!a$rural),
    rural = m(a$rural), age_15_24 = m(a$age <= 24), age_25_34 = m(a$age %in% 25:34), age_35_64 = m(a$age >= 35),
    edu_none = m(a$hga == 31), edu_primary = m(a$hga %in% 32:33), edu_secondary = m(a$hga %in% 34:39), edu_post = m(a$hga >= 40)) }
employed <- function(d, s = sc) merge(d[mlr %in% 1:2][, occ := four(occ)], s, by = "occ")     # keep if _merge==3
# Positions: January_2017_Record_Layout.txt (Census Bureau; the layout of the 2018 files)
basic <- function(mo) { b <- fixed(paste0(mo, "18pub.zip"), list(month = c(16,2), year = c(18,4), hhw = c(47,10), size = c(107,1),
    age = c(122,2), sex = c(129,2), hga = c(137,2), mlr = c(180,2), final = c(613,10), comp = c(846,10), occ = c(860,4)))
  stopifnot(all(b$year == 2018), uniqueN(b$month) == 1)
  b[, `:=`(w = hhw / 1e4, final = final / 1e4, comp = comp / 1e4, rural = size == 0)]; b }     # rural: GTCBSASZ = 0
jul <- basic("jul"); stopifnot(jul$month[1] == 7)
us <- stats(employed(jul)); fwrite(us, file.path(out, "us_main.csv"))

# Checks against the authors' own result workbook (Tables/All.xls of the package)
x <- function(s) { d <- as.data.table(read_excel(file.path(pkg, "All.xls"), s)); d[apply(d, 1, function(r) any(r == "United States"))] }
g <- function(s, col, v) { d <- x(s); d[d[[col]] == v, AIOE_adjusted_norm] }
goal <- c(x("Sample information")[["Sample Size"]], x("All")$AIOE_adjusted_norm, g("Gender", "male", "Female"), g("Gender", "male", "Male"),
  g("Location", "urban", "Urban"), g("Location", "urban", "Rural"), g("Age", "age_5", "15-24"), g("Age", "age_5", "25-34"), g("Age", "age_5", "35-64"),
  g("Education", "educat4", "None"), g("Education", "educat4", "Primary"), g("Education", "educat4", "Secondary"), g("Education", "educat4", "Post-secondary"))
ck <- data.table(item = names(us), authors = goal, ours = unlist(us)); ck[, gap := ours - authors]
f <- fread(file.path(out, "scores_isco.csv")); typed <- data.table(isco = c(7121, 7231, 3351, 4313), v = c(10.36209, 33.1738, 57.96186, 94.7156))
ck <- rbind(ck, data.table(item = paste("score of ISCO", typed$isco), authors = typed$v, ours = f$index[match(typed$isco, f$isco)])[, gap := ours - authors])
fwrite(ck, file.path(out, "checks.csv")); options(digits = 8); print(ck)
cat("largest gap in an average:", max(abs(ck$gap[-1])), "\n")
e <- jul[mlr %in% 1:2]; cat("employed in the file:", nrow(e), " with a score under the authors' rule:", us$sample_size,
  " weighted share, ages 15 to 64:", employed(jul)[age %in% 15:64, sum(w)] / e[age %in% 15:64, sum(w)], "\n")

if (versions) {
  r <- list(cbind(version = "MAIN: July 2018, household weight", us))
  add <- function(l, d) r[[length(r) + 1]] <<- cbind(version = l, stats(d))
  add("July 2018, final person weight", employed(copy(jul)[, w := final])); add("July 2018, composited person weight", employed(copy(jul)[, w := comp]))
  add("July 2018, household weight, every Census code scored (not the authors' rule)", employed(jul, sca))
  add("July 2018, composited person weight, every Census code scored (not the authors' rule)", employed(copy(jul)[, w := comp], sca))
  for (mo in c("jan","feb","mar","apr","may","jun","aug","sep","oct","nov","dec")) add(paste(mo, "2018, household weight"), employed(basic(mo)))
  # March supplement (ASEC), the default of the plan. Positions: 08ASEC2018_Data_Dict_Full.txt; household record = type 1, person = type 3
  a <- fixed("asec2018_pubuse.zip", list(rec = c(1,1), seq = c(2,5), metro = c(53,1), age = c(19,2), sex = c(24,1), hga = c(25,2), w = c(155,8), occ = c(172,4), mlr = c(218,1)))
  h <- a[rec == 1, .(seq, rural = metro != 1)]; a <- merge(a[rec == 3], h, by = "seq")
  stopifnot(nrow(a) == 180084); add("March supplement (ASEC) 2018, supplement weight: the plan's default", employed(a[, w := w / 100]))
  r <- rbindlist(r); fwrite(r, file.path(out, "us_versions.csv")); print(r[, 1:7]) }
