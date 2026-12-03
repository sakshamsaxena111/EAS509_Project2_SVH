# EAS 509 Project 2 – Stage 2
Team SVH: Saksham Saxena, Varshitha Gangadi, Harini Karnati

## Project
This project forecasts daily bike rentals and uses the next Sunday's forecast to decide whether a staffing and bike review is needed. Stage 2 compares seasonal naive, seasonal ARIMA (SARIMA) and ETS in R. All models use a weekly time series (period 7) and issue 14-day forecasts on Sundays. The staffing decision uses day 7, a threshold of 1.25 times the median of the last eight observed Sunday counts, and costs of 250 for a miss and 60 for a false alarm.

## Data and current status
The included `data/train_selection.csv` contains 394 daily observations from January 1, 2011 to January 29, 2012 (310 training and 84 selection days). The reference seasonal-naive scores have been calculated independently: MAE 941.1818 and RMSE 1224.8451 rentals across 154 forecasts. The R fits and official data cross-check are pending. The calibration and final observations are not included in the initial package. See `data/SOURCES.md` for data provenance.

## Reproducing the analysis
R dependencies: `forecast`, `knitr`, `rmarkdown` and `sandwich`. Commands are run from the `stage2` directory. The GitHub Actions workflow is planned at `.github/workflows/stage2.yml`; it is not included in the initial setup.

### Selection
```r
install.packages(c("forecast", "knitr", "rmarkdown", "sandwich"))
system2("Rscript", c("stage2.R", "select"))
rmarkdown::render("SVH_Stage2.Rmd")
```

The selection script fixes model forms using initial training and re-estimates their coefficients at each origin. It saves forecasts, overall and horizon-wise MAE/RMSE, a residual ACF plot and the winning challenger in `outputs/selection/`. Expected totals are 462 forecasts (154 per model) and 42 horizon scores. The lower selection MAE among SARIMA and ETS determines the challenger; seasonal naive is retained as the benchmark.

### Route A Registration

For our investigation, we selected Route A to check forecast bias at horizons 1, 3 and 7. Our planned settings include a familywise significance level of 0.05, Holm adjustment, Newey–West lag of 2 and a practical bias tolerance of 500 rentals.

The selection script generates `route_A_registration.md` with the selected challenger and investigation settings. These settings and the tie-breaking rules are finalized before calibration. The calibration script checks that the registration, model forms and selection results have been committed and remain unchanged.

### Calibration

```sh
Rscript stage2.R calibrate
```

The calibration script runs within a Git checkout, including through GitHub Actions. It retrieves the bike-sharing dataset from UCI or accepts the path to a local copy of `day.csv`. Only observations through September 9, 2012 are used. The first 394 observations are checked against our existing training and selection data.

For both finalist models, we calculate model-based and empirical 90% prediction intervals. We use a separate empirical radius for each horizon, giving 28 radii in total. Each radius is based on 31 absolute errors, with the 29th smallest error used as the radius. Errors from different horizons are not pooled.

We compare six decision policies across 31 Sunday decisions. Model-based upper bounds are used for the interval-based policies, and costs are compared at r/2, r and 2r. The empirical interval summaries calculated on calibration data are treated as in-sample results.

The calibration results are stored in `outputs/calibration/`, the development dataset in `data/development.csv` and the proposed freeze settings in `protocol.md`.

### Freeze and Final Evaluation

Our Stage 2 work concludes with the finalized `protocol.md`, calibration results and a Git commit tagged `freeze` by December 7.

The final evaluation period (September 10–October 28, 2012) remains unused until Stage 3. The Route A investigation is completed after the freeze using `route_A_finish.R`. The required freeze settings are listed in `protocol_checklist.md`.
