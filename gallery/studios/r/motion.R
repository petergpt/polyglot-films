# A little scene language in base R. All units are world units except where marked.
args <- as.integer(commandArgs(trailingOnly=TRUE))
if(length(args)!=6 || anyNA(args)) stop("usage: ./render ID WIDTH HEIGHT FIRST COUNT TOTAL")
ID <- args[1]; W <- args[2]; H <- args[3]; FIRST <- args[4]; COUNT <- args[5]; TOTAL <- args[6]
stopifnot(ID %in% 1:15, W>=2,H>=2,FIRST>=0,COUNT>0,TOTAL>=1,FIRST+COUNT<=TOTAL)
SS <- as.integer(Sys.getenv("SAMPLES","2"))
stopifnot(SS %in% 1:2)
dyn.load(".work/draw.so")
tau <- 2*pi
V <- function(x,y,z) cbind(x,y,z,deparse.level=0)
mag <- function(m) sqrt(rowSums(m*m))
unit <- function(m) if(is.matrix(m)) m/pmax(1e-10,mag(m)) else m/sqrt(sum(m*m)+1e-22)
cross <- function(a,b) {
    if(!is.matrix(a)) a <- matrix(a,ncol=3)
    if(!is.matrix(b)) b <- matrix(b,ncol=3)
    V(a[,2]*b[,3]-a[,3]*b[,2],a[,3]*b[,1]-a[,1]*b[,3],a[,1]*b[,2]-a[,2]*b[,1])
}
dot <- function(m,v) m[,1]*v[1]+m[,2]*v[2]+m[,3]*v[3]
add <- function(m,v) V(m[,1]+v[1],m[,2]+v[2],m[,3]+v[3])
mul <- function(m,v) V(m[,1]*v[1],m[,2]*v[2],m[,3]*v[3])
RX <- function(p,a) V(p[,1],p[,2]*cos(a)-p[,3]*sin(a),p[,2]*sin(a)+p[,3]*cos(a))
RY <- function(p,a) V(p[,1]*cos(a)+p[,3]*sin(a),p[,2],p[,3]*cos(a)-p[,1]*sin(a))
RZ <- function(p,a) V(p[,1]*cos(a)-p[,2]*sin(a),p[,1]*sin(a)+p[,2]*cos(a),p[,3])
sat <- function(x) pmax(0,pmin(1,x))
smooth <- function(x,start=0,end=1){q<-sat((x-start)/(end-start)); q*q*(3-2*q)}
bell <- function(x,center,width) exp(-((x-center)/width)^2)
frac <- function(x) x-floor(x)
circle <- function(n=100) seq(0,tau,length.out=n)
C <- function(hex) as.numeric(col2rgb(hex)/255)^2.2
dye <- function(c,t) V(t*c[1],t*c[2],t*c[3])
mix <- function(a,b,t) dye(a,1-t)+dye(b,t)
ramp <- function(cs,t) {
    i <- 1+sat(t)*(length(cs)-1)
    d <- pmin(floor(i),length(cs)-1)
    p <- t(col2rgb(cs)/255)^2.2
    p[d,,drop=FALSE]*(1-(i-d))+p[d+1,,drop=FALSE]*(i-d)
}
flat <- numeric()
# A two-lobe material table. Each light supplies a reflected lobe and a
# diffuse contribution in camera space. Metal reflects the object's colour.
lamp <- function(dir,tint="#ffffff",power=1,shininess=30,gloss=2) {
    list(dir=unit(dir),color=C(tint),power=power,shine=shininess,gain=gloss)
}
key <- list(lamp(c(-.8,1,.68),"#fff7e8",1,24,2.5),
            lamp(c(1,.32,-.55),"#daf4ff",.85,48,3),
            lamp(c(-.5,-.49,-.8),"#89c5fa",.6,18,1.4))
