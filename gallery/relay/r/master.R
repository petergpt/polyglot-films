# A quiet, smooth end and a centred waveform. No limiter or saturation.
x <- switch(part,music=music(),note=note(),world=world())
g <- smooth(allTime,0,.019)*smooth(allTime,8,7.843)
if(part!="world"){
    start <- if(part=="music")pre else .020
    g <- g*smooth(allTime,start,start+.00047)
}else{
    g <- g*smooth(allTime,pre-.56,pre-.416)*smooth(allTime,pre+6.64,pre+6.57)
}
x <- x*g
x <- x-outer(g,colSums(x)/sum(g))
stopifnot(all(is.finite(x)),all(dim(x)==c(total,2)))
x <- x*switch(part,music=.736,note=.725,world=.71)/max(abs(x))
if(nzchar(Sys.getenv("R_QA"))){
    message(sprintf("%s peak %.5f rms %.5f dc %.8f corr %.3f",part,max(abs(x)),sqrt(mean(x^2)),mean(x),cor(x[,1],x[,2])))
}
st <- file(args[2],"wb")
writeBin(as.integer(round(as.vector(t(x))*32767)),st,size=2L,endian="little")
close(st)
