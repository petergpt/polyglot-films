module bolide
  use clouds
  implicit none
  private
  public :: landfall
  real,parameter::sea_level=.682,impact=.751,beacon=.331,lamp=.294
  real,parameter::amber(3)=[1.29,.457,.106],arc(3)=[.241,.596,.932],hot(3)=[1.6,1.242,.746]
  real,save::burn,lightning,headx,heady
contains
  pure function flight(t)result(p)
    real,intent(in)::t
    real::p(2)
    p=[.173+1.696*t,.039+.657*t+.158*t*t]
  endfunction
  subroutine firmament(t)
    real,intent(in)::t
    integer::i,j,k,id
    real::x,y,u,v,r,a,b,q,g,f,dust,ribbon,bands,glow,high,hue,spark
    real::c(3),sky(3),gas(3),cl(3),star(3)
    do j=1,min(h,int((sea_level+.031)*h)+1)
      y=(j-.5)*px
      do i=1,w
        x=(i-.5)*px
        r=sqrt(sq(x-headx)+sq(y-heady))
        u=.786*x-.618*y+.489
        v=.618*x+.786*y
        q=fbm(10.761*u+1.63,4.72*v)
        g=fbm(27.33*u+q*2.13,23.19*v+q*.316)
        f=fb3(79.61*u+q+.791*g,84.1*v+.827*g)
        ribbon=(u-1.349+.142*q+.061*g)
        bands=exp(-sq(ribbon/.194))
        dust=exp(-sq((ribbon+.052)/.041))
        gas=mix([.093,.34,.424],[.873,.461,.329],g)*(.114+.657*ramp(.386,.673,.441*q+.316*g+.274*f))
        glow=exp(-sq((y-.628)/.101))
        sky=mix([.009,.018,.052],[.094,.292,.361],ramp(-.17,.711,y))
        sky=sky+[.711,.267,.143]*glow*(.416+.59*ramp(.19,1.57,x))
        sky=sky+gas*bands*(1.-.768*dust)*ramp(.648,.243,y)
        sky=sky+arc*burn*.494*exp(-sq(r/.292))
        sky=sky+lightning*[1.243,.512,.143]*(.264+1.173*exp(-sq(r/.519)))
        u=x*.874-.16*t
        v=y*3.36
        a=fbm(5.23*u,7.13*v+g*.39)
        b=fbm(17.381*u+1.174*a,18.15*v+q*.97)
        high=ramp(.493,.679,.582*a+.429*b)*ramp(.184,.681,y)
        cl=[.046,.06,.133]*(.548+.816*b)+[.633,.277,.119]*glow*b
        cl=cl+lightning*[.976,.269,.104]*a+arc*burn*exp(-sq(r/.291))*.376
        c=mix(sky,cl,.811*high)
        pic(:,i,j)=c
      enddo
    enddo
    do k=1,9201
      id=k*17
      x=ar*rnd(id)
      y=.646*rnd(id+1)
      u=.786*x-.618*y+.489
      bands=exp(-sq((u-1.268)/.241))
      if(rnd(id+4)>.19+.83*bands)cycle
      r=.00032+.00153*rnd(id+2)**6
      spark=(.186+1.491*rnd(id+3)**2)*ramp(.628,.287,y)*(.816+.184*sin(t*9.47+k))
      hue=rnd(id+5)
      star=mix([.671,.853,1.173],[1.293,.936,.588],hue)
      call dab(x,y,r,r,star,-spark,3)
      if(r>.001387.and.spark>.617)then
        call dab(x,y,.012,.012,star,-spark*.117)
        call dab(x,y,.001,.007,star,-spark*.26)
      endif
    enddo
  endsubroutine
  subroutine ablating(t)
    real,intent(in)::t
    real::x,y,r,p,age,a,b,start,drift,spin,intensity,heat,len,life
    real::pos(2),col(3),fire(3),base(3),sun(3)
    integer::k,id
    ! Advect the persistent train after the luminous front has passed.
    do k=1,752
      id=k*23
      start=.813*k/752.-.062
      age=t-start
      if(age<0.)exit
      pos=flight(start)
      drift=.093*sin(8.21*start+6.16*t)+.044*sin(23.18*start+7.32*t)
      spin=tau*rnd(id+1)+age*4.
      r=(.0061+.0147*rnd(id+2))*(.68+4.17*age)
      x=pos(1)+age*(.121+drift)+r*(rnd(id+3)-.5)
      y=pos(2)-age*(.112+.31*drift)+r*.7*(rnd(id+4)-.5)
      intensity=(.12+.384*rnd(id+5))*ramp(.917,.041,age)*ramp(0.,.034,age)
      base=mix([.089,.137,.199],[.14,.211,.264],rnd(id+6))
      sun=[.452,.411,.321]*(.617+.381*rnd(id+7))
      fire=mix(amber,arc,ramp(.229,.012,age))*(exp(-age*8.34)*3.6+.476*lightning)
      call billow(x,y,r*1.28,r,k,spin,base,sun,intensity,fire,0.)
    enddo
    do k=1,680
      id=k*19
      start=.81*k/680.-.059
      age=t-start
      if(age<0.)exit
      pos=flight(start)
      a=.091*age
      p=age*.051*(sin(37.163*start+2.631*t)+.371*sin(71.238*start+7.64*t))
      x=pos(1)+a+p
      y=pos(2)-a+.671*p
      r=.0037+.0067*age
      heat=(exp(-age*11.7)+.163*exp(-age*3.19))*(.78+.229*rnd(id))
      col=mix(amber,arc,ramp(.198,.062,age))
      call dab(x,y,r*3.2,r*3.1,col,-.244*heat)
      call dab(x,y,r,r,hot,-heat)
    enddo
    ! Fragments shear away in several bursts, then curve downward.
    do k=1,1093
      id=11*k
      start=.741*rnd(id)
      if(mod(k,3)==0)start=.327+.017*rnd(id)
      if(mod(k,4)==0)start=.513+.013*rnd(id)
      if(mod(k,5)==0)start=.683+.009*rnd(id)
      age=t-start
      life=.073+.277*rnd(id+1)
      if(age<0..or.age>life)cycle
      pos=flight(start)
      a=1.631-.71*rnd(id+2)
      b=.601+.201*start+.601*(rnd(id+3)-.5)
      x=pos(1)+age*(a-.811*age)
      y=pos(2)+age*(b+.467*age)
      intensity=ramp(life,.0,age)
      r=.00046+.00161*rnd(id+4)**3
      len=.002+.011*rnd(id+5)
      col=mix([1.857,.368,.017],hot,rnd(id+6)**3)
      call stroke(x-len*a,y-len*b,x,y,r,col,-1.412*intensity)
      if(r>.001)call dab(x,y,r*6.3,r*6.3,amber,-.541*intensity)
    enddo
    call dab(headx,heady,.391,.361,arc,-.311*burn)
    call dab(headx,heady,.17,.17,[.351,.943,1.313],-.861*burn)
    call dab(headx,heady,.059,.059,[1.243,1.93,2.18],-3.73*burn,1)
    call dab(headx,heady,.021,.019,[2.87,2.975,3.14],-4.21*burn,2)
    call dab(headx,heady,.437,.0023,arc,-.59*burn)
    call dab(headx,heady,.683,.038,amber,-.604*lightning)
    call dab(headx,heady,.62,.492,amber,-1.126*lightning)
    call dab(headx,heady,.287,.234,hot,-1.73*lightning)
  endsubroutine
  subroutine island(t)
    real,intent(in)::t
    real::x,y,u,v,d,f,g,q,a,peak,b,fault,wedge,angle,shade,roof,radius,flare
    real::c(3),rock(3),ice(3),ink(3),lit(3),rake,lim
    integer::i,j,k
    ink=[.018,.023,.046]
    lim=sea_level
    do i=1,w
      x=(i-.5)*px
      a=fbm(x*7.27,13.3)
      b=fbm(x*41.821,7.49)
      q=(a-.5)*.074+(b-.493)*.037
      peak=lim-.036-.046*a-.117*ramp(1.407,1.817,x)+.034*sin(13.637*x)-.076*b
      peak=peak+.097*exp(-sq((x-1.24)/.25))
      peak=peak+.097*ramp(.816,.735,x)+.111*ramp(1.593,1.877,x)+.024*fbm(21.*x,4.13)
      if(x>.71)then
        do j=max(1,ceiling(peak*h)),min(h,ceiling((lim+.011)*h))
          y=(j-.5)*px
          f=fb3(x*39.+3.21*y,y*32.84)
          g=fb3(133.*x+f*.72,y*59.17)
          lit=(amber*lightning+.19*arc*burn)*exp(-sq((x-headx)/.371))
          rock=mix([.046,.046,.08],[.121,.102,.168],ramp(.362,.613,.61*f+.46*g))
          c=rock+[.197,.077,.071]*ramp(peak,lim+.044,y)+.017*g
          c=c+lit*(.058+.083*f+.419*ramp(.011,0.,y-peak))
          pic(:,i,j)=c
        enddo
      endif
      peak=.546-.105*ramp(.35,.0,x)+.152*ramp(.454,.741,x)+.031*(x-.49)+q
      peak=mix(peak,.51+.03*q,ramp(.081,.037,abs(x-beacon)))
      peak=mix(peak,.488+.107*q,ramp(.087,.061,abs(x-.213)))
      if(x>.716+q.or.x<.0)cycle
      do j=max(1,ceiling(peak*h)),min(h,ceiling((lim+.023)*h))
        y=(j-.5)*px
        u=x-.09*y
        f=fbm(17.*u,9.*y)
        g=fbm(61.17*u+f*.83,34.41*y+.46*b)
        fault=ridge(26.41*u+g*.39,10.75*y+.68*f)
        shade=.422*f+.411*g+.458*fault
        ice=arc*burn*exp(-sq((x-headx)/.741))+amber*lightning*.569
        c=mix([.009,.017,.037],[.177,.203,.236],ramp(.381,.721,shade))
        c=c*(.478+.812*sq(f))*(.671+.517*noise(x*246.,y*167.))
        c=c+ice*(.019+.112*g+.276*ramp(.016,.0,y-peak))
        c=c+[.173,.089,.029]*gauss((x-.219)/.109,(y-.483)/.061)*f
        pic(:,i,j)=c
      enddo
    enddo
    ! Keeper's house tucked under the lantern.
    do i=max(1,int(h*.141)),min(w,int(h*.287))
      x=(i-.5)*px
      roof=.436+.398*abs(x-.213)
      do j=max(1,int(h*roof)),min(h,int(h*.491))
        y=(j-.5)*px
        c=[.109,.139,.178]*(.617+.443*noise(x*132.,y*139.))
        if(y<.465)c=mix(ink,[.213,.078,.041],.716*noise(x*169.,y*321.))
        if(fract((x-.148)*33.)<.337.and.y>.471.and.y<.485)then
          c=hot*(.817+.214*noise(x*91.,3.))
          if(abs(y-.476)<.001.or.abs(fract((x-.148)*33.)-.171)<.028)c=c*.317
        endif
        if(y>.486)c=c*.438
        pic(:,i,j)=c
      enddo
    enddo
    call dab(.213,.478,.147,.076,amber,-.138)
    do k=1,33
      x=.074+.011*k
      u=.483+.009*cos(21.17*x)+.053*ramp(.221,.409,x)
      if(x>.137.and.x<.379)cycle
      call stroke(x,u-.0091,x,u+.047,.0011,ink,.891)
      call stroke(x,u-.007,x+.011,u-.005,.00076,[.141,.139,.159],.912)
    enddo
    call stroke(.203,.457,.203,.424,.006,ink,.971)
    call stroke(.197,.426,.209,.426,.002,ink,1.)
    do j=max(1,int(h*.317)),min(h,int(h*.517))
      y=(j-.5)*px
      v=(y-.317)/.2
      radius=.024+.016*sq(v)
      if(mod(int(v*16.),3)==0)radius=radius+.0004
      do i=max(1,int((beacon-radius)*h)),min(w,int((beacon+radius)*h)+1)
        x=(i-.5)*px
        u=(x-beacon)/radius
        if(abs(u)>1)cycle
        shade=.34+.473*u+.226*sqrt(max(0.,1.-u*u))
        c=mix([.086,.133,.189],[.497,.549,.614],sat(shade))*(.914+.144*noise(x*167.,y*256.))
        if(mod(int(v*4.3),2)==0)c=c*[.978,.253,.139]
        c=c+(arc*.52*burn+amber*.583*lightning)*ramp(-.24,1.,u)
        if(abs(u-.19)<.128.and.mod(v*4.,1.)>.571.and.mod(v*4.,1.)<.773)c=hot
        if(v>.83.and.abs(u+.21)<.174)c=ink
        if(mod(v*4.,1.)>.74.and.mod(v*4.,1.)<.757.and.abs(u-.19)<.19)c=ink
        pic(:,i,j)=c
      enddo
    enddo
    call stroke(beacon-.034,.314,beacon+.034,.314,.0041,ink,1.)
    do k=-1,1,2
      call stroke(beacon+.023*k,.329,beacon+.032*k,.314,.00143,ink,1.)
    enddo
    call stroke(beacon-.031,.324,beacon+.031,.324,.0027,ink,1.)
    do k=-4,4
      x=beacon+.0079*k
      call stroke(x,.313,x,.302,.00091,ink,.99)
    enddo
    call stroke(beacon-.032,.302,beacon+.032,.302,.0012,ink,1.)
    do k=-2,2
      x=beacon+.0101*k
      call stroke(x,.313,x,.278,.00161,ink,.92)
    enddo
    do j=0,15
      v=j/15.
      u=.026*(1.-v)
      call stroke(beacon-u,.278-.021*v,beacon+u,.278-.021*v,.0018,[.129,.039,.027],1.)
    enddo
    call stroke(beacon,.265,beacon,.233,.00091,ink,1.)
    call dab(beacon,.234,.0022,.0022,[1.4,.103,.04],-1.1)
    ! A rotating beam crosses the camera once.
    angle=6.431*t-1.47
    rake=sin(angle)
    flare=ramp(.917,.998,cos(angle))
    do j=max(1,int(.176*h)),min(h,int(.432*h))
      y=(j-.5)*px
      do i=1,w
        x=(i-.5)*px
        d=(x-beacon)*sign(1.,rake)
        if(d<=0.)cycle
        wedge=.012+.074*d
        a=exp(-sq((y-lamp+.022*d)/wedge))
        f=fb3(22.1*x-2.41*t,46.3*y)
        a=a*(.131+.203*f)*exp(-d*2.)*ramp(abs(rake)*1.47,.0,d)
        pic(:,i,j)=pic(:,i,j)+hot*a
      enddo
    enddo
    call dab(beacon,lamp,.179,.134,amber,-.296-.357*flare)
    call dab(beacon,lamp,.048,.043,hot,-.498-.47*flare)
    call dab(beacon,lamp,.011,.0105,hot,-3.37,2)
    call dab(beacon,lamp,.238,.0027,hot,-.424*flare)
  endsubroutine
  subroutine swell(t)
    real,intent(in)::t
    real::x,y,v,dx,dy,f,q,s,a,b,foam,glare
    real::c(3),ref(3),water(3)
    integer::i,j,ia,ja
    do j=ceiling(sea_level*h)+1,h
      y=(j-.5)*px
      v=y-sea_level
      do i=1,w
        x=(i-.5)*px
        a=fbm(17.41*x+1.74*t,237.1*v-13.39*t)
        b=fb3(34.9*x+a,603.3*v-29.2*t)
        q=fb3(8.7*x-1.13*t,61.42*v+a*.911-5.73*t)
        s=fb3(117.83*x+b,385.31*v-q*1.86-9.71*t)
        f=.347*a+.231*b+.32*q+.164*s
        dx=x+(.04+.43*v)*(f-.516)
        dy=sea_level-.038-1.91*v-(.18+1.07*v)*(f-.521)
        ia=max(1,min(w,int(h*dx)))
        ja=max(1,min(int(h*sea_level),int(h*dy)))
        ref=pic(:,ia,ja)
        water=mix([.009,.021,.051],[.081,.141,.229],ramp(.343,.752,f))
        water=water+arc*burn*.244*gauss((x-headx)/.39,v/.441)
        water=water+amber*lightning*.227*gauss((x-headx)/.4,v/.217)
        c=mix(water,ref,.31+.51*ramp(.323,.717,s))
        glare=gauss((x-headx)/(.048+.653*v),v/.371)
        c=c+glare*(.541*arc*burn+.971*amber*lightning)*ramp(.386,.673,b)
        c=c+gauss((x-beacon)/(.021+.41*v),v/.331)*hot*.371*ramp(.519,.711,b)
        foam=ramp(.61,.81,f)*(1.-ramp(.41,1.,x))*.431
        c=c+foam*[.341,.476,.533]
        pic(:,i,j)=c
      enddo
    enddo
  endsubroutine
  subroutine shingle(t)
    real,intent(in)::t
    integer::i,j
    real::x,y,a,b,dist,f,q,g,swash,light,depth,wave
    real::c(3),stone(3),foam(3)
    do j=max(1,int(h*.721)),h
      y=(j-.5)*px
      do i=1,w
        x=(i-.5)*px
        a=fbm(5.71*x,12.47*y)
        b=fb3(15.29*x+a,17.31*y+.76*a)
        q=fb3(41.79*x+b,62.6*y+.63*a)
        g=fb3(141.9*x+q,117.62*y+.94*b)
        dist=.093*sqrt(sq((x-.091)/.336)+sq((y-1.06)/.291))-.081
        dist=min(dist,.137*sqrt(sq((x-1.694)/.321)+sq((y-1.056)/.317))-.089)
        dist=min(dist,.123*sqrt(sq((x-1.193)/.102)+sq((y-1.018)/.046))-.078)
        dist=dist+.093*(a-.5)+.057*(b-.5)+.028*(q-.5)+.013*(g-.5)
        dist=dist+.107*ramp(.823,.72,y)
        if(dist>.096)cycle
        c=pic(:,i,j)
        f=fb3(x*63.+1.81*t,y*123.72+5.31*t)
        wave=.021*sin(13.13*t+6.31*a)+.024*(f-.45)
        swash=ramp(.046,.0,dist+wave)*(.18+.85*f+.17*g)
        light=exp(-sq((x-headx)/.527))
        foam=[.227,.314,.391]*(.813+.26*f)+light*(lightning*amber+burn*arc)*.481
        c=mix(c,foam,swash*ramp(.33,.662,f*.63+q*.38+.134*g))
        depth=.921*q+.411*b+.231*g
        stone=mix([.008,.013,.026],[.096,.126,.148],ramp(.571,1.061,depth))
        stone=stone+light*(lightning*amber+burn*arc)*.197*ramp(.791,1.137,depth)
        stone=stone+[.187,.278,.346]*ramp(-.008,.0,dist)*f
        pic(:,i,j)=mix(c,stone,ramp(.001,-.001,dist))
      enddo
    enddo
  endsubroutine
  subroutine landfall(t)
    real,intent(in)::t
    real::pos(2)
    call seed_clouds
    pos=flight(min(t,impact))
    headx=pos(1);heady=pos(2)
    burn=ramp(impact+.031,impact,t)*(.431+.527*ramp(.0,impact,t)+.163*sin(16.271*t)**4)
    lightning=ramp(impact-.039,impact,t)*exp(-max(0.,t-impact)*13.23)
    bloom=.416;vignette=.237;grain=.009
    call firmament(t)
    call ablating(t)
    call island(t)
    call swell(t)
    call shingle(t)
  endsubroutine
end module
