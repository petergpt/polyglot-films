module express
use atelier
implicit none
real,parameter :: red(3)=[233.,23.,21.],rouge(3)=[180.,12.,19.],brass(3)=[245.,171.,66.],steel(3)=[208.,225.,237.],&
 coal(3)=[22.,26.,40.],cream(3)=[248.,223.,165.],saddle(3)=[132.,48.,22.],ochre(3)=[246.,146.,39.],&
 skin(3)=[251.,117.,37.],coral(3)=[224.,55.,27.],pale(3)=[255.,207.,88.],white(3)=[248.,246.,235.],&
 pearl(3)=[224.,228.,230.],indigo(3)=[36.,41.,62.],blue(3)=[58.,74.,99.],aqua(3)=[17.,162.,164.]
real,parameter :: wr=.79, rear(3)=[-1.35,wr,0.],wheel(3)=[1.31,wr,0.],axle(3)=[-.02,.746,0.],&
 saddlepin(3)=[-.49,1.727,0.],stem(3)=[.89,1.54,0.], gear=.212127163, sprocket=.137258752, crank=.337
real::phase,spin,bob,burst,ruffle,fold,chin,jerk,swing,bank,pitch,flap,hpitch,hyaw,beak,eyeopen,glance,head(3),hub(3)
contains
subroutine choreograph()
real::a,drift,dip
progress=t/6.
burst=pulse(2.82,3.25,3.57,4.62,t)
ruffle=pulse(2.90,3.33,3.93,5.18,t)
flap=pulse(3.01,3.68,4.08,5.00,t)
fold=pulse(3.17,3.84,4.16,4.88,t)
chin=smooth(4.34,5.20,t)
jerk=burst*sin((t-3.)*7.8)
! Chain travel ties together both sprockets. A mild hesitation during the gust.
travel=3.48*t-.24*smooth(3.00,4.28,t)+.13*smooth(4.7,6.4,t)
spin=-travel/wr
phase=.48+spin*sprocket/gear
bob=.018*cos(2*phase-.55)-.048*burst+.036*jerk
bank=.041*sin(phase)+.124*jerk-.073*flap
pitch=.026*sin(phase*2.)+.09*burst-.032*flap
swing=.03*sin(phase-.5)-.249*burst+.098*jerk
hub=[-.50-.055*sin(2*phase),2.286+bob,.021*sin(phase)]
head=[.35+swing+.035*sin(t*3.)+.08*chin,3.667+.034*cos(2*phase-1.)+.025*cos(3*t)-.069*burst+.036*jerk+.097*chin+.020*flap,.025*sin(phase)+.14*jerk]
hpitch=-.101+.036*cos(2*phase+.7)-.055*sin(2.3*t)+.162*burst-.095*jerk+.215*chin
hyaw=.135*cos(1.78*t+.34)+.075-.09*chin+.15*burst
beak=-.014+.009*(.5+.5*sin(2.*phase))+.205*pulse(2.98,3.29,3.48,4.08,t)+.066*pulse(4.65,4.81,4.86,5.08,t)
eyeopen=1.-.98*max(pulse(.69,.76,.80,.91,t),pulse(2.10,2.19,2.22,2.31,t),pulse(3.04,3.13,3.17,3.26,t),pulse(4.50,4.58,4.64,4.77,t))
glance=.035+.023*smooth(.86,1.12,t)-.108*pulse(2.49,2.73,3.60,4.2,t)
a=.455-.418*smooth(.06,5.66,t)+.11*flap
drift=.124+.06*sin(t*.72)+.008*cos(phase)
dip=2.109+.045*chin-.026*burst+.048*flap
call aim([drift,dip,0.],a,10.1+.56*smooth(.15,4.,t),.050+.027*sin(.7*t+.3),4.682+.26*flap+.04*chin)
end subroutine
subroutine guard(o,start,finish)
real,intent(in)::o(3),start,finish
real::p(3,0:10,0:88),c(3,0:10,0:88),a,h(3),theta
integer::i,j
do j=0,88
 a=start+(finish-start)*j/88.
 h=[cos(a),sin(a),0.]
 do i=0,10
   theta=pi*(i/10.-.50)
   p(:,i,j)=o+(.810+.052*cos(theta))*h+.074*sin(theta)*Zv
   c(:,i,j)=merge(brass,red,i==1.or.i==9)
 end do
end do
call grid(p,c,lacquer,-1.,.false.)
do i=1,2
 a=start+(finish-start)*(i-.5)/2.
 h=[cos(a),sin(a),0.]
 call rod(o+.08*Zv,o+.815*h+.074*Zv,.010,.009,steel,chrome,8)
end do
end subroutine
subroutine wheelset(o)
real,intent(in)::o(3)
real::u,h(3),f(3),a(3),b(3),s
integer::i,j
call ring(o,Xv,Yv,.726,.064,coal,ink,22,176)
call ring(o,Xv,Yv,.720,.065,cream,matte,16,160)
do j=-1,1,2
 s=real(j)
 call ring(o+s*.060*Zv,Xv,Yv,.722,.009,cream,matte,8,168)
 call ring(o+s*.049*Zv,Xv,Yv,.688,.013,cream,matte,8,168)
 call ring(o+s*.037*Zv,Xv,Yv,.669,.020,steel,chrome,12,164)
 call ring(o+s*.042*Zv,Xv,Yv,.652,.008,brass,chrome,8,160)
 call rod(o+.055*s*Zv,o+.075*s*Zv,.087,.086,steel,chrome,20)
 call rod(o+.108*s*Zv,o+.157*s*Zv,.043,.035,brass,chrome,12)
 call ball(o+.151*s*Zv,.028,steel,chrome,12)
