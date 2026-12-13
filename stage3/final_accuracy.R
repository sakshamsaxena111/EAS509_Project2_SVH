
final <- read.csv(
  "stage3/outputs/final_forecasts_model_based.csv"
)

stopifnot(
  nrow(final) == 168,
  all(table(final$model) == 84),
  all(abs(final$error -
    (final$actual - final$point)) < 1e-7)
)

calculate_metrics <- function(x) {
  data.frame(
    model = x$model[1],
    n = nrow(x),
    MAE = mean(abs(x$error)),
    RMSE = sqrt(mean(x$error^2))
  )
}

# Overall forecast accuracy

overall <- do.call(
  rbind,
  lapply(split(final, final$model),
         calculate_metrics)
)

rownames(overall) <- NULL

# Accuracy at each forecast horizon

horizon_scores <- do.call(
  rbind,
  lapply(
    split(final, list(final$model, final$horizon)),
    function(x) {
      cbind(
        calculate_metrics(x),
        horizon = x$horizon[1]
      )
    }
  )
)

horizon_scores <- horizon_scores[
  order(horizon_scores$horizon,
        horizon_scores$model), ]

rownames(horizon_scores) <- NULL

# Sunday staffing decision lead

lead7 <- horizon_scores[
  horizon_scores$horizon == 7, ]

stopifnot(
  nrow(overall) == 2,
  all(overall$n == 84),
  nrow(horizon_scores) == 28,
  all(horizon_scores$n == 6),
  all(overall$RMSE >= overall$MAE)
)

# Save evaluation results

write.csv(
  overall,
  "stage3/outputs/final_overall_scores.csv",
  row.names = FALSE
)

write.csv(
  horizon_scores,
  "stage3/outputs/final_horizon_scores.csv",
  row.names = FALSE
)

write.csv(
  lead7,
  "stage3/outputs/final_lead7_scores.csv",
  row.names = FALSE
)

# Display results

cat("\nOverall final accuracy:\n")
print(overall)

cat("\nSeven-day decision lead accuracy:\n")
print(lead7)

cat("\nHorizon-wise accuracy:\n")
print(horizon_scores)

baseline_mae <- overall$MAE[
  overall$model == "Seasonal naive"
]

ets_mae <- overall$MAE[
  overall$model == "ETS"
]

cat("\nETS MAE reduction versus baseline (%):",
    round(100 * (baseline_mae - ets_mae) /
      baseline_mae, 2), "\n")

cat("\nAll accuracy checks passed!\n")

