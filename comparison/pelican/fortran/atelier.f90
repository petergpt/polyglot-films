! A small indexed-mesh studio. World Y points up and positive Z faces the audience.
module atelier
use iso_fortran_env, only:int8,int32,int64,error_unit
use iso_c_binding, only:c_ptr,c_loc,c_int,c_size_t
implicit none
real,parameter :: pi=acos(-1.),tau=2*pi, Xv(3)=[1.,0.,0.],Yv(3)=[0.,1.,0.],Zv(3)=[0.,0.,1.],zero(3)=0.
integer,parameter :: matte=1, down=2, lacquer=3, chrome=4, glass=5, keratin=6, leather=7, distant=8, surf=9, ink=10
integer,parameter :: MAXV=450000, MAXT=900000, SLAB=32, NS=1728
real :: v(3,MAXV), nrm(3,MAXV), rgb(3,MAXV), xy(3,MAXV), shadow(NS,NS)
integer :: tri(3,MAXT), material(MAXV), nf=0,nv=0
real,allocatable::img(:,:,:),depth(:,:)
integer :: iw,ih
real :: t, progress, travel, yaw, focal, camera(3), right(3),up(3),front(3),focus(3),height,light(3),lx(3),ly(3)
real,parameter :: lc(3)=[0.,2.15,0.],lscale=NS/8.8
interface
  function put(fd,buf,count) bind(C,name='write') result(m)
    import c_int,c_ptr,c_size_t
    integer(c_int),value::fd
    type(c_ptr),value::buf
    integer(c_size_t),value::count
    integer(c_size_t)::m
  end function
end interface
contains
pure function cross(a,b) result(c)
real,intent(in)::a(3),b(3)
real::c(3)
c=[a(2)*b(3)-a(3)*b(2), a(3)*b(1)-a(1)*b(3), a(1)*b(2)-a(2)*b(1)]
end function
pure function unit(a) result(b)
real,intent(in)::a(3)
real::b(3)
b=a/sqrt(max(1.e-19,dot_product(a,a)))
end function
pure function mix(a,b,w) result(c)
real,intent(in)::a(3),b(3),w
real::c(3)
c=a+w*(b-a)
end function
pure real function clamp(a)
real,intent(in)::a
clamp=max(0.,min(1.,a))
end function
pure real function smooth(a,b,q)
real,intent(in)::a,b,q
real::x
x=clamp((q-a)/(b-a))
smooth=x*x*(3.-2.*x)
end function
pure real function pulse(a,b,c,d,x)
real,intent(in)::a,b,c,d,x
pulse=smooth(a,b,x)*smooth(d,c,x)
end function
pure real function hash(i)
integer,intent(in)::i
integer(int32)::k
k=ieor(i,ishft(i,-16))*int(z'7feb352d',int32)
k=ieor(k,ishft(k,-15))*int(z'846ca68b',int32)
k=ieor(k,ishft(k,-16))
hash=real(iand(k,16777215))/16777216.
end function
pure function bez(a,b,c,d,f) result(p)
real,intent(in)::a(3),b(3),c(3),d(3),f
real::p(3),q
q=1.-f
p=q**3*a+(3*f*q*q)*b+(3*f*f*q)*c+f**3*d
end function
pure function rz(p,a) result(q)
real,intent(in)::p(3),a
real::q(3)
q=[p(1)*cos(a)-p(2)*sin(a),p(1)*sin(a)+p(2)*cos(a),p(3)]
end function
pure function ry(p,a) result(q)
real,intent(in)::p(3),a
real::q(3)
q=[p(1)*cos(a)-p(3)*sin(a),p(2),p(3)*cos(a)+p(1)*sin(a)]
end function
pure function rx(p,a) result(q)
real,intent(in)::p(3),a
real::q(3)
q=[p(1),p(2)*cos(a)-p(3)*sin(a),p(3)*cos(a)+p(2)*sin(a)]
end function
subroutine prepare(w,h)
integer,intent(in)::w,h
iw=w;ih=h
allocate(img(3,iw,ih),depth(iw,ih))
light=unit([-.68,.48,-.53])
lx=unit(cross(Yv,light));ly=cross(light,lx)
end subroutine
subroutine aim(at,ang,dist,elev,h)
real,intent(in)::at(3),ang,dist,elev,h
focus=at;yaw=ang;height=h
front=[sin(ang)*cos(elev),sin(elev),cos(ang)*cos(elev)]
right=[cos(ang),0.,-sin(ang)]
up=cross(front,right)
camera=focus+dist*front
focal=dist*ih/h
depth=-1.e4; nv=0;nf=0
end subroutine
function project(p) result(q)
real,intent(in)::p(3)
real::q(3),d(3),r
d=p-camera;q(3)=dot_product(d,front)
r=focal/max(.01,-q(3))
q(1)=iw*.5+r*dot_product(d,right)
q(2)=ih*.5-r*dot_product(d,up)
end function
subroutine vertex(p,n,c,m)
real,intent(in)::p(3),n(3),c(3)
integer,intent(in)::m
nv=nv+1
if(nv>MAXV) error stop 'vertex budget'
v(:,nv)=p;nrm(:,nv)=n;rgb(:,nv)=c;material(nv)=m
end subroutine
subroutine patch(base,nx,ny)
integer,intent(in)::base,nx,ny
integer::i,j,k
if(nf+2*nx*ny>MAXT) error stop 'triangle budget'
do j=0,ny-1
  k=base+j*(nx+1)
  do i=1,nx
    k=k+1
    tri(:,nf+1)=[k,k+1,k+nx+1];tri(:,nf+2)=[k+1,k+nx+2,k+nx+1]
    nf=nf+2
  end do
