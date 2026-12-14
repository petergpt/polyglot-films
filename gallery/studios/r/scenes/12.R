# A paper crane rides a travelling fluted surface.
source('field.R')
loop <- TRUE
l <- list(lamp(c(-.77,.61,.43),"#fff5dc",1.64,21,.39),
          lamp(c(.79,.65,-.66),"#fff5e1",1.35,26,1.06),
          lamp(c(-.16,-.73,-.55),"#fff9e6",.6,23,.63))
lacquer <- material(l,base=c(.245,.133,.19),metal=.87,spec=.58,edge=.047,edgeColor="#ffcc8f")
gold <- material(l,base=.4,metal=.87,spec=2.4,edge=.24,edgeColor="#ffc878")
grey <- c("#151629","#252536","#81838c","#dfdbce","#fffdf1")
# Every 18 ribs the whole structure repeats. Their orientation changes along
# the flight corridor, deflecting the bright and dark bands.
nu <- 119L; nv <- 1065L
arc <- rep(circle(nu),nv)
xx <- rep(seq(-12,44,length.out=nv),each=nu)
corridor <- function(phase){
    k <- tau*xx/(.92*18)+phase
    fluting <- 18*k+3.86*sin(2*arc+.86*sin(phase)-k)+1.9*sin(3*arc+k)
    f <- cos(fluting)
    r <- 6.68+.29*f+.66*sin(3*arc-k)+.43*sin(2*arc+k+1.65)+.27*cos(arc-k)
    y <- .88*r*cos(arc)+.48*sin(k)
    z <- 1.16*r*sin(arc)+.53*cos(k)
    lum <- .51+.52*cos(fluting-.91)+.064*cos(arc-k)+.103*sin(arc-.71)
    color <- ramp(grey,lum)*(.69+.78*(sin(3*arc-k*2)^2))
    grid3(V(xx,y,z),nu,color)
}
crane <- function(phase,anchor){
    flap <- sin(4*phase+.77)
    bank <- .36*sin(phase+.44)+.141*sin(2*phase)-.04*flap
    pitch <- .079*sin(2*phase+.4)+.068*cos(4*phase+.37)
    applyPose <- function(p) add(RY(RZ(RX(p,bank),pitch),.166*cos(phase+.88)),anchor)
    facet <- function(p,idx,col){
        hue <- t(col2rgb(col)/255)^2.2
        triangles(applyPose(p[idx,]),seq_along(idx),hue[rep(seq_along(col),each=3),],lacquer)
    }
    edge <- function(p,idx,col="#ffad51",r=.0026){
        lines3(applyPose(p[idx,]),r,C(col),2,mat=gold)
    }
    # A triangular repeat of fine gold leaf sits just above each fold.
    border <- function(p,edgeA,edgeB,centre,count,spacing=.12){
        a <- p[edgeA,]; b <- p[edgeB,]; c <- p[centre,]
        uv <- function(x,d) dye(a,(1-d)*(1-x))+dye(b,x*(1-d))+dye(c,d+0*x)
        sx <- (0:(count-1))/count; ex <- sx+1/count
        tip <- uv((sx+ex)/2,spacing)
        left <- uv(sx,.016); right <- uv(ex,.016)
        p1 <- rbind(left,tip,left)
        p2 <- rbind(tip,right,right)
        cen <- (left+tip+right)/3
        t <- rbind(cen,cen,cen)
        segments3(applyPose(p1),applyPose(p2),.0026,C("#ffac43"),gold)
        segments3(applyPose(p1),applyPose(t),.0016,C("#ffd787"),gold)
        dots(applyPose(cen),.005,C("#fff1af"),gold)
    }
    for(side in c(-1,1)){
        # Two faces of the pyramid, each cut diagonally to meet a wing.
        body <- rbind(c(-.68,.01,0),c(.66,.01,0),c(0,.56,0),c(0,-.36,0),
                      c(0,.09,.32*side),c(-.04,-.18,.161*side))
        facet(body,c(1,5,3,2,3,5,1,5,6,2,6,5,1,6,4,2,6,4),
              c("#d32129","#ef2327","#87011a","#c41424","#ff1924","#af0920"))
        edge(body,c(1,5,2,5,1,3,2,3),"#fa7f3e",.0019)
        # Broad triangular wings hinge along the sides of the body.
        a <- .39+.54*flap+.072*side*sin(phase+.62)
        u <- c(-.018,sin(a),side*cos(a)); n <- c(0,cos(a),-side*sin(a))
        q <- c(0,.066,.256*side)
        wing <- rbind(q+c(-.57,0,0),q+c(.55,0,0),q+n*.039,
                      q+1.84*u+c(-.27,.037*cos(4*phase),0),
                      q+.88*u+c(-.67,.013,0),q+.88*u+c(.52,.013,0),
                      q+.86*u+n*.118+c(-.06,0,0))
        hinge <- rbind(wing[1:3,],body[c(1,2,5,6),])
        facet(hinge,c(4,1,6,1,6,3,2,3,6,5,6,2,4,7,1,5,2,7,1,3,7,2,3,7),
              c("#b71822","#e61125","#e1201c","#b71b20","#91121d","#be161d","#ae0d19","#d3131e"))
        facet(wing,c(1,3,5,3,5,7,3,6,7,3,6,2,5,7,4,7,6,4),
              c("#ee1124","#d41220","#ff2728","#d71a21","#fd1421","#e8171f"))
        edge(wing,c(1,5,5,4,4,6,6,2),"#ffb049",.0032)
        edge(wing,c(3,7,7,4),"#ffefd1",.0025)
        border(wing,1,5,3,10,.158)
        border(wing,5,4,7,12,.157)
        border(wing,6,4,7,12,.157)
        border(wing,2,6,3,10,.158)
        # The beak reverses the last fold of the neck.
        neck <- rbind(c(.24,-.116,0),c(.65,.004,0),c(1.318,.93,0),c(1.29,1.018,0),
                      c(.52,.033,.081*side),c(1.247,.901,.032*side),
                      c(1.655,.693,0),c(1.396,.979,0))
        neck[,2] <- neck[,2]+.051*cos(4*phase-.69)*smooth(neck[,1],.61,1.6)
        facet(neck,c(1,5,6,5,2,3,3,6,5,4,6,1,4,6,8,6,8,7,6,3,7),
              c("#ad1326","#ff2225","#e61e22","#ec242b","#ff6041","#e2161d","#a20d23"))
        edge(neck,c(1,4,4,8,8,7,2,3,6,7))
        tail <- rbind(c(-.27,-.125,0),c(-.65,.024,0),c(-.47,.102,.137*side),
                      c(-1.63,.829+.087*sin(4*phase-.9),0))
        facet(tail,c(1,3,4,3,4,2,1,3,2),c("#bb1323","#f91c2b","#d92020"))
        edge(tail,c(3,4,2,4,1,4))
        border(tail,3,4,2,15,.25)
    }
}
frame <- function(t){
    phase <- tau*(t+.25)
    anchor <- c(0,.269*sin(2*phase-.84)-.116*sin(4*phase+.3),.64*sin(phase-.22))
    bearing <- .777-.756*cos(phase)
    d <- 5.39-.13*sin(phase)
    dip <- exp(9.4*(cos(phase-.94)-1))
    eye <- c(-d*sin(bearing),1.1+.67*sin(phase+.295)-1.18*dip,d*cos(bearing))
    aim <- anchor*.71+c(.245,.305+.174*sin(4*phase+.6)-.345*dip,0)
    cam <- camera(eye,aim,angle=42.5,roll=.112*sin(phase),bg=sky("#fffcf4","#fffcf4",strength=1.94))
    corridor(phase)
    shadow(cam,c(-.71,.97,.47),size=5.4,strength=.57,bias=.94,softness=3.3)
    crane(phase,anchor)
    # Flecks of gold leaf wake behind each wingtip.
    n <- 395; sign <- sample(c(1,-1),n,TRUE)
    age <- frac(runif(n)+t*2)
    rad <- smooth(age,0,.07)*(1-age)*runif(n,.01,.034)
    a <- tau*runif(n)+age*pi*2
    b <- phase-pi*age
    flap <- sin(4*b+.77)
    turn <- .39+.54*flap+.072*sign*sin(b+.62)
    p <- V(-.303,.066+1.84*sin(turn)+.037*cos(4*b),sign*(.256+1.84*cos(turn)))
    p <- RX(p,.36*sin(b+.44)+.141*sin(2*b)-.04*flap)
    p <- RZ(p,.079*sin(2*b+.4)+.068*cos(4*b+.37))
    p <- RY(p,.166*cos(b+.88))
    p <- p+V(-age*8.28,.269*sin(2*b-.84)-.116*sin(4*b+.3)+age*(sin(a)-.9),
             .64*sin(b-.22)+age*cos(a))
    u <- V(rad*cos(a),rad*sin(a),0)
    v <- V(0,-rad*sin(4*a),rad*cos(4*a))
    triangles(rbind(p+u,p-u,p+v,p-v),copies(n,c(1,2,3,1,2,4)),
              dye(C("#ffd45e"),rep(smooth(age,.0,.056)*(1-age)*3,4)),gold)
    finish(sqrt(sum((eye-aim)^2)),.006,c(8,45,1),C("#fffcf4")*1.94,
           .71,.017,.169,1.85,.71,1.21,1.4)
}
