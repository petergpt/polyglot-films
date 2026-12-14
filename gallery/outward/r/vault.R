# A single sheet of stars and dust, folded repeatedly in the mirror vault.
cosmos <- local({
    set.seed(2137)
    side <- min(880,max(480,round(H*.72)))
    x <- rep(seq(-1,1,length.out=side),side)
    y <- rep(seq(-1,1,length.out=side),each=side)
    cloud <- function(u,v,n) {
        q <- 0
        for(k in 0:(n-1)) q <- q+.528^k*noise2(u*2.055^k+22.53*k,v*2.055^k+7.74*k)
        q
    }
    co <- cloud(x*2.76+8,y*2.76-4,4)
    h <- y-.361*x+.238*co+.177*sin(4*x)
    fog <- cloud(5.8*x+co,8.6*y+co,6)
    dust <- cloud(12.1*x-6*co,11.4*y-2*co,5)
    line <- exp(-abs(4*h+fog*1.3))
    mist <- exp(-abs(2*h+.14+co))*(.73+.26*fog)^2
    lace <- line*(.77+.34*dust)^3
    p <- mix(C("#030516"),C("#192b6c"),sat(.47+.39*co))+
         dye(C("#265dff"),mist*.29)+dye(C("#8842e1"),mist*sat(fog*.61+.18))+
         dye(C("#4de1ff"),lace*.58)+dye(C("#ffc198"),lace*sat(-.13-.79*fog)*1.38)
    count <- as.integer(side^2*.013)
    t <- sample.int(side^2,count)
    p[t,] <- p[t,]+mix(C("#76cbff"),C("#fff0db"),runif(count))*(.07+runif(count)^7*1.85)
    as.double(t(p))
})
# Fine spikes are part of the optical drawing, independent of polygon size.
flare <- function(cam,x,y,z,size,col,angle=0){
    n <- length(x)
    base <- place(cam,x,y,z)
    cc <- if(is.matrix(col)) col else dye(col,rep(1,n))
    dots(base,size*H,cc*.086,pixel=TRUE,blend=1)
    dots(base,size*H*.316,cc*.29,pixel=TRUE,blend=1)
    dots(base,pmax(.72,H*size*.076),cc*2.1,pixel=TRUE,blend=1)
    i <- rep(seq_len(n),each=4)
    a <- rep(angle,length.out=n)[i]+rep(0:3,n)*pi/2
    len <- rep(size,length.out=n)[i]*rep(c(1.29,.69),2*n)
    end <- place(cam,x[i]+len*cos(a),y[i]+len*sin(a),rep(z,length.out=n)[i])
    r <- pmax(.46,len*H*.022)
    lines3(pair(base[i,],end),pair(r,.12*r),pair(cc[i,]*.99,cc[i,]*0),2L,pixel=TRUE,blend=1)
}
# The distant dome is an ordinary sky with many scattered sources. Its
# nebulosity meets its own reflection at the alternating mirror planes.
mount <- sky("#130620","#020818",list(glow(.1,.03,.3,.23,"#3b93f8",.048),
    glow(-.54,.34,.31,.31,"#752fbe",.13),glow(.68,-.21,.51,.14,"#218cfa",.14,.61)))