end do
end subroutine
! Smooth open sheets and periodic lofts. Orient the first derivative around the seam.
subroutine grid(p,c,m,side,wrap)
real,intent(in)::p(:,0:,0:),c(:,0:,0:),side
integer,intent(in)::m
logical,intent(in)::wrap
integer::a,b,nx,ny,i,j,k
real::du(3),dv(3),normal(3)
nx=ubound(p,2);ny=ubound(p,3);k=nv
do j=0,ny
 do i=0,nx
   a=max(0,i-1);b=min(nx,i+1)
   if(wrap.and.(i==0.or.i==nx))then
     a=nx-1;b=1
   end if
   du=p(:,b,j)-p(:,a,j)
   dv=p(:,i,min(j+1,ny))-p(:,i,max(j-1,0))
   normal=side*unit(cross(du,dv))
   call vertex(p(:,i,j),normal,c(:,i,j),m)
 end do
end do
call patch(k,nx,ny)
end subroutine
subroutine oval(o,a,b,d,c,m,nx,ny)
real,intent(in)::o(3),a(3),b(3),d(3),c(3)
integer,intent(in)::m,nx,ny
integer::i,j,k
real::u,w,x,y,z,an(3),bn(3),dn(3),sx(0:nx),sz(0:nx)
k=nv
an=a/max(dot_product(a,a),1.e-15);bn=b/max(dot_product(b,b),1.e-15);dn=d/max(dot_product(d,d),1.e-15)
do i=0,nx
 u=tau*i/nx;sx(i)=cos(u);sz(i)=sin(u)
end do
do j=0,ny
 w=pi*(real(j)/ny-.5); y=sin(w)
 do i=0,nx
   x=cos(w)*sx(i);z=cos(w)*sz(i)
   call vertex(o+x*a+y*b+z*d,unit(x*an+y*bn+z*dn),c,m)
 end do
end do
call patch(k,nx,ny)
end subroutine
subroutine ball(o,r,c,m,res)
real,intent(in)::o(3),r,c(3)
integer,intent(in)::res,m
call oval(o,r*Xv,r*Yv,r*Zv,c,m,res,max(3,res/2))
end subroutine
subroutine rod(a,b,r,s,c,m,res)
real,intent(in)::a(3),b(3),r,s,c(3)
integer,intent(in)::res,m
integer::i,j,k
real::e(3),f(3),g(3),h(3),d(3),p(3),u,rr,ss
k=nv;d=b-a;e=unit(d);f=Xv
if(abs(e(1))>.82)f=Yv
f=unit(cross(e,f));g=cross(e,f)
ss=(r-s)/max(.0001,norm2(d))
do j=0,1
 p=a+j*d;rr=r+(s-r)*j
 do i=0,res
   u=tau*i/res;h=cos(u)*f+sin(u)*g
   call vertex(p+rr*h,unit(h+ss*e),c,m)
 end do
