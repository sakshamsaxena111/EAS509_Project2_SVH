
# Final prediction intervals and policy replay

## Prediction interval evaluation

We evaluated model-based and empirical 90% prediction
intervals for both seasonal naive and ETS. The empirical
intervals were constructed using the radii fixed during
the calibration period.

| Model | Method | Covered/Total | Coverage (%) | Mean width | Mean Winkler |
|---|---|---|---:|---:|---:|
| ETS | Empirical | 76/84 | 90.48 | 3766.79 | 6287.70 |
| ETS | Model-based | 75/84 | 89.29 | 3181.35 | 6145.00 |
| Seasonal naive | Empirical | 74/84 | 88.10 | 4828.00 | 7600.62 |
| Seasonal naive | Model-based | 74/84 | 88.10 | 4782.87 | 7073.34 |

The ETS empirical intervals achieved coverage closest
to the expected 90%. However, the model-based ETS
intervals were narrower and had the lowest overall
Winkler score.

At the seven-day decision horizon, both ETS interval
methods covered five out of six observations, while
both seasonal naive methods covered four.

Since the forecast paths overlap, the coverage
estimates should be treated as approximate.

## Final policy replay

We evaluated the six decision rules using the same
threshold and cost settings established during Stage 2.

There were six decisions and one high-demand event.

| Policy | Misses | False alarms | r/2 cost | r cost | 2r cost |
|---|---:|---:|---:|---:|---:|
| Seasonal naive / point | 1 | 2 | 4.08 | 6.17 | 10.33 |
| Seasonal naive / upper | 0 | 4 | 4.00 | 4.00 | 4.00 |
| ETS / point | 1 | 0 | 2.08 | 4.17 | 8.33 |
| ETS / upper | 0 | 5 | 5.00 | 5.00 | 5.00 |
| Always flag | 0 | 5 | 5.00 | 5.00 | 5.00 |
| Never flag | 1 | 0 | 2.08 | 4.17 | 8.33 |

The frozen ETS point policy cost 250 planning units,
compared with 370 for the seasonal naive point rule.
This represents a cost reduction of 32.43%.

However, the ETS point rule issued no alerts and
missed the only high-demand event.

## Missed event

The forecast issued on September 16, 2012, for
September 23 predicted 7667.81 rentals.

The decision threshold was 7721.25 rentals, while
the actual demand was 7907 rentals.

Although the forecast was relatively close to the
actual demand, it fell below the threshold and did
not trigger a staffing review.

This shows why forecast accuracy and decision
performance need to be evaluated separately.

## Cost sensitivity

At half the original cost ratio, ETS point and
Never flag had the lowest cost.

At the original and doubled cost ratios, the
seasonal naive upper-bound rule had the lowest cost.

We retained ETS point as the frozen policy rather
than changing it after observing the final results.

The seasonal naive upper-bound rule could be tested
on fresh data, especially when missing a high-demand
event is costly.

## Limitation

The final evaluation contains only six decisions
and one high-demand event. Therefore, these results
are not sufficient to establish which policy would
perform best over a longer period.

## Verification

We independently recalculated the interval coverage,
widths, Winkler scores, decision flags, misses,
false alarms and policy costs using the saved
forecast records.

All verification checks passed.

## Reproduction

Run from the repository root:

```sh
Rscript stage3/final_intervals.R
Rscript stage3/final_replay.R
Rscript stage3/verify_intervals_replay.R
```

These scripts evaluate existing forecasts without
refitting either model.


