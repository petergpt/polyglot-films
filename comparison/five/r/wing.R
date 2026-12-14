# A patch of overlapping cover scales at high magnification.
# Coordinates on the membrane undergo a travelling bend as it flexes.
wingPos <- function(x,y,t){
  wave <- .0033*x-.0021*y+2.36*t
  cbind(x+21*sin(wave)+11*cos(.007*y-.89*t),y+26*sin(wave+1.03)+8*sin(.006*x-1.6*t))
}
# Each scale is an individual lattice ending in a serrated margin. Its tilt
# changes the incidence of the light on the narrow lamellae.
scales <- local({
  row <- rep(25:-11,each=36)
  column <- rep(-12:23,37)
  u <- (column+.5*(row%%2))*101+fuzz(length(row),7)
  v <- row*84+fuzz(length(row),10)
  px <- u*.905+v*.425+36*sin(v*.008+u*.004)
  py <- -u*.425+v*.905+35*sin(u*.005)
  n <- length(px)
  keep <- which(px > -310 & px < 2081 & py > -326 & py < 1234)
  data.frame(x=px,y=py,u=u,v=v,w=runif(n,106,146),h=runif(n,158,224),
             lean=fuzz(n,.128),tooth=sample(3:6,n,replace=TRUE),shade=runif(n,.76,1.19),
             phase=fuzz(n,.24),bend=fuzz(n,.08),density=sample(18:28,n,replace=TRUE))[keep,]
})
# The fixed lattice is parametrised once, then posed in 3-D foreshortening
# and lit separately on every frame. Ridges and their crosslinks share edges.
lattices <- lapply(seq_len(nrow(scales)),function(i) {
  iw <- scales$w[i]; ih <- scales$h[i]
  teeth <- scales$tooth[i]; bend <- scales$bend[i]
  s <- scales$phase[i]; R <- scales$lean[i]
  shape <- function(u,z){
    v <- u+s*.12*sin(5*u)+.009*sin(18*u+s*4)
    end <- 1-.112*(2*u-1)^2+.034*cos(tau*teeth*v)+.014*sin(tau*2.8*u+s*9)+.0056*sin(79*u)
    y <- z*end
    X <- iw*((u-.5)*(.36+.66*sin(.55*pi*y)^.83)+bend*sin(y*pi)+.01*sin(9*y+s*10))
    Y <- ih*y
    cbind(X,Y)
  }
  z <- ramp(13)
  border <- shape(ramp(66),1)
  p <- rbind(shape(0,z),border,shape(1,rev(z)))
  n <- scales$density[i]; m <- 13
  u <- rep((1:n-.39)/n,each=m); z <- rep(seq(.065,.999,length.out=m),n)
  shade <- runif(n,.41,.78)
  strand <- shape(u,z)
  edge <- shape(u-.34/n,z)
  tint <- runif(n,.08,.49)
  v <- seq(.38,.99,length.out=25)
  sub <- shape(rep(ramp(11),length(v)),rep(v,each=11))
  m2 <- 9
  u <- rep((1:n-.71)/n,each=m2)
  high <- rep(runif(n,.66,.958),each=m2)
  bright <- shape(u,high+rep(seq(-.113,.012,length.out=m2),n))
  flecks <- shape(runif(14,.02,.98),runif(14,.54,.99))
  list(poly=p,p=rbind(strand,edge,sub,bright,border,move(border,0,-2.7)),
       sizes=c(rep(m,n*2),rep(11,length(v)),rep(m2,n),66,66),
       widths=c(rep(c(iw/n*.53,iw/n*.26),each=n),runif(length(v),.41,1.1),runif(n,.62,1.94),1.47,1.26),
       shade=shade,n=n,tint=tint,links=runif(length(v),.08,.4),spark=runif(n,.19,.81),
       flecks=flecks,rx=runif(14,.46,1.67),ry=runif(14,.78,2.72),fa=runif(14,.13,.79))
})
cover <- function(t) {
  rect(0,0,1920,1080,ink("030c1b"))
  N <- nrow(scales)
  with(scales,{
    pos <- wingPos(x,y,t)
    wave <- .0033*x-.0021*y+2.36*t
    tilt <- -.463+lean+.11*cos(wave)+.235*cos(.0037*u+.0019*v)
    tilt <- tilt+.037*sin(.017*y-3.1*t)
    # Moving iridescence rides over an underlying band of amber markings.
    field <- .63*sin(.0039*u+.36*sin(v*.007)+.6*cos(t*1.7))+.32*sin(v*.004-.7*t)
    marking <- .7*cos(.0038*u-.0024*v+.31*sin(v*.005))+.3*sin(.0074*u+1.14)
    flash <- cos(wave+.8*sin(.0037*v)+phase)
    gold <- sat(sm(.54,.91,marking+.24*flash)+.93*sm(.85,1.15,flash+field*.39+phase))
    green <- sm(-.51,.52,field*.89+.68*flash+phase+.22)
    bright <- (.63+.36*sq(cos(.61*wave-.0038*v+phase))+.16*sin(.009*v+phase*6))*shade
    shadow <- .52+.48*sm(-.85,-.28,marking)
    bright <- sat(bright*shadow*1.16,.32,1.43)
    red <- mix(15+green*2,262,gold)*bright
    grn <- mix(109+green*116,142+39*(.5+.5*flash),gold)*bright
    blu <- mix(257-green*96,39,gold)*bright
    for(i in seq_len(N)){
      saveG()
      pose(pos[i,1],pos[i,2],tilt[i],1,.964+.056*cos(wave[i]))
      ih <- h[i]; M <- lattices[[i]]
      r <- red[i]; g <- grn[i]; b <- blu[i]
      lit <- function(f,a=1,white=0) rgb8(r*f+white,g*f+white,b*f+white,a)
      p <- M$poly
      poly(move(p,6,13),ink("000308",.67))
      poly(move(p,2,6),ink("030715",.74))
      poly(p,linear(0,ih*.23,0,ih*1.048,lit(c(.19,.58,1,.79,.25)),c(0,.28,.68,.84,1)))
      flare <- sat((.5+.5*sin(phase[i]*6+wave[i]+.017*x[i]))*.69+.34)
      cols <- c(lit(.057,M$shade),lit(1.41,M$tint,59),lit(.18,M$links),lit(1.78,M$spark*flare,63),
                lit(1.62,.68,21),lit(.23,.57))
      paths(M$p[,1],M$p[,2],cols,M$widths,M$sizes)
      oval(M$flecks[,1],M$flecks[,2],M$rx,M$ry,lit(1.57,M$fa*flare,72))
      restore()
    }
  })
}
# Reflected environment on a hemispherical map, built from scratch in R.
skyMap <- function(t) {
  canvas(7,TRUE)
  rect(0,0,1920,1080,linear(0,0,0,1080,ink(c("f1feff","b8f7ff","3a86ac","131b31","041122","253653","fffccc")),c(0,.16,.35,.51,.62,.84,1)))
  n <- 240; x <- runif(n,0,1920); y <- runif(n,20,511)
  r <- runif(n,14,145)
  oval(x,y,r,r*.68,ink("0d2939",runif(n,.21,.77)))
  for(i in 1:17){
    x <- runif(1,0,1920);y <- runif(1,68,478)
    glow(x,y,runif(1,54,211),runif(1,33,133),ink("b6fff1",runif(1,.3,.94)))
  }
  # The bright sky and deep shadow of leaves bias the reflected field.
  glow(408,205,543,193,ink("f8ffff",.94),-.26)
  oval(443,196,246,41,ink("efffff",.74),-.299)
  oval(749,103,42,15,ink("f3ffff",.96),-.16)
  glow(1457,921,346,173,ink("ffd793",.91))
}
mainPath <- function(t) {
  x <- 239+232*t+6*sin(5.12*t)
  y <- 211+99*t+17*sin(2.45*t)
  as.double(wingPos(x,y,t))
}
# Two small stationary drops ride the same flexible membrane. At each
# collision the projected surfaces first touch at the programmed time.
radii <- c(164,86,111)
times <- c(2,3.5)
radiusAt <- function(t) {
  w <- sm(times+.058,times+.348,t)
  (radii[1]^3+sum(radii[2:3]^3*w))^(1/3)
}
resting <- local({
  out <- matrix(0,2,2)
  for(i in 1:2){
    tm <- times[i]; ang <- c(.21,.46)[i]
    contact <- mainPath(tm)+(radiusAt(tm)+radii[i+1])*c(cos(ang),sin(ang))
    v <- contact
    for(j in 1:7)v <- v+contact-as.double(wingPos(v[1],v[2],tm))
    out[i,] <- v
  }
  out
})
# A smooth minimum between cap distance fields creates the narrow water neck.
# Later, a damped quadrupole mode rings around the combined cap.
bead <- function(t,big=TRUE,index=0){
  if(big) {
    center <- mainPath(t);radius <- radiusAt(t)
    age <- t-times
    merge <- which(age>=0 & age<.43)
    w <- pmax(0,age-.187)
    osc <- sum(.185*exp(-4.8*w)*sin(27*w))
    ang <- .36+.063*sin(t*6)
    a <- 1+osc+.014*sin(t*9.4)
    b <- 1-osc-.012*sin(t*9.4)
  } else {
    center <- as.double(wingPos(resting[index,1],resting[index,2],t))
    radius <- radii[index+1]; merge <- integer(0)
    ang <- .24; a <- 1.003; b <- .995
  }
  lo <- center-1.23*radius;hi <- center+1.23*radius
  if(length(merge)){
    j <- merge[1]; q <- age[j]
    other <- as.double(wingPos(resting[j,1],resting[j,2],t))
    other <- mix(other,center,sm(.031,.409,q))
    r2 <- radii[j+1]*(1-.76*sm(.102,.419,q))
    hi <- pmax(hi,other+1.22*r2);lo <- pmin(lo,other-1.22*r2)
  }
  X <- seq(floor(lo[1]),ceiling(hi[1]),by=2.25)
  Y <- seq(floor(lo[2]),ceiling(hi[2]),by=2.25)
  x <- rep(X,length(Y));y <- rep(Y,each=length(X))
  dx <- x-center[1];dy <- y-center[2]
  x0 <- (dx*cos(ang)+dy*sin(ang))/a
  y0 <- (-dx*sin(ang)+dy*cos(ang))/b
  dist <- sqrt(x0*x0+y0*y0)-radius
  nx <- (x0*cos(ang)-y0*sin(ang))/radius
  ny <- (x0*sin(ang)+y0*cos(ang))/radius
  if(length(merge)){
    ox <- x-other[1];oy <- y-other[2]
    d2 <- sqrt(ox*ox+oy*oy)-r2
    k <- 18+116*sm(0,.158,q)
    f <- sat(.5+.5*(dist-d2)/k)
    dist <- mix(dist,d2,f)-k*f*(1-f)
    nx <- mix(nx,ox/r2,f);ny <- mix(ny,oy/r2,f)
    localR <- mix(radius,r2,f)
  } else localR <- radius
  outline <- contourLines(X,Y,matrix(dist,length(X),length(Y)),levels=0)
  # Surface normal and reflection vector. Steep sides darken the outer ring.
  rho <- sqrt(nx*nx+ny*ny)
  nz <- sqrt(sat(1-rho*rho))
  opacity <- sm(.81,-1.37,dist)
  shift <- localR*(.445+.205*rho*rho-.56*sm(.86,1.015,rho))
  # The refraction displacement is applied directly to wing coordinates.
  fx <- x-shift*nx
  fy <- y-shift*ny
  mesh(1,8,X,Y,fx,fy,opacity)
  # Limit high spatial frequencies in the narrow neck where adjacent rays
  # reach very different parts of the membrane.
  if(length(merge))mesh(2,15,X,Y,fx,fy,.71*opacity*sm(.53,.065,abs(f-.5))*sm(.325,.155,q))
  # Reflection of the soft sky on the wet surface.
  U <- 960+920*nx*2*nz+16*sin(1.8*t)
  V <- 540+511*ny*2*nz+12*cos(.96*t)
  fresnel <- sat(.105+.87*(1-nz)^2.1+.13*sm(.06,-.61,ny))
  mesh(7,9,X,Y,U,V,opacity*fresnel)
  # Dark peripheral absorption, a reflected dark horizon and caustic ribbons.
  rim <- sm(.722,.973,rho)
  dark <- sat(.64*rim+.53*exp(-sq((rho-.9)/.091))*
              sm(.8,-.1,nx+ny)+.1*sm(.5,-.68,ny)+.47*sm(-6,1,dist),0,.97)
  mesh(10,11,X,Y,x,y,dark*opacity)
  glowArc <- sm(-.43,.62,.84*ny+.48*nx)
  bottom <- exp(-sq((rho-.872)/.063))*glowArc
  outer <- exp(-sq((rho-.972)/.013))*(.43+.39*sin(4*nx))
  spec <- function(x0,y0,rx,ry,angle=0){
    dx <- nx-x0;dy <- ny-y0
    r2 <- sq((dx*cos(angle)+dy*sin(angle))/rx)+sq((dy*cos(angle)-dx*sin(angle))/ry)
    exp(-r2)
  }
  z <- .079*sin(2.71*t+center[1]*.0037)
  hot <- 1.98*spec(-.421+z,-.575,.246,.056,-.597)+
         .55*spec(-.438+z,-.549,.361,.125,-.591)+
         1.35*spec(-.131+z,-.729,.074,.035,-.31)+
         1.84*spec(.672,.517+z,.031,.084,.48)+
         .78*spec(-.726,-.283,.042,.076,.55)
  if(length(merge))hot <- hot+.43*(1-abs(2*f-1))^2*sm(.31,.1,q)
  hot <- hot+1.3*spec(-.21+z,-.73,.028,.023)+.82*spec(.53,.614,.097,.017,-.62)
  light <- sat(hot+.59*bottom+outer+.093*spec(-.29,-.43,.66,.59))
  mesh(12,13,X,Y,x,y,light*opacity)
  # The shadow lags the actual rim, including the transient dumbbell outline.
  canvas(5)
  for(p in outline){
    paths(p$x+15,p$y+23,ink("000713",.89))
    paths(p$x+14,p$y+24,ink("001120",.86),radius*.19)
  }
  canvas(14)
  for(p in outline){
    paths(p$x,p$y,ink("051829",.79),3.63)
    paths(p$x-1,p$y-1,ink("d3ffff",.48),1.42)
  }
  glow(center[1]+radius*.58,center[2]+radius*.85,radius*.78,radius*.17,ink("b5feff",.54),-.6)
}
paint <- function(t) {
  canvas(1,TRUE);cover(t)
  # Only the narrow band around the moving drop lies on the focal plane.
  canvas(2,TRUE);blur(1,2,4.34,2)
  canvas(3,TRUE)
  X <- seq(0,1920,12);Y <- seq(0,1080,12)
  x <- rep(X,length(Y));y <- rep(Y,each=length(X));focus <- mainPath(t)
  d <- sqrt(sq(.49*(x-focus[1]))+sq(y-.245*x-focus[2]+.245*focus[1]))
  mesh(2,3,X,Y,sat(x,4,1916),sat(y,4,1076),sm(226,707,d)*.967)
  canvas(0);layer(1);layer(3)
  skyMap(t)
  for(i in c(5,8,9,11,13,14,15))canvas(i,TRUE)
  canvas(10,TRUE);rect(0,0,1920,1080,ink("010c1e"))
  canvas(12,TRUE);rect(0,0,1920,1080,ink("f1ffff"))
  bead(t)
  for(j in 1:2)if(t<times[j])bead(t,FALSE,j)
  canvas(6,TRUE);blur(5,6,12,2)
  canvas(0)
  layer(6);layer(8);layer(15);layer(9);layer(11);op(SCREEN);layer(13);op(OVER);layer(14)
  rect(0,0,1920,1080,radial(968,538,1150,ink("000c20",c(0,.024,.56)),c(0,.51,1)))
}
