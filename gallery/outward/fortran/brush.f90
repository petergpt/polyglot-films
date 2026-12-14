! Atmospheric painting tools. All linear distances on the picture plane are in frame heights.
module brush
  use iso_fortran_env, only: int8,int64
  implicit none
  integer, parameter :: N=512, mask=N-1
  real, parameter :: pi=acos(-1.),tau=2.*pi,black(3)=[0.,0.,0.],white(3)=[1.,1.,1.]
  integer :: w,h
  real :: ar,px,cx
  real :: table(0:N,0:N), seeds(0:65535)
  real, allocatable :: pic(:,:,:),dep(:,:)
  integer(int8),allocatable :: rgb(:,:,:)
  real :: bloom, vignette,grain
  type channel
    real, allocatable :: p(:,:,:)
  end type
  type(channel) :: mip(8)
  interface
    function write_bytes(fd,p,len) bind(c,name="write") result(amt)
      use iso_c_binding
      integer(c_int),value :: fd
      integer(c_int8_t),dimension(*) :: p
      integer(c_size_t),value :: len
      integer(c_intptr_t) :: amt
    end function
  end interface
contains
  subroutine prepare(iw,ih)
    integer, intent(in) :: iw,ih
    integer(int64):: state
    integer :: i,j,ni,nj
    w=iw; h=ih; ar=real(w)/h; cx=.5*ar; px=1./h
    allocate(pic(3,w,h),dep(w,h),rgb(4,w,h))
    ni=w;nj=h
    do i=1,size(mip)
      ni=(ni+1)/2;nj=(nj+1)/2
      allocate(mip(i)%p(3,ni,nj))
    enddo
    state=65433
    do i=0,65535
      state=modulo(48271_int64*state,2147483647_int64)
      seeds(i)=real(state)/2147483647.
    enddo
    do j=0,N-1
      do i=0,N-1
        state=modulo(48271_int64*state,2147483647_int64)
        table(i,j)=real(state)/2147483647.
      end do
    end do
    table(N,:N-1)=table(0,:N-1);table(:,N)=table(:,0)
  end subroutine
  subroutine clear
    dep=1.e7; pic=0.; rgb(4,:,:)=-1_int8
    bloom=.48;vignette=.20;grain=.007
  end subroutine
  pure real function rnd(i)
    integer,intent(in) :: i
    rnd=seeds(iand(i,65535))
  end function
  pure elemental real function fract(x)
    real,intent(in) :: x
    fract=x-floor(x)
  end function
  pure elemental real function sat(x)
    real,intent(in) :: x
    sat=max(0.,min(1.,x))
  end function
  pure elemental real function smooth(x)
    real,intent(in) :: x
    smooth=x*x*(3.-2.*x)
  end function
  pure elemental real function ramp(a,b,x)
    real,intent(in) :: a,b,x
    ramp=smooth(sat((x-a)/(b-a)))
  end function
  pure elemental real function mix(a,b,t)
    real,intent(in) :: a,b,t
    mix=a+(b-a)*t
  end function
  pure elemental real function sq(x)
    real,intent(in) :: x
    sq=x*x
  end function
  pure real function noise(x,y)
    real,intent(in) :: x,y
    real :: a,b
    integer::i,j
    i=floor(x);j=floor(y)
    a=smooth(x-i);b=smooth(y-j)
    i=iand(i,mask);j=iand(j,mask)
    noise=mix(mix(table(i,j),table(i+1,j),a),mix(table(i,j+1),table(i+1,j+1),a),b)
  end function
  pure real function n3(x,y,z)
    real,intent(in) :: x,y,z
    integer :: k
    real :: a,b
    k=floor(z);a=x+47*k;b=y+71*k
    n3=mix(noise(a,b),noise(a+47.,b+71.),smooth(z-k))
  end function
  pure real function fbm(x,y)
    real,intent(in) :: x,y
    real :: a,b,c,d
    a=x*1.68+y*1.24;b=-x*1.24+y*1.68
    c=a*1.68+b*1.24;d=-a*1.24+b*1.68
    fbm=.52*noise(x,y)+.262*noise(a,b)+.134*noise(c,d)+.06*noise(c*1.68+d*1.24,d*1.68-c*1.24)+.024*noise(c*4.18,d*4.18)
  endfunction
  pure real function fb3(x,y)
    real,intent(in) :: x,y
    fb3=.56*noise(x,y)+.286*noise(x*1.73+y*1.12,y*1.73-x*1.12)+.154*noise(4.19*x,4.19*y)
  endfunction
  pure real function ridge(x,y)
    real,intent(in) :: x,y
    real :: a,b,c,d
    a=x*1.68+y*1.24;b=-x*1.24+y*1.68
    c=a*1.68+b*1.24;d=-a*1.24+b*1.68
    ridge=.5-abs(noise(x,y)-.5)*.54-abs(noise(a,b)-.5)*.263-abs(noise(c,d)-.5)*.136-abs(noise(c*1.68+d*1.24,d*1.68-c*1.24)-.5)*.061
  end function
  pure function unit(v) result(u)
    real,intent(in)::v(3)
    real::u(3)
    u=v/sqrt(dot_product(v,v)+1.e-20)
  end function
  pure function cross(a,b)result(v)
    real,intent(in)::a(3),b(3)
    real::v(3)
    v=[a(2)*b(3)-a(3)*b(2),a(3)*b(1)-a(1)*b(3),a(1)*b(2)-a(2)*b(1)]
  end function
  pure real function gauss(x,y)
    real,intent(in)::x,y
    gauss=exp(-x*x-y*y)
  end function
  ! A compact, smoothly filtered disc. Positive opacity is paint, negative is emitted radiance.
  subroutine dab(x,y,rx,ry,c,opacity,mode,z)
    real,intent(in) :: x,y,rx,ry,c(3),opacity
    integer,intent(in), optional :: mode
    real,intent(in),optional :: z
    integer :: i,j,i0,i1,j0,j1,shape
    real :: dx,dy,rr,blur,kx,ky,intensity,xx,yy,a,b,q,depth
    if(x+rx<0. .or. x-rx>ar .or. y+ry<0. .or. y-ry>1.)return
    shape=0; if(present(mode))shape=mode
    depth=0.;if(present(z))depth=z
    kx=max(rx*h,.68);ky=max(ry*h,.68)
    xx=x*h+.5;yy=y*h+.5
    i0=max(1,int(xx-kx));i1=min(w,int(xx+kx+1))
    j0=max(1,int(yy-ky));j1=min(h,int(yy+ky+1))
    intensity=abs(opacity)*rx*h*ry*h/(kx*ky); blur=.50*min(kx,ky)
    do j=j0,j1
      dy=(j-yy)/ky
      do i=i0,i1
        if(dep(i,j)<depth) cycle
        dx=(i-xx)/kx
        rr=1.-dx*dx-dy*dy
        if(rr<=0) cycle
        select case(shape)
        case(1)
          q=rr*rr*rr
        case(2)
          q=min(1.,rr*blur)
        case(3)
          q=rr
        case default
          q=rr*rr
        end select
        a=q*intensity
        b=0.;if(opacity>0.)b=min(a,1.)
        pic(:,i,j)=pic(:,i,j)*(1.-b)+a*c
      enddo
    enddo
  end subroutine
  subroutine stroke(x0,y0,x1,y1,r,c,opacity,z)
    real,intent(in)::x0,y0,x1,y1,r,c(3),opacity
    real,intent(in),optional::z
    real::x,y,u,v,dx,dy,l,t,d,a,b,rr,depth,slope,rim,mid
    integer::i,j,ja,jb,ia,ib,lo,hi
    depth=0.;if(present(z))depth=z
    rr=r*h+.57
    x=x0*h+.5;y=y0*h+.5
    dx=(x1-x0)*h;dy=(y1-y0)*h;l=1./max(.0001,dx*dx+dy*dy)
    ia=max(1,int(min(x,x+dx)-rr));ib=min(w,int(max(x,x+dx)+rr))
    ja=max(1,int(min(y,y+dy)-rr));jb=min(h,int(max(y,y+dy)+rr))
    slope=0.;rim=0.
    if(abs(dy)>1.)then
      slope=dx/dy
      rim=rr*sqrt(1.+slope*slope)+1.
    endif
    do j=ja,jb
      v=j-y
      lo=ia;hi=ib
      if(abs(dy)>1.)then
        mid=x+v*slope
        lo=max(ia,int(mid-rim));hi=min(ib,int(mid+rim))
      endif
      do i=lo,hi
        if(dep(i,j)<depth) cycle
        u=i-x;t=sat((u*dx+v*dy)*l)
        d=sqrt(sq(u-t*dx)+sq(v-t*dy))
        a=min(1.,2.*r*h)*sat(rr-d)*abs(opacity)
        b=0.;if(opacity>0.)b=a
        pic(:,i,j)=pic(:,i,j)*(1.-b)+a*c
      enddo
    enddo
  end subroutine
  subroutine reduce(base,small,clip)
    real,intent(in)::base(:,:,:)
    real,intent(out)::small(:,:,:)
    logical,intent(in)::clip
    integer::i,j,u,v
    real::c(3)
    do j=1,size(small,3)
      v=min(2*j,size(base,3))
      do i=1,size(small,2)
        u=min(2*i,size(base,2))
        c=.25*(base(:,u,v)+base(:,2*i-1,v)+base(:,u,2*j-1)+base(:,2*i-1,2*j-1))
        if(clip)c=c*ramp(.53,1.23,maxval(c))*min(1.,3./max(.001,maxval(c)))
        small(:,i,j)=c
      enddo
    enddo
  end subroutine
  subroutine spread(base,small,a)
    real,intent(inout)::base(:,:,:)
    real,intent(in)::small(:,:,:),a
    integer::i,j,u,v,u1,v1
    real::c(3)
    do j=1,size(base,3)
      v=(j+1)/2;v1=min(size(small,3),max(1,v+2*mod(j+1,2)-1))
      do i=1,size(base,2)
        u=(i+1)/2;u1=min(size(small,2),max(1,u+2*mod(i+1,2)-1))
        c=9.*small(:,u,v)+3.*(small(:,u1,v)+small(:,u,v1))+small(:,u1,v1)
        base(:,i,j)=base(:,i,j)+c*(a/16.)
      enddo
    enddo
  endsubroutine
  subroutine print_frame(frame)
    use iso_c_binding,only:c_intptr_t
    integer,intent(in)::frame
    integer::i,j,m,k
    integer(c_intptr_t)::offset,amount,nb
    real::c(3),over(3),dx,dy,light
    integer::b(3)
    m=min(size(mip),max(2,nint(log(real(h))/.69314718)-2))
    if(bloom>0) then
      call reduce(pic,mip(1)%p,.true.)
      do i=2,m
        call reduce(mip(i-1)%p,mip(i)%p,.false.)
      enddo
      do i=m,2,-1
        call spread(mip(i-1)%p,mip(i)%p,1.01)
      enddo
      call spread(pic,mip(1)%p,bloom/m)
    endif
    do j=1,h
      dy=(j-.5)*px-.50
      do i=1,w
        dx=((i-.5)/w-.5)
        light=1.-vignette*(dx*dx+dy*dy)
        c=max(0.,pic(:,i,j))*light
        over=max(c-.76,0.)
        c=min(c,.76)+(.24*over)/(.24+over)
        c=c+grain*(table(iand(i+frame*47,mask),iand(j+frame*37,mask))-.5)
        b=max(0,min(255,int(255.*c+.5)))
        where(b>127)b=b-256
        rgb(1:3,i,j)=int(b,int8)
      enddo
    enddo
    ! POSIX stdout supports both regular files and pipes, including short writes.
    offset=0;nb=4_int64*w*h
    do while(offset<nb)
      i=1+int(mod(offset/4,w*1_int64));j=1+int(offset/(4*w));k=1+int(mod(offset,4_int64))
      amount=write_bytes(1,rgb(k,i,j),nb-offset)
      if(amount<=0) error stop 'RGBA stream unavailable'
      offset=offset+amount
    enddo
  endsubroutine
end module
