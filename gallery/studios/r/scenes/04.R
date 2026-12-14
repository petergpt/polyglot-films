# A travelling fold. The same parameter can map to three different heights
# at one abscissa, so water from the lip can hang above the barrel.
source("field.R")
loop <- FALSE
uCurve <- c(0,.11,.22,.31,.38,.43,.477,.50,.524,.565,.62,.69,.755,.825,.92,1)
xCurve <- c(-10,-4.9,-2.63,-1.28,-.12,.49,.89,.97,.89,.64,.03,-.47,-.26,.54,2.75,7.26)
yCurve <- c(.1,.21,.61,1.72,2.29,2.19,1.84,1.49,1.36,1.57,1.72,1.13,.44,.11,.02,.15)
front <- splinefun(uCurve,xCurve,method="natural")
surf <- splinefun(uCurve,yCurve,method="natural")
swatch <- c("#020d22","#052d56","#00658d","#00a9ad","#58d9ca","#dfefce","#fff6de")
water <- material(list(lamp(c(-.72,.82,-.29),"#fbdfbf",1.24,31,2.82),
                        lamp(c(.47,.59,.16),"#6adfff",.61,27,.81),
                        lamp(c(.62,-.37,-.61),"#204082",.57,37,.11)),
                  base=c(.05,.18,.26),metal=.81,roughness=.32,spec=.86,diffuse=.69,edge=.024,
                  edgeColor="#97f1e3",shine=5,detail=function(n,r){
                      dye(C("#57c6e3"),.24*sat(1.1*r[,2])^7)+dye(C("#c86a99"),1.04*bell(r[,2],.28,.097)*smooth(r[,1],-.15,.47))
                  })
clouds <- function(t) sky("#7584b6","#120c26",list(glow(.5,.126,.33,.22,"#ff5e67",.91,-.1),
                                              glow(.29,.05,.77,.18,"#ff8850",.47,-.1)),res=244,
   filter=function(x,y,c) {
       y <- y+(-.096+.127*t)*x+.048*t
       x <- x-.041*t
       s <- y*14+noise2(2*x,4*y)
       f <- .86*noise2(3*x,s)+.46*noise2(6*x,2*s)+.27*noise2(12*x,3*s)+.16*noise2(25*x,7.1*s)
       c*(1-.85*smooth(f,-.4,.33))+dye(C("#ff7f95"),.18*bell(y,.17,.19)*bell(f,-.35,.13))+dye(C("#fd8e68"),.41*bell(y,-.047,.089))
   })
