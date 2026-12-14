# Mesh vocabulary. A grid has n points lengthwise, then m around, then copies.
pi2 <- 2*pi
seq01 <- function(n) seq(0,1,length.out=n)
around <- function(n) (seq_len(n)-1)/n
clamp <- function(a,lo=0,hi=1) pmax(lo,pmin(hi,a))
ease <- function(a,b,x) {k=clamp((x-a)/(b-a)); k*k*(3-2*k)}
bell <- function(x,mu,sigma) exp(-((x-mu)/sigma)^2)
mix <- function(a,b,u) a+(b-a)*u
X <- c(1,0,0); Y <- c(0,1,0); Z <- c(0,0,1)
O <- c(0,0,0)
mat3 <- function(a) if(is.matrix(a))a else matrix(a,ncol=3,byrow=TRUE)
rows <- function(a,n) {
  a=mat3(a)
  if(nrow(a)==n)a else a[rep_len(seq_len(nrow(a)),n),,drop=FALSE]
}
add <- function(a,v) if(is.matrix(a))a+rows(v,nrow(a)) else a+v
cross <- function(a,b){
  a=mat3(a);b=mat3(b)
  cbind(a[,2]*b[,3]-a[,3]*b[,2],a[,3]*b[,1]-a[,1]*b[,3],a[,1]*b[,2]-a[,2]*b[,1])
}
norm <- function(a) sqrt(rowSums(mat3(a)^2))
unit <- function(a) a/pmax(1e-10,norm(a))
# Pitch around +Z. Yaw is positive toward the viewer.
turn <- function(a,pitch=0,yaw=0){
  a=mat3(a)
  xx=a[,1]*cos(pitch)-a[,2]*sin(pitch)
  yy=a[,1]*sin(pitch)+a[,2]*cos(pitch)
  cbind(xx*cos(yaw)-a[,3]*sin(yaw),yy,xx*sin(yaw)+a[,3]*cos(yaw))
}
curve <- function(p,n){
  p=as.matrix(p)
  t=seq01(n)
  vapply(seq_len(ncol(p)),function(i)spline(seq01(nrow(p)),p[,i],xout=t,method="natural")$y,numeric(n))
}
hex <- local({
  cols=new.env(parent=emptyenv())
  function(s){
    if(!is.character(s))return(s)
    if(length(s)>1)return(t(grDevices::col2rgb(paste0("#",s)))/255)
    if(!is.null(cols[[s]]))return(cols[[s]])
    cols[[s]]=as.numeric(grDevices::col2rgb(paste0("#",s)))/255
  }
})
tint <- function(a,b,u){
  a=hex(a);b=hex(b)
  n=max(length(u),nrow(mat3(a)),nrow(mat3(b)))
  if(n==1L)return(as.numeric(a)+(as.numeric(b)-as.numeric(a))*u)
  mix(rows(a,n),rows(b,n),u)
}
colorRampAt <- function(cols,breaks,u){
  palette=hex(cols)
  k=findInterval(u,breaks,all.inside=TRUE)
  mix(palette[k,,drop=FALSE],palette[k+1,,drop=FALSE],clamp((u-breaks[k])/(breaks[k+1]-breaks[k])))
}
surface <- function(light=1,shine=.05,gloss=30,edge=.18,wrap=.14,cast=1,receive=.78,ao=1,tex=0,amount=0)
  as.double(c(light,shine,gloss,edge,wrap,cast,receive,ao,tex,amount))
unlit=surface(light=0,cast=0,receive=0)
# Roll around the direction of travel, at the tyre contact line.
pose=new.env(parent=emptyenv())
pose$bank=0
grid <- function(n,m,p,col,mat,uv=NULL,wrap=0L) {
  if(pose$bank!=0) {
    c1=cos(pose$bank);s1=sin(pose$bank)
    p=cbind(p[,1],p[,2]*c1-p[,3]*s1,p[,2]*s1+p[,3]*c1)
  }
  col=mat3(hex(col))
  if(is.null(uv))uv=matrix(0,1,2)
  if(is.integer(p))storage.mode(p)="double"
  if(is.integer(col))storage.mode(col)="double"
  if(is.integer(uv))storage.mode(uv)="double"
  invisible(.Call("grid",n,m,wrap,p,col,uv,mat))
}
discs <- function(p,col,rx,ry=rx,alpha=1,soft=.25,additive=0){
  p=mat3(p)
  invisible(.Call("discs",cbind(p,rows(hex(col),nrow(p)),rx,ry,alpha,soft,additive)))
}
layer <- function(near=0,far=0,blur=0,passes=2,clear=0)
  invisible(.Call("finishlayer",as.double(c(near,far,blur,passes,clear))))
