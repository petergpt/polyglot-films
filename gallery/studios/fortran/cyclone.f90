module cyclone
  use brush
  implicit none
  private
  public :: eyewall
  real,allocatable::weather(:,:),density(:,:),ocean(:,:),cavity(:,:),edgeglow(:,:)
  real :: pole(3),east(3),south(3),sun(3),orb,ox,oy,ex,ey
contains
  subroutine map_storm(t)
    real,intent(in)::t
    integer::i,j
    real::x,y,z,xx,yy,sx,sy,r,a,b,c,s,q,g,f,fine,mass,column,thin,body,gate
    real::A1,A2,A3,A4,A5,mixfield,cu,cv,rr,spin,u,v,harm,core,inner,outer,veil,eye,cirrus,cell,draft
    real::p(3)
    weather=0.;density=0.;ocean=0.;cavity=0.;edgeglow=0.
    do j=1,h
      y=(j-.5)*px
      yy=(y-oy)/orb
      do i=1,w
        x=(i-.5)*px
        xx=(x-ox)/orb
        z=1.-xx*xx-yy*yy
        if(z<=0.)cycle
        p=[xx,yy,sqrt(z)]
        sx=dot_product(p,east)*orb;sy=dot_product(p,south)*orb
        r=sqrt(sx*sx+sy*sy)
        ! Differential rotation. Sampling the original field in this moving
        ! frame lets cloudlets fold and shear without disappearing between frames.
        spin=1.41*log(.081+r)-t*(.273+1.28/(.73+1.16*r))
        c=cos(spin);s=sin(spin)
        u=sx*c-sy*s;v=sx*s+sy*c
        a=fbm(5.36*u,4.796*v)
        b=fb3(11.31*u+.819*a,9.131*v+.716*a)
        q=fbm(17.14*u+1.14*b,17.91*v+.671*a)
        g=fbm(53.7*u+q*.741,44.5*v+q*.892)
        f=fb3(116.173*u+.316*g,122.13*v+.573*b)
        fine=noise(283.31*u+q*.917,256.19*v+.613*g)
        cu=sx*cos(.713*t)+sy*sin(.713*t)
        cv=sy*cos(.713*t)-sx*sin(.713*t)
        A1=fbm(6.73*cu+.73*a,7.34*cv+.816*b)
        A2=fb3(19.31*cu+.927*A1,17.43*cv+.411*a)
        A3=fb3(43.4*cu+1.53*A2,47.61*cv+.789*A1)
        A4=fb3(129.76*cu+.719*A3,124.8*cv+.916*A2)
        A5=noise(298.74*cu,311.73*cv)
        mixfield=.27*A1+.257*A2+.246*A3+.152*A4+.075*A5
        spin=atan2(v,u)+.287*(a-.5)+.167*(b-.5)+.097*(q-.5)
        harm=.393*sin(3.*spin)+.174*sin(5.*spin+3.71)+.112*sin(9.*spin+1.51)+.111*sin(16.*spin+4.63)+.045*sin(41.*spin+2.19)
        body=.289*a+.258*b+.176*q+.149*g+.093*f+.035*fine
        thin=.269*q+.186*g+.101*f+.066*fine+.378*mixfield
        rr=r+.011*(a-.5)+.013*(A2-.5)+.007*(A4-.5)
        eye=.056-.006*t+.0037*sin(5.*spin+3.*t)
        gate=ramp(eye-.017,eye+.011,rr)
        core=exp(-sq((rr-eye-.037)/.072))
        inner=ramp(.547,.138,rr)
        outer=ramp(1.269,.241,rr)
        veil=ramp(.693,.316,rr)
        draft=.332*body+.347*thin+.341*mixfield+.241*harm+.118*outer+.215*inner
        cirrus=ramp(.532,.709,draft+.164*body-.093)
        cell=ramp(.39,.646,.531*body+.593*mixfield+.192*harm+.101*outer+.094*inner-.113)
        mass=sat(.414*cirrus+.716*cell+.521*core+.479*inner)
        mass=mass*gate*ramp(1.337,.944,r+.237*(A1-.5))
        column=(.179+.448*body+.81*mixfield+.051*harm+.462*core+.101*inner)*mass
        column=column*(.708+.614*mixfield)
        column=column+.13*ramp(.593,.719,mixfield)
        cavity(i,j)=exp(-sq((rr-eye+.002)/.017))
        edgeglow(i,j)=sx/max(.027,r)
        column=column+.237*exp(-sq((rr-eye-.015)/.037))
        weather(i,j)=column
        density(i,j)=mass
        ocean(i,j)=.257*body+.191*thin+.537*mixfield
      enddo
    enddo
  endsubroutine
  subroutine light_storm(t)
    real,intent(in)::t
    integer::i,j,ia,ib,ic,id,ja,jb,jc,jd
    real::x,y,u,v,r,d,xx,yy,e,bright,rim,angle,limb,day,heat,night
    real::cloud,mass,surf,na,nb,nc,nd,light,occlusion,shade,edge,haze,spec
    real::p(3),c(3),local(3),sky(3),blue(3),deep(3),sunset(3),sunrise(3),clouds(3),air(3)
    do j=1,h
      y=(j-.5)*px
      yy=(y-oy)/orb
      do i=1,w
        x=(i-.5)*px
        xx=(x-ox)/orb
        d=1.-xx*xx-yy*yy
        p=[xx,yy,sqrt(max(d,0.))]
        angle=dot_product(sun,p)
        day=ramp(-.197,.287,angle)
        heat=ramp(-.153,.641,angle)
        night=1.-day
        limb=exp(-abs(d)*144.)
        rim=exp(-abs(d)*36.)
        bright=exp(-sq((x-.217-.263*t)/.291))
        blue=[.027,.277,.873]
        deep=[.017,.106,.311]
        sunset=[1.173,.317,.093]
        sky=mix(blue,sunset,.611*bright+.189*day)
        air=sky*.731*rim+deep*.614*exp(-abs(d)*16.)+[.431,.762,1.176]*limb*(.57+.82*day)
        air=air+bright*day*[1.571,.436,.079]*exp(-abs(d)*23.)
        if(d<=0.)then
          pic(:,i,j)=air+[.004,.006,.019]
          cycle
        endif
        e=p(3)
        cloud=weather(i,j);mass=density(i,j);surf=ocean(i,j)
        local=sun-p*angle
        u=local(1);v=local(2)
        r=1./sqrt(u*u+v*v+.02)
        u=u*r;v=v*r
        ia=max(1,min(w,nint(i+u*.0037*h)))
        ib=max(1,min(w,nint(i+u*.0113*h)))
        ic=max(1,min(w,nint(i+u*.0367*h)))
        id=max(1,min(w,nint(i+u*.0794*h)))
        ja=max(1,min(h,nint(j+v*.0037*h)))
        jb=max(1,min(h,nint(j+v*.0113*h)))
        jc=max(1,min(h,nint(j+v*.0367*h)))
        jd=max(1,min(h,nint(j+v*.0794*h)))
        na=weather(ia,ja);nb=weather(ib,jb);nc=weather(ic,jc);nd=weather(id,jd)
        light=.886*(cloud-na)+.493*(cloud-nb)+.274*(cloud-nc)
        occlusion=sat(max(na-cloud,nb-cloud-.047,nc-cloud-.139,nd-cloud-.374)*1.307)
        shade=sat(.379+.068*cloud+1.712*light+.631*(surf-.516))*(1.-.66*occlusion)
        edge=sat(.291*cloud+.411*shade+.251*surf)
        clouds=mix([.031,.067,.161],[.238,.331,.494],edge)
        sunrise=mix([1.127,.403,.181],[.931,.952,.896],heat)
        clouds=clouds+sunrise*day*(.19+.327*edge+.492*shade)
        clouds=clouds*(.761+.391*surf)
        clouds=clouds*(1.-.693*cavity(i,j)*ramp(.31,-.711,edgeglow(i,j)))
        clouds=clouds+.413*sunrise*cavity(i,j)*ramp(-.06,.79,edgeglow(i,j))*day
        haze=.423*ramp(.872,.179,e)
        c=mix([.006,.024,.079],[.026,.179,.381],.66*day+.486*surf)
        spec=max(0.,2.*angle*e-sun(3))**18
        c=c+sunrise*spec*day*(.364+.973*surf)
        c=c+[.012,.161,.176]*ramp(.476,.713,surf)*day*(1.-.63*e)
        c=c*(1.-.68*occlusion)
        c=mix(c,clouds,ramp(.0,.916,mass))
        c=mix(c,[.146,.361,.673]*(.41+.548*day)+.38*sunrise*day,haze)
        c=c+air
        pic(:,i,j)=c
      enddo
    enddo
  endsubroutine
  subroutine eyewall(t)
    real,intent(in)::t
    real::u,v,r,y,x,angle,d,q,f,start,phase,light
    real::pos(3),col(3)
    integer::k,i,id
    if(.not.allocated(weather))allocate(weather(w,h),density(w,h),ocean(w,h),cavity(w,h),edgeglow(w,h))
    bloom=.173;grain=.006;vignette=.161
    orb=1.97+.16*t
    ox=cx+.123*t-.046;oy=orb+.076-.043*t
    ex=1.039-.391*t;ey=.539+.093*t
    u=(ex-ox)/orb;v=(ey-oy)/orb
    pole=[u,v,sqrt(max(.01,1.-u*u-v*v))]
    east=unit([pole(3),0.,-pole(1)])
    south=cross(pole,east)
    sun=unit([-.81,-.341,-.414+.971*t])
    call map_storm(t)
    call light_storm(t)
    do k=1,973
      id=k*17
      x=ar*rnd(id)
      y=.387*rnd(id+1)
      if(sq(x-ox)+sq(y-oy)<sq(orb+.034))cycle
      r=.00042+.00093*rnd(id+2)**2
      call dab(x,y,r,r,[.527,.721,1.116],-.551*rnd(id+3),3)
    enddo
    do k=1,63
      id=37*k
      start=rnd(id)
      phase=t-start
      if(phase<0..or.phase>.087)cycle
      angle=tau*rnd(id+1)+1.14*t
      d=.113+.771*rnd(id+2)
      pos=pole*sqrt(orb*orb-d*d)+d*(east*cos(angle)+south*sin(angle))
      x=ox+pos(1);y=oy+pos(2)
      if(density(max(1,min(w,nint(x*h))),max(1,min(h,nint(y*h))))<.29)cycle
      light=ramp(.087,.0,phase)*ramp(.0,.011,phase)*(.681+.78*sq(sin(211.*phase)))
      col=mix([.281,.449,1.113],[.73,.521,1.17],rnd(id+6))
      call dab(x,y,.143,.092,col,-.283*light)
      call dab(x,y,.061,.047,col,-.551*light)
      do i=1,17
        q=tau*rnd(id+2*i)
        f=.041*rnd(id+2*i+1)
        r=.003+.018*rnd(id+2*i+2)
        call dab(x+f*cos(q),y+f*.741*sin(q),r,r*.71,[.756,.96,1.477],-.337*light)
        if(i<7)then
          u=.009*cos(angle+i*1.71)
          v=.006*sin(angle+i*1.71)
          call stroke(x+u,y+v,x+f*cos(q),y+f*.741*sin(q),.00051,[.679,.881,1.389],-.631*light)
        endif
      enddo
    enddo
  endsubroutine
end module
