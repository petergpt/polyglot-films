! Camera and sample helpers. Coordinates run from (0,0) to (1920,1080).
module optics
  use iso_c_binding
  implicit none
  real, parameter :: pi=3.14159265359, tau=2*pi
  integer :: nx,ny,framei
  real :: dx,dy,px,py,t
  real, allocatable, target :: screen(:,:,:)
contains
  pure real function sat(x)
    real,intent(in)::x
    sat=min(1.,max(0.,x))
  end function
  pure real function smooth(a,b,x)
    real,intent(in)::a,b,x
    real u
    u=sat((x-a)/(b-a)); smooth=u*u*(3-2*u)
  end function
  pure real function bell(x)
    real,intent(in)::x
    bell=exp(-x*x)
  end function
  pure real function rnd(i,j)
    integer,intent(in)::i,j
    integer n
    n=i*461845907+j*2246822519+11311237
    n=ieor(n,shiftr(n,16))*2146121005
    n=ieor(n,shiftr(n,15))*2221713035
    rnd=real(iand(ieor(n,shiftr(n,16)),16777215))*5.96046448e-8
  end function
  pure real function noise(x,y)
    real,intent(in)::x,y
    integer i,j
    real u,v
    i=floor(x);j=floor(y);u=x-i;v=y-j
    u=u*u*(3-2*u);v=v*v*(3-2*v)
    noise=((1-u)*rnd(i,j)+u*rnd(i+1,j))*(1-v)+v*((1-u)*rnd(i,j+1)+u*rnd(i+1,j+1))
  end function
  pure function mix(a,b,f) result(c)
    real,intent(in)::a(3),b(3),f
    real c(3)
    c=a+f*(b-a)
  end function
  pure function bilerp(a,x,y) result(c)
    real,intent(in)::a(:,0:,0:),x,y
    real c(3),u,v
    integer i,j
    u=max(0.,min(size(a,2)-1.001,x));v=max(0.,min(size(a,3)-1.001,y));i=int(u);j=int(v)
    u=u-i; v=v-j
    c=mix(mix(a(:,i,j),a(:,i+1,j),u),mix(a(:,i,j+1),a(:,i+1,j+1),u),v)
  end function
  pure function cubic(a,b,c,d,f) result(p)
    real,intent(in)::a(2),b(2),c(2),d(2),f
    real p(2),s
    s=1-f
    p=s*s*(s*a+3*f*b)+f*f*(3*s*c+f*d)
  end function
  pure function rot(p,theta) result(q)
    real,intent(in)::p(2),theta
    real q(2)
    q=[cos(theta)*p(1)-sin(theta)*p(2),sin(theta)*p(1)+cos(theta)*p(2)]
  end function
  subroutine boxblur(a,n,m)
    real,intent(inout)::a(:,0:,0:)
    integer,intent(in)::n,m
    integer i,j,w,h
    real s(3),f
    real,allocatable::line(:,:)
    w=size(a,2);h=size(a,3)
    allocate(line(3,0:max(w,h)-1))
    f=1./(2*n+1.)
    do j=0,h-1
      line(:,0:w-1)=a(:,:,j)
      s=(n+1)*line(:,0)
      do i=1,n
        s=s+line(:,min(i,w-1))
      enddo
      do i=0,w-1
        a(:,i,j)=f*s
        s=s+line(:,min(i+n+1,w-1))-line(:,max(0,i-n))
      enddo
    enddo
    f=1./(2*m+1.)
    do i=0,w-1
      line(:,0:h-1)=a(:,i,:)
      s=(m+1)*line(:,0)
      do j=1,m
        s=s+line(:,min(j,h-1))
      enddo
      do j=0,h-1
        a(:,i,j)=f*s
        s=s+line(:,min(j+m+1,h-1))-line(:,max(0,j-m))
      enddo
    enddo
    deallocate(line)
  end subroutine
end module
