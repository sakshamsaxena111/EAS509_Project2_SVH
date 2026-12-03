# EAS 509 Project 2 – Stage 2
Team SVH: Saksham Saxena, Varshitha Gangadi, Harini Karnati

## Setup
Keep the GitHub repository private. Upload the extracted `stage2` folder to the repository root, not the ZIP. Keep the Stage 1 files. Use GitHub Web to commit files.

The included data has 394 daily counts (training and selection). The seasonal-naive reference scores have been checked separately. The R model fits still need to be run and checked. Calibration and final outcomes are not included.

## 1. Selection
Create `.github/workflows/stage2.yml` at the repository root using the workflow configuration (supplied separately). Enable Actions if needed. Run the workflow with `select`. Download the selection-results artifact; upload its `outputs/selection/` files to `stage2/outputs/selection/` and commit them. Check the model forms, warnings, residual ACF, and the winning challenger. Expect 462 forecasts (154 per model), 42 horizon scores, seasonal-naive MAE 941.1818 and RMSE 1224.8451.

RStudio is also an option for selection. Set its working directory to `stage2` and install the packages:

```r
install.packages(c("forecast", "knitr", "rmarkdown", "sandwich"))
system2("Rscript", c("stage2.R", "select"))
rmarkdown::render("SVH_Stage2.Rmd")
```

## 2. Route A registration
Review the generated `route_A_registration.md`. Check the actual challenger, horizons 1, 3 and 7, alpha 0.05, Holm adjustment, Newey–West lag 2 and the proposed 500-rental practical bias. Confirm the proposed tolerance and tie rules before registration. If settings change, update the code and rerun selection before committing matching files. Upload the registration to `stage2/` and commit it before running calibration. Record the commit hash. The calibration script checks the committed registration and selection files; do not bypass this check.

## 3. Calibration
Run the Actions workflow with `calibrate` from the branch containing the registration commit. It reads counts only through September 9, 2012 and checks the first 394 counts against the included data. Download the calibration-results artifact. Upload `outputs/calibration/` and `data/development.csv` to their matching paths under `stage2/`.

Check 28 empirical radii (n = 31, k = 29 each), four interval pairs and six policies with 31 decisions each. Always flag should have N − E false alarms; never flag should have E misses. The replay uses model-based bounds. Empirical coverage on calibration data is in-sample. Review the generated `protocol.md` before committing it. Calibration requires a real Git checkout, so use Actions rather than a downloaded ZIP.

## 4. Freeze
Use `protocol_checklist.md` to review the populated protocol. Commit `stage2/protocol.md` and create the `freeze` tag at that exact commit using GitHub Web. Verify the tag and commit SHA. Give the instructor access and submit the commit link by December 7 at 11:59 p.m. Confirm the video deadline on UB Learns; the supplied instructions list November 30, but the team reports an extension to December 7. Video and team documentation are separate.

## 5. Stage 3
Do not run `route_A_finish.R` or score the final dates (September 10–October 28, 2012) before the freeze and Stage 3.