end do
call patch(k,res,1)
! Flat caps get separate normals so the highlight stays on the rounded wall.
if(res<7)return
do j=0,1
 p=a+j*d;rr=r+(s-r)*j;k=nv+1
 do i=0,res-1
   u=tau*i/res;h=cos(u)*f+sin(u)*g
   call vertex(p+rr*h,(2*j-1)*e,c,m)
   if(i>1)then
     nf=nf+1;tri(:,nf)=[k,nv-1,nv]
   end if
 end do
end do
end subroutine
subroutine ring(o,ax,ay,r,w,c,m,nx,ny)
real,intent(in)::o(3),ax(3),ay(3),r,w,c(3)
integer,intent(in)::m,nx,ny
real::e(3),d(3),nor(3),u,a
integer::i,j,k
k=nv; e=unit(cross(ax,ay))
do j=0,ny
 a=tau*j/ny;d=cos(a)*ax+sin(a)*ay
 do i=0,nx
   u=tau*i/nx;nor=cos(u)*d+sin(u)*e
   call vertex(o+r*d+w*nor,nor,c,m)
 end do
end do
call patch(k,nx,ny)
end subroutine
subroutine tube(a,b,c,d,r,s,col,m,nx,ny)
real,intent(in)::a(3),b(3),c(3),d(3),r,s,col(3)
integer,intent(in)::m,nx,ny
integer::i,j,k
real::e(3),f(3),g(3),p(3),normal(3),u,w
k=nv;f=Zv
if(abs(unit_z(b-a))>.8)f=Yv
do j=0,ny
 w=real(j)/ny;p=bez(a,b,c,d,w)
 e=unit(bez(a,b,c,d,w+.001)-bez(a,b,c,d,w-.001))
 g=unit(cross(f,e));f=cross(e,g)
 do i=0,nx
   u=tau*i/nx; normal=cos(u)*g+sin(u)*f
   call vertex(p+(r+w*(s-r))*normal,normal,col,m)
 end do
end do
call patch(k,nx,ny)
end subroutine
pure real function unit_z(a)
real,intent(in)::a(3)
unit_z=a(3)/max(.00001,norm2(a))
end function
! Orthographic sun pass. All surfaces use the same light-space depth.
subroutine lightmap()
integer::i,x,y,x0,x1,y0,y1
real::p(3),a(3),b(3),c(3),e(3),f(3),dx,dy,s,z,xl,xh,q
shadow=-1.e4
do i=1,nv
 p=v(:,i)-lc
 xy(:,i)=[NS*.5+lscale*dot_product(lx,p),NS*.5+lscale*dot_product(ly,p),dot_product(light,p)]
end do
do i=1,nf
  a=xy(:,tri(1,i));b=xy(:,tri(2,i));c=xy(:,tri(3,i))
  if(a(2)>b(2))then
    p=a;a=b;b=p
  end if
  if(b(2)>c(2))then
    p=b;b=c;c=p
  end if
  if(a(2)>b(2))then
    p=a;a=b;b=p
  end if
  y0=max(1,ceiling(a(2)));y1=min(NS,ceiling(c(2))-1)
  if(y1<y0)cycle
  e=b-a;f=c-a
  s=e(1)*f(2)-e(2)*f(1)
  if(abs(s)<1.e-8)cycle
  dx=(e(3)*f(2)-f(3)*e(2))/s;dy=(e(1)*f(3)-f(1)*e(3))/s
  q=f(1)/max(1.e-8,f(2))
  do y=y0,y1
    xl=a(1)+(y-a(2))*q
    if(y<b(2))then
      xh=a(1)+(y-a(2))*e(1)/max(1.e-8,e(2))
    else
      xh=b(1)+(y-b(2))*(c(1)-b(1))/max(1.e-8,c(2)-b(2))
    end if
    x0=max(1,ceiling(min(xl,xh)));x1=min(NS,floor(max(xl,xh)))
    z=a(3)+(y-a(2))*dy+(x0-a(1))*dx
    do x=x0,x1
      shadow(x,y)=max(shadow(x,y),z);z=z+dx
    end do
  end do
