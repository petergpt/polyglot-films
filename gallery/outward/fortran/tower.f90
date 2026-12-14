module tower
 use optics
 implicit none
 private
 public::phare
 real,parameter::iron(3)=[.038,.045,.067],tin(3)=[.317,.254,.218],brass(3)=[.741,.389,.116],gold(3)=[1.28,.711,.239]
contains
 subroutine lens
  integer::i,j,k,l
  real::x,y,r,phi,edge,prism,facet,slant,flare,glaze,heat,alpha,clip,lensr,face,ray,spark
  real::wear,spot,soot,coating,scrape,bead,u,v,rr,grind,q,d
  real::c(3),sun(3),cold(3),amber(3),fire(3),finish(3),footprint
  d=dist-zglass
  lensr=bull/radius
  clip=1.-ramp(40.,46.,t)
  heat=ramp(22.,44.,t)
  sun=[1.764,.834,.223];cold=[.271,.545,.664];amber=[.418,.124,.031]
  do j=max(1,int((oy-2.49*radius)*h)),min(h,ceiling((oy+2.49*radius)*h))
   y=((j-.5)*px-oy)*lensr
   do i=max(1,int((ox-2.49*radius)*h)),min(w,ceiling((ox+2.49*radius)*h))
    x=((i-.5)*px-ox)*lensr
    r=sqrt(x*x+y*y)
    if(r>.521)cycle
    rr=r/bull
    alpha=1.
    phi=atan2(y,x)
    ray=noise(.261*t+sin(phi)*5.,cos(phi)*5.+.0063*t)
    wear=fb3(x*167.,y*167.)
    soot=noise(34.21*x,37.71*y)
    grind=.846+.272*wear+.213*soot
    if(rr<1.)then
     ! The earlier shot is seen directly through the clear eye, with reflected edge glints.
     if(clip>0.)then
      edge=ramp(.843,1.,rr)
      flare=exp(-sq((sin(phi+.721-.004*t))/.375))*sq(rr)
      glaze=ramp(2.,16.,t)*(.023+.163*edge+.211*flare+.04*wear)
      alpha=glaze+(1.-glaze)*max(ramp(clip-.031,clip,rr),ramp(41.,45.75,t)*.952)
     endif
     if(abs(x)>coverage*ar*lensr*.5.or.abs(y)>coverage*lensr*.5)alpha=1.
     k=nint(alpha*255.)
     if(k>127)k=k-256
     rgb(4,i,j)=int(k,int8)
     c=mix(gold,[2.33,1.83,.546],.51*heat+1.45*flash*heat+.56*(1.-sq(rr)))
     c=c+sun*(.23+1.1*ramp(.859,1.,rr))*ray
    elseif(r<.494)then
     ! Each annulus has a hot refracting facet, a polished lip and a receding dark return.
     q=r-bull
     u=23.94*q+31.6*q*q
     prism=fract(u)
     l=int(u)
     face=sin(phi*3.+.049*t+.236*l)
     slant=sin(phi+.119*l+.013*t)
     v=cos(phi*7.+.284*l+.041*t)
     spot=.58+.44*face+.184*v+.21*ray
     bead=exp(-sq((prism-.077)/.053))
     spark=exp(-sq((prism-.734-.116*slant)/.091))
     facet=ramp(.044,.751,prism)*ramp(1.,.787,prism)
     flare=exp(-sq((face-.61)/.054))
     edge=ramp(.012,.078,prism)*ramp(1.,.922,prism)
     fire=[1.976,1.103,.311]*exp(-3.19*q)
     c=amber*(.34+.49*spot)+sun*(.21*spot+.21)*facet
     c=c+fire*(spark*(.117+.61*spot)+.27*flare+.416*bead)
     c=c+fire*sq(ramp(.868,.24,prism))*sq(spot)*.33
     c=c+cold*(.154+.27*ray)*ramp(.16,.87,prism)*ramp(.532,-.313,face)
     c=mix([.074,.043,.041],c,edge)
     c=c+(.79+spot)*bead*[1.301,.724,.255]
     c=c+(.227+.23*spot)*exp(-sq((prism-.898)/.017))*[1.11,.704,.379]
     scrape=noise(u*36.,18.*sin(phi)+14.*cos(phi))
     coating=noise(x*4.+sin(phi)*74.,y*13.+cos(phi)*74.)
     c=c*(.76+.19*grind+.102*scrape+.114*coating)
     c=c+(.178*exp(-sq(q/.113))+.35*flash*heat)*sun
     c=c+(.379+.32*face)*max(0.,wear-.57)*white
     ! Above the Nyquist limit use the mean transmission of one annulus.
     footprint=(23.94+63.2*q)*lensr*px
     finish=gold*(.57+.31*spot+.33*flash*heat)+amber*(.28+spot*.33)
     c=mix(c,finish,ramp(.092,.796,footprint))
    else
     u=(r-.494)/.027
     c=mix(iron,brass*(.91+.28*sin(phi-.55))*grind,ramp(0.,.27,u)*ramp(.99,.47,u))
     c=c+[1.13,.781,.266]*exp(-sq((u-.263)/.082))*(.68+.47*sin(phi*3.))
     if(abs(sin(12.*phi))<.17)c=mix(c,iron,.82)
    endif
    pic(:,i,j)=c;dep(i,j)=d
   enddo
  enddo
 endsubroutine

 ! Ray intersections with the turned copper, stone and sheet iron of the tower.
 subroutine lathe(y0,y1,r0,r1,metal)
  real,intent(in)::y0,y1,r0,r1
  integer,intent(in)::metal
  real::x,y,z,r,sl,a,b,c,d,rt,u,v,lo,hi,rr,k0,k1,dx,phi,turn,lit,hot,shade,stain
  real::rise,rough,band,block,drip,streak,wind,bar,top,cut,grain1,goldrim,sun
  real::col(3),stone(3),paint(3),ashlar,sill,soot,lintel,hatch,course,joint
  integer::i,j,ix0,ix1,j0,j1
  if(dist<=min(r0,r1))return
  sl=(r1-r0)/(y1-y0)
  r=r0+sl*(eye-y0)
  c=dist*dist-r*r
  rr=max(r0,r1)
  k0=f/max(.04,dist-rr);k1=f/(dist+rr)
  dx=rr*k0
  lo=min(k0*(eye-y0),k1*(eye-y0),k0*(eye-y1),k1*(eye-y1))
  hi=max(k0*(eye-y0),k1*(eye-y0),k0*(eye-y1),k1*(eye-y1))
  ix0=max(1,int((ox-dx)*h));ix1=min(w,ceiling((ox+dx)*h))
  j0=max(1,int((hor+lo)*h));j1=min(h,ceiling((hor+hi)*h))
  do j=j0,j1
   v=(hor-(j-.5)*px)/f
   b=dist+r*sl*v
   do i=ix0,ix1
    u=((i-.5)*px-ox)/f
    a=1.+u*u-sq(sl*v)
    rt=b*b-a*c
    if(rt<=0.)cycle
    d=c/(b+sqrt(rt))
    y=eye+v*d
    if(d<=.01.or.d>dep(i,j).or.y<y0.or.y>y1)cycle
    x=u*d;z=dist-d
    phi=atan2(x,z)+yaw
    turn=(phi/tau)
    rise=(y-y0)/(y1-y0)
    sun=-cos(phi-sunaz)
    lit=sat((sun-sl*sunup+.22)*.84)
    shade=sat(.55+.38*cos(phi+.83)-.167*sin(phi*3.3))
    rough=fb3(phi*19.,y*31.)
    stain=fb3(phi*5.71+2.,y*2.71)
    drip=noise(phi*53.6+1.,y*1.27)
    streak=fb3(phi*14.8+.83,y*.836)
    grain1=.764+.186*rough+.088*drip+.122*stain
    goldrim=exp(-sq((phi+1.149)/.12))
    select case(metal)
    case(1) ! Paint eroding from the masonry, with bands of iron oxide.
     course=(y+.05)*4.39
     block=ramp(.018,.069,fract(course))
     joint=fract(13.*turn+.5*floor(course))
     ashlar=ramp(.025,.060,joint)
     sill=noise(real(floor(course)),real(floor(13.*turn+.5*floor(course))))
     stone=[.352,.392,.427]+[.309,.238,.108]*shade+[.83,.395,.099]*lit+[.16,.077,.019]*goldrim
     paint=[.205,.036,.036]+[.323,.048,.006]*shade+lit*[.683,.199,.053]
     band=max(ramp(-6.17,-6.141,y)*ramp(-4.41,-4.447,y),ramp(-2.024,-1.978,y))
     col=mix(stone,paint,band)
     col=col*(.872+.128*block)*grain1*(.886+.081*ashlar+.064*sill)
     ! Salt and wash streaks below the gallery supports and lower ledge.
     soot=fb3(34.*phi,y*.691)*(.4+.63*drip)
     lintel=ramp(-1.4,-2.8,y)*ramp(-4.04,-2.39,y)+ramp(-6.1,-6.6,y)*ramp(-7.6,-6.45,y)
     col=mix(col,[.232,.121,.082],.51*lintel*ramp(.295,.654,soot))
     hatch=fract(12.*turn-.225)
     col=col*(1.-.29*ramp(.112,.015,abs(hatch-.5))*ramp(-2.16,-1.34,y))
     wind=ramp(.55,.779,.34*stain+.31*streak+.21*rough+.14*drip)
     col=mix(col,[.166,.091,.069]+lit*[.401,.215,.095],wind*.693)
     col=col*(.461+.54*ramp(-1.292,-1.886,y))*(.591+.419*ramp(-9.211,-8.617,y))
     ! Recessed window openings and the narrow keeper's door.
     dx=abs(fract(turn*4.+.381)-.50)
     top=abs(fract((y+7.473)/1.709+.45)-.5)
     if(y< -8.014)then
       top=abs(y+8.582)*.263
       dx=abs(fract(turn*4.+.25)-.50)*.76
     endif
     if(dx<.1.and.top<.171.and.y< -2.237)then
      col=mix(col,stone*.72,.79)
      if(top>.146.and.dx<.102)col=mix(iron,stone,.51)
      if(dx<.078.and.top<.143)col=iron*.68
      if(y< -8.014.and.dx<.059.and.top<.122)then
       col=[.048,.099,.104]*(.61+.55*grain1)*(.75+.239*ramp(.024,.164,fract(phi*18.)))
       if(abs(y+8.36)<.048.and.dx<.031)col=gold*.66
      endif
      if(dx<.052.and.top<.119.and.y> -8.014.and.dx>.006.and.top>.011)then
       col=mix([.164,.227,.248],[1.274,.601,.134],ramp(-6.3,-3.2,y))
      endif
     endif
    case(2) ! Hammered, seam-joined red copper roof.
     cut=fract(34.*turn+.33)
     col=([.246,.036,.024]+[.481,.077,.029]*shade+.55*lit*gold+[.169,.079,.022]*goldrim)*grain1
     col=col*(.524+.45*ramp(.01,.138,cut))+.37*gold*ramp(.87,.981,cut)*shade
     col=col*(.61+.42*ramp(.009,.095,rise))
    case(3) ! Prismatic panels either side of the bull's eye.
     bar=abs(fract(turn*18.+.5)-.5)
     band=fract(y*24.+.21)
     hot=(.317+.61*noise(25.*phi+.067*t,2.61*y))*(.61+.51*flash)
     col=([.056,.045,.041]+gold*ramp(.92,.30,abs(y))*(.24+hot))*(.37+.618*ramp(.0,.28,band))
     col=col+[.377,.421,.442]*ramp(.031,.23,bar)*ramp(.239,.192,bar)
     col=col+gold*(.25+.36*hot)*ramp(.88,.97,band)
     col=col*grain1*(.47+.476*ramp(.014,.078,bar))
    case(4)
     col=mix(iron,[.529,.411,.349],.22*shade+.37*lit+.36*goldrim)*grain1
     col=col*(.63+.36*ramp(.09,.211,rise))
     col=col+brass*.24*shade*exp(-sq((rise-.721)/.082))
    case(5)
     col=mix([.138,.153,.172],[.739,.653,.543],.19+.53*shade+.47*lit)*grain1
    case default
     col=mix(iron,brass,shade*.53+lit*.7)*grain1+.34*gold*goldrim
     col=col+gold*(.596*exp(-sq((rise-.78)/.11))+.31*exp(-sq((rise-.13)/.051)))*shade*grain1
    endselect
    dep(i,j)=d;pic(:,i,j)=col
   enddo
  enddo
 endsubroutine

 subroutine disk(y,r,col)
  real,intent(in)::y,r,col(3)
  integer::i,j
  real::d,horiz,q,u,v,x,z,rr,az,weathering,arc,groove,spoke,sheen,beam,shade,surf(3)
  do j=1,h
   horiz=hor-(j-.5)*px
   if(abs(horiz)<.0001)cycle
   d=f*(y-eye)/horiz
   if(d<.001.or.abs(d-dist)>r)cycle
   q=sqrt(r*r-sq(d-dist))*f/d
   do i=max(1,ceiling((ox-q)*h)),min(w,int((ox+q)*h))
    if(dep(i,j)<d)cycle
    ! Circular tool marks and a warm reflection over the cast-iron turntable.
    x=((i-.5)*px-ox)*d/f
    z=dist-d
    rr=sqrt(x*x+z*z)
    az=atan2(x,z)+yaw
    u=cs*x+sn*z;v=cs*z-sn*x
    weathering=fb3(43.86*u,42.74*v)
    arc=rr/r
    groove=.71+.29*ramp(.04,.116,fract(arc*12.))
    spoke=ramp(.105,.0,abs(sin(az*8.)))
    sheen=exp(-sq((arc-.896)/.019))+.791*exp(-sq((arc-.962)/.011))
    beam=exp(-sq(sin(az-.12)/.47))
    shade=.59+.66*weathering-.22*spoke
    surf=col*shade*groove+[.369,.206,.057]*sheen*shade
    if(y>-.9)surf=surf+gold*(.053+.091*beam+.068*flash)*shade*ramp(1.,.63,arc)
    dep(i,j)=d;pic(:,i,j)=surf
   enddo
  enddo
 endsubroutine
 subroutine hoop(y,r,size,metal)
  real,intent(in)::y,r,size,metal(3)
  real::a,b,c(3)
  integer::i
  do i=1,96
   a=tau*(i-.5)/96.+.003
   b=tau/192.
   c=metal*(.97-.48*sin(a-.14))
   call rod(polar(a-b,y,r),polar(a+b,y,r),size,c,1.)
  enddo
 endsubroutine
 ! Machined uprights have grazing highlights on the brass lip and oxidised iron in shadow.
 subroutine strut(az,rc,thick,bottom,top)
  real,intent(in)::az,rc,thick,bottom,top
  integer::i,j,j0,j1
  real::x0,z0,d,q,u,s,b,dx,dz,y,turn,grain1,light,streak,lit,metal,age,shine,pit
  real::c(3),warm(3)
  x0=rc*sin(az-yaw);z0=dist-rc*cos(az-yaw)
  if(z0<thick)return
  do i=1,w
    u=((i-.5)*px-ox)/f
    s=z0+u*x0
    b=s*s-(1.+u*u)*(x0*x0+z0*z0-thick*thick)
    if(b<0.)cycle
    d=(s-sqrt(b))/(1.+u*u)
    q=f/d
    j0=max(1,int((hor+q*(eye-top))*h)+1)
    j1=min(h,int((hor+q*(eye-bottom))*h))
    dx=(u*d-x0)/thick;dz=(z0-d)/thick
    turn=atan2(dx,dz)
    shine=sin(turn-az*.36)
    light=exp(-sq((shine+.72)/.175))+.53*exp(-sq((shine-.681)/.192))
    metal=exp(-sq((shine+.24)/.052))
    warm=gold*(.8+.42*sat(-sin(az)))
    lit=.054+.67*sat(-sin(az)*shine+.32*dz)
    do j=j0,j1
     if(dep(i,j)<d)cycle
     y=eye+(hor-(j-.5)*px)/q
     streak=fb3(turn*11.+az*5.,y*12.7)
     age=noise(turn*3.64,y*2.5+az)
     pit=noise(turn*22.,y*146.)
     grain1=.55+.48*streak+.26*pit
     c=iron*(.61+age*.48)+warm*(.094+.2*lit)*grain1
     c=c+warm*light*grain1*(.58+.39*age)+[.21,.267,.286]*metal
     c=c*mix(.51,1.,ramp(.011,.064,abs(y)))
     c=c+warm*.29*exp(-sq((fract((y+.004)*1.777)-.94)/.029))
     c=c+(.21+.46*lit)*gold*exp(-sq((y-.024)/.211))*flash
     pic(:,i,j)=c;dep(i,j)=d
    enddo
  enddo
 endsubroutine
 subroutine stud(a,r,wash)
  real,intent(in)::a(3),r,wash
  integer::i,j
  real::p(3),sz,x,y,z,r2,v,scuff,shine,rim,hot,depth
  real::c(3)
  p=project(a(1),a(2),a(3))
  if(p(3)<r)return
  sz=f*r/p(3)
  if(sz<1.2*px)then
   call point(a,r,[.342,.182,.064],1.)
   return
  endif
  do j=max(1,int((p(2)-sz)*h)),min(h,ceiling((p(2)+sz)*h))
   y=((j-.5)*px-p(2))/sz
   do i=max(1,int((p(1)-sz)*h)),min(w,ceiling((p(1)+sz)*h))
    x=((i-.5)*px-p(1))/sz;r2=x*x+y*y
    if(r2>.997)cycle
    z=sqrt(1.-r2)
    depth=p(3)-r*z
    if(dep(i,j)<depth)cycle
    scuff=fb3(x*19.,y*21.)
    v=sat(-.68*x-.65*y+.21*z)
    shine=exp(-sq((x+.414)/.124)-sq((y+.47)/.194))
    hot=exp(-sq((x+.381)/.272)-sq((y+.42)/.336))
    c=iron*(.609+.49*scuff)+brass*(.051+v*v)*(.686+.61*scuff)
    c=c+gold*(shine*.71+.376*hot)
    c=c+[.134,.159,.173]*sat(.25+.8*y)*(.57+.431*scuff)*ramp(.28,.81,r2)
    if(r2<.420.and.wash>.1)then
     rim=ramp(.132,.348,r2)
     c=mix(c,[.312,.17,.041]+brass*v*(.653+.636*scuff),.46+.44*rim)
     if(abs(y-.44*x)<.083.and.r2<.241)c=c*.23
     c=c+gold*.57*exp(-sq((y-.44*x-.084)/.048))*ramp(.36,.177,r2)
     c=c+gold*shine
    endif
    c=c*(.653+.347*ramp(.979,.884,r2))
    pic(:,i,j)=c;dep(i,j)=depth
   enddo
  enddo
 endsubroutine

 ! Light lifted from the sunset and the lamp catches tiny defects on the enclosing flat panes.
 subroutine salt_glass
  integer::i,j,l
  real::a,q,u,y,d,turn,dot0,n1,n2,fall,rim,reflection,clip
  real::c(3)
  if(t<16.)return
  do l=-4,3
    a=l*pi*.25-yaw
    do i=1,w
     u=((i-.5)*px-ox)/f
     dot0=cos(a)-u*sin(a)
     if(dot0<.014)cycle
     d=(dist*cos(a)-.763)/dot0
     if(d<.035)cycle
     turn=cos(a)*u*d-sin(a)*(dist-d)
     if(abs(turn)>.318)cycle
     clip=ramp(.3,.316,abs(turn))
     rim=ramp(.684,.113,dot0)
     reflection=exp(-sq((u-2.11*sin(a)-.19)/.183))
     q=f/d
     do j=max(1,int((hor+(eye-.644)*q)*h)),min(h,ceiling((hor+(eye+.665)*q)*h))
      if(dep(i,j)<d.or.rgb(4,i,j)/=-1_int8)cycle
      y=eye+(hor-(j-.5)*px)/q
      n1=fb3(54.27*turn,17.9*y+5.*l)
      n2=noise(159.7*turn,168.6*y+73.*l)
      fall=.036+.097*rim+.041*clip+.127*ramp(.731,.903,n2*.63+n1*.37)
      fall=fall*(.468+.84*n1+.52*reflection)
      c=mix([.224,.296,.371],[.716,.497,.282],ramp(-.311,.23,y))
      pic(:,i,j)=mix(pic(:,i,j),c,fall)+gold*(.015+.051*rim)*reflection*n1
     enddo
    enddo
  enddo
 endsubroutine
 subroutine fittings
  integer::i,k
  real::a,y,q,rr
  real::p(3),c(3),d(3)
  if(t<14.)return
  ! Slotted screws clamp the outer ring to the brass restraints.
  do i=1,12
    a=tau*(i+.5)/12.
    p=[.509*cos(a),.509*sin(a),zglass+.005]
    call stud(p,.0185,1.)
  enddo
  call lathe(.586,.614,.587,.589,6)
  call lathe(-.619,-.586,.589,.587,6)
  do i=1,8
   a=tau*(i+.5)/8.
   call strut(a,.824,.0297,-.697,.699)
   do k=-1,1
    y=k*.562
    call stud(polar(a,y,.839),.0385,1.)
   enddo
  enddo
  call lathe(.614,.673,.844,.854,6)
  call lathe(-.679,-.641,.852,.848,6)
  call hoop(-.809,.862,.018,tin)
  if(t<22.)return
  ! Forged gallery rails and individual angled supports.
  do i=1,24
   a=tau*(i+.5)/24.
   c=mix(iron,tin,.25+.22*sin(-a))
   call rod(polar(a,-1.019,1.244),polar(a,-.413,1.244),.0148,c,1.)
   call point(polar(a,-.403,1.244),.022,tin,.99)
   if(mod(i,2)==0)then
    call rod(polar(a,-1.625,.686),polar(a,-1.057,1.182),.046,iron,.98)
    call rod(polar(a,-1.512,.71),polar(a,-1.094,1.126),.018,tin,.9)
   endif
  enddo
  call hoop(-.412,1.244,.0218,iron)
  call hoop(-.398,1.244,.0071,tin)
  call hoop(-.683,1.244,.0092,iron)
  call hoop(-1.001,1.301,.023,iron)
  call hoop(.722,.992,.027,iron)
  call hoop(-1.364,.698,.039,iron)
  call hoop(-8.809,1.105,.051,iron)
  ! Conductor and finial.
  call rod([0.,1.456,0.],[0.,2.106,0.],.016,iron,1.)
  call stud([0.,1.595,0.],.101,0.)
  call rod([-.103,1.866,0.],[.17,1.866,0.],.011,iron,1.)
  ! Down conductor, wall brackets and landing steps cut into the stack.
  do i=0,23
   y=-1.376-.323*i
   rr=.729+.01766*i
   call rod(polar(-1.074,y,rr),polar(-1.074,y-.323,rr+.01766),.014,iron,.973)
   if(mod(i,3)/=0)cycle
   call rod(polar(-1.14,y,rr),polar(-1.012,y,rr),.011,tin,.89)
  enddo
  do i=0,5
   q=1.14+.119*i
   y=-8.84-.09*i
   p=polar(.3927,y,q)
   call rod(p+[-.273,0.,.112],p+[.273,0.,-.112],.061,[.201,.192,.176],.99)
   call rod(p+[-.273,.046,.112],p+[.273,.046,-.112],.018,[.553,.477,.36],.931)
   do k=-1,1,2
    d=p+k*[-.252,0.,.101]
    if(i==0.or.i==5)call rod(d,d+[0.,.289,0.],.013,iron,1.)
    if(i>0)call rod(d+[0.,.289,0.],d+[-.046,.379,-.11],.014,iron,.985)
   enddo
  enddo
 endsubroutine

 subroutine phare
  call lathe(-9.44,-8.814,1.255,1.17,4)
  call lathe(-9.108,-1.30,1.117,.695,1)
  call lathe(-1.35,-1.065,.716,1.115,5)
  call lathe(-1.111,-.993,1.301,1.301,4)
  call disk(-.998,1.298,[.181,.142,.117])
  call disk(-1.11,1.301,iron)
  call lathe(-.999,-.671,.825,.852,4)
  call disk(-.661,.857,[.254,.143,.059])
  call disk(.669,.861,[.182,.092,.032])
  call lathe(-.682,.667,.566,.566,3)
  call lathe(.648,.713,.851,.989,4)
  call disk(.679,.96,[.103,.061,.049])
  call lathe(.710,1.516,.991,.069,2)
  call lathe(1.451,1.555,.111,.074,6)
  call lens
  call salt_glass
  call fittings
 endsubroutine
end module
