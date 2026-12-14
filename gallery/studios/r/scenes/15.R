# A peacock raises its train. Each plume is a moving frame for the shaft,
# two arrays of curved barbs, and a stack of iridescent crescent markings.
source("field.R")
source("patches.R")
loop <- FALSE
set.seed(993)
lamps <- list(lamp(c(-.64,.78,.59),"#fff8ce",1.34,23,.92),
              lamp(c(.84,.44,-.55),"#57eeff",1.6,33,1.51),
              lamp(c(-.59,.18,-.88),"#f4ae45",1.44,11,1.18))
plume <- material(lamps,.24,.93,.62,.65,1,.027,"#95efae")
royal <- material(lamps,c(.115,.22,.36),.91,.63,.91,1,.071,"#98e1ff")
sheen <- material(lamps,.154,.7,.67,1,1,.062,"#a8fcff")
black <- material(lamps,.11,.33,.51,.39)
# Slightly staggered ranks prevent an evenly tiled array.
rows <- c(39,34,28,24,19,15)
rank <- rep(seq_along(rows),rows)
address <- sequence(rows)
n <- length(address)
span <- c(1.637,1.588,1.644,1.541,1.523,1.473)
rad <- c(2.93,2.58,2.17,1.813,1.481,1.193)
angle <- (2*(address-1)/(rows[rank]-1)-1)*span[rank]+runif(n,-.011,.011)
len <- rad[rank]*runif(n,.984,1.024)
scale <- pmin(1,len/2.07)*runif(n,.91,1.06)
phase <- runif(n,0,tau)
# Continuous barbs taper to their tips and curve along the shaft.
fibres <- local({
    m <- 68L; k <- 6L
    p <- rep(seq_len(n),each=m*2)
    side <- rep(c(-1,1),n*m); j <- rep(seq_len(m),each=2,length.out=length(p))
    s <- .193+.794*(j+runif(length(j),-.41,.41))/m
    width <- (.077+.034*sin(phase[p]+5*s)+.111*bell(s,.87,.151))*
             runif(length(j),.73,1.13)*smooth(s,.14,.46)
    length <- (.16+.196*(1-s)+.097*bell(s,.76,.18))*sqrt(1-s)*runif(length(j),.76,1.38)
    irid <- runif(length(j))
    u <- rep(seq(0,1,length.out=k),length(p)); idx <- rep(seq_along(p),each=k)
    f <- p[idx]; sign <- side[idx]
    d <- s[idx]*len[f]+u*length[idx]*scale[f]
    b <- sign*scale[f]*width[idx]*(sin(1.39*u)+.14*sin(4*u))
    bend <- .013*sign*sin(6*u+phase[f])*u
    col <- ramp(c("#002827","#005035","#26702d","#686211","#216929","#056c4c"),
                .29+.225*sin(phase[f]+d*3.21)+.23*irid[idx]+.132*u)
    radius <- (.0041+.0029*irid[idx])*(1-.881*u^2)*(.78+.37*scale[f])
    list(f=f,side=b,len=d,bend=bend,u=u,col=col,radius=radius,k=k)
})
iris <- local({
    rings <- c(1,.939,.897,.872,.813,.786,.749,.711,.648,.631,.585,.519,.477,.422,.369,.314,.223,.138,0)
    gradient <- c("#076536","#22742d","#54952c","#7f4507","#ab7131","#eeb457",
               "#813d19","#c4751d","#935326","#279e91","#01b6a9","#07959c",
               "#0077aa","#1156af","#1546ae","#0e236f","#07103c","#030c2f","#050a28")
    m <- 35L
    g <- topology(m,length(rings),n)
    j <- round(g$v*(length(rings)-1))+1L
    a <- g$u*tau
    r <- rings[j]; f <- g$obj
    x <- sin(a)*r*.109*(1+.126*cos(a))
    y <- cos(a)*r*.146-.022*(1-r)+.032*bell(a,pi,.41)*bell(r,.28,.179)
    col <- t(col2rgb(gradient[j])/255)^2.2
    col <- col*(.89+.31*cos(2*a+phase[f])+.15*sin(9*a+.57*r)+.071*sin(15*a+phase[f]))
    list(g=g,f=f,len=len[f]+(-.162+y)*scale[f],x=x*scale[f],
         z=(.038+.017*(1-r)+.007*cos(a))*scale[f],col=col)
})
train <- function(t){
    wave <- smooth(t,0,.791)
    pull <- smooth(t,.024+.057*abs(angle),.656+.026*rank)
    ripple <- smooth(t,.49,.74)
    pitch <- .472+.99*smooth(t,.0,.59)+.029*cos(angle*3+6*t)
    twitch <- sin(83*t-angle*6.3+phase*.46)*ripple
    a <- angle*(.119+.881*pull)+.009*twitch
    D <- V(sin(a),cos(a)*sin(pitch),-cos(a)*cos(pitch))
    B <- V(cos(a),-sin(a)*sin(pitch),sin(a)*cos(pitch))
    N <- V(0,cos(pitch),sin(pitch))
    O <- V(.061*sin(a),.443+rank*.004,-.593+.073*rank)
    depth <- .043*sin(angle*6+7*t)+.019*cos(phase)+.027*twitch
    sweep <- .046*sin(2.71*angle+6.1*t)-.069*sin(angle)*(1-wave)
    P <- function(f,d,b,v){
        u <- d/len[f]
        O[f,]+D[f,]*d+B[f,]*(b+sweep[f]*u^2)+
            N[f,]*(v+.14*u*(1-u)+depth[f]*u^2-.11*b^2)
    }
    flash <- bell(angle,8.44*(t-.797),.281)*ripple
    bright <- .67+.16*cos(phase+2*angle+.11*twitch)+1.15*flash
    b <- fibres
    p <- P(b$f,b$len,b$side,b$bend)
    lines3(p,b$radius,b$col*bright[b$f],b$k)
    s <- rep(seq(0,1,length.out=44),n)
    j <- rep(seq_len(n),each=44)
    shaft <- P(j,s*len[j],0,.002)
    lines3(shaft,.0087*(1-.71*s),mix(C("#6a4921"),C("#e6d47d"),s)*bright[j],44,plume)
    i <- iris
    p <- P(i$f,i$len,i$x,i$z)
    tone <- i$col*(.86+.64*bright[i$f])
    patches(i$g,p,tone,plume)
    # The rachis narrows to a hairline within the eye.
    j <- rep(seq_len(n),each=15)
    u <- rep(seq(0,1,length.out=15),n)
    shaft <- P(j,len[j]+(-.303+.163*u)*scale[j],0,(.046+.009*u)*scale[j])
    lines3(shaft,.0023*(1-.85*u),mix(C("#947432"),C("#152235"),u),15,plume)
}
# Rounded volumes use a longitude grid, with optional local posing.
oval <- function(centre,r,col,mat,pose=identity,nu=43,nv=26){
    a <- rep(circle(nu),nv)
    v <- rep(seq(-pi/2,pi/2,length.out=nv),each=nu)
    local <- V(cos(a)*cos(v),sin(v),sin(a)*cos(v))
    ct <- if(is.function(col)) col(local,a,v) else col
    grid3(pose(add(mul(local,r),centre)),nu,ct,mat)
}
head <- function(t,tip,yaw){
    bow <- -.097+.083*cos(t*9.3)+.036*cos(24*t)*smooth(t,.63,.84)
    pose <- function(p) add(RY(RX(p,bow),yaw),tip)
    cheeks <- function(p,a,v){
        base <- mix(C("#00296e"),C("#0685bf"),.41+.45*sin(3*a+3*v))
        patch <- p[,3]
        y <- p[,2]
        upper <- .52-.22*patch-.16*patch^2
        lower <- -.27+.23*patch+.11*patch^2
        white <- smooth(pmax(bell(y,upper,.136),bell(y,lower,.211)),.21,.69)*
                smooth(patch,-.78,-.36)*smooth(patch,.91,.64)
        base*(1-white)+dye(C("#f4f8c9"),white)
    }
    oval(c(0,0,.006),c(.116,.125,.151),cheeks,royal,pose,91,53)
    lid <- 1-.966*(bell(t,.218,.013)+bell(t,.824,.017))
    for(s in c(-1,1)){
        oval(c(.102*s,.014,.047),c(.014,.032*lid,.041),C("#091321"),black,pose)
        oval(c(.112*s,.013,.052),c(.009,.024*lid,.026),C("#835d21"),royal,pose)
        oval(c(.116*s,.013,.052),c(.007,.017*lid,.019),C("#04050e"),black,pose)
        dots(pose(V(.121*s,.013+.008*lid,.063)),.0047*lid,C("#eafdff")*1.6)
    }
    a <- rep(circle(38),28)
    u <- rep(seq(0,1,length.out=28),each=38)
    x <- .077*(1-u)^.67*cos(a)
    y <- -.027-.046*u^2+(.033*sin(a)+.021*pmax(0,sin(a)))*(1-u)^.68
    z <- .083+.172*u
    bill <- mix(C("#f2be72"),C("#625246"),u)*(.76+.27*sin(a))
    grid3(pose(V(x,y,z)),38,bill,plume)
    for(s in c(-1,1)){
        u <- seq(.14,.962,length.out=28)
        p <- V(.077*s*(1-u)^.67,-.027-.046*u^2,.083+.172*u)
        lines3(pose(p),.0026,C("#423430"))
    }
    # The crown quills swing with a delay relative to the neck.
    count <- 19
    q <- seq(-1,1,length.out=count)
    root <- V(.009*sin(21*q),.094,-.039+.031*q)
    fan <- V(.043*q+.014*sin(17*q),.273-.054*q^2+.009*sin(21*q),-.09+.158*q)
    fan[,1] <- fan[,1]+.023*cos(9.3*t-.91)+.013*sin(29*t+q)
    segments3(pose(root),pose(fan),.0018,C("#61593f"),plume)
    end <- fan+(fan-root)*(.15+.04*sin(q*41))
    segments3(pose(fan),pose(end),pair(rep(.003,count),rep(.011,count)),
              mix(C("#013f83"),C("#08a8c9"),.57+.23*q),royal)
    for(k in seq(-1,1,length.out=8)){
        fringe <- end+V(.006*k,.013*sqrt(1-k^2)+q*.004,.016*k)
        segments3(pose(fan),pose(fringe),.0012,C("#3fa2ac"),royal)
    }
}
wingGrid <- topology(7,7,15*14)
neckGrid <- topology(5,5,33*31)
widthAt <- splinefun(c(0,.053,.132,.256,.356,.489,.683,.857,.959,1),
                     c(.061,.194,.263,.306,.264,.174,.117,.095,.093,.058),method="natural")
