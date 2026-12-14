module surf
  use mesh
  use clouds
  implicit none
  real,allocatable::surfgeom(:,:,:),surfmesh(:,:,:)
contains
  pure function break_point(x,s,t) result(g)
    real,intent(in)::x,s,t
    real::g(8)
    real::y,z,sz,roll,fold,am,edge,front,phase,stream,rough,lip,wet,z0,h0,q
    front=t-.438-.345*x+.017*sin(x*5.63)
    roll=ramp(-.213,.367,front)
    fold=3.73*roll+.566
    h0=.421+.097*cos(1.873*x+1.3*t)+.12*roll
    am=h0*(.87+.23*ramp(.45,-.66,x)-.56*ramp(.63,1.86,x))
    am=am*(1.-.83*ramp(.252,.646,front))
    z0=1.98+.552*x-.417*t+.041*sin(3.1*x-1.55*t)
    sz=.664+.138*sin(.98*x-2.39*t)
    phase=s-.783*t
    stream=fb3(14.*x+.177*s,4.1*phase)
    rough=fb3(53.*x+.85*stream,13.5*phase)
    wet=ridge(13.7*x+1.5*stream,5.77*phase+rough)
    edge=0.
    if(s<0.)then
      z=mix(-.424,z0-sz,s+1.)
      y=.013+.011*sin(11.*z+2.81*x+5.7*t)+.005*sin(28.*z-11.21*x+13.17*t)
      y=y+.071*(fbm(4.7*x,13.*z+2.12*t)-.5)+.027*(fb3(13.*x,37.*z-7.02*t)-.5)
      y=y*ramp(0.,-.17,s)-.038*ramp(-.37,.0,s)
      lip=0.
    else if(s<1.)then
      z=z0-sz*(1.-s)**2
      y=-.038+(am+.038)*s**1.39
      y=y+.047*(stream-.5)*s+.013*(rough-.5)*s
      z=z+.056*(stream-.5)+.016*(rough-.5)
      lip=0.
    else
      lip=(s-1.)*fold
      q=.218+.095*roll
      z=z0-q*(1.-cos(lip))-.066*(s-1.)**4*roll
      y=am+.226*sin(lip)*(1.-.731*ramp(.31,.671,front))-.402*ramp(.081,.389,front)*(s-1.)**4
      edge=(1.-cos(lip))*.247+.10*ramp(.48,1.,s-1.)*roll
      y=y+.047*(stream-.5)+.013*(rough-.5)
      z=z+.056*(stream-.5)+.016*(rough-.5)
      y=y+ramp(1.2,2.,s)*(.088*(rough-.5)+.094*(wet-.24))
    endif
    g=[x+edge,y,z,stream,rough,wet,lip,front]
  end function
  subroutine swell(cam,t)
    type(lens),intent(in)::cam
    real,intent(in)::t
    integer::nu,nv,i,j
    real::s,x,u,shade,c(3),light(3),p(3),q,ff
    real::stream,rough,wet,lip,front,foam,glint,deep,shimmer,glaze
    real::lace,glow,k,water(3),filigree,wind,foamcol(3),z
    nu=max(192,nint(w*.54));nv=max(128,nint(h*.497))
    if(.not.allocated(surfgeom))allocate(surfgeom(8,0:nu,0:nv),surfmesh(7,0:nu,0:nv))
    do j=0,nv
      s=-1.+3.*j/nv
      do i=0,nu
        u=real(i)/nu
        x=-1.777+4.528*u+.39*u*u+4.16*u**12
        surfgeom(:,i,j)=break_point(x,s,t)
      enddo
    enddo
    light=unit([.617,.568,.54])
    do j=0,nv
      s=-1.+3.*j/nv
      do i=0,nu
        p=surfgeom(1:3,i,j)
        u=real(i)/nu
        x=-1.777+4.528*u+.39*u*u+4.16*u**12;z=p(3)
        ! Interpolate the material coordinates instead of interpolating highlights.
        surfmesh(:,i,j)=vertex(cam,p,[s,x,p(2)])
      enddo
    enddo
    call sheet(surfmesh,.false.)
    do j=1,h
      do i=1,w
        z=dep(i,j)
        if(z>41.)cycle
        s=pic(1,i,j)
        x=pic(2,i,j)
        p=[x,pic(3,i,j),cam%z+z]
        u=(i-.5)*px
        shimmer=exp(-sq((u-1.403)/.42))
        q=(j-.5)*px
        if(s<0.)then
          ! Small capillaries distort the broad reflection of the face.
          wind=fb3(8.37*x+.915*t,16.14*z+2.23*t)
          wet=fb3(19.8*x+wind*1.13,42.761*z+1.6*wind+1.75*t)
          lace=ridge(23.67*x+2.73*wind,31.5*z+2.84*wet+2.67*t)
          rough=fb3(82.3*x+wind*2.1,141.*z+6.65*t)
          ff=noise(273.*x+12.*t,297.*z-5.27*t)
          stream=fb3(7.*x+4.87*wind,3.76*z+2.3*t)
          foam=ramp(.399,.521,lace+.191*wet+.104*rough+.022*ff)*ramp(.457,.671,stream)
          foam=foam+.139*ramp(.374,.436,lace)*ramp(.401,.816,wind)
          foam=foam+.47*ramp(.577,.784,stream)*ramp(.46,.68,rough)
          water=mix([.011,.076,.148],[.025,.366,.463],sat(.35+.61*wind+.121*(wet-.5)))
          c=water*(.76+.32*rough+.16*(ff-.5))
          k=dep(i,min(h,j+1))-dep(i,max(1,j-1))
          glaze=sin(53.*z+1.719*wet+6.32*t)+2.72*(rough-.5)+1.83*(wind-.5)
          glint=ramp(.16,1.1,glaze-.071*max(-4.,min(4.,k*h)))
          c=c+[.167,.303,.333]*glint*(.36+.61*wet)
          c=mix(c,[.78,.872,.932]+.144*(ff-.5),sat(foam)*(.58+.27*rough))
          c=c+[1.57,1.072,.533]*shimmer*ramp(1.19,2.03,glaze)
          c=c+[.43,.674,.737]*ramp(.47,.57,lace+.123*wet+.109*ff)*glint
        else
          front=t-.438-.345*x+.017*sin(x*5.63)
          lip=max(0.,s-1.)*(.566+3.73*ramp(-.213,.367,front))
          stream=fb3(x*12.33,4.81*s-3.77*t)
          rough=fb3(31.*x+stream,11.7*s-8.39*t)
          wet=fb3(99.23*x+1.73*stream,23.3*s-16.728*t)
          wind=fb3(244.*x+2.2*rough,42.16*s+1.46*stream-29.87*t)
          lace=ridge(63.*x+3.33*stream,17.7*s+1.7*rough-13.16*t)
          ff=noise(257.*x+2.61*rough,73.*s-41.37*t)
          deep=ramp(.027,.992,s)
          glow=gauss((u-1.036)/.537,(s-1.026)/.737)
          water=mix([.018,.168,.207],[.025,.557,.536],deep)
          water=water*(.615+.417*stream+.231*rough+.19*(wet-.459))
          water=water+[.201,.392,.226]*glow*(.57+.54*stream)
          c=water*(1.-.39*ramp(.954,1.659,lip))
          c=c+[.033,.141,.114]*(wet+rough-1.)+[.181,.269,.311]*ramp(.408,.559,lace+.083*wind)
          c=c+[.102,.164,.174]*(wind-.42)
          c=c*(1.-.773*ramp(-.113,.137,front+.137)*ramp(.137,.811,s)*ramp(1.68,1.174,s))
          shade=.26*stream+.33*rough+.247*wet+.158*wind
          filigree=ramp(.38,.575,lace+.126*wind+.063*ff)
          foam=ramp(1.77,2.077,s+.374*(rough-.5)+.315*(wet-.389)+.177*(wind-.411))
          foam=max(foam,ramp(1.47,2.55,lip)*ramp(.36,.787,shade+.07*ff))
          foam=max(foam,.86*ramp(.711,.912,stream+.111*wet+.141*wind)*ramp(.245,1.278,s))
          foam=max(foam,.513*ramp(.164,.42,front)*ramp(1.43,1.891,s))
          foam=max(foam,.71*filigree*ramp(.19,.55,rough)*ramp(.08,1.67,s))
          foamcol=mix([.179,.365,.424],[1.051,1.161,1.165],ramp(.148,.831,shade+.081*ff))
          c=c+[.046,.278,.212]*ramp(1.21,1.91,lip)*ramp(2.081,1.39,s)*(.57+.47*rough)
          c=mix(c,foamcol,sat(foam))
          c=c+[.281,.187,.052]*shimmer*ramp(1.37,1.91,s)*(.51+.46*ff)
          c=mix(c,[.473,.48,.391]+c*.372,ramp(2.81,6.95,z)*.776)
          c=c+[.073,.121,.118]*ramp(.21,.59,s)*ramp(1.71,1.,s)*sat(wet+.71*wind-.57)
        endif
        pic(:,i,j)=max(black,c)
      enddo
    enddo
  endsubroutine
  subroutine spindrift(cam,t)
    type(lens),intent(in)::cam
    real,intent(in)::t
    integer::i,k,idx,j
    real::x,y,z,s,age,front,rad,fold,g(8),p(3),c(3),speed,alive
    do k=1,189
      x=ar*(k-.5)/189.
      i=max(1,min(w,nint(x*h)))
      do j=1,h
        if(dep(i,j)<17.)exit
      enddo
      if(j>h)cycle
      y=(j-.5)*px;z=dep(i,j)
      rad=.013+.026*rnd(k*47)
      c=mix([.674,.823,.876],[1.063,1.016,.952],ramp(.71,1.63,x))
      call billow(x,y,rad*1.59,rad*.98,k,2.33*t+4.14*rnd(k*41),c,[.421,.283,.17],.59,black,z-.26,.18)
    enddo
    do k=1,141
      idx=37*k
      x=-1.291+3.18*rnd(idx)
      front=t-.438-.345*x+.017*sin(x*5.63)
      if(front<.132)cycle
      age=front-.136-.086*rnd(idx+1)
      if(age<0.)cycle
      g=break_point(x,2.,t)
      s=.059+.217*ramp(.0,.316,age)
      y=max(g(2),.024)+s*(rnd(idx+2)-.33)
      x=g(1)-.132*age
      z=g(3)-.118-.49*age+.137*(rnd(idx+3)-.5)
      if(z<-.11)cycle
      p=project(cam,x,y,z)
      rad=(.048+.128*ramp(.024,.28,age)+.073*rnd(idx+4))*cam%f/p(3)
      c=[.451,.678,.786]+.251*rnd(idx+5)
      call billow(p(1),p(2),rad,rad*.84,k,5.36*rnd(idx+7)-2.7*age,c,[.321,.276,.22],.765*ramp(.0,.08,age)*ramp(.861,.569,age),black,p(3)-.17,.22)
    enddo
    do k=1,321
      idx=k*29
      x=-1.679+3.71*rnd(idx+2)
      front=t-.438-.345*x+.017*sin(x*5.63)
      fold=.566+3.73*ramp(-.213,.367,front)
      s=1.+min(1.,1.819/fold)+.058*(rnd(idx)-.5)
      g=break_point(x,s,t)
      x=g(1);y=g(2);z=g(3)
      if(z<-.16)cycle
      p=project(cam,x,y,z)
      rad=cam%f/p(3)*(.061+.073*rnd(idx+1))
      c=[.68,.817,.876]+.153*rnd(idx+7)
      call billow(p(1),p(2),rad,rad*.847,k,4.36*rnd(idx+4)+2.37*t,c,[.31,.276,.216],.56,black,p(3)-.27,.26)
    enddo
    do k=1,46990
      idx=k*27
      x=-1.527+4.82*rnd(idx)
      front=t-.438-.345*x+.017*sin(x*5.63)
      age=fract(3.61*t+rnd(idx+1))
      fold=.566+3.73*ramp(-.213,.367,front)
      s=1.+min(1.,1.85/fold)+.138*(rnd(idx+2)-.53)
      if(k<17660)s=1.967+.049*rnd(idx+2)
      if(k>=17660.and.k<32418)then
        s=1.+min(1.,2.371/fold)+.108*(rnd(idx+2)-.51)
      endif
      g=break_point(x,s,t)
      speed=.412+.58*rnd(idx+5)
      x=g(1)-(.063+.278*rnd(idx+3))*age
      y=g(2)+(.091+.566*rnd(idx+4)**2)*age*speed-.48*age*age
      z=g(3)-.096-.164*age+(.201*rnd(idx+5)-.111)
      if(y<-.023.or.z<-.16)cycle
      p=project(cam,x,y,z)
      if(p(1)<-.18.or.p(1)>ar+.18.or.p(2)<-.17.or.p(2)>1.17)cycle
      rad=(.00074+.00241*rnd(idx+8)**5)*cam%f/p(3)
      alive=ramp(0.,.071,age)*ramp(1.,.59,age)
      c=mix([.819,.971,1.07],[1.366,1.17,.816],ramp(-.38,1.56,x))
      call dab(p(1),p(2),rad,rad*1.15,c,alive*.784,2,p(3)-.057)
      if(rnd(idx+10)<.021)then
        rad=cam%f/p(3)*(.032+.057*age)
        call billow(p(1),p(2),rad*1.41,rad*.743,k,5.*rnd(idx+11)+2.*age,c*.81,[.32,.226,.086],.184*alive,black,p(3)-.19,.134)
      endif
    enddo
  endsubroutine
  subroutine breaker(t)
    real,intent(in)::t
    type(lens)::cam
    integer::i,j
    real::x,y,u,v,d,f,glow,q,c(3),sky(3)
    call seed_clouds
    cam=lens(.135-.16*t,.191+.028*sin(5.71*t),-.668+.142*t,1.172,.842+.042*t,.621-.037*t+.014*sin(8.*t))
    bloom=.156;vignette=.281
    do j=1,h
      y=(j-.5)*px
      do i=1,w
        x=(i-.5)*px
        u=x+.286*t;v=y+.021*t
        d=sqrt(sq(x-1.47+.061*t)+sq(y-.249-.029*t))
        glow=exp(-3.8*d)
        if(y<cam%hor)then
          f=fbm(3.81*u,11.83*v)
          q=fb3(12.*u+f,31.*v+f)
          sky=mix([.118,.304,.45],[.842,.877,.947],ramp(-.071,.617,y))
          c=sky+[.891,.432,.132]*glow+.19*ramp(.49,.77,f+.28*(q-.5))
          c=c+[1.21,.93,.52]*ramp(.056,.049,d)
        else
          c=[.043,.211,.277]+.1*glow
        endif
        pic(:,i,j)=c
      enddo
    enddo
    call swell(cam,t)
    call spindrift(cam,t)
  endsubroutine
end module
