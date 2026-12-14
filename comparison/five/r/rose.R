# Andalusian court. Repeating horseshoe arches recede toward the garden.
# The dancer turns about the ball of the standing foot.
origin <- c(960,877)
columns <- function(x,y,h,r,shade=0) {
  saveG();pose(x,y,0,r/37,h/300)
  rect(-37,-291,74,287,linear(-37,0,37,0,ink(c("cf995f","ffe6b5","fff4d8","e5b988","ae7c62","826157")),
                              c(0,.15,.31,.66,.9,1)))
  for(i in c(-31,-26,18,25))rect(i,-285,1.3,276,ink("70463c",.29))
  for(i in 0:5){
    y <- c(-303,-291,-277,-36,-23,-11)[i+1]
    w <- c(64,56,45,44,53,63)[i+1]
    rect(-w,y,2*w,13,linear(-w,0,w,0,ink(c("eab66f","ffefbf","c68f5a","765144"))))
    rect(-w,y+10,2*w,3,ink("684737"))
  }
  rect(-68,-332,136,28,ink("9c633a"))
  rect(-64,-331,128,6,ink("f4bd6f"))
  for(i in -4:4)poly(p2(14*i-6,-324,14*i,-309,14*i+6,-324),ink("fcdda2"))
  if(shade>0)rect(-37,-268,74,230,ink("203640",shade))
  restore()
}
arch <- function(x,y,r,foot,dark=FALSE) {
  # Carved archivolts and radial brick voussoirs.
  a <- seq(-.285,pi+.285,length.out=28)
  outer <- r*1.222
  arc <- function(q,R)cbind(x-R*cos(q),y-R*sin(q))
  frame <- rbind(c(x-1.29*r,foot),c(x-1.29*r,y-1.46*r),c(x+1.29*r,y-1.46*r),
                 c(x+1.29*r,foot),c(x+.961*r,foot),
                 arc(seq(pi+.285,-.285,length.out=97),r*.995),c(x-.961*r,foot))
  poly(frame,linear(x-r,y-r,x+r,y,ink(if(dark)c("72604a","a97549","564334")else c("f7c78c","fff1bf","e4aa74"))))
  # Guilloche frieze.
  fr <- y-1.315*r
  rect(x-r*1.28,fr-.091*r,2.56*r,.132*r,ink("214e52"))
  for(i in -10:10){
    xx <- x+i*r*.119
    poly(p2(xx-.061*r,fr-.023*r,xx,fr-.077*r,xx+.061*r,fr-.023*r,xx,fr+.026*r),
         ink("d2bc79"),r*.008,TRUE)
    oval(xx,fr-.024*r,.012*r,.012*r,ink("f9d48f"))
  }
  # Plaster rosettes in the spandrels.
  for(s in c(-1,1)){
    xx <- x+s*r*1.017;yy <- y-r*.99
    a0 <- (1:12)*tau/12
    oval(xx,yy,r*.171,r*.171,ink("a56c47"))
    oval(xx,yy,r*.15,r*.15,ink("175a5a"))
    oval(xx+.079*r*cos(a0),yy+.079*r*sin(a0),.061*r,.022*r,ink("e9cd80"),a0)
    oval(xx,yy,r*.044,r*.044,ink("d58d37"))
  }
  for(i in 1:27){
    angle <- seq(a[i]-.0009,a[i+1]+.0009,length.out=8)
    P <- rbind(arc(angle,r),arc(rev(angle),outer))
    cols <- if(i%%2) c("e1b16b","fff2ca","ecbc7c")else c("8d2c20","d65b36","78251e")
    poly(P,linear(P[1,1],P[1,2],P[14,1],P[14,2],ink(cols)))
    line(P[1,1],P[1,2],P[16,1],P[16,2],ink("9c694c"),max(1,.005*r))
    if(i%%2) {
      m <- mean(angle)
      d <- arc(m,r*1.107)
      oval(d[1],d[2],r*.026,r*.015,ink("d9a76a"),m)
    }
  }
  q <- seq(-.285,pi+.285,length.out=112)
  for(k in 1:6){
    rr <- c(1.245,1.233,1.218,1.009,.975,.953)[k]
    poly(arc(q,r*rr),ink(c("985639","fede9a","a87449","8b562e","633d31","fae09e")[k]),r*c(.023,.014,.011,.025,.048,.01)[k])
  }
  for(s in c(-1,1)){
    xx <- x+s*1.027*r
    columns(xx,foot,foot-y-.274*r,.098*r,if(dark).34 else 0)
  }
  if(dark)poly(frame,ink("1b3541",.23))
}
garden <- function() {
  rect(0,0,1920,1080,linear(0,18,0,643,ink(c("4e9699","acd0b5","fff3ba","eaab67"))))
  # Sun-struck hillside and distant buildings.
  for(i in 1:3) {
    x <- seq(0,1920,18)
    y <- 220+69*i+35*sin(x*.013+i)+11*sin(x*.032)+23*cos(.005*x)
    paths(c(x,1920,0),c(y,800,800),ink(c("90a787","9f9a69","60795e")[i],.71))
  }
  for(x in c(685,1232,412,1522)){
    h <- runif(1,196,333)
    rect(x-44,h,88,494-h,ink("fbde99"))
    rect(x+21,h,23,494-h,ink("d79755"))
    poly(p2(x-63,h,x,h-61,x+63,h),ink("ba5736"))
    rect(x-24,h+16,21,43,ink("57392c"));oval(x-13,h+16,10.5,13,ink("57392c"))
  }
  for(i in 1:22){
    x <- sample(c(1:800,1110:1920),1)
    y <- runif(1,327,452);r <- runif(1,32,107)
    oval(x,y,r,r*2.37,ink("355949"))
    n <- 240
    u <- runif(n,0,tau); q <- sqrt(runif(n))
    oval(x+r*q*cos(u),y+q*r*2.19*sin(u),runif(n,2,19),runif(n,6,28),
         pal("154437","829651",sat(.39-.38*cos(u)+fuzz(n,.33))))
  }
  rect(0,0,1920,605,ink("ffefa9",.28))
}
# Flowers clustered on hanging lengths of vine, swaying gently at their tips.
garland <- function(t,side) {
  saveG();pose(if(side<0)0 else 1920,0,0,-side,1)
  for(i in 1:16) {
    n <- 34;x <- runif(1,-32,592);h <- (1-x/667)*runif(1,111,384)
    v <- ramp(n)
    X <- x+29*sin(v*4+i)+v*5*sin(2.6*t+i)
    y <- -19+v*h
    paths(X,y,ink("3f4926"),3.6)
    lx <- X+fuzz(n,32); ly <- y+fuzz(n,26)
    oval(lx,ly,runif(n,11,31),runif(n,5,13),pal("163e34","839040",runif(n)),runif(n,-1.6,1.6))
    for(j in 1:4) {
      cx <- sample(lx,1);cy <- sample(ly,1)
      k <- 19
      px <- rnorm(k,cx,22);py <- rnorm(k,cy,19)
      oval(px,py,runif(k,5,16),runif(k,3,12),pal("7e152e","ff6641",runif(k)),runif(k,-1.5,1.5))
      oval(px-3,py-2,runif(k,1,4),2.1,ink("ffd078",.69))
    }
  }
  restore()
}
court <- function(t) {
  garden()
  rect(0,533,1920,107,linear(0,533,0,638,ink(c("6d8764","96ab81","eed89d","eabc80"))))
  for(y in c(543,563,596,618))rect(0,y,1920,2,ink("786347",.62))
  for(x in seq(-310,2320,117))line(960+(x-960)*.43,534,x,629,ink("66563b",.24),1.8)
  for(i in -2:2)arch(960+423*i,346,166,538,TRUE)
  glow(890,311,503,417,ink("ffe5ae",.72))
  for(i in c(-2,2,-1,1,0))arch(960+744*i,331,292,635,FALSE)
  # The side bays lead obliquely toward the central vanishing point.
  for(s in c(-1,1)){
    saveG();pose(if(s<0)0 else 1920,0,0,-s,1)
    poly(p2(0,0,572,0,545,55,415,73,319,143,162,273,72,398,0,387),ink("7d492e"))
    for(i in 0:11){
      a <- i*pi/28+.22
      u <- (i+1)*pi/28+.22
      p <- p2(535-511*cos(a),479-471*sin(a),535-511*cos(u),479-471*sin(u),
              535-619*cos(u),479-564*sin(u),535-619*cos(a),479-564*sin(a))
      poly(p,ink(if(i%%2)"f8c886" else "96311e"))
    }
    columns(61,627,297,66,.23)
    # Brass lanterns on long chains.
    for(k in c(1,2)){
      x <- c(340,559)[k];y <- c(301,237)[k]
      z <- if(k==1)1 else .73
      saveG();pose(x,y,0,z)
      line(0,-390,0,-63,ink("482f2a"),3)
      poly(p2(-27,-25,0,-72,27,-25,21,21,0,49,-21,21),ink("563627"))
      poly(p2(-20,-23,0,-38,20,-23,14,18,0,28,-14,18),ink("ffc374"))
      line(0,-42,0,27,ink("774425"),5)
      oval(0,51,5,9,ink("372b22"))
      glow(0,-18,75,115,ink("ffca6d",.34))
      restore()
    }
    restore()
    garland(t,s)
  }
  # Warm afternoon air behind the dancer.
  glow(753,244,733,631,ink("fff2c6",.37))
}
# A tiled plane with perspective joints and inlaid ceramic stars.
paving <- function(t){
  rect(0,627,1920,454,linear(0,627,0,1080,ink(c("ccb28a","e5c79a","89a192","366b69"))))
  row <- c(627,642,662,688,725,774,846,953,1117)
  for(i in 1:8){
    a <- row[i];b <- row[i+1]
    tile <- function(u,v){
      y <- mix(a,b,v)
      cbind(960+(y-464)*.437*u,y)
    }
    for(j in -16:15){
      p <- tile(c(j,j+1,j+1,j),c(0,0,1,1))
      poly(p,ink(if((i+j)%%2)"bed9c0" else "c68b56",.46))
      poly(p,ink("554a39",.45),2.1,TRUE)
      if((i+j)%%2==0){
        a1 <- tau*(0:15)/16
        r <- rep(c(.351,.161),8)
        p <- tile(j+.5+cos(a1)*r,.5+sin(a1)*r)
        poly(p,ink("146663",.67));poly(p,ink("ebcf94"),1.6,TRUE)
      }
    }
  }
  # Long shadows from the colonnade.
  for(i in 0:3)poly(p2(-315+i*833,628,-199+i*833,628,246+i*833,1080,-115+i*833,1080),ink("193e44",.27))
}
# Choreography. Integrate a trapezoid of angular velocity to make two full
# turns, with finite acceleration and a held finish.
turn <- function(t){
  s <- sat((t-1.5)/3)
  f <- .14
  progress <- if(s<f) s*s/(2*f) else if(s>1-f) 1-f-(1-s)^2/(2*f) else s-.5*f
  tau*2*progress/(1-f)
}
bodyAt <- function(t){
  theta <- turn(t)
  speed <- min(sm(1.4,1.91,t),sm(4.66,4.08,t))
  settle <- max(0,t-4.34)
  spread <- sm(1.45,2.5,t)*sm(5.84,4.29,t)
  kick <- sm(4.31,4.69,t)*exp(-2.1*settle)*sin(8.8*settle)
  flare <- sat(spread+.044*speed*sin(4.4*t)+.166*kick)
  rise <- sm(0,1.49,t)*sm(5.71,4.28,t)
  shoulder <- theta+.14*speed*cos(theta-.4)+.055*sin(t*2)
  face <- theta-.74*sin(theta)+.13*sm(1.55,.45,t)+.04*sin(2*t)
  sway <- 15*speed*cos(theta)+5*sin(2.52*t)
  list(t=t,theta=theta,speed=speed,flare=flare,shoulder=shoulder,face=face,
       x=12*(1-rise)+sway,waist=438-12*rise+3*speed*cos(2*theta)+3*sin(3*t),
       bend=3*cos(t*2.3)+8*speed*sin(theta),rise=rise)
}
# Local x points to the dancer's left, z toward the camera at the opening.
world <- function(x,y,z,a=0,cx=0) cbind(cx+x*cos(a)+z*sin(a),y,-x*sin(a)+z*cos(a))
project <- function(p) cbind(960+p[,1]*(1+.00021*p[,3]),p[,2]+p[,3]*(.117+.000166*(p[,2]-278)))
s2 <- function(x,y,z,a=0,cx=0)project(world(x,y,z,a,cx))
# Sort patches by depth. Lighting follows the normal of each cloth patch.
patches <- function(X,Y,Z){
  n <- nrow(X);m <- ncol(X)
  gather <- function(A)rbind(as.vector(A[-n,-m]),as.vector(A[-1,-m]),as.vector(A[-1,-1]),as.vector(A[-n,-1]))
  x <- gather(X);y <- gather(Y);z <- gather(Z)
  dx <- x[2,]+x[3,]-x[1,]-x[4,];dy <- y[2,]+y[3,]-y[1,]-y[4,];dz <- z[2,]+z[3,]-z[1,]-z[4,]
  u <- x[3,]+x[4,]-x[1,]-x[2,];v <- y[3,]+y[4,]-y[1,]-y[2,];w <- z[3,]+z[4,]-z[1,]-z[2,]
  nx <- dy*w-dz*v;ny <- dz*u-dx*w;nz <- dx*v-dy*u
  len <- sqrt(nx*nx+ny*ny+nz*nz+.00001)
  nx <- nx/len;ny <- ny/len;nz <- nz/len
  key <- sat(-.68*nx-.48*ny+.54*nz)
  spec <- sat(-.384*nx-.237*ny+.884*nz)^13
  rim <- sat(.71*nx-.63*ny+.25*nz)^5
  list(X=960+x*(1+.00021*z),Y=y+z*(.117+.000166*(y-278)),z=colMeans(z),
       light=sat(.115+.73*key+.18*rim+.23*nz),spec=spec,rim=rim,n=n-1,m=m-1)
}
silk <- function(m,k=1) {
  shine <- m$spec
  light <- sat(k*m$light)
  rgb8(57+164*light+49*shine+21*m$rim,3+17*light+46*shine+16*m$rim,19+15*light+35*shine+8*m$rim)
}
gold <- function(m) {
  l <- sat(.25+.66*m$light+.26*m$spec)
  rgb8(147+144*l,64+162*l,16+127*l+91*m$spec)
}
renderPatches <- function(p,keep=rep(TRUE,length(p$z))) {
  k <- which(keep)
  k <- k[order(p$z[k])]
  aa(1);paths(p$X[,k],p$Y[,k],p$col[k],0,4);aa()
}
# The fabric follows fixed-length radial seams. Raising the flare changes
# their inclination, with an angular lag at the hem and a separate flounce
# riding on each tier.
skirt <- function(g){
  u <- ramp(141); theta <- g$theta;t <- g$t
  F <- g$flare
  phi <- mix(.043+.898*u^1.68,.474+.925*sm(0,.565,u),F)
  R <- 52+c(0,cumsum(sin(phi[-1])))*(410/140)
  Y <- g$waist-1+c(0,cumsum(cos(phi[-1])))*(410/140)
  tiers <- vector("list",7)
  for(j in 1:4) {
    a <- seq(-pi,pi,length.out=213)
    v <- c(0,.092,.192,.3,.41,.52,.62,.72,.788,.811,.839,.905,.954,.99,1)
    q <- (j-1+v)/4
    k <- length(a); l <- length(q)
    ring <- function(x)matrix(rep(x,each=k),k,l)
    A <- matrix(a,k,l);V <- ring(v); Q <- ring(q)
    tilt <- ring(approx(u,phi,q)$y)
    # A travelling fold can be followed around the figure as she turns.
    twist <- .73*(theta-turn(t-.49))*Q^1.31 + .21*Q*sin(t*4)
    M <- A-theta+twist
    ripple <- sin(9*M+2.17*Q)+.52*sin(13*M-2.3*Q+.55*j)
    festoon <- sin(11*M+.64*j+1.43*V)+.33*sin(23*M+V)
    draught <- 8*Q+9*Q*F
    lobe <- (9+16*Q)*V^1.42*(1+.54*festoon)
    bias <- draught*ripple+lobe
    r <- ring(approx(u,R,q)$y)+bias*cos(tilt)+F*Q^2*(24*sin(5*M)+11*cos(8*M))
    # Four overlapping ruffles. Each lower edge throws out and curls up.
    y <- ring(approx(u,Y,q)$y)-bias*sin(tilt)*.63+
      Q^1.3*(4.6*festoon+F*(31*sin(2*M+1.4*t)+16*cos(4*M-2.1*t)+11*ripple))
    x <- r*sin(A)+g$x*(1-.5*Q)
    z <- r*cos(A)
    P <- patches(x,y,z)
    depth <- rep(v[-l],each=k-1)
    P$col <- silk(P,.67+.36*sm(.05,.39,depth))
    edge <- depth>=.905|depth==.811
    P$col[edge] <- gold(P)[edge]
    P$col[depth>=.99] <- ink("7b1f14")
    tiers[[j]] <- P
    if(j>1){
      inset <- patches(cbind(ringX,x[,1]),cbind(ringY,y[,1]),cbind(ringZ,z[,1]))
      inset$col <- silk(inset,.28)
      tiers[[j+3]] <- inset
    }
    ringX <- x[,l];ringY <- y[,l];ringZ <- z[,l]
  }
  list(X=do.call(cbind,lapply(tiers,'[[',"X")),Y=do.call(cbind,lapply(tiers,'[[',"Y")),
       z=unlist(lapply(tiers,'[[',"z")),col=unlist(lapply(tiers,'[[',"col")))
}
# A smoothly tapering limb with an articulated centreline. Normals are
# computed after projection so the wrist and elbow retain their thickness.
tube <- function(p,r,col,edge=NULL) {
  k <- nrow(p)
  ctr <- curve2(p,max(18,k*5));rad <- cr(r,ramp(nrow(ctr)))
  n <- nrow(ctr)
  d <- ctr[c(2:n,n),]-ctr[c(1,1:(n-1)),]
  normal <- cbind(d[,2],-d[,1])/sqrt(rowSums(d*d)+.01)
  top <- ctr+normal*rad;bottom <- ctr-normal*rad
  a <- top[round(n*.48),];b <- bottom[round(n*.48),]
  q <- rbind(top,bottom[n:1,])
  if(a[1]>b[1]){temp <- a;a <- b;b <- temp}
  poly(q,linear(a[1],a[2],b[1],b[2],ink(col)))
  if(!is.null(edge))poly(q,ink(edge,.48),.9,TRUE)
}
legs <- function(g) {
  dt <- g$t; theta <- g$theta
  take <- sm(.85,1.64,dt)*sm(5.32,4.32,dt)
  for(s in c(-1,1)){
    if(s==-1){
      # The toe stays over the same point on the wet floor.
      foot <- c(0,877,0)
      knee <- world(-10,668-g$rise*10,14,theta,g$x*.31)[1,]
      ang <- theta-.39
      ankle <- world(0,825-9*g$rise,-38,ang)[1,]
    } else {
      ang <- theta+.78
      knee <- world(73+44*take,655-22*take,28+6*take,theta,g$x*.51)[1,]
      foot <- world(146-74*take,870-88*take,-25-43*take,theta)[1,]
      ankle <- foot+world(0,-52,-36,ang)[1,]
    }
    hip <- world(39*s,489,0,theta,g$x)[1,]
    r <- rbind(hip,mix(hip,knee,.51),knee,mix(knee,ankle,.29)+c(-5,0,-2),
               mix(knee,ankle,.68),ankle,mix(ankle,foot,.41))
    skinTube(project(r),c(34,29,19,22,15,10,8),.61)
    # Red satin shoe with a pointed toe, gold buckle and high heel.
    a <- project(rbind(ankle,mix(ankle,foot,.56),foot))
    H <- ankle+c(-7*sin(ang),15,-7*cos(ang))
    B <- H+c(-6*sin(ang),if(s<0)33-12*g$rise else 30,-6*cos(ang))
    line(project(rbind(H))[1],project(rbind(H))[2],project(rbind(B))[1],project(rbind(B))[2],ink("571226"),7.2)
    tube(a,c(10,15,8),c("e73a2c","9c131f","640c1e"),"50112b")
    oval(a[3,1],a[3,2]-5,10,6.4,ink("970f1d"))
    smooth(p2(a[1,1]-6,a[1,2]+9,a[2,1]-7,a[2,2],a[3,1]-4,a[3,2]-12),ink("ff8751",.64),1.56)
    oval(a[2,1]-1,a[2,2]+7,8.3,2.43,ink("5a0c19",.77),atan2(a[3,2]-a[1,2],a[3,1]-a[1,1])+1.57)
    oval(a[1,1],a[1,2],13,5.5,ink("7e101c"))
    oval(a[1,1]-4,a[1,2],4,3.6,ink("ffdb73"))
  }
}
# Fitted, paneled bodice on elliptic rings, rotating independently at
# the shoulders and waist.
bodice <- function(g){
  y0 <- g$waist
  a <- seq(-pi,pi,length.out=103)
  q <- ramp(31);n <- length(a);m <- length(q)
  A <- matrix(a,n,m)
  ring <- function(x)matrix(rep(x,each=n),n,m)
  angle <- ring(mix(g$shoulder,g$theta,q))
  r <- ring(cr(c(72,76,73,69,59,51,47,49,53),q))
  depth <- ring(cr(c(42,54,59,52,48,43,40,41,45),q))
  offset <- ring(g$x+g$bend*(1-q))
  Y <- y0-121+ring(q)*125+6*cos(A)^2*ring((1-q)^3)
  X <- r*sin(A)*cos(angle)+depth*cos(A)*sin(angle)+offset
  Z <- -r*sin(A)*sin(angle)+depth*cos(A)*cos(angle)
  P <- patches(X,Y,Z)
  phi <- rep(a[-n],m-1)
  v <- rep(q[-m],each=n-1)
  P$col <- silk(P,.81+.17*sin(12*phi)^2)
  idx <- v<.034|v>.912|abs(sin(6*phi))<.05
  P$col[idx] <- gold(P)[idx]
  renderPatches(P)
  # Braided gold sash.
  b <- seq(-pi*.5,pi*.5,length.out=52)
  base <- s2(52*sin(b)+g$x,y0-3+2*cos(13*b),43*cos(b))
  poly(base,ink("5f0c1a"),12)
  poly(base,ink("f6b84e"),7.2)
  poly(base,ink("a84923"),3.3)
  oval(base[,1],base[,2],1.13,1.82,ink("ffeb7b"))
  # Scalloped off-shoulder collar and small embroidered folds.
  u <- seq(-pi*.5,pi*.5,length.out=155)
  for(j in 1:3){
    half <- sqrt(sq(81*cos(g$shoulder))+sq(53*sin(g$shoulder)))
    xa <- g$x+g$bend+(half-j*2)*sin(u)
    ya <- y0-125+9*j+3*cos(u)+4*sin(16*(u-g$shoulder)+j)
    p <- s2(xa,ya,(59+j)*cos(u))
    poly(p,ink(c("ac0a1e","e5292a","991020")[j]),9.8)
    poly(move(p,0,4),ink("ffc85c"),1.86)
  }
}
# Design the arm phrases in the local frame. The elbows lead, with a smaller
# forearm delay and a final rotation of the hands after the turns.
arms <- function(g,s) {
  t <- g$t
  tm <- c(0,.48,1.11,1.56,2.19,2.72,3.17,3.72,4.18,4.54,5.06,5.56,6)
  key <- function(a) spline(tm,a,xout=t,method="natural")$y*pi/180
  if(s<0){
    A <- key(c(38,76,138,154,135,83,71,139,154,141,91,77,77))
    B <- key(c(13,98,171,207,184,95,113,189,211,206,129,112,111))
    H <- key(c(27,58,205,237,207,119,146,214,228,232,117,145,141))
  } else {
    A <- key(c(47,68,109,140,154,152,114,82,98,123,98,81,81))
    B <- key(c(-22,28,127,190,212,198,145,119,113,164,135,106,103))
    H <- key(c(-21,22,84,221,235,218,173,168,112,126,101,137,141))
  }
  near <- -s*sin(g$shoulder)
  z1 <- 10+62*near+11*sin(2.7*t+s)
  z2 <- 12+22*near+9*cos(3.45*t+s)
  length1 <- sqrt(121^2-z1^2)
  length2 <- sqrt(113^2-z2^2)
  shoulder <- c(s*68,g$waist-132-3*s,0)
  elbow <- shoulder+c(s*length1*sin(A),length1*cos(A),z1)
  wrist <- elbow+c(s*length2*sin(B),length2*cos(B),z2)
  hand <- wrist+c(s*56*sin(H),56*cos(H),8+12*near)
  p <- rbind(shoulder,elbow,wrist,hand)
  p <- world(p[,1],p[,2],p[,3],g$shoulder,g$x+g$bend)
  list(joints=project(p),z=mean(p[,3]),s=s,open=.13+.48*sm(.2,1.43,t)*sm(5.19,4.6,t)+.87*sm(5.04,5.75,t))
}
# Tapered fingers with individual lengths and curling tips.
hand <- function(wrist,tip,openness,s) {
  v <- tip-wrist;mag <- sqrt(sum(v^2))
  v <- v/max(mag,.1);normal <- c(v[2],-v[1])*s
  mag <- max(36,mag)
  P <- function(d,w) wrist+v*d*(mag/56)+normal*w
  tube(rbind(P(-3,0),P(8,-1),P(18,-1),P(28,0)),c(7,9,11,8),
       c("e49463","ffbf84","bb6143","7b3230"))
  for(j in 1:4){
    d <- j-2.5
    base <- 4.45*d
    span <- base+6.11*d*openness
    extent <- c(46,53,51,45)[j]
    p <- rbind(P(21,base),P(34,mix(base,span,.47)),P(extent-5,span),P(extent,span-2.4*(1-openness)))
    smooth(p,ink("974534"),5.35)
    smooth(p,ink("ffb37b"),3.67)
    oval(p[4,1],p[4,2],1.89,1.84,ink("9d1f26"))
  }
  p <- rbind(P(10,-7),P(19,-14),P(29,-17-6*openness))
  smooth(p,ink("a0442d"),6.1)
  smooth(p,ink("ffb57b"),4.2)
}
# The highlight follows the local cross section, including at the elbow.
skinTube <- function(p,r,shade) {
  n <- 39
  q <- curve2(p,n)
  rad <- cr(r,ramp(n))
  d <- q[c(2:n,n),]-q[c(1,1:(n-1)),]
  normal <- cbind(d[,2],-d[,1])/sqrt(rowSums(d*d)+.001)
  u <- seq(-1,1,length.out=26)
  X <- q[,1]+outer(normal[,1]*rad,u)
  Y <- q[,2]+outer(normal[,2]*rad,u)
  v <- u[-length(u)]+.04
  light <- sat(.1+.89*outer(rep(1,n-1),sqrt(sat(1-v*v)))-
                      outer(.43*normal[-n,1]+.51*normal[-n,2],v))*(.73+.27*shade)
  col <- rgb8(120+141*light,51+141*light,47+87*light)
  tube(p,r,c("993f2f","ac5135","6d2725"),"853123")
  corners <- function(g)rbind(as.vector(g[-n,-26]),as.vector(g[-1,-26]),as.vector(g[-1,-1]),as.vector(g[-n,-1]))
  aa(1);paths(corners(X),corners(Y),col,0,4);aa()
  paths(X[,1],Y[,1],ink("8c422a",.67),.92)
  paths(X[,26],Y[,26],ink("8c422a",.67),.92)
}
armPaint <- function(g,a) {
  pts <- a$joints
  S <- pts[1,];E <- pts[2,];W <- pts[3,];H <- pts[4,]
  shade <- sm(-88,38,a$z)
  # One swept outline through a softened elbow.
  lr <- rbind(S,mix(S,E,.33),mix(S,E,.8),E,mix(E,W,.26),mix(E,W,.54),mix(E,W,.83),W)
  skinTube(lr,c(17,18.7,13.2,12.67,12.9,10.4,8.62,7.3),shade)
  # Ruched sleeves are attached to the shoulder.
  D <- E-S
  angle <- atan2(D[2],D[1])
  sleeve <- mix(S,E,.064)
  saveG();pose(sleeve[1],sleeve[2],angle)
  u <- seq(-pi,pi,length.out=76)
  r <- 22+2.57*sin(7*u)+.98*cos(13*u)
  p <- cbind(r*cos(u),r*sin(u))
  poly(p,radial(-7,-9,31,ink(c("ee4430","b40d20","73061e"))))
  q <- u[abs(u)<1.6]
  for(i in 1:3) {
    x <- (19-i*2)*cos(q)+2.3*sin(q*7)
    y <- (22-i)*sin(q)
    paths(x,y,ink(c("f2a72f","7c101e","d42620")[i]),c(2.4,3.73,2.36)[i])
  }
  restore()
  hand(W,H,a$open,a$s)
  angle <- atan2(W[2]-E[2],W[1]-E[1])
  saveG();pose(W[1],W[2],angle)
  for(i in c(-12,-6,-3)){
    oval(i,0,2.8,10.8,linear(i,-12,i,12,ink(c("8e3915","fffb94","f7b337","ae4719"))))
  }
  restore()
}
neck <- function(g){
  y <- g$waist; x <- 960+g$x+g$bend; A <- g$shoulder
  h <- sqrt(sq(73*cos(A))+sq(48*sin(A)))
  neckP <- p2(x-16,y-197,x+16,y-197,x+19,y-164,x+.54*h,y-151,
              x+h,y-143,x+h,y-104,x-h,y-104,x-h,y-143,x-.56*h,y-151,x-19,y-162)
  smooth(neckP,linear(x-h,0,x+h,0,ink(c("af4e37","f7a565","ffd798","d97947","893333"))))
  oval(x,y-175,17,17,ink("9a412e",.46))
  if(cos(g$shoulder) > -.15){
    a <- sm(-.15,.6,cos(A))
    chain <- curve2(p2(x-29,y-152,x-19,y-140,x+7*sin(A),y-130,x+22,y-139,x+31,y-150),27)
    poly(chain,ink("7f2f1b",a),3.7)
    oval(chain[,1],chain[,2],1.69,2.08,ink("ffdf70",a))
    b <- chain[14,]
    oval(b[1],b[2]+3,5.1,7.4,ink("ffed8d",a))
    oval(b[1],b[2]+3,3.1,4.4,ink("177975",a))
  }
}
# A rosette made from cupped, alternating petals.
rosette <- function(x,y,r,alpha=1) {
  for(j in 3:1){
    a <- (1:7)*tau/7+j*1.9
    oval(x+j*r*.218*cos(a),y+j*r*.218*sin(a),r*.43,r*.286,
         pal("760c24","ff4836",sat(.61-.33*sin(a)-.21*cos(a)),alpha),a+.57)
    oval(x+j*r*.236*cos(a),y+j*r*.236*sin(a),r*.42,r*.265,ink("f67739",alpha*.7),a+.57,.82)
  }
  oval(x,y,r*.135,r*.124,ink("ffcc5c",alpha))
}
# Draw a face on an ellipsoidal head. Project facial landmarks onto the
# rotating surface and occlude them on the far side. A separate bun and
# hair ornament make the back and profile easy to read.
head <- function(g) {
  A <- g$face;t <- g$t
  saveG();pose(960+g$x+g$bend,g$waist-216,-.061*cos(t*2.2)+.061*sin(A))
  skinAt <- function(phi,y,r=1,extra=0) {
    X <- 36.5*sin(phi)*r; Z <- 39*cos(phi)*r+extra
    cbind(X*cos(A)+Z*sin(A),y+.061*(-X*sin(A)+Z*cos(A)))
  }
  # Swept-back hair and braided chignon.
  bun <- skinAt(0,-14,0,-42)[1,]
  makeBun <- function(){
    oval(bun[1],bun[2],24,27,radial(bun[1]-7,bun[2]-16,33,ink(c("66342a","2d1520","100e1b"))))
    for(j in 1:5)oval(bun[1],bun[2],8+j*2.7,8+j*3.37,ink("ab6a43",.43),.41*j,1.24)
    oval(bun[1],bun[2],23,23,ink("e3a13d"),w=1.48)
  }
  makeBun()
  oval(0,-6,42,52,radial(-19,-36,61,ink(c("5a2b24","23131b","120e1b"))))
  for(j in 1:10){
    a <- A+tau*j/10
    if(cos(a)>0){
      smooth(p2(34*sin(a),-12,29*sin(a-.29),-31,12*sin(a-.5),-51),ink("b47847",.39*cos(a)),1.07)
    }
  }
  # Skin silhouette sliced by the hairline.
  face <- atan2(sin(A),cos(A))
  left <- max(-1.41,-pi/2-face)
  right <- min(1.41,pi/2-face)
  if(right>left){
    phi <- seq(left,right,length.out=27)
    y <- seq(-32,48,length.out=37)
    R <- cr(c(.64,.88,.988,1.025,.998,.923,.792,.55,.21),ramp(length(y)))
    faceP <- rbind(skinAt(phi,-33+5*abs(sin(phi))^2,.655),skinAt(right,y,R),
                   skinAt(rev(phi),48,.205),skinAt(left,rev(y),rev(R)))
    poly(faceP,linear(-37,-10,35,13,ink(c("a54530","ec9058","ffca88","e27b4a","8d392f"))))
    # Subtle cheeks, a short nose and eyebrows.
    for(s in c(-1,1)){
      visible <- sm(-.085,.42,cos(A+s*.51))
      if(visible>0){
        cheek <- skinAt(.55*s,13,.86)[1,]
        glow(cheek[1],cheek[2],11,8,ink("dc482e",.45*visible))
        b <- skinAt(s*c(.18,.33,.53,.76),c(-7,-10,-11,-7),.989)
        smooth(b,ink("34141c",visible),2.86)
        blink <- 1-.94*max(exp(-sq((t-.38)/.058)),exp(-sq((t-4.62)/.072)))
        eye <- skinAt(s*c(.19,.33,.54,.76,.55,.34),c(.5,-3*blink,-3.3*blink,.05,3*blink,3.1*blink),1)
        smooth(eye,ink("fff1cf",visible),0,TRUE)
        pupil <- skinAt(.455*s,0,1.007)[1,]
        oval(pupil[1],pupil[2],3.15,3.41*blink,ink("381720",visible))
        oval(pupil[1]-.78,pupil[2]-.91,.89,.89,ink("ffffd1",visible))
        smooth(eye[1:4,],ink("1f111b",visible),2.13)
      }
      if(cos(A+s*1.51) > -.01){
        ear <- skinAt(s*1.49,7,1.01,-.5)[1,]
        oval(ear[1],ear[2],5.4,8.3,ink("dd8751"))
      }
    }
    visibility <- sm(-.25,.38,cos(A))
    if(visibility>.01) {
      points <- skinAt(c(-.05,0,-.033,.094),c(.7,12,16,16),c(1,.982,.93,.93),c(0,5,6,0))
      poly(points,ink("b55b39",visibility),1.77)
      points <- skinAt(c(-.354,-.12,0,.115,.356,.126,-.16),c(25,23.9,24.6,23.7,25,30.4,30.2),.848,.92)
      smooth(points,ink("a11e2a",visibility),0,TRUE)
      lip <- skinAt(0,28,.87)[1,]
      oval(lip[1],lip[2],3.6,.96,ink("ff8861",visibility))
    }
  }
  if(cos(A)<0)makeBun()
  # Gold hoops swing out a moment after the head.
  for(s in c(-1,1)){
    v <- sm(-.36,.23,cos(A+1.46*s))
    e <- skinAt(1.51*s,11,1.018)[1,]
    q <- e+c(3.5*sin(5*t+s)+g$speed*6,15)
    oval(q[1],q[2],6.8,11,ink("733016",v),-.18,3.15)
    oval(q[1]-1,q[2]-1,6.5,10.7,ink("ffd569",v),-.18,2.25)
    oval(e[1],e[2],3.71,4.46,ink("ffdf7a",v))
  }
  az <- -1.87
  rose <- skinAt(az,-32,1.04)[1,]
  rosette(rose[1],rose[2],17,sm(-.68,-.11,cos(az+A)))
  restore()
}
dancer <- function(g){
  P <- skirt(g)
  hands <- list(arms(g,-1),arms(g,1))
  renderPatches(P,P$z<0)
  legs(g)
  for(a in hands)if(a$z < 0)armPaint(g,a)
  neck(g);bodice(g)
  renderPatches(P,P$z>=0)
  head(g)
  for(a in hands)if(a$z>=0)armPaint(g,a)
}
# Rose petals on individual vortex trajectories. Each petal comes to rest
# where it falls and spins on its own axis as it rises and drifts down.
petalData <- local({
  n <- 156
  launch <- runif(n,.97,3.51)
  duration <- pmin(runif(n,1.84,3.43),runif(n,5.59,5.99)-launch)
  data.frame(launch,duration,theta=runif(n,0,tau),base=runif(n,81,423),
             radius=runif(n,113,365),h=runif(n,132,749),
             size=runif(n,5,17),coupling=runif(n,.36,.97),roll=runif(n,3.9,9.1),
             shade=runif(n,.14,.97))
})
petalsAt <- function(t) with(petalData,{
  u <- sat((t-launch)/duration)
  v <- u*duration
  carried <- vapply(launch+v,turn,0)-vapply(launch,turn,0)
  a <- theta+coupling*carried*sm(0,.27,u)+.48*v+.25*sin(8*v+theta)*sin(u*pi)
  a[u==0] <- theta[u==0]
  r <- base+radius*sm(0,.73,u)+23*sin(11*v+theta)*sin(pi*u)
  level <- 4*u*(1-u)*h
  yy <- 874-level+21*sin(8.2*v+theta)*sin(2*pi*u)
  x <- r*sin(a);z <- r*cos(a)
  points <- project(cbind(x,yy,z))
  data.frame(x=points[,1],y=points[,2],z=z,
             size=size*(1+z*.00024),angle=theta+v*roll,
             tilt=.26+.74*abs(cos(roll*v+theta))*sin(u*pi),shade=shade,
             lift=sin(pi*u),height=level)
})
petals <- function(P,front){
  whichP <- which((P$z>=0)==front)
  whichP <- whichP[order(P$z[whichP])]
  lobe <- curve2(p2(-.91,-.06,-.49,-.58,.37,-.74,.93,-.45,.89,-.038,
                  1,.287,.51,.604,-.26,.47),32,TRUE)
  for(j in whichP){
    p <- P[j,]
    place <- p$angle*p$lift+.093*sin(p$angle)
    saveG();pose(p$x,p$y,place,p$size,p$size*p$tilt)
    base <- pal("800c29","de1c38",p$shade)
    poly(lobe,linear(-.4,-.53,.11,.61,c(ink("ff7865"),base,ink("7f0c22"))))
    smooth(p2(-.89,-.07,-.05,.09,.86,-.11),ink("ff8f76",.69),.075)
    restore()
  }
}
# Foot-driven ring waves perturb both the court and the dancer's reflections.
beats <- c(-.9,.02,1.23,1.77,2.6,3.15,3.91,4.46,5.33)
water <- function(t,g) {
  X <- seq(0,1920,6);Y <- seq(628,1080,by=2)
  x <- rep(X,length(Y));y <- rep(Y,each=length(X))
  depth <- sat((y-628)/451)
  radius <- sqrt((x-960)^2+((y-877)*4.67)^2)
  ring <- 0
  for(i in beats){
    age <- t-i
    if(age>0){
      d <- radius-311*age
      ring <- ring+8.66*sin(d*.189)*exp(-sq(d/32)-.94*age)
    }
  }
  a <- sin(.027*x+.39*y-3.64*t+1.24*sin(.014*x+.23*y-1.64*t))
  b <- sin(.118*x+.631*y+3.92*t)+.55*sin(.083*x-1.119*y+5.54*t)
  dx <- (a*2.9+b*2.1)*depth+ring*.5
  dy <- (4.32*a+2.96*b)*depth+ring*2.97
  canvas(2,TRUE)
  mesh(1,2,X,Y,x+dx,628-(y-628)*1.22+dy,.47-.13*depth+.031*a)
  canvas(0);layer(2)
  # Large soft cast shadow and direct contact darkening.
  glow(1047,890,369+130*g$flare,74,ink("33192a",.57),.104)
  glow(960,877,86,15,ink("221724",.86))
  canvas(4,TRUE)
  mesh(3,4,X,Y,x+dx*.9,877-(y-877)*1.77+dy*.63,sm(875,880,y)*(.80-.14*depth+.058*b))
  canvas(0);layer(4)
  for(i in beats) {
    age <- t-i
    if(age>0 && age<3){
      R <- age*311
      a <- sm(0,.11,age)*exp(-age*1.12)
      oval(960,877,R,R*.214,ink("185655",a*.93),w=3.4)
      oval(960,876,R+5,R*.214+2.15,ink("fff6cf",a*.94),w=2.73)
      # Sparkling parts of the rim.
      phi <- ramp(106)*tau
      k <- sin(phi*8+t*7)>-.7
      x1 <- 960+R*cos(phi[k]);y1 <- 877+(R*.214)*sin(phi[k])
      line(x1,y1,x1+3.6,y1,ink("ffffec",a*.97),1.83)
    }
  }
  # Small highlights on the shallow incoming sheet.
  n <- 1678
  xx <- runif(n,-18,1930)
  yy <- runif(n,633,1080)
  u <- yy+3*sin(t*1.62+.025*xx)
  pulse <- sat(.38+.42*sin(.16*xx+.41*yy+3.14*t))
  line(xx,u,xx+runif(n,3,43),u+fuzz(n,.5),ink("fffee2",runif(n,.06,.72)*pulse),runif(n,.53,1.72))
}
paint <- function(t){
  g <- bodyAt(t)
  P <- petalsAt(t)
  canvas(1,TRUE)
  court(t)
  canvas(0)
  layer(1);paving(t)
  canvas(3,TRUE)
  dancer(g)
  canvas(0)
  set.seed(11254);water(t,g)
  petals(P,FALSE);layer(3);petals(P,TRUE)
  # Warm sun on the upper left of the court.
  glow(480,41,655,539,ink("fff1b7",.27))
  rect(0,0,1920,1080,radial(943,435,1177,ink("201831",c(0,.03,.46)),c(0,.52,1)))
}