end do
end subroutine
pure real function lit(p,bias) result(f)
real,intent(in)::p(3),bias
real::q(3),z,u,w,a,b
integer::x,y
q=p-lc
u=NS*.5+lscale*dot_product(lx,q);w=NS*.5+lscale*dot_product(ly,q)
x=int(u);y=int(w)
f=1.
if(x<1.or.x>=NS.or.y<1.or.y>=NS)return
z=dot_product(light,q)+bias
a=merge(1.,0.,shadow(x,y)<=z)*(x+1-u)+merge(1.,0.,shadow(x+1,y)<=z)*(u-x)
b=merge(1.,0.,shadow(x,y+1)<=z)*(x+1-u)+merge(1.,0.,shadow(x+1,y+1)<=z)*(u-x)
f=a*(y+1-w)+b*(w-y)
end function
subroutine shade(firstv)
integer,intent(in)::firstv
integer::i,m
real::p(3),nn(3),ee(3),r(3),base(3),col(3),sun,side,rim,dd,spec,vh,env,glare,cast,fres,glaze,edge,drop
do i=firstv,nv
 p=v(:,i);m=material(i);xy(:,i)=project(p)
 if(m==distant)cycle
 nn=nrm(:,i);ee=unit(camera-p)
 if(dot_product(nn,ee)<0..and.(m==surf))nn=-nn
 base=rgb(:,i)
 dd=dot_product(nn,light);vh=clamp(dot_product(nn,ee))
 cast=1.
 if(m/=surf)then
  cast=lit(p+.006*nn,.008)
  if(m==down.or.m==keratin)then
    cast=.2*(cast+lit(p+.010*nn+.018*lx,.010)+lit(p+.010*nn-.018*lx,.010)+lit(p+.010*nn+.018*ly,.010)+lit(p+.010*nn-.018*ly,.010))
    if(m==down)cast=.26+.74*cast
  end if
 end if
 sun=clamp((dd+.19)/1.19)*cast
 side=clamp(dot_product(nn,[.66,.49,.51]))
 fres=(1.-vh)**3
 rim=(.3+.7*cast)*fres*(.23+.77*clamp(dd+.65))
 r=2.*vh*nn-ee
 spec=max(0.,dot_product(r,light))
 env=smooth(-.13,.33,r(2))
 glare=smooth(.27,.62,r(2))*(1.-smooth(.72,.88,r(2)))
 edge=max(0.,dot_product(r,unit([.9,.6,.5])))
 drop=smooth(.05,.68,p(2))
 col=base*([.565,.59,.66]+[.13,.14,.13]*nn(2)+side*[.265,.233,.145]+[.59,.42,.235]*sun+&
   [.20,.095,.02]*max(0.,-nn(2)))*(.87+.13*drop)
 select case(m)
 case(down)
   col=col+base*([.108,.093,.074]+.034*nn(2)) +rim*[141.,93.,53.]+(1.-vh)**6*[29.,20.,10.]+(side**6)*[6.,5.,3.]
 case(lacquer,leather,keratin,glass,ink)
   glaze=1.
   if(m==leather)glaze=.27
   if(m==keratin)then
     glaze=.50
     col=col+base*[.18,.158,.095]
   end if
   if(m==ink)glaze=.14
   if(m==glass)glaze=1.35
   if(m==lacquer)col=col+base*.119
   col=col+glaze*(rim*[95.,67.,50.]+(env*.22+glare*.45)*[42.,56.,69.]+&
    (spec**38*1.8+spec**6*.24)*cast*[255.,207.,130.]+edge**52*[140.,167.,200.])
 case(chrome)
   col=base*mix([.78,.48,.23],[.65,.83,.97],smooth(-.04,.13,r(2)))
   col=col*(.42+.33*env+glare*.47+.20*cast-.31*exp(-65.*(r(2)+.13)**2))&
     +[255.,226.,164.]*(spec**12*cast*1.4+rim*.28+.49*edge**18)
 case(surf)
   col=base*(.82+.18*abs(dd))+[51.,31.,13.]*fres
 case default
   col=col+rim*[35.,24.,11.]
 end select
 rgb(:,i)=col
end do
end subroutine
! Bin triangles into narrow horizontal bands. Four independent samples per output pixel.
subroutine paint(startv,startf)
integer,intent(in)::startv,startf
integer::i,j,k,l,x,y,i0,i1,j0,j1,nsb,ix,iy,blk,h0,xx,yy,off,ia,ib,ic,ymin,ymax
integer,allocatable::bin(:),count(:),offset(:)
real,allocatable::zbuf(:,:),buf(:,:,:)
real::a(3),b(3),c(3),e(3),f(3),u,x0,x1,dx,dy,s,za,z,qh,qb,qc,dcx(3),dcy(3),diff(3),new(3),ca(3),cb(3),cc(3),bz
call shade(startv+1)
nsb=(ih+SLAB-1)/SLAB
allocate(count(nsb),offset(nsb+1))
count=0
do i=startv+1,nv
 xy(1:2,i)=xy(1:2,i)*2.+.5
