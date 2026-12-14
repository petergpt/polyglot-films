# Packing on a Fibonacci sphere, followed by a travelling gust.
source("field.R")
loop <- FALSE
n <- 259L; hairs <- 51L; steps <- 7L
seed <- seq_len(n)
set.seed(821)
lat <- -.934+1.934*(seed-.5)/n
az <- seed*pi*(3-sqrt(5))
rad <- sqrt(1-lat^2)
root <- V(rad*cos(az),lat,rad*sin(az))
stalk <- runif(n,.712,.817)
radius <- runif(n,.113,.172)
orderKey <- runif(n)
grain <- runif(n)
release <- runif(n,4.24,10.11)
rise <- runif(n,-1.49,1.87)
advance <- runif(n,-2.48,2.87)
# Two imperfect swathes on the seed head. Each crosses from the front
# of the sphere over the rim to the back, with an uneven inner boundary.
x <- .982*root[,1]-.19*root[,3]; y <- lat
d <- .778*x+.628*y; m <- .778*y-.628*x
e <- .869*x-.495*y; h2 <- .495*x+.869*y
ragged <- .122*sin(az*3+.8)+.34*(grain-.5)
high <- d>.331+2.17*(m-.177*root[,3]-.023)^2+ragged
low <- e>.631+4.78*(h2+.168*root[,3]+.078)^2+ragged
# A few short inner ranks and edge tufts remain after the flow has passed.
high <- high & !(d<.49 & root[,3]>.43 & m>.123) &
               !(m>.24 & root[,3] < -.23 & grain>.4)
detach <- rep(2,n)
detach[high] <- (.056+.167*(1-d)+.087*(m+.51)+.261*orderKey)[high]
detach[low] <- (.46+.238*(1-e)+.138*(h2+.42)+.301*orderKey)[low]
# A few forerunners and stragglers break the line of each gust.
loose <- !high & !low & x>.07 & grain<.11
detach[loose] <- (.044+.825*orderKey)[loose]
gustAt <- function(t)bell(t,.31,.147)+.87*bell(t,.69,.17)
# Build a local basis per seed. Roaming fibres retain their own azimuth.
h <- rep(seq_len(hairs*n),each=steps)
j <- (h-1L)%/%hairs+1L
u <- rep(seq(0,1,length.out=steps),hairs*n)
sweep <- tau*(h-.5)/hairs+runif(n*hairs,-.047,.047)[h]+.17*j
off <- runif(n*hairs,.81,1.2)[h]
shade <- runif(n*hairs,.43,1.36)[h]
green <- material(list(lamp(c(.56,.76,-.88),"#ffd694",1.8,47,1.54),
                       lamp(c(-.61,-.16,.33),"#e0f1ab",.57,53,.47)),
                  c(.18,.13,.11),.46,1,.44,.89,.28,"#ffd080")
skin <- material(list(lamp(c(.67,.73,.031),"#ffe4a0",1.38,53,.64),
                      lamp(c(.38,.17,-.89),"#ffa46c",2.12,31,.77)),
                 .11,.45,.67,.37,1,.39,"#ffcb90")
ambience <- sky("#030807","#202c26",list(glow(.63,.47,.33,.284,"#ffb555",1.1),
            glow(-.61,.261,.24,.24,"#345b5a",.41),glow(.13,.044,.24,.51,"#b96425",.119,-.23),
            glow(-.22,-.41,.61,.12,"#7d7d35",.23)))
