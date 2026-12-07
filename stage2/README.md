# EAS 509 Project 2 – Stage 2
Team SVH: Saksham Saxena, Varshitha Gangadi, Harini Karnati

## Project
This project forecasts daily bike rentals and uses the next Sunday's forecast to decide whether a staffing and bike review is needed. Stage 2 compares seasonal naive, seasonal ARIMA (SARIMA) and ETS in R. All models use a weekly time series (period 7) and issue 14-day forecasts on Sundays. The staffing decision uses day 7, a threshold of 1.25 times the median of the last eight observed Sunday counts, and costs of 250 for a miss and 60 for a false alarm.

## Data and current status
The included `data/train_selection.csv` contains 394 daily observations from January 1, 2011 to January 29, 2012 (310 training and 84 selection days). The development dataset, `data/development.csv`, contains 618 daily observations through September 9, 2012, with no missing dates. Model selection and calibration outputs are available. Final evaluation dates remain reserved for Stage 3. See `data/SOURCES.md` for data provenance.

## Reproducing the analysis
We carried out the forecasting and calibration analysis in RStudio using the forecast, knitr, rmarkdown and sandwich packages. All scripts are run from the stage2 directory. We saved the forecasts, evaluation results and R session information in the repository so that our analysis can be reproduced.
### Selection
```r
install.packages(c("forecast", "knitr", "rmarkdown", "sandwich"))
system2("Rscript", c("stage2.R", "select"))
rmarkdown::render("SVH_Stage2.Rmd")
```

The selection script fixes model forms using initial training and re-estimates their coefficients at each origin. It saves forecasts, overall and horizon-wise MAE/RMSE, a residual ACF plot and the winning challenger in `outputs/selection/`. Expected totals are 462 forecasts (154 per model) and 42 horizon scores. The lower selection MAE among SARIMA and ETS determines the challenger; seasonal naive is retained as the benchmark.

### Selection results

| Model | Forecasts | MAE | RMSE |
|---|---:|---:|---:|
| ETS | 154 | 746.17 | 977.87 |
| SARIMA | 154 | 918.52 | 1176.52 |
| Seasonal naive | 154 | 941.18 | 1224.85 |

ETS (A,N,N) is the selected challenger, with seasonal naive retained as the benchmark. ETS reduced overall selection MAE by 20.72% relative to seasonal naive. At the seven-day staffing lead, seasonal naive had a slightly lower MAE (725.27 versus 749.42 for ETS). The overall selection metric and the operational decision costs are therefore evaluated separately. See `outputs/selection/overall_scores.csv` and `horizon_scores.csv` for details.

### Route A Registration

For our investigation, we selected Route A to check forecast bias at horizons 1, 3 and 7. The registered settings include a familywise significance level of 0.05, Holm adjustment, Newey–West lag of 2 and a practical bias tolerance of 500 rentals.

The selection script generates `route_A_registration.md` with the selected challenger and investigation settings. These settings and the tie-breaking rules are finalized before calibration. The calibration script checks that the registration, model forms and selection results have been committed and remain unchanged.

### Calibration

```sh
Rscript stage2.R calibrate
```

We ran calibration from a local Git checkout after committing our model selection results and Route A registration. The script downloads the official bike-sharing dataset from UCI or accepts a local copy of day.csv. We used only observations through September 9, 2012, and confirmed that the first 394 observations matched our existing training and selection data. It retrieves the bike-sharing dataset from UCI or accepts the path to a local copy of `day.csv`. Only observations through September 9, 2012 are used. The first 394 observations are checked against our existing training and selection data.

For both finalist models, we calculate model-based and empirical 90% prediction intervals. We use a separate empirical radius for each horizon, giving 28 radii in total. Each radius is based on 31 absolute errors, with the 29th smallest error used as the radius. Errors from different horizons are not pooled.

We compare six decision policies across 31 Sunday decisions. Model-based upper bounds are used for the interval-based policies, and costs are compared at r/2, r and 2r. The empirical interval summaries calculated on calibration data are treated as in-sample results.

The calibration results are stored in `outputs/calibration/`, including forecasts, empirical radii, interval summaries, actions, policy replay and Route A errors. The development dataset is stored in `data/development.csv`.

There were 31 Sunday decisions and 6 events. ETS / point has the lowest calibration replay cost at all three tested cost ratios. At the base ratio (250/60), it has 1 miss, 5 false alarms and a normalized cost of 9.17, compared with 15.50 for seasonal naive / point. The upper-bound ETS rule eliminates misses but produces 20 false alarms. These are development results, not final evaluation results. The preferred policy and remaining freeze settings must be confirmed in `protocol.md` before final evaluation.

### Stage 2 report

Our Stage 2 report brings together the model comparison, residual diagnostics, dated decision example, prediction intervals, policy replay and Route A feasibility results. We generated the complete report using the saved selection and calibration outputs.

```r
rmarkdown::render(
  "SVH_Stage2.Rmd",
  params = list(show_calibration = TRUE)
)
```
The report uses development data only. The final evaluation remains separate and will follow the frozen protocol in Stage 3.

### Freeze and Final Evaluation

Our Stage 2 work concludes with the finalized `protocol.md`, calibration results and a Git commit tagged `freeze` by December 7.

The final evaluation period (September 10–October 28, 2012) remains unused until Stage 3. The Route A investigation is completed after the freeze using `route_A_finish.R`. The required freeze settings are listed in `protocol_checklist.md`.
