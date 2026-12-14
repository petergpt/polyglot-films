module littoral
use atelier
implicit none
real,parameter::seaY=-.69,wallZ=-3.08,cap=.869,az=.463
real,parameter::milk(3)=[255.,233.,191.],gold(3)=[255.,185.,105.],foam(3)=[237.,253.,246.]
real::sun(3),sunxy(3)
contains
pure real function noise(x,y)result(w)
real,intent(in)::x,y
integer::i,j,k
real::a,b
i=floor(x);j=floor(y);k=i+2879*j
a=x-i;b=y-j
a=a*a*(3.-2.*a);b=b*b*(3.-2.*b)
w=(1.-b)*((1.-a)*hash(k)+a*hash(k+1))+b*((1.-a)*hash(k+2879)+a*hash(k+2880))
end function
pure function sky(u,y)result(c)
real,intent(in)::u,y
real::c(3),d,streak,q,k,r,g,w,cloud,scud
d=(u+az)**2+(y-.075)**2
g=exp(-d*14.)
w=exp(-d*85.)
r=sqrt(d)
c=mix([252.,187.,140.],[88.,162.,185.],smooth(-.025,.212,y)**.74)
c=mix(c,[255.,218.,163.],.73*g)
! Thin high cirrus lie in perspective across the top of the bay.
q=y+.012*sin(9.*u)-.006*cos(16.*u)
k=noise(u*9.+2.,q*62.)
streak=noise(u*18.7,q*192.+4.*k)
scud=noise(u*5.,q*76.+2.*k)
cloud=smooth(.52,.84,k*.51+.23*streak+.26*scud)*smooth(.017,.08,y)
c=mix(c,mix([255.,194.,154.],milk,g),cloud*.71)
c=c+g*[46.,20.,1.]+w*[40.,35.,24.]+exp(-r*39.)*[108.,82.,46.]
c=mix(c,[620.,524.,337.],smooth(.029,.0268,r))
end function
pure function ocean(u,y,d,px,pz)result(c)
real,intent(in)::u,y,d,px,pz
real::c(3),q,gleam,sp,dist,ray,haze,near,roll,fragment,streak,a,b
near=clamp(-y*5.2)
dist=clamp(18./d)
ray=exp(-((u+az)*8.)**2)
haze=exp(56.*y)
c=mix([85.,144.,165.],[15.,124.,140.],smooth(.008,.095,-y))
c=mix(c,[44.,186.,171.],smooth(.093,.216,-y))
c=mix(c,[222.,180.,150.],haze*.85)
! World-locked swells. Fade the shortest ripples at the horizon.
a=noise(px*.72,pz*.84+1.27*t)
b=noise(px*1.21+9.,pz*2.01+1.86*t+.6*a)
roll=noise(px*1.73+1.3*a,pz*4.41+2.1*t+1.81*b)
fragment=noise(px*2.81+.45*t,pz*13.12+3.*b+t*3.)
q=.30*a+.24*b+.32*roll+.14*fragment
sp=smooth(.613,.78,q)*dist
streak=smooth(.615,.734,.34*b+.48*roll+.18*fragment)*(.24+.76*dist)
c=c+dist*([15.,64.,68.]*(q-.5)*2.2+[25.,18.,16.]*(roll-.48))+streak*[64.,54.,38.]
gleam=exp(-((u+az+.015*(roll-.5))/(.029-.34*y))**2)
c=mix(c,[255.,184.,121.],.36*ray+.28*gleam)
c=c+([254.,203.,138.]*gleam+[80.,69.,51.]*ray)*(.12+3.25*smooth(.47,.71,.66*roll+.18*fragment+.16*a))
c=c+sp*[68.,61.,49.]
end function
pure real function seam(x,width)result(s)
real,intent(in)::x,width
s=1.-smooth(.0,width,abs(x-nint(x)))
end function
pure function masonry(p,top)result(c)
real,intent(in)::p(3)
logical,intent(in)::top
real::c(3),x,y,z,tint,fleck,joint,beam,patch,tile
integer::row
x=p(1)+travel;y=p(2);z=p(3)
beam=exp(-((atan2(p(1)-camera(1),camera(3)-p(3))+az)*6.)**2)
fleck=noise(x*44.,(z+y)*41.)-.5
patch=noise(x*3.,(z+y)*5.)-.5
if(top)then
 tile=x/1.32
 c=mix([244.,194.,139.],[255.,226.,176.],beam*.82)
 c=c+15.*fleck+11.*patch+11.*(hash(floor(tile))-.5)-[31.,32.,31.]*seam(tile,.014)
 c=c+[24.,23.,13.]*seam(z-wallZ,.044)
