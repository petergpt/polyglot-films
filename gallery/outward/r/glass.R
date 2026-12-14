aperture <- function(cam,f){
    v <- cell(f)
    m <- ease(f,0,24)
    origin <- c((v[1]-.5)*W/H,.5-v[2])
    # Start rectangular. Rotation reveals the chamfered corners of the lens.
    rx <- .4995*W/H*(1-.32*m)
    ry <- .4995
    u <- 1-.445*m-.002
    a <- -v[4]*pi/180
    x <- rx*c(1,u,-u,-1,-1,-u,u,1)
    y <- ry*c(u,1,1,u,-u,-1,-1,-u)
    pad <- 1-.014*m
    pts <- function(k,scale=1,theta=0) {
        q <- a+theta
        r <- scale*pad*v[3]
        cbind(origin[1]+r*(x[k]*cos(q)-y[k]*sin(q)),origin[2]+r*(y[k]*cos(q)+x[k]*sin(q)))
    }
    edge <- 1:8
    shift <- c(2:8,1)
    xy <- pts(edge)
    px <- xy[,1]*H+W/2; py <- -xy[,2]*H+H/2
    dx <- px[shift]-px;dy <- py[shift]-py
    len <- sqrt(dx^2+dy^2)*1.11
    mask <- as.double(rbind(dy/len,-dx/len,(dx*py-dy*px)/len))
    # A reflective return path through the double bevel of the optical cell.
    rings <- c(.97,1.008,1.014,1.036,1.055,1.066,1.118,1.142,1.159,1.198,1.254,1.36)
    ids <- rep(1:(length(rings)-1),each=8)
    a1 <- rep(edge,length(rings)-1L); a2 <- rep(shift,length(rings)-1L)
    i <- as.vector(rbind(a1,a2,a1,a1,a2,a2))
    j <- as.vector(rbind(ids,ids,ids+1L,ids+1L,ids,ids+1L))
    skew <- c(0,0,0,0,.008,.008,.011,.048,.048,.077,.091,.117)
    shape <- pts(i,rings[j],skew[j])
    p <- place(cam,shape[,1],shape[,2],.58+.12*rings[j])
    refl <- rep(c(0,0,0,1,1,1),length(a1))
    ii <- rep(ids,each=6)
    ray <- rep(a1,each=6)
    q <- .5+.5*sin(ray*tau/8*2+.083*f+.73*ii-.391*refl)
    u <- .57+.264*cos(i*1.677)+.029*j+.041*refl+.164*sin(f*.128)
    k <- .052*ii+.169*sin(i*.591+.211*f)+.064*j+.123*refl
    hot <- .5+.5*cos(ray*tau/8+.16*f+2.17*ii)
    shade <- c(.72,1.48,.33,.54,.19,.57,.19,1.01,.38,.14,.51)[ii]
    lum <- (.18+.92*q^2+2.1*hot^11)*shade
    gleam <- mix(C("#15287f"),C("#8bfbff"),sat(q*.85+.37*refl))
    gleam <- gleam+dye(C("#ff5754"),hot^6*(ii%%3==1))
    # The side facets recapture the same starry veil as the larger vault.
    # Silver and brass shims separate the layers of the polished glass.
    colour <- (.12+gleam)*lum
    mirror <- ii%in%c(3,4,6,7,9,10,11)
    tint <- mix(c(3.1,2.86,3.48),c(9.1,5.88,2.69),hot*.7+.3*q)
    ring <- p[mirror,]
    draw(3,ring,(.49+colour[mirror,])*tint[mirror,],
         indices=seq_len(nrow(ring)),texture=cosmos,uv=cbind(u[mirror],k[mirror]))
    mirror <- !mirror
    solid <- p[mirror,]
    draw(3,solid,colour[mirror,]*1.08,indices=seq_len(nrow(solid)))
    for(r in c(1.006,1.051,1.157,1.362)){
        a0 <- pts(c(edge,1),r,if(r>1.3).117 else if(r>1.1).048 else if(r>1.02).008 else 0)
        m <- place(cam,a0[,1],a0[,2],.563)
        lights <- mix(C("#68e3ff"),C("#fff7b4"),.44+.38*sin(c(edge,1)+f*.041))
        lines3(m,pmax(.26,H*v[3]*.0015),lights*.75,pixel=TRUE,blend=1)
    }
    # A string of tiny bright inclusions with a glint running round the rim.
    n <- 45
    start <- pts(edge,1.105,.014)
    end <- pts(shift,1.105,.014)
    ii <- rep(edge,each=n)
    u <- rep((1:n-.5)/n,8)
    strand <- start[ii,]*(1-u)+end[ii,]*u
    lamp <- (.5+.5*cos((ii+u)*tau/4+.182*f))^11
    br <- mix(C("#2482bd"),C("#ffd2a4"),.5+.46*cos(ii*tau/8+4.1))
    amount <- (.18+lamp*1.44)*smooth(f,31,19)
    dots(place(cam,strand[,1],strand[,2],.49),pmax(.33,.00283*H*v[3]),
         br*amount,blend=2,pixel=TRUE)
    gl <- (.5+.5*cos(edge*tau/8*2+f*.119))^9
    flare(cam,xy[,1],xy[,2],.53,v[3]*(.023+.12*gl),dye(C("#68e2ff"),.2+7*gl),a)
    # A moving double reflection catches the incoming blue-white light.
    sides <- 1:8
    along <- .5+.451*sin(sides*3.14+f*.166-2.27)
    shines <- start*(1-along)+end*along
    hits <- (.5+.5*sin(tau*sides/8+f*.188+.95))^7
    flare(cam,shines[,1],shines[,2],.426,v[3]*(.02+.195*hits),
          dye(C("#8ae2ff"),.12+5.2*hits),a)
    mask
}
ignition <- function(cam,f,cx,cy){
    q <- bell(f,43.4,5.39);l <- bell(f,43.4,2.18)
    dots(place(cam,cx,cy,.32),H*(.061+.286*q),C("#4889ff")*(.078+.91*q),pixel=TRUE,blend=1)
    flare(cam,cx,cy,.29,.023+.226*q+.113*l,C("#c7efff")*(2.35*q+6.67*l),-.224)
}