end do
call rod(o-.107*Zv,o+.107*Zv,.057,.057,steel,chrome,20)
do i=0,13
 u=tau*i/14.+spin; s=merge(-1.,1.,mod(i,2)==0)
 h=[cos(u),sin(u),0.];f=[cos(u-.85*s),sin(u-.85*s),0.]
 a=o+.073*f+.067*s*Zv;b=o+.655*h+.022*s*Zv
 call rod(a,b,.0055,.0050,steel,chrome,5)
 call rod(b,b-.045*h,.011,.009,brass,chrome,6)
 if(i==1)call rod(o+.654*h,o+.588*h,.012,.009,coal,matte,8)
end do
end subroutine
subroutine frame(a,b,r,s)
real,intent(in)::a(3),b(3),r,s
real::d(3)
d=unit(b-a)
call rod(a,b,r,s,red,lacquer,22)
call rod(a,a+.076*d,r*1.11,r*1.12,rouge,lacquer,20)
call rod(a+.073*d,a+.084*d,r*1.15,r*1.15,brass,chrome,18)
call rod(b,b-.068*d,s*1.11,s*1.12,rouge,lacquer,20)
call rod(b-.067*d,b-.079*d,s*1.15,s*1.16,brass,chrome,18)
end subroutine
subroutine transmission()
real::d(3),a(3),b(3),p(3),q(3),h(3),normal(3),o1(3),o2(3)
real::u,l,x,s,z,alpha,beta,span,distance
integer::i,j
o1=axle+.189*Zv;o2=rear+.189*Zv
call rod(rear+.15*Zv,o2,.110,.110,coal,chrome,32)
call rod(axle-.223*Zv,axle+.222*Zv,.084,.084,steel,chrome,32)
do j=1,2
 if(j==1)then
  p=o1;s=gear;z=phase
 else
  p=o2;s=sprocket;z=spin
 end if
 call ring(p,Xv,Yv,s-.018,.019,brass,chrome,10,96)
 call ring(p+.018*Zv,Xv,Yv,s-.009,.008,steel,chrome,8,96)
 do i=1,5
   u=tau*i/5.+z
   d=[cos(u),sin(u),0.]
   call rod(p,p+(s-.01)*d,.037,.021,brass,chrome,10)
   call ball(p+.76*s*d+.019*Zv,.016,steel,chrome,9)
 end do
end do
! Exact outer tangent and constant-speed arclength on the unequal chain wheels.
d=unit(o1-o2);normal=cross(Zv,d)
distance=norm2(o1-o2)
alpha=acos((sprocket-gear)/distance); beta=pi-alpha
span=sqrt(distance**2-(gear-sprocket)**2)
l=span*2.+2.*gear*alpha+2.*sprocket*beta
! 96 links, 34 front teeth and 22 rear. A tooth centre lies halfway between rivets.
do i=0,33
 u=alpha+phase+(i+.5)*tau/34.
 h=d*cos(u)+normal*sin(u)
 call rod(o1+h*(gear-.026),o1+h*(gear-.002),.014,.009,brass,chrome,7)
end do
do i=0,21
 u=alpha+(phase*gear-span)/sprocket+(i+.5)*tau/22.
 h=d*cos(u)+normal*sin(u)
 call rod(o2+h*(sprocket-.026),o2+h*(sprocket-.002),.014,.009,brass,chrome,7)
end do
do i=0,96
 x=modulo(l*i/96.+phase*gear,l)
 if(x<span)then
   h=d*cos(alpha)+normal*sin(alpha)
   p=mix(o1+gear*h,o2+sprocket*h,x/span)
 else if(x<span+2.*sprocket*beta)then
   u=alpha+(x-span)/sprocket
   p=o2+sprocket*(d*cos(u)+normal*sin(u))
 else if(x<2.*span+2.*sprocket*beta)then
   h=d*cos(alpha)-normal*sin(alpha)
   p=mix(o2+sprocket*h,o1+gear*h,(x-span-2*sprocket*beta)/span)
 else
   u=-alpha+(x-2.*span-2.*sprocket*beta)/gear
   p=o1+gear*(d*cos(u)+normal*sin(u))
 end if
 if(i>0)then
   call rod(q,p,.015,.015,merge(coal,blue,mod(i,2)==0),chrome,7)
   if(mod(i,2)==0)call rod(q+.013*Zv,p+.013*Zv,.009,.009,steel,chrome,7)
   call ball(p+.010*Zv,.012,brass,chrome,6)
 end if
 q=p