else
 row=floor(y/.28)
 tile=x/1.32+.5*mod(row,2)
 tint=hash(floor(tile)+row*310)
 joint=max(seam(tile,.009),seam(y/.28,.033))
 c=mix([137.,97.,86.],[196.,137.,108.],tint*.34+.36*(y/cap))
 c=c+fleck*15.+patch*7.-joint*[26.,21.,17.]
 c=mix(c,[113.,83.,79.],smooth(.68,.742,y))
 if(y>.757)then
   c=mix([220.,158.,112.],[239.,194.,142.],smooth(.835,.866,y))+fleck*10.-20.*seam(x/1.32,.012)
 else if(y>.689.and.y<.724)then
   c=mix([164.,109.,84.],[204.,144.,104.],smooth(.689,.724,y))
 else if(y>.186.and.y<.229)then
   c=[135.,83.,73.]+(.5+fleck)*9.
 end if
 c=c*(.83+.17*smooth(0.,.28,y))
end if
end function
pure function pavement(p)result(c)
real,intent(in)::p(3)
real::c(3),x,z,q,grain,spot,tile,joints,shine,ambient,cast,contact,fine,beam,deep,near,tilev
integer::j,row
x=p(1)+travel;z=p(3)
tilev=(z+.2)/.78;row=floor(tilev)
tile=x/1.98+.501*mod(row,2)
joints=max(seam(tile,.0065),seam(tilev,.016))
spot=noise(x*3.,z*4.)
grain=noise(x*17.,z*19.)
fine=noise(x*78.,z*77.)
beam=exp(-((atan2(p(1)-camera(1),camera(3)-p(3))+az)*4.8)**2)
shine=beam*(.5+.25*spot+.37*grain)
q=.52*hash(511*row+floor(tile))+.26*spot+.15*grain+.07*fine
c=mix([197.,139.,110.],[251.,200.,143.],q)
c=c+[45.,39.,32.]*shine+[12.,9.,7.]*(fine-.5)-[28.,29.,27.]*joints
c=c+11.*max(seam(tile+.004,.005),seam(tilev+.012,.012))
if(z<-2.54)then
 c=mix(c,[193.,127.,94.]+18.*q,.56)
 if(seam(z+2.62,.031)>.2)c=mix(c,[252.,204.,139.],.75)
end if
near=smooth(wallZ,wallZ+.27,z)
c=c*(.68+.32*near)
cast=1.
if(z>-.2.and.z<4.7.and.abs(p(1)-2.)<5.)then
 cast=.40*lit(p,.006)
 do j=1,4
   q=real(j)*pi*.5+.3
   cast=cast+.15*lit(p+.010*[cos(q),0.,sin(q)],.009)
 end do
end if
contact=exp(-((abs(p(1)+.02)-1.33)/.39)**2-(z/.135)**2)
deep=exp(-((abs(p(1)+.02)-1.33)/.159)**2-(z/.067)**2)
ambient=exp(-(p(1)/1.87)**2-(z/.51)**2)
c=mix(c*[.46,.55,.69]+[8.,8.,8.],c,cast)
c=c*(1.-.28*contact-.49*deep-.15*ambient)
end function
! Analytic ground and sea planes, with horizon silhouettes sampled as angular functions.
subroutine coast()
integer::x,y,l
real::p(3),r(3),o(3),d,vv,u,q,a,b,h,e,c(3),z,jag,mountain(3)
real::angles(iw),ridge(3,iw),strata(3,iw),lengths(iw),sunshine(iw)
sun=unit([-sin(az),.075,-cos(az)])
sunxy=project(camera+100.*sun)
do x=1,iw
 q=(x-.5-iw*.5)/focal
 angles(x)=atan(q)-yaw
 lengths(x)=1./sqrt(1.+q*q)
 sunshine(x)=exp(-((angles(x)+az)*4.9)**2)
 do l=1,3
   u=angles(x)+travel/(235.-54.*l)
   jag=.34*noise(73.*u,real(l))+.21*noise(188.*u,real(l))+.45*noise(19.*u,real(l))
   ridge(l,x)=(-.024+.025*cos(11.*u+1.5*l)+.044*sin(6.*u-.66*l)+.042*jag)*(.94-.122*l)-.008*l
   ridge(l,x)=max(-.004,ridge(l,x))
   strata(l,x)=jag
 end do
