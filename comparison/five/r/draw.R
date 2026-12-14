tau <- pi*2
sat <- function(x,a=0,b=1) pmin(pmax(x,a),b)
mix <- function(a,b,v) a+(b-a)*v
sm <- function(a,b,x) {u <- sat((x-a)/(b-a));u*u*(3-2*u)}
frac <- function(x)x-floor(x)
sq <- function(x)x*x
ramp <- function(n) seq(0,1,length.out=n)
rgb8 <- function(r,g,b,a=1) ((round(sat(r,0,255))*256+round(sat(g,0,255)))*256+round(sat(b,0,255)))*256+round(sat(a)*255)
ink <- function(hex,alpha=1)strtoi(hex,16L)*256+round(255*sat(alpha))
alpha <- function(col,a)floor(col/256)*256+round(255*sat(a))
pal <- function(a,b,t,op=1) {
  a <- ink(a); b <- ink(b)
  ch <- function(s) mix(floor(a/s)%%256,floor(b/s)%%256,t)
  rgb8(ch(16777216),ch(65536),ch(256),op)
}
canvas <- function(i,clear=FALSE) .Call("cvtarget",i,clear)
saveG <- function() .Call("cvop",0,numeric())
restore <- function() .Call("cvop",1,numeric())
pose <- function(x=0,y=0,a=0,sx=1,sy=sx) .Call("cvop",2,as.double(c(x,y,a,sx,sy)))
op <- function(i) .Call("cvop",3,as.double(i))
crop <- function(x,y,w,h) .Call("cvop",4,as.double(c(x,y,w,h)))
aa <- function(i=0) .Call("cvop",5,as.double(i))
cap <- function(i=1) .Call("cvop",6,as.double(i))
rule <- function(i=0) .Call("cvop",7,as.double(i))
ADD <- 12; OVER <- 2; SCREEN <- 15; MULT <- 14
linear <- function(x,y,x1,y1,colors,stops=ramp(length(colors))) {
  .Call("cvgradient",as.double(c(x,y,x1,y1)),as.double(colors),as.double(stops)); numeric()
}
radial <- function(x,y,r,colors,stops=ramp(length(colors)),x1=x,y1=y,r0=0) {
  .Call("cvgradient",as.double(c(x,y,r0,x1,y1,r)),as.double(colors),as.double(stops));numeric()
}
paths <- function(x,y,col,w=0,n=length(x),mode=0) {
  if(length(x)) .Call("cvpaths",as.double(x),as.double(y),as.integer(n),as.double(col),as.double(w),as.integer(mode))
}
poly <- function(p,col,w=0,closed=FALSE) paths(p[,1],p[,2],col,w,mode=2*closed)
line <- function(x,y,u,v,col,w=1) {
  if(length(x)) paths(rbind(x,u),rbind(y,v),col,w,2)
}
rect <- function(x,y,w,h,col,stroke=0) {
  if(length(x)) .Call("cvellipses",as.double(x),as.double(y),as.double(w),as.double(h),0,as.double(col),as.double(stroke),1L)
}
oval <- function(x,y,rx,ry=rx,col,ang=0,w=0) {
  if(length(x)) .Call("cvellipses",as.double(x),as.double(y),as.double(rx),as.double(ry),as.double(ang),as.double(col),as.double(w),0L)
}
layer <- function(src,opacity=1) .Call("cvlayer",src,opacity)
blur <- function(src,dst,r,passes=2) .Call("cvblur",src,dst,r,passes)
mesh <- function(src,dst,x,y,xm,ym,a=1) .Call("cvmesh",src,dst,as.double(c(x[1],y[1],diff(range(x)),diff(range(y)))),as.double(xm),as.double(ym),as.double(a),length(x))
glow <- function(x,y,rx,ry,col,ang=0) {
  saveG();pose(x,y,ang,rx,ry)
  oval(0,0,1,1,radial(0,0,1,c(col,alpha(col,(col%%256)/255*.24),alpha(col,0)),c(0,.5,1)))
  restore()
}
p2 <- function(...) matrix(c(...),ncol=2,byrow=TRUE)
xy <- function(x,y)cbind(x,y)
rot <- function(p,a) cbind(p[,1]*cos(a)-p[,2]*sin(a),p[,2]*cos(a)+p[,1]*sin(a))
move <- function(p,x,y)cbind(p[,1]+x,p[,2]+y)
# Catmull-Rom interpolant, including cyclic paths.
cr <- function(x,u,loop=FALSE) {
  N <- length(x)
  if(loop){s <- frac(u)*N; ii <- c(N,1:N,1,2)}
  else {s <- sat(u)*(N-1); ii <- c(1,1:N,N,N)}
  i <- floor(s)+1L; z <- s-floor(s)
  a <- x[ii[i]]; b <- x[ii[i+1L]]; c <- x[ii[i+2L]]; d <- x[ii[i+3L]]
  b+z*.5*(c-a+z*(2*a-5*b+4*c-d+z*(3*(b-c)+d-a)))
}
curve2 <- function(p,n=40,loop=FALSE,u=ramp(n))cbind(cr(p[,1],u,loop),cr(p[,2],u,loop))
smooth <- function(p,col,w=0,loop=(w==0),n=nrow(p)*5) poly(curve2(p,n,loop),col,w,loop)
quad <- function(a,b,c,t) sq(1-t)*a+2*t*(1-t)*b+sq(t)*c
fuzz <- function(n,s=1) runif(n,-s,s)