end do
do j=-1,1,2
 s=real(j)
 d=s*[cos(phase),sin(phase),0.]
 a=axle+.239*s*Zv;b=a+crank*d
 call rod(a,b,.041,.028,steel,chrome,16)
 call ball(a,.044,brass,chrome,16)
 call ball(a+.024*s*Zv,.031,steel,chrome,14)
 call rod(b,b+.294*s*Zv,.032,.028,steel,chrome,14)
 call ball(b+.293*s*Zv,.024,brass,chrome,12)
 call oval(b+.164*s*Zv,.145*Xv,.037*Yv,.119*Zv,coal,ink,18,10)
 do i=-1,1,2
  call rod(b+.057*s*Zv+.104*i*Xv,b+.274*s*Zv+.104*i*Xv,.024,.024,brass,chrome,12)
 end do
 call rod(b+.271*s*Zv-.115*Xv,b+.271*s*Zv+.115*Xv,.022,.022,red,lacquer,10)
end do
end subroutine
subroutine bicycle()
integer::i,j
real::s,d(3),a(3),b(3),p(3),post(3),bar(3),fork(3)
call wheelset(rear);call wheelset(wheel)
call guard(rear,.48,3.63)
call guard(wheel,-.07,2.72)
d=unit(saddlepin-axle);post=saddlepin-.165*d
fork=unit([-.37,.93,0.]);bar=stem+.385*fork
call rod(post,saddlepin,.043,.043,steel,chrome,16)
call frame(axle,post,.058,.055)
call frame(stem-.155*fork,axle,.064,.071)
call frame(post,stem,.048,.049)
call frame(stem-.18*fork,stem+.157*fork,.072,.072)
call rod(stem+.157*fork,bar,.037,.036,steel,chrome,18)
call rod(stem+.18*fork,stem+.212*fork,.056,.055,brass,chrome,16)
call rod(bar,bar+.22*Xv,.035,.033,steel,chrome,18)
call ball(bar+.22*Xv,.062,brass,chrome,16)
do j=-1,1,2
 s=real(j)
 a=rear+.110*s*Zv
 call frame(a,axle+.10*s*Zv,.025,.031)
 call frame(a,post,.022,.027)
 a=stem-.174*fork+.07*s*Zv;b=wheel+.106*s*Zv
 call tube(a,a-.35*fork,b-.185*Xv,b,.052,.028,red,lacquer,16,18)
 call ball(a,.064,red,lacquer,16)
 a=bar+.22*Xv;b=bar+.075*Xv+.176*Yv+.390*s*Zv
 call tube(a,a+.372*s*Zv,b+.252*Xv,b,.031,.031,steel,chrome,14,22)
 d=unit([-.99,.1,.055*s])
 call rod(b,b+d*.243,.046,.049,saddle,leather,24)
 do i=0,6
   call ring(b+.0395*i*d,Yv,unit(cross(d,Yv)),.046,.004,merge(brass,rouge,i==0.or.i==6),chrome,6,18)
 end do
 call ball(b+.239*d,.047,brass,chrome,14)
 call tube(b-.047*d,b+[.44,-.05,0.],stem+[.19,.14,.12*s],stem-.146*fork,.009,.008,coal,ink,7,22)
end do
p=bar+[.234,.141,.259]
call rod(p-.058*Yv,p+.030*Yv,.060,.054,coal,matte,12)
call oval(p+.043*Yv,.082*Xv,.061*Yv,.082*Zv,brass,chrome,30,16)
call ring(p+.02*Yv,Xv,Zv,.075,.009,brass,chrome,8,25)
call ball(p+.102*Yv,.013,steel,chrome,9)
! Headlamp, rack of springs and hide saddle.
p=stem+[.155,-.063,0.]
call rod(p-.095*Xv,p+.039*Xv,.056,.117,brass,chrome,30)
call oval(p+.041*Xv,.043*Xv,.104*Yv,.104*Zv,cream,glass,28,18)
call ring(p+.047*Xv,Yv,Zv,.109,.014,steel,chrome,10,34)
call transmission()
do j=-1,1,2
 a=saddlepin+[-.216,-.111,.147*j]
 call rod(saddlepin-.111*Yv,a,.024,.023,steel,chrome,10)
 do i=1,4
  call ring(a+.035*i*Yv,Xv,Zv,.049,.013,brass,chrome,6,15)
 end do
end do
p=saddlepin-.086*Xv
call oval(p,.406*Xv,.093*Yv,.264*Zv,saddle,leather,36,18)
call oval(p+.18*Xv,.257*Xv,.066*Yv,.137*Zv,saddle,leather,25,12)
do i=-3,3
 call ball(p+[.088*i,-.02,.252*sqrt(1.-(.088*i/.406)**2)],.015,brass,chrome,8)