end do
do y=1,ih
 vv=(ih*.5-y+.5)/focal
 o=-front+vv*up
 do x=1,iw
  r=o+((x-.5-iw*.5)/focal)*right
  u=angles(x);h=r(2)*lengths(x)
  z=(wallZ-camera(3))/r(3)
  a=camera(2)+z*r(2)
  if(a<0.)then
    d=-camera(2)/r(2)
    p=camera+d*r
    c=pavement(p)
    depth(x,y)=-d
  else if(a<=cap)then
    p=camera+z*r
    c=masonry(p,.false.)
    depth(x,y)=-z
  else if(a+(.42/(-r(3)))*r(2)<cap)then
    d=(cap-camera(2))/r(2)
    p=camera+d*r
    c=masonry(p,.true.)
    depth(x,y)=-d
  else
    if(h>0.)then
      c=sky(u,h)
    else
      d=(seaY-camera(2))/min(-.00001,r(2))
      p=camera+d*r
      c=ocean(u,h,d,p(1)+travel,p(3))
    end if
    if(h<.094.and.h>-.032)then
      do l=1,3
        if(h<-.006*l)cycle
        b=smooth(-.0013,.0013,ridge(l,x)-h)*smooth(-.004,.001,ridge(l,x))
        mountain=mix([192.,146.,136.],[60.,103.,126.],.275*(l-1)+.16*strata(l,x))
        mountain=mountain+sunshine(x)*[46.,27.,6.]+.18*exp(-max(0.,h)*84.)*[124.,117.,86.]
        c=mix(c,mountain,b)
      end do
    end if
  end if
  img(:,x,y)=c
 end do
end do
if(t>2.65.and.t<4.53)then
 p=project([6.41-travel,2.06,-3.8])
 do y=1,int(.59*ih)
   do x=1,min(iw,nint(p(1)+.53*ih))
     q=((x-p(1))/(.345*ih))**2+((y-p(2))/(.225*ih))**2
     e=exp(-q)*.42*pulse(2.65,3.265,3.56,4.53,t)
     img(:,x,y)=mix(img(:,x,y),[265.,222.,173.],e)
   end do
 end do
end if
call landmarks()
call breaker()
end subroutine
subroutine yacht(x,z,r,port)
real,intent(in)::x,z,r
logical,intent(in)::port
real::base(3),c(3,0:6,0:10),p(3,0:6,0:10),d(3),f(3),u,w,heel,q,trim(3)
integer::i,j,k
heel=.034*sin(t*3.3+x)
d=rz(Yv,heel)*r;f=rz(Xv,heel)*r
base=[x-travel-.23*t,seaY+.109*r+.026*sin(t*4.5+x),z]
trim=merge([196.,93.,65.],[80.,102.,126.],port)
call oval(base,.863*f,.127*d,.209*r*Zv,trim,distant,18,8)
call oval(base+.071*d,.81*f,.065*d,.19*r*Zv,milk,distant,18,8)
call rod(base-.083*f,base-.083*f+2.40*d,.016*r,.013*r,[118.,103.,91.],distant,6)
do k=-1,1,2
 do j=0,10
   u=j/10.
   do i=0,6
     w=i/6.
     q=merge(2.22,1.95,k>0)
     p(:,i,j)=base+(.219+q*u+.04*k*w*(1.-u))*d+(-.083+k*(.041+(.746+.121*k)*w*(1.-u)))*f+.113*r*(1.-u)*sin(pi*w)*Zv
     c(:,i,j)=mix([255.,239.,198.],[255.,198.,141.],.53*w+.15*sin(pi*u))
     if(k==-1)c(:,i,j)=mix(c(:,i,j),trim,.12+.24*w)
   end do
 end do
 call grid(p,c,distant,1.,.false.)
