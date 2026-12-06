# Video model comparison (selection only)
Best challenger: ETS
          model   n      MAE      RMSE
            ETS 154 746.1715  977.8697
         SARIMA 154 918.5162 1176.5213
 Seasonal naive 154 941.1818 1224.8451
Forms: SARIMA(2,0,0)(0,1,1)[7]; mean=FALSE; drift=TRUE; ETS(A,N,N); damped=FALSE
Use horizon_mae.png and residual_acf.png. Discuss actual residual spikes rather than claiming white noise.