end do
end subroutine
function bodypt(q) result(p)
real,intent(in)::q(3)
real::p(3)
p=hub+rx(rz(q,pitch),bank)
end function
function facept(q)result(p)
real,intent(in)::q(3)
real::p(3)
p=head+ry(rz(q,hpitch),hyaw)
end function
function facevec(q)result(p)
real,intent(in)::q(3)
real::p(3)
p=ry(rz(q,hpitch),hyaw)
end function
subroutine faceoval(o,q,c,m,res)
real,intent(in)::o(3),q(3),c(3)
integer,intent(in)::m,res
call oval(facept(o),facevec(q(1)*Xv),facevec(q(2)*Yv),facevec(q(3)*Zv),c,m,res,res/2)
end subroutine
! Each feather is a curved, closed lenticular loft. The two vanes meet along a raised rachis.
subroutine plume(a,b,c,d,out,width,thick,base,tip,detail,lac)
real,intent(in)::a(3),b(3),c(3),d(3),out(3),width,thick,base(3),tip(3),lac
integer,intent(in)::detail
integer::i,j,k,nt,nw
real::n(3),f(3),g(3),p(3),q(3),u,alpha,h,r,s,z,mid,edge,tipfade,col(3),nor(3),lr
real::spine(3),tone(3),ax(3),cw
integer::back,ii
nt=detail;nw=merge(20,12,detail>10)
k=nv;lr=1./max(.001,norm2(d-a))
do j=0,nt
 u=.5-.49994*cos(pi*j/nt)
 p=bez(a,b,c,d,u)
 g=unit((1.-u)**2*(b-a)+2.*u*(1.-u)*(c-b)+u*u*(d-c))
 f=unit(cross(out,g)); n=cross(g,f)
 r=sqrt(max(0.,4.*u*(1.-u)))*(.81+.34*u)
 h=thick*r
 tipfade=smooth(.52,1.,u)
 edge=clamp((u-.01)*3.)
 lr=(.5-u)*thick/max(.003,norm2(d-a)*r)
 do i=0,nw
   alpha=tau*i/nw; s=sin(alpha);z=cos(alpha)
   mid=max(0.,z)**76
   q=p+(width*s*r)*f+(h*(z-.63*s*s+.205*mid))*n
   nor=unit(f*(s*thick/width*(1.+1.26*z))+z*n-lr*g)
   col=mix(base,tip,smooth(.19,1.,u))*(.87+.10*edge+.046*z-.033*abs(s))+lac*mid*(1.-.65*tipfade)*[34.,29.,19.]
   call vertex(q,nor,col,down)
 end do
end do
call patch(k,nw,nt)
! Inlaid shafts. Re-use the exact centre vertices of each vane to follow its flex.
if(detail>=9.and.width>.061)then
 back=nv
 do j=1,nt-1
   ii=k+1+j*(nw+1)
   u=.5-.49994*cos(pi*j/nt)
   spine=v(:,ii)+nrm(:,ii)*.0011
   tone=rgb(:,ii)
   ax=unit(v(:,ii+1)-v(:,ii+nw-1))
   cw=.0036*sqrt(1.-u)*smooth(.965,.73,u)*smooth(.04,.19,u)
   if(maxval(base)<140.)then
     tone=mix(tone,[146.,151.,156.],.37)
   else
     tone=mix(tone,[188.,164.,131.],.36)
   end if
   call vertex(spine-cw*ax,nrm(:,ii),tone,down)
   call vertex(spine+cw*ax,nrm(:,ii),tone,down)
 end do
 call patch(back,1,nt-2)
end if
end subroutine
subroutine legs()
integer::i,j,k,l
real::s,ped(3),ankle(3),toe(3,-1:1),hip(3),hock(3),pad(3),d(3),f(3),g(3),tilt,u,w,a(3),b(3)
real::pp(3,0:9,0:10),cc(3,0:9,0:10)
do j=-1,1,2
 s=real(j)
 ped=axle+crank*s*[cos(phase),sin(phase),0.]+s*.411*Zv
 tilt=-.012-.105*s*cos(phase)
 f=rz(Xv,tilt);g=rz(Yv,tilt)
 pad=ped+.078*g-.036*f
 ankle=pad-.12*f+.061*g
 hip=bodypt([.26,-.283,.391*s])
 hock=mix(ankle,hip,.498)-(.248+.045*s*sin(phase))*Xv+.02*s*Zv
 d=unit(hock-hip)
 call tube(hip,hip+.29*(hock-hip),hock-.057*Yv,hock,.101,.070,ochre,keratin,20,12)
 call oval(hock,.089*Xv,.099*Yv,.084*Zv,skin,keratin,18,12)
 call tube(hock,hock+(.25*(ankle-hock))-.035*Xv,ankle-.070*Xv+.075*Yv,ankle,.068,.048,ochre,keratin,20,16)
 do l=1,9
   u=.13+l*.075
   a=bez(hock,hock+(.25*(ankle-hock))-.035*Xv,ankle-.070*Xv+.075*Yv,ankle,u)
   call ring(a,Zv,unit(cross(ankle-hock,Zv)),.066-.019*u,.0038,skin,keratin,5,12)
 end do
 call oval(hip+.135*d,.165*unit(cross(Zv,d)),.240*d,.160*unit(cross(d,cross(Zv,d))),pearl,down,24,17)
 do i=-2,2
   u=real(i)/2.
   a=hip-.128*d+.152*u*unit(cross(Zv,d))+.088*s*Zv
   b=hip+(.385-.108*u*u+.030*cos(i*3.73))*d+.117*u*unit(cross(Zv,d))+.095*s*Zv
   call plume(a,a+.152*d+.099*s*Zv,b-.123*d+.070*s*Zv,b,Zv*s,.076,.034,pearl,white,11,.43)
 end do
 call oval(ankle,.080*f,.072*g,.068*Zv,ochre,keratin,18,10)
 call oval(pad,.182*f,.050*g,.114*Zv,skin,keratin,20,12)
 do i=-1,1
  toe(:,i)=pad+(.324-.045*abs(i))*f-.036*g+.183*i*Zv
 end do
 do i=-1,0
  do k=0,10
   u=k/10.
   do l=0,9
    w=l/9.
    a=pad-.13*f+.04*g+.035*(w+i)*Zv
    b=mix(toe(:,i),toe(:,i+1),w)-sin(w*pi)*.071*f
    pp(:,l,k)=mix(a,b,u)+(.03*sin(pi*u)-.020*sin(pi*w)*u)*g
    cc(:,l,k)=mix(skin,pale,u*.70)
   end do
  end do
  call grid(pp,cc,keratin,1.,.false.)
 end do
 do i=-1,1
  b=toe(:,i)
  call tube(ankle,ankle+.186*f,b-.057*f+.055*g,b,.041,.023,ochre,keratin,11,12)
  call ball(b,.024,skin,keratin,10)
  call tube(b,b+.023*f,b+.036*f-.009*g,b+.045*f-.039*g,.019,.003,saddle,keratin,8,7)
 end do