wild <- local({
    set.seed(1432)
    n <- 5400
    list(x=runif(n,-1.04,1.04),y=runif(n,-.69,.69),z=runif(n,30,50),
         c=mix(C("#5893ff"),C("#fff2cb"),runif(n)),b=runif(n)^5,
         r=runif(n,.00037,.00159),phase=runif(n,0,tau))
})
night <- function(cam,f){
    a <- wild
    d <- a$z+f*.044
    x <- (a$x+.038)*a$z/d-.038
    y <- (a$y+.051)*a$z/d-.051
    p <- place(cam,x,y,d)
    c <- a$c*((.17+2.41*a$b)*(.84+.16*sin(a$phase+f*.086)))
    dots(p,pmax(.49,a$r*H),c,blend=1,pixel=TRUE)
    i <- which(a$b>.948)
    flare(cam,x[i],y[i],d[i],a$r[i]*6.5,c[i],.14)
}
vault <- function(cam,f,cx,cy){
    # Nine repeated pairs of facets fold inward about the optical axis.
    # Their spacing increases with depth so the central aperture stays clear.
    sides <- 18L
    rings <- -6:7
    z <- function(j)ifelse(j<0,2.87+.844*j,2.87*exp(.346*j))+.043*(f-38)
    rays <- rep(0:(sides-1),length(rings))
    band <- rep(rings,each=sides)
    k <- rep(seq_along(band),each=4)
    i <- rays[k]+rep(c(0,1,0,1),length(band))
    j <- band[k]+rep(c(0,0,1,1),length(band))
    a <- i*tau/sides+.014*f+.171*sin(j*.96+.014*f)+.083*j
    s <- (-1)^(i+j)
    r <- 1.63*(1+.094*s+.079*sin(j*3.751))
    d <- pmax(.62,z(j))*(1-.047*s)
    xx <- cx+r*cos(a)*cam$fl/d
    yy <- cy+r*sin(a)*cam$fl/d
    corners <- place(cam,xx,yy,d)
    # Each quadrilateral is split along a prism ridge, with one reflected
    # celestial field shared by opposite hands of each repeated pair.
    trig <- as.vector(outer(c(1,2,3,3,2,4),4*(seq_along(band)-1),"+"))
    tri <- rep(seq_along(band),each=6)
    right <- rep(c(0,0,0,1,1,1),length(band))
    j0 <- band[tri]
    ii <- rays[tri]
    uu <- (i[trig]%%2)*.312+.21*sin(j0*.75-.012*f)+.31+right*.12
    vv <- .27*j[trig]+.103*sin(i[trig]*pi/2)^2+.0038*f+.054*right
    wave <- sin(j0*2.219+right*2.44+.029*f)
    tint <- mix(c(1.39,.36,1.32),c(.27,1.64,1.39),.5+.5*wave)
    tint <- tint+dye(c(1.71,.16,.034),sat(2.31*wave-1.61)*right)
    shade <- (.113+.88*(.5+.5*cos(j0*3.71+4.61*right+.027*f))^3)
    lit <- (.5+.5*cos(a[trig]*2+.023*f+1.8))*.77+.44
    radius <- r[trig]*cam$fl/d[trig]
    fall <- (.19+.96*smooth(radius,.18,.48))
    color <- tint*(shade*lit*fall)
    # Reflected strips of a warm source run through just a few of the facets.
    flash <- (.5+.5*cos(a[trig]*3+j0*1.23+f*.013))^4
    color <- color+dye(c(1.92,.66,.24),fall*flash*right*shade)
    draw(3,corners[trig,],color,indices=seq_along(trig),texture=cosmos,uv=cbind(uu,vv))
    # A bevel the width of a hair gives the facets an illuminated edge.
    edge <- as.vector(outer(c(1,2,1,3,2,3),4*(seq_along(band)-1),"+"))
    e <- rep(seq_len(3),each=2,length.out=length(edge))
    tw <- (.5+.5*cos(1.71*band[tri]+.038*f+.61*e))^7
    hue <- mix(C("#3081bb"),C("#ffad79"),sat(.54+.64*wave+.23*cos(a[edge])))
    brilliance <- (.023+tw*.79)*fall*.92
    lines3(corners[edge,],pmax(.36,H*.00065),hue*brilliance,2L,pixel=TRUE,blend=1)
    idx <- which(rep(c(TRUE,FALSE,FALSE,FALSE),length(band)) & d<14)
    sparkle <- (.5+.5*sin(a[idx]*3+j[idx]*3.87+.069*f))^11
    col <- mix(C("#52bfff"),C("#ffc799"),sat(.44+.66*sin(j[idx])))
    flare(cam,xx[idx],yy[idx],d[idx]*.988,.007+.051*sparkle,col*(.19+sparkle*3.39),a[idx])
    # Tiny stars stand out from the long, stretched reflections below them.
    stars <- tracery
    i <- stars$k
    q <- stars$weight
    a <- corners[trig[i],]*q[,1]+corners[trig[i+1],]*q[,2]+corners[trig[i+2],]*q[,3]
    a[,3] <- a[,3]+.017
    z <- cam$eye[3]-a[,3]
    height <- stars$size*cam$fl/z
    open <- smooth(z,.78,2.61)*smooth(z,18,7)
    power <- (.24+.76*(.5+.5*sin(stars$phase+f*.082))^2)*stars$brilliance
    dots(a,pmax(.48,H*height),stars$color*(power*open),blend=1,pixel=TRUE)
    big <- stars$brilliance>3.11
    dots(a[big,],pmax(1.9,H*height[big]*5.42),stars$color[big,]*(power*open)[big]*.051,blend=1,pixel=TRUE)

}

tracery <- local({
    set.seed(638)
    n <- 11200
    k <- 3L*sample.int(18*14*2,n,replace=TRUE)-2L
    x <- runif(n); y <- runif(n)
    q <- V(1-sqrt(x),sqrt(x)*(1-y),sqrt(x)*y)
    list(k=k,weight=q,size=runif(n,.00145,.0071),
         brilliance=.13+runif(n)^7*3.53,
         color=mix(C("#63b0ff"),C("#ffdea9"),runif(n)),phase=runif(n,0,tau))
})
