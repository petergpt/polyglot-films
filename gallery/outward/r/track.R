# Rotation is in screen space and positive clockwise.
ease <- function(t,a,b){u <- pmax(0,pmin(1,(t-a)/(b-a)));u*u*(3-2*u)}
cell <- function(f) {
    b <- ease(f,0,39)
    c(.5-.026*b,.5+.051*b,exp(-4.72*(f/46)^2.22),12.3*b)
}
if(identical(commandArgs(trailingOnly=TRUE),"write")){
    for(i in 0:47)cat(paste(sprintf("%.16g",cell(i)),collapse=" "),"\n",sep="")
}
