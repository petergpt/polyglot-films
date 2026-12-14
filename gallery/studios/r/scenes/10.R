# Icosahedral subdivision provides the topology of this prismatic geode.
source("field.R")
loop <- TRUE
ico <- function(level){
    phi <- (1+sqrt(5))/2
    a <- expand.grid(i=c(-1,1),j=c(-phi,phi))
    v <- unit(rbind(V(a$i,a$j,0),V(0,a$i,a$j),V(a$j,0,a$i)))
    i <- utils::combn(12,3)
    link <- function(k,j) mag(v[i[k,],]-v[i[j,],])<1.1
    q <- i[,link(1,2)&link(2,3)&link(1,3)]
    a <- v[q[1,],]; b <- v[q[2,],]; c <- v[q[3,],]
    for(j in seq_len(level)) {
        u <- unit(a+b); v <- unit(a+c); w <- unit(b+c)
        a <- rbind(a,b,c,u); b <- rbind(u,w,v,w); c <- rbind(v,u,w,v)
    }
    list(a=a,b=b,c=c,r=unit(a+b+c))
}
shell <- ico(2); heart <- ico(1)
turn <- function(p,axis,t){
    p*cos(t)+cross(axis,p)*sin(t)+axis*(rowSums(axis*p)*(1-cos(t)))
}
pearl <- material(list(lamp(c(-.73,.82,.24),"#fff2de",1.16,16,2.14),
                       lamp(c(.72,-.26,-.03),"#b8d9ff",.63,12,2.41),
                       lamp(c(-.13,-.74,-.34),"#ff94db",.28,32,2.0)),
                 c(.092,.101,.145),.81,.71,.81,.39,.19,"#85f9ff",2,
                 detail=function(n,r){
                     x <- r[,1]; y <- r[,2]
                     dye(C("#ffffff"),2.67*bell(y-.21*x,.61,.165))+
                         dye(C("#79fefa"),1.45*bell(x,-.83,.12))+
                         dye(C("#ffa5e5"),1.12*bell(y+.71*x,-.24,.19))+
                         dye(C("#ff9d2f"),.56*bell(y,-.57,.14))
                 })
rim <- material(key,.10,.76,.42,1.13,.63,.14,"#ffffec")
studioBG <- sky("#858eac","#d5d6e1",list(glow(-.47,.18,.82,.6,"#fff4df",1),
                          glow(.74,.029,.48,.69,"#b4d9ff",.77)))
