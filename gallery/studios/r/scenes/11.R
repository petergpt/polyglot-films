# Equal arc lengths on six Archimedean spirals.
source("field.R")
loop <- FALSE
arms <- 6; size <- 53; pitch <- .163
a <- .515
initial <- .521
arc <- function(r) (r*sqrt(a*a+r*r)+a*a*asinh(r/a))/(2*a)
s <- seq(initial,3.61,length.out=5000)
inverse <- splinefun(arc(s)-arc(initial),s)
step <- rep(0:(size-1),arms); lane <- rep(0:(arms-1),each=size)
n <- length(step)
r <- inverse(step*pitch); angle <- (r-initial)/a+tau*lane/arms
centre <- V(r*cos(angle),0,r*sin(angle))
F <- unit(V(a*cos(angle)-r*sin(angle),0,a*sin(angle)+r*cos(angle)))
B <- V(-F[,3],0,F[,1]); Y <- V(0,rep(1,n),0)
depth <- .061; width <- .168; height <- .397
ruby <- c("#fc7752","#f9d07e","#0d8e94","#67c6bb","#e4ece3","#ec4436")
body <- t(col2rgb(ruby[lane+1]))^2.2/255^2.2
# Numbering follows the address of each block.
pip <- function(num){
    mask <- rbind(c(0,0,0,1,0,0,0),c(1,0,0,0,0,0,1),c(1,0,0,1,0,0,1),
                  c(1,1,0,0,0,1,1),c(1,1,0,1,0,1,1),c(1,1,1,0,1,1,1))
    p <- which(mask[num,]>0,arr.ind=TRUE)
    list(index=p[,1],u=c(-1,1,-1,0,1,-1,1)[p[,2]]*.039,
         v=c(-1,-1,0,0,0,1,1)[p[,2]]*.052)
}
lower <- pip(1+(5*step+lane)%%6); upper <- pip(1+(step+2*lane)%%6)
light <- list(lamp(c(-.75,.62,.69),"#fff0da",1.48,15,1.56),
              lamp(c(.82,.32,-.36),"#c2f5ff",.79,19,.52),
              lamp(c(-.25,.27,-.93),"#ffa963",.26,43,2.6))