end do
end subroutine
! Blend asymmetrical rings with a uniform cubic spline. Shoulder, neck and cheek share the skin.
subroutine torso()
integer,parameter::nl=23,nx=120,ny=(nl-3)*9
integer::i,j,l,k
real::p(3,0:nx,0:ny),c(3,0:nx,0:ny),u,a,s,q(3),v1(3),e(3),g(3),&
 leftside(3,nl),rightside(3,nl),w(nl),h(4),ll(3),rr(3),axis(3),tint,frost
leftside(:,1)=bodypt([-.040,-.583,0.]);rightside(:,1)=leftside(:,1);w(1)=.001
leftside(:,2)=leftside(:,1);rightside(:,2)=leftside(:,1);w(2)=.001
leftside(:,3)=leftside(:,1);rightside(:,3)=leftside(:,1);w(3)=.001
leftside(:,4)=bodypt([-.487,-.555,0.]);rightside(:,4)=bodypt([.548,-.570,0.]);w(4)=.268
leftside(:,5)=bodypt([-.898,-.333,0.]);rightside(:,5)=bodypt([.983,-.410,0.]);w(5)=.517
leftside(:,6)=bodypt([-1.13,-.024,0.]);rightside(:,6)=bodypt([1.186,-.078,0.]);w(6)=.654
leftside(:,7)=bodypt([-1.19,.256,0.]);rightside(:,7)=bodypt([1.275,.178,0.]);w(7)=.701
leftside(:,8)=bodypt([-1.134,.516,0.]);rightside(:,8)=bodypt([1.264,.395,0.]);w(8)=.649
leftside(:,9)=bodypt([-.921,.713,0.]);rightside(:,9)=bodypt([1.175,.619,0.]);w(9)=.536
leftside(:,10)=bodypt([-.552,.784,0.]);rightside(:,10)=bodypt([1.015,.747,0.]);w(10)=.447
leftside(:,11)=bodypt([-.039,.768,0.]);rightside(:,11)=mix(bodypt([.937,.824,0.]),facept([.031,-.52,0.]),.56);w(11)=.375
leftside(:,12)=mix(leftside(:,11),facept([-.608,-.279,0.]),.58);rightside(:,12)=facept([.126,-.445,0.]);w(12)=.330
leftside(:,13)=facept([-.603,-.286,0.]);rightside(:,13)=facept([.231,-.370,0.]);w(13)=.334
leftside(:,14)=facept([-.592,-.202,0.]);rightside(:,14)=facept([.469,-.226,0.]);w(14)=.392
leftside(:,15)=facept([-.564,-.063,0.]);rightside(:,15)=facept([.526,-.063,0.]);w(15)=.433
leftside(:,16)=facept([-.565,.063,0.]);rightside(:,16)=facept([.528,.063,0.]);w(16)=.436
leftside(:,17)=facept([-.529,.202,0.]);rightside(:,17)=facept([.483,.202,0.]);w(17)=.392
leftside(:,18)=facept([-.394,.358,0.]);rightside(:,18)=facept([.351,.358,0.]);w(18)=.299
leftside(:,19)=facept([-.193,.466,0.]);rightside(:,19)=facept([.164,.466,0.]);w(19)=.146
leftside(:,20)=facept([-.027,.492,0.]);rightside(:,20)=facept([.017,.492,0.]);w(20)=.016
do i=21,nl
 leftside(:,i)=facept([-.016,.492,0.]);rightside(:,i)=leftside(:,i);w(i)=.001
