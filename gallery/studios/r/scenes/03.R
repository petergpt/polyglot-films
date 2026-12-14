# Phyllotaxis. A golden-angle arrangement of curled, fluted silk petals.
source("patches.R")
source("field.R")
loop <- FALSE
golden <- pi*(3-sqrt(5))
n <- 182
g <- topology(31,19,n)
k <- g$obj
u <- g$u; v <- g$v*2-1
q <- sqrt((k-.5)/n)
th <- k*golden
set.seed(241)
skew <- rnorm(n)[k]
shade <- runif(n,.87,1.22)[k]
lampHouse <- list(lamp(c(-1,.65,.53),"#fff4d9",1.7,12,.25),
                  lamp(c(.12,.94,-.55),"#ffd4be",1.26,21,.14),
                  lamp(c(.51,.33,.58),"#ffcfdf",.47,34,.13),
                  lamp(c(-.97,-.38,-.82),"#ffe0a0",.83,48,.22))
satin <- material(lampHouse,C("#a26774"),.72,1.3,.47,1.05,.044,"#ffc38c",3)
pearl <- material(lampHouse,.68,.07,.29,25,.22,.21,"#fffee8",detail=function(n,r){
    s <- 4.2*bell(n[,1],-.43,.121)*bell(n[,2],.42,.11)+
        1.73*bell(n[,3],.59,.16)*smooth(n[,1]-n[,2],.35,1.06)
    dye(C("#ffebcd"),s)
})
nectar <- material(lampHouse,.11,.53,1.64,2.2,.85,.12,"#ffe8a7")
leaves <- topology(33,15,10)
aqua <- function(cam,t){
    n <- 680; x <- runif(n,-.97,.97); y <- runif(n,-.61,.63); z <- runif(n,6,15)
    r <- runif(n)^3*.064+.002
    intensity <- runif(n)^3*sat(-x+.36)^1.5
    c <- mix(C("#6e9036"),C("#f7ffbc"),runif(n))
    dots(place(cam,x-.1*t,y+.02*sin(7*x+t*2),z+5),r*z/cam$fl,c*(.66*intensity),blend=1)
}
frame <- function(t){
    w <- smooth(t,0,1); a <- .75*t+.07*sin(pi*t)
    e <- 3.21+4.64*w
    bg <- sky("#020316","#041114",list(glow(-.62,.46,.39,.43,"#8fcd9c",.27),
                  glow(.72,.17,.21,.69,"#048488",.29,-.26),glow(-.2,-.27,.68,.62,"#183831",.39)))
    eye <- c(-1.63+2.14*t,-2.42+1.12*w,e)
    cam <- camera(eye,aim=c(0,0,.91-.52*w),
                  angle=37.5+1.9*(1-w)+7.4*sin(pi*t)^2,roll=-.22+.43*t,bg=bg,offset=c(.514,.48+.023*(1-w)^3-.051*bell(t,.38,.21)))
    shadow(cam,c(-.81,.59,.58),size=4.65,strength=.6,bias=1.4,softness=6.7)
    aqua(cam,t)
    # Pointed sepals cup the base, then tip out of the way.
    s <- leaves$u; vLeaf <- leaves$v*2-1; b <- tau*leaves$obj/10
    ds <- .025+(1.18+.42*w)*s
    side <- sin(pi*s)^.74*vLeaf*.27*(.97+.03*sin(59*s))
    h <- -.21+.51*sin(s*pi)-.22*w*s+.14*s^2*cos(3*b)+.14*abs(vLeaf)*sin(pi*s)+.025*sin(22*s+b)*vLeaf
    leaf <- V(ds*cos(b)+side*sin(b),ds*sin(b)-side*cos(b),h)
    leafTone <- mix(C("#031d25"),C("#39632c"),.15+.26*s+.23*abs(vLeaf)+.32*bell(vLeaf,0,.07))
    patches(leaves,leaf,leafTone,satin)
    dots(V(0,0,.36),.43,C("#570d24"),satin)
    z <- seq(-2.42,-.12,length.out=70)
    lines3(V(.29*sin(z*.86)+.07,.18*z,z),.083,C("#163410"),satin)
    # The bend is integrated rather than stretching the tips radially.
    o <- smooth(t,.68*(1-q)-.15,.64+.43*(1-q))
    L <- (.172+1.43*q^1.39)*(1+skew*.025)
    start <- (1-o)*(1.00+.052*q)+o*(.64-.94*q)
    bend <- (1-o)*(.94+.33*q)+o*(1.16-.34*q)
    phase <- start+bend*u
    dist <- .06+.61*q+(sin(phase)-sin(start))*L/bend
    h <- .735-.68*q^2+(cos(start)-cos(phase))*L/bend
    fullness <- (.56+.44*o)*(.058+.31*q)*(.78+.28*u)*(sin(pi*u)^.48+.001)
    petal <- v*(1.68-.43*o)+.17*skew*u
    ridge <- fullness*(.77*(1-cos(petal))+.031*cos(18*v+2*u)+.086*u*skew*v)
    across <- fullness*sin(petal)
    dist <- dist-ridge*sin(phase)
    h <- h+ridge*cos(phase)
    theta <- th+.28*(1-q)+.68*t+.057*q*sin(4*t+skew)
    p <- V(dist*cos(theta)-across*sin(theta),dist*sin(theta)+across*cos(theta),h)
    rim <- abs(v)^3*.22+.08*sin(14.2*v+u+skew)
    col <- ramp(c("#310521","#8a0739","#d4184b","#ff4261","#ffa37b","#ffdeb2"),
                .1+.49*u+.22*(1-q)+rim+.17*u^6)
    tint <- dye(C("#ffbc85"),.22*(u^16+abs(v)^11))
    color <- col*((.42+.85*u)*shade*(.93+.086*cos(29*v+2*u)))+tint
    patches(g,p,color,satin)
    # Small droplets on the lifted rims.
    j <- sample(which(u>.49 & u<.97 & abs(v)>.25 & q>.44),178)
    drops <- runif(length(j),.004,.023)
    dots(p[j,]+V(rep(0,length(j)),rep(0,length(j)),drops*.55),drops,color[j,]*1.05,pearl)
    # A ring of ochre florets in the centre, opening on a later clock.
    seq <- 1:330
    r <- .169*sqrt(seq/330)
    x <- r*cos(seq*golden); y <- r*sin(seq*golden)
    z <- .923-4.8*r*r+.077*smooth(t,.42,1)+.013*sin(seq*.17+t*4)
    pos <- V(x,y,z)
    segments3(V(x*.85,y*.85,z-.18),pos,.0051,C("#da691e"),nectar)
    dots(pos,.0125+.003*sin(7*seq),mix(C("#d35a12"),C("#ffe873"),runif(330)),nectar)
    # Loose pollen follows the upward acceleration of the bloom.
    N <- 1370; qa <- runif(N,0,tau)
    wait <- runif(N,-.08,.94); dt <- sat((t-wait)/.75)
    radius <- runif(N,.14,.64)+dt*runif(N,.6,2)
    dust <- V(radius*cos(qa)-dt*.29,radius*sin(qa)+dt*.72,.97+dt*runif(N,.5,2.83))
    dots(dust,.0018+.0095*runif(N)^4,dye(C("#ffda84"),sin(pi*dt)^2*runif(N)^2*6),blend=1)
    finish(sqrt(sum((eye-c(0,0,1.30-.6*w))^2))-.21*(1-w),.0055,c(4.7,9,.1),C("#220917"),
           .97,.019,.34,.86,1.14,.93,1.35,roundBloom=TRUE)
}
