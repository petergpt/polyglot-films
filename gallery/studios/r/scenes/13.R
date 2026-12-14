# Stepped contour islands rise from a jade sea.
source("field.R")
loop <- FALSE
set.seed(8234)
paper <- c("#ecc996","#6bbc74","#359570","#1b7163","#256d66","#609379","#c6d7b1","#ffe9ce","#fff8eb")
light <- list(lamp(c(-.74,.85,.77),"#fff2c0",1.35,37,1.41),lamp(c(.68,.33,-1),"#66e5fa",.95,23,.52))
satin <- material(light,base=.31,metal=.8,spec=.58)
# Nested polar curves. A pair of horizontal vertices and a pair of
# vertical vertices give each contour a crisp shadow at its upper lip.
island <- function(x,z,w,d,height,stacks,seed,rate=1,nu=169){
    k <- seq_len(stacks)
    layers <- as.vector(rbind(k-1,k-1,k-1,k))/stacks
    row <- as.vector(rbind(k-1,k,k,k))/stacks
    a <- rep(circle(nu),length(row)); u <- rep(layers,each=nu)
    v <- rep(row,each=nu)
    off <- 8.29*seed
    ridge <- .137*sin(3*a+off)+.103*cos(5*a+.8*off-u)+.05*cos(9*a+off)+
        .032*sin(17*a+.28*off)+.016*cos(33*a+.114*off)
    radial <- (1+ridge*(1-.47*u))*(1-u)^(.38+.29*(1+sin(off+.75)))
    rx <- w*radial*cos(a)+u*.31*w*sin(off)
    rz <- d*radial*sin(a)+u*.27*d*cos(off)
    shade <- rep(c(.32,.64,1.17,.87),each=nu)
    colour <- ramp(paper,sat((v*height+.11)/3.13))*shade*
        (1+.141*cos(a-2.27)+.042*noise2(rx*14+off,rz*14))
    # Sprinkle miniature firs along the terraces.
    trees <- which(u>.046 & u<.94 & u*height<2.39 & rep(c(FALSE,FALSE,TRUE,FALSE),each=nu,length.out=length(u)))
    trees <- sample(trees,max(4,round(w*d*30)))
    needles <- runif(length(trees),.116,.302)
    moss <- mix(C("#153c39"),C("#1b8267"),runif(length(trees)))
    stem <- V(rx[trees]*.99+x,v[trees]*height,rz[trees]*.99+z)
    n <- length(trees)
    shore <- 1:nu
    ridge <- which(rep(c(FALSE,TRUE,FALSE,FALSE),each=nu,length.out=length(u))&
                   (round(v*stacks)%%5==0))
    function(t) {
        opening <- smooth(t,-.06+seed*.014,.867+seed*.011)
        uplift <- 1-rate*(1-opening)
        y <- v*height*uplift
        y[v==0] <- -.06
        p <- V(x+rx,y,z+rz)
        grid3(p,nu,colour,flat,FALSE)
        if(length(ridge))lines3(p[ridge,],.005,C("#eec784")*1.15,nu)
        for(j in 1:3){
            creep <- .031*sin(14*t+j*2.11)
            dots <- a[shore]
            s <- (.043+.068*j+creep+.022*cos(8*dots+8*t))
            wave <- V(x+rx[shore]+s*cos(dots),.008,z+rz[shore]+s*sin(dots))
            lines3(wave,.009*(1.15-.23*j),mix(C("#62d5bd"),C("#fff8cd"),.46+.42*cos(6*dots+9*t+j)))
        }
        q <- stem
        q[,2] <- q[,2]*uplift-.036
        needles <- needles*(.65+.35*uplift)
        theta <- 1:6*tau/6
        k <- rep(seq_len(n),6)
        r <- V(rep(cos(theta),each=n),0,rep(sin(theta),each=n))*needles[k]*.32
        axis <- V(.06*sin(t*7+q[,1]),1,0)*needles
        tree <- rbind(q[k,]+r,q+axis*.87,q[k,]+r*.74+axis[k,]*.4,q+axis*1.2)
        ndx <- as.vector(rbind(1:6,(1:6)%%6+1,7))
        clr <- rbind(moss[k,],moss*1.6,moss[k,]*.88,moss*2)
        triangles(tree,copies(n,c(ndx,ndx+7)),clr,satin)
    }
}
isles <- list(
    island(-.32,-4.39,3.92,2.86,3.86,31,1,.88),
    island(-4.68,-1.99,2.58,2.46,2.32,23,2,.34),
    island(4.76,-1.65,2.71,2.19,2.62,26,3,.51),
    island(5.5,4.35,2.01,1.79,1.76,18,4,.19),
    island(-5.9,4.52,2.78,2.67,1.67,16,5,.12),
    island(-8,-7.81,4.1,3.4,3.3,26,6,.31,104),
    island(6.38,-7.73,4.4,3.8,3.18,26,7,.12,104),
    island(.06,-10.67,6.27,3.4,2.42,22,8,.58,104),
    island(-1.98,5.82,.97,.86,.47,6,9,.11,94),
    island(3.55,3.55,.52,.79,.64,7,10,.36,94),
    island(-2.71,-.75,.79,.53,.41,5,11,.29,94))