end do
do k=1,2
 do i=startf+1,nf
   ia=tri(1,i);ib=tri(2,i);ic=tri(3,i)
   if(max(xy(1,ia),xy(1,ib),xy(1,ic))<1..or.min(xy(1,ia),xy(1,ib),xy(1,ic))>2.*iw)cycle
   j0=max(1,ceiling(min(xy(2,ia),xy(2,ib),xy(2,ic))))
   j1=min(2*ih,ceiling(max(xy(2,ia),xy(2,ib),xy(2,ic)))-1)
   if(j1<j0)cycle
   do j=(j0-1)/(2*SLAB)+1,(j1-1)/(2*SLAB)+1
     count(j)=count(j)+1
     if(k==2)bin(offset(j)+count(j))=i
   end do
 end do
 if(k==1)then
   offset(1)=0
   do j=1,nsb
     offset(j+1)=offset(j)+count(j)
   end do
   allocate(bin(offset(nsb+1)));count=0
 end if
end do
allocate(zbuf(2*iw,2*SLAB),buf(3,2*iw,2*SLAB))
do blk=1,nsb
 if(count(blk)==0)cycle
 off=(blk-1)*SLAB*2
 h0=min(2*ih-off,SLAB*2)
 zbuf=-1.e4
 ymin=2*iw;ymax=1
 do l=offset(blk)+1,offset(blk+1)
   i=bin(l)
   ia=tri(1,i);ib=tri(2,i);ic=tri(3,i)
   if(xy(2,ia)>xy(2,ib))then
     ix=ia;ia=ib;ib=ix
   end if
   if(xy(2,ib)>xy(2,ic))then
     ix=ib;ib=ic;ic=ix
   end if
   if(xy(2,ia)>xy(2,ib))then
     ix=ia;ia=ib;ib=ix
   end if
   a=xy(:,ia);b=xy(:,ib);c=xy(:,ic)
   j0=max(off+1,ceiling(a(2)));j1=min(off+h0,ceiling(c(2))-1)
   e=b-a;f=c-a
   s=e(1)*f(2)-e(2)*f(1)
   if(abs(s)<1.e-9)cycle
   s=1./s
   dx=(e(3)*f(2)-f(3)*e(2))*s;dy=(e(1)*f(3)-f(1)*e(3))*s
   ca=rgb(:,ia);cb=rgb(:,ib)-ca;cc=rgb(:,ic)-ca
   dcx=(cb*f(2)-cc*e(2))*s;dcy=(cc*e(1)-cb*f(1))*s
   qh=f(1)/max(1.e-8,f(2));qb=e(1)/max(1.e-8,e(2));qc=(c(1)-b(1))/max(1.e-8,c(2)-b(2))
   do y=j0,j1
     u=y-a(2)
     x0=a(1)+u*qh
     x1=merge(a(1)+u*qb,b(1)+(y-b(2))*qc,y<b(2))
     i0=max(1,ceiling(min(x0,x1)));i1=min(2*iw,ceiling(max(x0,x1))-1)
     if(i1<i0)cycle
     ymin=min(ymin,i0);ymax=max(ymax,i1)
     za=a(3)+u*dy
     diff=ca+u*dcy;yy=y-off
     do x=i0,i1
       z=za+(x-a(1))*dx
       if(z>zbuf(x,yy))then
         zbuf(x,yy)=z
         buf(:,x,yy)=diff+(x-a(1))*dcx
       end if
     end do
   end do
 end do
 do y=1,h0/2
  j=y+off/2
  do x=(ymin+1)/2,(ymax+1)/2
    ix=2*x-1;iy=2*y-1
    bz=depth(x,j)
    z=max(zbuf(ix,iy),zbuf(ix+1,iy),zbuf(ix,iy+1),zbuf(ix+1,iy+1))
    if(z<=bz)cycle
    new=0.
    do yy=iy,iy+1
     do xx=ix,ix+1
       if(zbuf(xx,yy)>bz)then
         new=new+buf(:,xx,yy)
       else
         new=new+img(:,x,j)
       end if
     end do
    end do
    img(:,x,j)=new*.25;depth(x,j)=z
  end do
 end do
