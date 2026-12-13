
# Load saved evaluation results

intervals <- read.csv(
  "stage3/outputs/final_interval_evaluations.csv"
)

summary_table <- read.csv(
  "stage3/outputs/final_interval_summary.csv"
)

lead7_summary <- read.csv(
  "stage3/outputs/final_lead7_intervals.csv"
)

actions <- read.csv(
  "stage3/outputs/final_actions.csv",
  check.names = FALSE
)

replay <- read.csv(
  "stage3/outputs/final_replay.csv"
)

near <- function(a, b) {
  all(abs(a - b) < 1e-7)
}

# Independently calculate Winkler scores

width <- intervals$upper - intervals$lower

covered <- intervals$actual >= intervals$lower &
  intervals$actual <= intervals$upper

penalty <- ifelse(
  intervals$actual < intervals$lower,
  20 * (intervals$lower - intervals$actual),
  ifelse(
    intervals$actual > intervals$upper,
    20 * (intervals$actual - intervals$upper),
    0
  )
)

winkler <- width + penalty

stopifnot(
  nrow(intervals) == 336,
  all(covered == intervals$covered),
  near(width, intervals$width),
  near(winkler, intervals$winkler)
)

cat("All 336 interval evaluations verified!\n")

# Verify interval summaries

verify_summary <- function(data, tab) {

  for (i in seq_len(nrow(tab))) {

    z <- data[
      data$model == tab$model[i] &
      data$interval_method ==
        tab$interval_method[i], ]

    stopifnot(
      nrow(z) == tab$n[i],
      sum(z$covered) == tab$covered[i],
      near(100 * mean(z$covered),
           tab$coverage_pct[i]),
      near(mean(z$width),
           tab$mean_width[i]),
      near(mean(z$winkler),
           tab$mean_winkler[i])
    )
  }
}

verify_summary(intervals, summary_table)

verify_summary(
  intervals[intervals$horizon == 7, ],
  lead7_summary
)

cat("All interval summary metrics verified!\n")

# Independently reconstruct decisions

event <- actions$actual >= actions$threshold

flags <- list(
  "Seasonal naive / point" =
    actions$baseline_point >= actions$threshold,

  "Seasonal naive / upper" =
    actions$baseline_upper >= actions$threshold,

  "ETS / point" =
    actions$ets_point >= actions$threshold,

  "ETS / upper" =
    actions$ets_upper >= actions$threshold,

  "Always flag" = rep(TRUE, nrow(actions)),

  "Never flag" = rep(FALSE, nrow(actions))
)

stopifnot(
  nrow(actions) == 6,
  sum(event) == 1,
  all(event == actions$event)
)

r <- 250 / 60

for (i in seq_len(nrow(replay))) {

  policy <- replay$policy[i]

  flag <- flags[[policy]]

  stopifnot(all(flag == actions[[policy]]))

  misses <- sum(event & !flag)
  false_alarms <- sum(!event & flag)

  stopifnot(
    misses == replay$misses[i],
    false_alarms == replay$false_alarms[i],
    near(r / 2 * misses + false_alarms,
         replay$cost_half[i]),
    near(r * misses + false_alarms,
         replay$cost_base[i]),
    near(2 * r * misses + false_alarms,
         replay$cost_double[i]),
    near(250 * misses + 60 * false_alarms,
         replay$actual_cost[i])
  )
}

cat("All six policy rules verified!\n")
cat("All 18 cost sensitivity calculations verified!\n")

# Identify missed events under frozen policy

missed <- actions[event & !flags[["ETS / point"]], ]

cat("\nMissed event under frozen policy:\n")

print(missed[, c(
  "origin", "target", "actual",
  "threshold", "ets_point"
)])

stopifnot(
  system("git diff --quiet freeze -- stage2") == 0
)

cat("\nFrozen Stage 2 files unchanged!\n")
cat("All interval and replay checks passed!\n")


