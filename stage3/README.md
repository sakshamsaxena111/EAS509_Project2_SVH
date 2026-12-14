
# EAS 509 Project 2 - Stage 3

## Team SVH

- Saksham Saxena
- Harini Karnati
- Varshitha Gangadi

## Final forecasting and accuracy

### Data preparation

We downloaded the official UCI Bike Sharing dataset
and kept the daily rental counts from January 1, 2011,
to October 28, 2012.

The first 618 observations matched our frozen
development dataset exactly. The remaining 49 days
formed the final evaluation period.

Dataset source:
https://archive.ics.uci.edu/dataset/275/bike-sharing-dataset

### Forecasting approach

We continued with seasonal naive and ETS(A,N,N),
the two finalists selected during Stage 2.

We used six Sunday forecast origins and generated
14 forecasts per model at each origin. Model forms
were kept fixed, while coefficients were re-estimated
using the observations available at each origin.

This gave us 84 forecasts per model and 168 forecast
records in total. We did not change the frozen
threshold, model forms or policy after seeing the
final outcomes.

### Final accuracy results

| Model | MAE | RMSE |
|---|---:|---:|
| ETS | 839.07 | 1205.84 |
| Seasonal naive | 965.04 | 1418.48 |

ETS reduced overall MAE by 13.05% compared with
seasonal naive and performed better at 10 of the
14 forecast horizons.

At horizon 7, which is the lead used for our
staffing decision, ETS had an MAE of 926.82 rentals
compared with 1529.83 for seasonal naive.

Although ETS performed better overall, seasonal
naive had lower MAE at some horizons. The final
period contains only six origins, so these results
should not be treated as evidence of consistent
long-term superiority.

Forecast accuracy alone does not determine whether
a staffing policy is useful. The policy replay
evaluates that question separately.

### Verification

We checked all actual observations against the
official dataset, independently verified all 84
seasonal naive forecasts, recalculated the Sunday
thresholds and checked the overall and horizon-wise
accuracy calculations.

### Reproducing the accuracy tables

Run the following commands from the repository root:

```sh
Rscript stage3/final_accuracy.R
Rscript stage3/verify_accuracy.R
```

These commands use the saved final forecasts without
refitting the models.

The original final forecasts were generated using
final_forecasts.R. The script prevents accidental
overwriting of the saved final forecasts.

Software versions are recorded in
outputs/session_info.txt.

### Accuracy visualization

![Final horizon-wise MAE](outputs/final_horizon_mae.png)



## Reproducibility

Requirements: R, Quarto, LaTeX and Git.

R packages: forecast, sandwich, knitr, rmarkdown.

Run from the repository root:

    quarto render stage3/SVH_Memo.qmd --to pdf
    Rscript stage3/issue_forecast.R 2012-10-28