end do
do j=0,ny
 k=min(nl-3,1+j/9);u=j/9.-k+1.
 h=[(1.-u)**3,4.-6.*u*u+3.*u**3,1.+3.*u+3.*u*u-3.*u**3,u**3]/6.
 ll=matmul(leftside(:,k:k+3),h)
 rr=matmul(rightside(:,k:k+3),h)
 s=dot_product(w(k:k+3),h)
 axis=mix(rx(Zv,bank),facevec(Zv),smooth(7.,13.,k+u))
 do i=0,nx
  a=tau*i/nx
  q=mix(ll,rr,.5+.5*cos(a))
  p(:,i,j)=q+axis*(s*sin(a)*(1.+.12*cos(a)*smooth(12.,6.,k+u)))
  tint=.09+.62*smooth(2.,8.,k+u)+.23*cos(a)
  frost=.008*cos(17.*a+.24*j)*sin(15.*a-.34*j)
  tint=tint-.26*smooth(13.,10.,k+u)*smooth(.12,.89,sin(a))
  c(:,i,j)=mix([215.,222.,232.],white,clamp(tint))*(1.+frost)
  c(:,i,j)=mix(c(:,i,j),[251.,226.,191.],.36*smooth(.75,1.,cos(a))*smooth(6.,13.,k+u))
 end do
end do
call grid(p,c,down,-1.,.true.)
do i=-6,6
 s=real(i)/6.
 v1=bodypt([-.83,.19+.12*(1.-s*s),.305*s])
 e=bodypt([-1.783+.24*abs(s),.53+.12*cos(s*4.)+.027*sin(7*t+s)+.23*ruffle,.414*s])
 call plume(v1,v1-.34*Xv+.084*Yv,e+.215*Xv-.119*Yv,e,Yv,.136,.060,pearl,mix(white,blue,.08+.12*s*s),12,.6)
end do
! Back-of-neck feathers rippling in sequence.
do l=0,1
 do i=0,9
   k=96+i*2
   v1=p(:,60-7*l,k)+.036*Xv
   g=-(.129+.038*sin(i*4.8)+.183*ruffle*(.7+.3*cos(i*1.46+14*t)))*Xv-.143*Yv+.004*Zv
   call plume(v1,v1-.105*Xv+.022*Yv,v1+g*.78+.033*Yv,v1+g,unit([-1.,.31,.76*l]),.061,.024,pearl,white,7,.35)
 end do
end do
end subroutine
subroutine bill()
integer,parameter::nx=70,ny=80
real::p(3,0:nx,0:ny),c(3,0:nx,0:ny),u,w,z,h,a,q(3),s,ridge,depth1,base(3),kink,flute
integer::i,j,l
! Upper lamina and hanging lower mandible, in the moving jaw's local coordinates.
do l=1,2
 do j=0,ny
   u=j/real(ny)
   w=.325*(1.-.675*u+.044*sin(tau*u))*(1.-.953*smooth(.917,1.,u)**3)
   h=.136*(1.-.45*u)+.040*exp(-190.*(u-.95)**2)
   depth1=(.445+.035*sin(2.*phase-.32)+.047*jerk+.034*cos(13.*t)*ruffle)&
    *max(.0001,1.-u)**.89*(.71+.67*sin(pi*u**.749))*(1.+.165*beak)*(.48+.52*smooth(-.041,.153,u))
   kink=.008*sin(14.*u+2.*phase)*sin(pi*u)
   do i=0,nx
     a=tau*i/nx
     z=sin(a);s=cos(a)
     ridge=max(0.,s)**44
     q=[.260+1.957*u,-.029-.109*u-.021*sin(pi*u),z*w]
     if(l==1)then
      q(2)=q(2)+h*(.34+.66*s+.14*ridge)-.113*smooth(.946,1.,u)**2
      q(1)=q(1)-.042*smooth(.970,1.,u)**2
      base=mix([245.,132.,25.],[255.,187.,52.],smooth(.05,.80,u))
      base=mix(base,coral,smooth(.78,.98,u))
      base=mix(base,[254.,206.,91.],ridge*.78)
      base=mix(base,[135.,34.,27.],smooth(-.23,-.78,s))
     else
      flute=(.6+.4*sin(14.*u+9.*t))*ruffle
      q(1)=q(1)-.035*u
      q(2)=q(2)-.073-.001*u+(.026*s-depth1*max(0.,-s)**.79)+kink*(1.-s)*.6+.009*flute*sin(18.*a)
      q(3)=q(3)*(.964+.061*sin(pi*u)-.018*cos(12.*a)*max(0.,-s))*(.57+.43*smooth(-.04,.107,u))
      q=[.26,-.07,0.]+rz(q-[.26,-.07,0.],-beak)
      base=mix([248.,101.,35.],[255.,187.,63.],clamp(.43-.72*s+.22*u))
      base=mix(base,[203.,44.,22.],smooth(-.03,.13,s))
      base=mix(base,[113.,27.,28.],smooth(.24,.82,s))
      base=base*(1.+.024*sin(26.*a+3.*u)+.009*sin(48.*a+1.1*u))
      base=mix(base,[254.,168.,53.],.40*smooth(.81,.23,u))
     end if
     p(:,i,j)=facept(q);c(:,i,j)=base
   end do
 end do
 call grid(p,c,keratin,1.,.true.)
end do
do l=-1,1,2
 s=real(l)
 call faceoval([.577,.057,.274*s],[.061,.015,.013],saddle,matte,16)
end do
end subroutine
subroutine eyes(s)
real,intent(in)::s
integer,parameter::na=56,nl=22
integer::i,j,l
real::a(3),f(3),g(3),q(3),e(3),look(3),h(3),k(3),p(3,0:na,0:nl),c(3,0:na,0:nl),u,w,al,ang,lat,open,brow,&
 l1(3),l2(3),l3(3),l4(3),spark,iris,band
