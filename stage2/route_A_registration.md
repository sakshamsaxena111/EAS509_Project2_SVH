# Route A registration - Team SVH
Challenger: ETS
Selection metric: MAE over all 154 origin-horizon forecasts; ties use SARIMA.
Three two-sided tests, challenger only: H0 mean(actual - forecast) = 0 separately at h=1,3,7.
Positive signed error means underforecasting. Monday, Wednesday and Sunday targets respectively.
Familywise alpha=0.05; Holm adjustment across all three raw p-values.
The practical bias tolerance is 500 rentals, measured as the absolute value of the mean signed forecast error.
Method: intercept-only regression, Newey-West HAC standard error, lag 2 weekly origins, prewhite=FALSE, adjust=TRUE; t reference df=n-1. Fixed lag; discuss dependence/short sample.
Use 31 dated calibration errors per horizon (at least 30 required). Do not pool horizons. No calibration errors used before this registration.
Report all means, raw and Holm p-values; flag practical importance separately (abs(mean)>=500). On final six origins describe direction and size only.
Update rule: expanding history through origin; keep training-chosen ARIMA orders and ETS form; re-estimate coefficients at each origin. No future weather or counts.
Replay bound: model-based 90% intervals for both models. Choose policy by minimum cost at r=250/60; ties: fewer misses, fewer false alarms, then order of table.
Route A registration, selection results and model specifications are committed before calibration begins.
