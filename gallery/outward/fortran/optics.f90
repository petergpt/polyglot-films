module optics
 use brush
 implicit none
 real,parameter :: f=1.46,zglass=.482,bull=.218,sea=-12.37, sunaz=.566, sunup=.099
 real :: t,seconds,dist,ox,oy,eye,hor,yaw,sn,cs,radius,coverage,flash,angle,sx,sy
contains
 ! Cubic motion curve with explicit entrance / exit velocities in lamp-room units per frame.
 real function dolly(k) result(d)
  real,intent(in)::k
  real,parameter::key(*)=[0.,10.,16.,23.,30.,36.,41.,48.,57.,68.,81.,102.,143.]
  real,parameter::z(*)=[.296,.382,.578,.963,1.92,3.39,5.63,9.94,16.64,22.9,26.8,29.76,34.6]
  real,parameter::speed(*)=[.001,.021,.039,.080,.20,.32,.56,.695,.72,.40,.20,.12,.125]
  integer::k0
  real::q,u
  do k0=1,size(key)-1
   if(k<=key(k0+1))exit
  enddo
  q=key(k0+1)-key(k0)
  u=(k-key(k0))/q
  d=mix(z(k0),z(k0+1),smooth(u))+u*(1.-u)*q*((1.-u)*speed(k0)-u*speed(k0+1))
 endfunction
 subroutine position(frame)
  integer,intent(in)::frame
  real::size
  t=real(frame);seconds=t/24.
  dist=zglass+dolly(t)
  yaw=.382*ramp(45.,126.,t)+.144*ramp(81.,154.,t)
  sn=sin(yaw);cs=cos(yaw)
  ox=cx+.033*ramp(22.,46.,t)+.071*ramp(43.,73.,t)-.150*ramp(78.,154.,t)
  oy=.5-.082*ramp(30.,48.,t)-.219*ramp(45.,73.,t)+.062*ramp(91.,147.,t)
  eye=.165*ramp(17.,34.,t)-.744*ramp(32.,50.,t)-3.50*ramp(43.,78.,t)-1.18*ramp(80.,139.,t)
  hor=oy-f*eye/(dist-zglass)
  radius=bull*f/(dist-zglass)
  size=2.28*radius+.009
  coverage=1.
  if(size<1.11)coverage=1.-sq(1.11-max(.89,size))/.44
  if(size<.89)coverage=size
  ! Sweeping optical pulses. The first catches the lens at the end of the reveal.
  angle=(t-44.)*.071-yaw
  flash=exp(-sq(sin(angle)/.215))
  sx=ox+f*tan(yaw-sunaz)
  sy=hor-f*sunup/cos(yaw-sunaz)
 end subroutine
 subroutine records
  integer::i
  ar=16./9.;cx=.5*ar
  write(*,'(a)')'0.5 0.5 1 0'
  do i=1,47
   call position(i)
   write(*,'(4(es20.12e2,1x))') ox/ar,oy,coverage,0.
  enddo
 endsubroutine
 pure function project(x,y,z) result(p)
  real,intent(in)::x,y,z
  real::p(3),q
  p(3)=dist-(sn*x+cs*z);q=f/max(.001,p(3))
  p(1:2)=[ox+q*(cs*x-sn*z),hor+q*(eye-y)]
 endfunction
 pure function polar(az,y,r)result(p)
  real,intent(in)::az,y,r
  real::p(3)
  p=[r*sin(az),y,r*cos(az)]
 endfunction
 subroutine rod(a,b,r,c,o)
  real,intent(in)::a(3),b(3),r,c(3),o
  real::p(3),q(3),z
  p=project(a(1),a(2),a(3))
  q=project(b(1),b(2),b(3))
  z=.5*(p(3)+q(3))
  if(min(p(3),q(3))<.01)return
  call stroke(p(1),p(2),q(1),q(2),f*r/z,c,o,z-r)
 endsubroutine
 subroutine point(a,r,c,o)
  real,intent(in)::a(3),r,c(3),o
  real::p(3),size
  p=project(a(1),a(2),a(3))
  if(p(3)<.01)return
  size=f*r/p(3)
  call dab(p(1),p(2),size,size,c,o,2,p(3)-r)
 endsubroutine
end module
