# Step 1. Exposure score of each ISCO-08 and each Census occupation.
# Translation of "ISCO SOC.do" (Demombynes, Langbein and Weber, package RR_WLD_2025_276). Quirks of the original are kept.
# Run: Rscript code/01_scores.R <folder>
suppressPackageStartupMessages({library(readxl); library(haven); library(data.table)})
W <- commandArgs(TRUE)[1]; out <- file.path(W, "out")
cw <- as.data.table(read_excel(file.path(W, "inputs/package/ISCO_SOC_Crosswalk.xls"), sheet = "2010 SOC to ISCO-08",
                               col_types = "text", .name_repair = "minimal"))
stopifnot(grepl("SOC Code", names(cw)[1]), grepl("ISCO08 Code", names(cw)[4]))
cw <- cw[, .(SOC_1 = trimws(cw[[1]]), isco = trimws(cw[[4]]))]
cw <- cw[!(is.na(SOC_1) & is.na(isco))]
ai <- as.data.table(zap_labels(zap_formats(read_dta(file.path(W, "inputs/package/SOCAIOE.dta")))))
stopifnot(!anyDuplicated(ai$SOC_1))                                   # merge m:1
d <- merge(cw, ai[, .(SOC_1, CensusCode, CensusTitle, SOCCode, AIOE)], by = "SOC_1")   # keep if _merge==3
d <- d[!(is.na(AIOE) & (is.na(isco) | isco == ""))]
d[, isco := as.integer(isco)]
stopifnot(!anyDuplicated(d[, .(isco, SOC_1)]))                         # isid
setorder(d, isco, SOC_1)
# First step: a missing score takes the group sum divided by the full group size (missing rows counted)
d[, fill := sum(AIOE, na.rm = TRUE) / .N, by = isco]
d[is.na(AIOE), AIOE := fill]; d <- d[AIOE != 0]; d[, fill := NULL]
# Second step: group mean; one SOC row is kept per ISCO code (line 38), the first by SOC code
d[, score := mean(AIOE), by = isco]
allrows <- copy(d)
d <- d[, .SD[1], by = isco]
# Third to sixth step: averages for the 3, 2 and 1 digit groups, appended
grp <- function(k) { g <- d[, .(score = mean(score)), by = .(isco = as.integer(isco %/% k * k))]; g[isco != 0] }
full <- rbind(d[, .(isco, SOC_1, CensusCode, CensusTitle, SOCCode, score)], grp(10L), grp(100L), grp(1000L), fill = TRUE)
full[, tag := .N - 1L, by = isco]
full <- full[!(tag == 1 & (is.na(SOCCode) | SOCCode == ""))]
census <- full[!is.na(CensusCode) & CensusCode != "", .(score = mean(score), title = CensusTitle[1]), by = CensusCode]
# Not in the original: every Census code gets the mean over all its rows (used only for the diagnostic of step 3)
census_all <- allrows[!is.na(CensusCode) & CensusCode != "", .(score = mean(score)), by = CensusCode]
lo <- min(full$score, census$score); hi <- max(full$score, census$score)
nrm <- function(x) 100 * (x - lo) / (hi - lo)
full[, index := nrm(score)]; census[, index := nrm(score)]; census_all[, index := nrm(score)]
fwrite(full[order(isco)], file.path(out, "scores_isco.csv")); fwrite(census[order(CensusCode)], file.path(out, "scores_census.csv"))
fwrite(census_all[order(CensusCode)], file.path(out, "scores_census_all.csv"))
cat("ISCO codes", nrow(full), " Census codes", nrow(census), " Census codes with every row kept", nrow(census_all), "\nlowest", lo, " highest", hi, "\n")
print(full[order(index)][c(1:3, (.N-2):.N), .(isco, CensusTitle, score, index)])
print(full[isco %in% c(7121, 7231, 3351, 4313), .(isco, CensusTitle, index)])
print(census[order(index)][c(1:2, (.N-2):.N)])