end do
do i=1,5
 call oval(base+[-r*i*.11,-.089*r,r*(.3+.20*i)],r*(.93-.13*i)*Xv,.011*r*Yv,.05*r*Zv,[138.,210.,209.],distant,8,3)
end do
end subroutine
subroutine landmarks()
integer::i,j
real::p(3),a(3),b(3),d(3),e(3),u,r,s,q,phase,rk(3,0:48,0:12),rc(3,0:48,0:12)
real,parameter::stone(3)=[92.,106.,127.],tile(3)=[180.,83.,65.],dark(3)=[75.,77.,89.]
! Headland with a candy-stripe lighthouse receding out of the opening view.
p=[-39.3-travel,seaY,-40.]
if(t<3.5)then
 do j=0,12
   s=j/12.
   do i=0,48
     u=tau*i/48.
     a=[cos(u),0.,sin(u)]
     q=noise(a(1)*7.+2.*s,a(3)*8.+3.*s)
     r=(1.-s)*(.90+.28*q)
     rk(:,i,j)=p+[6.16*r*a(1),1.76*s*(.74+.42*q),3.2*r*a(3)]
     rc(:,i,j)=mix(stone,[139.,117.,115.],q)+31.*s-13.*a(1)
     if(j==0)rc(:,i,j)=[207.,196.,173.]
   end do
 end do
 call grid(rk,rc,distant,1.,.true.)
 do i=0,4
   u=1.-.068*i
   a=p+(1.31+i*1.08)*Yv
   call rod(a,a+1.0801*Yv,.82*u,.82*(u-.068),merge([240.,209.,168.],tile,mod(i,2)==0),distant,20)
 end do
 a=p+6.71*Yv
 call rod(a,a+.20*Yv,.724,.724,dark,distant,18)
 call rod(a+.20*Yv,a+1.14*Yv,.433,.433,[230.,157.,82.],distant,16)
 call rod(a+1.14*Yv,a+1.57*Yv,.584,.052,tile,distant,18)
 call rod(a+1.57*Yv,a+1.98*Yv,.040,.023,dark,distant,8)
 do i=1,9
   u=tau*i/9.
   b=a+.437*[cos(u),0.,sin(u)]
   call rod(b,b+1.18*Yv,.038,.038,dark,distant,5)
 end do
end if
call yacht(2.6,-29.,1.09,.false.)
call yacht(11.3,-18.1,.71,.true.)
call yacht(29.8,-22.,1.15,.false.)
! Two gliding gulls above the distant point.
do i=1,3
 a=[4.9-2.79*i-travel-.87*t,6.88+.98*sin(2.4*i+.4*t),-24.-2.5*i]
 do j=-1,1,2
   s=real(j)
   phase=.62*sin(5.*t-.84*i)
   d=a+[.383*s,.202+.144*phase,.117]
   e=a+[.79*s,.078+.63*phase,.093]
   call tube(a,a+.102*Yv,d,d,.045,.052,stone,distant,6,5)
   call tube(d,d+.200*s*Xv,e-.168*s*Xv,e,.052,.004,stone,distant,6,5)
 end do
