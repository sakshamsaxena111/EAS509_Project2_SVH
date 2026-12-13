
library(forecast)

forecast_at_origin <- function(history, origin, forms) {

  origin <- as.Date(origin)

  stopifnot(
    max(history$dteday) == origin,
    all(history$dteday <= origin),
    as.POSIXlt(origin)$wday == 0,
    nrow(history) >= 310
  )

  y <- ts(history$cnt, frequency = 7)

  sundays <- history$cnt[
    as.POSIXlt(history$dteday)$wday == 0
  ]

  cutoff <- 1.25 * median(tail(sundays, 8))

  models <- c("Seasonal naive", "ETS")

  result <- lapply(models, function(m) {

    if (m == "Seasonal naive") {

      f <- snaive(y, h = 14, level = 90)

    } else {

      fit <- ets(
        y,
        model = forms$ets$model,
        damped = forms$ets$damped,
        allow.multiplicative.trend = FALSE
      )

      f <- forecast(fit, h = 14, level = 90)
    }

    data.frame(
      series = "UCI bike cnt",
      origin = origin,
      target = origin + 1:14,
      horizon = 1:14,
      model = m,
      point = as.numeric(f$mean),
      interval_method = "model-based",
      lower = as.numeric(f$lower[, 1]),
      upper = as.numeric(f$upper[, 1]),
      threshold = ifelse(
        1:14 == 7, cutoff, NA_real_
      )
    )
  })

  do.call(rbind, result)
}

run_final_forecasts <- function() {

  expected <- "e43eeaa75dcabbc05c7771d8599fe4351d3c2d5b"

  stopifnot(
    system("git rev-parse freeze^{commit}",
           intern = TRUE) == expected,
    system("git diff --quiet freeze -- stage2") == 0
  )

  output <- "stage3/outputs/final_forecasts_model_based.csv"

  if (file.exists(output)) {
    stop("Final forecasts already exist. Do not rescore.")
  }

  bike <- read.csv(
    "stage3/data/counts_through_final.csv"
  )

  bike$dteday <- as.Date(bike$dteday)

  forms <- readRDS(
    "stage2/outputs/selection/model_forms.rds"
  )

  stopifnot(
    forms$ets$model == "ANN",
    !forms$ets$damped,
    nrow(bike) == 667
  )

  origins <- seq(
    as.Date("2012-09-09"),
    as.Date("2012-10-14"),
    by = "7 days"
  )

  stopifnot(length(origins) == 6)

  results <- lapply(seq_along(origins), function(i) {

    o <- origins[i]

    history <- bike[bike$dteday <= o, ]

    z <- forecast_at_origin(history, o, forms)

    z$actual <- bike$cnt[
      match(z$target, bike$dteday)
    ]

    z$error <- z$actual - z$point

    z
  })

  final <- do.call(rbind, results)

  final <- final[, c(
    "series", "origin", "target", "horizon",
    "actual", "model", "point",
    "interval_method", "lower", "upper",
    "threshold", "error"
  )]

  stopifnot(
    nrow(final) == 168,
    all(table(final$model) == 84),
    all(table(final$origin) == 28),
    all(final$target - final$origin ==
          final$horizon),
    !anyDuplicated(
      final[c("origin", "model", "horizon")]
    ),
    all(is.finite(final$error)),
    all(is.finite(final$lower)),
    all(is.finite(final$upper)),
    all(final$lower <= final$upper),
    min(final$target) == as.Date("2012-09-10"),
    max(final$target) == as.Date("2012-10-28")
  )

  write.csv(final, output, row.names = FALSE)

  cat("Final forecasting completed!\n")
  cat("Forecast origins:", length(origins), "\n")
  cat("Total forecast records:", nrow(final), "\n")

  print(table(final$model))

  cat("Records by forecast origin:\n")
  print(table(final$origin))

  cat("Saved to:", output, "\n")
}

if (sys.nframe() == 0L) {
  run_final_forecasts()
}

