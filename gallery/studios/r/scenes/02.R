# A school of 3D birds follows a curling path with a travelling delay.
source("field.R")
loop <- FALSE
# Distant sun and long banks of high cirrus. The cloud field is sampled
# from five scales and transported fractionally so the drift stays smooth.
res <- 496L
sx <- rep(seq(-W/H/2,W/H/2,length.out=res),res)
sy <- rep(seq(.5,-.5,length.out=res),each=res)
cloud <- local({
    x <- sx*2.6+19; y <- sy*17+.99*noise2(sx*3,sy*4)+.23*noise2(sx*7,sy*20)+.09*noise2(sx*29,sy*49)
    f <- .66*noise2(x,y)+.33*noise2(2*x,2*y)+.16*noise2(4*x,4*y)+.09*noise2(8*x,8*y)+.05*noise2(15*x,15*y)
    f*sat((sy+.23)*4)
})
dusk <- function(t,hx,hy) {
    x <- sx; y <- sy
    j <- (seq_along(x)-1)%%res+1
    k <- seq_along(x)
    a <- t*5; q <- floor(a); h <- frac(a)
    bank <- (1-h)*cloud[k-pmin(j-1,q)]+h*cloud[k-pmin(j-1,q+1)]
    d <- sqrt((x-hx)^2+(y-hy)^2)
    air <- ramp(c("#ff8a42","#de5d42","#703855","#362243","#181c3a"),(y+.20)/.78)
    air <- air+dye(C("#ff9445"),1.9*exp(-d*4.8))+
        dye(C("#ffd671"),2.4*exp(-d*10.3))+dye(C("#ff8438"),.48*bell(y,-.137,.145))

    smoke <- smooth(bank,-.24,.52)*sat(.7-2.6*(y-.16)^2)
    air <- air*(1-.86*smoke)+dye(C("#bc493a"),smoke*.19)
    air <- air+dye(C("#ff8844"),(.22+.2*exp(-4*d))*bell(bank,-.1,.13)*sat(3.5*(y+.16)))
    as.double(t(air))
}
# The lake rectangle and lines of reflected sunlight use separate depths.
lake <- function(cam,t,hx){
    n <- 460; x <- seq(-1,1,length.out=n); y <- c(-.267,-.31,-.51)
    u <- rep(x,length(y)); v <- rep(y,each=n)
    color <- mix(C("#b94d34"),C("#100e27"),sat((-.27-v)*5.8))
    color <- color+dye(C("#ff7936"),.38*bell(u,hx,.46))
    grid3(place(cam,u,v,24),n,color)
    n <- 24000; x <- runif(n,-.93,.93); y <- -.26-.252*runif(n)^1.1
    w <- runif(n,.001,.031)*(.28+(-y-.263)*2)
    d <- 23+(.26+y)*2
    x <- x+.004*sin(141*y+7*t+82*x)
    s <- sin(740*y+22*x+7*noise1(8*x+vnoise(y,2)) - 13*t)
    radiance <- (.32+sat(s)*2.9)^1.65*bell(x,hx,.088-.16*(y+.26))
    light <- dye(C("#ffb552"),radiance)+dye(C("#a94945"),runif(n)^1.8*(1+(y+.27)*3))
    m <- sat((y+.51)*15)
    segments3(place(cam,x,y,d),place(cam,x+w,y+.0003,d),.00031*d/cam$fl,light*(.6+.4*m))
}
vnoise <- function(y,k) noise1(33*y+k)
# Sawtooth peaks, cedar silhouettes, then the dark promontory.
ridges <- function(cam,t){
    n <- 2450; x <- seq(-1,1,length.out=n)
    m <- c("#a44136","#63233a","#39162b","#1b1120","#090b12")
    for(i in 1:5){
        dist <- 22-i*1.3; u <- x+.005*t*i
        h <- -.174-.021*i+(.09-.008*i)*terrain(u,2.4+i*.28,111*i,9,.51)+.122*abs(x-.21)
        h <- h-.05*bell(x,.28,.176)
        if(i==4)h <- -.251+.108*bell(x,-.57+.024*t,.23)+.018*terrain(u,7.8,112,7)
        if(i==5)h <- -.321+.188*bell(x,1.08-.052*t,.294)+.219*bell(x,-1.07-.05*t,.30)+.022*terrain(u,5.5,12,8)
        base <- if(i<4) rep(-.268-.002*i,n) else -.279-.011*(i-4)+.0018*terrain(x,26,16,3)
        h <- pmax(base,h)
        color <- dye(C(m[i]),rep(1,n))+dye(C("#ff5b23"),(6-i)^2*.013*bell(x,.23,.43))
        color2 <- color+dye(C("#ff7138"),.22*(i<4)*sat((h-base)*8))
        grid3(place(cam,c(x,x),c(h,base),dist),n,rbind(color,color2))
        if(i>=3){
            j <- sample(seq_along(x),if(i==5)3800 else 1200,replace=TRUE)
            top <- h[j]+runif(length(j),.0007,.0058)*(i-2)*smooth(h[j]-base[j],0,.012)
            thick <- runif(length(j),.0005,.0017)*dist/cam$fl
            show <- h[j]>base[j]+.0004
            j <- j[show]
            segments3(place(cam,x[j],h[j]-.002,dist-.01),place(cam,x[j],top[show],dist-.01),
                      pair(thick[show],rep(.0001,length(j))),color[j,]*.73)
        }
    }
}
# Curves describe the leader's motion in picture heights and depth.
clock <- c(-.7,-.50,-.34,-.2,-.02,.145,.277,.39,.52,.65,.79,.94,1.12)
xlead <- splinefun(clock, c(-1.39,-.94,-.53,-.19,.38,.685,.48,.117,-.286,-.563,-.535,-.043,.61),method="natural")
ylead <- splinefun(clock, c(-.19,-.097,.10,.11,.017,.181,.282,.241,.324,.19,-.035,.08,.23),method="natural")
zlead <- splinefun(clock, c(7,6.2,5.3,4.7,5.24,4.3,3.6,3.32,4.17,3.74,3.07,3.8,6.4),method="natural")
murmuration <- function(cam,t,n=8900){
    set.seed(5211)
    delay <- rbeta(n,1.4,1.2)*.549
    u <- t-delay
    a <- rnorm(n); b <- rnorm(n); c <- rnorm(n)
    size <- .042+.056*bell(delay,.24,.127)+.023*cos(8*u+6*t)
    functionAt <- function(dt){
        s <- u+dt
        phi <- 11*s-19.1*delay+1.3*c
        bend <- a*cos(phi)+b*sin(phi)
        cross <- b*cos(phi)-a*sin(phi)
        x <- xlead(s)+size*(.72*b+.38*c+.25*sin(3*a+phi))
        y <- ylead(s)-.041+size*(.57*bend+.13*c+.23*cos(phi+cross))*(.7+.41*sin(15*s+3.2*b))
        z <- zlead(s)+.42*c+.24*cross
        place(cam,x,y,z)
    }
    p <- functionAt(0)
    fwd <- unit(functionAt(.002)-p)
    bank <- .36*sin(13*u)+.26*b
    lat <- unit(cross(fwd,c(0,1,0)))
    up <- cross(lat,fwd)
    dir <- lat*cos(bank)+up*sin(bank)
    up <- cross(dir,fwd)
    r <- (.023+.016*runif(n))/cam$fl
    flap <- tau*(runif(n)+t*runif(n,28,36))
    fwd <- fwd*r; dir <- dir*r; up <- up*r
    root <- p+.18*fwd; tail <- p-.59*fwd; chest <- p+.38*fwd
    elbow <- up*(.33*sin(flap))+.11*fwd
    tip <- up*(.77*sin(flap-.78))-(.33+.12*cos(flap))*fwd
    left <- dir*(.75+.25*cos(flap-.5)^2)
    pts <- rbind(chest,root-.21*dir,root+.21*dir,tail, p+elbow-.53*dir,p+elbow+.53*dir,p+tip-left,p+tip+left,p-.19*fwd, p+.29*fwd+.11*up, p-.51*fwd+.13*dir, p-.51*fwd-.13*dir)
    pattern <- c(1,2,3, 2,3,4, 2,5,9, 3,6,9, 5,7,9, 6,8,9, 10,2,1, 10,3,1, 10,4,2, 10,4,3, 11,12,9)
    col <- dye(C("#291625"),.2+smooth(-p[,3],3,7)*.63)
    reflect <- dye(C("#ff9146"),.09*(.5+.5*cos(flap+bank))^16)
    triangles(pts,copies(n,pattern),rbind(col,col,col,col,col,col,col+reflect,col+reflect,col,col,col,col))
}
reeds <- function(cam,t){
    # Curved grass and seedheads catch a whisper of backlight at the shore.
    n <- 185; m <- 19; u <- rep(seq(0,1,length.out=m),n)
    j <- rep(1:n,each=m)
    x0 <- sample(c(-1,1),n,TRUE)*runif(n,.42,1.01)
    y0 <- runif(n,-.59,-.509)
    L <- (.012+.24*((abs(x0)-.42)/.59)^1.25)*runif(n,.23,1.06)
    dx <- runif(n,-.09,.12)
    depth <- runif(n,1.62,2)
    x <- x0[j]+dx[j]*u^2+.028*sin(t*6+12*x0[j])*u^2
    y <- y0[j]+L[j]*u
    p <- place(cam,x,y,depth[j])
    col <- mix(C("#04050b"),C("#211420"),.65*u^2)
    lines3(p,(.0015*(1-u)+.0004)*depth[j]/cam$fl,col,m)
    x <- x[m*(1:n)];y <- y[m*(1:n)]
    idx <- sample(seq_len(n),56)
    q <- seq(-1,1,length.out=11)
    d <- rep(idx,each=11)
    x <- x[d]+rep(q,length(idx))*dx[d]*.16
    y <- y[d]+rep(q,length(idx))*.021
    r <- (.0004+.0035*(1-rep(q,length(idx))^2))*depth[d]/cam$fl
    lines3(place(cam,x,y,depth[d]),r,C("#140914"),11)
}
frame <- function(t){
    hx <- .242-.026*t; hy <- .079-.029*t
    cam <- camera(c(0,0,0),c(0,0,-1),bg=dusk(t,hx,hy),angle=49)
    # A geometric solar limb rather than a threshold on the atmosphere.
    theta <- circle(241)
    sun <- place(cam,hx+.133*cos(theta),hy+.133*sin(theta),45)
    face <- rbind(sun,place(cam,hx,hy,45))
    solar <- dye(C("#fff3a7"),c(10+2.1*sin(theta),14))
    triangles(face,rbind(1:240,2:241,242),solar)
    lake(cam,t,hx)
    # Ripples break up the far shore's reflection.
    n <- 18000; x <- runif(n,-1,1); y <- -.261-.29*runif(n)^2
    u <- x+.045*t+sin(136*y+9*t)*.019
    d <- 21+runif(n)
    cove <- sat((abs(u)-.54)*3+(.012+.14*abs(u)+y+.23)*2)
    vis <- cove>0
    fragments <- mix(C("#a5492a"),C("#0a0913"),.15+runif(n)*.9)
    segments3(place(cam,x[vis],y[vis],d[vis]),place(cam,x[vis]+.02,y[vis],d[vis]),.012,fragments[vis,])
    ridges(cam,t)
    reeds(cam,t)
    murmuration(cam,t)
    finish(4.2,0,ao=0,bloom=.18,threshold=2.2,vignette=.86,exposure=1.26,grain=1.4)
}
