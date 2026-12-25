# Fictional indicator targets and activity records for the donor reporting demo.
# Indicator wording, codes, targets and counts are invented.

make_targets <- function() {
  data.frame(
    indicator_no = 1:6,
    cluster = c("Child protection", "Child protection", "General protection", "GBV prevention and response",
                "GBV prevention and response", "Shelter and NFI"),
    indicator = c("Children receiving case management", "Caregivers reached with parenting sessions",
                  "People receiving protection information", "Survivors receiving psychosocial support",
                  "Community members reached with prevention sessions", "Households receiving shelter repair kits"),
    field_prefix = c("cp_cm", "cp_par", "gp_info", "gbv_pss", "gbv_prev", "snfi_kits"),
    counting_rule = c("unique", "unique", "sum", "unique", "sum", "households"),
    target_men = c(0, 120, 900, 15, 600, 180), target_women = c(0, 380, 1300, 160, 900, 270),
    target_boys = c(220, 0, 500, 5, 300, 0), target_girls = c(240, 0, 500, 40, 300, 0),
    stringsAsFactors = FALSE)
}

# One row per activity report: a monitor reports people reached by sex and age
# for one indicator (for the shelter indicator, households by sex of the head). For "unique" indicators each person has an anonymous code,
# and the same code can appear in more than one month.
make_activity <- function(targets, months = c("2026-01", "2026-02", "2026-03"), seed = 51) {
  set.seed(seed)
  rows <- list()
  pool <- sprintf("P%05d", 1:4000)
  for (m in months) for (i in seq_len(nrow(targets))) {
    t <- targets[i, ]
    reports <- sample(8:14, 1)
    for (r in seq_len(reports)) {
      grp <- sample(c("men", "women", "boys", "girls"), 1,
                    prob = pmax(c(t$target_men, t$target_women, t$target_boys, t$target_girls), 0.001))
      n <- if (t$counting_rule == "unique") sample(3:9, 1) else if (t$counting_rule == "households") sample(4:12, 1) else sample(10:60, 1)
      ids <- if (t$counting_rule == "unique") paste(sample(pool[1:900 + 450 * (i %% 4)], n), collapse = ";") else ""
      rows[[length(rows) + 1]] <- data.frame(
        month = m, location = sample(paste("Location", LETTERS[1:4]), 1), field_prefix = t$field_prefix,
        sex_age = grp, reached = n,
        person_codes = ids, stringsAsFactors = FALSE)
    }
  }
  do.call(rbind, rows)
}
