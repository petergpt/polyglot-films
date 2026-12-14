# View just above the waterline. A moving transverse profile overturns as
# the point of impact travels away from us along the breaking crest.
horizon <- 613
sun <- c(1578,408)
seaSky <- function(t){
  rect(0,0,1920,1080,linear(0,0,0,657,ink(c("224762","52768b","edaa79","ffdfa2","ffda9d")),c(0,.32,.67,.85,1)))
  glow(1538,422,962,609,ink("ffce8c",.87))
  # Wind-sheared high cloud.
  n <- 281
  y <- runif(n,-34,583)
  y <- 89*round(y/89)+fuzz(n,32)
  x <- runif(n,-191,2387)-t*29
  r <- runif(n,43,319)
  oval(x,y,r,r*runif(n,.019,.082),ink("4c5974",runif(n,.015,.074)*sm(608,209,y)),.042)
  oval(x,y+10,r*.82,r*.023,ink("fff9c6",runif(n,.014,.116)),.042)
  for(i in 1:3)glow(sun[1],sun[2],c(707,398,187)[i],c(515,301,191)[i],ink(c("ffd375","ffd966","fff399")[i],.79))
  oval(sun[1],sun[2],68,68,ink("fffde2"))
  glow(sun[1],sun[2],209,126,ink("ffffcf",.84))
  # A distant bank of sea fog.
  for(i in 1:3){
    x <- seq(-86,2027,9)
    y <- 544+18*i+13*sin(x*.014+1.23*i+.19*t)+4*sin(.036*x+.98*t)+2*cos(.075*x+.7*t)
    paths(c(x,2028,-90),c(y,675,675),ink(c("866b66","c88966","bb7758")[i],.17))
  }
  glow(sun[1],587,382,211,ink("fff9b6",.76))
}
# Project a choppy Gerstner surface into a mesh, and shade the facets
# according to the slope in two directions. The same grid renders foreground
# swells and the sunlit passage beyond the breaking wave.
seaGrid <- function(t,near=FALSE){
  n <- 243;m <- if(near)38L else 72L
  X <- seq(-183,2143,length.out=n)
  y0 <- if(near)seq(247,631,length.out=m)else 3+647*ramp(m)^1.39
  x <- rep(X,m);y <- rep(y0,each=n)
  sx <- (x-960)/y;z <- 1048/y
  h <- 0; a <- 0;b <- 0
  for(j in 1:6) {
    freq <- c(3.18,7.4,12.06,21,35,66)[j]
    phase <- freq*(z+c(.43,-.24,.39,-.16,.28,.185)[j]*sx)-t*c(3.39,4.27,5.9,7.25,10.56,12.17)[j]+j
    amplitude <- c(.105,.054,.039,.023,.012,.007)[j]
    h <- h+amplitude*sin(phase)
    a <- a+amplitude*freq*cos(phase)
    b <- b+amplitude*freq*sin(phase*.93+j)
  }
  xx <- matrix(x+6*b,n,m); yy <- matrix(horizon+y*(1+h),n,m)
  sky <- sat(.5+.3*a+.09*b)
  glint <- exp(-sq((x-sun[1]-43*b)/(49+.294*y))) * sat(.43+.51*a+.16*b)^2
  spark <- sm(.61,1.47,a)*sm(.1,1.27,h*7)
  haze <- .74*exp(-y/78)
  c1 <- sat((y-81)/414)
  R <- mix(14+34*sky+20*h,4+23*sky,c1)
  G <- mix(84+60*sky,33+87*sky,c1)
  B <- mix(105+52*sky,49+84*sky,c1)
  R <- mix(R,255,haze*.63)+glint*280+spark*106
  G <- mix(G,210,haze*.7)+glint*158+spark*99
  B <- mix(B,160,haze*.7)+glint*64+spark*83
  color <- matrix(rgb8(R,G,B),n,m)
  # Build continuous quad strips. Slight overlaps avoid pinholes between ripples.
  corners <- function(p)rbind(as.vector(p[-n,-m]),as.vector(p[-1,-m]),as.vector(p[-1,-1]),as.vector(p[-n,-1]))
  aa(1);paths(corners(xx),corners(yy),color[-n,-m],0,4);aa()
  # Break long reflections into strokes and scattered peaks.
  k <- which(glint>.47 | spark>.17)
  if(near){
    idx <- which(sky>.75 & h>.027)
    ii <- idx[idx>n & idx<length(x)-n & idx%%n>2 & idx%%n<n-2]
    k0 <- ii-(ii%%2)
    front <- c(-1,0,1,2)
    ind <- outer(front,k0,"+")
    wave <- .5+.5*cos(x[k0]*.044+y[k0]*.061+2*t)
    paths(xx[ind],yy[ind],ink("95dcde",wave*.31),.61+wave*1.32,4)
  }
  if(length(k)>0){
    len <- 4+.06*y[k]
    line(xx[k],yy[k],xx[k]+len,yy[k]+3.6*sin(.02*xx[k]+a[k]*.7),
         pal("8dbfc3","fffedf",sat(glint[k]*1.36),sat(.15+glint[k]+spark[k])),.65+y[k]*.0045)
  }
}
# Cross sections use common landmarks along the material. The moving lip
# accelerates downward after it has pitched out beyond the hollow.
section <- function(t,d=0){
  time <- t-2.85*d
  lift <- sm(-.65,1.56,time)
  curl <- sm(.44,2.34,time)
  plunge <- sat((time-1.73)/2.02)
  fall <- plunge^1.86
  hit <- sm(3.75,4.53,time)
  relax <- sm(4.03,5.45,time)
  x <- 186+278*lift+132*curl+194*plunge+271*hit
  y <- 306-191*lift+12*fall+286*hit+98*relax
  y0 <- 827+22*sin(.9*t-2*d)
  # From windward slope, over the crest, down the falling sheet and
  # back under the arch onto the flattening trough.
  p <- p2(-790,478-76*lift,
         x-642,y+117+88*lift,
         x-384,y+56+28*lift,
         x-172,y+9,
         x-35,y,
         x+84,y+18+13*fall,
         x+131+94*curl+42*plunge,y+58+58*fall,
         x+162+134*curl+79*plunge,y+107+94*fall,
         x+192+140*curl+74*plunge,y+169+151*fall,
         x+221+121*curl+73*plunge,y+224+242*fall,
         x+257+79*curl+74*plunge,y+286+516*fall-124*curl,
         x+288-55*curl+80*plunge,y+337+455*fall-142*curl,
         x+325-220*curl+59*plunge,y+389-258*curl+176*fall,
         x+366-440*curl+18*plunge,y+426-289*curl+19*fall,
         x+412-604*curl,y+461-245*curl,
         x+513-736*curl,y+512-176*curl,
         x+636-823*curl,y0-177-74*curl,
         x+742-801*curl,y0-71,
         x+882-689*curl,y0,
         x+1035-481*curl,y0+23,
         x+1220-170*curl,y0+39,
         x+1630,y0+76)
  # A smooth, unbroken shoulder precedes the jet.
  p[8:17,2] <- mix(mix(y,y0,c(.164,.22,.29,.38,.47,.56,.638,.716,.777,.839)),p[8:17,2],curl)
  # Collapse the launched sheet into the impact bed.
  p[8:17,2] <- mix(p[8:17,2],c(541,650,730,815,818,813,807,802,799,792),hit)
  # Adjust the contour of the new hook before its leading edge starts to dive.
  p[8:10,2] <- p[8:10,2]-curl*c(12,52,99)*(1-hit)
  # Perspective along the receding breaker.
  s <- 1-.74*d
  p[,1] <- 2261+s*(p[,1]-2261)
  p[,2] <- horizon+(p[,2]-horizon)*s+7*sin(2*t+13*d)
  p
}
# Save a fine strip of points along each cross section so surface filaments
# can be traced continuously across multiple sections.
roll <- function(t,d,n=178) {
  p <- section(t,d)
  curve2(p,n)
}
# Far wall exposed through the overturning lip.
farWall <- function(t){
  d <- seq(sat((t-3.77)/2.85),1,length.out=211)
  crest <- t(vapply(d,function(z)section(t,z)[5,],c(0,0)))
  crest[,2] <- crest[,2]+5*sin(38*d-3*t)+3*sin(113*d+t)
  front <- curve2(rbind(c(-210,crest[1,2]+364),c(crest[1,1]-704,crest[1,2]+205),
              c(crest[1,1]-235,crest[1,2]+64),c(crest[1,1]-102,crest[1,2]+8),crest[1,]),87)
  front[,2] <- front[,2]+5*sin(front[,1]*.035-5*t)+2*sin(front[,1]*.13+6*t)
  p <- rbind(front,crest,c(2268,596),c(2300,869),c(-60,979),c(-60,crest[1,2]+300))
  saveG();poly(p,0,-1)
  rect(-5,0,1930,977,linear(0,135,0,907,ink(c("175b60","1a9986","46b990","14888b","103c56","0d2a42")),c(0,.24,.4,.56,.75,1)))
  glow(1468,495,597,314,ink("9bffad",.87),.05)
  glow(1642,529,335,176,ink("ffe477",.75))
  c <- section(t,0)[5,]
  glow(c[1]+183,c[2]+412,684,489,ink("021729",.91))
  glow(c[1]+101,c[2]+382,466,337,ink("011827",.87*sm(.75,2,t)))
  glow(c[1]+173,c[2]+240,339,165,ink("012532",.72*sm(.75,2,t)))
  farVeins(t)
  restore()
  poly(crest,ink("dcffce",.77),4.4)
  farMist(crest,t)
  if(t>3.74){
    # The next section of the crest continues to overturn behind the foam.
    saveG()
    a <- sm(3.74,4.17,t)
    oval(front[,1],front[,2],a*(14+5*sin(1:87)),a*(9+5*cos(1:87)),ink("c9fce6",.67*a))
    restore()
  }
}
body <- function(t){
  p <- roll(t,0,338)
  P <- rbind(p,c(2485,1000),c(-930,1080),c(-941,470))
  saveG();poly(P,0,-1)
  rect(0,0,1920,1080,linear(0,0,0,1030,ink(c("0b715f","41c38e","169b96","074e63","084454","095267","1f9393","102e40")),c(0,.18,.27,.43,.58,.71,.84,1)))
  c <- section(t,0)[5,]
  glow(c[1]-186,c[2]+87,605,298,ink("67f2b7",.79),-.29)
  glow(c[1]+127,c[2]+91,378,148,ink("b2ffb1",.61),.33)
  glow(75,568,611,331,ink("071b32",.83))
  bodyLines(t)
  lipLines(t)
  restore()
  poly(p,ink("b8f5cb",.18),1.82)
}
# Lift the motions of streaks and bubbles from a continuous parametric strip.
# Rows represent material position between the common profile landmarks.
atStrip <- function(p,u) {
  f <- dim(u)
  x <- cr(p[,1],as.vector((u-1)/21))
  y <- cr(p[,2],as.vector((u-1)/21))
  if(!is.null(f)){dim(x)<-f;dim(y)<-f}
  list(x=x,y=y)
}
farVeins <- function(t){
  # Veins in the distant face, increasingly compressed with range.
  m <- 44; n <- 208
  d <- sort(runif(n,0,1.28))
  x <- y <- matrix(0,m,n)
  for(k in 1:n){
    p <- section(t,d[k])
    line <- curve2(p[6:22,],m)
    x[,k] <- line[,1];y[,k] <- line[,2]
  }
  x <- x+outer(ramp(m),d,function(u,v)22*sin(9*u+74*v-3*t)+11*sin(6*u+161*v+3*t))
  y <- y+outer(ramp(m),d,function(u,v)9*sin(6*u+44*v-1.7*t))
  paths(x,y,ink("8bf6cb",runif(n,.012,.067)),runif(n,1,17),m)
  # Wavelets running down the face bend around the dark tunnel.
  n <- 964;m <- 17
  ix <- sample.int(208,n,replace=TRUE); var <- runif(n,-9,9)
  key <- frac(runif(n)-t*runif(n,.09,.27))
  pos <- outer(ramp(m),key,function(u,v) 1+41*v+7*u)
  idx <- floor(pos)
  at <- function(g) {
    i <- rep(ix,each=m)
    ind <- pmin(43,idx)+44*(i-1L)
    mix(g[ind],g[ind+1L],frac(pos))
  }
  xx <- at(x)+rep(var,each=m)
  yy <- at(y)
  paths(xx,yy,ink("c5ffff",runif(n,.04,.19)*sm(.97,.78,key)*sm(0,.21,key)),runif(n,.45,2.46),m)
}
farMist <- function(crest,t){
  n <- 4230
  d <- runif(n,2,nrow(crest)-3)
  age <- frac(runif(n)+t*runif(n,1,2.2))
  f <- d-floor(d);k <- floor(d)
  x <- mix(crest[k,1],crest[k+1,1],f)
  y <- mix(crest[k,2],crest[k+1,2],f)
  fx <- x-age*runif(n,4,115)
  fy <- y-sin(age*2.58)*runif(n,1,38)+age*11
  size <- runif(n,.69,4.12)*(1.11-d/321)
  oval(fx,fy,size*1.38,size,ink("fff7c9",.73*(1-age)))
}
bodyLines <- function(t){
  p <- section(t)
  n <- 528;m <- 53
  u <- matrix(seq(9,21.58,length.out=m),m,n)
  off <- runif(n,-1380,16)
  q <- rep(off,each=m)
  wave <- sin(.032*q+u*.71-1.79*t)+.54*sin(q*.071-.67*u+3.02*t)
  X <- atStrip(p,u)
  x <- X$x+q*(.84+.25*sin((u-13)*.47))+19*wave+39*sin(u*1.38-.007*q-.41*t)
  y <- X$y-.058*q+wave*11+21*sin(u*.69+q*.007-1.86*t)
  h <- runif(n)
  paths(x,y,ifelse(h<.5,ink("9af9db",.024+.101*h),ink("041f37",.075*h)),runif(n,1.3,13),m)
  n <- 2426;m <- 14
  start <- frac(runif(n)-t*runif(n,.079,.213))
  u <- outer(ramp(m),start,function(v,q)12.65+7.1*q+.93*v)
  off <- runif(n,-1180,74)
  a <- rep(off,each=m)
  x <- atStrip(p,u)
  wave <- 17*sin(u*.7+.018*a-t*1.46)+5.6*sin(u*2.03+.15*a+1.55*t)
  xx <- x$x+a*(.84+.25*sin((u-13)*.47))+wave+39*sin(u*1.38-.007*a-.41*t)
  yy <- x$y-.058*a+wave*.48+21*sin(u*.69+a*.007-1.86*t)
  intensity <- runif(n)^2*.47*sm(.98,.84,start)*sm(.03,.18,start)
  paths(xx,yy,ink("aaf7da",intensity),runif(n,.53,2.5),m)
  oval(xx[9,],yy[9,],runif(n,.67,3),runif(n,.5,2.9),ink("adfff1",intensity*1.47))
}
lipLines <- function(t){
  # Translucent sheet travelling over the crest and into free fall.
  p <- section(t)
  n <- 377;m <- 49
  u <- matrix(seq(1.01,12.18,length.out=m),m,n)
  off <- runif(n,-.08,1.08);z <- rep(off,each=m)
  outer <- atStrip(p,u)
  # Normal offsets, tapered along the downward edge.
  ind <- seq(1.01,12.18,length.out=m)
  L <- atStrip(p,ind-.02);R <- atStrip(p,ind+.02)
  dx <- R$x-L$x;dy <- R$y-L$y
  dn <- sqrt(dx^2+dy^2+.0001)
  v <- (226-112*sm(6.5,9.7,u))*z
  wobble <- 7*sin(.71*u-2.92*t+12*z)+5*sin(2.8*u+23*z-3.8*t)
  xx <- outer$x-(v+wobble)*(dy/dn)
  yy <- outer$y+(v+wobble)*(dx/dn)
  mcol <- pal("c1ffde","0a6873",sat(off),runif(n,.01,.105)*sm(1.09,.59,off))
  paths(xx,yy,mcol,runif(n,.69,6.51),m)
  # Short silver streaks in the falling curtain.
  n <- 1295;m <- 12
  pos <- frac(runif(n)+t*runif(n,.19,.49))
  u <- outer(ramp(m),pos,function(v,r)4.6+6.65*r+.41*v)
  d <- rep(runif(n,-7,100),each=m)
  q <- atStrip(p,u)
  k <- sm(5.1,9.2,u)
  xx <- q$x-d*k+4.1*sin(u*3.1+d*.06-t*4.16)
  yy <- q$y+d*(1-k)+3.3*cos(u*3.3+d*.16-t*2.4)
  lum <- runif(n,.057,.41)*sm(0,.13,pos)*sm(1,.94,pos)
  paths(xx,yy,ink("eeffeb",lum),runif(n,.74,2.49),m)
}
# The crest sheds spindrift. Lagrangian phase is tied to each droplet, and
# the cloud is advected against the advancing wave.
spindrift <- function(t) {
  p <- section(t)
  n <- 5147
  u <- runif(n,2.08,7.64)
  start <- atStrip(p,u)
  age <- frac(runif(n)+t*runif(n,.81,1.68))
  drift <- runif(n,26,416)
  force <- runif(n,8,98)*(.67+.42*sin(4.38*u-4.6*t)+.22*cos(u*12-6.63*t))
  x <- start$x-age*drift
  y <- start$y-4*age*(1-age)*force+age^2*runif(n,-16,76)+fuzz(n,12)
  amt <- sm(.98,.12,age)*sm(7.6,5.1,u)*sm(2.12,3.42,u)
  color <- ink("f3fff2",runif(n,.09,.84)*amt)
  line(x,y,x-3-.045*drift,y+(.39-1.1*age)*8,color,runif(n,.54,2.2))
  oval(x,y,runif(n,1.2,14),runif(n,.44,5.6),ink("cbfff4",amt*.21),.22*(.5-age))
  # Wind-whipped tails taper into the blue.
  n <- 128;m <- 13
  u <- runif(n,2.5,6.61);pos <- atStrip(p,u)
  a <- outer(ramp(m),frac(runif(n)+.67*t),function(u,v)v+.2*u)
  x <- rep(pos$x,each=m)-a*rep(runif(n,131,392),each=m)
  y <- rep(pos$y,each=m)-a*(1.5-a)*rep(runif(n,20,182),each=m)+4*sin(13*a+3*t)
  paths(x,y,ink("f7ffef",sm(1,.31,a[1,])*runif(n,.02,.22)),runif(n,.3,1.86),m)
}
# Froth entrained along the bright ragged edge of the jet.
frill <- function(t){
  p <- section(t)
  n <- 630
  u <- seq(1.22,12.77,length.out=n)
  a <- atStrip(p,u)
  b <- atStrip(p,u+.012)
  dx <- b$x-a$x;dy <- b$y-a$y; len <- sqrt(dx^2+dy^2+.0001)
  nx <- dy/len;ny <- -dx/len
  z <- 1+sm(5.7,11,u)*sm(.21,2.3,t)
  irregular <- 10*sin(u*5.7-4*t)+5.4*sin(u*18-6*t)+2.9*sin(u*43.1-10*t)
  amp <- z*(.72+.26*sin(u*8-7*t)+.21*cos(u*17-12*t))*sm(12.77,11.3,u)*sm(8.05+4.95*sm(.35,1.66,t),5.52+5.65*sm(.35,1.66,t),u)
  # Depth under whitewater, then crest highlights.
  for(j in 1:3){
    r <- amp*(37-6*j)
    depth <- irregular*z+(-2+j)*17
    x <- a$x+depth*nx; y <- a$y+depth*ny
    oval(x,y,r,r*.91,ink(c("25888c","7ddacb","dbfff0")[j],c(.19,.31,.37)[j]))
  }
  n2 <- 9560
  pos <- frac(runif(n2)+t*runif(n2,.099,.222))*(n-1)+1
  k <- floor(pos);v <- pos-k
  at <- function(x)mix(x[k],x[k+1],v)
  depth <- at(irregular*z)+rnorm(n2,2,16)*at(amp)
  x <- at(a$x)+depth*at(nx);y <- at(a$y)+depth*at(ny)
  s <- at(amp)*runif(n2,.34,5.23)
  white <- sat(.39+depth*.014+runif(n2,-.09,.52))
  alpha <- sm(12.74,11.06,at(u))*runif(n2,.26,.94)*sm(0,.5,at(amp))
  oval(x,y,s*1.2,s,pal("33969c","fffde4",white,alpha))
  line(x,y,x+at(dx)*1.8,y+at(dy)*1.8,ink("edfff1",.44*alpha),runif(n2,.36,2.27))
  # Fine streams begin separating in advance of the slam.
  n <- 2345;v <- frac(runif(n)+t*runif(n,1.21,2.21))
  front <- atStrip(p,runif(n,9.62,12.06))
  x <- front$x+v*runif(n,-62,165)+fuzz(n,25)
  y <- front$y+v^2*runif(n,17,244)+fuzz(n,20)
  melt <- sm(.91,2.77,t)*sm(4.08,3.75,t)*sm(847,775,y)
  line(x,y,x+v*3,y+v*runif(n,1,14),ink("edfff5",melt*runif(n,.29,.94)*(1-v)),runif(n,.58,3.86))
}
# A rolling bank of aerated water rises from the advancing collision. Each
# lobe has smaller, orbiting lobes, a darker foot and an illuminated top.
foamBank <- function(t,layer){
  dt <- t-3.71
  if(dt<=0)return(invisible(NULL))
  n <- c(84,87,93)[layer]
  z <- c(.83,1,1.2)[layer]
  tip <- 1208+206*dt
  span <- 270+sm(-.09,.66,dt)*1780
  q <- ramp(n)
  time <- dt-.033*layer
  u <- time-.218*q
  strength <- sm(-.049,.45,u)
  x <- tip-q*span+34*sin(t*3.7+q*37+layer)
  height <- (443+129*sin(q*5+layer*.88-.86*t)+56*sin(q*27+2.51*t+layer)+
              32*cos(q*84-4.95*t)+fuzz(n,31))*strength
  y <- 804-height*(.46+.54*sm(0,.117,q))+162*(layer-1)+56*sin(q*12-3.2*t)
  radius <- (69+runif(n,19,93))*strength*z*(.35+.65*sm(0,.065,q))
  # Aerated bank behind the ejected plumes, reaching down to the trough.
  if(any(strength>.03)){
    mid <- which(strength>.03)
    paths(c(x[mid],tail(x[mid],1),x[mid[1]]),c(y[mid]+12,1095,1095),
          linear(0,306,0,1057,ink(c("caffec","65b8b6","266a7c","1b4759"),sm(.05,.44,time))))
  }
  for(k in 1:4){
    r <- radius*(1.18-.19*k)
    off <- (.81-.29*k)
    x1 <- x+sin(q*74-3*t+k)*radius*.22
    y1 <- y+radius*off
    col <- c("10485f","2e7f8e","88cfc9","d9f6e7")[k]
    oval(x1,y1,r,r*.92,ink(col,.76*strength))
  }
  # Billows move upwards over the impact, then turn over.
  n2 <- n*24
  i <- rep(seq_len(n),each=24)
  angle <- runif(n2,0,tau)+t*runif(n2,1.4,3.2)
  r <- radius[i]
  w <- r*sqrt(runif(n2))*.81
  x1 <- x[i]+cos(angle)*w
  y1 <- y[i]+sin(angle)*w
  col <- sat(.49+.34*cos(angle+1.13)+runif(n2,-.23,.21))
  R <- r*runif(n2,.037,.27)
  oval(x1,y1,R*1.24,R,pal("277784","faffef",col,.77*strength[i]),angle)
  # Foamy filigree along each billow.
  n3 <- n*70; i <- sample.int(n2,n3,TRUE); a <- runif(n3,0,tau)+t*4
  X <- x1[i]+cos(a)*R[i];Y <- y1[i]+sin(a)*R[i]
  k <- sat(col[i]+.17-.21*sin(a))
  oval(X,Y,runif(n3,.47,5.42)*strength[ceiling(i/24)],runif(n3,.59,4.53),
       pal("5fbec4","fffcec",k,runif(n3,.21,.97)))
}
impact <- function(t){
  dt <- t-3.72
  if(dt<0)return(invisible(NULL))
  # First spray comes directly from the collision. Subsequent packets follow
  # the point of impact away to the right.
  n <- 7663
  born <- 2.85*runif(n)^1.86
  age <- dt-born
  scale <- 1-.241*born
  vy <- runif(n,222,1686)*scale
  vx <- runif(n,-1183,634)*scale
  x <- 1183+204*born+vx*age+fuzz(n,46)
  y <- 802-63*born-vy*age+1026*age^2+fuzz(n,17)
  op <- (age>0)*sm(810,695,y)*sm(1.3,.45,age)
  line(x,y,x+vx*.009,y+(-vy+2052*age)*.009,ink("faffec",runif(n,.13,.94)*op),runif(n,.83,4.83))
  oval(x,y,runif(n,.82,4.16),runif(n,.83,5.82),ink("d9fff3",op*.64))
}
# Perspective-dependent ripples break up the edges and join the wave to the
# near surface. Coherent short waves are transported through the whole shot.
waterTexture <- function(t){
  X <- seq(0,1920,4); Y <- seq(0,1080,4)
  x <- rep(X,length(Y));y <- rep(Y,each=length(X))
  near <- sm(684,921,y)
  u <- .023*(x-154*t)+.071*y
  v <- .036*(y+83*t)+.008*x
  a <- sin(u+1.15*sin(v*1.709))+sin(v*2.54+.68*cos(u*.736))*.49
  b <- sin(.113*x-.094*y-14*t+.84*cos(.63*v))+.6*sin(.263*x+.083*y+10*t)+.46*sin(.47*x-.51*y+19*t)
  c <- sin(.058*x+.148*y-16*t+cos(.119*x+1.8*sin(v)))+.56*sin(.33*y+.15*x-12*t)
  shore <- sm(3.68,4.27,t)*sm(1601+240*(t-4.25),846,x)
  calm <- .49+.51*sm(222,671,y)
  dx <- a*(2.84+near*4+4*shore)*calm+b*(1.36+2.1*near+2.2*shore)
  dy <- c*(1.85+3.7*near+3*shore)*calm+b*1.23+a*1.82*calm
  dy <- dy+9.2*sin(t*2.36)+3*cos(t*4.19)
  canvas(2,TRUE)
  mesh(1,2,X,Y,sat(x+dx,4,1916),sat(y+dy,4,1076))
  canvas(0);layer(2)
}
# Small fragments of spray lie in front of the bulk refraction. Their motion
# carries on even after the main tube has disappeared into white water.
dust <- function(t){
  p <- section(t)
  n <- 3200; d <- runif(n,1.82,7.24)
  origin <- atStrip(p,d)
  age <- frac(runif(n)+t*runif(n,.88,1.92))
  vx <- runif(n,88,462);vy <- runif(n,6,305)
  X <- origin$x-age*vx; Y <- origin$y-age*vy+210*age^2
  line(X,Y,X-vx*.011,Y-(vy-420*age)*.011,
       ink("fffdea",runif(n,.24,.84)*sm(.89,.11,age)*sm(4.41,3.61,t)),runif(n,.44,2.28))
  # Drops carried clear of the falling lip.
  d <- runif(n,8.64,12.01);p0 <- atStrip(p,d)
  X <- p0$x+age*runif(n,-136,214)
  Y <- p0$y+age*runif(n,-163,122)+423*age^2
  a <- sm(1.12,2.67,t)*sm(4.26,3.69,t)*sm(828,705,Y)*sm(.94,.33,age)
  oval(X,Y,runif(n,.48,2.8),runif(n,.53,4.2),ink("f3ffff",a*runif(n,.29,.98)))
  if(t>3.72){
    n <- 5815; k <- runif(n); age <- frac(runif(n)+t*runif(n,1.26,1.98))
    X <- 1208+206*(t-3.71)-k*1940-age*runif(n,14,373)
    Y <- 349+98*sin(.021*X+3*t)+166*cos(.0044*X+t)+sin(age*3.19)*runif(n,-239,19)
    a <- sm(3.8+k*.33,4.36+.24*k,t)*sm(.99,.45,age)
    line(X,Y,X-runif(n,2,12),Y+(age-.51)*18,ink("fafff0",a*runif(n,.12,.73)),runif(n,.47,2.29))
    glow(1176+145*(t-3.71),456,917,645,ink("fffcca",.19*sm(3.86,4.79,t)))
  }
}
paint <- function(t){
  # The camera heaves gently near the surface.
  seaSky(t);seaGrid(t)
  canvas(1,TRUE)
  farWall(t);body(t)
  spindrift(t);frill(t)
  for(i in 1:3)foamBank(t,i)
  impact(t)
  set.seed(9465);seaGrid(t,TRUE)
  waterTexture(t)
  set.seed(544)
  dust(t)
  glow(1584,434,429,352,ink("ffefd1",.17))
  rect(0,782,1920,298,linear(0,782,0,1080,ink("071932",c(0,.38))))
}
