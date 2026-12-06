args <- commandArgs(trailingOnly = TRUE)
if (!length(args) || !args[1] %in% c('select','calibrate')) stop('Use select or calibrate')
mode <- args[1]
if (!requireNamespace('forecast', quietly = TRUE)) stop('Install forecast first')
D <- as.Date
train_end <- D('2011-11-06'); select_end <- D('2012-01-29'); cal_end <- D('2012-09-09')
multiplier <- 1.25; r <- 250/60; horizons <- 1:14; route_h <- c(1,3,7)
models <- c('Seasonal naive','SARIMA','ETS')
read_counts <- function(path, n) {
  x <- read.csv(path, nrows=n, stringsAsFactors=FALSE)
  stopifnot(all(c('dteday','cnt') %in% names(x)))
  x <- x[,c('dteday','cnt')]; x$dteday <- D(x$dteday)
  stopifnot(nrow(x)==n, all(x$dteday==seq(D('2011-01-01'),by='day',length.out=n)),
            is.numeric(x$cnt), all(is.finite(x$cnt)), all(x$cnt>=0))
  x
}
origins <- function(start,end) seq(D(start)-1,D(end)-14,by='7 days')
sel_o <- origins('2011-11-07','2012-01-29'); cal_o <- origins('2012-01-30','2012-09-09')
stopifnot(length(sel_o)==11,length(cal_o)==31,length(origins('2012-09-10','2012-10-28'))==6)
sel <- read_counts('data/train_selection.csv',394)
series <- function(x,o) ts(x$cnt[x$dteday<=o],frequency=7)
threshold <- function(x,o) multiplier*median(tail(x$cnt[x$dteday<=o & as.POSIXlt(x$dteday)$wday==0],8))
choose_forms <- function(y) {
  a <- forecast::auto.arima(y, seasonal=TRUE,D=1,stepwise=FALSE,approximation=FALSE,
                            max.p=3,max.q=3,max.P=1,max.Q=1,max.order=5)
  e <- forecast::ets(y,model='AZZ',allow.multiplicative.trend=FALSE)
  ord <- forecast::arimaorder(a)
  stopifnot(length(ord)>=6)
  parts <- trimws(strsplit(sub('^ETS\\((.*)\\)$','\\1',e$method),',',fixed=TRUE)[[1]])
  stopifnot(length(parts)==3)
  list(arima=list(order=as.integer(ord[1:3]),seasonal=as.integer(ord[4:6]),
                  mean='intercept' %in% names(coef(a)),drift='drift' %in% names(coef(a))),
       ets=list(model=paste0(substr(parts,1,1),collapse=''),damped=grepl('d',parts[2],fixed=TRUE),label=e$method))
}
fit_model <- function(y,m,forms) {
  if (m=='Seasonal naive') return(forecast::snaive(y,h=14,level=90))
  if (m=='SARIMA') {
    f <- forms$arima
    a <- forecast::Arima(y,order=f$order,seasonal=list(order=f$seasonal,period=7),
                         include.mean=f$mean,include.drift=f$drift,method='ML')
  } else {
    f <- forms$ets
    a <- forecast::ets(y,model=f$model,damped=f$damped,allow.multiplicative.trend=FALSE)
  }
  forecast::forecast(a,h=14,level=90)
}
rolling <- function(x,os,ms,forms) {
  ans <- list(); i <- 0L
  for (j in seq_along(os)) {
    o <- os[j]; y <- series(x,o); target <- o+horizons
    stopifnot(max(x$dteday[x$dteday<=o])==o, all(target %in% x$dteday))
    for (m in ms) {
      f <- fit_model(y,m,forms); i <- i+1L
      ans[[i]] <- data.frame(series='UCI bike cnt',origin=o,target=target,horizon=horizons,
                            actual=x$cnt[match(target,x$dteday)],model=m,point=as.numeric(f$mean),
                            interval_method='model-based',lower=as.numeric(f$lower[,1]),upper=as.numeric(f$upper[,1]),
                            threshold=ifelse(horizons==7,threshold(x,o),NA_real_))
    }
  }
  z <- do.call(rbind,ans); z$error <- z$actual-z$point
  stopifnot(nrow(z)==length(os)*length(ms)*14,!anyDuplicated(z[c('origin','horizon','model')]),
            all(is.finite(z$error)),all(is.finite(z$lower)),all(is.finite(z$upper)),all(z$lower<=z$upper))
  z
}
metrics <- function(z,by_horizon=FALSE) {
  group <- if(by_horizon) interaction(z$model,z$horizon,drop=TRUE) else z$model
  do.call(rbind,lapply(split(z,group),function(x) {
    out <- data.frame(model=x$model[1],n=nrow(x),MAE=mean(abs(x$error)),RMSE=sqrt(mean(x$error^2)))
    if(by_horizon) out$horizon <- x$horizon[1]
    out
  }))
}
write_table <- function(x,path) write.csv(x,path,row.names=FALSE)
form_text <- function(f) c(paste0('SARIMA(',paste(f$arima$order,collapse=','),')(',paste(f$arima$seasonal,collapse=','),')[7]; mean=',f$arima$mean,'; drift=',f$arima$drift),paste0(f$ets$label,'; damped=',f$ets$damped))
registration <- function(ch) c('# Route A registration - Team SVH',
  paste('Challenger:',ch), 'Selection metric: MAE over all 154 origin-horizon forecasts; ties use SARIMA.',
  'Three two-sided tests, challenger only: H0 mean(actual - forecast) = 0 separately at h=1,3,7.',
  'Positive signed error means underforecasting. Monday, Wednesday and Sunday targets respectively.',
  'Familywise alpha=0.05; Holm adjustment across all three raw p-values.',
  'The practical bias tolerance is 500 rentals, measured as the absolute value of the mean signed forecast error.',
  'Method: intercept-only regression, Newey-West HAC standard error, lag 2 weekly origins, prewhite=FALSE, adjust=TRUE; t reference df=n-1. Fixed lag; discuss dependence/short sample.',
  'Use 31 dated calibration errors per horizon (at least 30 required). Do not pool horizons. No calibration errors used before this registration.',
  'Report all means, raw and Holm p-values; flag practical importance separately (abs(mean)>=500). On final six origins describe direction and size only.',
  'Update rule: expanding history through origin; keep training-chosen ARIMA orders and ETS form; re-estimate coefficients at each origin. No future weather or counts.',
  'Replay bound: model-based 90% intervals for both models. Choose policy by minimum cost at r=250/60; ties: fewer misses, fewer false alarms, then order of table.',
  'Route A registration, selection results and model specifications are committed before calibration begins.')
