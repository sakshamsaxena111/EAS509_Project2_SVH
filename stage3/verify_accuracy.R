
library(forecast)

bike <- read.csv(
  "stage3/data/counts_through_final.csv"
)

final <- read.csv(
  "stage3/outputs/final_forecasts_model_based.csv"
)

overall <- read.csv(
  "stage3/outputs/final_overall_scores.csv"
)

scores <- read.csv(
  "stage3/outputs/final_horizon_scores.csv"
)

bike$dteday <- as.Date(bike$dteday)
final$origin <- as.Date(final$origin)
final$target <- as.Date(final$target)

# Verify actual observations

stopifnot(
  all(final$actual ==
    bike$cnt[match(final$target, bike$dteday)])
)

cat("All actual observations verified!\n")

# Verify seasonal naive forecasts

baseline <- final[
  final$model == "Seasonal naive", ]

reference_dates <- baseline$origin -
  6 + ((baseline$horizon - 1) %% 7)

reference_counts <- bike$cnt[
  match(reference_dates, bike$dteday)
]

stopifnot(
  nrow(baseline) == 84,
  all(reference_dates <= baseline$origin),
  all(baseline$point == reference_counts)
)

cat("All 84 seasonal naive forecasts verified!\n")

# Verify Sunday thresholds

lead <- final[final$horizon == 7, ]

for (i in seq_len(nrow(lead))) {

  history <- bike[
    bike$dteday <= lead$origin[i], ]

  sundays <- history$cnt[
    as.POSIXlt(history$dteday)$wday == 0
  ]

  cutoff <- 1.25 * median(tail(sundays, 8))

  stopifnot(
    abs(cutoff - lead$threshold[i]) < 1e-7
  )
}

cat("All Sunday thresholds verified!\n")

# Verify overall accuracy

for (i in seq_len(nrow(overall))) {

  z <- final[final$model == overall$model[i], ]
  errors <- z$actual - z$point

  stopifnot(
    abs(mean(abs(errors)) -
      overall$MAE[i]) < 1e-7,
    abs(sqrt(mean(errors^2)) -
      overall$RMSE[i]) < 1e-7
  )
}

# Verify horizon accuracy

for (i in seq_len(nrow(scores))) {

  z <- final[
    final$model == scores$model[i] &
    final$horizon == scores$horizon[i], ]

  errors <- z$actual - z$point

  stopifnot(
    length(errors) == 6,
    abs(mean(abs(errors)) -
      scores$MAE[i]) < 1e-7,
    abs(sqrt(mean(errors^2)) -
      scores$RMSE[i]) < 1e-7
  )
}

cat("All accuracy metrics verified!\n")

# Generate MAE visualization

ets <- scores[scores$model == "ETS", ]
sn <- scores[scores$model == "Seasonal naive", ]

ets <- ets[order(ets$horizon), ]
sn <- sn[order(sn$horizon), ]

png(
  "stage3/outputs/final_horizon_mae.png",
  width = 1200,
  height = 700,
  res = 150
)

plot(
  sn$horizon, sn$MAE,
  type = "b",
  pch = 17,
  lty = 2,
  lwd = 2,
  col = "gray40",
  ylim = c(0, max(scores$MAE) * 1.1),
  xaxt = "n",
  xlab = "Forecast horizon (days)",
  ylab = "MAE (rentals)",
  main = "Final-period forecast accuracy"
)

axis(1, at = 1:14)

lines(
  ets$horizon, ets$MAE,
  type = "b",
  pch = 19,
  lwd = 2,
  col = "steelblue"
)

abline(v = 7, lty = 3, col = "gray60")

legend(
  "topright",
  legend = c(
    "Seasonal naive",
    "ETS",
    "Staffing decision lead"
  ),
  col = c("gray40", "steelblue", "gray60"),
  lty = c(2, 1, 3),
  pch = c(17, 19, NA),
  bty = "n"
)

invisible(dev.off())

# Save software versions

capture.output(
  sessionInfo(),
  file = "stage3/outputs/session_info.txt"
)

cat("ETS wins by MAE:",
    sum(ets$MAE < sn$MAE),
    "of 14 horizons\n")

cat("Accuracy visualization saved!\n")
cat("All final forecasting checks passed!\n")


