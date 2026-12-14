# The folds of a (2,3) torus knot carry bundles of miniature drawn wires.
loop <- TRUE
lamps <- list(lamp(c(-.87,.74,.65),"#fff4dc",1.26,52,3.6),
              lamp(c(.28,1,-.52),"#ffcf8f",1.8,24,4),
              lamp(c(1,-.5,-.26),"#a6eaff",.84,56,5),
              lamp(c(-.4,.07,-.86),"#79bdd6",.33,32,3),
              lamp(c(.3,-1,.37),"#ed984a",.38,30,1.8))
brass <- material(lamps,.038,.955,.66,1,.38,.15,"#ffeac4",detail=function(n,r){
    dye(C("#fff9f0"),3.2*bell(r[,1]-.2*r[,2],-.59,.045)*smooth(r[,2],-.26,.1))+
    dye(C("#ffd28c"),2*bell(r[,2]+.15*r[,1],-.35,.07)*smooth(r[,1],.04,.4))})
coal <- material(lamps,.035,.95,.82,.83,.75,.025,"#ffb676")
gold <- C("#e2a456"); pale <- C("#ffe29a"); oxide <- C("#502507")
# A periodic torus normal avoids the camera-axis singularity of a facing ribbon.
forms <- function(u,a,offset=0){
    d <- 1.4+(.57+offset)*cos(3*u+a)
    p <- V(1.34*d*cos(2*u),.96*d*sin(2*u),(.72+offset)*sin(3*u+a))
    RY(RX(p,.79+.16*cos(a)),.12+.23*sin(a))
}
# Smooth a whole cycle of bounds in frequency space for the dolly.
bounds <- function(a) {
    q <- RZ(forms(circle(240),a),-.18-.19*sin(a)); z <- 6.75+.3*cos(a)-q[,3]
    y <- range(c((q[,2]+.337)/z,(q[,2]-.337)/z)); d <- diff(y)
    x <- range(c((q[,1]+.337)/z,(q[,1]-.337)/z))
    c(max(d/.93,diff(x)*9/16/.93),mean(x),mean(y))
}
route <- apply(t(sapply(0:143*tau/144,bounds)),2,function(y){
    f <- fft(y); f[8:138] <- 0
    Re(fft(f,inverse=TRUE))/144
})
frame <- function(t){
    a <- tau*t
    back <- sky("#02050c","#061216",list(glow(-.49,.16,.44,.26,"#325d75",.63,.68),
           glow(.36,-.29,.56,.37,"#863e15",.22,.18),glow(.27,.33,.24,.13,"#df7734",.18,-.5)))
    j <- floor(t*144); track <- route[j+1,]*(1-frac(t*144))+route[(j+1)%%144+1,]*frac(t*144)
    cam <- camera(c(0,0,6.75+.3*cos(a)),angle=atan(track[1]/2)*360/pi,roll=.18+.19*sin(a),
                  offset=c(.5-9/16*track[2]/track[1],.5+track[3]/track[1]),bg=back)
    shadow(cam,c(-.95,.83,.5),size=6.25,strength=.71)
    n <- 1100; u <- circle(n)
    path <- forms(u,a)
    tangent <- unit(forms(u+.0002,a)-forms(u-.0002,a))
    side <- unit(cross(tangent,forms(u,a,.1)-path))
    normal <- cross(side,tangent)
    placeWire <- function(i,rho,phi) path[i,]+normal[i,]*(rho*cos(phi))+side[i,]*(rho*sin(phi))
    # Dark continuous bundle
    i <- rep(seq_len(n),52); phi <- rep(circle(52),each=n)
    grid3(placeWire(i,.201,phi),n,C("#342114"),coal)
    # Helical filigree on six separate strands
    k <- rep(0:77,each=n); i <- rep(seq_len(n),78)
    arg <- tau*(k%/%13)/6+4*u[i]-2*a+.48*sin(6*u[i]+a)
    coil <- tau*(k%%13)/13+18*u[i]+a
    p <- placeWire(i,.206,arg)+normal[i,]*(.059*cos(coil))+side[i,]*(.059*sin(coil))
    col <- ramp(c("#894824","#e28134","#ffd776","#ffedbd"),(.5+.5*cos(k*13.72)))
    col[k%/%13%%3==2,] <- mul(col[k%/%13%%3==2,],c(.14,.19,.27))
    lines3(p,.0146,col,n,brass)
    # Gold tracing rings
    m <- 80; i <- rep(round(seq(1,n,length.out=43))[-43],each=m)
    phi <- rep(circle(m),42)
    connector <- exp(-44*(1-cos(u[i]-a+.25)))
    lines3(placeWire(i,.283,phi),.011,dye(pale,.87+connector*9),m,brass)
    for(sign in c(-1,1))dots(placeWire(i[1:42*m],.283,sign*pi/2),.021,dye(gold,1+connector[1:42*m]*24),brass)
    # Luminous capillaries
    i <- rep(seq_len(n),6); phase <- rep(0:5,each=n)
    q <- tau*(phase+.5)/6+4*u[i]-2*a+.48*sin(6*u[i]+a)
    pulse <- exp(-24*(1-cos(u[i]-a+phase*.12)))
    warm <- dye(C("#ff891e"),.22+10*pulse)
    lines3(placeWire(i,.25,q),.012,warm,n)
    # Glancing sparks and atmospheric dust
    N <- 1500; p <- V(runif(N,-4,4),runif(N,-2.6,2.6),runif(N,-4,2.6))
    p <- p+V(.24*cos(a+p[,3]),.13*sin(a+2*p[,1]),.14*cos(a+p[,2]))
    dots(p,.002+runif(N)^4*.013,dye(C("#ffe3aa"),runif(N)^7*.68+.005),blend=1)
    # A little brass dust is swept into the wake of the passing current.
    j <- seq(0,1,length.out=680)
    i <- 1+round((n-1)*frac(t-.13*j))
    phi <- runif(length(j),0,tau)+a
    sparks <- placeWire(i,.29+j*.87*runif(length(j)),phi)
    dots(sparks,.002+.008*runif(length(j))^3,dye(C("#ffad42"),(1-j)^2*runif(length(j))^3*11),blend=1)
    finish(5.41,.0062,c(5.9,10,.34),C("#173445"),.89,.029,.71,.64,1.22,1.15,roundBloom=TRUE)
}
