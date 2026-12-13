
# Route A investigation and reproducibility

## Investigation question

We investigated whether the ETS model systematically
overforecasted or underforecasted rental demand at
the one-day, three-day and seven-day horizons.

The three hypotheses and testing procedure were
registered before the calibration evaluation.

## Method

We defined signed error as actual demand minus
forecast demand.

We used 31 dated calibration errors per horizon
and tested whether the mean signed error was zero.

Newey-West standard errors with lag 2 were used
to account for possible dependence between errors.

We applied the Holm correction across the three
tests at a significance level of 0.05.

A mean signed error of at least 500 rentals in
absolute value was considered practically important.

## Calibration results

| Horizon | n | Mean error | Raw p-value | Holm p-value |
|---|---:|---:|---:|---:|
| 1 | 31 | -207.82 | 0.3395 | 0.3395 |
| 3 | 31 | 318.28 | 0.0687 | 0.2060 |
| 7 | 31 | -329.79 | 0.1500 | 0.3000 |

None of the three tests were statistically significant
after the Holm correction.

None of the calibration mean errors reached the
predefined practical importance threshold either.

This does not prove that the model is unbiased.
It means that we did not find sufficient evidence
of systematic bias during calibration.

## Final-period descriptive results

| Horizon | n | Mean error | Direction |
|---|---:|---:|---|
| 1 | 6 | -570.21 | Overforecast |
| 3 | 6 | 422.62 | Underforecast |
| 7 | 6 | -713.38 | Overforecast |

The direction of mean error remained consistent
between calibration and final evaluation.

However, the absolute mean errors increased at
all three horizons.

The one-day and seven-day horizons exceeded the
practical importance threshold of 500 rentals.

No additional hypothesis tests were conducted on
the final observations.

## Decision implication

The seven-day ETS forecast overestimated rental
demand by approximately 713 rentals on average
during the final period.

Despite this average overforecasting, the model
underforecasted demand on the only high-demand
event.

We should monitor the seven-day forecast errors
on fresh data before considering any bias correction
or changes to the staffing policy.

## Limitation

The calibration investigation uses 31 weekly errors
per horizon, while the final period contains only
six errors per horizon.

The short samples and possible dependence between
forecast errors limit the strength of our conclusions.

## Investigation figure

![Calibration and final bias](outputs/route_A_bias_comparison.png)

## Forecast-and-action command

The issue_forecast.R script accepts a Sunday forecast
origin and uses only rental counts available through
that date.

It generates 14-day forecasts for both finalists,
including model-based and empirical 90% intervals.

The staffing action is determined using the frozen
ETS point policy at horizon 7.

Run the following command from the repository root:

```sh
Rscript stage3/issue_forecast.R 2012-10-28
```

Our demonstration produced the following results:

- Origin: October 28, 2012
- Available observations: 667
- Forecast records: 56
- Target Sunday: November 4, 2012
- ETS forecast: 6863.10 rentals
- Threshold: 8570.62 rentals
- Review flag: FALSE
- Action: No additional staffing and bike review

The command supports Sunday origins from September
9 through October 28, 2012.

It does not use future actual observations or
overwrite the saved final evaluation results.

## Verification

We independently recalculated the Newey-West
standard errors, Holm-adjusted p-values and
final-period mean signed errors.

All investigation checks passed.