end do
deallocate(bin,count,offset,zbuf,buf)
nv=startv;nf=startf
end subroutine
! Gentle optical softness in the distance with a sliding row cache.
subroutine distance_focus()
real,allocatable::buf(:,:,:)
real::v(3),a,k,spread
integer::x,y,j,r,rows,h,i,p1,p2,p3,p4,p5,ix
r=max(1,nint(.00089*ih));rows=4*r+1
allocate(buf(3,iw,rows))
spread=clamp((ih*.00183)**2)
h=min(ih,nint(ih*.81))
do j=1,h+2*r
 ix=min(j,ih)
 i=1+mod(j-1,rows)
 do x=1,iw
   buf(:,x,i)=.36*img(:,x,ix)+.24*(img(:,max(1,x-r),ix)+img(:,min(iw,x+r),ix))+.08*(img(:,max(1,x-2*r),ix)+img(:,min(iw,x+2*r),ix))
 end do
 y=j-2*r
 if(y<=0)cycle
 p1=1+mod(max(0,y-1-2*r),rows);p2=1+mod(max(0,y-1-r),rows)
 p3=1+mod(y-1,rows);p4=1+mod(y-1+r,rows);p5=i
 k=spread*smooth(.81,.62,real(y)/ih)
 do x=1,iw
  a=merge(k*.41,k,depth(x,y)>-16.)
  v=.36*buf(:,x,p3)+.24*(buf(:,x,p2)+buf(:,x,p4))+.08*(buf(:,x,p1)+buf(:,x,p5))
  img(:,x,y)=mix(img(:,x,y),v,a)
 end do
end do
deallocate(buf)
end subroutine
pure real function valley(a,b,r)result(o)
real,intent(in)::a,b,r
real::x,y
x=a/r;y=b/r
o=clamp(x+y-.13)*clamp(1.49-.22*max(x,y))
if(x<-.8.or.y<-.8)o=clamp(max(x,y)-.43)*clamp(1.2-.28*max(x,y))
end function
real function recess(x,y,z,k,s)result(o)
integer,intent(in)::x,y,k
real,intent(in)::z,s
integer::h
real::r
h=max(1,nint(k*.707))
r=k*s
o=.25*(valley(depth(x-k,y)-z,depth(x+k,y)-z,r)+valley(depth(x,y-k)-z,depth(x,y+k)-z,r)+&
 valley(depth(x-h,y-h)-z,depth(x+h,y+h)-z,r)+valley(depth(x-h,y+h)-z,depth(x+h,y-h)-z,r))
end function
subroutine emit()
integer(int8),allocatable,target::row(:)
integer::x,y,k,h,q
integer(c_size_t)::total,sent,n
real::col(3),grain,fall,u,w,ao,z,d
allocate(row(3*iw))
h=max(1,nint(.013*ih));k=max(1,nint(.0039*ih));q=max(1,nint(.0013*ih))
d=height/ih
do y=1,ih
 w=real(y)/ih-.5
 do x=1,iw
   col=img(:,x,y)
   z=depth(x,y)
   if(z>-12.9.and.z<-6..and.x>h.and.x<=iw-h.and.y>h.and.y<=ih-h)then
     ao=.19*recess(x,y,z,h,d)+.17*recess(x,y,z,k,d)+.12*recess(x,y,z,q,d)
     col=col*(1.-ao*[1.,1.08,1.12])
   end if
   u=real(x)/iw-.5
   fall=1.-.38*(u*u+w*w)**2
   grain=(hash(x+5003*y)-.5)*3.0
   col=col*fall+grain
   ! Soft shoulder, to retain the colour of bright sunlit surfaces.
   col=col-max(0.,col-222.)**2/(33.+max(0.,col-222.))
   row(3*x-2:3*x)=int(nint(max(0.,min(255.,col))),int8)
 end do
 total=3*iw;sent=0
 do while(sent<total)
   n=put(1,c_loc(row(sent+1)),total-sent)
   if(n<=0)error stop 'short write'
   sent=sent+n
 end do
end do
deallocate(row)
end subroutine
end module atelier