# Ellipsoids can have independent poses and dimensions.
oval <- function(p,r,col,mat,pitch=0,yaw=0,n=14,m=22){
  p=mat3(p);count=nrow(p);r=rows(r,count)
  a=rep(seq(.0001,pi-.0001,length.out=n),m)
  b=rep(around(m)*pi2,each=n)
  q=cbind(sin(a)*cos(b),-cos(a),sin(a)*sin(b))
  k=rep(seq_len(count),each=n*m)
  v=q[rep_len(seq_len(n*m),length(k)),,drop=FALSE]*r[k,,drop=FALSE]
  if(any(pitch!=0)||any(yaw!=0)) v=turn(v,rep_len(pitch,count)[k],rep_len(yaw,count)[k])
  col=hex(col)
  if(count>1 && is.matrix(col) && nrow(col)==count)col=col[k,,drop=FALSE]
  grid(n,m,p[k,,drop=FALSE]+v,col,mat,cbind(a/pi,b/pi2),2)
}
tube <- function(path,r,col,mat,r2=r,ref=Z,n=nrow(path),m=12,closed=FALSE){
  path=mat3(path)
  count=nrow(path)%/%n
  if(closed){
    ip=c(2:n,1L);im=c(n,seq_len(n-1))
  }else{
    ip=c(2:n,n);im=c(1,seq_len(n-1))
  }
  a=rep((seq_len(count)-1)*n,each=n)
  T=unit(path[a+ip,,drop=FALSE]-path[a+im,,drop=FALSE])
  N=unit(cross(ref,T));B=cross(T,N)
  k=rep((seq_len(count)-1)*n,each=n*m)+rep_len(seq_len(n),count*n*m)
  v=rep(around(m)*pi2,each=n)
  u=if(closed)around(n) else seq01(n)
  w=path[k,,drop=FALSE]+(N*r)[k,,drop=FALSE]*cos(v)+(B*r2)[k,,drop=FALSE]*sin(v)
  col=hex(col)
  if(is.matrix(col)&&nrow(col)==nrow(path))col=col[k,,drop=FALSE]
  grid(n,m,w,col,mat,cbind(rep(u,m),v/pi2),if(closed)3 else 2)
}
pipe <- function(p,r,col,mat,r2=r,ref=Z,n=22,m=12){
  q=curve(cbind(p,r,r2),n)
  tube(q[,1:3],pmax(q[,4],1e-5),col,mat,pmax(q[,5],1e-5),ref=ref,m=m)
}
rods <- function(p,q,r,col,mat,m=10,bevel=TRUE){
  p=mat3(p);q=mat3(q)
  count=max(nrow(p),nrow(q));p=rows(p,count);q=rows(q,count)
  if(bevel){
    f=c(.001,.06,1,1,.06,.001);u=c(0,.001,.023,.977,.999,1)
  }else{ f=c(1,1);u=c(0,1) }
  n=length(u);k=rep(seq_len(count),each=n)
  axis=unit(q-p)
  ref=cbind(as.numeric(abs(axis[,3])>.92),0,as.numeric(abs(axis[,3])<=.92))
  col=hex(col)
  if(is.matrix(col)&&nrow(col)==count)col=col[k,,drop=FALSE]
  tube(mix(p[k,,drop=FALSE],q[k,,drop=FALSE],u),rep_len(r,count)[k]*f,col,mat,ref=ref[k,,drop=FALSE],n=n,m=m)
}
circle <- function(p,r,a) add(cbind(r*cos(a),r*sin(a),0),p)
ring <- function(p,r,width,col,mat,n=96,m=10,r2=width){
  a=pi2*around(n)
  tube(circle(p,r,a),width,col,mat,r2,closed=TRUE,m=m)
}
# Box with independent, flat-shaded faces. Basis columns encode half axes.
block <- function(p,r,col,mat,pitch=0,yaw=0){
  cube=rbind(c(-1,-1,-1),c(1,-1,-1),c(-1,1,-1),c(1,1,-1),c(-1,-1,1),c(1,-1,1),c(-1,1,1),c(1,1,1))
  ix=c(1,2,3,4,5,6,7,8,1,2,5,6,3,4,7,8,1,3,5,7,2,4,6,8)
  q=cube[ix,]*rows(r,24)
  grid(2,2,add(turn(q,pitch,yaw),p),col,mat)
}
# Textures are generated here. Coordinates refer to the moving surface, never to time.
textures <- function(){
  set.seed(16773)
  noise=function(n,oct,decay=.58){
    q=matrix(0,n,n)
    for(k in seq_along(oct)){
      m=oct[k];a=matrix(rnorm(m*m),m,m)
      x=around(n)*m;u=x-floor(x);u=ease(0,1,u)
      j=floor(x)+1;j1=j%%m+1
      b=a[j,]*(1-u)+a[j1,]*u
      q=q+(t(b[,j])*(1-u)+t(b[,j1])*u)*decay^(k-1)
    }
    q
  }
  put=function(i,t)invisible(.Call("rtx",i,t))
  u=matrix(around(512),512,256);v=matrix(rep(around(256),each=512),512,256)
  shaft=cos(pi2*v);phase=u*92-abs(shaft)*7*(.6+.8*u)
  vane=(.018*sin(pi2*phase)+.010*sin(pi2*(phase*1.59+u*2))+.008*rnorm(length(u)))*sin(pi*u)^.5
  ridge=.15*exp(-(shaft/.040)^2)-.065*exp(-((abs(shaft)-.047)/.034)^2)
  put(1,vane+ridge-.055*abs(shaft)^5)
  put(2,noise(512,c(10,31,80,210,512)))
  put(3,noise(512,c(30,56,172,512),.85))
  put(4,noise(512,c(7,17,31,68,130,269),.57))
  put(5,matrix(rnorm(512*512),512,512))
}
