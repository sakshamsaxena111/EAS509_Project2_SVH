if (!requireNamespace('sandwich',quietly=TRUE)) stop('Install sandwich')
if (system2('git',c('rev-parse','--verify','refs/tags/freeze'),stdout=FALSE,stderr=FALSE)!=0) stop('Freeze first')
if (!file.exists('protocol.md')) stop('Missing protocol')
if (system2('git',c('diff','--quiet','freeze','--','protocol.md','route_A_registration.md','outputs/calibration/route_A_errors.csv','route_A_finish.R'))!=0) stop('Frozen files changed')
x <- read.csv('outputs/calibration/route_A_errors.csv'); x$origin <- as.Date(x$origin)
stopifnot(all(sort(unique(x$horizon))==c(1,3,7)),all(table(x$horizon)==31),all(x$error==x$actual-x$point | abs(x$error-(x$actual-x$point))<1e-7))
a <- do.call(rbind,lapply(c(1,3,7),function(h) {
  z <- x[x$horizon==h,]; z <- z[order(z$origin),]; stopifnot(all(diff(z$origin)==7))
  f <- lm(error~1,data=z); n <- nrow(z); effect <- unname(coef(f)[1]); se <- sqrt(sandwich::NeweyWest(f,lag=2,prewhite=FALSE,adjust=TRUE)[1,1])
  stopifnot(is.finite(se),se>0)
  data.frame(horizon=h,n=n,mean_error=effect,NW_se=se,t=effect/se,p_raw=2*pt(-abs(effect/se),df=n-1),important=abs(effect)>=500)
})); a$p_Holm <- p.adjust(a$p_raw,method='holm'); a$significant <- a$p_Holm<.05
write.csv(a,'outputs/route_A_results.csv',row.names=FALSE); print(a)
