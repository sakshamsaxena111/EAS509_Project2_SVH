# Stage 2 protocol - Team SVH
Route registration commit: 6c7064e6bbcdfbaf09d3f539686e8dbdd466a08c
Prepared: 2026-12-06
Finalists: Seasonal naive and ETS
Training-selected forms: SARIMA(2,0,0)(0,1,1)[7]; mean=FALSE; drift=TRUE; ETS(A,N,N); damped=FALSE
Selection: Nov 7 2011-Jan 29 2012; calibration: Jan 30-Sep 9 2012; final: Sep 10-Oct 28 2012 inclusive.
Final origins: Sep 9,16,23,30 and Oct 7,14 2012. Forecast 14 days; action horizon 7.
Update: expanding available history, re-estimate coefficients at each Sunday origin with fixed forms. Use only cnt through origin.
Action: staffing/bike review by Monday noon for next Sunday if selected policy flags.
Event: actual >= 1.25 times median of last eight observed Sundays at issue time.
Costs: 250 miss, 60 false alarm; normalized r=250/60, compare r/2,r,2r. Minimum base cost; ties by fewer misses, fewer false alarms, then table order.
Calibration decisions: 31 ; events: 6
Preferred policy: ETS / point
Bound replay uses model-based 90% upper endpoints for both models. Also score both model-based and empirical 90% intervals in Stage 3.
Empirical intervals: point +/- fixed q; one radius per model and horizon, no pooling, n=31, k=29. No truncation. Radii in rentals below.
Model | Horizon | n | k | Radius
--- | --- | --- | --- | ---
ETS |  1 | 31 | 29 | 2031.011
ETS |  2 | 31 | 29 | 1306.120
ETS |  3 | 31 | 29 | 1887.120
ETS |  4 | 31 | 29 | 1618.298
ETS |  5 | 31 | 29 | 1671.298
ETS |  6 | 31 | 29 | 2152.339
ETS |  7 | 31 | 29 | 1982.919
ETS |  8 | 31 | 29 | 2039.876
ETS |  9 | 31 | 29 | 1680.219
ETS | 10 | 31 | 29 | 1817.219
ETS | 11 | 31 | 29 | 2218.153
ETS | 12 | 31 | 29 | 1667.011
ETS | 13 | 31 | 29 | 2091.313
ETS | 14 | 31 | 29 | 2204.663
Seasonal naive |  1 | 31 | 29 | 2358.000
Seasonal naive |  2 | 31 | 29 | 1853.000
Seasonal naive |  3 | 31 | 29 | 2707.000
Seasonal naive |  4 | 31 | 29 | 1458.000
Seasonal naive |  5 | 31 | 29 | 2903.000
Seasonal naive |  6 | 31 | 29 | 2863.000
Seasonal naive |  7 | 31 | 29 | 1995.000
Seasonal naive |  8 | 31 | 29 | 2820.000
Seasonal naive |  9 | 31 | 29 | 1484.000
Seasonal naive | 10 | 31 | 29 | 2069.000
Seasonal naive | 11 | 31 | 29 | 1562.000
Seasonal naive | 12 | 31 | 29 | 3512.000
Seasonal naive | 13 | 31 | 29 | 3240.000
Seasonal naive | 14 | 31 | 29 | 2972.000
Selection metric: MAE over all 154 origin-horizon forecasts; ties use SARIMA.
Three two-sided tests, challenger only: H0 mean(actual - forecast) = 0 separately at h=1,3,7.
Positive signed error means underforecasting. Monday, Wednesday and Sunday targets respectively.
Familywise alpha=0.05; Holm adjustment across all three raw p-values.
The practical bias tolerance is 500 rentals, measured as the absolute value of the mean signed forecast error.
Method: intercept-only regression, Newey-West HAC standard error, lag 2 weekly origins, prewhite=FALSE, adjust=TRUE; t reference df=n-1. Fixed lag; discuss dependence/short sample.
Use 31 dated calibration errors per horizon (at least 30 required). Do not pool horizons. No calibration errors used before this registration.
Report all means, raw and Holm p-values; flag practical importance separately (abs(mean)>=500). On final six origins describe direction and size only.
Do not alter settings after freeze. Final block not scored in Stage 2.

The authoritative empirical radii are saved in outputs/calibration/radii.csv. Use the full saved precision for final evaluation.
## Team's final decision

Based on our calibration results, we selected ETS with the point forecast rule for the staffing and bike review decision. This policy had the lowest cost at all three tested cost ratios. It missed one of the six high-demand events and produced five false alarms.

We will keep the selected model forms, threshold, costs, interval methods and Route A settings unchanged during final evaluation. The full-precision empirical radii are stored in `outputs/calibration/radii.csv` and will be used in Stage 3.

The ETS point rule will flag a review whenever the seven-day-ahead point forecast is at or above the threshold calculated at the forecast origin. We will evaluate the frozen policy on the final dates without changing it based on the observed outcomes.