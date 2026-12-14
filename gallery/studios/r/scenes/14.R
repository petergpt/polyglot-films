# A descending electrical leader reaches a mast. The city powers up in rings.
source("field.R")
loop <- FALSE
tower <- c(1.51,0,.14)
target <- tower+c(0,4.45,0)
# Recursively displace midpoints in 3D. A timestamp travels down each
# branch, starting exactly when the parent channel reaches the fork.
set.seed(14519)
splitArc <- function(p,levels,rough=.21) {
    for(l in seq_len(levels)){
        n <- nrow(p)-1
        a <- p[1:n,,drop=FALSE]; b <- p[1:n+1,,drop=FALSE]
        d <- b-a
        per <- unit(cross(d,matrix(rnorm(n*3),n,3)))
        mid <- a+d*runif(n,.31,.69)+per*(mag(d)*runif(n,-rough,rough))
        p <- rbind(pair(a,mid),p[n+1,])
    }
    p
}
channels <- list()
makeArc <- function(p,depth,start,dur,strength) {
    p <- splitArc(p,depth,if(strength==1).32 else .41)
    n <- nrow(p)
    s <- c(0,cumsum(mag(p[-1,,drop=FALSE]-p[-n,,drop=FALSE])))
    u <- s/max(s)
    channels[[length(channels)+1L]] <<- list(p=p,birth=start+dur*u,k=strength,
                                              dim=1-.91*(strength<1)*u^1.7)
    count <- if(strength==1)16 else if(strength>.35)6 else if(strength>.18)2 else 0
    if(count>0){
        f <- sample(2:floor(n*.87),count)
        for(j in f){
            dir <- unit(p[j+1,]-p[j-1,])
            delta <- unit(dir*.57+unit(c(runif(1,-1,1),runif(1,-.88,.62),runif(1,-.5,.5))))
            len <- runif(1,.95,3.45)*strength^1.68
            q <- p[j,]
            end <- q+delta*len
            end[2] <- max(1.72,end[2])
            makeArc(rbind(q,end),if(strength==1)7 else if(strength>.35)5 else 4,
                    start+dur*u[j],.091*len,strength*runif(1,.34,.59))
        }
    }
}
leader <- rbind(c(-4.32,9.06,-.81),c(-3.5,7.12,-.31),c(-2.11,6.95,-.45),c(-1.68,6.04,.19),
                c(-.22,6.25,-.56),c(.49,5.18,-.29),c(1.06,5.04,.37),target)
