module desert
  use terrain
  use clouds
  implicit none
contains
  subroutine wind_rows
    integer::i,j
    real::x,z,r,amp,g,phase,q,local,wiggle,dx,dz,height,shadow,nr(3)
    call landscape(-6.04,6.84,0.,9.3,max(.0052,4.86/h))
    do j=1,nz
      z=zbase+(j-1)*du
      do i=1,nx
        x=xbase+(i-1)*du
        wiggle=fb3(.63*x,.64*z)
        phase=.474*x-.313*z+.317*sin(.84*x+1.36*z+.27)+.142*sin(1.67*z-.91*x+.5)+.13*(wiggle-.5)
        phase=phase+.11
        g=fract(phase)
        r=min(g/.405,(1.-g)/.595)
        r=(sqrt(r*r+.0016)-.04)/.9608
        amp=.478+.273*sin(.85*x-.75*z+.4)+.321*fb3(.47*x+64.,z*.26)
        local=.246*fbm(.59*x+1.,.487*z)
        q=.095*cos(x*2.48-z*.84)+.037*wiggle
        height=local+amp*(.15+.85*sq(1.-r))+q
        rel(:,i,j)=[height,0.,height,r,wiggle]
      enddo
    enddo
    do j=nz-1,2,-1
      do i=2,nx-1
        shadow=mix(rel(3,i,j+1),rel(3,i-1,j+1),.675)-.24*du
        rel(3,i,j)=max(shadow,rel(1,i,j))
        dx=(rel(1,i+1,j)-rel(1,i-1,j))/(2.*du)
        dz=(rel(1,i,j+1)-rel(1,i,j-1))/(2.*du)
        nr=unit([-dx,1.,-dz])
        rel(2,i,j)=dot_product(nr,[-.546,.195,.815])
      enddo
    enddo
    rel(3,:,:)=rel(3,:,:)-rel(1,:,:)
  endsubroutine
  pure real function tableland(x,mid,span,tall)
    real,intent(in)::x,mid,span,tall
    real::r
    r=abs(x-mid)/span
    tableland=tall*(.22*ramp(1.18,.431,r)+.24*ramp(.718,.276,r)+.50*ramp(.371,.285,r)+.04*ramp(.316,.093,r))
  endfunction
  subroutine horizon_line(t)
    real,intent(in)::t
    real::x,y,u,v,sx,sy,d,flare,disk,shade,ridge1,ridge2,mesa,scar,ff,rr,c(3),sun(3),dust(3)
    integer::i,j
    sx=.34-.032*t
    sy=.194+.025*t
    sun=[1.6,.962,.517];dust=[.909,.583,.287]
    do i=1,w
      x=(i-.5)*px
      u=x+.051*t
      ridge1=.312-.077*fbm(3.91*u,42.)-.029*fb3(14.*u,86.)
      rr=u+.018*t
      mesa=tableland(rr,1.29,.355,.146)+tableland(rr,1.037,.157,.096)+tableland(rr,1.623,.187,.214)+tableland(rr,.62,.38,.049)
      ridge2=.349-.052*fb3(6.2*rr,38.)-.026*fb3(19.3*rr,14.)-.012*noise(164.*rr,7.)-mesa
      do j=1,min(h,ceiling(.63*h))
        y=(j-.5)*px
        d=sqrt((x-sx)**2+(y-sy)**2)
        v=y*28.-t*.115
        flare=exp(-d*5.24)
        disk=ramp(.049,.046,d)
        ff=fb3(2.6*x-.16*t,v)
        c=mix([.230,.314,.434],[1.01,.611,.293],ramp(-.153,.35,y))
        c=c+[.83,.49,.131]*flare+sun*disk*1.78+.106*ramp(.414,.731,ff)
        if(y>ridge1)c=mix([.722,.381,.225],dust,ramp(.013,.116,y-ridge1))+[.807,.439,.151]*flare
        if(y>ridge2)then
          scar=fb3(114.*rr+.23*ff,y*8.)+.20*noise(rr*42.,y*101.)+.17*ridge(rr*19.,y*56.)
          scar=scar+.145*fb3(rr*302.+.22*noise(rr*13.,y*83.),y*70.)-.12*sin(rr*22.)
          scar=scar+.15*exp(-sq((rr-1.576)/.023))-.12*ramp(.01,.035,rr-1.616)
          shade=(.14+.64*scar)*ramp(-.17,.067,y-ridge2)
          c=mix([.307,.152,.167],[.961,.537,.284],shade)+[.409,.243,.079]*flare
          c=mix(c,[.854,.459,.244],ramp(.025,.208,y-ridge2)*.87)
        endif
        pic(:,i,j)=c
      enddo
    enddo
  endsubroutine
  ! The first coordinate follows the wind and bends around dune shoulders
  ! with the contour field from wind_rows. All inputs are fixed to the sand.
  pure real function wind_marks(x,z,contour,terrain_wave)
    real,intent(in)::x,z,contour,terrain_wave
    integer::i,j,k,ix,iz
    real::u,v,drift,patch,sweep,angle,weight,a,relief,q,grain,dx,dz,s,rough
    u=.925*x-.382*z+.219*contour
    v=.382*x+.925*z
    drift=fb3(3.43*u+13.2,3.74*v+6.1)
    sweep=fb3(9.14*u-.719*drift,v*7.27+.419*terrain_wave)
    patch=fb3(4.1*u+7.93,3.13*v+.383*drift)
    u=u+.071*(terrain_wave-.51)+.093*(drift-.51)+.026*(sweep-.5)
    v=v+.033*(sweep-.5)
    ! Crossfade four neighbouring ripple trains. Each has a short reach,
    ! its own spacing and a small angular offset. Their crests can split,
    ! peter out and restart without a seam between patches.
    u=u*13.73;v=v*8.17
    ix=floor(u);iz=floor(v)
    q=0.
    do j=iz,iz+1
      dz=v-j
      a=smooth(1.-abs(dz))
      do i=ix,ix+1
        dx=u-i
        k=197*i+571*j
        weight=a*smooth(1.-abs(dx))
        angle=(11.17+10.31*rnd(k))*(dx+.961*(rnd(k+1)-.5)*dz)+tau*rnd(k+2)
        s=sin(angle)
        q=q+weight*(.64+.711*rnd(k+3))*(s+.53*s*s)
      enddo
    enddo
    relief=.154*(.093+1.073*ramp(.27,.717,patch+.163*(sweep-.5)))
    rough=fb3(4.41*u,2.1*v)-.5
    grain=noise(7.17*u,5.31*v)-.5
    wind_marks=.014+relief*(q+.69*rough*(.71+q)+.292*grain)
  endfunction
  subroutine slipface(t)
    real,intent(in)::t
    integer::i,j,k,idx
    type(lens)::cam
    real::x,y,z,d,g,sun,oc,wave,rr,r,light,f,hash,aa,mist,c(3),fine
    real::origin(5),p(3),a,age,shade,front,gust,col(3),reach,sz
    if(.not.allocated(rel))call wind_rows
    call seed_clouds
    cam=lens(-.418+.905*t,1.083-.205*t+.057*sin(t*3.25),.07+.977*t,1.087,cx+.098*t,.304-.031*t)
    bloom=.29;vignette=.27
    call horizon_line(t)
    call march(cam,.118,9.25-cam%z,.97)
    front=-2.17+5.07*t
    do j=1,h
      do i=1,w
        d=dep(i,j)
        if(d>91.)cycle
        x=hit(1,i,j);z=hit(2,i,j)
        sun=hit(3,i,j)
        oc=hit(4,i,j)
        rr=hit(5,i,j);f=hit(6,i,j)
        light=ramp(-.043,.27,sun)*ramp(.017,.001,oc)
        wave=fb3(x*2.34+5.,z*3.58)
        aa=ramp(5.7,.75,d)*ramp(.009,.28,rr)
        if(j>1)aa=aa*ramp(.033,.009,abs(d-dep(i,max(1,j-1))))
        fine=0.
        if(aa>.0001)fine=aa*wind_marks(x,z,rr,wave)
        hash=.55*(noise(x*581.,z*588.)-.5)+.45*(noise(x*266.,z*277.)-.5)
        c=mix([.171,.092,.143],[.614,.218,.085],ramp(.536,-.1,oc)*.54+.42*wave)
        c=mix(c,[.898,.396,.087]+[.377,.414,.253]*ramp(.11,.89,sun),light)
        c=c*(.848+.16*f+.121*wave+.20*hash+fine)
        c=c+[.47,.207,.041]*exp(-24.*rr)*ramp(.11,.0,oc)+[.09,.039,.005]*exp(-11.*rr)
        reach=exp(-sq((x-front+.31*z)/.97))
        mist=fb3(4.3*x-17.*t,z*31.44+1.26*wave+.82*t)
        g=ramp(.401,.704,mist)*(.073+.27*reach)*ramp(.4,.0,rr)
        c=mix(c,[1.26,.641,.207],g)
        c=mix(c,[.913,.463,.252],.74*ramp(2.7,10.,d))
        pic(:,i,j)=c
      enddo
    enddo
    ! Slipstream. Trace the wind from the highest packed sand across the lee.
    do k=1,26300
      idx=k*19
      x=-3.12+6.61*rnd(idx);z=.422+6.86*rnd(idx+1)
      origin=sample_terrain(x,z)
      if(origin(4)>.168)cycle
      age=fract(t*(1.11+.35*rnd(idx+2))+rnd(idx+3))
      gust=.11+.89*exp(-sq((x+.311*z-front+age*.68)/1.45))
      reach=age*(.28+.99*rnd(idx+4))*(.43+.91*gust)
      x=x+reach;z=z-.253*reach
      y=origin(1)+(.113+.214*gust)*sin(age*pi)*rnd(idx+5)-.247*age*age
      if(z<cam%z+.197)cycle
      p=project(cam,x,y,z)
      if(p(1)<-.12.or.p(1)>ar+.12.or.p(2)<0..or.p(2)>1.)cycle
      a=ramp(0.,.162,age)*ramp(1.,.568,age)
      shade=(.73+.31*rnd(idx+6))*ramp(.27,.0,origin(3))
      col=[1.283,.681,.277]*shade
      sz=(.00047+.00138*rnd(idx+7)**4)*cam%f/p(3)
      call dab(p(1),p(2),sz*3.6,sz,col,-a*(.27+.57*gust),3,p(3))
      if(rnd(idx+8)<.156)then
        r=cam%f/p(3)*(.139+.218*rnd(idx+9))
        call billow(p(1),p(2),r*1.84,r*.54,k,.26*sin(k*1.+age),col*.82,[.278,.197,.051],a*(.061+.137*gust),black,p(3)-.043,.325)
      endif
    enddo
    do k=1,33040
      idx=k*17
      x=.146+4.71*(rnd(idx)-.5)
      z=.31+3.914*rnd(idx+1)
      if(z<cam%z+.274)cycle
      origin=sample_terrain(x,z)
      if(origin(4)>.62)cycle
      age=fract(1.7*t+rnd(idx+2))
      gust=.087+.913*exp(-sq((x+.391*z-front-.42)/1.01))
      r=(.065+.291*gust)
      y=origin(1)+r*age*(1.-age)*(.31+1.29*rnd(idx+3))
      p=project(cam,x+age*r,y,z-.28*age*r)
      if(p(1)<0..or.p(1)>ar.or.p(2)<.071.or.p(2)>1.)cycle
      sz=(.00025+.00063*rnd(idx+4)**6)*cam%f/p(3)
      a=(.31+.64*gust)*ramp(0.,.349,age)*ramp(1.,.58,age)
      call dab(p(1),p(2),sz*3.8,sz,[1.23,.698,.219],-a,3,p(3)-.013)
    enddo
    call dab(.339-.032*t,.194+.025*t,.777,.678,[1.,.432,.103],-.178,1)
    call dab(.339-.032*t,.194+.025*t,.455,.012,[1.,.546,.29],-.069,1)
  endsubroutine
end module