ocean <- function(q,z,t,details=TRUE){
    phase <- t-.156*z+.053*sin(1.67*z)+.021*sin(4.13*z+3*t)
    fold <- smooth(phase,-.13,.365)*smooth(z,-10,-6)
    crash <- smooth(phase,.43,1.16)
    motion <- .34*sin(.78*z+.42)+.037*cos(8*z+t*4)+1.69*(t-.5)
    x <- motion+front(q)*fold+((q-.55)*7.32+(q-.56)^3*42)*(1-fold)
    lip <- bell(q,.513,.075)
    x <- x+.64*crash*lip-1.68*smooth(z,-.45,3.46)+sign(q-.5)*pmax(0,abs(q-.5)-.442)^4*3400000
    h <- surf(q)*fold+(1-fold)*(.06+1.16*bell(q,.53,.208))
    h <- h*(.90+.11*cos(1.41*z-.9)+.036*sin(8*z+t*3)-.17*crash)
    h <- (h-1.32*crash*lip)*(.042+.958*smooth(z,3.16,.16))+.036*sin(7.8*z+t*5+q*19)+.022*cos(147*q+3*z+t*14)
    if(details){
        # Fine capillaries on the incline and lobes of foam along the lip.
        s <- .027*noise2(23*q+2*t,7*z)+.014*noise2(48*q+4*t,12*z)
        w <- .038*noise2(32*q+3*t,2*z+2*t)
        h <- h+s+.9*w*(1+3*lip)+.007*sin(93*z+11*t+7*q)
        x <- x+s*.26+lip*.051*sin(26*z+36*q+t*9)
    }
    V(x,h*smooth(z,-17,-6),z)
}
frame <- function(t){
    cameraPath <- c(.50+.77*t,.94+.115*cos(5*t),5.29+.49*t)
    cam <- camera(cameraPath,c(-.34+1.55*t,1.15,-.72-.43*t),angle=30.8,roll=-.096+.127*t,
                  bg=clouds(t),near=.31)
    # A headland seen through salt haze sits well beyond the curling face.
    horizon <- seq(-45,44,length.out=1730)
    hh <- .18+2.27*bell(horizon,18.4,8.7)+1.71*bell(horizon,29,6.7)+.57*terrain(horizon,.33,449,7,.56)
    hh <- pmax(.028,hh)
    grid3(V(rep(horizon,2),c(hh,rep(-.6,length(hh))),-41),length(hh),
          rbind(dye(C("#382647"),.86+hh*.1),dye(C("#b35c8e"),rep(.82,length(hh)))))
    n <- 330; m <- 446
    z <- rep(rev(c(seq(-58,-11,length.out=13),seq(-10.5,-3.12,length.out=110),seq(-3.1,5,length.out=m-123))),each=n)
    q <- rep(seq(0,1,length.out=n),m)
    pos <- ocean(q,z,t)
    h <- pos[,2]
    time <- t-.156*z+.053*sin(1.67*z)
    f <- noise2(z*3.21+q*2.41,32*q+t*4)+.44*noise2(z*8.23,131*q+t*6)
    striae <- .08*sin(32*z+5*sin(18*q+t*8))+.056*cos(10*z+40*q+t*8)+.15*f
    foam <- smooth(f+.47*noise2(z*1.3,34*q),.16,.76)*bell(q,.496,.082)*smooth(time,-.22,.18)
    g <- .145+.237*h+.75*striae+foam-.309*bell(q,.694,.093)
    hue <- ramp(swatch,g)+dye(C("#007584"),.7*bell(q,.63,.054))
    grid3(pos,n,hue,water)
    # The strokes follow the third dimension of the water sheet.
    j <- as.vector(outer((0:(m-1))*n,seq(82,216,by=1),"+"))
    light <- (.048+.93*sat(f[j]+cos(218*q[j]+13*t))) * bell(q[j],.446,.17)*smooth(time[j],-.21,.17)
    lines3(pos[j,],.0019+.0039*light,dye(C("#52e7f8"),light),m,blend=1)
    # Bubbles entrained in the face of the wave, offset from the skin.
    b <- 15100
    fq <- runif(b,.309,.594); fz <- runif(b,-4.9,2.49)
    uo <- ocean(fq,fz,t,TRUE)
    uo[,2] <- uo[,2]+runif(b,-.005,.033)
    droplets <- runif(b,.001,.007)*smooth(t-.156*fz,-.24,.097)
    dots(uo,droplets,dye(C("#bbe9ee"),runif(b,.21,1.53)),blend=1)
    # Fine filaments are advected up the wall of the wave.
    n <- 26; k <- 1850
    zz <- rep(runif(k,-6,3.1),each=n); run <- rep(seq(0,1,length.out=n),k)
    u <- rep(runif(k),each=n)
    phase <- frac(u-.42*t)
    y <- .556+.374*phase+run*.074
    z <- zz+.037*sin(run*2.5+11*zz+t*6)+.032*sin(33*y+zz*3+8*t)
    p <- ocean(y,z,t,FALSE)
    light <- sin(pi*phase)^2*sin(pi*run)^.61*(.27+.78*rep(runif(k),each=n))
    lines3(p,.0039,dye(C("#9dfcf0"),light),n,blend=1)
    # Plumes thrown up from the lip, each with its own release and fall.
    k <- 64000
    age <- frac(runif(k)+t*1.97)
    z <- runif(k,-6,3.4); q <- .45+runif(k,0,.112)
    tt <- t-age*.31
    launch <- ocean(q,z,tt,FALSE)
    air <- launch+V(age*runif(k,-.5,1.37),age*runif(k,.1,1.81)-age^2*1.45,age*runif(k,-.49,.49))
    size <- (.001+.013*runif(k)^4)*(1-age^.74)*smooth(t-.156*z,-.23,.17)
    color <- mix(C("#1c84b9"),C("#abffe2"),runif(k,.23,1))*runif(k,.84,3.17)
    dots(air,size,color)
    # Collisions with the trough seed an outward sheet of spray.
    n <- 19100
    zz <- runif(n,-5.45,3.1)
    s <- t-.156*zz
    dt <- frac(runif(n)+2.86*t)
    origin <- ocean(rep(.5,n),zz,t-.11*dt,FALSE)
    p <- origin+V(runif(n,-.12,1.41)*dt,runif(n,0,1.91)*dt-2.02*dt^2,runif(n,-.36,.49)*dt)
    p[,2] <- p[,2]-.18
    rr <- runif(n,.002,.022)*smooth(s,.47,.74)*sin(pi*dt)^.4
    dots(p,rr,mix(C("#84bfd0"),C("#dfefdf"),runif(n)),blend=1)
    finish(5.35,.0012,c(6.2,33,.52),C("#73476f"),.67,.014,.72,.78,1.04,1.12,1.38)
}
