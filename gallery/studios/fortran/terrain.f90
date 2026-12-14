module terrain
  use brush
  implicit none
  integer :: nx,nz
  real :: du,xbase,zbase 
  real,allocatable::rel(:,:,:),hit(:,:,:)
  type lens
    real :: x,y,z,f,xoff,hor
  end type
contains
  subroutine landscape(x0,x1,z0,z1,detail)
    real,intent(in)::x0,x1,z0,z1,detail
    xbase=x0;zbase=z0
    du=detail
    nx=2+ceiling((x1-x0)/du)
    nz=2+ceiling((z1-z0)/du)
    allocate(rel(5,nx,nz),hit(6,w,h))
  endsubroutine
  pure function sample_terrain(x,z) result(val)
    real, intent(in)::x,z
    real::val(5),u,v
    integer::i,j
    u=max(1.,min(real(nx-1),(x-xbase)/du+1.))
    v=max(1.,min(real(nz-1),(z-zbase)/du+1.))
    i=int(u);j=int(v)
    u=u-i;v=v-j
    val=mix(mix(rel(:,i,j),rel(:,i+1,j),u),mix(rel(:,i,j+1),rel(:,i+1,j+1),u),v)
  end function
  pure function project(cam,x,y,z)result(p)
    type(lens),intent(in)::cam
    real,intent(in)::x,y,z
    real::p(3),k
    k=cam%f/max(.0001,z-cam%z)
    p=[cam%xoff+(x-cam%x)*k,cam%hor+(cam%y-y)*k,z-cam%z]
  endfunction
  ! Traverse a series of projected height profiles from near to far.
  subroutine march(cam,near,far,increment)
    type(lens),intent(in)::cam
    real,intent(in)::near,far,increment
    integer :: i,j,lim,ia,ib
    real :: u,d,dt,x,z,a,b,yy,prev,inv,xx,zz,h1,h2,kf,f,hd

    kf=cam%f*h;hd=cam%hor*h+.5
    do i=1,w
      u=((i-.5)/h-cam%xoff)/cam%f
      lim=h
      prev=1.e6
      d=max(near,zbase-cam%z)
      dt=0.
      do while (d<far .and. lim>0)
        x=cam%x+d*u;z=cam%z+d
        a=(x-xbase)/du+1.; b=(z-zbase)/du+1.
        ia=int(a);ib=int(b)
        if(ia<1 .or. ib<1 .or. ia>=nx .or. ib>=nz)exit
        a=a-ia; b=b-ib
        h1=mix(rel(1,ia,ib),rel(1,ia+1,ib),a)
        h2=mix(rel(1,ia,ib+1),rel(1,ia+1,ib+1),a)
        yy=hd+(cam%y-mix(h1,h2,b))*kf/d
        if(yy<lim)then
          inv=dt/max(.00001,prev-yy)
          do j=lim,max(1,floor(yy)+1),-1
            f=d-inv*(j-yy)
            if(f>=dep(i,j))cycle
            dep(i,j)=f
            xx=cam%x+f*u
            zz=cam%z+f
            hit(1:2,i,j)=[xx,zz]
          enddo
          lim=min(lim,floor(yy))
        endif
        prev=yy
        dt=max(du*increment,d*px*.52)
        d=d+dt
      enddo
    enddo
    do j=1,h
      do i=1,w
        if(dep(i,j)>far)cycle
        a=max(1.,min(real(nx-1),(hit(1,i,j)-xbase)/du+1.))
        b=max(1.,min(real(nz-1),(hit(2,i,j)-zbase)/du+1.))
        ia=int(a);ib=int(b)
        a=a-ia;b=b-ib
        hit(3:6,i,j)=mix(mix(rel(2:5,ia,ib),rel(2:5,ia+1,ib),a),mix(rel(2:5,ia,ib+1),rel(2:5,ia+1,ib+1),a),b)
      enddo
    enddo
  endsubroutine
end module