water <- local({
    u <- c(-29,seq(-18,18,length.out=277),29); v <- c(-26,seq(-19,10,length.out=250))
    x <- rep(u,length(v)); z <- rep(v,each=length(u))
    n <- 12872; xx <- runif(n,-10,10); zz <- runif(n,-7.2,7.2)
    r <- runif(n,.012,.122)
    f <- noise2(x*.53,z*.61)+.35*noise2(x*2,z*2)
    function(t,boat){
        spread <- bell(z,1.45,1.2)*bell(x,.38,5.87)
        ripple <- .44*sin(x*14+z*4-14*t)+.29*sin(x*9-z*3.2+11*t)+.27*cos(x*7+z*22-13*t)
        color <- ramp(c("#124265","#00738b","#18a39d","#82daba","#b6e2c3"),
                      .61-.32*spread+.1*ripple+.197*f)
        det <- x-boat[1]; dz <- z-boat[3]
        shade <- 1-.68*bell(det,.13,.78)*bell(dz,.2,.43)
        color <- color*shade+dye(C("#ff6b31"),.39*bell(det,.04,.45)*bell(dz,.73,.52)*sat(.46+ripple))
        grid3(V(x,0,z),length(u),color)
        rr <- r*(.67+.31*sin(14*zz+11*xx-13*t))
        wave <- V(xx+.057*sin(9*t+zz*14),.009,zz)
        fleck <- V(rr,0,.16*rr)
        tint <- .57+.43*sin(xx*8+zz*26+9*t)
        segments3(wave-fleck,wave+fleck,.0036+.004*tint,
                  mix(C("#259d9d"),C("#e7ebbb"),tint^4))
    }
})
route <- function(t) V(-2.28+4.49*t,0,1.37+.28*sin(t*5.88-.36))
packet <- function(t){
    here <- drop(route(t))
    angle <- -atan2(.28*5.88*cos(t*5.88-.36),4.49)
    addship <- function(p) add(RY(RX(RZ(p,.034*sin(18*t)),.061*sin(16*t-1.45)),angle),
                               here+c(0,.021*sin(18*t),0))
    dark <- C("#492625"); gold <- C("#ffcc67")
    mast <- c(-.72,-.04,.58)
    high <- c(1.01,1.75,1.24)
    reach <- c(.49,.825,.569)
    a <- rep(seq(-1,1,length.out=71),7)
    y <- rep(c(.225,.211,.115,-.12,.115,.211,.225),each=71)
    z <- rep(c(-.246,-.254,-.236,0,.236,.254,.246),each=71)
    keel <- .147*a^4
    hull <- addship(V(.948*a,y+keel,z*(1-a^2)^.67))
    grid3(hull,71,ramp(c("#482129","#813020","#d6802e"),sat(y*3)),satin)
    deck <- hull[c(1:71,427:497),]
    grid3(deck,71,dark*1.8,satin)
    lines3(deck,.019,gold,71,satin)
    lines3(hull[c(143:213,285:355),],.012,C("#fff4bd"),71)
    segments3(addship(V(mast,.17,0)),addship(V(mast,high+.163,0)),.018,dark,satin)
    # Flexible battens give each sail its wind-filled arcs.
    for(m in 1:3){
        sail <- function(u,v){
            w <- reach[m]*(1-.59*v^3)
            trim <- .29+.11*cos(t*9+v*1.7)
            billow <- .138*sin(pi*u)*(.65+.33*sin(7*t+v*3))
            x <- mast[m]+(u-.64)*w-.18*v^2
            y <- .324+v*(high[m]-.324)+(.1-.2*u)*v+.046*(1-u)
            z <- trim*(u-.64)*w+billow+.013*sin(41*v)
            addship(V(x,y,z))
        }
        u <- rep(seq(0,1,length.out=25),65); v <- rep(seq(0,1,length.out=65),each=25)
        col <- ramp(c("#d80f16","#fe391a","#ff7722","#ffbd3c"),.39+.29*u+.146*v-.166*cos(17*pi*v))
        grid3(sail(u,v),25,col*1.29,satin)
        v <- rep(0:8/8,each=25); u <- rep(seq(0,1,length.out=25),9)
        lines3(sail(u,v),.009,dark,25,satin)
        v <- seq(0,1,length.out=55)
        for(u in c(0,1))lines3(sail(u,v),.009,dark,55,satin)
        lines3(sail(.04,v),.009,gold,55,satin)
        lines3(sail(.96,v),.009,gold,55,satin)
        top <- V(mast[m],high[m]+.14,0)
        dots(addship(top),.032,gold,satin)
        for(side in c(-1,1)){
            rail <- V(mast[m],.24,.216*side*(1-mast[m]^2)^.67)
            segments3(addship(top),addship(rail),.0048,dark)
        }
        r <- rep(seq(0,1,length.out=22),2)
        flag <- V(mast[m]-.34*r,high[m]+.12-.042*r+.041*r*sin(7*r-27*t)+rep(c(-.073,0),each=22)*(1-r),
                  .043*r*cos(7*r-27*t))
        grid3(addship(flag),22,C("#ff3722")*1.38,satin)
    }
    for(side in c(-1,1)){
        for(k in 1:4){
            a <- seq(0,1,length.out=113)
            p <- route(t-.694*a+.18)
            p[,2] <- .011+k*.002
            p[,3] <- p[,3]+side*(.016+.14*smooth(a,0,.16)+.93*a*k/4+.012*sin(37*a-21*t))
            lines3(p,.0185*(1-a),mix(C("#f7e6bb"),C("#65c4b8"),a))
        }
    }
}
# An ivory lighthouse on the uppermost terrace of the western island.
lantern <- function(t){
    y <- 2.32*(.66+.34*smooth(t,-.032,.889))
    x <- -4.68+.31*2.58*sin(8.29*2)
    z <- -1.99+.27*2.46*cos(8.29*2)
    local <- function(r,h,a) V(x+r*cos(a),y+h,z+r*sin(a))
    scarlet <- C("#e83518"); ivory <- C("#fff0b9"); steel <- C("#493338")
    a <- circle(50)
    tier <- function(ha,hb,ra,rb,col){
        grid3(rbind(local(ra,ha,a),local(rb,hb,a)),50,col,satin)
    }
    tier(-.024,.059,.233,.207,steel)
    tier(.059,.32,.193,.153,ivory)
    tier(.32,.521,.153,.129,scarlet)
    tier(.521,.651,.129,.118,ivory)
    tier(.651,.698,.151,.192,steel)
    tier(.698,.712,.192,0,steel)
    tier(.712,.878,.096,.096,C("#ffbe4f")*3.86)
    tier(.878,.998,.138,0,scarlet)
    for(h in c(.704,.796))lines3(local(.186,h,a),.0052,steel)
    u <- circle(13)
    segments3(local(.186,.7,u),local(.186,.799,u),.0054,steel)
    segments3(local(.096,.7,u),local(.096,.89,u),.009,steel)
    segments3(local(0,.967,0),local(0,1.135,0),.009,steel)
    a <- 1.46+tau*2*t
    lamp <- local(.096,.795,a)
    dots(lamp,.058,C("#fffbad")*15)
    dots(lamp,.23,C("#ffc235")*2.7,blend=1)
    d <- rep(seq(0,1,length.out=31),2)
    flag <- V(x-.316*d,y+1.123+rep(c(-.101,0),each=31)*(1-d)+.035*d*sin(7*d-19*t),
              z+.03*d*cos(7*d-19*t))
    grid3(flag,31,scarlet,satin)
}
frame <- function(t){
    boat <- drop(route(t))
    pace <- smooth(t,-.115,1.132)
    eye <- c(-1.32+4.8*t,2.58+4.77*pace,7.74+2.29*pace)
    aim <- c(boat[1]*.56,.69,.63-1.98*pace)
    zAxis <- unit(eye-aim)
    horizon <- .5*zAxis[2]/(tan(42.3*pi/360)*sqrt(1-zAxis[2]^2))
    lift <- horizon-.351
    bg <- sky("#ffedb7","#f98463",lights=list(
             glow(-.217,.391+lift,.22,.147,"#ffda8a",1.66),
             glow(-.57,.34+lift,.34,.025,"#ffe6a4",.9),
             glow(.28,.37+lift,.36,.046,"#ffe6a4",.94)))
    cam <- camera(eye,aim,angle=42.3,bg=bg)
    # A round lantern sun peeks through the highest terraces.
    a <- circle(135); cx <- -.172-.042*t; cy <- .406+lift
    disk <- place(cam,c(cx+.063*cos(a),cx),c(cy+.063*sin(a),cy),40000)
    triangles(disk,rbind(1:134,2:135,136),C("#fffccd")*12.3)
    # Beyond the detailed water grid, a second patch extends toward the
    # vanishing line. Its far rim is parallel to the camera's right axis.
    y <- rep(horizon-c(.00047,.01,.038,.12,.2,.31,.4,.55,.69),each=13)
    d <- (eye[2]+.023)/(cam$z[2]-y*cam$y[2]/cam$fl)
    sea <- place(cam,rep(seq(-1,1,length.out=13),9),y,d)
    grid3(sea,13,mix(C("#4ab6aa"),C("#ffd38e"),smooth(d,22,176)))
    # A broken, distant ridge gives scale to the far reach of the sea.
    xx <- seq(-1,1,length.out=669)
    hh <- horizon-.102+.051*terrain(xx+.097*t,5.2,115,6,.47)
    far <- place(cam,c(xx,xx),c(hh,rep(horizon-.132,669)),35)
    grid3(far,669,rbind(dye(C("#b27759"),.94+.16*noise1(xx*32)),dye(C("#91bfb2"),rep(.8,669))))
    shadow(cam,c(-.83,.99,.27),size=23.5,strength=.61,res=1452,bias=.89,softness=3.6)
    packet(t)
    for(f in isles)f(t)
    lantern(t)
    water(t,boat)
    focus <- sqrt(sum((eye-boat)^2))
    finish(focus,.004,c(focus+3.1,focus+14.2,.79),C("#ffe3ae"),.96,.013,.21,1.24,.71,1.34,1.38)
}