if (mode=='select') {
  out <- 'outputs/selection'; dir.create(out,recursive=TRUE,showWarnings=FALSE)
  forms <- choose_forms(series(sel,train_end)); saveRDS(forms,file.path(out,'model_forms.rds'))
  z <- rolling(sel,sel_o,models,forms); m <- metrics(z); h <- metrics(z,TRUE)
  stopifnot(all(m$n==154),all(h$n==11),abs(m$MAE[m$model=='Seasonal naive']-941.18181818)<1e-6)
  chs <- m[m$model!='Seasonal naive',]; chs <- chs[order(chs$MAE,match(chs$model,c('SARIMA','ETS'))),]; ch <- chs$model[1]
  write_table(z,file.path(out,'forecasts.csv')); write_table(m,file.path(out,'overall_scores.csv')); write_table(h[order(h$horizon,h$model),],file.path(out,'horizon_scores.csv'))
  writeLines(form_text(forms),file.path(out,'model_forms.txt')); writeLines(ch,file.path(out,'challenger.txt'))
  y <- series(sel,train_end)
  png(file.path(out,'residual_acf.png'),width=1200,height=440,res=130); par(mfrow=c(1,3),mar=c(4,4,3,1))
  for (nm in models) { f <- fit_model(y,nm,forms); acf(na.omit(as.numeric(f$residuals)),lag.max=21,main=nm) }; dev.off()
  png(file.path(out,'horizon_mae.png'),width=850,height=480,res=120)
  mat <- sapply(models,function(nm) { a <- h[h$model==nm,]; a$MAE[match(1:14,a$horizon)] })
  matplot(1:14,mat,type='b',pch=1:3,lty=1:3,col=1:3,xlab='Horizon (days)',ylab='MAE (rentals)'); legend('topleft',models,col=1:3,lty=1:3,pch=1:3,bty='n'); dev.off()
  t0 <- D('2012-01-08'); ss <- sel[sel$dteday<=t0 & as.POSIXlt(sel$dteday)$wday==0,]; ss <- tail(ss,8)
  stopifnot(median(ss$cnt)==2907,tail(ss$cnt,1)==3425,sel$cnt[sel$dteday==D('2012-01-15')]==2311)
  write_table(ss,file.path(out,'trace_eight_sundays.csv'))
  write_table(data.frame(origin=t0,target=t0+7,forecast=3425,actual=2311,median=2907,multiplier=c(1.15,1.25),threshold=c(1.15,1.25)*2907,flag=c(TRUE,FALSE),event=FALSE),file.path(out,'trace.csv'))
  writeLines(registration(ch),'route_A_registration.md')
  capture.output(sessionInfo(),file=file.path(out,'session_info.txt'))
  writeLines(c('# Video model comparison (selection only)',paste('Best challenger:',ch),paste(capture.output(print(m,row.names=FALSE)),collapse='\n'),paste('Forms:',paste(form_text(forms),collapse='; ')), 'Use horizon_mae.png and residual_acf.png. Discuss actual residual spikes rather than claiming white noise.'),file.path(out,'video_results.md'))
  print(m)
  cat("Selected challenger:", ch, "\n")
  cat("Selection complete. Route A registration pending.\n")
  
} else {
  files <- c(
    'route_A_registration.md',
    'stage2.R',
    'outputs/selection/model_forms.rds',
    'outputs/selection/challenger.txt',
    'outputs/selection/overall_scores.csv',
    'data/train_selection.csv'
  )
  for (p in files) {
    if (!file.exists(p)) stop('Missing selection/registration file: ',p)
    if (system2('git',c('ls-files','--error-unmatch',p),stdout=FALSE,stderr=FALSE)!=0) stop('Commit first: ',p)
    if (system2('git',c('diff','--quiet','HEAD','--',p))!=0) stop('Commit changes first: ',p)
  }
  commit <- system2('git',c('log','-1','--format=%H','--','route_A_registration.md'),stdout=TRUE)
  stopifnot(length(commit)==1,nchar(commit)==40)
  ch <- readLines('outputs/selection/challenger.txt',warn=FALSE)[1]; stopifnot(ch %in% c('SARIMA','ETS'))
  stopifnot(identical(readLines('route_A_registration.md',warn=FALSE),registration(ch)))
  forms <- readRDS('outputs/selection/model_forms.rds')
  if (length(args)>=2) { path <- args[2] } else {
    td <- tempfile(); dir.create(td); zpath <- file.path(td,'bike.zip')
    download.file('https://archive.ics.uci.edu/static/public/275/bike+sharing+dataset.zip',zpath,mode='wb')
    unzip(zpath,files='day.csv',exdir=td); path <- file.path(td,'day.csv')
  }
  dev <- read_counts(path,618); stopifnot(all(dev$dteday[1:394]==sel$dteday),all(dev$cnt[1:394]==sel$cnt))
  out <- 'outputs/calibration'; dir.create(out,recursive=TRUE,showWarnings=FALSE)
  write_table(dev,'data/development.csv')
  ms <- c('Seasonal naive',ch); z <- rolling(dev,cal_o,ms,forms)
  write_table(z,file.path(out,'forecasts_model_based.csv'))
  qtab <- do.call(rbind,lapply(split(z,interaction(z$model,z$horizon,drop=TRUE)),function(a) {
    n <- nrow(a); k <- ceiling(.90*(n+1)); stopifnot(n==31,k==29,k<=n)
    data.frame(model=a$model[1],horizon=a$horizon[1],n=n,k=k,radius=sort(abs(a$error))[k])
  })); qtab <- qtab[order(qtab$model,qtab$horizon),]; write_table(qtab,file.path(out,'radii.csv'))
  emp <- merge(z,qtab[,c('model','horizon','radius')],by=c('model','horizon'),sort=FALSE)
  emp$interval_method <- 'empirical'; emp$lower <- emp$point-emp$radius; emp$upper <- emp$point+emp$radius
  emp <- emp[order(emp$model,emp$origin,emp$horizon),]; write_table(emp,file.path(out,'forecasts_empirical.csv'))
  all_i <- rbind(z,emp[,names(z)])
  sums <- do.call(rbind,lapply(split(all_i,interaction(all_i$model,all_i$interval_method,drop=TRUE)),function(a) data.frame(model=a$model[1],interval_method=a$interval_method[1],n=nrow(a),covered=sum(a$actual>=a$lower & a$actual<=a$upper),mean_width=mean(a$upper-a$lower),calibration_only=TRUE)))
  write_table(sums,file.path(out,'interval_summary_in_sample.csv'))
  lead <- z[z$horizon==7,]; b <- lead[lead$model==ms[1],]; a <- lead[lead$model==ms[2],]; b <- b[order(b$origin),]; a <- a[order(a$origin),]
  stopifnot(nrow(b)==31,nrow(a)==31,all(b$origin==a$origin),all(b$actual==a$actual),all(b$threshold==a$threshold))
  event <- b$actual>=b$threshold; N <- length(event); E <- sum(event)
  flags <- list(b$point>=b$threshold,b$upper>=b$threshold,a$point>=a$threshold,a$upper>=a$threshold,rep(TRUE,N),rep(FALSE,N))
  names(flags) <- c('Seasonal naive / point','Seasonal naive / upper',paste(ch,'/ point'),paste(ch,'/ upper'),'Always flag','Never flag')
  replay <- do.call(rbind,lapply(seq_along(flags),function(i) { flag <- flags[[i]]; miss <- sum(event & !flag); fa <- sum(!event & flag); data.frame(policy=names(flags)[i],N=N,E=E,misses=miss,false_alarms=fa,cost_half=r/2*miss+fa,cost_base=r*miss+fa,cost_double=2*r*miss+fa) }))
  stopifnot(replay$false_alarms[5]==N-E,replay$misses[6]==E)
  winner <- replay$policy[order(replay$cost_base,replay$misses,replay$false_alarms,seq_len(nrow(replay)))][1]
  write_table(replay,file.path(out,'replay.csv'))
  actions <- data.frame(origin=b$origin,target=b$target,actual=b$actual,threshold=b$threshold,event=event)
  for (i in seq_along(flags)) actions[[names(flags)[i]]] <- flags[[i]]
  write_table(actions,file.path(out,'actions.csv'))
  re <- z[z$model==ch & z$horizon %in% route_h,c('origin','target','horizon','actual','point','error')]; re <- re[order(re$horizon,re$origin),]
  stopifnot(all(table(re$horizon)==31)); write_table(re,file.path(out,'route_A_errors.csv'))
  capture.output(sessionInfo(),file=file.path(out,'session_info.txt'))
  rad_lines <- apply(qtab,1,function(v) paste(v,collapse=' | '))
  writeLines(c('# Stage 2 protocol - Team SVH',paste('Route registration commit:',commit),paste('Prepared:',Sys.Date()),
    paste('Finalists: Seasonal naive and',ch),paste('Training-selected forms:',paste(form_text(forms),collapse='; ')),
    'Selection: Nov 7 2011-Jan 29 2012; calibration: Jan 30-Sep 9 2012; final: Sep 10-Oct 28 2012 inclusive.',
    'Final origins: Sep 9,16,23,30 and Oct 7,14 2012. Forecast 14 days; action horizon 7.',
    'Update: expanding available history, re-estimate coefficients at each Sunday origin with fixed forms. Use only cnt through origin.',
    'Action: staffing/bike review by Monday noon for next Sunday if selected policy flags.',
    'Event: actual >= 1.25 times median of last eight observed Sundays at issue time.',
    'Costs: 250 miss, 60 false alarm; normalized r=250/60, compare r/2,r,2r. Minimum base cost; ties by fewer misses, fewer false alarms, then table order.',
    paste('Calibration decisions:',N,'; events:',E),paste('Preferred policy:',winner),
    'Bound replay uses model-based 90% upper endpoints for both models. Also score both model-based and empirical 90% intervals in Stage 3.',
    'Empirical intervals: point +/- fixed q; one radius per model and horizon, no pooling, n=31, k=29. No truncation. Radii in rentals below.',
    'Model | Horizon | n | k | Radius','--- | --- | --- | --- | ---',rad_lines,
    registration(ch)[3:10], 'Do not alter settings after freeze. Final block not scored in Stage 2.'),'protocol.md')
  print(replay); cat('Preferred policy:',winner,'\nReview protocol.md and commit/tag freeze before final evaluation.\n')
}
