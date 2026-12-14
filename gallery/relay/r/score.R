# A Hundred Eyes, two bars for a plucked harp and a fanned train.
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==2,args[1] %in% c("music","note","world"))
part <- args[1]
sr <- 48000L
total <- 8L*sr
tau <- 2*pi
pre <- .75
span <- 143/24
sec <- function(x) as.integer(round(x*sr))
time <- function(duration) (seq_len(sec(duration))-1L)/sr
allTime <- time(8)
sat <- function(x) pmin(1,pmax(0,x))
smooth <- function(x,a,b){u <- sat((x-a)/(b-a));u*u*(3-2*u)}
bell <- function(x,a,b) exp(-((x-a)/b)^2)
stereo <- function(x,pan=0) cbind(x*sqrt(1-pan),x*sqrt(1+pan))
# All oscillators are synthesised directly at the output sample rate.
# The onset has a finite rise, including the short contact transients.
resonance <- function(n,f,width){
    r <- exp(-pi*width/sr)
    x <- as.numeric(stats::filter(rnorm(n),c(2*r*cos(tau*f/sr),-r*r),method="recursive"))
    x <- c(0,diff(x))
    x/sqrt(mean(x^2)+1e-14)
}
# Avoid copying the eight-second mix each time a short event is added.
mix <- function(voices) {
    l <- numeric(total); r <- numeric(total)
    for(v in voices){
        first <- sec(v$at)
        n <- min(nrow(v$audio),total-first)
        if(n<=0)next
        idx <- first+seq_len(n)
        l[idx] <- l[idx]+v$audio[seq_len(n),1]
        r[idx] <- r[idx]+v$audio[seq_len(n),2]
    }
    cbind(l,r)
}
hit <- function(at,audio)list(at=at,audio=audio)
# Modal synthesis of one pinned string and its coupling to the soundboard.
# The triangular initial shape selects the harmonics of the pluck point.
# The main fundamental is exact. Only the higher modes have stiffness.
pluck <- function(hz,at,gain,pan,point,spread,life,touch){
    duration <- min(8-at,7.9*life)
    t <- time(duration)
    l <- r <- numeric(length(t))
    # Each partial couples differently to the bridge. Faint secondary
    # resonances shimmer after the direct attack has softened.
    for(k in seq_len(min(33L,floor(15200/hz)))){
        f <- k*hz*sqrt(1+(k*k-1)*.000032)
        prominence <- 1+.3*bell(log(f),log(1030),.30)+.38*bell(log(f),log(2830),.24)
        height <- sin(k*pi*point)/(sin(pi*point)*k^1.72)*prominence
        decay <- life/(1+.134*(k-1)^1.31)
        n <- min(length(t),sec(7.5*decay))
        j <- seq_len(n)
        u <- t[j]
        a <- tau*f*u
        if(k>1)a <- a+.36*(k-1)*(1-exp(-u/.012))
        fast <- exp(-u/.068)
        # A narrower, brighter initial displacement relaxes into the fundamental.
        env <- exp(-u/decay)*(1-exp(-u*(271+19*k)))*(1+touch*sqrt(k)*fast)
        env <- env*smooth(u,n/sr,n/sr-.01)
        phase <- .83*sin(3.71*k)+.37*cos(f*.0036)+.031*k
        main <- cos(a+phase)
        # Two polarizations exchange energy through the bridge.
        couple <- .32*(1-exp(-u/.021))*exp(-u*.33)
        cross <- couple*cos(a+phase+.3+tau*(.41+f*.00081)*u)
        wave <- (.94*main+cross)*height*env
        if(k<=4) {
            sympathetic <- (.13+.11*spread)*height*(1-exp(-u/.059))*exp(-u/(decay*1.19))*
                smooth(u,n/sr,n/sr-.12)
            l[j] <- l[j]+sympathetic*cos(a+phase+1.44+tau*1.31*u)
            r[j] <- r[j]+sympathetic*cos(a+phase-.73-tau*1.22*u)
        }
        p <- pan+.079*spread*sin(2.13*k)
        l[j] <- l[j]+wave*sqrt(1-p)
        r[j] <- r[j]+wave*sqrt(1+p)
        # A delayed, weaker return at the bridge spreads the shimmer of the treble.
        if(k>=2){
            echo <- (.014+.041*spread)*height*env*cos(a+phase+f*.00437)
            l[j] <- l[j]+echo
            r[j] <- r[j]-.71*echo
        }
    }
    # A short, unpitched nail release excites three wooden body modes.
    u <- time(min(duration,.216))
    attack <- smooth(u,0,.00088)
    contact <- resonance(length(u),2820+1100*touch,2490)*.116*exp(-u/.0092)+
               resonance(length(u),973,720)*.082*exp(-u/.018)
    wood <- .226*sin(tau*317.1*u)*exp(-u/.032)+.138*sin(tau*619.7*u+.17)*exp(-u/.048)+
            .043*sin(tau*1421*u-.04)*exp(-u/.018)
    transient <- (contact+wood)*attack*smooth(u,.214,.194)
    j <- seq_along(u)
    l[j] <- l[j]+transient*sqrt(1-.68*pan)
    r[j] <- r[j]+transient*sqrt(1+.68*pan)
    hit(at,cbind(l,r)*gain*smooth(t,duration,duration-.084))
}
music <- function(){
    set.seed(5731)
    beat <- c(0,1.5,2,3.5,4,5.5,6,7)
    semitone <- c(0,3,10,12,10,7,5,0)
    # The fingers move closer to the bridge as the fan catches the light.
    velocity <- c(1,.796,.771,.692,.681,.672,.823,.643)
    point <- c(.264,.241,.186,.133,.157,.169,.221,.285)
    pan <- c(-.056,-.157,.174,.324,.202,-.103,-.273,-.139)
    spread <- c(.08,.28,.42,.77,.85,.97,1,.49)
    life <- c(.719,.551,.696,.526,.641,.506,.64,.379)
    touch <- c(.12,.19,.179,.207,.19,.23,.157,.077)
    v <- lapply(seq_along(beat),function(i){
        pluck(440*2^(semitone[i]/12),pre+.75*beat[i],velocity[i],pan[i],
              point[i],spread[i],life[i],touch[i])
    })
    mix(v)
}
note <- function(){
    set.seed(5731)
    mix(list(pluck(293.664768,.02,1,0,.214,.65,1.026,.166)))
}
if(part=="world")source("world.R")
source("master.R")