bird <- function(t){
    # Feet and the ankle joints remain planted while the bird shifts its weight.
    for(s in c(-1,1)){
        ankle <- V(.102*s,.054,.241)
        knee <- V(.113*s,.283,.112)
        leg <- C("#70634b")
        segments3(ankle,knee,.023,leg,plume)
        segments3(knee,V(.118*s,.455,.29),.029,leg,plume)
        f <- seq(0,1,length.out=15)
        joint <- V(.102*s+.011*f*s,.054+.229*f,.241-.129*f)
        dots(joint,.0233,C("#665739"),plume)
        for(k in c(-1,0,1)){
            q <- rep(seq(0,1,length.out=13),1)
            toe <- V(.102*s+k*.086*q,.059-.034*smooth(q,0,.57),.234+q*(.194-.066*abs(k)))
            lines3(toe,.016-.01*q,leg,mat=plume)
        }
    }
    yaw <- 1.073*cos(5.32*t+.21)+.141*sin(12.5*t)
    tip <- c(.112*sin(6.3*t+.5)+.096*sin(yaw),1.37+.038*cos(9*t),.552+.064*cos(6.27*t))
    oval(c(0,.556,.077),c(.332,.325,.519),C("#031e49"),royal)
    for(s in c(-1,1)){
        pose <- function(p)RX(p,.091+.038*sin(t*8))
        oval(c(s*.203,.616,.02),c(.166,.248,.47),C("#142725"),plume,pose,73,45)
        # Overlapping copper and jade coverts lie against the folded wing.
        g <- wingGrid
        i <- g$obj-1
        a <- -1.6+(i%%15+.44+.5*((i%/%15)%%2))*.218+(g$u-.5)*.308*sqrt(1-g$v^3)-.23*g$v
        v <- 1.374-(i%/%15)*.174-g$v*.274+.064*sin(a*3)
        r <- .009*sin(g$v*pi)+.012*(1-(g$u-.5)^2*4)
        p <- V(s*(.203+(.171+r)*cos(a)*cos(v)),.616+(.253+r)*sin(v),.02+(.475+r)*sin(a)*cos(v))
        col <- ramp(c("#452512","#763d1d","#231617","#a77126","#0f3f35","#056d61","#1c7257"),
                    (v+1.22)*.45)
        paint <- .77+.25*cos(g$u*2*pi)*cos(21*v)+.22*sin(v*26+2*a)
        patches(g,pose(p),col*paint*(.48+.83*g$v),plume)
    }
    neck <- function(a,u,puff=0){
        r <- widthAt(u)+puff
        x <- r*cos(a)+tip[1]*smooth(u,.243,.954)-.05*sin(6*u)
        y <- .245+u*(tip[2]-.245)
        z <- .12+.194*smooth(u,.02,.23)+.268*smooth(u,.22,.714)+
             (tip[3]-.582)*smooth(u,.666,.993)+r*sin(a)
        V(x,y,z)
    }
    paint <- function(a,u){
        ramp(c("#02173e","#072969","#043da2","#0364b6","#007fa6"),
             .36+.176*cos(1.83*a-3.3*u)+.24*bell(u,.697,.36)-.21*bell(u,0,.253))
    }
    nr <- 83
    a <- rep(circle(nr),91)
    u <- rep(seq(0,1,length.out=91),each=nr)
    grid3(neck(a,u),nr,paint(a,u),royal)
    # Individual scale-like feathers provide dark tips and bright shoulders.
    g <- neckGrid
    i <- g$obj-1
    j <- i%%33
    row <- i%/%33
    a <- (j+.5*(row%%2)+(g$u-.5)*1.38*sqrt(1-g$v^3))*tau/33
    u <- .927-.0244*row-.041*g$v
    d <- .0022+.004*sqrt(1-(2*g$u-1)^2)*sin(pi*g$v)
    glow <- .68+.17*cos(i*8.91)+.34*sin(g$v*3.54)+.11*sin(g$u*3.14)
    patches(g,neck(a,u,d),paint(a,u)*glow,royal)
    head(t,tip,yaw)
}
# Low light filters through layers of trees behind the display.
canopy <- local({
    n <- 384L
    x <- rep(seq(-W/H*.5,W/H*.5,length.out=n),n)
    y <- rep(seq(.5,-.5,length.out=n),each=n)
    u <- 1.34*x+.22*y
    trunks <- .52+.48*noise2(14*u+5,1.13*y)
    bough <- noise2(8*x,6*y)+.53*noise2(19*x,21*y)+.31*noise2(41*x,32*y)+.16*noise2(118*x,106*y)
    sky <- smooth(.94*bough+.59*trunks+.43*y,-.43,1.26)
    sun <- exp(-((x+.58)/.39)^2-((y-.34)/.366)^2)
    beam <- (x+.74)/(.95-y)
    c <- mix(C("#021318"),C("#0c5036"),.68*sky)*(.16+.84*trunks)
    c <- c+dye(C("#6fb847"),.18*sky^2*trunks*sun)+dye(C("#efc653"),sun*.115)
    fade <- smooth(y,-.108,.114)
    c <- c*fade+dye(C("#0a261b"),1-fade)
    function(t){
        light <- .013+.041*noise1(17*beam+1.34*t)+.019*noise1(41*beam+1.76*t)
        as.double(t(c+dye(C("#ffd481"),pmax(0,light)*(.31+sun)*fade*sat(y+.66))))
    }
})
forest <- function(t,cam){
    set.seed(809)
    n <- 1853
    u <- runif(n,-1.1,1.1)+.023*cos(3*t)
    v <- runif(n,-.31,.7)
    sun <- bell(u,-.58,.32)*bell(v,.34,.39)
    s <- runif(n,.0016,.032)^1.02
    d <- runif(n,12.4,21)
    gold <- runif(n)
    col <- mix(C("#8fe64f"),C("#fccc5b"),gold)
    lit <- (.17+3.16*sun)*(.18+.82*runif(n))*smooth(noise2(u*9,v*11),-.56,.72)
    lit <- lit*(.76+.24*sin(t*8+v*22))*smooth(v,-.089,.106)
    p <- place(cam,u,v+.004*sin(t*6+13*u),d)
    dots(p,d*s/cam$fl,col*(lit*.128),blend=2)
    dots(p,d*s*2/cam$fl,col*(lit*.12),blend=1)
    n <- 126
    u <- runif(n,-1.04,1.04)+.039*sin(4*t+runif(n)*31)
    v <- runif(n,-.325,.603)+.051*sin(6*t+runif(n)*31)
    d <- runif(n,5.98,9.28)
    p <- place(cam,u,v,d)
    d <- d/cam$fl
    r <- runif(n,.0004,.0021)
    lit <- .24+.86*sat(sin(t*14+23*u))^3
    dots(p,d*r,C("#ffee67")*3.57,blend=2)
    dots(p,d*r*4,dye(C("#eead48"),lit),blend=1)
}
moss <- function(t){
    set.seed(981)
    x <- seq(-9,9,length.out=231); z <- seq(-9,3.4,length.out=147)
    x <- rep(x,length(z)); z <- rep(z,each=231)
    s <- noise2(x*4,z*4)+.55*noise2(x*17,z*16)+.31*noise2(x*29,z*43)
    sh <- (1-.91*bell(x,0,.68)*bell(z,.06,.57))*(.76+.24*cos(5*x+2*z))
    ground <- V(x,s*.041*smooth(abs(x),.251,.782)-.007,z)
    col <- mix(C("#0a1b16"),C("#65682e"),sat(.39+.55*s))*sh
    far <- smooth(z,-7.4,-2.46)
    grid3(ground,231,col*far+dye(C("#0a261b"),1-far))
    n <- 10512
    x <- runif(n,-4,4); z <- runif(n,-3.6,1.66)
    r <- runif(n,.001,.021)
    sh <- 1-.86*bell(x,0,.71)*bell(z,.22,.72)
    tint <- mix(C("#082e23"),C("#68772c"),runif(n)^1.41)*sh
    dots(V(x,-r*.19-.008,z),r,tint,plume)
    # Thin grass grows through the moss and bends in the passing breeze.
    n <- 12872
    x <- runif(n,-4,4); z <- runif(n,-4,1.97)
    h <- runif(n,.037,.179)*smooth(abs(x),.172,.84)
    sway <- h*(.27*sin(2*x+z*3+5*t)+runif(n,-.35,.35))
    base <- V(x,-.026,z)
    mid <- V(x+.37*sway,.66*h-.012,z+.19*h)
    end <- V(x+sway,h-.008,z+.16*h)
    width <- V(runif(n,.0018,.008),0,0)
    bright <- .48+.39*sin(5*x+2*z)
    color <- mix(C("#114734"),C("#a7a928"),bright*runif(n))
    triangles(rbind(base-width,base+width,mid-width*.64,mid+width*.64,end),
              copies(n,c(1,2,3,2,3,4,3,4,5)),
              rbind(color*.17,color*.17,color*.56,color*.56,color))
    # Curled fern fronds frame the lower corners.
    nf <- 135; div <- 24
    x <- sample(c(-1,1),nf,TRUE)*runif(nf,.77,4.8)
    z <- runif(nf,-2.47,1.13)
    a <- runif(nf,0,tau)
    h <- runif(nf,.16,.74)*(1-.43*smooth(z,-.65,.37))
    p <- rep(seq_len(nf),each=div)
    u <- rep(seq(0,1,length.out=div),nf)
    l <- V(cos(a),0,sin(a))
    b <- V(-sin(a),0,cos(a))
    stretch <- .12*u+.94*u^1.66+.1*sin(7*t+x[p]*4)*u^2
    stem <- V(x[p],h[p]*sin(2.38*u)-.02,z[p])+l[p,]*(stretch*h[p])
    lines3(stem,(1-u*.9)*.009,C("#436a2b"),div,plume)
    for(side in c(-1,1)){
        width <- sin(pi*u)^.71*h[p]*.26
        edge <- l[p,]*width*.27
        tip <- stem+(b[p,]*side+l[p,]*.32)*width+V(0,.25*width,0)
        centre <- (stem+tip)*.5+V(0,.14*width,0)
        col <- mix(C("#00513a"),C("#94a52d"),.43+.39*sin(x[p]*9+u*2)+.167*sin(a[p]))*
               (.38+.55*bell(x[p],-1.73,1.56))
        triangles(rbind(stem,centre-edge,centre+edge,tip,centre),
                  copies(length(p),c(1,2,5,1,3,5,2,4,5,3,4,5)),
                  rbind(col*.41,col*.74,col*.61,col*1.4,col),plume)
    }
}
frame <- function(t){
    open <- smooth(t,.0,.782)
    aim <- c(.042*sin(5*t),.976+.614*open,0)
    eye <- c(.978*cos(4.86*t),1.05+.659*open,3.83+2.43*open)
    cam <- camera(eye,aim,angle=35.8,bg=canopy(t))
    forest(t,cam)
    train(t)
    bird(t)
    moss(t)
    finish(eye[3]-.321,.0037,c(6.47,17,.27),C("#0b3a29"),.69,.018,.31,.93,1.08,1.36,1.27)
}
