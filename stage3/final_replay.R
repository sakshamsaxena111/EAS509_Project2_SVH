
# Read saved final forecasts

stopifnot(
  system("git diff --quiet freeze -- stage2") == 0
)

final <- read.csv(
  "stage3/outputs/final_forecasts_model_based.csv"
)

lead <- final[final$horizon == 7, ]

sn <- lead[lead$model == "Seasonal naive", ]
ets <- lead[lead$model == "ETS", ]

sn <- sn[order(sn$origin), ]
ets <- ets[order(ets$origin), ]

stopifnot(
  nrow(sn) == 6,
  nrow(ets) == 6,
  all(sn$origin == ets$origin),
  all(sn$target == ets$target),
  all(sn$actual == ets$actual),
  all(sn$threshold == ets$threshold)
)

# Identify actual high-demand events

event <- sn$actual >= sn$threshold

N <- length(event)
E <- sum(event)

r <- 250 / 60

# Define all six frozen decision rules

flags <- list(
  "Seasonal naive / point" =
    sn$point >= sn$threshold,

  "Seasonal naive / upper" =
    sn$upper >= sn$threshold,

  "ETS / point" =
    ets$point >= ets$threshold,

  "ETS / upper" =
    ets$upper >= ets$threshold,

  "Always flag" = rep(TRUE, N),

  "Never flag" = rep(FALSE, N)
)

# Calculate policy costs

replay <- do.call(
  rbind,
  lapply(names(flags), function(policy) {

    flag <- flags[[policy]]

    misses <- sum(event & !flag)
    false_alarms <- sum(!event & flag)

    data.frame(
      policy = policy,
      N = N,
      E = E,
      misses = misses,
      false_alarms = false_alarms,
      cost_half = (r / 2) * misses +
        false_alarms,
      cost_base = r * misses +
        false_alarms,
      cost_double = (2 * r) * misses +
        false_alarms,
      actual_cost = 250 * misses +
        60 * false_alarms
    )
  })
)

rownames(replay) <- NULL

# Save individual decisions

actions <- data.frame(
  origin = sn$origin,
  target = sn$target,
  actual = sn$actual,
  threshold = sn$threshold,
  event = event,
  baseline_point = sn$point,
  baseline_upper = sn$upper,
  ets_point = ets$point,
  ets_upper = ets$upper
)

for (policy in names(flags)) {
  actions[[policy]] <- flags[[policy]]
}

# Verify constant-policy calculations

stopifnot(
  nrow(replay) == 6,
  nrow(actions) == 6,
  replay$misses[5] == 0,
  replay$false_alarms[5] == N - E,
  replay$misses[6] == E,
  replay$false_alarms[6] == 0,
  abs(replay$cost_base[6] - r * E) < 1e-7,
  all(abs(replay$actual_cost -
    60 * replay$cost_base) < 1e-7)
)

# Keep the frozen policy unchanged

frozen_policy <- replay[
  replay$policy == "ETS / point", ]

baseline_policy <- replay[
  replay$policy == "Seasonal naive / point", ]

comparison <- data.frame(
  frozen_policy = frozen_policy$policy,
  baseline_policy = baseline_policy$policy,
  frozen_cost = frozen_policy$cost_base,
  baseline_cost = baseline_policy$cost_base,
  cost_savings_units =
    baseline_policy$actual_cost -
    frozen_policy$actual_cost,
  cost_reduction_pct = if (
    baseline_policy$cost_base > 0
  ) {
    100 * (
      baseline_policy$cost_base -
      frozen_policy$cost_base
    ) / baseline_policy$cost_base
  } else {
    NA_real_
  }
)

# Compare rankings at different costs

sensitivity <- do.call(
  rbind,
  lapply(
    c("cost_half", "cost_base", "cost_double"),
    function(column) {

      minimum <- min(replay[[column]])

      data.frame(
        cost_scenario = column,
        lowest_cost = minimum,
        lowest_cost_policies = paste(
          replay$policy[
            abs(replay[[column]] - minimum) < 1e-7
          ],
          collapse = "; "
        ),
        frozen_policy_cost =
          frozen_policy[[column]],
        frozen_policy_is_best =
          abs(frozen_policy[[column]] -
            minimum) < 1e-7
      )
    }
  )
)

# Save results

write.csv(
  replay,
  "stage3/outputs/final_replay.csv",
  row.names = FALSE
)

write.csv(
  actions,
  "stage3/outputs/final_actions.csv",
  row.names = FALSE
)

write.csv(
  comparison,
  "stage3/outputs/final_policy_comparison.csv",
  row.names = FALSE
)

write.csv(
  sensitivity,
  "stage3/outputs/final_cost_sensitivity.csv",
  row.names = FALSE
)

# Display final results

cat("\nFinal decisions:", N, "\n")
cat("Final high-demand events:", E, "\n")

cat("\nFrozen policy results:\n")
print(frozen_policy)

cat("\nComplete six-policy replay:\n")
print(replay)

cat("\nIndividual decision records:\n")
print(actions)

cat("\nFrozen policy versus baseline:\n")
print(comparison)

cat("\nCost sensitivity:\n")
print(sensitivity)

cat("\nAll final policy replay checks passed!\n")
cat("Frozen policy remains ETS / point.\n")


