module storm
  use brush
  use clouds
  implicit none
contains
  recursive subroutine fork(seed,xa,ya,xb,yb,r,a,level,forking)
    integer,intent(in)::seed,level,forking
    real,intent(in)::xa,ya,xb,yb,r,a
    real::x,y,dx,dy,branch,tip
    integer::sd
    if(level==0)then
      call stroke(xa,ya,xb,yb,r*8.,[.22,.31,.58],-a*.142)
      call stroke(xa,ya,xb,yb,r*2.8,[.50,.66,1.],-a*.37)
      call stroke(xa,ya,xb,yb,r,[1.,1.,1.],-a*3.2)
      return
    endif
    sd=iand(seed*37,65535)+99
    dx=xb-xa;dy=yb-ya
    x=.5*(xa+xb)+(rnd(sd)-.5)*dy*.85
    y=.5*(ya+yb)+(rnd(sd+1)-.5)*dx*.91
    if(level>=3.and.level<=6.and.forking>0.and.rnd(sd+2)>.51)then
      branch=(rnd(sd+3)-.5)*3.04
      tip=.60+rnd(sd+4)
      call fork(sd+2,x,y,x+branch*dy+.5*dx,min(.755,y+tip*dy),r*.46,a*.67,level-1,forking-1)
    endif
    call fork(sd+3,xa,ya,x,y,r,a,level-1,forking)
    call fork(sd+1,x,y,xb,yb,r,a,level-1,forking)
  endsubroutine
  subroutine prairie(t,flash)
    real,intent(in)::t,flash
    integer::i,j,k,l,ii
    real::x,y,u,v,edge,sh,sw,sg,shine,tone,dx,dy,osc,slip,wd,lim,blade,stem,phase,g,age
    real::c(3),dark(3),light(3)
    dark=[.052,.085,.089];light=[.711,.527,.22]
    do i=1,w
      x=(i-.5)*px
      edge=.757-.018*fbm(7.*x-.057*t,11.)-.005*noise(119.*x-1.11*t,33.)
      do j=max(1,ceiling(edge*h)),h
        y=(j-.5)*px
        v=max(.0045,y-.741);u=(x-.786)/v-t*1.19
        wd=.61/v
        sw=fb3(.86*u-3.12*t,wd)
        sg=mix(.46,noise(9.*u-11.*t-sw,wd*2.7),ramp(.012,.105,v))
        tone=.276+.35*sw+.29*sg
        slip=.11*sin(u*3.21)+.18*sin(5.5*u+.89*wd)
        shine=ramp(.31,.82,tone+slip*.46)
        sh=.56+.76*exp(-64.*sq(y-.828))+.56*gauss((x-.22)/.31,(y-.84)/.18)
        blade=.42+.45*fb3(u*.31-1.64*t,wd*.3+.5*sw)
        c=mix(dark,[.57,.422,.169]+.075*flash,shine*sh*blade)
        c=c*(.78+.36*noise(411.*x,421.*y))
        c=mix([.25,.221,.142]+.07*flash,c,ramp(.016,.092,v))
        pic(:,i,j)=c
      enddo
      y=edge-.0065*noise(23.*x,12.)-.003*noise(199.*x,71.)
      do j=max(1,int(y*h)),min(h,ceiling(edge*h)+1)
        pic(:,i,j)=dark+.056+.037*flash
      enddo
    enddo
    ! A distant barn and a pair of silos for scale.
    x=.317+.014*t
    y=.751
    wd=.055
    do i=max(1,int((x-wd)*h)),min(w,int((x+wd)*h))
      u=((i-.5)*px-x)/wd
      lim=y-wd*(.491+.30*max(0.,1.-abs(u+.58)/.433))
      if(u>-.58)lim=min(lim,y-wd*(.794-.121*(u+.58)))
      do j=ceiling(lim*h),ceiling(y*h)
        c=[.144,.112,.095]+.053*flash
        if(u<-.177)c=c*.53
        if((j-.5)*px<lim+.002 .or. ((j-.5)*px<y-.024.and.u>-.58+((j-.5)*px/.055-(y-.044)/.055)*1.23))c=[.198,.213,.205]+.027*flash
        if(abs(u+.582)<.165.and.j>(y-.018)*h)c=dark*.51
        if(u>.905)c=dark
        pic(:,i,j)=c
      enddo
    enddo
    do k=1,2
      u=x+.071+.024*(k-1)
      call stroke(u,y-.036,u,y-.013,.0103,dark+.036,1.)
      call stroke(u-.006,y-.036,u-.006,y-.009,.00207,dark+.119,.67)
      call dab(u,y-.039,.0103,.0084,dark+.067,1.,2)
      call stroke(u,y-.047,u,y-.050,.0008,dark,.83)
    enddo
    do k=1,5
      u=x-.011+k*.011
      call dab(u,y-.018,.0018,.0023,[1.62,.68,.124],-.62,2)
      call dab(u,y-.018,.008,.007,[1.,.41,.087],-.10)
    enddo
    do i=1,w
      x=(i-.5)*px-.013*t
      y=.751-.023*fbm(47.*x,6.)-.006*rnd(int(x*892.))
      do j=ceiling(y*h),ceiling((.7483+.003*noise(131.*x,11.))*h)
        c=dark*(.61+.53*noise(126.*x,.073*j))+.023*flash
        pic(:,i,j)=c
      enddo
    enddo
    ! Several depth strata of actual grass blades.
    do k=1,21900
      ii=k*19
      v=real(k)/21900.
      age=fract(rnd(ii)+.16*t*(.28+v))
      x=-.22+(ar+.54)*age
      y=.785+.314*v+.043*rnd(ii+1)
      phase=8.*x-14.2*t+v*5.9
      g=.5+.39*sin(phase)+.11*sin(phase*3.-v*9.)
      osc=sin(10.*t+3.*v+5.*x)
      dy=(.012+.159*v*v)*(.41+.97*rnd(ii+3))
      dx=dy*(.156+.56*g+.24*rnd(ii+2)+.138*osc)
      dy=dy*sqrt(max(.33,1.-.55*sq(dx/dy)))
      stem=.00034+.00062*v*v
      blade=.04+.49*rnd(ii+4)**2+.23*sq(g)+.14*(1.-x/ar)
      c=mix([.03,.048,.057],light,blade)*(.72+.23*flash+.21*sq(v))
      call stroke(x,y,x+.27*dx,y-.62*dy,stem,c*.58,.85)
      call stroke(x+.27*dx,y-.62*dy,x+dx,y-dy,.65*stem,c,.96)
      if(rnd(ii+5)>.71)then
        call stroke(x+.94*dx,y-.97*dy,x+1.18*dx,y-dy*1.12,stem*1.52,c*1.38,.83)
        do l=1,7
          g=l/7.
          u=x+dx*(.934+.253*g)
          wd=y-dy*(.975+.146*g)
          call stroke(u,wd,u+.083*dx,wd-.042*dy+(-1)**l*stem*2.2,stem*.706,c*(1.2+.42*rnd(ii+l)),.90)
        enddo
      endif
    enddo
    ! Close seed chaff banks in the gust.
    do k=1,307
      ii=k*43
      airmass: block
        real::z,q
        z=rnd(ii+3)
        x=-.2+2.36*fract(rnd(ii+1)+(.61+z*.81)*t)
        y=.92-.23*rnd(ii)+sin(13.*t+7.*x+37.*z)*.03
        q=(.003+.008*z)*sin(29.*t+rnd(ii+2)*pi)
        c=mix(dark,light,sq(rnd(11*ii)))
        call stroke(x,y,x+q,y+q*sin(8.*x+tau*5.*t),.00037+.0012*z**5,c,.48+.33*z)
      endblock airmass
    enddo
  endsubroutine
  subroutine squall(t)
    real,intent(in)::t
    real::x,y,dx,dy,xx,yy,u,v,s,q,phase,warp,shear,f,edge,density,flank,shine,base,core,flash,forklight,crown
    real::c(3),sun(3),dusk(3),mottle(3),tor(3),undertone(3),rain,rad,angle,alpha,ax,dark,fall,low
    integer::i,j,k,idx
    call seed_clouds
    flash=exp(-sq((t-.347)/.020))+.26*exp(-sq((t-.381)/.038))
    forklight=exp(-sq((t-.348)/.014))+.22*exp(-sq((t-.394)/.020))
    crown=exp(-sq((t-.782)/.047))
    bloom=.36;vignette=.42
    sun=[1.15,.765,.438];dusk=[.426,.523,.527];undertone=[.095,.151,.196]
    do j=1,min(h,ceiling(.78*h))
      y=(j-.5)*px
      do i=1,w
        x=(i-.5)*px
        dx=x-.914-.040*t
        u=x-.096*t-.13*y
        v=y+.035*t
        f=fbm(u*4.67,v*10.6)
        q=fb3(12.3*u+1.54*f,30.4*v+.57*f)
        s=exp(-sq((x-.31)/.52)-sq((y-.70)/.174))
        low=ramp(.39,.756,y)
        c=mix([.173,.26,.36],dusk,low)
        c=mix(c,sun,s*(.53+.30*low))
        c=c*(.76+.36*f+.14*q)
        rain=fb3((x+.18*y-.014*t)*81.,y*.62-t*.51)*.42+noise(34.*u,1.2)*.58
        rain=rain*.55+.31*noise(u*7.+.4,.84)+.18*noise(3.*u,1.54*y)
        phase=ramp(.57,.81,y)
        c=mix(c,[.15,.231,.26],ramp(.195,.792,rain)*(.55+.264*ramp(.56,1.55,x)))
        c=c+[.125,.159,.216]*flash*gauss((x-.56)/.28,(y-.57)/.32)
        ! Elliptical cloud shelves, stretched tangentially and broken by the updraft.
        warp=fbm(dx*4.4-.38*t,11.53*y+f+.25*t)
        shear=.29*t+.051*sin(y*36.+1.27*t)+.046*warp
        edge=.558-.132*dx*dx-.083*dx**4+.044*(warp-.50)+.026*(q-.5)+.029*sin(4.1*dx+.42*t)
        v=edge-y
        if(v>-.089)then
          u=dx-shear
          zz: block
            real::a1,a2,a3,b1,mid,crease,tilt,shadow,ring,skyglow
            b1=(v+.013*(f-.5)+.014*(q-.5))
            a1=fbm(u*3.14,b1*19.24+11.*t*.022)
            a2=fbm((u-.16*t)*10.5+a1*2.,b1*53.8+1.2*a1)
            a3=fb3((u-.31*t)*35.6+q,b1*132.+a1*3.)
            mid=.61*a1+.27*a2+.12*a3
            tilt=(v-.005+.044*(mid-.5)+.036*(f-.5)+.031*sin(3.07*x+1.41*t)*v)*(7.9+dx*.57)
            ring=sin(tau*tilt-.04)**2
            crease=fract(tilt+.09)
            shadow=ramp(.08,.49,crease)*ramp(.985,.60,crease)
            ring=exp(-sq((crease-.28)/.193))+.024*(crease-.5)
            skyglow=.43+.57*sat(.45-dx*.61)
            density=ramp(-.018,.019,b1+.084*(mid-.5))
            flank=exp(-sq((x-1.17)/.49)-sq((y-.49)/.18))
            shine=ramp(.28,.70,mid)*(.44+.53*ring)*(.55+.45*skyglow)
            shine=shine+.37*exp(-sq(v/.04))-.18*shadow-.17*flank
            shine=shine+.16*ramp(.37,.0,y)+.25*(a2-.42)+.17*(q-.40)
            shine=max(-.07,shine)
            mottle=[.077,.112,.136]+[.398,.458,.497]*shine
            mottle=mottle+[.245,.169,.087]*s*ramp(.147,.005,v)*(1.09-.53*shadow)
            mottle=mottle+[.34,.47,.77]*flash*gauss((x-.56)/.289,(y-.423)/.128)*(.52+.63*a2)
            mottle=mottle+[.493,.704,.887]*crown*gauss((x-1.48)/.43,(y-.34)/.179)*(.29+.77*mid)
            c=mix(c,mottle,density)
          endblock zz
        endif
        ! Vortex curvature and turbulent fall streaks.
        if(y>.375 .and. x>.527)then
          dy=sat((y-.447)/.307)
          ax=1.059+.111*t+.076*sin(6.4*dy-3.*t)*dy+.044*sin(2.9*dy-2.*t)
          rad=(.082+.261*(1.-dy)**3+.022*sin(6.*t+1.)+.015*(warp-.5))
          rad=rad*(.67+.44*ramp(.17,.72,t))
          shear=(x-ax)/rad
          xx=(x-ax)/max(.097,rad)
          yy=y*4.37+sq(xx)*.15+xx*.055
          angle=atan(xx*1.27)+3.28*t
          base=fbm(angle*1.64,yy*2.61+.53*t)
          core=fb3(angle*7.7+base,yy*10.8+1.99*t)
          density=abs(shear)+.37*(base-.51)+.173*(q-.5)
          dark=ramp(1.15,.69,density)*ramp(.392,.522,y)
          dark=dark*ramp(.788,.725,y)
          dark=dark*(.66+.34*ramp(.17,.49,t))
          tor=undertone*(.15+.65*base+1.01*core)+[.225,.197,.114]*ramp(.43,-.92,xx)*(.64+.72*f)
          tor=tor+[.044,.085,.139]*flash
          c=mix(c,tor,dark)
        endif
        pic(:,i,j)=c
      enddo
    enddo
    ! Tornadic dust rolls out at ground contact.
    do k=1,89
      idx=k*23
      fall=fract(rnd(idx)+t*.91)
      rad=(.038+.078*fall)*(.65+.48*rnd(idx+1))
      x=1.058+.115*t+.076*sin(6.4-3.*t)+.044*sin(2.9-2.*t)
      x=x+(.041+fall*.281)*sin(rnd(idx+2)*tau+fall*3.66)+.087*fall
      y=.767-.039*fall-.032*rnd(idx+3)
      alpha=ramp(0.,.21,fall)*ramp(1.,.48,fall)*(.41+.57*ramp(.11,.53,t))
      call billow(x,y,rad,rad*.71,k,6.2*rnd(idx+4)-1.31*fall,[.229,.194,.16]+flash*.06,[.317,.24,.143],alpha,black,0.)
    enddo
    if(forklight>.002)then
      call fork(117,.585,.498,.534,.755,.00097,forklight,8,3)
      call dab(.585,.498,.152,.078,[.65,.78,1.],-forklight*.37)
      call dab(.534,.754,.143,.09,[1.,.74,.48],-forklight*.36)
    endif
    call prairie(t,flash)
  end subroutine
end module
