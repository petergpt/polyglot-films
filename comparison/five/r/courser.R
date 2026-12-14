# Copper filament study. Kinematic keys are relative to each foot's touchdown.
track <- 858
rider <- c(900,395)
advance <- function(t) {u <- sat((t-2.54)/.92);.92*(u^3-.5*u^4)+pmax(0,t-3.46)}
stepTime <- function(t) .054+1.76*t+.244*advance(t)
stride <- function(t) 2140+345*sm(2.54,3.46,t)
travel <- function(t) { # integral of smoothly accelerating track speed
  u <- sat((t-2.54)/.92)
  2140*1.76*t+(345*1.76+.244*2140)*advance(t)+
    345*.244*(.92*(9/5*u^5-2*u^6+4/7*u^7)+pmax(0,t-3.46))
}
key <- function(q,z,v){
  j <- findInterval(q,z); d <- z[j+1]-z[j]
  u <- (q-z[j])/d
  tangent <- function(k) (v[k+1]-v[k-1])/(z[k+1]-z[k-1])
  mix(v[j],v[j+1],u*u*(3-2*u))+d*u*(1-u)*((1-u)*tangent(j)-u*tangent(j+1))
}
# Each row encodes flight, loading and push off. Distances are in design units.
foot <- function(q,front,near,extension){
  x0 <- if(front)1170 else 654
  step <- (if(near)1 else -1)*(if(front)41 else 36)
  if(front){
    xx <- c(256, -172,-303,-360,-335,-246,-106,89,283,388,366)
    yy <- c(0,0,60,130,181,202,203,194,168,135,73)
    z <- c(0,.2,.28,.365,.45,.53,.62,.705,.776,.845,.925)
    a <- c(0,0,.79,1.43,1.8,2.1,1.81,1.32,.61,.05,-.20)
  } else {
    xx <- c(300,-128,-291,-377,-392,-319,-137,78,252,341,370)
    yy <- c(0,0,54,121,163,175,179,162,131,98,54)
    z <- c(0,.2,.283,.355,.426,.5,.59,.675,.765,.852,.934)
    a <- c(0,0,.69,1.05,1.35,1.59,1.49,1.13,.84,.55,.12)
  }
  interp <- function(v) key(q,c(tail(z,1)-1,z,1,z[2]+1),c(tail(v,1),v,v[1:2]))
  x <- (if(q<.2)xx[1]-2140*q else interp(xx))*(1+.1612*extension)
  lift <- if(q<.2)0 else max(0,interp(yy))
  c(x0+x+step,track-18-lift,if(q<.2)0 else interp(a))
}
# Two-link inverse kinematics, preserving the direction of the carpus and hock.
hinge <- function(a,b,L1,L2,side,fold){
  delta <- b-a; d <- max(.01,sqrt(sum(delta^2))); axis <- delta/d
  t <- sat((d*d+L1*L1-L2*L2)/(2*d),.26*d,.68*d)
  h <- sqrt(144+max(0,L1^2-t*t))*fold
  a+axis*t+side*c(axis[2],-axis[1])*h
}
# Thread families between two hand-shaped guide curves.
loom <- function(p,q,n=32,dark="361319",glint=1,w=1,wiggle=.017,bend=0,ed=.78){
  m <- max(nrow(p),nrow(q))*5
  u <- ramp(m); a <- curve2(p,m); b <- curve2(q,m)
  contour <- rbind(a,b[m:1,])
  if(!is.null(dark))poly(contour,ink(dark,.94))
  phase <- runif(n,0,tau); t <- (1-cos(pi*runif(n)))/2
  f <- outer(u,t,function(x,y)y+bend*sin(pi*x))
  f <- f + wiggle*outer(u,c(phase),function(x,y)sin(9*x+y)+.65*cos(16*x-3*y))
  X <- a[,1]+f*(b[,1]-a[,1]); Y <- a[,2]+f*(b[,2]-a[,2])
  bness <- runif(n)^2; h <- (1-.8*sin(t*pi))
  fire <- sat((bness*.68+h*.39)*glint)
  colors <- rgb8(249+6*fire,65+162*fire^1.1,22+129*fire^2,
                 sat((.19+bness*.57+.12*h)*glint,0,.94))
  paths(X,Y,colors,runif(n,.53,1.68)*w,m)
  if(ed>0){
    poly(a,ink("ff984d",ed*glint),w*1.72)
    poly(b,ink("ff692a",ed*.8*glint),w*1.51)
  }
}
# Ribbon orthogonal to a centreline with tapered cross-section.
rope <- function(p,r,n,glint=1,dark="38131a",w=1) {
  k <- nrow(p)
  d <- p[c(2:k,k),]-p[c(1,1:(k-1)),]
  norm <- cbind(d[,2],-d[,1]) / sqrt(rowSums(d*d)+.001)
  start <- p[1,]-d[1,]/sqrt(sum(sq(d[1,]))+.01)*r[1]*.73
  end <- p[k,]+d[k,]/sqrt(sum(sq(d[k,]))+.01)*r[k]*.78
  loom(rbind(start,p+norm*r,end),rbind(start,p-norm*r,end),n,dark,glint,w)
}
groundPose <- function(t){
  s <- stepTime(t); ph <- tau*s
  speedup <- sm(2.54,3.46,t)
  list(time=t,strength=speedup,cycle=s,phase=ph,x=12*sin(ph-.63)+24*(speedup-.5),
       y=-29*cos(ph+.92)+3*sin(2*ph-1.05),angle=-.060*sin(ph+.31)+.010*cos(2*ph))
}
worldPos <- function(p,g){
  a <- g$angle; x <- p[1]-rider[1];y <- p[2]-rider[2]
  c(x*cos(a)-y*sin(a)+rider[1]+g$x,x*sin(a)+y*cos(a)+rider[2]+g$y)
}
bodyPose <- function(g){
  pose(rider[1]+g$x,rider[2]+g$y,g$angle)
  pose(-rider[1],-rider[2])
}
touch <- function(front,near) (if(front).357 else 0)+(if(near).123 else 0)
leg <- function(g,front,near){
  ph <- frac(g$cycle-touch(front,near))
  f <- foot(ph,front,near,g$strength)
  # Anchor stance in track coordinates even during the change of pace.
  period <- ph-round(ph)
  contact <- g$time-period/(1.76+.244*g$strength)
  for(i in 1:3)contact <- contact+(g$cycle-period-stepTime(contact))/(1.76+.244*sm(2.54,3.46,contact))
  footAtContact <- foot(0,front,near,sm(2.54,3.46,contact))[1]
  planted <- footAtContact+travel(contact)-travel(g$time)
  f[1] <- mix(f[1],planted,sm(-.056,0,period)*sm(.268,.2,period))
  a <- f[3]; toe <- f[1:2]
  fet <- toe+c(-23*cos(a)+45*sin(a),-23*sin(a)-45*cos(a))
  side <- if(front)1 else -1
  if(front) {
    anchor <- worldPos(c(1194,415),g)
    flex <- sat((fet[1]-1130)/345,-1,1)
    elbow <- worldPos(c(1135+101*flex,527-23*flex^2+25*flex),g)
  } else {
    anchor <- worldPos(c(639,379),g)
    flex <- sat((fet[1]-650)/375,-1,1)
    elbow <- worldPos(c(723+115*flex,517-24*flex^2-15*flex),g)
  }
  fold <- if(front) sm(.19,.34,ph)*sm(.82,.67,ph) else sm(.21,.42,ph)*sm(.98,.62,ph)
  knee <- hinge(elbow,fet,173,135,side,if(front).15+.85*fold else .33+.67*fold)
  glowval <- if(near)1.12 else .56
  dark <- if(near)"44151b" else "220f1b"
  # shank, cannon bone, pastern and foot
  rope(rbind(knee,mix(knee,fet,.31),mix(knee,fet,.78),fet,mix(fet,toe,.74)),
       c(19,13,11,15,11),17,glowval,dark,.97)
  saveG();pose(toe[1],toe[2],a)
  hoof <- p2(-23,-8,1,-15,17,-9,29,14,13,18,-22,14)
  poly(hoof,ink(if(near)"7b3225" else "491820"))
  poly(hoof,ink("ffa249",glowval),2.4,TRUE)
  line(seq(-18,12,5),rep(-8,7),seq(-13,23,6),rep(13,7),ink("ffac63",.78*glowval),1.4)
  line(-21,14,27,16,ink("ffe19a",glowval),3.4)
  restore()
  muscle <- rbind(elbow,mix(elbow,knee,.35)+c(-8*side,0),mix(elbow,knee,.8),knee,mix(knee,fet,.11))
  rope(muscle,c(41,31,16,20,13),28,glowval,dark,1.1)
  rope(rbind(anchor,mix(anchor,elbow,.54)+c(side*17,0),elbow,mix(elbow,knee,.26)),
               if(front)c(44,60,40,21) else c(61,68,42,21),38,.85*glowval,dark,1.1)
  if(near) {
    # highlights disappear into the near-side shoulder or haunch
    rope(rbind(worldPos(if(front)c(1125,333)else c(591,340),g),
               anchor+c(side*18,0),mix(anchor,elbow,.6),elbow,mix(elbow,knee,.28)),
       c(4,44,35,19,1),17,.86,NULL,1.2)
    rope(rbind(anchor+c(side*16,-12),mix(anchor,elbow,.48)+c(side*46,0),elbow+c(18*side,0),
               mix(elbow,knee,.39),knee,mix(knee,fet,.48),fet),
       c(1,17,14,19,7,4,1),11,1.14,NULL,.84)
  }
}
fiberHair <- function(t,g,mane=FALSE){
  n <- if(mane)305 else 386
  ar <- runif(n); noise <- rnorm(n); phase <- runif(n,0,tau)
  m <- 44; u <- ramp(m); U <- matrix(u,m,n)
  z <- function(x)rep(x,each=m)
  pulse <- exp(-sq((t-3.24)/.29))
  if(mane) {
    length <- runif(n,.54,1.2)*(1+.12*pulse)
    A <- z(ar)
    X <- 1373-270*A-U*z(length)*(265+82*A)+14*sin(U*10+z(phase))
    Y <- 190+115*A^1.7-z(length)*(50+44*sin(A*3))*sin(U*pi*.77)+U*74
    theta <- 8.1*U-21*t+2.7*A
    Y <- Y+(17+27*U+10*pulse)*sin(theta)+12*sin(theta*1.56+8*t)+
      z(noise)*(5+10*U)+4*sin(13*U+z(phase))
  } else {
    L <- z(runif(n,.7,1.11))
    X <- 589-U*464*L
    theta <- 7.2*U-15*t
    Y <- 334+105*U+45*sin(pi*U)+60*U^2+z(noise)*(4+42*U)+
      (7+35*U+8*pulse)*sin(theta+z(ar))+
      17*U*sin(1.44*theta-3*t+z(phase)) +5*sin(theta*2+z(phase))
  }
  hot <- sat(.12+runif(n)^3*.86+pulse*.39)
  colors <- rgb8(255,55+154*hot,14+110*hot^2,.19+hot*.59)
  paths(X,Y,colors,runif(n,.46,1.83),m)
  trail <- (t-(if(mane)2.86 else 3.13))/.46
  if(trail>-.3&&trail<1.3){
    # Bright knot travels down each individual hair.
    for(j in 1:(m-1)){
      k <- exp(-sq((u[j]-trail)/.17))
      if(k>.018)line(X[j,],Y[j,],X[j+1,],Y[j+1,],ink("fff2bd",k*.47),1.78)
    }
  }
}
head <- function(g,t) {
  saveG()
  pose(1357,195,.045*sin(g$phase-.56)+.07*g$strength);pose(-1357,-195)
  # Far and near ears: base to tip and back.
  loom(p2(1366,157,1374,127,1407,104,1423,87),p2(1397,161,1410,144,1422,113,1423,87),18,"37141d",.83)
  loom(p2(1346,168,1341,137,1327,110,1328,83),p2(1380,158,1378,137,1356,104,1328,83),18,"341521",1.14)
  smooth(p2(1358,143,1340,104,1369,134),ink("221327"),0,TRUE)
  # Cheek to muzzle
  loom(p2(1355,159,1397,141,1441,147,1484,176,1500,213,1576,279,1608,308,1611,329,1586,357),
       p2(1319,217,1332,277,1360,301,1402,304,1451,292,1520,329,1552,358,1573,366,1586,357),82,"47191b",1.1,1.14)
  loom(p2(1347,171,1398,158,1456,188,1470,219,1444,278),
       p2(1344,191,1336,255,1377,294,1418,292,1444,278),27,"501b1a",.84,.89)
  loom(p2(1381,168,1426,151,1479,184,1498,214,1547,259),
       p2(1381,168,1435,176,1469,207,1498,233,1547,259),17,NULL,1.28,1)
  smooth(p2(1341,218,1368,270,1404,276,1426,263,1439,238),ink("ffd799",.86),1.65)
  # Specular pupil, socket and expression.
  saveG();pose(1450,211,0,.81,.78); pose(-1450,-211)
  oval(1450,211,28,18,ink("301321"),-.26)
  smooth(p2(1424,215,1434,203,1448,199,1463,201,1475,210,1452,221,1433,220),
         ink("0e0c1a"),0,TRUE)
  smooth(p2(1421,214,1440,201,1457,200,1475,209),ink("ffc566"),3.1)
  oval(1452,210,10,8,ink("ff9237"))
  oval(1454,210,7.6,5.5,ink("221220"))
  oval(1458,206,3.55,3,ink("fff0bf"))
  smooth(p2(1430,226,1450,227,1470,217),ink("fc914a"),2.5)
  restore()
  smooth(p2(1439,281,1474,286,1518,303,1558,320),ink("ff9f44"),2)
  oval(1580,311,21,15,ink("5b1f1b"),.46)
  oval(1583,311,15,9.5,ink("1b101a"),.54)
  smooth(p2(1567,302,1580,298,1595,304,1599,316),ink("ffca80"),2.6)
  smooth(p2(1534,327,1550,342,1574,345,1597,344),ink("230f1b"),4.5)
  smooth(p2(1548,349,1576,356,1591,352),ink("ffb361"),2)
  # forelock
  loom(p2(1370,148,1404,136,1442,142,1467,152),p2(1360,168,1404,172,1440,168,1467,152),23,NULL,1)
  restore()
}
stallion <- function(t,g){
  leg(g,FALSE,FALSE); leg(g,TRUE,FALSE)
  saveG();bodyPose(g)
  fiberHair(t,g);fiberHair(t,g,TRUE)
  # Barrel and topline
  loom(p2(499,352,525,317,602,285,694,285,790,306,906,304,1012,285,1124,264,1191,299,1245,366,1250,422),
       p2(499,352,501,415,545,487,648,505,791,510,904,552,1012,556,1123,536,1198,511,1253,463,1250,422),
       96,"34121b",.96,1.18,.023)
  # The sweep of the ribcage.
  loom(p2(714,332,803,346,883,354,979,327,1100,292),
       p2(719,450,805,492,903,523,1015,506,1126,427),44,NULL,.68,.9,.026)
  loom(p2(704,451,824,490,918,508,1017,513,1130,485),
       p2(730,483,815,517,918,548,1024,544,1130,485),28,"481721",1.02,1)
  # Neck, windpipe and poll
  loom(p2(916,305,1051,276,1154,240,1248,182,1310,152,1365,147,1408,158),
       p2(916,305,1088,435,1251,458,1283,389,1310,330,1355,276,1408,244),
       90,"36131c",1.02,1.1,.015)
  loom(p2(1145,282,1225,253,1306,190,1361,171),p2(1236,434,1267,350,1316,261,1379,219),
       28,NULL,.82,.84)
  loom(p2(926,302,1102,267,1224,203,1324,155,1381,150),
       p2(926,302,1103,313,1227,234,1329,176,1381,150),27,NULL,1.15,1.13)
  loom(p2(777,328,917,313,1051,293,1247,209),
       p2(777,328,913,376,1093,359,1247,209),25,NULL,.75,.93,.05,ed=.15)
  # Haunch
  loom(p2(506,357,546,314,629,289,711,310,756,365,749,428,709,499),
       p2(503,372,509,435,551,490,591,524,632,528,680,513,709,499),69,"3b111a",.99,1.05)
  loom(p2(521,358,554,334,606,326,670,363,711,441),
       p2(517,370,542,380,588,404,647,420,701,462),24,NULL,.96,1.03)
  # shoulder
  loom(p2(1074,281,1118,302,1188,346,1235,393,1234,458,1176,527),
       p2(1074,281,1059,341,1050,410,1073,464,1117,510,1176,527),53,"3d151d",.91,1.16)
  loom(p2(1056,292,1083,358,1154,408,1192,467),p2(1079,300,1139,347,1212,416,1192,467),26,NULL,1.14,.87)
  head(g,t)
  op(ADD)
  glow(625,324,128,86,ink("ff7032",.24+.1*cos(g$phase)))
  glow(1142,345,136,114,ink("ff873a",.15+.1*sin(g$phase)))
  glow(1434,183,109,76,ink("ff7d31",.19))
  restore()
  leg(g,FALSE,TRUE);leg(g,TRUE,TRUE)
}
night <- function(t){
  D <- travel(t)
  rect(0,0,1920,1080,linear(0,0,0,875,ink(c("060d23","12243f","2b435e","815a5b")),c(0,.53,.84,1)))
  glow(1400-D*.004,632,950,558,ink("4f77a0",.41))
  n <- 360; x <- (runif(n,0,1920)-D*.0017)%%1920
  y <- runif(n,-15,590);r <- runif(n,.3,1.92)
  oval(x,y,r,r,ink("ffeddd",runif(n,.1,.61)*sm(620,230,y)))
  for(i in 1:4){
    x <- seq(-6,1926,6); u <- x+D*c(.006,.014,.049,.092)[i]
    y <- 562+57*i+(81-13*i)*sin(.006*u+i)+(40-5*i)*sin(.013*u+2*i)+
      14*sin(.028*u+4*i)+5*sin(.071*u)+2*cos(.14*u+i)
    paths(c(x,1926,-6),c(y,866,866),ink(c("233958","152743","101e36","0a1227")[i]))
    if(i>1) {
      n <- 120; X <- (rep(runif(8,0,2080),each=15)+rnorm(n,0,68)-D*c(.006,.014,.049,.092)[i])%%2080-80
      Y <- approx(x,y,X,rule=2)$y+runif(n,6,27)
      Y <- pmin(Y,804+runif(n,0,14))
      R <- runif(n,.45,2.85)
      C <- ifelse(runif(n)<.25,ink("80abc7",.56),ink("fca35f",.7))
      oval(X,Y,R*1.6,R,C)
      oval(X,Y,R*4,R*2.6,alpha(C,.073))
      oval(X,Y,R*.62,R*.51,ink("ffe2ab",.67))
    }
  }
  rect(0,805,1920,275,linear(0,805,0,1080,ink(c("151e33","263751","16273f","0d1328","060e1d")),c(0,.055,.18,.48,1)))
  n <- 1380; y <- runif(n,805,1081);x <- (runif(n,0,2650)-D*(.02+.98*sm(805,863,y)))%%2650-220
  scale <- .25+(y-805)/130
  line(x,y,x+scale*runif(n,13,159),y+scale*fuzz(n,1.3),ink("7ba2c2",runif(n,.02,.29)),runif(n,.52,2.39)*scale)
}
flare <- function(t,g){
  # Impacts seed inertial particles. Their initial positions remain fixed in world space.
  for(j in 0:3){
    front <- j>1; near <- j%%2==1; q <- g$cycle-touch(front,near); age <- frac(q)
    time0 <- t-age/(1.76+.244*g$strength)
    for(it in 1:2) time0 <- time0+(floor(q)+touch(front,near)-stepTime(time0))/(1.76+.244*sm(2.54,3.46,time0))
    dt <- t-time0
    contactX <- foot(0,front,near,sm(2.54,3.46,time0))[1]
    n <- 208
    x <- contactX+travel(time0)-travel(t);y <- track
    vel <- runif(n,72,872); v <- runif(n,0,1)^2*1164+185
    d <- dt-runif(n,0,.083)
    xx <- x+fuzz(n,27)+d*vel
    yy <- y-d*v+2633*d^2
    live <- (d>0)&(yy<y)
    hot <- runif(n,.08,.94)*sm(.48,.05,d)*live
    col <- rgb8(255,88+152*hot,26+138*hot,hot*1.31)
    line(xx,yy,xx+runif(n,3,27),yy+(v-5266*d)*.006,col,runif(n,.59,3.5))
    glow(x,y,237,67,ink("ff6d14",.64*exp(-10*dt)))
    glow(x,y,133,12,ink("ffca6f",.89*exp(-13*dt)))
    # contact reflection
    line(xx,y+(y-yy)*.56,xx+runif(n,6,43),y+(y-yy)*.59,alpha(col,hot*.62),runif(n,.59,2.8))
  }
  # Loose flecks from the mane and tail
  n <- 532; k <- frac(runif(n)+t*runif(n,.67,1.03)); left <- runif(n)<.5
  x <- ifelse(left,545,1313)-k*runif(n,692,1328)
  y <- ifelse(left,338,149)+k*runif(n,-72,421)+rnorm(n,0,31)
  line(x,y,x+runif(n,1,13),y+fuzz(n,3),ink("ffba69",runif(n,0,.97)*sin(k*pi)),runif(n,.63,2.45))
}
paint <- function(t){
  g <- groundPose(t)
  night(t)
  canvas(1,TRUE)
  stallion(t,g);flare(t,g)
  canvas(2,TRUE);blur(1,2,12,3)
  canvas(3,TRUE);blur(1,3,43,2)
  canvas(0)
  layer(1);op(ADD);layer(2,.46);layer(3,.34);op(OVER)
  # Specular reflection, broken into small waves.
  X <- seq(0,1920,8);Y <- seq(track,1080,2)
  x <- rep(X,length(Y)); y <- rep(Y,each=length(X))-track
  u <- x+travel(t)
  wave <- sin(.049*u+1.329*y+2*sin(.011*u)) + .59*sin(.133*u-.82*y)+.61*cos(.023*u+.247*y)
  fx <- x+(1+y*.12)*(wave+sin(.072*u+1.3*y))
  fy <- track-2.13*y+(1+y*.16)*(wave+sin(1.725*y+.009*u))
  canvas(4,TRUE);mesh(1,4,X,Y,fx,fy,.36+.19*sin(.012*u+1.3*y+.8*wave))
  canvas(5,TRUE);mesh(2,5,X,Y,fx,fy,.38)
  canvas(0);op(ADD);layer(4);layer(5);op(OVER)
}