frame <- function(t){
    a <- tau*t
    expansion <- .5-.5*cos(a)
    spin <- function(p)RZ(RX(RY(p,.81*sin(a)+.14),.39-.61*cos(a)),.17*sin(a)-.12)
    d <- 5.43+3.98*expansion
    eye <- c(1.04*sin(a-.5),1.45-.43*sin(a),d)
    cam <- camera(eye,c(0,-.094,0),angle=35.79+3.07*expansion,roll=.021*cos(a),bg=studioBG)
    shadow(cam,c(-.74,.84,.66),size=7.21,strength=.22,softness=19.48)
    r <- shell$r; n <- nrow(r)
    # A wave runs from pole to pole, pulling the facets into long kites.
    ripple <- .5+.5*sin(9*r[,1]+5*r[,3]-2*a+2.7*cos(4*r[,2]+a))
    pressure <- expansion*(.51+.49*ripple)
    axis <- unit(shell$a-shell$b)
    centre <- r*(1.22+pressure*.83)
    tilt <- expansion*(.71*sin(7*r[,2]-a)+.47*cos(3*r[,1]+a))
    angle <- expansion*(.83+1.23*ripple)
    vertex <- function(w){
        delta <- 1.18*(w-(shell$a+shell$b+shell$c)/3)
        spin(centre+turn(turn(delta,axis,tilt),r,angle))
    }
    A <- vertex(shell$a); B <- vertex(shell$b); E <- vertex(shell$c)
    top <- spin(centre+turn(r,axis,tilt)*(.079+.69*pressure))
    below <- spin(centre-r*(.135+.21*pressure))
    # Pearlescent tints are attached to triangular facets, not the camera.
    shade <- .5+.5*sin(6.48*r[,1]-2.64*r[,2]+1.52*r[,3]+1.39*sin(a))
    c0 <- ramp(c("#190f54","#7123df","#f598d3","#fff8ee","#3af9f7","#1c73fd","#180d5d"),shade)
    c1 <- mix(C("#dff9f9"),C("#ffcca3"),ripple)
    c2 <- mix(C("#39346d"),C("#367aab"),ripple)
    triangles(rbind(A,B,E,top,below),
              copies(n,c(1,2,4,2,3,4,3,1,4,1,2,5,2,3,5,3,1,5)),
              rbind(c0,c0*.94,c0*1.11,c1*1.09,c2),pearl)
    for(q in list(A,B,E)){
        segments3(q,top,.0042,c1*.91,rim)
        segments3(q,below,.0036,c2*.7,rim)
    }
    facets <- rbind(A,B,E)
    dots(facets,.0132,c1[rep(1:n,3),]*2.61,rim)
    # The cut edges catch light in a second, narrower fillet.
    for(edge in list(list(A,B),list(B,E),list(E,A))){
        segments3(edge[[1]],edge[[2]],.009,c2*.37,pearl)
        segments3(.84*edge[[1]]+.16*top,.84*edge[[2]]+.16*top,.004,c1*2.13,rim)
    }
    # Struts and the mechanism inside the geode.
    core <- function(p) RX(RY(p*.88,-a),.26)
    A <- core(heart$a); B <- core(heart$b); E <- core(heart$c)
    n <- nrow(A); p <- core(heart$r)*1.069
    c3 <- mix(C("#081127"),C("#476b89"),.5+.5*heart$r[,2])
    triangles(rbind(A,B,E,p),copies(n,c(1,2,4,2,3,4,3,1,4)),rbind(c3,c3,c3,c3*2.41),rim)
    segments3(A,B,.011,C("#ddfafb")*2.91)
    segments3(B,E,.011,C("#ddfafb")*2.91)
    segments3(E,A,.011,C("#ddfafb")*2.91)
    segments3(spin(.88*r),spin(centre),.013,C("#344870"),rim)
    dots(p,.052,C("#ffb951")*2.44,rim)
    # A rolling floor shadow gives the expansion a physical scale.
    floor <- -1.64-1.29*expansion
    n <- 194
    x <- rep(seq(-22,22,length.out=n),n); z <- rep(seq(-11,8,length.out=n),each=n)
    z <- sign(z)*abs(z)^1.46/2.21; x <- sign(x)*abs(x)^1.45/4.06
    y <- floor+.182*pmax(0,-3-z)^2
    dist <- ((x-.48)^2+.86*(z+.16)^2)/(.88+.87*expansion)^2
    pigment <- mix(C("#5a6492"),C("#f9e8ff"),sat(.56-.049*x-.082*z))
    pigment <- pigment*(1-.71*exp(-.78*dist))
    # Spectral footprints from the tipped mirrors on a curved cyclorama.
    light <- unit(c(.51,-1,.24))
    mirror <- spin(turn(r,axis,tilt))
    reach <- add(mirror*.63,light)
    b <- (floor-top[,2])/reach[,2]
    hit <- top+reach*b
    for(j in seq(1,320,by=5)){
        dx <- x-hit[j,1]; dz <- z-hit[j,3]
        v <- dx*mirror[j,1]+dz*mirror[j,3]
        w <- dz*mirror[j,1]-dx*mirror[j,3]
        weight <- (.79+.67*pressure[j])*exp(-(.72*v^2+22.6*w^2)-.059*(dx^2+dz^2))
        pigment <- pigment+dye(c0[j,]^1.24,weight)
    }
    grid3(V(x,y,z),n,pigment)
    # Short-lived specular stars pass between edges as the prisms turn.
    intensity <- pmax(0,dot(mirror,unit(c(-.36,.41,.85))))^55
    spots <- top+mirror*.014
    dots(spots,.18,dye(C("#fff4d2"),intensity*1.57),blend=1)
    for(j in c(.16,1.73)){
        for(sign in c(-1,1)){
            dir <- c(cos(j),sin(j),0)*sign
            segments3(spots,spots+dye(dir,.17*intensity),.007,dye(C("#fff5dc"),intensity*1.47),blend=1)
        }
    }
    finish(d-.62,.006,c(d+.1,d+6,.26),C("#a8b3cb"),.98,.018,.41,.96,.73,1.21,.93)
}
