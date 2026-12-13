
library(sandwich)

# Verify frozen methodology

stopifnot(
  system("git rev-parse freeze^{commit}",
         intern = TRUE) ==
    "e43eeaa75dcabbc05c7771d8599fe4351d3c2d5b",
  system("git diff --quiet freeze -- stage2") == 0
)

# Load registered calibration errors

x <- read.csv(
  "stage2/outputs/calibration/route_A_errors.csv"
)

x$origin <- as.Date(x$origin)

stopifnot(
  nrow(x) == 93,
  all(sort(unique(x$horizon)) == c(1, 3, 7)),
  all(table(x$horizon) == 31),
  all(abs(x$error -
    (x$actual - x$point)) < 1e-7)
)

# Execute the registered hypothesis tests

results <- do.call(
  rbind,
  lapply(c(1, 3, 7), function(h) {

    z <- x[x$horizon == h, ]
    z <- z[order(z$origin), ]

    stopifnot(
      nrow(z) == 31,
      all(diff(z$origin) == 7)
    )

    fit <- lm(error ~ 1, data = z)

    n <- nrow(z)

    effect <- unname(coef(fit)[1])

    se <- sqrt(
      sandwich::NeweyWest(
        fit,
        lag = 2,
        prewhite = FALSE,
        adjust = TRUE
      )[1, 1]
    )

    stopifnot(is.finite(se), se > 0)

    t_stat <- effect / se

    data.frame(
      horizon = h,
      n = n,
      mean_error = effect,
      NW_se = se,
      t = t_stat,
      p_raw = 2 * pt(
        -abs(t_stat),
        df = n - 1
      ),
      important = abs(effect) >= 500
    )
  })
)

# Apply Holm correction

results$p_Holm <- p.adjust(
  results$p_raw,
  method = "holm"
)

results$significant <- results$p_Holm < 0.05

results$direction <- ifelse(
  results$mean_error > 0,
  "Underforecast",
  ifelse(
    results$mean_error < 0,
    "Overforecast",
    "Zero bias"
  )
)

# Save registered investigation results

write.csv(
  results,
  "stage3/outputs/route_A_calibration_results.csv",
  row.names = FALSE
)

# Final-period descriptive investigation

final <- read.csv(
  "stage3/outputs/final_forecasts_model_based.csv"
)

final <- final[
  final$model == "ETS" &
  final$horizon %in% c(1, 3, 7), ]

stopifnot(
  nrow(final) == 18,
  all(table(final$horizon) == 6),
  all(abs(final$error -
    (final$actual - final$point)) < 1e-7)
)

final_bias <- do.call(
  rbind,
  lapply(c(1, 3, 7), function(h) {

    z <- final[final$horizon == h, ]

    effect <- mean(z$error)

    data.frame(
      horizon = h,
      n = nrow(z),
      mean_error = effect,
      MAE = mean(abs(z$error)),
      direction = ifelse(
        effect > 0,
        "Underforecast",
        ifelse(
          effect < 0,
          "Overforecast",
          "Zero bias"
        )
      ),
      important = abs(effect) >= 500
    )
  })
)

write.csv(
  final_bias,
  "stage3/outputs/route_A_final_bias.csv",
  row.names = FALSE
)

write.csv(
  final,
  "stage3/outputs/route_A_final_errors.csv",
  row.names = FALSE
)

# Verify results

stopifnot(
  nrow(results) == 3,
  all(results$p_raw >= 0 &
      results$p_raw <= 1),
  all(results$p_Holm >=
      results$p_raw - 1e-10),
  all(results$n == 31),
  nrow(final_bias) == 3,
  all(final_bias$n == 6)
)

cat("\nRegistered calibration hypothesis tests:\n")
print(results)

cat("\nFinal-period descriptive bias:\n")
print(final_bias)

cat("\nSignificant hypotheses after Holm correction:",
    sum(results$significant), "of 3\n")

cat("Calibration errors evaluated:", nrow(x), "\n")
cat("Final errors evaluated:", nrow(final), "\n")

cat("All Route A investigation checks passed!\n")


