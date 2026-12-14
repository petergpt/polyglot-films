! A horse woven from filaments. All quadruped kinematics live in gate units.
module scene
  use ink
  implicit none
  real,parameter::copper(3)=[240.,86.,29.],gold(3)=[255.,159.,74.],hot(3)=[254.,216.,158.]
  real,parameter::ground=824.,lag(4)=[0.,.127,.348,.479],stance=.187
  real phase,pulse,pitch,bob,extend,headshake,dist,stride
  real :: anchors(2,4)
contains
  pure real function clock_at(time)
    real,intent(in)::time
    clock_at=.083+1.872*time+.173*.5*((time-3.)+sqrt((time-3.)**2+.088))
  end function
  pure function horse(p) result(v)
    real,intent(in)::p(2)
    real v(2),f
    f=smooth(1180.,1480.,p(1))
    v=p+[13.*sin(t*2.8)-pitch*(p(2)-396.)+f*headshake*.18,bob+pitch*(p(1)-932.)+f*headshake]
  end function
  pure function filament(a,u) result(p)
    real,intent(in)::a(:,:),u
    real p(2),s
    integer n,j
    n=(size(a,2)-1)/3
    s=real(n)*u;j=min(n-1,int(s));s=s-j;j=3*j+1
    p=cubic(a(:,j),a(:,j+1),a(:,j+2),a(:,j+3),s)
  end function
  ! A bundle of streamlines running between two cubic guide curves.
  subroutine weave(a,b,count,strength,key,solid)
    real,intent(in)::a(:,:),b(:,:),strength
    integer,intent(in)::count,key
    logical,intent(in),optional::solid
    integer,parameter::n=37
    real l(2,0:n),r(2,0:n),v(2,2*n+2),p(2),q(2),tint(3),f,s,u,off,d,gain,flux,w,sw
    integer i,j
    logical filled
    filled=.true.;if(present(solid))filled=solid
    do j=0,n
      u=real(j)/n
      l(:,j)=horse(filament(a,u));r(:,j)=horse(filament(b,u))
      v(:,j+1)=l(:,j);v(:,2*n+2-j)=r(:,j)
    enddo
    if(filled)call shape(v,[32.,15.,16.],.86)
    do i=0,count
      f=.5-.5*cos(pi*i/count)
      gain=(.096+.60*rnd(i,key)**3)*strength
      if(i==0.or.i==count)gain=.83*strength
      tint=mix(copper,gold,rnd(i+172,key)**2)
      w=.37+.47*rnd(i+89,key)
      off=tau*rnd(i+303,key)
      sw=.084*(rnd(i-77,key)-.5)
      do j=0,n
        u=real(j)/n
        s=f+sw*sin(pi*f)*sin(8.*u+off)
        q=l(:,j)+(r(:,j)-l(:,j))*s
        q=q+[1.,2.9]*sin(u*17.+off+.48*sin(phase*tau))*sin(pi*u)
        if(j>0)then
          d=sin(u*6.+off*.77+.41*cos(phase*tau))
          flux=.24+.72*d*d+.6*bell((u-.57-.19*sin(t*2.9+off))/.057)
          flux=flux*(1.+1.8*bell((q(1)-pulse)/190.))
          call stroke(p,q,w,tint,gain*flux,.true.)
        endif
        p=q
      enddo
    enddo
  end subroutine
  subroutine arc(a,b,c,d,r,g)
    real,intent(in)::a(2),b(2),c(2),d(2),r,g
    call path(horse(a),horse(b),horse(c),horse(d),r,r*.45,gold,g,.true.,21)
  end subroutine
  subroutine thorax
    real a(2,7),b(2,7)
    a=reshape([566.,388.,670.,236.,730.,345.,923.,334.,1068.,328.,1069.,269.,1177.,312.],[2,7])
    b=reshape([566.,388.,540.,526.,748.,508.,925.,548.,1061.,578.,1294.,526.,1264.,386.],[2,7])
    call weave(a,b,129,1.41,96)
    call weave(reshape([1069.,323.,1195.,262.,1323.,95.,1488.,144.],[2,4]),&
               reshape([1235.,464.,1326.,405.,1370.,232.,1501.,274.],[2,4]),108,1.44,541)
    call weave(reshape([1003.,383.,1082.,330.,1151.,242.,1246.,217.],[2,4]),&
               reshape([1122.,547.,1242.,479.,1286.,348.,1382.,246.],[2,4]),46,.81,243,.false.)
    call arc([622.,366.],[740.,288.],[788.,407.],[926.,387.],1.52,.76)
    call arc([723.,417.],[947.,486.],[1058.,410.],[1164.,340.],.99,.87)
    call arc([821.,468.],[866.,515.],[1068.,577.],[1147.,470.],1.05,.8)
    call arc([1250.,418.],[1378.,317.],[1350.,188.],[1491.,175.],1.91,.79)
    call arc([888.,344.],[1113.,351.],[1174.,214.],[1282.,209.],1.4,.9)
  end subroutine
  subroutine head
    real a(2,7),b(2,7),p(2)
    integer i
    call weave(reshape([1425.,161.,1420.,134.,1429.,91.,1408.,75.],[2,4]),&
               reshape([1478.,156.,1454.,109.,1448.,89.,1408.,75.],[2,4]),15,1.34,87)
    call weave(reshape([1460.,156.,1476.,98.,1496.,96.,1514.,72.],[2,4]),&
               reshape([1496.,169.,1525.,113.,1503.,121.,1514.,72.],[2,4]),19,1.15,25)
    a=reshape([1454.,148.,1532.,109.,1578.,213.,1606.,239.,1646.,278.,1726.,309.,1687.,354.],[2,7])
    b=reshape([1454.,148.,1390.,211.,1455.,321.,1556.,287.,1609.,298.,1636.,392.,1687.,354.],[2,7])
    call weave(a,b,66,1.19,294)
    call arc([1457.,171.],[1512.,117.],[1549.,188.],[1588.,235.],1.65,1.4)
    call arc([1473.,195.],[1419.,235.],[1519.,334.],[1545.,256.],.92,.64)
    call arc([1512.,225.],[1564.,252.],[1576.,287.],[1616.,303.],1.41,.91)
    p=horse([1540.,197.])
    call dab(p,20.,12.,[19.,12.,12.],.98,angle=.24)
    call dab(p+[2.,0.],8.,6.,gold,1.,.true.)
    call halo(p,25.,copper,.7)
    call dab(p+[4.,-3.],4.,3.,hot,1.5,.true.)
    call arc([1512.,189.],[1526.,178.],[1555.,181.],[1564.,202.],2.,1.7)
    call arc([1519.,198.],[1534.,213.],[1542.,207.],[1557.,201.],.95,.98)
    p=horse([1668.,306.])
    call dab(p,16.,11.,[14.,7.,10.],.97,angle=.94)
    call arc([1648.,310.],[1648.,281.],[1678.,289.],[1683.,317.],2.21,1.17)
    call path(horse([1614.,310.]),horse([1656.,333.]),horse([1668.,350.]),horse([1691.,338.]),3.4,1.7,[25.,14.,13.],1.)
    call arc([1631.,328.],[1656.,345.],[1670.,353.],[1687.,345.],1.7,1.74)
    do i=1,7
      call arc([1645.+i*2.,353.],[1658.+i*2.,362.],[1662.+i*2.,370.],[1665.+i*2.,367.+rnd(5,i)*8.],.52,.42)
    enddo
  end subroutine
  subroutine hair
    integer i,j,k
    real x,y,f,u,r,s,offset,w,l,depth,ph,g,phi,fall,st,dm,p(2),q(2),root(2),tint(3),base(2)
    ! The roots slide along the curved crest, the disturbance travels down each lock.
    do k=1,2
      do i=1,merge(222,248,k==1)
        r=rnd(i,k);s=rnd(i+311,k);f=rnd(i+629,k)
        if(k==1)then
          root=horse([594.+s*28.,346.+(s-.5)*43.])
          l=312.+179.*r-31.*s
          fall=24.+197.*s+34.*sin(phase*tau-2.2*r)
          offset=(f-.5)*39.
          depth=61.+58.*r+23.*cos(phase*tau-1.7*r)
        else
          root=horse(cubic([1069.,323.],[1195.,262.],[1323.,95.],[1488.,144.],.08+.92*r))
          l=86.+111.*s+114.*r
          fall=7.+76.*f+10.*sin(phase*tau-4.*r)
          offset=(s-.5)*14.
          depth=29.+27.*r
        endif
        phi=4.*s+.4*rnd(771,i)
        g=(.106+.45*rnd(i,703+k)**3)
        tint=mix(copper,gold,rnd(i+631,k)*.78)
        w=.35+.45*rnd(i+655,k)
        p=root
        do j=1,34
          u=j/34.
          st=sin(pi*u)
          ph=tau*phase-5.7*u+phi
          q=root+[-l*u+10.*sin(ph+2.5)*st, &
            fall*u-depth*(1.-.37*u)*sin(u*4.1)-13.*st+offset*u+u*(29.*sin(ph)+15.*sin(ph*.57+u*11.)) ]
          dm=1.+3.7*bell((q(1)-pulse+80.*st)/191.)
          call stroke(p,q,w*(1.-u*.56),tint,g*(1.12-u**3)*dm*(.8+.33*cos(11.*u+phi)),.true.)
          p=q
        enddo
      enddo
    enddo
  end subroutine
  subroutine foottrack(k,a,p,fet,theta)
    integer,intent(in)::k
    real,intent(out)::a(2),p(2),fet(2),theta
    real h(4,0:8),w(4),r,x,y,ph,dt,foot,alt
    integer j
    logical fore
    fore=k>=3;ph=modulo(phase-lag(k),1.)
    x=merge(1159.,681.,fore)+merge(22.,-8.,mod(k,2)==0)
    y=merge(393.,398.,fore)
    a=horse([x,y])
    foot=ground+merge(2.,-7.,mod(k,2)==0)
    if(ph<=stance)then
      p=[x+stride*(.5*stance-ph),foot]
      theta=-.11+.34*smooth(.12,stance,ph)
    else
      if(fore)then
        h=reshape([-.5*stance,0.,.23,0., -.130,95.,.91,0., -.122,198.,1.27,0., &
        -.077,219.,1.40,0., .000,208.,1.24,0., .084,204.,.60,0., .151,182.,-.06,0., &
        .166,100.,-.26,0., .5*stance,0.,-.11,0.],[4,9])
      else
        h=reshape([-.5*stance,0.,.23,0., -.141,91.,.81,0., -.168,174.,.94,0., &
        -.147,186.,.89,0., -.090,145.,.92,0., -.014,134.,.87,0., .070,123.,.24,0., &
        .120,83.,-.12,0., .5*stance,0.,-.11,0.],[4,9])
      endif
      r=(ph-stance)*8./(1.-stance)
      j=min(7,int(r));r=r-j
      w=cat(h(:,max(j-1,0)),h(:,j),h(:,j+1),h(:,min(8,j+2)),r)
      p=[x+stride*w(1),foot-w(2)]
      theta=w(3)
    endif
    fet=p+rot([-17.,-58.],theta)
  end subroutine
  subroutine limb(k)
    integer,intent(in)::k
    real a(2),b(2),c(2),d(2),p(2),h(2),r(2),dir(2),q(2),base(2),norm(2),vx(2),toe(2),heel(2)
    real y,u,dd,g,ch,angle,s,th,f,rate,width,strength,shade,alt,w,amp,rx,z
    logical fore,near
    real pts(3,0:8),q0(3),q1(3),line(2,0:48),side(2,0:48),sil(2,98),v(2,5),inked(3)
    integer j,m,l
    call foottrack(k,a,p,d,angle)
    fore=k>=3;near=mod(k,2)==0
    strength=merge(1.1,.68,near)
    y=p(1)-a(1)
    if(fore)then
      b=a+[-45.+.35*y,116.-.18*(ground-p(2))-.00017*y*y]
    else
      b=a+[83.+.28*y,115.-.18*(ground-p(2))-.00020*y*y]
    endif
    dir=d-b;dd=max(1.,norm2(dir));dir=dir/dd
    norm=[dir(2),-dir(1)]
    amp=merge(1.,-1.,fore)
    alt=merge(158.,152.,fore)
    ch=min(126.,sqrt(max(0.,alt*alt-.25*dd*dd)))
    ch=ch*smooth(319.,220.,dd)+4.
    c=.5*(b+d)+amp*norm*ch
    anchors(:,k)=p
    h=a+[merge(-32.,20.,fore),-62.]
    pts(:,0)=[h,35.]
    pts(:,1)=[a,merge(75.,87.,fore)]
    pts(:,2)=[.53*a+.47*b+[merge(9.,-12.,fore),0.],merge(61.,70.,fore)]
    pts(:,3)=[b,44.]
    pts(:,4)=[.56*b+.44*c,31.]
    pts(:,5)=[c,24.]
    pts(:,6)=[.44*c+.56*d,13.]
    pts(:,7)=[d,19.]
    pts(:,8)=[p+rot([0.,-17.],angle),15.]
    do j=0,48
      u=j/6.;l=min(7,int(u));u=u-l
      q0=cat(pts(:,max(0,l-1)),pts(:,l),pts(:,l+1),pts(:,min(l+2,8)),u)
      line(:,j)=q0(:2);side(1,j)=q0(3)
    enddo
    do j=0,48
      dir=line(:,min(j+1,48))-line(:,max(0,j-1));dir=dir/max(.01,norm2(dir))
      side(:,j)=[dir(2),-dir(1)]*side(1,j)
      sil(:,1+j)=line(:,j)+side(:,j);sil(:,98-j)=line(:,j)-side(:,j)
    enddo
    call shape(sil,[31.,13.,12.],merge(.43,1.,near))
    if(near)then
      do m=1,43
        f=real(m)/44.
        shade=.12+.38*rnd(m+122,k)**2
        if(fore)then
          call path(horse([1061.+77.*f,328.-13.*f]),horse([1051.+235.*f,368.+6.*f]), &
               b+[-154.+256.*f,-17.],line(:,23)+side(:,23)*(2.*f-1.),.46,.97,gold,shade,.true.,19)
        else
          call path(horse([657.+115.*f,320.+17.*f]),horse([498.+249.*f,390.-127.*f]), &
               b+[-195.+311.*f,54.-119.*f],line(:,22)+side(:,22)*(2.*f-1.),.76,.58,gold,shade,.true.,19)
        endif
      enddo
    endif
    do m=0,36
      f=cos(pi*m/36.)
      shade=(.11+.50*rnd(m,621*k)**2)*strength
      if(m==0.or.m==36)shade=.84*strength
      inked=mix(copper,gold,rnd(m,k+51)**2)
      w=.38+.56*rnd(m+72,k)
      do j=0,48
        u=j/48.
        q=line(:,j)+side(:,j)*(f+.16*sin(9.*u+m*.3+.28*sin(phase*tau))*(1.-abs(f)))
        if(j>0)then
          rate=.33+.56*(sin(m*.034+8.*u))**2+.43*bell((u-.43)/.154)
          rate=rate*smooth(.05,.34,u)*(1.+bell((q(1)-pulse)/136.))
          call stroke(r,q,w,inked,shade*rate,.true.)
        endif
        r=q
      enddo
    enddo
    do m=1,10
      f=(m-5.5)/5.
      call path(line(:,32)+side(:,32)*f,.83*c+.17*d+side(:,34)*f,.67*d+.33*c+side(:,38)*f,d+side(:,41)*f,.75,.48,gold,.26*strength,.true.,9)
    enddo
    toe=p+rot([27.,0.],angle)
    heel=p+rot([-18.,0.],angle)
    v(:,1)=heel;v(:,2)=p+rot([-17.,-24.],angle);v(:,3)=p+rot([9.,-27.],angle)
    v(:,4)=toe;v(:,5)=heel
    call shape(v,[75.,25.,17.],1.)
    do j=1,4
      call stroke(v(:,j),v(:,j+1),1.88,gold,strength,.true.)
    enddo
    do j=1,12
      s=j/13.;call stroke(v(:,2)*(1.-s)+v(:,3)*s,heel*(1.-s)+toe*s,.67,copper,(.2+.7*rnd(j,k))*strength,.true.)
    enddo
    call halo(p,37.,gold,.25*strength)
  end subroutine
  subroutine sparks
    integer k,i
    real u,x,y,start,f,r,p(2),q(2),v(2),g,m,age
    do k=1,4
      u=modulo(phase-lag(k),1.)
      if(u>.68)cycle
      start=merge(1159.,681.,k>=3)+merge(22.,-8.,mod(k,2)==0)+.5*stance*stride
      if(u<.24)then
        p=[start-u*stride,ground]
        call dab(p,139.,23.,copper,1.3*(1.-u/.24),.true.,1.)
        call halo(p,96.,gold,.52*(1.-u/.24))
      endif
      do i=1,74
        age=u-.086*rnd(20+k,i)
        if(age<0.)cycle
        r=rnd(i+64,k)
        g=1.-smooth(.085,.32+r*.22,age)
        if(g<.002)cycle
        v=[-stride+1290.*(rnd(i+79,k+15)-.52),-151.-937.*r*r]
        p=[start,ground+4.*rnd(i+23,k)]+v*age+[0.,1810.*age*age]
        if(p(2)>ground+7.)cycle
        q=p-.006*(v+[0.,3620.*age])
        call stroke(p,q,.41+1.25*rnd(i,5*k),mix(copper,hot,r),g*(.5+1.3*r),.true.)
        call halo(p,6.+8.*r,gold,g*.23)
      enddo
    enddo
  end subroutine
  subroutine night
    integer i,j,k
    real x,y,u,h(4),a,f,z,p(2),q(2),v(3),sky(3)
    do i=0,nx-1
      x=(i+.5)*dx;u=x+t*69.
      h(1)=548.+94.*sin(u*.0054)+114.*noise(u*.0092,8.3)+32.*noise(u*.04,21.7)
      u=x+t*124.;h(2)=628.+63.*sin(u*.0081)+91.*noise(u*.0041,25.9)+23.*noise(u*.034,51.3)
      u=x+t*247.;h(3)=713.+32.*sin(u*.0032)+37.*noise(u*.021,16.7)+17.*noise(u*.064,22.1)
      u=x+t*482.;h(4)=772.+15.*noise(u*.021,22.2)+8.*noise(u*.041,15.1)
      do j=0,min(ny-1,ceiling(ground*py))
        y=(j+.5)*dy;u=x+t*28.
        a=.62+.38*noise(u*.0021,y*.0091)+.12*noise(u*.007,y*.052)
        v=mix([4.,6.,16.],[42.,75.,94.],smooth(-30.,638.,y)*a)
        v=v+[32.,18.,17.]*bell((y-600.)/213.)*bell((x-1460.)/720.)
        v=mix(v,[19.,37.,52.]+[11.,13.,14.]*smooth(h(1),h(1)+119.,y),smooth(h(1)-4.,h(1)+4.,y))
        v=mix(v,[12.,20.,31.]+[8.,10.,16.]*smooth(h(2),h(2)+77.,y),smooth(h(2)-3.,h(2)+3.,y))
        v=mix(v,[8.,14.,23.],smooth(h(3)-1.,h(3)+2.,y))
        v=mix(v,[15.,26.,34.],smooth(h(4)-1.,h(4)+2.,y))
        screen(:,i,j)=v
      enddo
    enddo
    do k=1,440
      p=[modulo(2000.*rnd(k,13)-t*29.,2000.)-40.,rnd(k,31)*533.]
      q=p+[-1.3,0.]
      call stroke(p,q,.4+.62*rnd(k,12),[145.,176.,182.],.47*rnd(k,323)*smooth(534.,301.,p(2)),.true.)
    enddo
    do k=1,280
      p=[modulo(2200.*rnd(k,52)-t*1240.,2200.)-120.,791.+32.*rnd(k,14)]
      q=p+[-7.-116.*rnd(k,421),0.]
      call stroke(p,q,.6,[54.,74.,98.],rnd(k,687)*.27,.true.)
    enddo
  end subroutine
  subroutine ripples
    integer i,j
    real x,y,u,v,h,z,q,light,blur,uv,sharp,c(3),base(3),f
    do j=max(0,nint(ground*py)),ny-1
      y=(j+.5)*dy-ground
      do i=0,nx-1
        x=(i+.5)*dx
        u=x+dist
        h=noise(u*.0049,y*.32)+.5*noise(u*.018,y*.83+t)-.75
        z=noise(u*.0024,y*.07-t*.31)-.5
        v=ground-abs(y*(2.18+h*.36)+14.*h+4.*z)
        q=x+(18.+y*.28)*z+10.*h
        c=bilerp(screen,q*px-.5,v*py-.5)
        sharp=.79+.30*(1.+h)*smooth(235.,12.,y)
        base=[4.,8.,16.]+[16.,23.,27.]*max(0.,.53-h)*exp(-.009*y)
        screen(:,i,j)=base+c*[1.,.77,.56]*sharp*max(.38,1.-y/529.)
      enddo
    enddo
  end subroutine
  subroutine paint
    integer i,j
    real c(3),v,lum,x,y
    screen=0.
    phase=clock_at(t)
    extend=smooth(2.61,3.35,t)
    stride=1920.+453.*extend
    dist=1920.*phase+453.*max(0.,phase-clock_at(3.))
    pulse=1750.-2020.*(t-2.76)
    pitch=.045*sin(tau*(phase-.34))
    bob=23.*cos(tau*(phase-.345))+6.*sin(2.*tau*phase)
    headshake=13.*sin(tau*phase-1.8)+11.*extend
    call night
    call limb(1);call limb(3)
    call hair;call thorax
    call limb(2);call limb(4)
    call head
    call sparks
    do i=1,220
      x=modulo(1821.*rnd(i,431)-dist*.21,1510.)
      y=449.+156.*cos(rnd(i,299)*tau+phase*.27)-.12*(x-806.)
      v=(.17+.79*bell((x-pulse)/251.))*rnd(19,i)**2
      call stroke([x,y],[x-2.-6.*rnd(i,289),y+.6],.44+1.1*rnd(13,i),gold,v,.true.)
    enddo
    call diffuse(7.4,.69,53.)
    call diffuse(38.,.51,67.)
    call ripples
    do j=0,ny-1
      y=(j+.5)*dy
      do i=0,nx-1
        x=(i+.5)*dx
        c=screen(:,i,j)
        lum=maxval(c)
        c=c/(1.+.00131*c)
        c=c*(1.-.13*((x-960.)/960.)**2-.10*((y-540.)/540.)**2)
        screen(:,i,j)=c+1.96*(rnd(i,j)-.5)
      enddo
    enddo
  end subroutine
end module
