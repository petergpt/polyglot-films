# A camera just above the flooded street. Distances for the auto are in metres.
vp <- 872
eye <- 579
lens <- 1080
cameraHeight <- .56
R3 <- function(x,y,z) cbind(x,y,z)
# View through rain into the far end of the market.
distanceView <- function(t){
  rect(0,0,1920,1080,linear(0,0,0,715,ink(c("163555","38658a","89b5c1","afcacc")),c(0,.48,.84,1)))
  glow(770,427,445,534,ink("6cd2ff",.33))
  for(i in 1:3){
    col <- ink(c("407097","25506e","193a57")[i],.65)
    n <- 18; x <- runif(n,50,1700); h <- runif(n,292+80*(i-1),532)
    wd <- runif(n,34,157)
    rect(x,h,wd,755-h,col)
    rect(x+14,h-16,wd*.51,48,col)
    rect(x+17,h-42,1.6,47,col)
    for(j in 1:n){
      u <- rep(seq(x[j]+7,x[j]+wd[j]-4,by=14),each=5)
      v <- h[j]+rep(seq(12,96,length.out=5),length.out=length(u))
      rect(u,v,6,11,ink("ffce7c",runif(length(u),.02,.28)^1.45))
    }
  }
  # Faint Indo-Saracenic pinnacles emerging above the blue haze.
  for(j in 1:3) {
    x <- c(565,712,865)[j]; h <- c(340,216,326)[j]
    saveG();pose(x,h,0,if(j==2)1 else .63)
    c <- ink("285478")
    rect(-59,117,118,520,c)
    smooth(p2(-74,140,-81,103,-67,73,-31,46,0,11,31,46,67,73,81,103,74,140),
           linear(-74,0,78,0,ink(c("23466a","457596","23486d"))))
    rect(-6,-6,12,33,c);line(0,1,0,-47,c,2);oval(0,-9,6,6,c)
    for(u in seq(-60,60,20)){
      smooth(p2(0,21,.68*u,65,1.28*u,102,u,133),ink("97c8ce",.29),1.6)
    }
    for(u in seq(-44,44,22)){
      rect(u-6,160,12,58,ink("18364e"));oval(u,160,6,12,ink("18364e"))
      rect(u-6,174,12,32,ink("ffdd9e",.32))
    }
    rect(-74,135,148,14,c);rect(-74,135,148,2,ink("75a9bd"))
    rect(-76,224,152,12,c)
    restore()
  }
  rect(0,220,1300,468,linear(0,220,0,666,ink("8fbacd",c(0,.56,.38))))
  for(i in 1:5){
    y <- 217+i*27
    smooth(p2(-50,y-98,424,y+49,747,y+115,1140,y-16,1483,y-198),
           ink("151f36",.54),1.5+2*(i%%3==0))
  }
  # Black silhouettes of coconut palms.
  for (i in 1:4){
    x <- c(546,935,984,415)[i]; y <- c(253,275,329,216)[i]; s <- c(.83,.74,.54,1.18)[i]
    saveG();pose(x,y,0,s)
    smooth(p2(0,0,-19,93,-23,228,14,527),ink("162d47"),14)
    for(j in 1:10){
      len <- runif(1,117,198); a <- ((j/11)-.5)*4.4+.08*sin(t*3+j)
      points <- function(q) cbind(q*len*sin(a)+sq(q)*20*sin(2*t+.7*i),-q*len*cos(a)+sq(q)*102)
      p <- points(ramp(31)); v <- 7:30
      bottom <- p[v+1,]+cbind(sin(a)*12,runif(length(v),15,46)*sin((v-4)*pi/31)^.6)
      line(p[v,1],p[v,2],bottom[,1],bottom[,2],ink("1a3149",.9),runif(length(v),1.7,4.8))
      poly(p,ink("122e47"),3.3)
    }
    restore()
  }
  # Distant headlights and silhouettes.
  rect(322,420,913,316,linear(0,420,0,685,ink("49779b",c(0,.45,.87))))
  for(i in 1:13){
    x <- runif(1,506,1111)
    glow(x,616,31,21,ink("fdae77",.54));oval(x,616,4,4,ink("ffeea3",.82))
  }
}
market <- function(t) {
  # Old apartments step back toward the vanishing point.
  for(k in 5:0){
    z <- .72^k; saveG();pose(790-820*z,662-824*z,0,z)
    rect(0,0,310,840,linear(0,0,303,0,ink(c("0c2239","2a3c50","172637"))))
    rect(41,-51,109,90,ink("1c324b"));rect(40,-55,124,8,ink("0c1b31"))
    line(271,-169,271,40,ink("152235"),3)
    for(y in c(82,242,402)){
      for(u in c(24,122,220)){
        rect(u-5,y-8,68,124,ink("5f6870",.6));rect(u,y,59,98,ink("082135"))
        if(runif(1)>.45)
          rect(u,y,52,86,linear(0,y,0,y+86,ink(c("4b3031","d56a37","f8b664"))))
        rect(u+23,y,5,92,ink("382d31"));rect(u,y+39,58,7,ink("402835"))
        for(a in c(-16,59)){
          rect(u+a,y,13,104,ink("1d3d4d"))
          rect(u+a,y+seq(2,101,7),13,3,ink("2a5363",.68))
        }
      }
      rect(-23,y+95,364,24,ink("081a30"))
      rect(-25,y+92,365,6,ink("596270"))
      rect(-19,y+42,357,6,ink("0b192c"))
      rect(seq(-15,330,11),y+43,3,53,ink("0c1a2a"))
      for(u in c(4,103,205,308))rect(u,y+38,6,60,ink("09172b"))
    }
    restore()
  }
  rect(0,360,723,342,ink("0b2035",.78))
  # Tin and striped canvas awnings. Each stall has a different scale.
  for(k in 5:0) {
    z <- .74^k
    saveG();pose(795-861*z,666-474*z,0,z)
    hue <- c("953b33","174c55","ae6c31","893043","236070","a85333")[k+1]
    rect(0,187,319,413,ink("091729"))
    # Straw baskets and piles of fruit
    for(i in 0:2) {
      x <- 25+i*99
      rect(x-14,417,101,74,ink("67452f"));rect(x-14,417,101,11,ink("b17542"))
      rect(x-15,seq(445,488,10),101,3,ink("1c2130"))
      u <- rnorm(88,0,22);w <- x+35+u
      v <- 417-39*exp(-sq(u/44))*runif(88)
      dots <- pal(c("7a2d12","694623","804320")[i+1],c("ffad31","d7c634","f76523")[i+1],runif(88))
      oval(w,v,6,5,dots);oval(w-2,v-2,1.7,1.3,ink("fff070",.5))
    }
    rect(0,429,327,112,ink("101927"))
    rect(0,427,331,13,ink("744630"))
    rect(2,440,309,4,ink("f2873d",.67))
    # Hanging lamps
    for(x in c(79,237)) {
      line(x,156,x,281,ink("0f1e32"),4)
      glow(x,290,168,185,ink("ff8d2a",.58))
      oval(x,291,13,18,ink("ffed97"));oval(x,288,8,13,ink("fffde8"))
      poly(p2(x-34,286,x-14,264,x+13,264,x+34,286),ink("442b20"))
      line(x-33,286,x+32,286,ink("ffa44c"),4)
    }
    # Fabric stripes converge in perspective.
    for(i in 0:11){
      u <- i/12; v <- (i+1)/12
      y <- function(f) 37+88*f
      b <- function(f) 197+48*f+3*sin(31*f+t*3)
      A <- -31+u*323;B <- -31+v*323
      C <- -11+u*370;D <- -11+v*370
      col <- if(i%%3)hue else "ac9874"
      poly(p2(A,y(u),B+1,y(v),D+1,b(v),C,b(u)),ink(col))
      poly(p2(A,y(u),B+1,y(v),D+1,b(v),C,b(u)),linear(0,55,0,248,ink(c("051528","bdecef","000f2c"),c(.48,.27,.14))))
      smooth(p2(C,b(u)-1,D+1,b(v)-1,D,b(v)+25,(C+D)/2,b((u+v)/2)+34,C,b(u)+23),ink(col))
      smooth(p2(A,y(u),C,b(u),C,b(u)+24),ink("b7d5db",.62),1.5)
      # Water streaming from the edge.
      x <- C+fuzz(3,5);y0 <- b(u)+29
      line(x,y0,x-11,y0+runif(3,62,135)+26*sin(t*13+i),ink("d3efff",.38),1.66)
    }
    line(310,267,302,565,ink("121f27"),8)
    line(313,270,305,559,ink("ffba6f",.63),2)
    restore()
  }
  # Silhouettes beneath umbrellas.
  for(i in 1:4){
    x <- c(652,576,346,122)[i]+16*sin(.73*t+i); y <- c(658,681,709,746)[i]
    z <- c(.37,.54,.82,1.16)[i]
    saveG();pose(x,y+1.45*sin(t*4+i),0,z)
    dark <- ink("0d1c30")
    line(-15,-100,-28,0,dark,18);line(12,-100,20,0,dark,17)
    smooth(p2(-42,-55,-28,-166,-9,-190,13,-186,31,-170,42,-52),ink(c("1b2935","603733","122b37","301f33")[i]))
    oval(0,-192,22,28,dark); line(28,-258,28,-122,dark,5)
    smooth(p2(-28,-164,-44,-131,-37,-94),dark,13)
    smooth(p2(15,-169,31,-137,29,-156),dark,12)
    line(31,-171,34,-135,ink("cea46a",.53),2.5)
    oval(26,-155,7,8,ink("854c37"))
    smooth(p2(-20,-187,-5,-162,11,-137,15,-73),ink("e2a450",.37),2)
    line(20,-199,14,-179,ink("f0a562",.54),2)
    smooth(p2(-22,-179,-13,-170,9,-163,22,-179),ink("713b33"),4)
    for(j in 0:5) {
      x <- -111+j*37
      smooth(p2(1,-273,x*.7,-254,x,-214,x+18,-219,x+37,-214,(x+37)*.66,-254),
             ink(if(i==4) c("5c202d","8c3441")[1+j%%2] else c("112030","132f40")[1+j%%2]))
      smooth(p2(1,-273,x*.7,-254,x,-214),ink("8bbcce",.47),1.3)
    }
    restore()
  }
}
# Projected rectangles and lines on a facade.
quadMap <- function(p,u,v){
  x <- mix(mix(p[1,1],p[2,1],u),mix(p[4,1],p[3,1],u),v)
  y <- mix(mix(p[1,2],p[2,2],u),mix(p[4,2],p[3,2],u),v)
  cbind(x,y)
}
facet <- function(p,x,y,u,v,col,w=0) poly(quadMap(p,c(x,u,u,x),c(y,y,v,v)),col,w,TRUE)
cinema <- function(t){
  # Curved central tower and two wings, illuminated from below.
  front <- p2(1168,80,1616,-93,1616,790,1170,673)
  east <- p2(1616,-87,1994,-129,1994,803,1616,790)
  west <- p2(953,221,1173,105,1176,675,959,644)
  rect(938,226,112,439,ink("223e54"))
  for(p in list(west,east)){
    poly(p,linear(0,10,0,450,ink(c("384755","446377","784949","231e33"))))
    for(i in 0:4) {
      u <- i/5;v <- u+.17
      facet(p,u,.01,u+.043,.9,ink("6c6056"))
      facet(p,u+.01,.01,u+.018,.89,ink("95a3a5"))
      facet(p,u+.049,.06,v,.419,ink("162638"))
      facet(p,u+.059,.085,v-.009,.38,ink("244853"))
      facet(p,u+.066,.178,v-.021,.36,ink("f7a44f",.68))
      facet(p,u+.093,.07,u+.103,.394,ink("213647"))
      for(q in c(.127,.227,.327))facet(p,u+.05,q,v,q+.012,ink("202837"))
    }
    for(j in 0:2) {
      facet(p,-.03,-.024+j*.035,1.01,j*.035,ink("191c30"))
      facet(p,-.03,-.025+j*.035,1.01,j*.035-.018,ink("ffbe75"))
    }
  }
  poly(front,linear(1160,0,1640,0,ink(c("233245","b26640","603f3d","ac5b38","273242"))))
  # Ribbed terracotta pilasters
  for(i in seq(0,1,by=.057)) {
    facet(front,i,-.09,i+.016,.52,ink("1e263b"))
    facet(front,i+.018,-.104,i+.021,.56,ink("ffb95f"))
  }
  for(j in 0:4){
    a <- .37-.06*j
    facet(front,a,-.25+.042*j,1-a,.53,ink(c("38394b","683f3f","363243","522e38","302639")[j+1]))
    for(k in c(a,1-a))facet(front,k,-.2+.042*j,k+.011,.56,ink("ffc270"))
  }
  # Sculpted brass sunburst with peacock-blue enamel.
  saveG();pose(1395,182,-.196,1,1.02)
  for(r in c(159,151,145,129,123,111,93)) {
    oval(0,0,r,r,ink(if(r%%2==1)"1e2739" else "42262c"))
    oval(0,0,r,r,ink(if(r%%3==0)"ffcc72" else "cc6f3d"),w=3.3)
  }
  a <- (0:31)*tau/32
  line(51*sin(a),51*cos(a),118*sin(a),118*cos(a),ink("e9924f"),4)
  for(j in 0:15) {
    saveG();pose(0,0,tau*(j+.5)/16)
    diamond <- p2(0,47,-11,92,0,121,11,92)
    poly(diamond,ink("136477"));poly(diamond,ink("ffbd58"),2.1,TRUE)
    oval(0,96,4,7,ink("ec8644"));restore()
  }
  oval(0,0,58,58,ink("6a2b26"));oval(0,0,51,51,ink("ffac3f"))
  glow(0,0,91,84,ink("ffce69",.88));oval(0,0,43,43,ink("ffeb91"))
  a <- (0:65)*tau/66;oval(136*cos(a),136*sin(a),2.8,2.8,ink("ffffb5"))
  restore()
  # Entry, gold illumination through teak doors.
  doors <- p2(1025,439,1957,296,1957,793,1025,655)
  poly(doors,ink("39212a"))
  for(i in 0:6){
    u <- (i/7)^1.55;v <- ((i+1)/7)^1.55
    facet(doors,u,.13,v,.96,linear(0,411,0,773,ink(c("77342c","ffc252","c56b32","542830"))))
    for(j in seq(0,1,length.out=5)) {
      xx <- mix(u,v,j);facet(doors,xx,.18,xx+.003,.98,ink("3e2732"))
    }
    for(j in c(.18,.54,.83,.90,.94))facet(doors,u,j,v,j+.013,ink("38202a"))
    facet(doors,u-.015,.02,u+.027,1,ink("221b2c"))
    facet(doors,u+.001,.02,u+.014,1,ink("80412e"))
    facet(doors,u+.013,.1,u+.016,1,ink("ffbd64"))
    # Corrugated half-moon upper windows
    for(j in 1:8) {
      xx <- mix(u,v,(j-.5)/8)
      facet(doors,xx,.26,xx+.003,.47,ink("efcf83",.65))
    }
  }
  for(i in 3:5){
    z <- c(.65,.85,1.09)[i-2]
    x <- c(1353,1541,1776)[i-2]
    saveG(); pose(x,442,0,z)
    rect(-46,-14,101,227,ink("271b28"));rect(-42,-10,90,218,ink("f8ae51"))
    rect(-39,-7,84,210,linear(0,0,0,202,ink(c("252437","ab4d38","682636"))))
    # Abstract painted silhouettes on the lobby's film posters.
    oval(4,73,38,38,ink("ea923d"))
    oval(-8,74,12,18,ink("222338"))
    smooth(p2(-34,195,-27,111,-9,82,9,102,24,145,37,193),ink("162035"))
    line(-28,76,21,148,ink("fda447"),4)
    oval(21,99,10,13,ink("662130"))
    smooth(p2(3,189,12,126,19,111,25,117,43,189),ink("8c292c"))
    restore()
  }
  # Overhanging marquee, chasing incandescent lamps and its underside.
  eave <- p2(935,447,1983,377,1983,458,1078,491)
  poly(eave,linear(0,368,0,494,ink(c("271929","73352a","ed923d","49222a"))))
  for(j in 1:3) {
    z <- seq(.01,.99,length.out=16)
    p <- quadMap(eave,z,j*.225)
    oval(p[,1],p[,2],4+z*8,2.1+z*2,ink("ffda85"))
    oval(p[,1],p[,2],8+z*16,7+z*4,ink("ffcc68",.26))
  }
  deck <- p2(938,377,1990,139,1990,393,938,466)
  wing <- p2(891,392,939,377,939,466,891,452)
  for(p in list(wing,deck)){
    poly(p,linear(0,192,0,452,ink(c("522433","922f2f","3e1d2c"))))
    for(j in c(.02,.121,.856,.96))facet(p,0,j,1,j+.038,ink("fc873f"))
    for(j in c(.039,.14,.886,.976))facet(p,0,j,1,j+.012,ink("ffe890"))
    for(j in c(.24,.76))facet(p,0,j,1,j+.027,ink("ff5940"))
    facet(p,0,.287,1,.741,ink("321e2d"))
    n <- if(p[1,1]==891) 6 else 60
    u <- (seq_len(n)-.5)/n
    z <- if(n==6)u else .54*u+.46*u^2
    for(k in 0:2) {
      v <- .345+.17*k
      point <- quadMap(p,z,v)
      x <- point[,1];y <- point[,2]
      bright <- sat(.55+.53*sin(tau*(1:n/6-1.6*t-k*.28)))
      radii <- if(n==6)rep(2.6,n)else 3.3+3.6*z
      oval(x,y,radii*2.92,radii*3.5,ink("ff8531",.28*bright))
      oval(x,y,radii,radii,pal("d8632a","ffffa8",bright))
      oval(x,y,radii*.63,radii*.58,ink("ffffd1",bright))
    }
  }
  glow(1779,326,681,217,ink("ff8f2b",.20),-.15)
  glow(1280,393,392,91,ink("ff7c24",.28),-.15)
  glow(1464,617,566,309,ink("ff9343",.14))
}
# Trajectory and tangential chassis frame.
carFrame <- function(t) {
  b <- max(0,t-3.15)
  X <- -.14+.22*exp(-.8*t)-.55*b*b
  Z <- 3.16+2.84*(4-t)
  yaw <- atan((.176*exp(-.8*t)+1.1*b)/2.84)
  impact <- max(0,t-4)
  bounce <- .008*sin(17*t)+.003*sin(37*t)+.065*exp(-impact*5)*sin(impact*23)
  function(x,y,z,suspended=TRUE) {
    d <- pmax(.26,Z+z*cos(yaw)-x*sin(yaw))
    s <- lens/d
    if(suspended)y <- y+bounce
    u <- vp+s*(X+x*cos(yaw)+z*sin(yaw));v <- eye+s*(cameraHeight-y)
    cbind(u,v,s)
  }
}
rickshaw <- function(t,P) {
  wheel <- function(X,Z,r,thick,side=FALSE) {
    a <- ramp(49)*tau
    offset <- seq(-thick,thick,length.out=17)
    for(i in 1:17){
      rim <- P(X+offset[i],r+r*sin(a),Z+r*cos(a),FALSE)
      poly(rim,ink(if(i%%4==0)"27272d" else "0b101a"))
    }
    phi <- -t*2.84/r
    for(k in 1:19){
      th <- phi+tau*k/19
      if(cos(th) < -.03) {
        tread <- P(X+c(-thick,0,thick),r+.999*r*sin(th+c(0,.15,0)),Z+.999*r*cos(th+c(0,.15,0)),FALSE)
        poly(tread,ink("313946"),r*.062*tread[1,3])
      }
    }
    for(i in 1:4) {
      R <- r*c(.72,.62,.54,.19)[i]
      p <- P(X+thick+.005,R*sin(a)+r,Z+R*cos(a),FALSE)
      poly(p,ink(c("7a8a89","313b42","865e46","24212b")[i]))
    }
    A <- phi+tau*(1:6)/6
    b <- P(X+thick+.01,.38*r*sin(A)+r,Z+.38*r*cos(A),FALSE)
    oval(b[,1],b[,2],b[,3]*.005,b[,3]*.009,ink("d0b487"))
  }
  path <- function(p,col,w=0,round=FALSE,close=TRUE) {
    q <- P(p[,1],p[,2],p[,3])
    if(round) smooth(q,col,w,close)
    else poly(q,col,w,close)
  }
  B <- function(...)matrix(c(...),ncol=3,byrow=TRUE)
  wire <- function(p,c,w=.009) {
    pt <- P(p[,1],p[,2],p[,3])
    poly(pt,ink(c),w*mean(pt[,3]))
  }
  disk <- function(x,y,z,rx,ry=rx,col,w=0) {
    a <- tau*ramp(37)
    path(R3(x+rx*cos(a),y+ry*sin(a),z),col,w)
  }
  shade <- function(p,q,cols,st=ramp(length(cols))){
    a <- P(p[1],p[2],p[3]);b <- P(q[1],q[2],q[3])
    linear(a[1],a[2],b[1],b[2],ink(cols),st)
  }
  # Rear tyres and the open cabin.
  wheel(-.555,1.94,.225,.082);wheel(.555,1.94,.225,.086)
  path(B(-.62,.29,.45,-.62,1.63,.53,-.55,1.73,2.15,.63,1.71,2.26,.65,.29,2.26),ink("0e1320"))
  path(B(-.57,1.38,.57,-.56,1.54,1.65,-.56,.77,1.67,-.57,.73,.54),ink("2d485c"))
  path(B(-.62,.38,2.23,.67,.38,2.23,.68,.29,.47,-.61,.33,.47),ink("26232b"))
  path(B(-.56,.65,1.69,.57,.63,1.69,.59,.62,2.18,.58,1.23,2.17,-.59,1.23,2.17),ink("51322e"))
  path(B(-.55,.7,1.39,.57,.7,1.39,.58,.53,1.39,-.56,.54,1.39),ink("924b31"))
  wire(B(-.55,.7,1.39,.56,.7,1.39,.59,.73,1.96),"edb66c",.023)
  # Lining beneath the raised canvas, tie straps and seams on the backrest.
  path(B(-.61,1.52,.42,.624,1.54,.56,.642,1.54,2.31,-.57,1.52,2.27),ink("11121e"))
  path(B(-.53,1.21,2.18,-.55,1.64,2.24,.63,1.64,2.28,.655,1.18,2.22),
       shade(c(-.53,1.2,2.22),c(.605,1.22,2.22),c("10121d","42516a","1a1925")))
  for(u in seq(-.52,.57,.095)){
    wire(B(u,.68,2.08,u,1.21,2.1),"6d4332",.012)
    wire(B(u,.66,2.07,u,.676,1.42),"ac6437",.007)
  }
  wire(B(-.555,1.215,2.125,.597,1.226,2.149),"9b6442",.018)
  path(B(-.28,.37,.825,.32,.37,.824,.323,.68,.816,.272,.88,.835,-.28,.89,.85),
       shade(c(-.28,.7,.83),c(.31,.7,.82),c("0b1221","251f29","52382d")))
  wire(B(.316,.39,.824,.308,.69,.832,.272,.88,.835),"b68f67",.016)
  # Near side doors and mudguards.
  side <- B(.56,.34,.19,.641,.42,.61,.634,.58,.81,.631,.67,1.07,.635,.54,1.19,.643,.45,1.71,
            .64,.86,1.79,.64,1.58,1.87,.6,1.65,2.19,.65,1.39,2.34,.648,.32,2.37,.643,.32,2.21,
            .643,.48,2.08,.649,.51,1.93,.65,.47,1.78,.646,.32,1.64)
  path(side,shade(c(.63,.31,.72),c(.63,.92,.73),c("1c1723","0c141d","805033","121c28","1c1820")))
  wire(B(.65,.45,1.68,.653,.53,1.94,.65,.41,2.26),"e9a246",.017)
  wire(B(.648,.327,.65,.648,.32,1.66),"ffb455",.018)
  wire(B(.659,.38,.53,.66,.38,1.65),"a38961",.015)
  for(h in c(.68,.735,.79,.845,.9)){
    wire(B(.66,h,1.88,.66,h,2.28),"563b2d",.019)
    wire(B(.661,h+.012,1.88,.661,h+.012,2.28),"fdb66a",.006)
  }
  wire(B(.62,.46,1.17,.62,1.65,1.21),"3d3130",.05)
  wire(B(.626,.46,1.166,.626,1.65,1.206),"f4b679",.011)
  path(B(.565,1.672,.52,.606,1.685,2.29,.625,1.49,2.31,.627,1.55,1.62,.633,1.52,1.18,.62,1.56,.438),
       ink("111521"))
  for(v in c(.63,1.1,1.53,1.93))wire(B(.63,1.54,v,.63,1.68,v+.05),"a98a68",.005)
  # Driver, steering arms and brow.
  path(B(-.28,.74,.83,-.234,1.079,.81,-.106,1.18,.814,.114,1.19,.814,.238,1.1,.79,.3,.72,.763),
       ink("604339"),round=TRUE)
  wire(B(.16,1.115,.79,.3,.9,.61,.16,.878,.28),"9d7050",.105)
  wire(B(-.16,1.115,.79,-.3,.9,.61,-.16,.878,.28),"82543a",.09)
  wire(B(-.28,.871,.29,.28,.871,.29),"322932",.044)
  disk(-.008,1.318,.75,.128,.16,ink("101521"))
  disk(-.012,1.295,.724,.106,.13,ink("694135"))
  disk(-.002,1.366,.701,.114,.072,ink("171523"))
  wire(B(-.092,1.31,.7,-.02,1.317,.698,.036,1.32,.699,.084,1.31,.698),"201321",.021)
  wire(B(-.046,1.247,.698,.01,1.252,.698,.05,1.242,.698),"271522",.013)
  disk(-.056,1.298,.687,.013,.009,ink("dfab79"))
  disk(.036,1.298,.687,.013,.009,ink("eab67a"))
  wire(B(.005,1.295,.681,-.013,1.266,.681,.01,1.264,.681),"bd8962",.011)
  wire(B(-.003,1.194,.694,.023,1.184,.694),"da9765",.008)
  wire(B(.094,1.18,.75,.039,1.11,.79,-.054,1.181,.739),"c88c4d",.018)
  # Outer cab and domed roof.
  roof <- B(-.615,1.49,.508,-.608,1.663,.566,-.53,1.736,.625,-.28,1.774,.691,.34,1.767,.699,
            .549,1.738,.628,.624,1.672,.57,.63,1.529,.51)
  path(roof,shade(c(0,1.51,.51),c(0,1.78,.7),c("211b23","0c141d","253344","6d767b")),round=TRUE)
  path(B(.55,1.736,.625,.59,1.757,2.09,.63,1.68,2.29,.63,1.56,2.33,.61,1.55,.55),
       shade(c(.62,1.53,.6),c(.62,1.757,.61),c("191623","141b26","946548")))
  wire(B(.59,1.746,.62,.611,1.748,2.13,.64,1.67,2.31),"fcbe70",.013)
  path(B(.46,1.69,.529,.583,1.748,.612,.64,1.698,.644,.633,1.529,.573,.572,1.532,.488),ink("191b26",.73))
  wire(B(.584,1.738,.617,.638,1.696,.644,.626,1.541,.567),"846749",.01)
  # Yellow fascia is drawn as a frame around real transparent glass.
  rim <- B(-.606,.826,.112,-.587,1.48,.42,-.532,1.595,.519,-.303,1.627,.508,
           .32,1.627,.506,.532,1.597,.519,.59,1.49,.421,.608,.829,.112)
  inner <- B(-.519,.939,.12,-.492,1.437,.408,-.432,1.504,.435,-.26,1.526,.436,
             .26,1.526,.436,.432,1.504,.435,.497,1.44,.41,.521,.94,.119)
  path(B(.603,.828,.107,.593,1.472,.412,.628,1.57,.619,.638,.755,.625,.633,.54,.54,.573,.46,.11),
       shade(c(.62,.66,.12),c(.62,1.52,.62),c("241a20","da7115","ffb221","fda71b")))
  for(i in 1:7){
    path(rbind(rim[i,],rim[i+1,],inner[i+1,],inner[i,]),shade(c(-.61,1.3,.37),c(.61,1.3,.37),
                    c("d36d08","ffd340","ffbe09","f29200","ffce37")))
  }
  path(rbind(rim[8,],rim[1,],inner[1,],inner[8,]),ink("f5a608"))
  path(inner,linear(0,15,200,494,ink(c("4e8baa","254b65","27687b"),c(.48,.37,.36))))
  info <- P(0,1.07,.15);size <- info[3]
  path(inner,ink("201c24"),size*.028)
  path(inner,ink("fcdf84"),size*.004)
  wire(B(-.537,1.589,.51,-.3,1.628,.505,.295,1.628,.505,.532,1.597,.519),"121925",.023)
  # Reflections, drops and a working wiper
  path(B(-.488,1.423,.378,-.44,1.494,.432,-.269,1.511,.427,-.46,1.005,.149,-.504,1.005,.149),ink("a3dfff",.24))
  path(B(.169,1.501,.421,.271,1.508,.429,.071,.948,.13,-.035,.948,.13),ink("ffc775",.18))
  n <- 238; x <- runif(n,-.464,.464); y <- .974+.52*frac(runif(n)-t*runif(n,.026,.23))
  q <- P(x,y,mix(.131,.432,(y-.949)/.56))
  oval(q[,1],q[,2],size*runif(n,.001,.005),size*runif(n,.002,.008),ink("d4ecfc",.56))
  wiper <- .85*sin(6.9*t)
  tip <- c(.424*sin(wiper),.955+.456*cos(wiper),.11+.27*cos(wiper))
  wire(rbind(c(0,.953,.114),tip),"0b1622",.017)
  wire(rbind(mix(c(0,.953,.114),tip,.41),tip+c(.048*sin(wiper),.053*cos(wiper),.025*cos(wiper))),"101921",.027)
  # Wet rivulets glint as they move down the paintwork.
  for(i in 1:17) {
    zz <- .38+.013*i
    y1 <- .936+.48*frac(.789*i-.374*t)
    wire(B(.64,y1,zz,.641,y1-.038-.021*sin(i),zz+.009),"eebf4b",.0022)
  }
  # Side mirrors and stalks
  for(s in c(-1,1)){
    stem <- B(s*.511,.884,.093,s*.72,.993,.148,s*.769,1.105,.179)
    wire(stem,"211720",.023);wire(stem,"aea693",.008)
    disk(s*.774,1.143,.172,.08,.091,ink("091520"))
    disk(s*.778,1.156,.171,.065,.058,ink("264359"))
    disk(s*.772,1.178,.17,.038,.016,ink(if(s<0)"8bcee8" else "ffb568"))
  }
  # Single exposed wheel. Twin forks flank the mudguard.
  wheel(0,0,.219,.074)
  for(s in c(-1,1)){
    wire(B(s*.09,.204,0,s*.102,.556,.018),"181922",.052)
    wire(B(s*.099,.212,-.003,s*.106,.546,.013),"bbb9a0",.017)
  }
  hood <- B(-.549,.395,.188,-.613,.543,.126,-.599,.866,.132,-.317,.873,.039,
            0,.88,.003,.317,.873,.039,.598,.866,.132,.606,.545,.126,.542,.394,.188,
            .24,.38,.083,.172,.464,-.049,-.172,.464,-.049,-.24,.38,.083)
  path(hood,shade(c(-.62,.6,.12),c(.62,.6,.12),c("475866","09131d","172433","0b121a","785036")),round=TRUE)
  wire(B(-.601,.836,.13,-.314,.848,.04,0,.852,.003,.314,.848,.04,.601,.836,.13),"ffae0c",.04)
  wire(B(-.6,.808,.126,-.286,.817,.041,0,.817,.011,.286,.817,.041,.6,.808,.126),"fcc954",.01)
  wire(B(-.543,.41,.17,-.221,.382,.074,-.171,.456,-.046,.171,.456,-.046,.221,.382,.074,.543,.41,.17),"b6b299",.013)
  for(s in c(-1,1)){
    disk(s*.46,.639,.067,.093,.073,ink("12161d"))
    disk(s*.46,.639,.065,.076,.054,ink("df7621"))
    disk(s*.46,.644,.063,.045,.039,ink("ffdb67"))
    for(y in seq(.487,.553,.021))wire(B(s*.346,y,.04,s*.512,y,.113),"030f19",.011)
  }
  # Mudguard, blank license plate and chrome lamp.
  shape <- B(-.127,.327,-.233,-.136,.447,-.086,-.089,.489,.024,.098,.491,.026,
             .143,.444,-.086,.131,.325,-.233,.076,.308,-.262,-.077,.308,-.255)
  path(shape,shade(c(-.151,.35,-.2),c(.151,.35,-.2),c("203142","344554","10202f","0b141c","b48648")),round=TRUE)
  wire(B(-.127,.324,-.235,0,.311,-.255,.127,.324,-.235),"bdbfa8",.012)
  path(B(-.119,.516,-.096,.121,.516,-.096,.121,.455,-.129,-.119,.455,-.129),ink("eca419"))
  for(s in c(-1,1))disk(.094*s,.49,-.125,.007,.008,ink("41282b"))
  for(j in 1:6){
    r <- c(.159,.148,.134,.12,.104,.086)[j]
    disk(0,.68,-.059-j*.009,r,r,ink(c("040e16","c3b79b","29232a","ff9f25","ffd962","ffffe1")[j]))
  }
  center <- P(0,.682,-.118);x <- center[1]; y <- center[2]; z <- center[3]
  op(ADD);glow(x,y,z*.66,z*.56,ink("ff8e2f",.59))
  glow(x,y,z*.29,z*.31,ink("ffe071",.96));glow(x,y,z*.7,z*.029,ink("ffeba1",.57));op(OVER)
}
curb <- function(x) 605+.186*abs(x-848)
# The water displacement grid combines short capillary waves and the longer
# travelling collision ring.
flood <- function(t,P){
  X <- seq(0,1920,6);Y <- seq(600,1080,2.5)
  x <- rep(X,length(Y));y <- rep(Y,each=length(X))
  b <- curb(x)
  z <- sat((y-b)/375)
  d <- sqrt(sq(x-707)+sq((y-772)*3.3))
  pulse <- max(0,t-4)*661
  surge <- sm(4,4.1,t)*exp(-sq((d-pulse)/144))*sin(.16*(d-pulse))
  wave <- sin(.028*x+1.104*y-8*t+1.38*sin(.015*x+.237*y-4*t))+
    .64*sin(.063*x-.59*y+6*t)+.49*cos(.109*x+.328*y-6*t)+.74*sin(.012*x+.53*y-4*t)
  chop <- sin(.25*x+.1*y+9*t)+sin(1.55*y+.193*x+4*t)
  dx <- (2+z*9)*wave+5*surge
  dy <- (6+z*27)*(wave+.34*chop)+42*surge
  a <- sat((y-b+5)/5)
  # Delayed wake left by the rear wheel spreads across the last shot.
  wake <- sm(4.36,4.71,t)
  trail <- sqrt(sq(.66*x-192)+sq((y-825)*2.2))
  w0 <- trail-(t-4.49)*555
  dy <- dy+wake*(12*sin(.064*w0)+19*sin(.12*w0)*exp(-sq(w0/210)))*exp(-trail/1150)
  canvas(2,TRUE)
  mesh(1,2,X,Y,x+dx,2*b-y+dy*(.2+.8*a),.84*a)
  canvas(0)
  u <- seq(0,1920,12)
  paths(c(u,1920,0),c(curb(u)-4,1080,1080),linear(0,644,0,1080,ink(c("335c76","233d56","172c40","091a2b"))))
  layer(2)
  # Paint a second crop for the car. Its contact lies in front of the building plane.
  pos <- P(0,0,0,FALSE); sx <- pos[1];sy <- pos[2];size <- pos[3]
  carline <- sy-sat((x-sx)/max(1,size),0,1.8)*size*.105
  canvas(4,TRUE)
  mesh(3,4,X,Y,x+.52*dx,2*carline-y+dy*.54,.53*sm(0,9,y-carline))
  canvas(0)
  rear <- P(.55,1e-4,1.94,FALSE)
  glow(rear[1]-.32*rear[3],rear[2],1.07*rear[3],.26*rear[3],ink("041324",.91))
  glow(sx+.28*size,sy,.97*size,.21*size,ink("041324",.77))
  layer(4)
  lamp <- P(0,.682,-.118)
  if(t<5.06){
    # Broken path of light across the water, extending towards the lens.
    n <- 700; yy <- runif(n,max(632,sy-.06*size),max(1090,sy+.55*size))
    progress <- sat((yy-sy)/350)
    xx <- lamp[1]+rnorm(n,0,size*(.039+.113*progress))+sin(.68*yy+t*13)*(.042*size)
    scale <- .014*size+14*progress
    op(ADD)
    glow(lamp[1],sy+size*.38,size*.43,395,ink("ff8d31",.56))
    glow(lamp[1],sy+size*.37,size*.19,321,ink("ffd866",.49))
    line(xx,yy,xx+scale*runif(n,.4,3),yy+fuzz(n),ink("ffe181",runif(n,.05,.54)),runif(n,.6,2.15))
    op(OVER)
  }
  set.seed(6764)
  rear <- P(.55,0,1.94,FALSE)
  if(t>4.32){
    r <- sm(4.31,4.66,t)
    glow(rear[1],rear[2],.41*rear[3],.076*rear[3],ink("ffd894",.72*r))
  }
  # Long pools of light and dark interrupted by rain impacts.
  n <- 5600; x <- runif(n,-48,1966); y <- runif(n,631,1084)
  scale <- (y-587)/255
  col <- ifelse(x>986,ink("ffbf62"),ink("b5e7ff"))
  live <- (y>curb(x)-2)
  y <- y+scale*sin(7*t+.049*x+.34*y)
  line(x,y,x+runif(n,8,42)*scale,y+fuzz(n,.61),alpha(ifelse(runif(n)>.5,col,ink("07121d")),runif(n,.014,.32)*live),runif(n,.39,1.42)*scale)
  n <- 1290
  x <- runif(n,-20,1940);y <- runif(n,631,1089)
  z <- frac(runif(n)+t*runif(n,1.6,2.8))
  d <- (y-521)/320; r <- .8+runif(n,4,24)*z*d
  live <- (y>curb(x))
  col <- ifelse(x>1000,ink("ffe3a4"),ink("caedff"))
  oval(x,y,r,r*(.092+.047*d),alpha(col,.45*live*(1-z)^1.3),w=.45+.8*d)
  line(x,y,x+fuzz(n,1.4),y-16*d*sm(.31,0,z),alpha(col,live*sm(.31,.03,z)*.85),.58+.66*d)
  if(t>4)for(k in 1:6){
    d <- (t-4-.092*k)
    if(d>0){
      r <- (d^.71)*643
      oval(698,771,r,r*.22,ink("ffc078",.4*exp(-1.74*d)),w=3.5)
      oval(698,771,r-6,r*.22-2,ink("add9f1",.31*exp(-1.74*d)),w=1.2)
    }
  }
}
rain <- function(t,near=FALSE) {
  n <- if(near) 1776 else 5342
  d <- if(near)runif(n,.5,1.05) else runif(n,.16,.56)
  x <- (runif(n,0,2140)-t*(137+262*d))%%2140-110
  y <- (runif(n,0,1275)+t*(1084+2061*d))%%1275-116
  l <- runif(n,27,113)*d
  k <- (if(near).34 else .42)*runif(n,.12,.95)
  col <- ifelse(x>1020&y>240,ink("ffe6ae"),ink("c9ebff"))
  line(x,y,x-l*.154,y+l,alpha(col,k),d*runif(n,.75,2.12))
}
splash <- function(t,P){
  # Continuous shallow splashes before the impact.
  center <- P(0,0,0,FALSE); x <- center[1];y <- center[2]; s <- center[3]
  for(dir in c(-1,1)){
    n <- 294; a <- frac(runif(n)+3.2*t)
    dx <- runif(n,.12,.52);dy <- runif(n,.02,.151)
    X <- x+s*dir*(.067+dx*a);Y <- y-s*(dy*4*a*(1-a))
    line(X,Y,X+dir*.021*s,Y+.007*s,ink("e0f3ff",.64*(1-a)),runif(n,.002,.008)*s)
  }
  # A separate streak of water peels away from the near rear tyre.
  rear <- P(.555,0,1.94,FALSE); rx <- rear[1];ry <- rear[2];size <- rear[3]
  n <- 525; phase <- frac(runif(n)+2.4*t)
  X <- rx+(phase*runif(n,.2,.95)+fuzz(n,.09))*size
  Y <- ry-size*phase*(1-phase)*runif(n,.07,.55)
  line(X,Y,X+.019*size,Y+fuzz(n,3),ink("fbe9bd",sm(3.38,4.38,t)*runif(n,.17,.86)*(1-phase)),runif(n,.002,.009)*size)
  dt <- t-4
  if(dt<=0||dt>1.42)return(invisible(NULL))
  for(dir in c(-1,1)){
    # Low curling sheet clinging to the tyre as the main spray travels away.
    h <- sm(0,.104,dt)*sm(.57,.18,dt)
    for(j in 1:78) {
      z <- ramp(22);cd <- runif(1,.2,.76)
      X <- x+s*dir*(.06+z*cd)+h*sin(7*z+j)*11
      Y <- y-s*(h*z*(1.7-z)*runif(1,.1,.5)+.025)+h*cos(10*z+j)*8
      paths(X,Y,ink(if(dir<0)"ceecff" else "ffe8ba",.27*h),runif(1,1,4.7))
    }
    # Fan sheets ejected from the front tyre, then ballistic shattering.
    spray <- function(u,k,r,speed=1) {
      age <- pmax(0,dt-.147*u)
      jitter <- .068*sin(52*u+3*k)+.035*cos(153*u+2*k)+.013*sin(341*u+1.7*k)
      launch <- (2.1+1.97*exp(-sq((u-.43)*2.77))+jitter*5)*speed
      h <- launch*age-4.905*age^2
      reach <- (6.4-4.14*u)*age+.065*jitter
      z <- 3.16-.34*u-age*(.64+1.4*u)+.08*r
      sl <- lens/pmax(z,1.03)
      X <- vp+sl*(-.529-.18*u+dir*(.041+reach*(.85+.055*k)))
      Y <- eye+sl*(cameraHeight-pmax(.004,h))
      cbind(X,Y,sl,h)
    }
    for(j in 1:6){
      u <- ramp(188)
      crest <- spray(u,j,0,.79+j*.031)
      foot <- spray(u,j,0,.59+j*.031)
      col <- if(dir>0)"ffd792" else "99e2ff"
      poly(rbind(crest,foot[nrow(foot):1,]),ink(col,.138*sm(.69,.3,dt)))
      poly(crest,ink("e9f9ff",.42*sm(.78,.3,dt)),1.52)
    }
    n <- 4350; u <- runif(n); k <- runif(n,-2,7)
    speeds <- runif(n,.34,1.32); r <- rnorm(n)
    p <- spray(u,k,r,speeds)
    live <- (p[,4]>.007)
    xx <- p[,1]+rnorm(n,0,25)*dt
    yy <- p[,2]
    col <- pal(if(dir<0)"426587" else "906842",if(dir<0)"dcf9ff" else "fffcdc",runif(n,.27,1),live*runif(n,.29,.99))
    line(xx,yy,xx+dir*runif(n,1,11),yy-(speeds*3.7-9.81*dt)*runif(n,.2,4.7),col,runif(n,.71,4.2))
    oval(xx[live],yy[live],runif(n,.42,3.4)[live],runif(n,.41,2.7)[live],ink("e7f7ff",.64))
  }
}
paint <- function(t) {
  P <- carFrame(t)
  canvas(1,TRUE)
  distanceView(t);market(t);cinema(t)
  rain(t)
  canvas(0);layer(1)
  canvas(3,TRUE)
  if(t<5.57)rickshaw(t,P)
  canvas(0)
  set.seed(243489)
  flood(t,P);layer(3)
  # Consistent random streams keep rain tied to time even after the vehicle departs.
  set.seed(1122)
  splash(t,P)
  set.seed(3332)
  rain(t,TRUE)
  rect(0,0,1920,1080,radial(880,469,1186,ink("041629",c(0,.02,.48)),c(0,.61,1)))
}
