# Monthly and cumulative indicator achievement against donor targets, synthetic demo.
# Run from this folder: Rscript build-report.R
# Counting rules:
#   sum    - add people reached across all reports (contacts may repeat)
#   unique - count each anonymous person code once, by sex and age group
#   households - add households reached, by sex of the household head (men = male-headed,
#                women = female-headed)

source("R/generate-synthetic-data.R")
dir.create("data", showWarnings = FALSE); dir.create("outputs", showWarnings = FALSE)
if (!file.exists("data/synthetic-targets.csv")) write.csv(make_targets(), "data/synthetic-targets.csv", row.names = FALSE)
targets <- read.csv("data/synthetic-targets.csv", stringsAsFactors = FALSE)
if (!file.exists("data/synthetic-activity-reports.csv"))
  write.csv(make_activity(targets), "data/synthetic-activity-reports.csv", row.names = FALSE)
act <- read.csv("data/synthetic-activity-reports.csv", stringsAsFactors = FALSE)
groups <- c("men", "women", "boys", "girls")

achieved <- function(d, rule) {
  sapply(groups, function(g) {
    x <- d[d$sex_age == g, ]
    if (rule == "unique") {
      codes <- unlist(strsplit(x$person_codes[nzchar(x$person_codes)], ";"))
      length(unique(codes))
    } else sum(x$reached)
  })
}

build_rows <- function(d, period) {
  do.call(rbind, lapply(seq_len(nrow(targets)), function(i) {
    t <- targets[i, ]
    a <- achieved(d[d$field_prefix == t$field_prefix, ], t$counting_rule)
    tg <- c(t$target_men, t$target_women, t$target_boys, t$target_girls)
    total_a <- sum(a); total_t <- sum(tg)
    data.frame(period = period, indicator_no = t$indicator_no, cluster = t$cluster, indicator = t$indicator,
               counting_rule = t$counting_rule, unit = if (t$counting_rule == "households") "households" else "people",
               men = a[["men"]], women = a[["women"]], boys = a[["boys"]], girls = a[["girls"]], total = total_a,
               target_total = total_t,
               achievement_pct = if (total_t > 0) round(100 * total_a / total_t, 1) else NA)
  }))
}

months <- sort(unique(act$month))
monthly <- do.call(rbind, lapply(months, function(m) build_rows(act[act$month == m, ], m)))
cumulative <- build_rows(act, paste(months[1], "to", months[length(months)]))
write.csv(monthly, "outputs/monthly-indicator-achievement.csv", row.names = FALSE)
write.csv(cumulative, "outputs/cumulative-indicator-achievement.csv", row.names = FALSE)

# Checks a reporting officer would review before submission.
chk <- data.frame(
  check = c("Reports with zero people reached", "Unique-rule reports without person codes",
            "Person codes counted in more than one month (unique rule)", "Indicators above 100% of target"),
  result = c(sum(act$reached == 0),
             sum(act$field_prefix %in% targets$field_prefix[targets$counting_rule == "unique"] & !nzchar(act$person_codes)),
             {u <- act[nzchar(act$person_codes), ]; codes <- do.call(rbind, lapply(seq_len(nrow(u)), function(i)
               data.frame(m = u$month[i], p = u$field_prefix[i], c = strsplit(u$person_codes[i], ";")[[1]])))
              sum(tapply(codes$m, paste(codes$p, codes$c), function(x) length(unique(x)) > 1))},
             sum(cumulative$achievement_pct > 100, na.rm = TRUE)))
write.csv(chk, "outputs/reporting-checks.csv", row.names = FALSE)

# Short narrative lines for each indicator, written in plain language.
narr <- with(cumulative, ifelse(unit == "households",
  sprintf("%s: %d households reached (%s%% of the target of %d); %d female-headed and %d male-headed.",
          indicator, total, achievement_pct, target_total, women, men),
  sprintf("%s: %d people reached (%s%% of the target of %d); %d women, %d men, %d girls and %d boys.",
          indicator, total, achievement_pct, target_total, women, men, girls, boys)))
writeLines(c("# Cumulative progress (synthetic demo)", "", paste("-", narr)), "outputs/indicator-narratives.md")
print(cumulative[, c("indicator_no", "unit", "total", "target_total", "achievement_pct")])
print(chk)