bone <- material(light,c(.21,.22,.28),.84,.82,.47,1.16,.052,"#f9fbea")
hub <- material(light,.088,.97,.93,1.52,.81,.1,"#ffde85")
# Chamfered edges around both broad faces and a narrow band between.
geometry <- function(base,up,forward,n,B,paint){
    w <- width/2; q <- .009
    xx <- c(-w+q,w-q,w,w,w-q,-w+q,-w,-w)
    yy <- c(0,0,q,height-q,height,height,height-q,q)
    ring <- function(shrink,t){
        V(rep(base[,1],8),rep(base[,2],8),rep(base[,3],8))+
            B[rep(seq_len(n),8),]*rep(xx*shrink,each=n)+
            up[rep(seq_len(n),8),]*rep((yy-height*.5)*shrink+height*.5,each=n)+
            forward[rep(seq_len(n),8),]*t
    }
    k <- 1:8; a <- k%%8+1L
    join <- function(o) as.vector(rbind(k+o,a+o,a+o+8,k+o,a+o+8,k+o+8))
    mesh <- rbind(ring(.93,-depth/2),ring(1,-depth/2+.007),
                  ring(1,depth/2-.007),ring(.93,depth/2))
    faces <- c(as.vector(rbind(1,2:7,3:8)),join(0),join(8),join(16),as.vector(rbind(25,26:31,27:32)))
    triangles(mesh,copies(n,faces),paint[rep(seq_len(n),32),],bone)
}
faces <- function(pips,shift,base,up,forward){
    k <- pips$index
    p <- base[k,]+B[k,]*pips$u+up[k,]*(pips$v+shift)-forward[k,]*(depth/2+.0009)
    n <- nrow(p); m <- 12
    idx <- rep(seq_len(n),m)
    a <- rep(tau*(1:m)/m,each=n)
    rim <- p[idx,]+B[k[idx],]*(.013*cos(a))+up[k[idx],]*(.013*sin(a))
    col <- mix(C("#19212b"),C("#fff7d3"),as.numeric(lane[k]==2))
    triangles(rbind(p,rim),copies(n,as.vector(rbind(1,1:m+1,(1:m)%%m+2))),
              col[rep(seq_len(n),m+1),])
}
frame <- function(t){
    travel <- smooth(t,.041,.983)
    planar <- 2.18+2.7*t
    eye <- c(planar*cos(.91+1.67*t)*(1-travel),1.78+8.04*travel,planar*sin(.91+1.67*t)*(1-travel)+.17)
    target <- c(.09*cos(1.74+tau*t)*(1-travel),.146,.084*sin(1.74+tau*t)*(1-travel))
    cam <- camera(eye,target,angle=43.9,roll=.119*sin(3.7*t),near=.145,bg=sky("#122227","#1a3338"))
    shadow(cam,c(-.83,.89,.61),size=7.8,strength=.61,res=min(1512,max(940,W)),bias=.8,softness=4.7)
    age <- t*62.8-step-3.7
    fall <- acos(depth/pitch)*smooth(age,0,3.36)
    fall <- fall+.033*sin(8.7*(age-3.36))*exp(-2*pmax(0,age-3.36))*(age>3.36)
    # As each free end falls, the tiles behind settle farther. Solve contact
    # between the leading corner and the tilted face in front of it.
    terminal <- pi/2
    settling <- smooth(age[step==size-1][1],2.18,3.45)
    fall[step==size-1] <- terminal*smooth(age[step==size-1],0,3.45)
    for(k in 2:11){
        terminal <- terminal+asin((pitch*cos(terminal)-depth)/height)
        fall[step==size-k] <- fall[step==size-k]+(terminal-acos(depth/pitch))*settling
    }
    forward <- F*cos(fall)-Y*sin(fall)
    up <- F*sin(fall)+Y*cos(fall)
    base <- centre+(F-forward)*(depth/2)
    paint <- body*(.87+.153*cos(step*.61))+
             dye(C("#ffd89a"),.61*bell(age,1.56,1.38))
    geometry(base,up,forward,n,B,paint)
    faces(lower,height*.25,base,up,forward)
    faces(upper,height*.75,base,up,forward)
    mid <- base-forward*(depth/2+.0007)+up*(height/2)
    segments3(mid-B*.069,mid+B*.069,.0024,C("#29202a"))
    # Six plungers strike the first tiles together and draw back.
    k <- which(step==0)
    gleam <- C("#eaa355")
    pulse <- smooth(age[k],-3.59,-.08)-smooth(age[k],1,4)
    anchor <- centre[k,]-F[k,]*.194+Y[k,]*.165
    strike <- anchor+F[k,]*(.011+.119*pulse)
    segments3(V(rep(0,6),.165,0),anchor,.032,gleam,hub)
    segments3(anchor,strike,.021,C("#dcc79d"),hub)
    dots(anchor,.054,gleam,hub)
    dots(strike,.045,dye(C("#ffae31"),1+1.37*pulse),hub)
    a <- circle(241)
    for(q in 1:3){
        rr <- .338-.054*q; h <- .038+.057*q
        lines3(V(rr*cos(a),h,rr*sin(a)),.049,gleam,mat=hub)
    }
    dots(V(0,.133,0),.214,C("#1c5460"),hub)
    dots(V(0,.296,0),.093,C("#ffc967")*(1.71+pulse[1]*3),hub)
    dotAngle <- (0:15)*tau/16+tau*t
    dots(V(.165*cos(dotAngle),.283,.165*sin(dotAngle)),.0163,gleam,hub)
    arcX <- seq(0,(size-1)*pitch,length.out=243)
    rr <- inverse(arcX)
    for(j in 0:5){
        a <- (rr-initial)/.515+tau*j/6
        n0 <- unit(V(rr*cos(a)+.515*sin(a),0,rr*sin(a)-.515*cos(a)))
        lane0 <- V(rr*cos(a),0,rr*sin(a))
        lines3(lane0+n0*.137,.0036,C("#b39353"),mat=hub)
        lines3(lane0-n0*.137,.0036,C("#b39353"),mat=hub)
    }
    # Stepped brass border and colour inlay near the ends of the spirals.
    a <- circle(850)
    for(rad in c(.35,3.1,3.15,3.3,3.47,3.49)){
        lines3(V(rad*cos(a),0,rad*sin(a)),.008,gleam,mat=hub)
    }
    n0 <- 144; theta <- (0:(n0-1))*tau/n0
    segments3(V(3.16*cos(theta),0,3.16*sin(theta)),V(3.24*cos(theta),0,3.24*sin(theta)),.007,gleam,hub)
    w <- seq(-11,11,length.out=132)
    x <- rep(w,132); z <- rep(w,each=132)
    floor <- V(x,rep(-.008,length(x)),z)
    d <- sqrt(x^2+z^2)
    color <- mix(C("#06404c"),C("#10242f"),sat(d*.22))
    grid3(floor,132,color*(.84+.13*noise2(x*32,z*47)))
    finish(sqrt(sum(eye^2))-.21,.0083,c(4.4,13,.132),C("#315356"),.91,.011,.27,1.21,.91,1.12,1.13)
}
