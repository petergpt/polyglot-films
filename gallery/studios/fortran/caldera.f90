module caldera
  use brush
  use terrain
  use clouds
  implicit none
contains
  subroutine build_caldera
    integer:: i,j
    real::x,z,a,r,cap,coarse,fine,f,wrinkle,river,branches,r1,r2,r3,lava,y,u,v,light(3),dn(3),oc,a1
    call landscape(-4.25,4.25,-4.55,1.,max(.0034,2.75/h))
    do j=1,nz
      z=(j-1)*du+zbase
      do i=1,nx
        x=(i-1)*du+xbase
        r=sqrt(x*x+z*z)
        a=atan2(x,-z)
        coarse=fbm(x*2.17,z*2.17)
        fine=fbm(37.*x,37.*z)
        a1=a+.11*(coarse-.5)+.021*(fine-.5)
        wrinkle=ridge(a1*17.,r*3.5)+.49*ridge(a1*58.,r*8.)+.162*ridge(a1*180.,r*24.)
        cap=ramp(.022,.35,r)
        y=1.835-.57*max(0.,r-.29)+.046*max(0.,r-1.)**2
        y=y+.075*(noise(3.2*a,r*.76)-.5)+.155*(coarse-.5)+.048*(fine-.50)+.19*(wrinkle-.36)*cap+.009*(noise(x*94.,z*94.)-.5)
        y=y-.155*ramp(.345,.091,r)
        river=x+.095-.24*r-.34*sin(2.6*r+.7)*(ramp(.25,1.8,r))-.095*sin(6.6*r-.95)-.13*(coarse-.5)
        r1=abs(river+.033*(fine-.5))/(.034+.038*r+.032*coarse**3)
        r2=abs(a1+.79+.167*sin(3.*r)+.073*sin(8.4*r)+.17*(coarse-.5))*(.75+r)/(.03+.019*r)
        r3=abs(a1-1.13-.25*sin(2.1*r+1.2)+.28*(coarse-.5))*(.58+r)/(.044+.01*r)
        branches=abs(river+.33*ramp(1.08,1.41,r)+.07*sin(8.1*r)+.025*fine)/.026+max(0.,1.36-r)*7.
        lava=min(r1,r2,r3,branches)
        lava=max(lava,(z+.20)*16.)
        lava=min(lava,r/.32+.18*(coarse-.5))
        y=mix(y,1.796-.557*max(0.,r-.312)+.045*max(0.,r-1.)**2+.007*(fine-.5),ramp(1.30,.55,lava))
        f=1.26*coarse+.48*fine+.43*wrinkle
        rel(:,i,j)=[y,0.,f,lava,wrinkle]
      enddo
    enddo
    light=unit([-.85,.28,.33])
    do j=2,nz-1
      do i=2,nx-1
        u=rel(1,i+1,j)-rel(1,i-1,j);v=rel(1,i,j+1)-rel(1,i,j-1)
        dn=unit([-u,2.*du,-v])
        oc=.63+.33*dn(2)
        rel(2,i,j)=oc*(.12+.67*max(dot_product(light,dn),0.)+.21*dn(2))
      enddo
    enddo
  end subroutine
  subroutine dusk(t)
    real,intent(in)::t
    real::u,v,a,b,x,y,haze,c(3),hot,thick,f,shade,weight,xx
    integer::i,j,k1
    real :: ridgey(6)
    do i=1,w
      x=(i-.5)*px;u=x-.092*t
      do k1=1,6
        xx=x-(.049+.006*k1)*t
        ridgey(k1)=.298+k1*.044-.147*fbm(5.6*xx,41.+k1*14.)-.026*fb3(xx*48.,k1*13.)-.009*fb3(133.*xx,k1*43.)
        if(k1>=5)ridgey(k1)=ridgey(k1)+.05*(k1-4)+.16*noise(xx*2.8,11.*k1)
      enddo
      do j=1,h
        y=(j-.5)*px;v=y+.010*t
        if(y<.425)then
        f=ramp(.0,.46,y)
        hot=gauss((x-.05)/.97,(y-.32)/.22)
        c=mix([.101,.136,.224],[.477,.384,.417],f)+[.56,.195,.074]*hot
        a=fbm(u*2.44,v*12.05)
        b=fb3(u*7.5+2.*a,v*62.+a*1.44)
        thick=ramp(.451,.68,.67*a+.33*b)
        c=mix(c,[.139,.122,.201]+[.46,.106,.038]*hot+.15*f,thick*.64)
        c=c+[.50,.16,.025]*hot*sat((b-.31)*2.)*ramp(.381,.162,y)*ramp(.46,.61,a)
        else
          hot=gauss((x-.05)/.97,(y-.32)/.22)
          c=[.265,.206,.276]+.13*hot
        endif
        do k1=1,6
          if(y>ridgey(k1))then
            haze=exp((ridgey(k1)-y)*17.)
            c=[.375,.264,.337]-k1*[.052,.031,.037]+[.169,.067,.035]*hot+(.105-.105*haze)*[1.,.88,.97]
            c=c-.012*fb3(63.*(x-.051*t)+y*6.,y*18.)
          endif
        enddo
        if(y>.265)then
          weight=ramp(.26,.44,y)*ramp(.902,.58,y)
          shade=fbm(4.7*(x-.084*t),y*17.)
          shade=.61*shade+.39*fbm((x-.048*t)*12.+shade*1.68,y*35.+shade*1.27)
          c=mix(c,[.456,.34,.418]+hot*[.19,.11,.09],.35*weight*ramp(.355,.703,shade))
        endif
        pic(:,i,j)=c
      enddo
    enddo
  endsubroutine
  subroutine flowing_lava(cam,t,blast)
    type(lens),intent(in)::cam
    real,intent(in)::t,blast
    real :: x,z,r,d,q,shale,rough,c(3),light,dist,heater,flow,crust,coat,vein,slip,bounce
    integer::i,j
    call march(cam,cam%z*(-1.)-4.54,cam%z*(-1.)+.98,.87)
    do j=1,h
      do i=1,w
        d=dep(i,j)
        if(d>99.)cycle
        x=hit(1,i,j);z=hit(2,i,j)
        r=sqrt(x*x+z*z)
        shade: block
          real::ambient(3),rock(3)
          light=hit(3,i,j);shale=hit(4,i,j);dist=hit(5,i,j);rough=hit(6,i,j)
          q=noise(168.*x,168.*z)
          rock=[.172,.129,.154]*(.55+shale*.40)*(.25+light)*(.84+q*.31)
          ambient=[.119,.104,.154]*(.26+.48*light+.27*rough)
          c=ambient*.51+rock*.66
          bounce=(.24+(.37+blast*.52)*ramp(2.5,.18,r))*exp(-.42*dist)
          c=c+[1.,.125,.027]*(.26+1.35*light)*bounce
          c=c+[.54,.13,.02]*(.41+blast)*exp(-2.72*r)*(.41+light)
          if(dist<1.48)then
            slip=r-.72*t+.028*dist*dist
            flow=fb3(x*18.,slip*8.)
            crust=fb3(57.*x+1.11*flow,slip*43.+flow)
            vein=ridge(x*25.+2.14*flow,slip*18.+flow*1.53)
            coat=ramp(.42,.61,.44*flow+.27*crust+.37*(vein+.21)+.07*q)
            heater=ramp(1.17,.15,dist)*(.79+.21*sin(8.*r-24.*t)+.48*coat)
            heater=heater*(.26+.66*coat)+ramp(.217,.095,r)*(.63+blast*.54)
            c=mix(c,[.62,.058,.004]+heater*[1.05,.42,.064]+max(0.,heater-.68)*[.49,.66,.51],ramp(1.16,.61,dist+.56*(crust-.49)))
            c=c+[.52,.061,.007]*ramp(1.19,.35,dist)*ramp(.34,.47,vein)
          endif
          c=mix(c,[.413,.242,.253],.094*sat((d-1.)/4.8))
          pic(:,i,j)=c
        endblock shade
      enddo
    enddo
  endsubroutine
  subroutine eruption(t)
    real,intent(in)::t
    type(lens)::cam
    integer::i,k,l
    real::c(3),col(3),fire(3),age,birth,dt,x,y,z,r,rad,a,alpha,head(3),tail(3),p(3)
    real::ax,az,vy,speed,blast,f,d,turn,shadow,vx,vz
    if(.not.allocated(rel))call build_caldera
    call seed_clouds
    cam=lens(.48-.87*t,2.18-.44*t,-5.83+.94*t,1.39,.904-.238*t,.312+.087*t)
    head=project(cam,0.,1.82,0.)
    blast=.16+.84*exp(-sq((t-.375)/.153))+.49*exp(-sq((t-.819)/.077))
    call dusk(t)
    call flowing_lava(cam,t,blast)
    bloom=.53
    ! Stacked rotating, expanding ejecta. Each group has its own launch time.
    do l=1,4
      do k=1,52
        i=k+l*83
        birth=(k-40)*.077+(rnd(i*34)-.5)*.054
        age=t-birth
        if(age<0..or.age>1.74)cycle
        d=.57*age+.24*age*age
        x=.191+.36*age*age+.098*sin(9.*age+3.*rnd(i))+.51*(rnd(7*i)-.5)*(1.+age)
        y=1.735+age*1.62+.338*age*age+.138*rnd(4*i)
        z=.77-l*.212+(rnd(i*53)-.45)*.21
        f=.34+age*.48+rnd(23*i)*.245
        if(l>1)f=f*.74
        if(l>3)f=f*.82
        p=project(cam,x,y,z)
        rad=f*cam%f/p(3)
        alpha=.96*ramp(0.,.105,age)*ramp(1.73,1.51,age)
        turn=6.28*rnd(i*211)+age*(rnd(113*i)-.5)*2.4
        shadow=sat(.48-x*.35+.22*rnd(9*i))
        c=[.096,.081,.111]+[.082,.066,.065]*shadow
        col=[.187,.107,.090]*shadow
        fire=[1.53,.25,.018]*exp(-1.85*age-.92*abs(x))*(.58+1.35*blast)
        call billow(p(1),p(2),rad,rad*.92,i,turn,c,col,alpha,fire,p(3)-.23)
      enddo
    enddo
    ! Shredded gas against the summit, channelling the lower orange light.
    do k=1,105
      i=k+466
      age=fract(t*.77+rnd(9*i))
      x=sign(1.,rnd(i*67)-.5)*(.21+age*(1.3+rnd(7*i)))
      y=1.82-.48*abs(x)+.22*age+.085*rnd(4*i)
      z=-.17-.43*rnd(3*i)-.28*age
      p=project(cam,x,y,z)
      rad=cam%f/p(3)*(.12+.29*age+.16*rnd(i))
      fire=[.72,.104,.01]*exp(-.99*abs(x))*(.87+blast)
      call billow(p(1),p(2),rad,rad*.73,i,3.*age+rnd(i*13)*5.,[.169,.112,.145],[.18,.072,.051],.63*ramp(0.,.11,age)*ramp(1.,.50,age),fire,p(3)-.065)
    enddo
    call dab(head(1),head(2),.55,.48,[.39,.069,.005],-(.70+blast*.66),1)
    call dab(head(1),head(2),.186,.223,[1.4,.31,.039],-(.65+blast*.72),1)
    ! Ballistic fountain. The incandescent tip is slightly wider than its cooling tail.
    do k=1,12250
      i=k*27
      birth=1.69*rnd(i)-.69
      if(k>7050)birth=.216+.267*rnd(i)
      if(k>10600)birth=.718+.181*rnd(i)
      age=t-birth
      if(age<0..or.age>.76)cycle
      speed=.97+2.54*rnd(i+1)
      speed=speed*(.96+1.19*exp(-sq((birth-.306)/.076))+.72*exp(-sq((birth-.782)/.049)))
      vx=(rnd(i+2)-.5)*speed*1.31;vz=(rnd(i+3)-.52)*speed*1.65
      vy=speed*(.84+.31*rnd(i+9)-.26*abs(vx)/speed)
      ax=(rnd(i+4)-.5)*.26
      az=-.147+.197*(rnd(i+5)-.5)
      y=1.831+vy*age-10.1*age*age
      if(y<.44)cycle
      x=ax+vx*age;z=az+vz*age
      p=project(cam,x,y,z)
      if(p(1)<-.04.or.p(1)>ar+.04.or.p(2)<-.08.or.p(2)>1.04)cycle
      dt=min(age,.004+.017*rnd(i+6)**3)
      a=age-dt
      tail=project(cam,ax+vx*a,1.831+vy*a-10.1*a*a,az+vz*a)
      alpha=(.22+.69*rnd(i+7))*ramp(.76,.26,age)
      rad=(.00127+.0067*rnd(i+8)**5)*cam%f/p(3)
      c=mix([1.63,.51,.092],[.82,.052,.005],min(1.,age*2.2))
      call stroke(tail(1),tail(2),p(1),p(2),rad*.73,c,-alpha*.83,p(3)-.09)
      call dab(p(1),p(2),rad*2.,rad*2.,c,-alpha,3,p(3)-.09)
      if(rad>.00099)call dab(p(1),p(2),rad*6.2,rad*6.2,c,-alpha*.107,1,p(3)-.09)
    enddo
    ! Close embers cross the lens on the rising draught.
    do k=1,430
      i=27*k+250
      a=fract(t*.48+rnd(i+1))
      x=ar*rnd(i+2)+.22*a+.042*sin(9.*a+tau*rnd(i+3))
      y=1.23-.96*a+.17*rnd(i+4)
      r=.00065+.0047*rnd(i+5)**12
      c=[.97,.24,.028]*(.68+.27*sin(13.*t+3.*rnd(i+2)))
      call dab(x,y,r,1.61*r,c,-ramp(1.,.76,a),3)
    enddo
  endsubroutine
end module
