# A marble excites a damped travelling wave in a tessellated floor.
source("field.R")
loop <- FALSE
r <- .155
table <- expand.grid(col=-43:43,row=19:-44)
x <- sqrt(3)*r*(table$col+.5*(table$row%%2))
z <- 1.5*r*table$row
pairX <- function(t) -2.56+5.09*t
pairZ <- function(t) .67-1.37*t
hits <- c(-37,19,64,100,129,152)/143
bulb <- list(lamp(c(-.83,1,.82),"#fff8e5",1.34,25,1.23),
             lamp(c(.44,.58,-.88),"#e4f3ff",.64,72,1.29),
             lamp(c(-.18,-.41,-.93),"#c0d7ff",.39,45,.78))
porcelain <- material(bulb,c(.29,.33,.395),.08,1.6,.33,.87,.04)
lacquer <- material(bulb,.21,.57,.52,1.28,1.07,.11,res=288,detail=function(n,r) {
    # Three large softboxes, a narrow strip, and the dark horizon of the studio.
    x <- r[,1]; y <- r[,2]
    win <- function(x,y,w,h) smooth(abs(x),w+.075,w-.058)*smooth(abs(y),h+.05,h-.03)
    a <- win(x+.5-.21*y,y-.54,.31,.107)+.62*win(x+.5-.21*y,y-.285,.31,.076)
    b <- win(x-.82,y-.28,.046,.38)
    floor <- .15*bell(r[,2],.93,.12)
    dye(C("#fff2d0"),3.22*a)+dye(C("#d4ebff"),1.74*b+floor*.62)
})
ripples <- function(t,xx,zz){
    h <- rep(0,length(xx)); deep <- glow <- swap <- h
    for(j in 2:5){
        g <- hits[j]; amp <- .85^(j-2)
        dist <- sqrt((xx-pairX(g))^2+(zz-pairZ(g))^2)
        since <- t-g-dist/14.23
        wave <- pmax(0,since)
        pulse <- exp(-7.6*wave-.076*dist)*sin(56.7*wave)
        h <- h-.475*amp*pulse
        glow <- glow+amp*bell(since,.028,.018)
        deep <- deep+amp*abs(pulse)
        swap <- swap+(-1)^j*smooth(since,.006,.074)
    }
    list(height=h,glow=glow,deep=deep,swap=sat(swap))
}
marble <- function(t,center,radius,eye){
    n <- 401; m <- 201
    f <- rep(circle(n),m); q <- rep(seq(.0001,pi-.0001,length.out=m),each=n)
    p <- V(sin(q)*cos(f),sin(q)*sin(f),cos(q))
    q0 <- q-pi/2
    rings <- smooth(abs(abs(q0)-.21),.021,.012)+smooth(abs(abs(q0)-.156),.012,.006)
    rings <- sat(rings+smooth(abs(q0),.032,.018))
    mixTone <- mix(C("#ea270c"),C("#ffcd63"),rings)
    p <- RZ(RY(RX(p,.56),.45),-11.44*t+.42)
    surface <- add(radius*p,center)
    toward <- unit(add(surface,-eye))
    reflect <- toward-2*p*rowSums(p*toward)
    j <- which(reflect[,2]<-.08 & rowSums(p*toward)<0)
    X <- surface[j,1]-surface[j,2]*reflect[j,1]/reflect[j,2]
    Z <- surface[j,3]-surface[j,2]*reflect[j,3]/reflect[j,2]
    row <- round(Z/(r*1.5))
    st <- r*sqrt(3)
    xx <- st*(round(X/st-.5*(row%%2))+.5*(row%%2)); zz <- r*1.5*row
    row <- row+sign(Z-zz)*(abs(X-xx)/st+abs(Z-zz)/r>1)
    xx <- st*(round(X/st-.5*(row%%2))+.5*(row%%2)); zz <- r*1.5*row
    edge <- pmax(abs(X-xx)*2/st,abs(X-xx)/st+abs(Z-zz)/r)
    field <- ripples(t,xx,zz)
    ref <- mix(C("#fae7ce"),C("#275c93"),field$swap)+dye(C("#ff9e22"),field$glow)
    shade <- 1-.47*smooth(edge,.77,.96)
    strength <- smooth(-reflect[j,2],.08,.4)
    mixTone[j,] <- mixTone[j,]*(1-.41*strength)+mul(ref,c(1.92,.72,.44))*(shade*strength)
    grid3(surface,n,mixTone,lacquer)
}
# Vertex arrays for a bevelled hexagonal prism. Shared topology per cell.
cell <- function(x,z,height,top,edge,inlay){
    n <- length(x)
    a <- (0:5)*pi/3+pi/6
    sides <- function(radii,levels) {
        p <- lapply(seq_along(radii),function(j){
            V(x+rep(r*radii[j]*cos(a),each=n),
              rep(height+levels[[j]],6),
              z+rep(r*radii[j]*sin(a),each=n))
        })
        do.call(rbind,p)
    }
    k <- 1:6; h <- k%%6+1L
    strip <- function(s) as.vector(rbind(k+s,h+s,k+s+6,k+s+6,h+s,h+s+6))
    cap <- copies(n,c(as.vector(rbind(1,k+1,h+1)),strip(1)))
    upper <- rbind(V(x,height,z),sides(c(.877,.973),list(0,-.015)))
    tint <- rbind(top,top[rep(seq_len(n),6),],edge[rep(seq_len(n),6),])
    triangles(upper,cap,tint,porcelain)
    layer <- sides(c(.973,.973,.96,.96),list(-.015,-.054,-.074,-.44))
    shell <- rbind(edge*.56,edge*.49,inlay,inlay*.028)
    shell <- shell[as.vector(sapply(0:3,function(i)rep(seq_len(n)+n*i,6))),]
    triangles(layer,copies(n,c(strip(0),strip(6),strip(12))),shell,porcelain)
}
frame <- function(t){
    k <- findInterval(t,hits)
    radius <- .493
    leap <- 26.53*(t-hits[k])*(hits[k+1]-t)
    moving <- c(pairX(t),radius+leap,pairZ(t))
    aim <- c(4.09*t-2.09,.26+.48*leap,.42-.85*t)
    sweep <- .47-.79*t
    tilt <- .69+.753*smooth(t)
    eye <- aim+(4.82+.2*t)*c(cos(tilt)*sin(sweep),sin(tilt),cos(tilt)*cos(sweep))
    cam <- camera(eye,aim,angle=38.4-3.27*t,roll=.073*cos(pi*t),bg=sky("#19344a","#f5faff"))
    shadow(cam,c(-.71,.84,.46),centre=aim,size=10.2,strength=.54,res=min(1440,max(832,W)),bias=1.3,softness=9)
    marble(t,moving,radius,eye)
    # Cull points that cannot rise into the frame.
    p <- add(V(x,rep(0,length(x)),z),-cam$eye)
    d <- -dot(p,cam$z)/cam$fl
    show <- d>.22 & abs(dot(p,cam$x))<d*.91+.45 & abs(dot(p,cam$y))<d*.56+.56
    xx <- x[show]; zz <- z[show]
    field <- ripples(t,xx,zz)
    h <- field$height; deep <- field$deep; glow <- field$glow; swap <- field$swap
    shadow <- sqrt((xx-moving[1])^2+(zz-moving[3])^2)
    h <- pmin(h,leap+.006+.53*shadow^2)
    contact <- (.98-.61*bell(shadow,0,.34+.39*leap)*exp(-1.8*leap))
    top <- mix(C("#f5f3eb"),C("#0c355f"),sat(swap))
    top <- top*(contact*(1-.71*sat(deep)))
    top <- top+dye(C("#28a7de"),.27*glow)
    # Blur the ball's virtual image across the rough porcelain.
    reflected <- eye+(moving*c(1,-1,1)-eye)*(eye[2]/(eye[2]+moving[2]))
    w <- sqrt((xx-reflected[1])^2+(.86*(zz-reflected[3]))^2)
    lobe <- bell(w,0,.43+.17*leap)*(.19-.094*leap)
    top <- top*(1-lobe)+dye(C("#ff4011"),lobe)
    edge <- mix(C("#a7bcb9"),C("#052540"),sat(swap))*(.82*contact)+dye(C("#ff9617"),5.75*glow)
    inlay <- dye(C("#fa8414"),.034+5.31*glow)
    cell(xx,zz,h,top,edge,inlay)
    finish(sqrt(sum((eye-moving)^2))-.224,.0094,c(5,12,.17),C("#bcc6cd"),.72,.013,.22,1.3,.67,1.21,.78)
}
