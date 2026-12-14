# Thousands of exposures along the Lorenz attractor. Particle positions
# come from one long integration, so they can be sampled at any frame.
loop <- FALSE
integrateFlow <- function(N=126000L,h=.003) {
    p <- matrix(0,N,3)
    x <- 2.62; y <- -.53; z <- 21
    for(i in seq_len(N)){
        # Explicit midpoint step, sigma = 10, rho = 28, beta = 8/3
        a <- x+h*5*(y-x)
        b <- y+h*.5*(x*(28-z)-y)
        c <- z+h*.5*(x*y-8*z/3)
        x <- x+h*10*(b-a)
        y <- y+h*(a*(28-c)-b)
        z <- z+h*(a*b-8*c/3)
        p[i,1] <- .052*(x+y); p[i,2] <- .065*(z-23.5); p[i,3] <- .059*(x-y)
    }
    p[-(1:6000),]
}
orbit <- integrateFlow()
N <- 1910; steps <- 83
T <- rep(seq(0,1,length.out=steps),N)
set.seed(79)
launch <- runif(N,600,116000)
spread <- rexp(N)^2*.006
offset <- V(rnorm(N),rnorm(N),rnorm(N))*spread
weight <- runif(N)^5
head <- rep(seq_len(N),each=steps)
nebula <- sky("#030618","#050610",list(glow(-.41,-.03,.31,.25,"#7c0058",.16),
                    glow(.38,.02,.4,.31,"#133da0",.114),glow(.04,-.029,.22,.19,"#41256f",.21)))
palette <- function(p,time){
    x <- smooth(p[,1],-.59,.46)
    a <- mix(C("#ff2256"),C("#119cff"),x)
    b <- dye(C("#f8bdce"),.62*bell(p[,1],0,.224))
    a+b+.26*dye(C("#8ccdf9"),smooth(p[,2],.42,1.6))
}
at <- function(s) {
    i <- floor(s); u <- s-i
    orbit[i,]*(1-u)+orbit[i+1,]*u
}
frame <- function(t){
    a <- tau*t
    eye <- c(-2.96+5.51*smooth(t),-.64+1.03*sin(.19+a*.67),4.69+.89*sin(pi*t))
    cam <- camera(eye,c(.04*sin(a),.05,0),angle=34.2+.51*cos(a),roll=-.162+.293*t,bg=nebula)
    # A thin surrounding cloud carries the slower fall-off of a long exposure.
    n <- 133000
    seed <- runif(n,100,116000)
    travel <- 914*t
    b <- at(seed+travel)
    s <- .007+runif(n)^6*.41
    noise <- V(rnorm(n),rnorm(n),rnorm(n))
    b <- b+noise*s
    radiance <- palette(b,t)
    dots(b,runif(n,.001,.006),radiance*(runif(n)^7*.63+.052),blend=1)
    k <- 1:35500
    dots(b[k,],.029,radiance[k,]*.018,blend=1)
    # Tangent-following strokes all end at their own fast-moving sparks.
    index <- launch[head]+travel-115*(1-T)
    p <- at(index)+offset[head,]
    energy <- .34+1.46*(.5+.5*sin(2.43*p[,2]-a*3.0+1.7*p[,1]))^3
    col <- palette(p,t)
    amplitude <- (.025+.38*weight[head])*T^2*energy
    lines3(p,.0029+.0025*weight[head],col*(1.12*amplitude),steps,blend=1)
    k <- seq(steps,N*steps,by=steps)
    dots(p[k,],.002+.011*weight,col[k,]*(weight*5+.13),blend=1)
    dots(p[k,],.02+.04*weight,col[k,]*(weight*.066),blend=1)
    dots(p[k,],.019+.007*weight,col[k,]*(weight*.165),blend=1)
    # A hot stream of nearby trajectories makes a single moving beacon.
    n <- 106; m <- 65
    v <- rep(seq(0,1,length.out=n),m)
    j <- rep(seq_len(m),each=n)
    marks <- at(4936+travel+146*v+sin(14*j)*8*(1-v))
    prev <- at(4934+travel+146*v+sin(14*j)*8*(1-v))
    fwd <- unit(marks-prev)
    nrm <- unit(cross(fwd,c(0,0,1)))
    spin <- 8*v+7*j
    marks <- marks+(.018+.009*sqrt(j))*(nrm*cos(spin)+cross(fwd,nrm)*sin(spin))*(1.15-v)
    flare <- dye(C("#ffc66b"),.025+1.16*v^6)
    lines3(marks,.0027,flare,n,blend=1)
    dots(marks[seq(n,n*m,n),],.017,dye(C("#ffb94e"),runif(m)*.33),blend=1)
    # Deposit the diffuse tail along the actual trajectory. Arc-length
    # weighting keeps the glow stable as the spark changes speed.
    u <- seq(0,1,length.out=174)
    spine <- at(4936+travel+146*u)
    ds <- mag(spine[-1,]-spine[-length(u),])
    power <- .5*(c(0,ds)+c(ds,0))*(.012+.988*u^4)
    gold <- C("#ffd380")
    for(q in list(c(.056,.86),c(.128,.31),c(.297,.106)))
        dots(spine,q[1],dye(gold,power*q[2]/q[1]),blend=1)
    # A diffuse echo follows the moving beacon through the fold.
    j <- seq(n,n*m,n)
    dots(marks[j,],.164,dye(C("#ff712c"),runif(m)*.021),blend=1)
    bright <- 5082+travel
    p <- at(bright+c(0,-.21))
    dots(p,.047,C("#fff7bf")*9,blend=1)
    # The circular falloff (1-r^2)^3 has zero slope and curvature at
    # the rim. Use nested radii instead of the post-process bloom grid.
    halo <- matrix(p[1,],3,3,byrow=TRUE)
    dots(halo,c(.119,.229,.389),dye(C("#ffdf95"),c(1.83,.296,.127)),blend=1)
    # A handful of outlying stars give the camera movement some parallax.
    n <- 1950
    x <- V(runif(n,-4,4),runif(n,-2.2,2.2),runif(n,-4,3.2))
    dots(x,.001+.007*runif(n)^3,dye(C("#b3ceff"),.42*runif(n)^5),blend=1)
    finish(5.5,0,ao=0,bloom=0,vignette=1.16,exposure=1.1,grain=1.26)
}