end do
end subroutine
function wash(u,w,heat,flow)result(p)
real,intent(in)::u,w,heat,flow
real::p(3),peak,mask,h,roll,xx,spray,split
mask=max(.0001,1.-u*u)**.64
roll=noise(4.*u+.40*t,1.2*w+.53*t)
split=noise(18.*u-.54*t,.85*w-.43*t)
spray=noise(74.*u,1.34*w-.89*t)
peak=mask*(1.98+.94*(roll-.5)+.53*(split-.5)*w+.48*(spray-.5)*w**3+.28*sin(7.*u))
h=heat*peak+.08+.15*mask
xx=6.63-travel+u*(2.27+.48*heat*w)+.63*w*w*heat+.19*sin(4.*w+2.*u)
p=[xx,.37+w*h+.065*sin(4.*u+2.4*w),-4.6+.97*w+.34*sin(pi*w)+.28*(roll-.5)+flow]
end function
subroutine breaker()
integer,parameter::nu=248,nw=72
real::heat,flow,u,w,r,stretch,p(3,0:nu,0:nw),c(3,0:nu,0:nw),ridge,streak,pop,launch,age,base
real::a(3),b(3),d(3),e(3),q(3),f(3),g(3),crest(3),speed(3),spray(3),mist,filament,x,y
integer::i,j
if(t<2.58.or.t>4.96)return
heat=pulse(2.61,3.247,3.31,4.215,t)
flow=.20*smooth(2.68,3.37,t)
do j=0,nw
 w=j/real(nw)
 do i=0,nu
   u=2.*i/nu-1.
   p(:,i,j)=wash(u,w,heat,flow)
   x=u+.131*w+.055*w*w+.026*sin(4.*w+t)
   y=w+.033*cos(21.*u+2.*t)
   ridge=noise(18.*x+1.08*w,3.5*y-3.23*t)
   streak=noise(79.*x+1.4*ridge,18.4*y-12.8*t)
   filament=noise(48.*x-1.7*ridge+.6*streak,8.9*y-6.3*t)
   mist=clamp(.37*ridge+.27*streak+.36*filament)
   c(:,i,j)=mix([30.,147.,158.],[122.,218.,206.],ridge)
   c(:,i,j)=mix(c(:,i,j),[235.,255.,242.],smooth(.48,.75,mist+.34*w*w))
   c(:,i,j)=mix(c(:,i,j),[282.,243.,177.],smooth(.75,1.,w)*(.42+.46*streak))
 end do
end do
call grid(p,c,distant,1.,.false.)
do i=1,615
 u=hash(202*i+91)*1.92-.96
 w=.75+hash(109*i+63)*.304
 crest=wash(u,w,heat,flow)
 r=(.009+.049*hash(407*i+86))*(.64+.36*heat)
 a=crest+(hash(i*302)-.5)*.117*Xv+.04*Zv
 call oval(a,r*1.32*Xv,r*1.20*Yv,r*Zv,mix([210.,245.,233.],milk*1.08,hash(i+632)),distant,6,3)
end do
do i=1,139
 u=1.87*hash(119*i+18)-.94
 a=wash(u,.72,heat,flow)+.17*Zv
 b=wash(u,.984,heat,flow)+.095*Zv
 q=(.18+.47*hash(92*i))*[u+.31,.89,.12]
 d=b+q*heat
 r=(.008+.020*hash(139*i))*heat
 call tube(a,mix(a,b,.66),b,d,r,.002,mix(foam,milk,hash(84*i)),distant,5,6)
 call ball(d,.59*r,milk,distant,6)
end do
! Filaments break free in a ballistic fan. Every drop has a persistent launch time.
do i=1,2450
 launch=2.746+.552*hash(i*127+58)
 age=t-launch
 if(age<=0.)cycle
 u=2.*hash(i*17+138)-1.
 base=max(0.,1.-u*u)
 pop=.39+.60*hash(i*79+95)**1.75
 speed=[3.54*u+.64+1.08*(hash(23*i)-.5),(4.4+5.90*pop)*(.73+.27*base),1.07+1.37*hash(i*53)]
 a=[6.58-travel+1.92*u,.57+.39*base,-4.67+.40*hash(i*153)]
 q=a+speed*age-6.83*age*age*Yv
 if(q(2)<.75)cycle
 e=unit(speed-13.66*age*Yv)
 f=unit(cross(e,Zv));g=cross(e,f)
 r=(.004+.027*hash(i*193)**3)*(.59+.41*base)*smooth(.74,1.11,q(2))
 stretch=min(.079,r*(1.15+.32*norm2(speed-13.66*age*Yv)))
 spray=mix([174.,229.,231.],[440.,342.,215.],hash(95*i+141)**1.24)
 call oval(q,f*r,e*stretch,g*r,spray,surf,6,4)
end do
end subroutine
end module littoral