material <- function(lights=key,base=.09,metal=0,roughness=1,spec=1,diffuse=1,
                     edge=0,edgeColor="#ffffff",shine=4,res=192,detail=NULL) {
    u <- seq(-1,1,length.out=res); x <- rep(u,res); y <- rep(u,each=res)
    z <- sqrt(pmax(0,1-x^2-y^2))
    n <- unit(V(x,y,z)); r <- add(n*(2*z),c(0,0,-1))
    if(length(base)==1L) base <- rep(base,3)
    a <- dye(base,rep(1,length(x))); b <- a*0
    for(l in lights){
        a <- a+dye(l$color,l$power*diffuse*pmax(0,dot(n,l$dir)))
        reflection <- dye(l$color,l$gain*spec*pmax(0,dot(r,l$dir))^(l$shine/roughness))
        a <- a+metal*reflection
        b <- b+(1-metal)*reflection
    }
    if(!is.null(detail)) {
        extra <- detail(n,r)
        a <- a+metal*extra
        b <- b+(1-metal)*extra
    }
    b <- b+dye(C(edgeColor),edge*(1-z)^shine)
    c(t(a),t(b))
}
sky <- function(bottom="#050912",top="#203745",lights=list(),strength=1,res=160,filter=NULL) {
    x <- rep(seq(-W/H/2,W/H/2,length.out=res),res)
    y <- rep(seq(.5,-.5,length.out=res),each=res)
    p <- mix(C(bottom),C(top),y+.5)
    for(l in lights){
        dx <- (x-l$x)*cos(l$angle)+(y-l$y)*sin(l$angle)
        dy <- (y-l$y)*cos(l$angle)-(x-l$x)*sin(l$angle)
        p <- p+dye(C(l$tint),l$power*exp(-(dx/l$w)^2-(dy/l$h)^2))
    }
    if(!is.null(filter))p <- filter(x,y,p)
    as.double(t(p*strength))
}
glow <- function(x,y,w,h=w,tint="#ffffff",power=1,angle=0) list(x=x,y=y,w=w,h=h,tint=tint,power=power,angle=angle)
camera <- function(eye=c(0,0,6),aim=c(0,0,0),angle=40,roll=0,bg=sky(),up=c(0,1,0),offset=c(.5,.5),near=.05) {
    z <- unit(eye-aim); x <- unit(drop(cross(up,z))); y <- drop(cross(z,x))
    u <- x*cos(roll)+y*sin(roll); v <- y*cos(roll)-x*sin(roll)
    cfg <- c(W,H,SS,.5/tan(angle*pi/360),offset,near,u,v,z,eye)
    invisible(.Call("beginR",cfg,bg))
    invisible(.Call("shadowR",numeric()))
    list(eye=eye,x=u,y=v,z=z,fl=cfg[4],angle=angle,offset=offset)
}
# Directional shadow atlas expressed in the camera basis.
shadow <- function(cam,dir=c(-1,1,.6),centre=c(0,0,0),size=6,strength=.57,
                   res=min(1400,max(768,W)),bias=1.35,softness=4) {
    z <- unit(dir); x <- unit(drop(cross(c(0,1,0),z))); y <- drop(cross(z,x))
    target <- drop(rbind(cam$x,cam$y,cam$z)%*%(centre-cam$eye))
    invisible(.Call("shadowR",as.double(c(res,size,strength,bias,softness,z,x,y,target))))
}
# Place points at screen coordinates measured in picture heights.
place <- function(cam,x,y,dist) {
    add(dye(cam$x,dist*x/cam$fl)+dye(cam$y,dist*y/cam$fl)+dye(-cam$z,dist),cam$eye)
}
draw <- function(mode,p,color,radius=0,mat=flat,nr=1,indices=integer(),pixel=FALSE,blend=0,norm=NULL,cast=TRUE) {
    if(!nrow(p)) return(invisible(NULL))
    if(!is.matrix(color)||nrow(color)==1L)color <- matrix(as.numeric(color),nrow(p),3,byrow=TRUE)
    vertex <- cbind(p,color,radius,norm)
    if(!is.double(vertex))storage.mode(vertex) <- "double"
    invisible(.Call("drawR",as.double(c(mode,nr,blend,pixel,cast)),vertex,indices,mat))
}
dots <- function(p,r,color,mat=flat,pixel=FALSE,blend=0) draw(1,p,color,r,mat,pixel=pixel,blend=blend)
lines3 <- function(p,r,color,nr=nrow(p),mat=flat,pixel=FALSE,blend=0) draw(2,p,color,r,mat,nr,pixel=pixel,blend=blend)
grid3 <- function(p,nr,color,mat=flat,smooth=TRUE) draw(if(smooth)5 else 4,p,color,0,mat,nr)
triangles <- function(p,indices,color,mat=flat,norm=NULL) {
    draw(if(is.null(norm))3 else 6,p,color,0,mat,indices=as.integer(indices),norm=norm)
}
# Film response curve, tabulated in compressed radiance space.
film <- function(power=2.1,mid=.62,hue=c(1,1,1),toe=c(0,0,0),shoulder=c(1,1,1),n=8192){
    x <- (0:(n-1))/n; v <- x/(1-x)
    as.double(sapply(1:3,function(j){
        a <- (v*hue[j])^1.14
        255*(toe[j]+(shoulder[j]-toe[j])*(a/(mid+a))^(1/power))
    }))
}
standardFilm <- film()
finish <- function(focus=6,aperture=0,fog=c(4,12,.0),mist=C("#345778"),ao=.65,radius=.025,
                   bloom=.38,threshold=.85,vignette=.78,exposure=1,grain=1.2,seed=11,curve=standardFilm,roundBloom=FALSE){
    cfg <- c(focus,aperture,fog,mist,ao,radius,bloom,threshold,vignette,exposure,grain,seed)
    if(roundBloom)cfg <- c(cfg,1)
    invisible(.Call("printR",cfg,curve))
}
source(sprintf("scenes/%02d.R",ID))
for(i in seq.int(FIRST,length.out=COUNT)) {
    t0 <- proc.time()
    set.seed(1893+ID)
    frame(if(loop)i/TOTAL else i/max(TOTAL-1,1))
    if(nzchar(Sys.getenv("RENDER_PROFILE")))message(sprintf("f %d   %.3fs CPU   %.3fs wall",i,(proc.time()-t0)[1],(proc.time()-t0)[3]))
}