a=facept([.204,.123,.330*s])
e=facevec(unit([.379,.193,.908*s]));f=facevec(unit([.908,0.,-.379*s]));g=cross(e,f)*s
call oval(a-e*.043,.219*f,.201*g,.105*e,[245.,154.,50.],keratin,40,26)
call oval(a-e*.02,.175*f,.168*g,.116*e,[163.,66.,24.],keratin,40,26)
call ball(a,.155,[255.,251.,235.],down,48)
look=unit(e+glance/.162*f+(-.072+.21*burst+.043*chin)*g)
h=unit(cross(g,look))*s
k=cross(look,h)*s
! Radial iris as a spherical cap. A narrow teal limbus and two small corneal lights.
do j=0,nl
 u=j/real(nl);ang=.893*u
 do i=0,na
   al=tau*i/na
   q=cos(ang)*look+sin(ang)*(h*cos(al)+k*sin(al))
   p(:,i,j)=a+.157*q
   spark=max(dot_product(q,unit(look+.545*k-.116*h)),0.)**16
   iris=clamp((1.02-.85*sin(al))*(.91+.083*sin(29.*al)+.059*cos(21.*al)))
   band=1.-smooth(.79,.983,u)
   c(:,i,j)=mix([3.,43.,63.],[23.,216.,220.],iris)
   c(:,i,j)=mix([9.,33.,43.],c(:,i,j),band)
   c(:,i,j)=mix([5.,11.,24.],c(:,i,j),smooth(.615+.049*burst,.64+.049*burst,u))
   c(:,i,j)=c(:,i,j)+spark*[26.,47.,61.]
 end do
end do
call grid(p,c,ink,-s,.true.)
if(eyeopen>.70)then
 call ball(a+.157*unit(look+.31*k-.193*h),.024,[384.,359.,287.],distant,18)
 call ball(a+.157*unit(look+.04*k-.34*h),.009,[315.,329.,301.],distant,10)
end if
do l=-1,1,2
 open=eyeopen*(.947+.10*burst-.051*chin)
 do j=0,nl
   w=j/real(nl)
   do i=0,na
    u=pi*(i/real(na)-.5)
    lat=l*(open*(1.13-.22*cos(2.*u))*(1.-w)+w*1.60)-.014*(1.-w)
    q=cos(u)*(cos(lat)*e+sin(lat)*g)+sin(u)*f
    p(:,i,j)=a+(.164+.003*exp(-128.*w*w))*q
    c(:,i,j)=mix([69.,29.,25.],[245.,142.,38.],smooth(0.,.152,w))
    c(:,i,j)=mix(c(:,i,j),[255.,188.,71.],smooth(.23,.62,w))
   end do
 end do
 call grid(p,c,keratin,s*l,.false.)
end do
brow=.029*burst-.019*chin
l1=a+.196*f+.062*g+.006*e
l2=a+.118*f+(.212+brow)*g+.072*e
l3=a-.092*f+(.217+brow)*g+.073*e
l4=a-.218*f+.098*g-.032*e
call plume(l1,l2,l3,l4,e,.044,.031,cream,white,19,.72)
end subroutine
subroutine portrait()
integer::j,i
real::s,u,r,a(3),b(3),c(3),d(3),out(3)
do j=-1,1,2
 s=real(j)
 do i=0,6
   u=i/6.
   a=facept([.159-.103*u,-.131+.209*u,.322*s])
   b=facept([-.142,-.224+.358*u,.449*s])
   d=facept([-.442-.171*u+.035*sin(12.*u),-.354+.575*u+.028*sin(7.*u+t*5.)*ruffle,.217*s])
   c=facept([-.293-.136*u,-.288+.489*u,.396*s])
   out=facevec([-.16,.045,s])
   call plume(a,b,c,d,out,.079,.027,mix(white,cream,.13),white,15,.83)
 end do
end do
do i=-7,7
 u=i/7.;r=abs(u)
 a=facept([.229,.393-.124*u*u,.197*u])
 b=facept([-.09,.558-.134*u*u,.26*u])
 d=facept([-.947+.299*r+.073*sin(13.*u),.344-.180*r+.068*sin(11.*u+3.7*t)+(.17+.14*sin(14.*t+4.*u))*ruffle,.31*u])
 c=facept([-.47,.485-.103*r+.127*ruffle,.306*u])
 out=facevec([0.,1.,u])
 call plume(a,b,c,d,out,.071,.041,mix(white,cream,.16),mix(cream,pale,.44*(1.-r)),18,.67)
end do
call bill()
call eyes(-1.);call eyes(1.)
end subroutine
function wingpoint(u,w,s)result(p)
real,intent(in)::u,w,s
real::p(3),a(3),b(3),c(3),d(3),open,q,lag,lift
lag=.125*u+.092*w+.045*s
q=t-lag
open=pulse(2.976,3.635,4.04,4.97,q)
lift=pulse(2.92,3.44,3.53,4.09,q)-.48*pulse(3.64,4.03,4.16,4.53,q)+.25*pulse(4.28,4.52,4.61,4.99,q)
a=[.342-1.181*u,.416+.292*sin(pi*u)-.002*u,.422+.058*sin(pi*u)]
b=[-.057-1.721*u,-.227+.771*u*u,.637-.368*u*u]
a=mix(a,b,w)
a(3)=a(3)+.172*sin(pi*w)*(.93-.19*u)
if(s>0)then
 c=[.296-1.441*u,.459+.792*sin(1.63*u),.424+.823*u]
 d=[-.30-.522*u-1.727*sin(u*pi*.745),-.070+.139*u+1.329*u**3,.75+.74*u]
