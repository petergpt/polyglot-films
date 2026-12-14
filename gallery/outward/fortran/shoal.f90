module shoal
 use optics
 use clouds,only:billow,seed_clouds
 implicit none
 private
 public::sound,breaking
contains
 ! The swells lose their short wavelengths first as the projected area of a pixel grows.
 pure real function level(x,z)result(y)
  real,intent(in)::x,z
  real::q,a,r,g,d
  q=noise(.372*x,.424*z+.042*t)
  a=noise(.74*x-1.83,.943*z+.067*t)
  r=.358*sin(.38*x+.927*z+.105*t+1.842*q+.337*a)
  r=r+.194*sin(-.52*x+1.56*z+.148*t+.951*q+.531*a)
  r=r+.087*sin(2.84*x-3.22*z-.207*t+2.16*a)+.061*sin(6.62*z+2.61*x+.209*t+1.78*q)
  r=r+.177*(noise(2.91*x,3.851*z+.139*t)-.49)
  d=z-3.44-.46*x+(t-64.)*.19+.79*(q-.5)+.29*(a-.5)
  g=exp(-sq(d/(1.672+.640*sign(1.,d)))-sq(x*.094))
  y=sea+r*(.841-.121*g)+g*(1.72+.711*q+.392*a)+1.38*exp(-sq((d-6.92+.5*a)/1.432)-sq((x-5.)*.186))
 endfunction
 subroutine sound
  integer::i,j,lo,hi,stop,cut
  real::u,x,y,z,ux,uz,v,p,yy,dx,dz,wake,foam,glint,lit,crest,band,spec
  real::d,q,rough,fresnel,salt,shade,ring,hot,shore,wall,eyeheight,sv,dk,ground
  real::dd,step,df,fade
  real::c(3),norm(3),refl(3),toward(3),sun(3),deep(3),pale(3),scatter(3),high(3),cold(3)
  real::d0,d1,yy0,relief,sed,hue,wd,shadow,az,fog,mist,ribbon,solar,dawn
  if(t<10.)return
  eyeheight=eye-sea
  sun=unit([-sin(sunaz),sunup,-cos(sunaz)])
  stop=max(1,int(hor*h))
  do i=1,w
    u=((i-.5)*px-ox)/f
    ux=cs*u-sn;uz=-sn*u-cs
    az=yaw-atan(u)
    hot=exp(-sq((az-sunaz)/.237))
    solar=exp(-sq((az-sunaz)/.114))
    dawn=exp(-sq((az-sunaz)/.361))
    ! Interpolate along each segment before shading subpixel facets, including vertical wave faces.
    hi=h
    q=1.247
    d=f*eyeheight/(q-hor)
    yy=q
    do while(q>hor+.00001)
      d0=d;yy0=yy
      d=f*eyeheight/(q-hor)
      x=sn*dist+ux*d;z=cs*dist+uz*d
      step=mix(.63,1.,ramp(42.,86.,d))*px
      q=q-step
      wd=ramp(72.,27.,d)
      y=sea
      if(wd>0.)y=sea+wd*(level(x,z)-sea)
      yy=hor+f*(eye-y)/d
      lo=max(stop,int(yy*h)+1)
      if(hi<lo)cycle
      do j=lo,hi
       v=(j-.5)*px
       p=sat((v-yy)/max(1.e-6,yy0-yy))
       d1=mix(d,d0,p)
       x=sn*dist+ux*d1;z=cs*dist+uz*d1
       y=eye+(hor-v)*d1/f
       dep(i,j)=d1
       fade=ramp(26.,64.,d1)
       fog=ramp(42.,198.,d1)
       if(fade>.0)then
         ! Long, broken horizontal reflections in the background and a path of setting sun.
         df=log(min(2800.,d1))
         dk=fb3(31.29*az,34.61*df-.143*t)
         mist=fb3(111.37*az,109.57*df-.17*t+5.36*dk)
         ribbon=mix(.48*dk+.52*mist,.5,ramp(228.,873.,d1))
         sv=exp(-sq((az-sunaz)/(.063+.21*ribbon)))
         cold=mix([.047,.152,.209],[.331,.339,.37],.12+.77*fog)
         cold=cold+(.12+.06*fog)*dawn*[1.3,.39,.016]
         cold=cold+(.31-.173*fog)*(ribbon-.464)*[.717,1.1,1.041]
         cold=cold+sv*[1.26,.682,.189]*ramp(.416,.808,ribbon)*(.64+.47*fog)
         cold=cold+solar*[.328,.191,.038]*(.63+fog)
         cold=cold+(.39+.65*hot)*ramp(.617,.78,ribbon)*[.412,.452,.461]
         cold=mix(cold,[.395,.33,.307]+[.68,.31,.109]*dawn,ramp(103.,502.,d1)*.59)
         cold=cold+[.152,.195,.166]*ramp(.589,.711,dk)*ramp(.541,.651,mist)*ramp(146.,47.,d1)
       endif
       if(fade>=1.)then
         pic(:,i,j)=cold
         cycle
       endif
       p=min(.13,.023+d1*.42*px)
       wd=ramp(72.,27.,d1)
       ground=level(x,z)
       dx=wd*(level(x+p,z)-ground)/p;dz=wd*(level(x,z+p)-ground)/p
       rough=fb3(3.91*x+seconds*.27,9.85*z+seconds*3.26)
       wake=fb3(1.106*x+1.56*rough,1.89*z+.113*t+1.21*rough)
       norm=unit([-dx+.138*(rough-.5),1.,-dz+.282*(wake-.5)])
       toward=unit([-ux,(eye-y)/d1,-uz])
       fresnel=.09+.64*(1.-sat(dot_product(toward,norm)))**3
       refl=2.*norm*dot_product(toward,norm)-toward
       glint=dot_product(refl,sun)
       crest=level_crest(x,z)
       ring=sqrt(sq(.24*x)+sq(.365*z))
       shore=ramp(2.36,.91,ring)
       wall=ramp(5.7,1.79,abs(x))*ramp(7.21,2.,abs(z))
       band=ramp(-.313,.783,y-sea)
       lit=sat(dot_product(norm,sun)*.65+.29)
       deep=mix([.015,.076,.114],[.024,.237,.261],.42*lit+.61*band)
       scatter=[.009,.252,.137]*(.45+.71*lit)*max(band*.43,crest)
       deep=(deep+scatter)*(.693+.53*wake+.135*rough)
       high=mix([.422,.497,.535],[.127,.218,.318],ramp(-.02,.78,refl(2)))*(.837+.24*rough)
       high=high+[.513,.211,.037]*(.17+.83*hot)*ramp(.584,.074,refl(2))
       c=mix(deep,high,fresnel)
       spec=ramp(.91,1.002,glint)**3*(.36+.493*hot)+1.83*ramp(.991,1.002,glint)
       c=c+spec*[1.14,.609,.197]*(.437+.673*rough)+hot*[.192,.095,.031]*fresnel
       c=c*(1.-.36*wall)
       salt=.52*wake+.36*rough+.12*noise(15.22*x+2.64*wake,18.86*z+seconds*2.18)
       foam=sat(.652*shore+.68*ramp(.24,.84,crest)*(.23+.77*band)+.441*ramp(.155,.663,y-sea)+.086)
       foam=ramp(.713-.313*foam,.804-.269*foam,salt)*ramp(.056,.47,foam)
       foam=max(foam,ramp(1.977,2.671,y-sea)*(.39+.67*rough))
       pale=mix([.322,.499,.537],[.956,.883,.736],sat(.09+.54*lit+hot*.15+band*.21+.16*crest))
       c=mix(c,pale*(.784+.352*rough),foam)
       if(fade>0.)c=mix(c,cold,fade)
       pic(:,i,j)=c
      enddo
      hi=lo-1
      if(hi<stop)exit
    enddo
    do j=stop,hi
     pic(:,i,j)=pic(:,i,hi+1)
    enddo
    if(t<43.)cycle
    ! Granite stack and shattered outliers. A narrow frustum limits these samples to the reef.
    if(abs(u)>(13./max(4.,dist-9.)))cycle
    hi=h
    d=max(1.,dist-8.9)
    dd=max(.011,.48*dist*px/f)
    do while(d<dist+7.54)
      x=sn*dist+ux*d;z=cs*dist+uz*d
      if(abs(x)>13..or.abs(z)>7.3)then
       d=d+.087;cycle
      endif
      if(abs(x)<6..and.abs(z)<4.8)then
       d=d+dd
      else
       d=d+dd*1.55
      endif
      y=scree(x,z)
      if(y<sea-.79)cycle
      yy=hor+f*(eye-y)/d
      lo=max(1,int(yy*h)+1)
      if(lo>hi)cycle
      cut=hi;hi=lo-1
      if(dep(i,lo)<=d)cycle
      p=.021
      dx=(scree(x+p,z)-y)/p;dz=(scree(x,z+p)-y)/p
      norm=unit([-dx,1.,-dz])
      lit=.51*sat(dot_product(norm,sun)+.24)+.27*sat(-.61*norm(1)+.35*norm(2)+.27*norm(3))
      shade=sat(norm(2))
      do j=lo,cut
       if(dep(i,j)<d)exit
       yy=eye-d*((j-.5)*px-hor)/f
       sed=yy-.352*x+.171*z
       hue=fb3(3.06*x+1.82*z-yy,7.39*sed)
       wd=ridge(7.17*x+3.55*z,13.84*sed)
       relief=fb3(16.3*x-5.46*sed,16.3*z+3.1*yy)
       shadow=.26+.87*ramp(.21,.64,wd*.39+.42*hue+.29*relief)
       c=mix([.043,.05,.076],[.416,.349,.311],lit*.96+shade*.149)
       c=c+[.54,.254,.071]*lit**2
       c=mix(c,[.106,.124,.077]+lit*[.439,.26,.03],shade*ramp(-11.,-9.3,yy))
       c=c*shadow*(.95+.49*relief)
       c=c+[.207,.239,.225]*ramp(-11.21,-12.42,yy)*ramp(.36,.66,relief)
       c=c+[.087,.111,.116]*ramp(.372,.446,wd)*shade
       dep(i,j)=d;pic(:,i,j)=c
      enddo
    enddo
  enddo
 endsubroutine

 pure real function level_crest(x,z)
  real,intent(in)::x,z
  real::q
  q=z-3.44-.46*x+(t-64.)*.19
  level_crest=exp(-sq((q-.63)/1.44)-sq(.095*x))+.64*exp(-sq((q-6.86)/1.73)-sq((x-5.)*.158))
 endfunction

 pure real function scree(x,z)result(bed)
  real,intent(in)::x,z
  real::a,b,r,p,q,k,s,steep,g,outer,vein
  r=max(abs(x+.18*z)*.235,abs(z)*.392,.158*abs(x)+.282*abs(z))
  a=noise(1.26*x,.87*z)
  b=noise(2.36*x-.49*z,.31*x+1.73*z)
  p=noise(5.99*x+1.61*z,5.09*z)
  k=.242*(a-.5)+.176*(b-.5)+.061*(p-.5)
  g=sq((x+5.89)/2.25)+sq((z+.163*x+2.45)/1.47)
  q=sq((x-6.76)/2.64)+sq((z+.13*x+.912)/2.21)
  s=sq((x+9.03)/1.45)+sq((z-1.578)/2.019)
  outer=max(1.71-1.92*g,2.2-2.74*q,1.12-1.46*s)
  outer=sea+outer+.71*(a-.74)+.49*(b-.41)+.31*(p-.493)
  vein=fract((x-.44*z)*1.43+.45*a+.117*p)
  steep=ramp(.39,.77,r)
  bed=-9.165-.45*r-.74*ramp(.426,.898,r+k)-2.22*ramp(.89,1.17,r+k)-3.96*max(0.,r-1.22) &
       +steep*(1.21*(a-.38)+.62*(b-.5)+.279*(p-.5)+.159*vein)
  bed=max(outer,bed)
 endfunction

 subroutine breaking
  integer::i,k,b,seed,iteration
  real::a,age,span,duration,energy,arc,r,x,z,dd,dx,dz,dy,wet,q,vx,mist,lift,wind
  real::s,amp,vol,plume,lit,speed
  real::p(3),c(3),col(3),rim(3),tip(3)
  if(t<49.)return
  call seed_clouds
  ! Spindrift lofted from the face of the advancing green wall.
  do k=1,342
    seed=k*137
    x=25.*(rnd(seed)-.5)
    z=3.44+.46*x-(t-64.)*.19
    do i=1,4
     b=seed+i
     s=fract(.054*t+rnd(b+3))
     dx=x+s*(.916+.92*rnd(b+13))
     dz=z-.172+.55*s+.217*(rnd(b+45)-.5)
     dy=level(x,z)+(.195+.63*rnd(b+74))*s-.07
     if(dy<sea+.73)cycle
     p=project(dx,dy,dz)
     if(p(3)<3..or.p(2)>1.11.or.p(1)<-.10.or.p(1)>ar+.10)cycle
     q=f/p(3)
     r=q*(.098+.194*rnd(b+113)+.085*s)
     vol=sin(pi*s)*ramp(sea+.73,sea+2.31,dy)*ramp(116.,85.,t)
     c=[.519,.646,.661]+[.403,.218,.109]*rnd(b+27)
     call billow(p(1),p(2),r*1.61,r,b,-.44-.36*s,c,[.265,.247,.182],vol*.596,black,p(3),.167)
    enddo
  enddo
  ! Successive impacts along the lip of the reef. The fast white jets are backlit,
  ! and break up over a bed of denser turquoise water. Smaller outliers answer later.
  do iteration=0,2
   do k=1,55
    seed=k*203+iteration*301
    a=-1.52+.055*k
    call impact(a,iteration,x,z,age,energy)
    age=age-2.61*rnd(seed+1)
    if(age<-.94.or.age>66.)cycle
    amp=.61+.494*rnd(seed)
    span=.45+.59*rnd(seed+3)
    wind=.551+1.214*rnd(seed+19)
    forjets: do i=1,33
     b=seed+i
     dd=age-6.81*rnd(b+49)
     if(dd<=0.)cycle
     plume=rnd(b+98)
     speed=.18+.91*plume
     lift=energy*speed*(.661+.416*amp)
     duration=19.+6.68*rnd(b+194)+sqrt(lift)*7.18
     arc=dd/duration
     if(arc>=1.082)cycle
     wet=ramp(1.084,.53,arc)*ramp(0.,.074,arc)
     dx=x+.384*(rnd(b+570)-.5)+arc*(.913*sin(a)+wind+1.326*(rnd(b+1)-.51))+1.47*arc*arc
     dz=z+.61*arc+.21*rnd(b+256)+arc*(rnd(b+44)-.28)
     dy=sea+.319+4.*lift*arc*(1.-arc)
     p=project(dx,dy,dz)
     if(p(2)>1.17.or.p(1)<-.16.or.p(1)>ar+.16)cycle
     q=f/p(3)
     mist=ramp(sea+.176,sea+4.64,dy)
     r=q*(.131+.52*rnd(b+13)+.29*arc)*span*(1.25-.53*plume)
     lit=.49+.34*noise(x*1.64,dy*.88)-.28*abs(sin(a+.94))
     col=mix([.154,.322,.365],[.688,.636,.541],mist)
     col=col*(.823+.414*lit+.127*plume)
     rim=[.404,.344,.239]+mist*[.261,.236,.153]
     tip=[.164,.226,.219]
     vol=wet*(.351+.484*(1.-plume))
     call billow(p(1),p(2),r,r*(1.475-.51*arc),b,.7*b+arc*(rnd(b+244)-.48)*2.2,col,rim,vol,tip,p(3),.139)
    enddo forjets
   enddo
   ! Detached droplets, long filaments and warmer sunlit flecks at the very top.
   do i=1,4700
    b=253*iteration+i*19
    a=-1.5+2.99*rnd(b)
    call impact(a,iteration,x,z,age,energy)
    age=age-6.41*rnd(b+1)
    if(age<0.)cycle
    energy=energy*(.583+.68*rnd(b+5))
    duration=24.+7.85*rnd(b+193)+sqrt(energy)*7.76
    arc=age/duration
    if(arc>1.02)cycle
    vx=(1.38*sin(a)+4.167*(rnd(b+212)-.236))
    dx=x+arc*vx+1.495*arc*arc
    dz=z+.71*arc+.45*rnd(b+311)+arc*(rnd(b+14)-.28)
    dy=sea+.27+4.*energy*arc*(1.-arc)
    p=project(dx,dy,dz)
    q=f/p(3);r=(.003+.022*sq(rnd(b+12)))*q
    c=mix([.478,.648,.651],[1.35,1.061,.721],rnd(b+79))
    dd=(.163+.283*rnd(b+13))*q/duration
    call stroke(p(1),p(2),p(1)+dd*(vx+2.99*arc),p(2)-dd*8.*energy*(.5-arc),r,c,.646*ramp(1.01,.627,arc),p(3))
   enddo
  enddo
 endsubroutine

 pure subroutine impact(a,iteration,x,z,age,energy)
  real,intent(in)::a
  integer,intent(in)::iteration
  real,intent(out)::x,z,age,energy
  x=3.874*sin(a)
  z=2.572*cos(a)+.374
  age=t-(64.+(3.44+.46*x-z)/.19)
  energy=1.943+3.78*exp(-sq((a+.614)/.393))+1.79*exp(-sq((a-.368)/.369))+.51*sin(18.23*a)
  select case(iteration)
   case(0)
    x=x*.54-6.12;z=z*.67-1.38
    age=t-(59.1+a*4.872)
    energy=energy*.388
   case(2)
    x=x*.84+4.196;z=z*.86-1.113
    age=t-(108.3+a*6.35)
    energy=energy*.72
  endselect
 endsubroutine
end module
