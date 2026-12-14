module air
 use optics
 implicit none
 private
 public::weather,flight,beacon
contains
 subroutine weather
  real::x,y,u,v,a,b,q,p,c(3),hot(3),slate(3),lit(3),disk,corona,back,shaft,layer,shad,glow,r,az
  real::dx,dy,df,distant,shade,edge,rim,haze,ray,ray2,inv,rz,wd,hh(3)
  integer::i,j,k
  ! The sky turns with the camera. The island silhouettes are seen in successive layers of mist.
  do i=1,w
   x=(i-.5)*px;u=(x-ox)/f
   az=yaw-atan(u);inv=1./sqrt(1.+u*u)
   dx=az-sunaz
   hh(1)=.117*ramp(.05,.70,abs(dx))*(.25+fbm(7.*az,216.7))
   hh(2)=.108*ramp(.23,1.07,abs(dx+.092))*(.07+fbm(11.2*az,15.33))
   hh(3)=.125*ramp(.39,.87,abs(dx+.013))*(.15+fbm(17.*az,31.24))
   do j=1,min(h,ceiling((hor+.015)*h))
    y=(j-.5)*px
    v=(hor-y)/f
    b=v*inv
    dy=b-sunup
    r=sqrt(dx**2+dy**2)
    glow=exp(-sq(r/.33))
    corona=exp(-r*17.)+1.62*exp(-r*38.)
    disk=ramp(.034,.032,r)
    hot=mix([.865,.376,.135],[1.35,.807,.346],glow)
    c=mix(hot,[.156,.254,.385],ramp(.034,.339,b))
    ! Two wind shears. Low clouds are cut by a channel of late light near the solar disc.
    a=az*4.91+.026*seconds+.11
    p=b*10.3
    q=fb3(a,p)
    df=fbm(a*2.95+q,p*3.48-q)
    rz=fb3(a*14.2-.2*seconds,p*18.9)
    layer=.48*q+.38*df+.14*rz +.22*ramp(.032,.184,b)-.161*ramp(.052,.100,b)*ramp(.160,.09,b) - .10*glow
    layer=layer-.17*ramp(.024,.003,b)
    back=fb3(az*9.12+seconds*.014,b*37.2+q)
    layer=layer+.113*(back-.551)-.021*ramp(.125,.274,b)

    shade=ramp(.447,.611,layer)
    edge=ramp(.405,.48,layer)
    rim=ramp(.512,.427,layer)*edge
    shad=sat((layer-.431)*3.5)
    lit=mix([.774,.283,.115],[1.14,.619,.26],glow)+[.35,.30,.22]*rim
    slate=mix([.433,.242,.214],[.085,.135,.208],ramp(.015,.185,b))
    slate=slate*(1.26-.46*shad+.24*(rz-.5))
    slate=slate+[.204,.126,.114]*ramp(.529,.22,back)*ramp(.651,.461,layer)
    slate=slate+[.075,.073,.093]*ramp(.682,.431,df)*ramp(.062,.221,b)
    slate=slate+[.365,.173,.037]*glow*(1.-.6*shade)
    c=mix(c,mix(lit,slate,ramp(.410,.535,layer)),edge)
    ! High thin cloud filaments crossing the light.
    ray=fb3(az*6.95+.044*seconds,b*106.+.24*q)
    ray2=ramp(.5,.76,ray)*ramp(.201,.103,b)
    c=mix(c,[.58,.202,.122]+glow*[.56,.302,.064],.55*ray2*(1.-edge))
    c=c+corona*[1.1,.731,.338]*(1.-.77*shade-.29*ray2)
    c=c+disk*[2.9,2.56,1.65]*(1.-.925*shade-.34*ray2)
    shaft=noise(7.1*atan2(dy,dx)+.019*seconds,41.1)
    c=c+[.076,.050,.026]*(.22+shaft)*glow
    c=mix(c,[.979,.492,.25]+glow*[.418,.371,.163],ramp(.046,.0,b)*.38)
    do k=1,3
      wd=.00065+.9*px
      haze=ramp(hh(k)+wd,hh(k)-wd,b)
      if(haze<=0.)cycle
      distant=(4.-k)/3.
      c=mix(c,mix([.074,.12,.157],[.64,.327,.237]+[.34,.161,.036]*glow,distant**1.4),haze)
    enddo
    c=mix(c,[.489,.354,.31]+[.62,.387,.203]*glow,ramp(.051,.004,b)*.206)
    pic(:,i,j)=c
   enddo
  enddo
 endsubroutine

 subroutine beacon
  integer::i,j,j0,j1
  real::x,y,d,signum,a,b,q,alt,r,foot,core,bright,hot,side,scale,stripe
  real::p(3),tint(3),color(3),power,shadow
  if(t<31.)return
  p=project(0.,0.,.21);scale=f/p(3)
  power=ramp(31.,41.,t)
  tint=[1.24,.652,.19];color=[1.32,.969,.415]
  side=abs(sin(angle))
  ! Two opposed collimated bundles travel in moving salt haze.
  do i=1,w
   x=(i-.5)*px;d=x-p(1);a=abs(d)
   signum=sign(1.,d*sin(angle))
   b=signum*cos(angle)
   q=d*cos(angle)/(f*sign(1.,sin(angle))*max(.115,side))
   if(q<-.972)cycle
   alt=hor+(p(2)-hor)*(1.+q)
   foot=.342*scale*(1.+q)+.048*a/(side+.083)
   j0=max(1,int((alt-2.2*foot)*h));j1=min(h,ceiling((alt+2.2*foot)*h))
   bright=(.185+.198*b+.146*b*b)*power*side**.45*exp(-1.126*a/max(.145,side))
   do j=j0,j1
    if(dep(i,j)<p(3)/(1.+q)-.32)cycle
    y=(j-.5)*px;r=(y-alt)/foot
    stripe=fb3(x*6.-seconds*.35,y*19.1)
    core=exp(-r*r*2.1)+.52*ramp(.79,.283,abs(r))
    shadow=.71+.32*stripe+.21*noise(47.*r,6.1)
    pic(:,i,j)=pic(:,i,j)+tint*bright*core*shadow
   enddo
  enddo
  hot=power*(.55+1.15*flash)
  r=.78*scale+.12*flash*power
  call dab(p(1),p(2),r,r,tint,-.37*hot,1)
  call dab(p(1),p(2),.308*scale,.278*scale,color,-1.72*hot,1)
  call dab(p(1),p(2),r*2.75,.004+scale*.036,color,-.29*hot,1)
  call dab(p(1),p(2),r*6.,.017+scale*.012,[.79,.441,.121],-.127*flash*power,1)
 endsubroutine

 subroutine flight
  integer::k,side,i,seed
  real::phase,bank,span,wing,dt,bob,x,y,z,u,v,r,ang,trail
  real::base(3),a(3),b(3),c(3),color(3),dark(3),along(3),across(3),up(3),world(3)
  if(t<35.)return
  ! Banked gulls with continuously flexing inner wings and lagging primaries.
  do k=1,30
    seed=651*k
    dt=t-74.-rnd(seed+1)*21.
    z=-2.-17.*rnd(seed+2)
    y=1.95-6.*rnd(seed+3)
    x=.242*dt+8.*rnd(seed+4)-5.
    span=.31+.202*rnd(seed+5)
    ang=1.58+.52*sin(dt*.031+seed)
    if(k>26)then
      dt=t-87.-(k-27)*7.4
      x=.385*dt-2.75+.21*(k-27)
      y=-3.46+1.215*sin(.052*dt+seed)-.2*(k-27)
      z=8.+(k-27)*1.5+.082*dt
      span=.43+.069*rnd(seed+5)
      ang=1.94-.42*sin(.035*dt+seed)
    endif
    phase=seconds*(13.14+1.82*rnd(seed+6))+seed
    bank=.31+.78*sin(.04*dt+.51*seed)
    wing=.42+.33*cos(.136*dt+seed)
    bob=.052*cos(phase)*wing+.27*sin(.083*dt+seed)
    base=[x,y+bob,z];world=project(x,y+bob,z)
    if(world(3)<1..or.world(1)<-.15.or.world(1)>ar+.15)cycle
    along=[sin(ang),.07*cos(.084*dt),cos(ang)]
    across=[cos(ang)*cos(bank),sin(bank),-sin(ang)*cos(bank)]
    up=[-cos(ang)*sin(bank),cos(bank),sin(ang)*sin(bank)]
    dark=[.045,.051,.075];color=[.764,.682,.548]
    if(k<=26)color=[.326,.254,.219]
    call rod(base-span*.35*along,base+span*.31*along,.054*span,dark,.99)
    call rod(base-.184*span*along+.046*span*up,base+.23*span*along+.044*span*up,.043*span,color,.94)
    call point(base+.254*span*along+.041*span*up,.072*span,color,1.)
    call rod(base+.279*span*along+.05*span*up,base+.384*span*along+.023*span*up,.022*span,dark,.92)
    do side=-1,1,2
      call rod(base-span*.215*along,base+span*(-.44*along+side*.082*across),.034*span,dark,.94)
      a=base
      do i=1,15
       u=i/15.
       v=.146*sin(pi*u)+.106*sin(tau*u)+wing*sin(phase-1.24*u)*(.75*u+.126*u*u)
       trail=.13*sin(pi*u)-.24*u*u
       b=base+span*(side*u*(1.-.284*wing*sq(cos(phase-.76)))*across+v*up+trail*along)
       r=.078*span*(1.-u**2)*(.79+.29*sin(pi*u))+.008*span
       c=mix(color,dark,ramp(.536,.984,u))
       c=mix(c,dark,.28+.24*side*sin(bank))
       call rod(a,b,r,dark,.92)
       call rod(a+up*r*.42,b+up*r*.42,.69*r,c,.9)
       a=b
      enddo
    enddo
  enddo
  call gannet
 endsubroutine
 ! A gannet breaks out of the spindrift. The nearest pair of wings are cambered surfaces,
 ! with separate primaries, a moving elbow and a swept wrist.
 subroutine gannet
  integer::side,i,j
  real::x,y,z,dt,ang,bank,phase,amp,vx,vy,vz,s,theta,r,span,u,v
  real::base(3),ahead(3),crosswing(3),lift(3),axis(3),q(3),col(3),p(3),shade(3),silk(3)
  real::mesh(3,0:46,0:12),head(3),goldcap(3),tar(3),belly(3)
  real::tail(3),bill(3),cheek(3)
  if(t<45..or.t>131.)return
  dt=t-100.
  x=6.21+.445*dt+.003*dt*dt
  z=20.614+.382*dt-.009*max(0.,dt)**2
  y=-5.687+.102*dt+.857*sin(.104*dt+.32)
  base=[x,y,z]
  p=project(x,y,z)
  if(p(3)<2..or.p(1)<-.36.or.p(1)>ar+.36.or.p(2)>1.27) return
  vx=.445+.006*dt;vz=.382-.018*max(0.,dt)
  vy=.102+.0891*cos(.104*dt+.32)
  ang=atan2(vx,vz)
  phase=.453*dt+.87
  bank=.136+.671*sin(.071*dt+.642)
  amp=(.33+.226*cos(.17*dt))*ramp(14.,1.,dt)
  span=.808
  ahead=unit([vx,vy,vz]);axis=[cos(ang),0.,-sin(ang)]
  lift=cross(ahead,axis)
  crosswing=axis*cos(bank)+lift*sin(bank)
  lift=cross(ahead,crosswing)
  base=base+.067*amp*lift*cos(phase)
  tar=[.034,.048,.067];goldcap=[.98,.683,.272];silk=[.947,.849,.694]
  belly=[.227,.284,.333]
  do side=-1,1,2
    do i=0,46
     u=i/46.
     do j=0,12
      v=j/12.
      mesh(:,i,j)=wing_vertex(u,v,side)
     enddo
    enddo
    do i=1,46
      u=i/46.
      col=mix(silk,tar,ramp(.588,.691,u))
      do j=1,12
       v=j/12.
       shade=col*(.84+.21*sin(pi*v)+.06*sin(202.*u)*v)
       if(j==1)shade=shade*1.38
       if(j>9)shade=shade*(.91+.08*cos(65.*u))
       call facet(mesh(:,i-1,j-1),mesh(:,i-1,j),mesh(:,i,j),shade)
       call facet(mesh(:,i-1,j-1),mesh(:,i,j),mesh(:,i,j-1),shade)
      enddo
    enddo
    do i=1,6
      s=(i-.5)/6.
      q=wing_vertex(.741+.21*s,.55,side)
      p=wing_vertex(.842+.159*s,.739,side)-ahead*(.083-.049*s)*span
      call facet(q,wing_vertex(.779+.212*s,.94,side),p,tar*1.26)
    enddo
    tail=base+span*(-.431*ahead+.087*side*crosswing-.009*lift)
    call facet(base-.174*span*ahead,tail,base-.509*span*ahead+.017*lift,silk)
  enddo
  do i=0,46
   u=i/46.
   if(u>.79)then
    v=(u-.79)/.21
    r=sin(pi*(.176+.824*v))*.061
   else
    r=.076*max(.0,sin(pi*u/.916))**.71
   endif
   q=base+span*((u*.687-.368)*ahead+(.016+.047*ramp(.52,.931,u))*lift)
   do j=0,12
    theta=tau*j/12.
    mesh(:,i,j)=q+r*span*(cos(theta)*crosswing+1.183*sin(theta)*lift)
   enddo
  enddo
  do i=1,46
   do j=1,12
    shade=mix(silk,goldcap,ramp(.731,.918,i/46.))
    if(j>6)shade=shade*.806
    call facet(mesh(:,i-1,j-1),mesh(:,i-1,j),mesh(:,i,j),shade)
    call facet(mesh(:,i-1,j-1),mesh(:,i,j),mesh(:,i,j-1),shade)
   enddo
  enddo
  head=base+span*(.251*ahead+.061*lift)
  bill=head+span*(.201*ahead-.047*lift)
  do side=-1,1,2
   cheek=head+span*(.046*ahead+.035*side*crosswing)
   call facet(cheek+.026*lift,bill,cheek-.024*lift,[.82,.644,.349])
   call rod(cheek,bill,.003,tar,1.)
   call point(head+.056*side*crosswing+.012*lift,.013,tar,1.)
  enddo
 contains
  function wing_vertex(u,v,side)result(p)
   real,intent(in)::u,v
   integer,intent(in)::side
   real::chord,rise,slant,sweep,lag,bow,p(3),spread
   lag=phase-1.38*u
   bow=.123*sin(pi*u)+.077*sin(tau*u)
   rise=bow+amp*sin(lag)*(.77*u+.174*sq(u))
   sweep=.136*sin(pi*u)-.289*u**3
   chord=.156*(1.-.433*u)*(1.-u**7)+.033*sin(pi*u)
   slant=.014*sin(pi*v)*(1.-u)+chord*(.37-v)*.17*sin(lag)
   spread=u*(1.-.17*amp*sq(cos(lag)))+.011*cos(193.*u)*v*v*v
   p=base+span*((rise+slant)*lift+side*spread*crosswing+(sweep+(.46-v)*chord)*ahead)
  endfunction
 endsubroutine

 subroutine facet(a,b,c,color)
  real,intent(in)::a(3),b(3),c(3),color(3)
  integer::i,j,i0,i1,j0,j1
  real::p(3),q(3),r(3),d,u,v,x,y,wx,wy,vx,vy,z,lit,warm,normal(3),tint(3)
  p=project(a(1),a(2),a(3));q=project(b(1),b(2),b(3));r=project(c(1),c(2),c(3))
  p(1:2)=p(1:2)*h+.5;q(1:2)=q(1:2)*h+.5;r(1:2)=r(1:2)*h+.5
  wx=q(1)-p(1);wy=q(2)-p(2);vx=r(1)-p(1);vy=r(2)-p(2)
  d=wx*vy-wy*vx
  if(abs(d)<1.e-7)return
  d=1./d
  i0=max(1,ceiling(min(p(1),q(1),r(1))));i1=min(w,int(max(p(1),q(1),r(1))))
  j0=max(1,ceiling(min(p(2),q(2),r(2))));j1=min(h,int(max(p(2),q(2),r(2))))
  if(i0>i1.or.j0>j1)return
  normal=unit(cross(b-a,c-a))
  if(dot_product(normal,[sn*dist,eye,cs*dist]-a)<0.)normal=-normal
  lit=sat(dot_product(normal,[-sin(sunaz),sunup,-cos(sunaz)]))
  warm=sat(.41-.46*normal(1)+.38*normal(2))
  tint=color*([.265,.317,.384]+[.53,.471,.31]*warm+lit*[1.13,.711,.21])
  do j=j0,j1
   y=j-p(2)
   do i=i0,i1
    x=i-p(1)
    u=(x*vy-y*vx)*d;v=(y*wx-x*wy)*d
    if(u<0..or.v<0..or.u+v>1.)cycle
    z=p(3)+u*(q(3)-p(3))+v*(r(3)-p(3))
    if(z>=dep(i,j))cycle
    dep(i,j)=z;pic(:,i,j)=tint
   enddo
  enddo
 endsubroutine
end module
