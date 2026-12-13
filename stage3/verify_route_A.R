
# Read saved investigation results

cal <- read.csv(
  "stage2/outputs/calibration/route_A_errors.csv"
)

results <- read.csv(
  "stage3/outputs/route_A_calibration_results.csv"
)

final <- read.csv(
  "stage3/outputs/route_A_final_errors.csv"
)

final_bias <- read.csv(
  "stage3/outputs/route_A_final_bias.csv"
)

near <- function(a, b) {
  all(abs(a - b) < 1e-7)
}

# Independently verify Newey-West standard errors
# Intercept-only model, Bartlett weights, lag 2

for (i in seq_len(nrow(results))) {

  h <- results$horizon[i]

  z <- cal[cal$horizon == h, ]
  z <- z[order(z$origin), ]

  n <- nrow(z)

  effect <- mean(z$error)

  residuals <- z$error - effect

  variance_sum <- sum(residuals^2)

  for (lag in 1:2) {

    weight <- 1 - lag / 3

    cross_product <- sum(
      residuals[(lag + 1):n] *
      residuals[1:(n - lag)]
    )

    variance_sum <- variance_sum +
      2 * weight * cross_product
  }

  variance_mean <- (
    n / (n - 1)
  ) * variance_sum / n^2

  se <- sqrt(variance_mean)

  t_stat <- effect / se

  p_value <- 2 * pt(
    -abs(t_stat),
    df = n - 1
  )

  stopifnot(
    n == 31,
    near(effect, results$mean_error[i]),
    near(se, results$NW_se[i]),
    near(t_stat, results$t[i]),
    near(p_value, results$p_raw[i])
  )
}

cat("All Newey-West calculations verified!\n")

# Independently verify Holm adjustment

p <- results$p_raw

idx <- order(p)

adjusted_sorted <- pmin(
  1,
  cummax(p[idx] * (length(p):1))
)

adjusted <- numeric(length(p))
adjusted[idx] <- adjusted_sorted

stopifnot(
  near(adjusted, results$p_Holm),
  all((adjusted < 0.05) ==
        results$significant),
  all((abs(results$mean_error) >= 500) ==
        results$important)
)

cat("Holm correction verified!\n")

# Verify final descriptive results

for (i in seq_len(nrow(final_bias))) {

  z <- final[
    final$horizon == final_bias$horizon[i], ]

  errors <- z$actual - z$point

  stopifnot(
    nrow(z) == 6,
    near(mean(errors),
         final_bias$mean_error[i]),
    near(mean(abs(errors)),
         final_bias$MAE[i]),
    (abs(mean(errors)) >= 500) ==
      final_bias$important[i]
  )
}

cat("Final descriptive bias verified!\n")

# Create investigation visualization

results <- results[
  order(results$horizon), ]

final_bias <- final_bias[
  order(final_bias$horizon), ]

effects <- rbind(
  results$mean_error,
  final_bias$mean_error
)

png(
  "stage3/outputs/route_A_bias_comparison.png",
  width = 1200,
  height = 750,
  res = 150
)

barplot(
  effects,
  beside = TRUE,
  names.arg = c("Day 1", "Day 3", "Day 7"),
  col = c("gray65", "steelblue"),
  ylim = c(-900, 700),
  ylab = "Mean signed error (rentals)",
  xlab = "Forecast horizon",
  main = "ETS horizon bias: calibration vs final"
)

abline(h = 0, lwd = 1.2)

abline(
  h = c(-500, 500),
  lty = 2,
  col = "firebrick"
)

legend(
  "bottomleft",
  legend = c(
    "Calibration (n=31 per horizon)",
    "Final (n=6 per horizon)",
    "Practical importance threshold"
  ),
  col = c("gray65", "steelblue", "firebrick"),
  pch = c(15, 15, NA),
  lty = c(NA, NA, 2),
  bty = "n",
  cex = 0.8
)

invisible(dev.off())

stopifnot(
  system("git diff --quiet freeze -- stage2") == 0
)

cat("Route A visualization saved!\n")
cat("Frozen Stage 2 files unchanged!\n")
cat("All Route A verification checks passed!\n")