makeArc(leader,7,-.281,.782,1)
storm <- function(t,stroke){
    for(c in channels){
        age <- t-c$birth
        if(age[1]<0)next
        p <- c$p; k <- c$k
        rise <- smooth(age,-.002,.009)
        flash <- smooth(t,.49,.522)*exp(-6.6*pmax(t-.534,0))*exp(-sat(.5-c$birth)*1.05)
        energy <- (.6+1.52*bell(age,.026,.04))*exp(-4.1*pmax(0,age))*rise+
            (2.62+2.85*k)*flash*rise
        energy <- energy*c$dim
        r <- (.0025+.0116*k)*(.48+sat(energy))*rise*(c$dim^.29)
        intensity <- energy*(.34+.71*k)
        if(max(intensity)<.012)next
        a <- which(age>-.003)
        if(length(a)<2)next
        if(k>.23 && length(a)>3){
            skip <- a[seq(1,length(a),by=3)]
            if(k==1){
                broad <- a[seq(1,length(a),by=19)]
                dots(p[broad,,drop=FALSE],.49,dye(C("#5862fc"),intensity[broad]*.019),blend=1)
            }
            lines3(p[skip,],r[skip]*8,dye(C("#3d56ff"),intensity[skip]*.024),blend=1)
        }
        lines3(p[a,],r[a]*3.15,dye(C("#527bff"),intensity[a]*.247),blend=1)
        core <- mix(C("#608dff"),C("#faf9ff"),sat(intensity[a]*.75))
        lines3(p[a,],r[a],core*(.71*intensity[a]),blend=2)
    }
    # Bright tip meets the metal, sending one ring of sparks into the rain.
    d <- target
    dots(matrix(d,nrow=1),.67,C("#7d79ff")*stroke*4.2,blend=1)
    dots(matrix(d,nrow=1),.173,C("#b6dbff")*stroke*12,blend=1)
    a <- t-.494
    if(a>0){
        set.seed(1442)
        n <- 262
        velocity <- V(rnorm(n,0,2.24),runif(n,-.46,4.27),rnorm(n,0,2.24))
        pos <- function(dt) add(velocity*dt,d+c(0,-13*dt^2,0))
        rad <- runif(n,.002,.009)
        segments3(pos(a),pos(max(0,a-.012)),rad,dye(C("#ffb375"),exp(-a*8)*runif(n,2,14)),blend=2)
    }
}
clouds <- local({
    res <- 512L; span <- 586L
    x <- rep((0:(span-1))/(res-1)*W/H-W/H/2,res)
    y <- rep(.5-(0:(res-1))/(res-1),each=span)
    u <- x*2.7 + .39*noise2(x*5,y*8)
    v <- y*4.8 + .76*noise2(x*3.9,y*5.4)+.23*noise2(x*7.82,y*10)
    base <- rep(0,length(x))
    for(j in 0:6)base <- base+.561^j*noise2(41+u*2^j,24+v*2^j)
    k <- which(seq_along(x)%%span>=1 & seq_along(x)%%span<=res)
    x <- x[k]; y <- y[k]
    horizon <- ramp(c("#fd8b53","#a3494c","#423051","#14182f","#0c1226"),(y+.36)*1.34)
    function(t,stroke){
        s <- (1-t)*(span-res-1); j <- floor(s); h <- frac(s)
        m <- (1-h)*base[k+j]+h*base[k+j+1]
        glow <- bell(x,.058,.56)*bell(y,.183,.26)
        halo <- bell(x,-.423+.61*t,.37)*bell(y,.39-.18*t,.31)
        v <- smooth(m,-.94,1.4)
        p <- horizon*(.19+.93*v^2)+dye(C("#445797"),.14*sat(1-m))
        p <- p+dye(C("#7966fe"),(.37*halo+.66*stroke*glow+.046)*(.071+1.83*v^2))
        p <- p+dye(C("#fd6066"),.59*bell(y,-.18,.064)*(.34+.66*sat(m)))
        as.double(t(p))
    }
})
# A city block includes its roof furniture and individual windows.
set.seed(613)
lot <- expand.grid(x=-16:16,z=-13:7)
lot$x <- .92*lot$x+.59; lot$z <- .96*lot$z+.14
lot <- subset(lot,abs(x)<(10.7-z)*.95+1.8 & (abs(x-1.51)>.1 | abs(z-.14)>.1))
lot <- subset(lot,!(abs(x-1.51)<.92 & z>.3 & z<4.2))
n <- nrow(lot)
x <- lot$x; z <- lot$z
w <- runif(n,.48,.767); d <- runif(n,.44,.8)
h <- .49+runif(n)^1.73*2.44+.18*noise2(x*.69,z*.59)
h <- h*(.41+.59*smooth(z,7,1.67))
h <- h+.87*bell(x,-4.37,.57)*bell(z,3,.86)
h <- h+.61*bell(x,4.57,.77)*bell(z,2,.86)
baseHue <- mix(C("#0e1230"),C("#191833"),runif(n))
distance <- sqrt((x-tower[1])^2+(z-tower[3])^2)
delay <- .544+distance*.033
# Window positions live on the front and both side walls. The size of their
# cells increases slightly on the far blocks.
windows <- local({
    nf <- pmax(2,round(h/(.092+.012*pmax(0,-z))))
    nc <- pmax(4,round(w/.095))
    n <- sum(nf*nc)
    k <- rep(seq_along(x),nf*nc)
    floor <- sequence(nf*nc)-1
    ix <- floor%%nc[k]; iy <- floor%/%nc[k]
    u <- (ix+.5)/nc[k]-.5
    ox <- (iy+.61)/nf[k]*h[k]
    front <- V(x[k]+w[k]*u,ox,z[k]+d[k]*.5+.003)
    side <- V(x[k],ox,z[k]+d[k]*u)
    tint <- mix(C("#ffe0a1"),C("#4ebcff"),runif(n)^1.78)
    v <- runif(n); pre <- runif(n)
    groups <- noise2(front[,1]*2+z[k],ox*7)
    tint <- tint*(.59+runif(n)^2*2.57)
    function(t,eye,stroke){
        on <- smooth(t,delay[k]+v*.046,delay[k]+v*.046+.027)
        lit <- v+.18*groups
        amount <- .017+1.36*(lit<.116)+(.88*on+.13*stroke)*(lit<.61)
        col <- tint*amount
        side[,1] <- x[k]+sign(eye[1]-x[k])*(w[k]*.5+.003)
        widths <- V(w[k]*.024,0,0)
        dep <- V(0,0,d[k]*.023)
        segments3(front-widths,front+widths,.012,col)
        segments3(side-dep,side+dep,.012,col*.63)
    }
})
box <- function(x,z,base,h,w,d,colour){
    a <- V(x-w*.5,base,z+d*.5)
    b <- V(x+w*.5,base,z+d*.5)
    c <- V(x+w*.5,base,z-d*.5)
    e <- V(x-w*.5,base,z-d*.5)
    rise <- V(0,rep_len(h,length(x)),0)
    p <- rbind(a,b,c,e,a+rise,b+rise,c+rise,e+rise)
    shape <- c(1,2,5,2,5,6,1,4,5,5,4,8,2,3,6,3,6,7,3,4,7,7,4,8,5,6,7,5,7,8)
    triangles(p,copies(length(x),shape),colour[rep(seq_along(x),8),]*
              rep(c(.51,.63,.45,.73,1.43,1.19,.87,1.27),each=length(x)))
}
blocks <- function(t,eye,stroke){
    col <- baseHue+dye(C("#5b7fe9"),stroke*.18*bell(distance,0,7.2))
    box(x,z,0,h,w,d,col)
    type <- floor(frac(h*73)*4)
    roofH <- .069+frac(h*19)*.089
    box(x,z,h,roofH,w*(.36+.15*type),d*(.39+.139*type),col*1.33)
    box(x-.082,z,h+.043,.19,w*.24,d*.41,col*1.13)
    rim <- type==0 | type==3
    u <- V(x[rim],h[rim]+.04,z[rim])
    v <- V(w[rim]*.461,0,0); g <- V(0,0,d[rim]*.46)
    rc <- col[rim,]*(2.1+stroke)
    segments3(u-v-g,u-v+g,.021,rc)
    segments3(u+v-g,u+v+g,.021,rc)
    segments3(u-v+g,u+v+g,.021,rc)
    segments3(u-v-g,u+v-g,.021,rc)
    # Some office blocks have steep glass roofs.
    r <- type==2
    p <- V(x[r],h[r]+roofH[r],z[r])
    apex <- p+V(0,h[r]*.22+.119,0)
    v <- V(w[r]*.349,0,0); g <- V(0,0,d[r]*.34)
    triangles(rbind(p-v+g,p+v+g,p+v-g,p-v-g,apex),
              copies(sum(r),c(1,2,5,2,3,5,3,4,5,4,1,5)),
              rbind(col[r,]*.72,col[r,]*1.82,col[r,],col[r,]*1.56,col[r,]*2.8))
    segments3(p-v+g,apex,.009,C("#6388de")*(.33+.51*stroke))
    segments3(p+v+g,apex,.009,C("#7b7ecb")*(.4+.51*stroke))
    windows(t,eye,stroke)
    roof <- V(x-w*.5,h,z+d*.5)
    opposite <- V(x+w*.5,h,z+d*.5)
    glow <- smooth(t,delay,delay+.075)
    r <- type==1
    for(k in 0:4){
        facing <- V(x[r]-.25*w[r]+k*.094,h[r],z[r]+d[r]*.5+.011)
        base <- facing; base[,2] <- .12
        segments3(facing,base,.008,mix(C("#5cd5ff"),C("#ff9c4f"),frac(h[r]*29))*
                        (.146+.9*glow[r]+.23*stroke))
    }
    edge <- mix(C("#437dba"),C("#ff542f"),frac(h*17)^1.77)
    segments3(roof,opposite,.012,edge*(.31+glow*2.31+.71*stroke))
    vertical <- h>1.69
    segments3(roof[vertical,],V(x-w*.5,h*.09,z+d*.5)[vertical,],.012,
              edge[vertical,]*(.15+1.62*glow[vertical]))
    spike <- V(x-.082,h+.27,z)
    top <- V(x-.082,h+.27+.32*frac(h*6),z)
    segments3(spike,top,.009,C("#183452"))
    dots(top,.016,dye(C("#ff3426"),1+4.5*sat(cos(t*9+h*6))^3))
    dots(top,.097,dye(C("#ff1a15"),.25+.42*sat(cos(t*9+h*6))^3),blend=1)
}
# The receiver is a glass observation deck on a tapering steel shaft.
receiver <- function(t,stroke){
    a <- circle(75)
    atr <- function(a,y,r) V(tower[1]+r*cos(a),y,tower[3]+r*sin(a))
    powered <- smooth(t,.491,.57)
    blue <- C("#67cdff")*(.08+powered*2+.83*stroke)
    gold <- C("#ff8924")*(.22+3.17*powered+1.15*stroke)
    steel <- C("#1b2954")*(.97+1.12*stroke)
    tier <- function(y1,y2,r1,r2,col){
        grid3(rbind(atr(a,y1,r1),atr(a,y2,r2)),length(a),
              dye(col,rep(1+.51*cos(a*2-2.17),2)))
    }
    tier(.001,.162,.448,.419,steel)
    tier(.162,.224,.419,.31,steel*1.4)
    lines3(atr(a,.162,.42),.014,blue)
    tier(0,3.05,.312,.103,steel)
    tier(2.871,3.052,.115,.326,steel*1.3)
    tier(3.052,3.115,.33,.36,steel*1.7)
    tier(3.115,3.36,.36,.356,blue*.27)
    tier(3.36,3.41,.36,.32,steel*1.7)
    tier(3.41,3.56,.32,.111,steel)
    tier(3.56,3.853,.111,.072,steel)
    tier(3.85,4.45,.05,.014,steel)
    for(h in c(3.09,3.12,3.36,3.4))lines3(atr(a,h,.36),.016,if(h>3.2)blue else gold)
    for(h in seq(3.595,4.19,length.out=9)){
        sz <- .076+.093*exp(-(h-3.59)*4)
        lines3(atr(a,h,sz),.013,gold)
    }
    a <- circle(21)
    segments3(atr(a,3.09,.36),atr(a,3.39,.36),.013,steel)
    segments3(atr(a,0,.315),atr(a,3.052,.117),.014,gold)
    g <- rep(circle(13),46); h <- rep(seq(0,3.02,length.out=46),each=13)
    lines3(atr(g,h,.326-.209*h/3.02),.009,blue*.78,13)
    a <- seq(0,1,length.out=126)
    for(s in c(-1,1))for(j in 0:3){
        lines3(atr(s*a*tau*.65+j*pi/2,2.98*a,.333-.211*a),.013,steel*1.93)
    }
    lines3(atr(c(0,0),c(3.72,4.45),0),.017,blue)
    dots(matrix(target,nrow=1),.031,C("#ff4221")*(2.16+powered*3.22))
    dots(matrix(target,nrow=1),.126,C("#ff3316")*.82,blend=1)
}
roads <- function(t,stroke){
    n <- 4829
    set.seed(169)
    lane <- sample(-12:12,n,TRUE)
    x <- .59+.92*(lane+.5)+.034*sign(rnorm(n))
    z <- .14+.96*(lane+.5)+.037*sign(rnorm(n))
    phase <- runif(n); dir <- sign(rnorm(n))
    travel <- (phase-.5)*21+runif(n,1.38,2.57)*dir*t
    p <- V(x,.016,travel); q <- V(travel,.021,z)
    k <- seq_len(n)%%2==1
    p[k,] <- q[k,]
    tail <- p+V(ifelse(k,-.101,0),0,ifelse(k,0,-.101))*dir
    time <- .53+.033*sqrt((p[,1]-tower[1])^2+p[,3]^2)
    col <- mix(C("#fd3a14"),C("#ffc867"),(dir+1)/2)
    segments3(p,tail,.016,col*(.29+smooth(t,time,time+.06)*3.28))
    grid3(V(rep(-22:22,29),0,rep(-20:8,each=45)),45,C("#0f1532"))
    road <- seq(-11,11)*.92+.13
    segments3(V(road,.009,-10),V(road,.009,6.74),.027,C("#3d3755"))
}
rain <- function(cam,t,stroke){
    n <- 3202; set.seed(46)
    v <- runif(n,4.2,7.5)
    y <- 1.1*(.5-frac(runif(n)+v*t))
    x <- 1.91*(.5-frac(runif(n)-.139*v*t))
    len <- runif(n,.003,.033)
    dist <- runif(n,.95,7.4)
    col <- dye(C("#b2d8ff"),runif(n,.004,.062)*( .67+1.21*stroke)*bell(x,.15,.96))
    segments3(place(cam,x,y,dist),place(cam,x+.168*len,y-len,dist),.00046*dist,
              pair(col*.14,col),blend=2)
}
frame <- function(t){
    eye <- c(-1.56+2.28*t,2.48+.91*t,9.53-1.16*t)
    aim <- c(.077+.34*t,3.82-.68*t,0)
    stroke <- smooth(t,.465,.534)*exp(-5.93*pmax(t-.542,0))
    cam <- camera(eye,aim,angle=47.5,bg=clouds(t,stroke),near=.32)
    receiver(t,stroke)
    blocks(t,eye,stroke)
    roads(t,stroke)
    storm(t,stroke)
    rain(cam,t,stroke)
    finish(9.01,.001,c(7.79,23,.74),C("#453e71")*(.51+.63*stroke),
           .31,.017,.47,.72,.89,1.3,1.67,roundBloom=TRUE)
}