meadow <- function(cam,t){
    n <- 135; w <- 19
    k <- rep(1:n,each=w)
    x <- runif(n,-.97,.97); sway <- runif(n,-.13,.071)
    y <- runif(n,-.48,.057); depth <- runif(n,6.5,11.13)
    u <- rep(seq(0,1,length.out=w),n)
    p <- place(cam,x[k]+sway[k]*u+.09*sin(8*x[k]+3*t)*u^2, -.68+(.68+y[k])*u,depth[k])
    dye <- mix(C("#0d2b1e"),C("#bc8a3a"),runif(n)^2)
    lines3(p,(.005+.032*(1-u))*depth[k]/cam$fl,dye[k,]*.068,w,blend=1)
    n <- 490
    x <- runif(n,-.94,.96); y <- runif(n,-.57,.58); z <- runif(n,7,12)
    p <- place(cam,x-.046*t*z*.31,y+.023*sin(z+4*t),z)
    light <- mix(C("#759745"),C("#ffc76b"),sat(.58+x))
    dots(p,runif(n,.003,.041)*z/cam$fl,light*(.006+.29*runif(n)^4),blend=2)
    n <- 2510
    p <- V(runif(n,-2.9,2.7),runif(n,-1.7,1.64),runif(n,-3.1,2.54))
    p[,1] <- p[,1]+t*.41; p[,2] <- p[,2]+.13*sin(t*4+p[,1]*5)
    dots(p,runif(n,.001,.013),mix(C("#ffe568"),C("#fffadc"),runif(n))*(.9*runif(n)^6),blend=1)
}
frame <- function(t){
    w <- smooth(t,.12,.91)
    cam <- camera(c(.31*w,-.09+.16*t,4.27-.19*w),aim=c(.06+.17*w,.03,0),angle=34.7,
                  roll=.028*sin(t*5),bg=ambience)
    meadow(cam,t)
    gust <- gustAt(t)
    hub <- c(-.62+.179*gust+.025*sin(11*t),.062-.043*gust,-.068)
    b <- seq(.001,1,length.out=126)
    stem <- add(V(-.27*(1-b)^2+.121*sin(3*pi*b/2)*(1-b)-.136*gust*(1-b),-1.93*(1-b),-.25*(1-b)),hub)
    lines3(stem,.054-.017*b,C("#66813e"),mat=green)
    dots(matrix(hub,nrow=1),.173,C("#9a6032"),skin)

    # Capture each foot and canopy at the instant of release.
    # The head keeps bending under the wind. Loose seeds are independent.
    age <- pmax(0,t-detach)
    # Carry the velocity of the bending plant briefly into free flight.
    born <- pmin(t,detach)+.038*(1-exp(-age/.038))
    g <- gustAt(born)
    initial <- RZ(root,-.072*g)
    centres <- V(-.62+.179*g+.025*sin(11*born),.062-.043*g,rep(-.068,n))
    seats <- RZ(root,-.072*(gust-gustAt(0)))
    dots(add(seats*.171,hub),.0152,mix(C("#ad7938"),C("#fff2c1"),.36+.31*sin(13*az)),skin)
    wind <- .074*sin(10*born+8*lat)+.084*g
    a0 <- unit(initial+V(wind,0,0))
    rest <- centres+initial*.154
    lift <- smooth(age,0,.15+.054*(1-lat))
    glide <- age*smooth(age,0,.081)
    catch <- smooth(age,0,.118)
    # The wind first carries the parachute. Its suspended fruit swings down
    # underneath, preserving the full length of each silk stalk.
    drift <- V(release*glide+.128*catch,
               rise*glide+.145*sin(8*age+az)*catch+(.165-.104*lat+.155*sin(az*3))*lift,
               advance*glide+.127*initial[,3]*catch)
    direction <- V(.265+.58*sin(12*t+az)+.362*sin(9*age+4*az),rep(1,n),.401*cos(9*age+az))
    a1 <- unit(direction)
    angle <- acos(pmin(1,pmax(-1,rowSums(a0*a1))))
    axis <- unit(a0*sin(angle*(1-lift))+a1*sin(angle*lift))
    p <- rest+(a0-axis)*stalk+drift
    tip <- p+axis*stalk
    # Achenes and the pale supporting beaks.
    point <- p+axis*(.115+.018*sin(az))
    tone <- mix(C("#68301b"),C("#d4994d"),sat(.51+.5*axis[,2]))
    jSeed <- rep(seed,each=11)
    s <- rep(seq(0,1,length.out=11),n)
    pod <- p[jSeed,]*(1-s)+point[jSeed,]*s
    peak <- (.003+.012*sin(pi*s)^.8)*(1-.24*s)
    lines3(pod,peak,tone[jSeed,]*(.64+.81*s),11,skin)
    for(joint in seq(0,tau,length.out=6)[-1]){
        width <- unit(cross(axis,c(1,0,0)))
        edge <- width*cos(joint)+cross(axis,width)*sin(joint)
        lines3(pod+edge[jSeed,]*peak,.0016,tone[jSeed,]*1.2,11,skin)
    }
    segments3(point,tip,pair(rep(.0037,n),rep(.0019,n)),mix(C("#ae7853"),C("#f9e6ce"),.5+.48*axis[,1]))
    dots(tip,.0063,C("#ffebcc")*1.48)
    # The parachutes are three-dimensional, concave, slightly untidy bells.
    # Minimal rotation carries each parachute's fibre pattern with the shaft.
    base <- unit(cross(a0,c(.25,.06,1)))
    dir <- unit(base-(a0+axis)*(rowSums(base*axis)/pmax(1e-8,1+rowSums(a0*axis))))
    right <- cross(axis,dir)
    phi <- sweep+.16*sin(2*az[j]+8*t)*u
    r <- u*radius[j]*off
    offset <- r*(.247+.13*sin(sweep*3)+.27*lift[j]+.09*sin(u*pi+az[j]))
    fiber <- tip[j,]+dir[j,]*(cos(phi)*r)+right[j,]*(sin(phi)*r)+axis[j,]*offset
    fiber[,1] <- fiber[,1]+.018*u^2*(.75+gust)
    cream <- mix(C("#dbbb84"),C("#fff7ee"),.52+.41*u)
    rim <- .36+1.15*(1-abs(axis[j,3]))^2+.7*sat(axis[j,2])+.27*axis[j,1]
    shine <- (.43+.77*u)*shade*rim
    lines3(fiber,.00155*(1-.41*u)*off,cream*shine,steps)
    k <- which(u==1)
    dots(fiber[k,],.0017*off[k],cream[k,]*shine[k]*2.4,blend=1)
    finish(3.9-.18*w,.009,c(4.32,8,.12),C("#b48952"),.38,.014,.52,.69,1.14,1.17,1.41)
}
