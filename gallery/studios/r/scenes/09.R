# Damask. A binary lifting plan controls which thread passes over its neighbour.
source("field.R")
loop <- FALSE
pitch <- .046
xlim <- 77; zlim <- 58
quality <- 3L
inlay <- function(x,y){
    # An eight-petalled rosette between twinned lines of diamonds.
    x <- (x+1.43)%%2.86-1.43; y <- (y+1.43)%%2.86-1.43
    r <- sqrt(x^2+y^2)
    a <- atan2(y,x)
    blossom <- (r<.72+.245*cos(8*a) & r>.39+.19*cos(8*a)) | r<.217
    flower <- abs(r-(.89+.097*cos(8*a)))<.043
    diamond <- abs(abs(x)+abs(y)-1.29)
    gap <- abs(abs(x)+abs(y)-1.41)
    checker <- abs(abs(x)+abs(y)-1.63)
    petal <- (abs(x)>1.06 & abs(y)>1.06) & ((abs(x)-1.41)^2+(abs(y)-1.41)^2<.108)
    heart <- abs(r-.311)<.044
    blossom | flower | diamond<.056 | petal | heart | checker<.071 | (gap<.032 & abs(sin(a*8))>.55)
}
lift <- function(i,j){
    a <- inlay(i*pitch,j*pitch)
    # Short floats bind the red and gold systems together.
    mask <- (i+2*j)%%5
    2*as.double((a & mask!=0)|(!a & mask==0))-1
}
fixtures <- list(lamp(c(-.74,.52,.61),"#ffd68b",1.3,52,1.15),
                 lamp(c(.27,.79,-.48),"#ffd6b5",1.32,22,1.8),
                 lamp(c(.8,-.31,.19),"#fa9f8d",.79,24,.84))
silk <- material(fixtures,.14,.965,1.3,.9,.76,.015,"#f0988e",detail=function(n,r) {
    dye(C("#fff6e8"),1.45*bell(r[,1]+r[,2]*.51,-.71,.24))
})
thread <- material(fixtures,.087,.97,.68,1.04,.93,.038,"#ffc481")
# Half-cosine interpolation places a level section on either side of a crossing.
paths <- function(warp){
    n <- 2*(if(warp)zlim else xlim)*quality+1
    m <- 2*(if(warp)xlim else zlim)+1
    q <- rep((1:n-(n+1)/2)/quality,m); k <- rep(1:m-(m+1)/2,each=n)
    v <- floor(q); w <- (1-cos(frac(q)*pi))/2
    a <- if(warp)lift(k,v) else lift(v,k)
    b <- if(warp)lift(k,v+1) else lift(v+1,k)
    z <- if(warp)q else k; x <- if(warp) k else q
    list(n=n,x=x*pitch,z=z*pitch,cross=(a*(1-w)+b*w)*if(warp)-1 else 1,
         q=q,k=k,pattern=inlay(pitch*x,pitch*z))
}
warp <- paths(TRUE); weft <- paths(FALSE)
set.seed(642)
red <- ramp(c("#430116","#92001a","#c20217"),runif(2*xlim+1))[warp$k+xlim+1,]
gold <- ramp(c("#bb551c","#ffbb4c","#ffebb1"),runif(2*zlim+1))[weft$k+zlim+1,]
frame <- function(t){
    cam <- camera(c(.86-.89*t,2.18+2.39*t,1.43-1.12*t),
          c(.1*cos(4*t),.015,.4-.4*t),angle=38.1+1.1*t,roll=-.114+.26*t,
          bg=sky("#140205","#370317"))
    shadow(cam,c(-.89,.71,.47),size=5.9,strength=.64,res=1200,bias=.92,softness=2.73)
    for(system in 1:2){
        p <- if(system==1)warp else weft
        x <- p$x; z <- p$z
        d <- z-.74+3.45*smooth(t,-.12,.94)-.29*x+.096*sin(2*x+t*5)
        home <- smooth(d,-.37,.045)
        flutter <- .21*sin(2*x+3*z-5*t)+.129*cos(5*x-2*z-7.1*t)+.073*sin(5.9*z+t*8)
        y <- flutter+.0131*p$cross*home
        goldwork <- p$pattern*home
        light <- .64+.66*bell(x-.57*z,3.4*t-1.88,.84)+.46*sin(3.1*x+4*z-4*t)^2
        az <- 4.86*p$q+1.38*p$k
        if(system==1){
            y <- y+(1-home)^1.24*(.123*(2*(p$k%%2)-1)+.064*cos(p$k*.77-4*t))
            x <- x+(1-home)*.028*sin(4*z+p$k*.18+6*t)
            r <- .0177*(.93+.075*cos(az))
            tone <- (red*(1-goldwork*.77)+dye(C("#eb9532"),goldwork*.48))*(.91+.124*sin(az))*light
            coat <- silk
        } else {
            # A group of weft threads arcs into the open warp and settles.
            free <- 1-home
            y <- y+free*(.198+.071*sin(4*x+2*z-5*t))+.217*sin(free*pi)
            z <- z-.57*free^2+.12*free*sin(2*x+.81*p$k+4*t)
            x <- x+.38*free^2
            r <- .0169*(.98+.038*cos(az))*smooth(d,-.35,-.18)
            ornament <- goldwork+free
            tone <- (gold*ornament+dye(C("#aa0317"),1-ornament))*(.91+.089*sin(az))*light
            coat <- thread
        }
        pos <- V(x,y,z)
        lines3(pos,r,tone,p$n,coat)
        # A small winding filament picks up grazing light.
        rib <- pos+V(r*.84*cos(az)*(system==1),r*.82*sin(az),r*.84*cos(az)*(system==2))
        lines3(rib,.0046*(r/.016),tone*1.46,p$n,coat)
    }
    finish(sqrt(sum(cam$eye^2))-.03,.012,c(4,7,.16),C("#450c1a"),.91,.013,.27,1.31,1.26,1.13,1.17)
}
