args <- as.integer(commandArgs(trailingOnly=TRUE))
stopifnot(length(args)==4,!anyNA(args))
W <- args[1]; H <- args[2]; FIRST <- args[3]; COUNT <- args[4]
stopifnot(W>=2,H>=2,FIRST>=0,COUNT>0,FIRST+COUNT<=144)
source("lens.R")
source("field.R")
source("patches.R")
source("track.R")
if(FIRST+COUNT>1){
    source("vault.R")
    source("glass.R")
    source("flight.R")
}
frame <- function(f){
    if(f==0)return(invisible(.Call("blankR",as.integer(4*W*H))))
    set.seed(152)
    ret <- .043*(f-38)
    cam <- camera(c(0,0,ret),aim=c(0,0,ret-1),angle=42.2,bg=mount)
    cx <- -.026*W/H+.057*smooth(f,47,112)
    cy <- -.051+.113*smooth(f,55,127)
    night(cam,f)
    vault(cam,f,cx,cy)
    mask <- if(f<48)aperture(cam,f) else flat
    if(f>=44)flight(cam,f,cx,cy)
    if(f>32 && f<66)ignition(cam,f,cx,cy)
    finish(2.3,.00028,c(3,18,.03),C("#122a77"),0,.02,.493,.68,1.13,1.17,1.58,
           mask=mask,opening=1-smooth(f,38,45))
}
for(i in seq.int(FIRST,length.out=COUNT)){
    t0 <- proc.time()
    frame(i)
    if(nzchar(Sys.getenv("PROFILE")))message(sprintf("f %d   %.3fs CPU   %.3fs wall",i,(proc.time()-t0)[1],(proc.time()-t0)[3]))
}