else
 c=[.274+1.724*u,.368+.294*sin(1.62*u),.456+.983*u]
 d=[.58+.849*u+2.612*sin(.667*pi*u),-.257+.026*u+.979*u**3,.82+1.02*u]
end if
b=mix(c,d,w)
b(3)=b(3)+.136*sin(pi*w)
b(2)=b(2)+.088*sin(pi*u)+.097*sin(pi*w)*u
p=mix(a,b,open)
if(s<0.)p(2)=p(2)-.079*open*(1.-w)*(1.-.6*u)
p(2)=p(2)+lift*u*(.33+.252*w)*merge(1.,.47,s>0.)+ruffle*(.066*sin(13.*t-5.*u)+.040*sin(16.*t+15.*u))*w*w
p(3)=s*(p(3)+sin(pi*open)*(.21+.48*u)*w+.08*ruffle*sin(pi*u)*w)
p=bodypt(p)
end function
subroutine wings(s)
real,intent(in)::s
real::p(3,0:32,0:16),c(3,0:32,0:16),a(3),b(3),d(3),q(3),out(3),lo(3),hi(3),u,w,h,f,r,ra,rb,span,shade,tip,breadth
integer::i,j,k,nt
out=unit(rx([-.18,.11,s],bank))
! The far wrist rolls over to show the underside as the wing comes forward.
if(s<0.)out=unit(rx([-.12,.14+sin(pi*flap),s+2.*flap],bank))
do j=0,16
 w=.015+.704*j/16.
 do i=0,32
  u=.013+.979*i/32.
  p(:,i,j)=wingpoint(u,w,s)-.038*out
  c(:,i,j)=mix(pearl,indigo,smooth(.43,.63,w)*smooth(.42,.71,u))
 end do
end do
call grid(p,c,down,s,.false.)
do k=0,4
 select case(k)
 case(0)
   nt=15;ra=.167;rb=1.;breadth=.121
 case(1)
   nt=15;ra=.060;rb=.663;breadth=.114
 case(2)
   nt=14;ra=.014;rb=.523;breadth=.099
 case(3)
   nt=12;ra=-.021;rb=.346;breadth=.094
 case(4)
   nt=10;ra=-.052;rb=.204;breadth=.092
 end select
 do i=nt,0,-1
   u=(i+.21*mod(k,2))/(nt+.32*mod(k,2))
   r=hash(i+19*k+80)-.5
   tip=rb+r*.083+.024*sin(i*5.+t*5.)*ruffle
   span=ra-.027*r
   h=.026*k
   a=wingpoint(u*.96,span,s)+h*out
   b=wingpoint(u*.985,span*.62+tip*.38,s)+(h+.025)*out
   q=wingpoint(u,span*.3+tip*.7,s)+(h+.057)*out
   d=wingpoint(u,tip,s)+(h+.033*r)*out
   lo=pearl;hi=white
   if(k==0)then
     shade=smooth(.245,.459,u)
     lo=mix(pearl,indigo,shade)
     hi=mix(white,mix(blue,coal,.66-r*.25),shade)
     if(u>.4)d=d+.034*ruffle*sin(15.*t-i)*Yv-.18*flap*sin((u-.4)*pi/.6)*s*Xv
   else if(k==1)then
     hi=mix(white,[194.,204.,218.],smooth(.56,.91,u))
   end if
   if(k==0)then
     f=1.+flap*(.29-.755*smooth(.51,1.,u))+(.39-.29*smooth(.49,.79,u))*flap*max(0.,-s)
   else
     f=1.+flap*.24
   end if
   call plume(a,b,q,d,out,breadth*f*(1.+.085*r),.041-.002*k,lo,hi,merge(14,9,k<2),.85)
 end do
end do
end subroutine
subroutine bird()
call legs()
call torso()
call wings(-1.)
call wings(1.)
call portrait()
end subroutine
end module express
program rider
use express
use littoral
implicit none
integer::args(6),i,hero_v,hero_f
character(len=48)::arg
if(command_argument_count()/=6) error stop 'render 6 WIDTH HEIGHT FIRST COUNT TOTAL'
do i=1,6
 call get_command_argument(i,arg);read(arg,*)args(i)
end do
if(args(1)/=6.or.minval(args(2:3))<1.or.args(4)<0.or.args(5)<0.or.args(6)<1.or.args(4)+args(5)>args(6))error stop 'bad frame interval'
call prepare(args(2),args(3))
do i=args(4),args(4)+args(5)-1
 t=6.*i/args(6)
 call choreograph()
 call bicycle()
 call bird()
 call lightmap()
 hero_v=nv;hero_f=nf
 call coast()
 call paint(hero_v,hero_f)
 call distance_focus()
 call paint(0,0)
 call emit()
end do
end program
