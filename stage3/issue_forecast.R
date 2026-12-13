
# Accept a forecast origin from the command line

args <- commandArgs(trailingOnly = TRUE)

if (length(args) != 1) {
  stop("Usage: Rscript stage3/issue_forecast.R YYYY-MM-DD")
}

origin <- as.Date(args[1], format = "%Y-%m-%d")

stopifnot(
  !is.na(origin),
  format(origin, "%Y-%m-%d") == args[1],
  as.POSIXlt(origin)$wday == 0,
  origin >= as.Date("2012-09-09"),
  origin <= as.Date("2012-10-28")
)

# Verify frozen methodology

stopifnot(
  system("git rev-parse freeze^{commit}",
         intern = TRUE) ==
    "e43eeaa75dcabbc05c7771d8599fe4351d3c2d5b",
  system("git diff --quiet freeze -- stage2") == 0
)

# Reuse the existing forecasting function

source("stage3/final_forecasts.R")

# Load data and retain only available history

bike <- read.csv(
  "stage3/data/counts_through_final.csv"
)

bike$dteday <- as.Date(bike$dteday)

history <- bike[bike$dteday <= origin, ]

stopifnot(
  max(history$dteday) == origin,
  all(history$dteday <= origin)
)

# Load frozen model forms and empirical radii

forms <- readRDS(
  "stage2/outputs/selection/model_forms.rds"
)

radii <- read.csv(
  "stage2/outputs/calibration/radii.csv"
)

# Generate model-based forecasts

mb <- forecast_at_origin(
  history,
  origin,
  forms
)

# Generate empirical prediction intervals

emp <- merge(
  mb,
  radii[, c("model", "horizon", "radius")],
  by = c("model", "horizon"),
  sort = FALSE
)

emp$interval_method <- "empirical"
emp$lower <- emp$point - emp$radius
emp$upper <- emp$point + emp$radius

# Combine the four forecast-interval pairs

issued <- rbind(
  mb,
  emp[, names(mb)]
)

# Future actual observations are unavailable at issue time

issued$actual <- NA_real_

issued <- issued[, c(
  "series", "origin", "target",
  "horizon", "actual", "model",
  "point", "interval_method",
  "lower", "upper", "threshold"
)]

issued <- issued[
  order(
    issued$model,
    issued$interval_method,
    issued$horizon
  ), ]

# Apply the frozen ETS point policy

decision <- mb[
  mb$model == "ETS" &
  mb$horizon == 7, ]

stopifnot(nrow(decision) == 1)

flag <- decision$point >= decision$threshold

action <- if (flag) {
  "Staffing and bike review by Monday noon"
} else {
  "No additional staffing and bike review"
}

# Validate the issued forecasts

stopifnot(
  nrow(issued) == 56,
  all(issued$target > origin),
  all(is.na(issued$actual)),
  all(issued$lower <= issued$upper),
  all(table(
    issued$model,
    issued$interval_method
  ) == 14)
)

# Display forecasts and action

cat("\nFORECAST ISSUE SUMMARY\n")
cat("----------------------\n")
cat("Origin:", format(origin), "\n")
cat("Available observations:", nrow(history), "\n")
cat("History ends:", format(max(history$dteday)), "\n")
cat("Forecast records:", nrow(issued), "\n")

cat("\n14-day forecasts and prediction intervals:\n")

print(issued, row.names = FALSE)

cat("\nSTAFFING DECISION\n")
cat("-----------------\n")
cat("Policy: ETS / point\n")
cat("Target Sunday:", format(decision$target), "\n")
cat("ETS forecast:", round(decision$point, 2), "\n")
cat("Threshold:", round(decision$threshold, 2), "\n")
cat("Review flag:", flag, "\n")
cat("Action:", action, "\n")

if (flag) {
  cat("Review date:", format(origin + 1), "\n")
}

cat("\nNo future actual observations used.\n")
cat("Forecast-and-action command completed!\n")


