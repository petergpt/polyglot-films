module delta
  use brush
  implicit none
  private
  public :: flood
  integer,parameter:: strands=16,bins=8192
  real,save:: path(strands,0:bins),width(strands,0:bins)
  logical, save:: first=.true.
contains
  ! Store the axes of the river branches against along-valley distance.
  subroutine distributaries
    integer::i,k
    real::u,offset,mouth,spread,sway,q,p,f,shoal,meander,v,wid
    do i=0,bins
      u=(i-bins/2)*4./bins*.687
      mouth=ramp(-.81,.45,u)
      spread=.91+.35*mouth+.347*sin(u*5.16+.71)
      sway=.131*sin(6.83*u+5.1)+.064*sin(9.73*u+1.43)
      do k=1,strands
        offset=(k-8.4)*.085
        meander=.102+.056*rnd(34*k)
        q=rnd(k*23)*tau
        p=rnd(k*13)*tau
        f=sin((5.13+.097*k)*u+q)
        shoal=.048*sin(12.31*u+p)+.076*(fb3(5.46*u+7.*k,1.72*k)-.5)+.015*(fb3(16.3*u-3.*k,2.74*k)-.5)
        v=sway+offset*spread+meander*f+shoal
        wid=(.013+.046*rnd(k*6))*(.251+.911*sq(sin(u*(3.36+.16*k)+p)))
        if(k==8.or.k==9)wid=wid+.049+.028*sin(11.*u+q)
        if(k==5.or.k==14)wid=wid+.019
        if(mod(k,3)==0)wid=wid*.397
        path(k,i)=v
        width(k,i)=wid
      enddo
    enddo
    first=.false.
  endsubroutine
  subroutine estuary(t)
    real,intent(in)::t
    integer::i,j,k,ia
    real::x,y,u,v,a,b,q,g,f,cosine,sine,roll,depth,us,vs,offset,bar,bed,large,small,foam,polish
    real::angle,tidal,ice,scale,dist,ca,cb,old,trace,sand,mud,mineral
    real::d,hw,wetline,wave,whitecap,grass,salt,curr,rush,slow,dune
    real::azure(3),green(3),ochre(3),silt(3),sea(3),terra(3),c(3),lace(3)
    if(first)call distributaries
    roll=-.642+.289*t
    scale=1.11-.229*t
    sine=sin(roll)*scale;cosine=cos(roll)*scale
    do j=1,h
      y=(j-.5)*px-.5
      do i=1,w
        x=(i-.5)*px-cx
        u=x*cosine+y*sine-.551*t+.213
        v=y*cosine-x*sine+.047*t
        q=fbm(9.33*u,10.92*v)
        g=fbm(21.9*u+q*.71,28.13*v+q*.89)
        f=fb3(79.41*u+g*1.34,103.6*v+q)
        a=fb3(4.63*u,8.22*v)
        b=fb3(4.63*u+37.3,7.36*v+2.*a)
        us=u+.077*(a-.5)+.019*(g-.5)
        vs=v+.048*(b-.52)+.021*(q-.43)+.009*(f-.5)
        ca=sat(us*.25+.5)*(bins-.001)
        ia=min(bins-1,int(ca))
        cb=ca-ia
        depth=-10.;hw=0.
        do k=1,strands
          offset=vs-mix(path(k,ia),path(k,ia+1),cb)
          bar=mix(width(k,ia),width(k,ia+1),cb)
          dist=bar-abs(offset)
          d=max(.017,bar*.881)
          ice=max(0.,d-abs(depth-dist))/d
          depth=max(dist,depth)+ice*ice*ice*d/6.
        enddo
        old=depth
        small=noise(u*400.,v*397.)
        bed=.016*(g-.5)+.0038*(f-.5)+.0019*(small-.5)
        old=old+bed
        ! A flood front rolls up some channels faster than others.
        angle=-u+1.316-2.477*t+.181*(a-.5)+.056*(q-.5)+.028*(g-.5)+.009*(f-.5)
        wave=angle+.8*(old-.021)-.288*abs(v)
        tidal=ramp(.031,-.014,wave)*(.863+.271*q)
        wetline=.028*tidal
        depth=old+wetline
        sand=fb3(11.43*u+q,38.72*v+3.26*g)
        dune=fb3(21.17*u+.814*g,158.16*old+4.31*q+.41*f)
        mineral=.313*a+.356*q+.214*sand+.117*f
        if(depth<.003)then
          salt=ramp(-.024,-.005,old+.012*(dune-.5))
          mud=ramp(.67,.33,mineral)
          ochre=mix([.372,.121,.047],[.985,.717,.441],ramp(.222,.737,mineral+.29*(dune-.52)))
          green=mix([.091,.137,.097],[.418,.461,.183],ramp(.27,.67,.324*sand+.314*small+.286*g+.174*q))
          grass=ramp(.447,.585,1.-mineral+.094*(sand-.5)+.239*(g-.5))*ramp(-.019,-.128,old+.071*(q-.5))
          terra=mix(ochre,green,grass)*(.813+.167*small+.206*dune)
          terra=mix(terra,[.977,.907,.725],salt*(.571+.164*f))
          terra=terra*(1.-.39*ramp(-.007,.0,depth))
          terra=terra*(.974+.042*sin(old*392.+dune*4.9+g+2.1*f))
          c=terra
        endif
        if(depth>-.003)then
          curr=u-.29*t
          rush=fb3(54.*curr+2.46*a,113.*v+1.83*q+6.57*u)
          slow=fb3(16.41*curr+g,44.32*v+7.16*a)
          trace=fb3(35.7*curr+2.*g,141.*old+4.77*q+2.13*slow)
          azure=mix([.023,.138,.154],[.029,.332,.389],ramp(.103,.013,depth+.036*(rush-.49)))
          silt=mix([.173,.571,.562],[.763,.776,.591],ramp(.048,-.004,depth+.02*(f-.5)))
          sea=mix(azure,silt,ramp(.041,.001,depth+.023*(slow-.5)+.013*(trace-.5)))
          sea=sea*(.791+.196*trace+.216*rush)
          sea=sea+[.207,.425,.431]*tidal*(.142+.841*ramp(.373,.72,slow+.39*(trace-.5)))
          polish=ramp(.646,.874,rush+.124*small)*gauss((x+.351-.52*t)/.571,(y+.239)/.438)
          sea=sea+[.859,.772,.699]*polish
          whitecap=exp(-sq(wave/.011))*ramp(.23,.64,.48*rush+.34*small+.18*trace)
          lace=[.935,1.073,1.142]
          foam=ramp(.641,.78,.561*rush+.43*trace+.064*small)
          sea=sea+lace*((.214+.269*tidal)*foam+1.03*whitecap)
          if(depth<.003)then
            c=mix(c,sea,ramp(-.002,.002,depth))
          else
            c=sea
          endif
        endif
        large=fb3(2.483*u+1.17*t,2.82*v-.52*t)
        c=c*(.78+.112*q+.138*b+.142*ramp(.28,.71,large))
        c=mix(c,[.246,.427,.491],.118*ramp(.54,.941,large))
        pic(:,i,j)=c
      enddo
    enddo
  endsubroutine
  subroutine tern(x,y,r,heading,bank,beat,wind,shade)
    real,intent(in)::x,y,r,heading,bank,beat,wind
    logical,intent(in)::shade
    real::x0,y0,cp,sp,roll,p,q,u,a,c,s,feather,sun
    real::snow(3),silver(3),tip(3),belly(3),beak(3),ink(3),wing(3)
    integer::j,side,steps
    c=r*cos(heading);s=r*sin(heading)
    steps=max(6,nint(2.03*r*h))
    snow=[1.181,1.139,1.045]
    silver=[.491,.577,.646]
    tip=[.181,.248,.294]
    belly=[.794,.871,.879]
    beak=[1.182,.234,.047]
    ink=[.014,.039,.054]
    if(shade)then
      snow=ink;silver=ink;tip=ink;belly=ink;beak=ink;steps=max(4,steps/3)
    endif
    a=merge(.187,1.,shade)
    do side=-1,1,2
      roll=bank+side*beat*.591
      cp=cos(roll)
      sp=sin(roll)
      do j=0,steps
        u=real(j)/steps
        p=side*u*cp+sp*.026
        q=.048+.161*sin(u*2.81)-(.411+.153*beat)*u**2.62+.046*u*wind
        feather=(.144+.017*sin(15.*u))*(1.-.45*u)*sqrt(max(0.,1.-u**3))+.014*(1.-u)
        if(u>.413)feather=feather*(.974+.086*sin(u*104.))
        x0=x-s*p+c*q;y0=y+c*p+s*q
        wing=mix(snow,silver,sat(.36+.25*side+.19*u-.35*sp))
        wing=mix(wing,tip,ramp(.712,.937,u))
        sun=1.-.34*abs(sp)*u
        call stroke(x0-c*feather,y0-s*feather,x0+c*feather,y0+s*feather,1.39*r/steps,wing*sun,a)
        if(shade)cycle
        call stroke(x0+c*.573*feather,y0+s*.573*feather,x0+c*feather,y0+s*feather,.967*r/steps,snow*sun,.931)
      enddo
      call stroke(x-.171*c,y-.171*s,x-.431*c-s*side*.064,y-.431*s+c*side*.064,.044*r,belly,a)
      call stroke(x-.252*c,y-.252*s,x-.538*c-s*side*.083,y-.538*s+c*side*.083,.032*r,snow,a)
      call stroke(x-.421*c-s*side*.045,y-.421*s+c*side*.045,x-.639*c-s*side*.122,y-.639*s+c*side*.122,.017*r,snow,a)
    enddo
    call stroke(x-.295*c,y-.295*s,x+.268*c,y+.268*s,.076*r,belly,a)
    call stroke(x-.196*c,y-.196*s,x+.291*c,y+.291*s,.061*r,snow,a)
    call stroke(x+.306*c,y+.306*s,x+.541*c,y+.541*s,.024*r,beak,a)
    call stroke(x+.276*c,y+.276*s,x+.374*c,y+.374*s,.065*r,ink,a)
    if(.not.shade)then
      call stroke(x+.193*c,y+.193*s,x+.285*c,y+.285*s,.041*r,snow,1.)
      call stroke(x-.214*c-.031*s,y-.214*s+.031*c,x+.154*c-.032*s,y+.154*s+.032*c,.026*r,silver,.61)
      call stroke(x+.381*c,y+.381*s,x+.459*c,y+.459*s,.019*r,beak,.947)
    endif
  endsubroutine
  subroutine flood(t)
    real,intent(in)::t
    real::x,y,r,beat,bank,heading,p,q,lag,a,b,alt,speed,slide,wind
    integer::j,k,id,side
    bloom=.169;grain=.011;vignette=.291
    call estuary(t)
    do j=1,2
      do k=1,65
        id=k*41
        side=1-2*mod(k,2)
        p=k/65.
        q=.391+.83*rnd(id)
        lag=rnd(id+2)
        a=t+.12*rnd(id+3)
        b=7.7*a+3.*rnd(id+4)
        speed=1.22+.293*rnd(id+6)
        slide=.147*sin(5.36*a+lag)
        x=-.619+1.973*a+.181*(lag-.5)+.861*(p-.5)
        y=.808-.677*a+.131*sin(b*.754)+side*.531*abs(p-.51)+.452*(q-.891)
        r=.009+.012*rnd(id+7)**2
        alt=.039+.046*rnd(id+9)
        if(k>60)then
          p=(k-63.)/5.
          x=-.349+2.13*t+.579*p+.047*cos(7.*t+lag)
          y=.983-.864*t+.102*sin(6.31*t+1.23*p)+.471*p+.185*rnd(id+3)
          r=.051+.017*rnd(id+5)
          alt=.19
        endif
        heading=atan2(-.694+.383*cos(5.32*a+lag),1.613)+.231*sin(7.43*a+rnd(id+11))
        bank=.39*sin(b)+.136*cos(18.3*t+q)
        beat=sin(101.*a+26.*t*rnd(id+12))*(.73+.315*cos(10.*a+q))
        wind=.21+sin(8.*a)
        if(j==1)then
          call tern(x+.87*alt,y+alt,r*(1.-alt*1.74),heading,bank+.31,beat,wind,.true.)
        else
          call tern(x,y,r,heading,bank,beat,wind,.false.)
        endif
      enddo
    enddo
  endsubroutine
end module
