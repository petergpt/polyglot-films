# A concertina vault. Each rib follows the last with a fixed time lag.
source("field.R")
loop <- FALSE
house <- list(lamp(c(-.42,.81,-.51),"#fff0ce",1.76,19,.85),
              lamp(c(.96,-.34,.04),"#afdeff",.72,32,.42),
              lamp(c(-.91,-.19,.14),"#ffd29a",.49,47,.33))
ivory <- material(house,c(.055,.087,.139),.85,.95,1.3,1.08,.019,"#ffdd9b")
bronze <- material(house,c(.094,.058,.04),.98,.47,2.6,1.05,.1,"#ffdb81")
opal <- material(house,c(.13,.21,.28),.53,.74,2.6,.77,.075,"#ffdd9b")
gold <- C("#ffc66b")
# Costal ribs are made of folded triangular facets from a single crease.
facets <- function(a,b,c,d,color,mat){
    k <- nrow(a)
    triangles(rbind(a,b,c,d),copies(k,c(1,2,3,2,4,3)),
              color[rep(seq_len(k),4),,drop=FALSE],mat)
}
hall <- function(t,eye,mirror=1){
    m <- 13L; n <- 27L
    i <- rep(0:m,2*n); bay <- rep(1:n,each=m+1,times=2); side <- rep(c(-1,1),each=n*(m+1))
    q <- i/m
    zi <- 11.4-bay*1.69
    phase <- t-.0276*bay
    raised <- smooth(phase,.02,.31)
    flash <- bell(phase,.153,.075)
    angle <- .022+.53*raised+.067*flash*sin(25*phase)
    put <- function(r=0,d=0,elongate=0) {
        a <- q*pi/2
        dx <- (4.74+r)*cos(a)-4.74+.11
        y <- (7.86+r)*sin(a)+.53*q*q
        px <- 4.74+dx*cos(angle)+y*sin(angle)
        py <- .125+y*cos(angle)-dx*sin(angle)+elongate
        V(side*px,py*mirror,zi+d+.82*q-.3*sin(q*pi))
    }
    A <- put(-.35,.08); B <- put(.08,.71); D <- put(.08,-.71)
    E <- put(.68,.81,.12); F <- put(.68,-.81,.12); M <- put(.85,0)
    j <- which(i!=m & zi < eye[3]+.7)
    base <- dye(C("#ffc480"),(.098+.32*q+.51*raised+1.28*flash)*if(mirror<0).12 else 1)
    blue <- dye(C("#295177"),(.33+.79*raised+.58*flash)*if(mirror<0).21 else 1)
    # Fold each bay on the alternating diagonal. Brass highlights run on
    # the leading arris and a warmer line follows the advancing hinges.
    odd <- i%%2
    facets(A[j,],B[j,],A[j+1,],B[j+1,],blue[j,]*(.63+.42*odd[j]),opal)
    facets(A[j,],D[j,],A[j+1,],D[j+1,],base[j,]*.74,ivory)
    facets(B[j,],E[j,],B[j+1,],E[j+1,],base[j,],bronze)
    facets(D[j,],F[j,],D[j+1,],F[j+1,],blue[j,],bronze)
    facets(E[j,],M[j,],E[j+1,],M[j+1,],blue[j,],ivory)
    facets(F[j,],M[j,],F[j+1,],M[j+1,],base[j,],ivory)
    light <- dye(gold,(1.05+4.23*flash+.6*raised)*(.78+.7*q)*if(mirror<0).23 else 1)
    lines3(A,.023,light,m+1)
    lines3(B*.36+A*.64,.009,light*.21,m+1)
    lines3(D*.83+A*.17,.013,light*.29,m+1)
    # Brass grille inside each blue facet.
    for(f in c(.12,.26,.74,.88)){
        u <- (1-f)*A+f*B
        v <- (1-f)*B+f*A
        segments3(u[j,],v[j+1,],.011,base[j,]*.68,bronze)
    }
    # Every second joint carries a warm pupil of light.
    studs <- j[i[j]%%2==1]
    point <- .48*A[studs,]+.52*B[studs,]
    dots(point,.103,base[studs,],bronze)
    dots(point+.04*V(0,0,rep(1,nrow(point))),.072,light[studs,]*1.92)
    lines3(B,.052,base,m+1,bronze)
    segments3(A[j,],B[j+1,],.022,base[j,],bronze)
    segments3(A[j,],D[j+1,],.017,blue[j,],bronze)
    segments3(B[j,],D[j,],.024,light[j,]*.33,bronze)
    dots(A,.073,base,bronze)
    ends <- which(i==m)
    segments3(A[ends,],B[ends,],.052,light[ends,],bronze)
    segments3(A[ends,],D[ends,],.047,light[ends,],bronze)
    dots(B[ends,],.12,light[ends,])
    # Articulated feet and railings on the two processional aisles.
    j <- which(i==0)
    v <- c(.0,.4,.9,1.05)
    for(d in v){
        p <- V(4.09*side[j],rep(mirror*d,length(j)),zi[j])
        lines3(p,.029,base[j,],n,bronze)
    }
    p0 <- V(4.09*side[j],rep(0,length(j)),zi[j])
    p1 <- p0; p1[,2] <- 1.1*mirror
    segments3(p0,p1,.042,base[j,],bronze)
    dots(p1,.079,light[j,]*1.68)
}
iris <- function(t,mirror){
    n <- 96L; slices <- 20L
    irisOpen <- smooth(t,.32,1)
    gain <- if(mirror<0).32 else 1
    circleOf <- function(angle,r,z=0) V(r*cos(angle),mirror*(3.47+r*sin(angle)),rep(-33.83+z,length.out=length(angle)))
    theta <- circle(411)
    for(j in 0:6){
        p <- circleOf(theta,2.98+j*.112,.025*j)
        lines3(p,if(j%%2).047 else .026,gold*gain*if(j%%2)4.6 else 1)
    }
    z <- (0:(n-1))*tau/n+t*.8
    p <- circleOf(z,3.56,.05); p2 <- circleOf(z+.14,4.87,-.56)
    p2[,2] <- mirror*pmax(.022,p2[,2]*mirror)
    segments3(p,p2,.029,C("#966234")*gain,bronze)
    dots(p,.072,gold*(2*gain))
    a <- tau*(0:(slices-1))/slices+t*.93
    radius <- .219+2.42*irisOpen
    near <- circleOf(a,radius,.13)
    end <- circleOf(a+.45,3.12)
    p <- circleOf(a+tau/slices,radius,.13)
    q <- circleOf(a+.45+tau/slices,3.12)
    facets(near,p,end,q,mix(C("#55432b"),C("#c59450"),.5+.5*sin(a*4))*gain,bronze)
    segments3(near,end,.018,gold*gain*2)
    ring <- circleOf(theta,radius+.012,.147)
    lines3(ring,.032,C("#fff0bf")*gain*4.3)
    # Precessing great circles carry small planets on independent clocks.
    orb <- c(0,3.47*mirror,-37.13)
    for(j in 1:5) {
        a <- theta+2*j
        p <- V(cos(a),sin(a),0)*(1.35+.224*j)
        p <- RZ(RY(p,.46+j*.21+.38*sin(t*6+j*.83)),1.09*j+1.4*t)
        p[,2] <- p[,2]*mirror
        p <- add(p,orb)
        lines3(p,.027,C("#ffd57c")*gain*3.52)
        angle <- 2*j+(1.2+j*.49)*tau*t
        a <- V(cos(angle),sin(angle),0)*(1.35+.224*j)
        a <- RZ(RY(a,.46+j*.21+.38*sin(t*6+j*.83)),1.09*j+1.4*t)
        a[,2] <- a[,2]*mirror
        dots(add(a,orb),.094+.041*(j%%2),C("#edb251")*gain*2.37,bronze)
    }
    dots(matrix(orb,nrow=1),.92,C("#fff294")*gain*8.36)
    dots(matrix(orb,nrow=1),2.6,C("#ff790f")*gain*1.21,blend=1)
}
flooring <- function(t,cam) {
    # The water plane is left clear for the reflected architecture.
    n <- 490; z <- seq(cam$eye[3]-1, -35, length.out=n)
    for(s in c(-1,1)){
        p <- V(s*rep(c(2.62,2.62,2.88,2.88,4.3,4.3,7.8),each=n),
                 rep(c(0,.11,.11,.21,.21,.29,.29),each=n),rep(z,7))
        grid3(p,n,dye(C("#66442d"),rep(c(.46,.76,.57,.92,.35,.16,.61),each=n)),ivory,FALSE)
        lines3(V(rep(s*2.62,n),rep(.124,n),z),.019,gold*1.21)
        lines3(V(rep(s*2.86,n),rep(.226,n),z),.023,gold*.86)
        joint <- seq(8,-35,by=-.72)
        segments3(V(s*2.89,.215,joint),V(s*5,.215,joint),.006,C("#b98749"))
    }
    n <- 24000
    z <- runif(n,-34,cam$eye[3]-.31); x <- runif(n,-2.61,2.6)
    d <- .05+.19*runif(n)
    y <- .008*sin(19*z+12*x+15*t)
    ray <- (.18+.14*sin(11*x+8*t+54*z))*(.21+1.4*exp(-x^2*3))*runif(n)^2
    glow <- dye(C("#ffbe67"),ray)
    segments3(V(x,y,z),V(x+d,y+.002,z+.01),.008,glow*1.95,blend=1)
    n <- 13500
    z <- runif(n,-34,cam$eye[3]-.51);x <- runif(n,-2.62,2.58)
    amp <- .35+.65*sin(53*z+9*t)^2
    segments3(V(x,.005,z),V(x+amp*.23,.005,z+.006),.0037,dye(C("#091937"),amp))
}
frame <- function(t){
    z <- 7.7-24.2*t
    eye <- c(.29*sin(5*t),1.47+.28*sin(6*t),z)
    back <- sky("#08091a","#0e1151",list(glow(.04,-.08,.33,.19,"#135cc2",.31),
                                    glow(-.16,.39,.27,.49,"#754de5",.27,-.54)))
    cam <- camera(eye,c(0,3.8+.86*sin(pi*t),z-12),angle=64-9.4*t,roll=.045*cos(pi*t),bg=back,near=.29)
    n <- 5500
    p <- V(runif(n,-60,60),runif(n,-39,66),runif(n,-99,-63))
    dots(p,.012+.112*runif(n)^5,mix(C("#8be5ff"),C("#ffedc6"),runif(n))*runif(n)^2*7.7,blend=1)
    hall(t,eye)
    hall(t,eye,-1)
    iris(t,1); iris(t,-1)
    flooring(t,cam)
    n <- 5600
    p <- V(runif(n,-4.9,4.9),runif(n,-.2,7.4),runif(n,-31,7))
    p[,2] <- p[,2]+.21*sin(4*t+p[,1]+p[,3])
    dots(p,runif(n,.0013,.011),dye(C("#ffe2aa"),runif(n)^4*2.86),blend=1)
    finish(8,0,c(4,46,.27),C("#262e64"),.94,.023,.56,.74,1.09,1.16,1.3,roundBloom=TRUE)
}
