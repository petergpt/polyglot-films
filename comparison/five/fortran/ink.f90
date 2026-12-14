! Small software drawing primitives. All distances refer to a 1920 x 1080 gate.
module ink
  use optics
  implicit none
contains
  subroutine dab(p,rx,ry,c,opacity,add,soft,angle)
    real,intent(in)::p(2),rx,ry,c(3)
    real,intent(in),optional::opacity,soft,angle
    logical,intent(in),optional::add
    integer i,j,l,r,u,d
    real theta,s,cs,op,blur,aa,bx,by,x,y,al,f,w,h,xr,yr
    logical light
    light=.false.;if(present(add))light=add
    op=1.;if(present(opacity))op=opacity
    if(op<=0..or.min(rx,ry)<=0.)return
    blur=0.;if(present(soft))blur=soft
    theta=0.;if(present(angle))theta=angle
    s=sin(theta);cs=cos(theta)
    w=max(.51*dx,rx);h=max(.51*dy,ry)
    bx=sqrt((w*cs)**2+(h*s)**2);by=sqrt((w*s)**2+(h*cs)**2)
    aa=max(blur,.96*max(dx,dy)/min(w,h))
    op=op*(rx/w)*(ry/h)
    l=max(0,floor((p(1)-bx)*px)-1);r=min(nx-1,ceiling((p(1)+bx)*px))
    u=max(0,floor((p(2)-by)*py)-1);d=min(ny-1,ceiling((p(2)+by)*py))
    do j=u,d
      y=(j+.5)*dy-p(2)
      do i=l,r
        x=(i+.5)*dx-p(1)
        xr=(x*cs+y*s)/w;yr=(y*cs-x*s)/h
        f=1.-sqrt(xr*xr+yr*yr)
        al=sat(f/aa+.5*(1.-blur))
        if(blur>.5)al=al*al*(3-2*al)
        if(al<=0.)cycle
        if(light)then
          screen(:,i,j)=screen(:,i,j)+c*(op*al)
        else
          screen(:,i,j)=mix(screen(:,i,j),c,op*al)
        endif
      enddo
    enddo
  end subroutine
  subroutine stroke(a,b,radius,c,opacity,add)
    real,intent(in)::a(2),b(2),radius,c(3)
    real,intent(in),optional::opacity
    logical,intent(in),optional::add
    logical light
    real op,rad,w2,f,vx,vy,al,u,x,y,edge,slope,x0,x1,span,left,right,inv
    integer i,j,l,r,bottom,top
    light=.false.;if(present(add))light=add
    op=1.;if(present(opacity))op=opacity
    if(op<=0..or.radius<=0.)return
    vx=b(1)-a(1);vy=b(2)-a(2);inv=1./max(.001,vx*vx+vy*vy)
    edge=.5*(dx+dy)
    rad=max(radius,.5*edge)
    op=op*(radius/rad)
    w2=(rad+.5*edge)**2
    top=max(0,floor((min(a(2),b(2))-rad-.5*edge)*py))
    bottom=min(ny-1,ceiling((max(a(2),b(2))+rad+.5*edge)*py))
    left=min(a(1),b(1))-rad-edge;right=max(a(1),b(1))+rad+edge
    slope=vx/max(.001,abs(vy))*sign(1.,vy)
    span=(rad+edge)*sqrt(1.+slope*slope)
    if(abs(vy)<.001)span=1.e8
    do j=top,bottom
      y=(j+.5)*dy-a(2);x0=a(1)+y*slope
      l=max(0,floor(max(left,x0-span)*px));r=min(nx-1,ceiling(min(right,x0+span)*px))
      do i=l,r
        x=(i+.5)*dx-a(1);f=sat((x*vx+y*vy)*inv)
        u=(x-vx*f)**2+(y-vy*f)**2
        if(u>w2)cycle
        al=op*sat((rad-sqrt(u))/edge+.5)
        if(light)then
          screen(:,i,j)=screen(:,i,j)+c*al
        else
          screen(:,i,j)=mix(screen(:,i,j),c,al)
        endif
      enddo
    enddo
  end subroutine
  subroutine path(a,b,d,e,ra,rb,c,opacity,add,nseg)
    real,intent(in)::a(2),b(2),d(2),e(2),ra,rb,c(3)
    real,intent(in),optional::opacity
    logical,intent(in),optional::add
    integer,intent(in),optional::nseg
    integer n,k
    real p(2),q(2),u
    n=16;if(present(nseg))n=nseg
    p=a
    do k=1,n
      u=real(k)/n;q=cubic(a,b,d,e,u)
      call stroke(p,q,ra+(rb-ra)*(u-.5/n),c,opacity,add)
      p=q
    enddo
  end subroutine
  subroutine shape(v,c,opacity,add)
    real,intent(in)::v(:,:),c(3)
    real,intent(in),optional::opacity
    logical,intent(in),optional::add
    logical lighting
    real op,y,xx(size(v,2)),x,f,lo,hi,m
    integer n,j,i,k,l,r,a,b,idx,h
    lighting=.false.;if(present(add))lighting=add
    op=1.;if(present(opacity))op=opacity
    if(op<=.0001)return
    n=size(v,2)
    do j=max(0,floor(minval(v(2,:))*py)),min(ny-1,ceiling(maxval(v(2,:))*py))
      y=(j+.5)*dy;a=n;idx=0
      do b=1,n
        if((v(2,a)>y).neqv.(v(2,b)>y))then
          x=(v(1,a)+(v(1,b)-v(1,a))*((y-v(2,a))/(v(2,b)-v(2,a))))*px
          idx=idx+1;k=idx
          do while(k>1)
            if(xx(k-1)<=x)exit
            xx(k)=xx(k-1);k=k-1
          enddo
          xx(k)=x
        endif
        a=b
      enddo
      do k=1,idx-1,2
        lo=xx(k);hi=xx(k+1)
        l=max(0,floor(lo));r=min(nx-1,floor(hi))
        do i=l,r
          m=max(0.,min(hi,i+1.)-max(lo,real(i)))*op
          if(lighting)then
            screen(:,i,j)=screen(:,i,j)+c*m
          else
            screen(:,i,j)=mix(screen(:,i,j),c,m)
          endif
        enddo
      enddo
    enddo
  end subroutine
  subroutine quad(a,b,d,e,c,opacity,add)
    real,intent(in)::a(2),b(2),d(2),e(2),c(3)
    real,intent(in),optional::opacity
    logical,intent(in),optional::add
    call shape(reshape([a,b,d,e],[2,4]),c,opacity,add)
  end subroutine
  subroutine rect(x0,y0,x1,y1,c,opacity,add)
    real,intent(in)::x0,y0,x1,y1,c(3)
    real,intent(in),optional::opacity
    logical,intent(in),optional::add
    call quad([x0,y0],[x1,y0],[x1,y1],[x0,y1],c,opacity,add)
  end subroutine
  subroutine halo(p,r,c,op)
    real,intent(in)::p(2),r,c(3),op
    call dab(p,r,r,c,op,.true.,1.)
  end subroutine
  subroutine diffuse(radius,amount,threshold)
    real,intent(in)::radius,amount,threshold
    integer i,j,ix,iy,w,h,k,l,n
    real,allocatable::tmp(:,:,:)
    real a(3),avg,weight
    w=max(2,(nx+3)/4);h=max(2,(ny+3)/4)
    allocate(tmp(3,0:w-1,0:h-1))
    tmp=0.
    do j=0,ny-1
      iy=j/4
      do i=0,nx-1
        ix=i/4
        a=screen(:,i,j);weight=maxval(a)
        if(weight>threshold)tmp(:,ix,iy)=tmp(:,ix,iy)+a*(1.-threshold/weight)*.0625
      enddo
    enddo
    n=max(1,nint(px*radius*.25))
    call boxblur(tmp,n,n);call boxblur(tmp,n,n)
    do j=0,ny-1
      do i=0,nx-1
        screen(:,i,j)=screen(:,i,j)+amount*bilerp(tmp,i*.25-.375,j*.25-.375)
      enddo
    enddo
    deallocate(tmp)
  end subroutine
  pure function cat(a,b,c,d,s) result(q)
    real,intent(in)::a(:),b(:),c(:),d(:),s
    real q(size(a))
    q=b+.5*s*((c-a)+s*(2.*a-5.*b+4.*c-d+s*(-a+3.*b-3.*c+d)))
  end function
end module
