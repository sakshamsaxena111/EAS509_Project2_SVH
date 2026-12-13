
# Read saved forecasts and frozen radii

stopifnot(
  system("git diff --quiet freeze -- stage2") == 0
)

mb <- read.csv(
  "stage3/outputs/final_forecasts_model_based.csv"
)

radii <- read.csv(
  "stage2/outputs/calibration/radii.csv"
)

stopifnot(
  nrow(mb) == 168,
  nrow(radii) == 28,
  all(radii$n == 31),
  all(radii$k == 29),
  !anyDuplicated(radii[c("model", "horizon")]),
  all(radii$radius >= 0)
)

# Construct empirical intervals using frozen radii

emp <- merge(
  mb,
  radii[, c("model", "horizon", "radius")],
  by = c("model", "horizon"),
  sort = FALSE
)

emp$interval_method <- "empirical"
emp$lower <- emp$point - emp$radius
emp$upper <- emp$point + emp$radius

emp <- emp[
  order(emp$origin, emp$model, emp$horizon), ]

stopifnot(
  nrow(emp) == 168,
  all(emp$lower <= emp$upper),
  all(abs((emp$upper - emp$lower) -
    2 * emp$radius) < 1e-7)
)

# Save empirical forecasts

write.csv(
  emp,
  "stage3/outputs/final_forecasts_empirical.csv",
  row.names = FALSE
)

# Combine both interval methods

all_intervals <- rbind(
  mb,
  emp[, names(mb)]
)

all_intervals$covered <-
  all_intervals$actual >= all_intervals$lower &
  all_intervals$actual <= all_intervals$upper

all_intervals$width <-
  all_intervals$upper - all_intervals$lower

# Calculate 90% Winkler score

all_intervals$winkler <-
  all_intervals$width +
  20 * pmax(
    all_intervals$lower - all_intervals$actual,
    all_intervals$actual - all_intervals$upper,
    0
  )

# Summarize interval performance

interval_summary <- function(z) {

  data.frame(
    model = z$model[1],
    interval_method = z$interval_method[1],
    n = nrow(z),
    covered = sum(z$covered),
    coverage_pct = 100 * mean(z$covered),
    mean_width = mean(z$width),
    mean_winkler = mean(z$winkler)
  )
}

summary_table <- do.call(
  rbind,
  lapply(
    split(
      all_intervals,
      list(
        all_intervals$model,
        all_intervals$interval_method
      )
    ),
    interval_summary
  )
)

rownames(summary_table) <- NULL

# Additional Sunday-specific evaluation

lead7 <- all_intervals[
  all_intervals$horizon == 7, ]

lead7_summary <- do.call(
  rbind,
  lapply(
    split(
      lead7,
      list(lead7$model, lead7$interval_method)
    ),
    interval_summary
  )
)

rownames(lead7_summary) <- NULL

# Validate calculated scores

stopifnot(
  nrow(all_intervals) == 336,
  nrow(summary_table) == 4,
  all(summary_table$n == 84),
  nrow(lead7_summary) == 4,
  all(lead7_summary$n == 6),
  all(all_intervals$width >= 0),
  all(all_intervals$winkler >= all_intervals$width),
  all(
    all_intervals$winkler[all_intervals$covered] ==
    all_intervals$width[all_intervals$covered]
  )
)

# Save results

write.csv(
  all_intervals,
  "stage3/outputs/final_interval_evaluations.csv",
  row.names = FALSE
)

write.csv(
  summary_table,
  "stage3/outputs/final_interval_summary.csv",
  row.names = FALSE
)

write.csv(
  lead7_summary,
  "stage3/outputs/final_lead7_intervals.csv",
  row.names = FALSE
)

cat("\nOverall prediction interval performance:\n")
print(summary_table)

cat("\nSunday prediction interval performance:\n")
print(lead7_summary)

cat("\nTotal interval evaluations:",
    nrow(all_intervals), "\n")

cat("All prediction interval checks passed!\n")


