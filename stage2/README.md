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

### Route A registration
Selection also produces a draft `route_A_registration.md`. The proposed tests use horizons 1, 3 and 7, familywise alpha 0.05, Holm adjustment, Newey–West lag 2 and a 500-rental practical bias tolerance. The team must approve these settings and the tie rules before committing the registration. Any changes require matching code and registration text. The registration, model forms and selection results must be committed before calibration; the calibration script verifies that these files are tracked and unchanged.

### Calibration
```sh
Rscript stage2.R calibrate
```

Calibration requires a Git checkout (for example, the planned Actions workflow). An optional second argument is the path to an official `day.csv`. The script otherwise retrieves the dataset from UCI, reads only through September 9, 2012 and compares the first 394 observations with the selection file.

Both finalists receive model-based and empirical 90% intervals. There are 28 separate empirical radii (31 errors per radius, rank 29), with no pooling. Model-based upper bounds are used for the six-policy replay, with 31 Sunday decisions and costs at r/2, r and 2r. Empirical interval summaries on calibration data are in-sample. Outputs are saved in `outputs/calibration/`, with development data in `data/development.csv` and the proposed freeze settings in `protocol.md`.

### Freeze and final evaluation
The December 7 freeze consists of a reviewed `protocol.md`, the calibration outputs and a Git tag named `freeze`. The final dates (September 10–October 28, 2012) remain excluded until Stage 3. `route_A_finish.R` is reserved for the post-freeze investigation. `protocol_checklist.md` lists the required freeze settings.
