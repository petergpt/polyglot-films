module autumn
  use brush
  implicit none
  private
  public :: leafdrift
  real,allocatable,save::bed(:,:,:),water(:,:,:),slope(:,:,:)
  real,parameter::touch=.583,tipx=.972,tipy=.489
contains
  ! Water-worn stones. Each cell is rounded inward at its boundaries,
  ! given its own iron or moss colour and lit from above the right bank.
  subroutine riverbed
    integer::i,j,k,l,ix,iy,key,stone
    real::x,y,u,v,q,f,g,d1,d2,tx,ty,dx,dy,rr,delta,light,moss,streak
    real::ochre(3),blue(3),c(3),col(3)
    if(allocated(bed))return
    allocate(bed(3,w,h),water(3,w,h),slope(2,w,h))
    do j=1,h
      y=(j-.5)*px
      do i=1,w
        x=(i-.5)*px
        q=fbm(x*4.31,y*5.28)
        f=fbm(x*23.47+q,y*25.16)
        g=fb3(79.86*x+f*.81,83.21*y+q)
        u=x*13.17+q*1.231+f*.174-.13*y
        v=y*16.76+f*.397+q*1.06
        ix=floor(u);iy=floor(v)
        d1=10.;d2=10.
        do l=iy-1,iy+1
          do k=ix-1,ix+1
            key=k*151+l*931
            tx=u-k-.071-.853*rnd(key)
            ty=v-l-.078-.816*rnd(key+1)
            rr=(tx*tx+ty*ty)*(.571+.947*rnd(key+2))
            if(rr<d1)then
              d2=d1;d1=rr
              stone=key;dx=tx;dy=ty
            else if(rr<d2)then
              d2=rr
            endif
          enddo
        enddo
        delta=sqrt(d2)-sqrt(d1)-.073*sqrt(d1)
        light=sat(.49+.41*dx-.57*dy+.63*(g-.49))
        light=light*ramp(-.021,.291,delta)*ramp(.611,.096,d1+.08*(g-.5))
        ochre=mix([.169,.094,.046],[.661,.447,.209],rnd(stone+3))
        blue=mix([.026,.076,.091],[.287,.424,.417],rnd(stone+4))
        col=mix(ochre,blue,ramp(.131,.771,rnd(stone+5)))
        moss=ramp(.513,.641,.611*q+.236*f+.211*g)
        col=mix(col,[.217,.341,.077]*(.619+.55*g),moss)
        streak=ramp(.13,.0,abs(sin(dx*7.67+dy*3.92+f*5.47+g*.62)))*rnd(stone+6)**4
        col=col+.157*streak
        c=mix([.009,.024,.026],col,ramp(.019,.13,delta)*ramp(.572,.187,d1))
        bed(:,i,j)=c*(.331+.881*light)*(.771+.347*noise(382.*x,419.*y))
      enddo
    enddo
  endsubroutine
  subroutine carp(x0,y0,length,angle,phase,mark,dark)
    real,intent(in)::x0,y0,length,angle,phase
    integer,intent(in)::mark
    logical,intent(in)::dark
    integer::i,j
    real::ca,sa,x,y,u,v,a,f,g,q,scale,fin,wing,bend,rib,eye,body,tail,shoulder
    real::d,height,shade,mask1,silver,tailtip
    real::c(3),ink(3),snow(3),red(3),gold(3)
    ca=cos(angle);sa=sin(angle)
    snow=[.967,.907,.712]
    ink=[.012,.023,.027]
    red=[1.27,.237,.047]
    gold=[1.22,.672,.093]
    do j=max(1,int((y0-.733*length)*h)),min(h,ceiling((y0+.733*length)*h))
      y=((j-.5)*px-y0)/length
      do i=max(1,int((x0-.761*length)*h)),min(w,ceiling((x0+.761*length)*h))
        x=((i-.5)*px-x0)/length
        u=.411-(ca*x+sa*y)
        if(u<-.011.or.u>1.067)cycle
        bend=.006*sin(phase+1.8*u)+.112*u*u*sin(phase-5.73*u)
        v=ca*y-sa*x-bend
        if(abs(v)>.283)cycle
        d=abs(v)
        body=.127*(1.-.731*u)*sqrt(max(0.,sin(pi*sat(u/.969)**.731)))
        body=body*(1.-.231*ramp(.623,.821,u))+.011*ramp(.776,.826,u)
        tailtip=.917+.128*ramp(.011,.094,d)-.071*ramp(.092,.132,d)
        tail=.018+.116*ramp(.776,1.04,u)
        eye=gauss((u-.117)/.0157,(d-.069)/.0163)
        shoulder=sin(phase*.577+sign(1.,v)*.314)
        wing=.249+.038*shoulder
        fin=gauss((u-.331-.416*d)/.094,(d-.142)/(.078+.019*shoulder))
        mask1=0.
        c=ink
        if(fin>.252.or.(u>.782.and.d<tail.and.u<tailtip))then
          if(fin>.252)then
            rib=.721+.226*cos(atan2(d-.078,u-.281)*33.3)
          else
            rib=.72+.211*cos(atan2(v,u-.734)*48.3)
          endif
          c=mix(snow,gold,.21)*rib
          mask1=.691+.171*abs(sin(phase*.3+u))
        endif
        if(u>.0.and.u<.856.and.d<body)then
          f=fb3(10.13*u+mark*17.,8.71*v+.241)
          g=fb3(26.84*u+f*.831,22.43*v+mark)
          q=fb3(69.17*u+.73*g,73.16*v+.71*f)
          height=sqrt(max(.0,1.-sq(d/body)))
          shade=.423+.571*height+.127*v/body
          scale=sqrt(sq(fract(u*48.+.5*mod(floor(v*57.),2))-.5)+sq(fract(v*57.)-.5))
          silver=ramp(.339,.489,scale)*ramp(.179,.263,u)
          a=.519*f+.31*g+.171*q
          if(mark==1)then
            c=mix(snow,red,ramp(.445,.557,a))
            c=mix(c,red,gauss((u-.096)/.064,v/.053))
            c=mix(c,ink,ramp(.293,.209,a))
          else
            c=mix([.997,.416,.071],gold,ramp(.38,.63,a))
            c=mix(c,ink,ramp(.369,.277,a))
          endif
          c=c*shade*(.887+.143*q-.114*silver)
          c=c+[.154,.141,.086]*silver*ramp(.437,.961,height)
          c=c+snow*gauss((u-.463)/.213,v/.009)*.214
          if(eye>.257)c=gold*.651
          if(eye>.581)c=ink
          if(eye>.867.and.v<0.)c=snow*.771
          if(u<.021.and.abs(v)<.044)c=c*(.83+.143*sign(1.,v))
          if(abs(u-.201-.021*cos(v*24.))<.003.and.abs(v)>.044)c=c*.536
          mask1=1.
        endif
        if(mask1<.01)cycle
        if(dark)then
          pic(:,i,j)=pic(:,i,j)*(1.-.53*mask1)
        else
          pic(:,i,j)=mix(pic(:,i,j),c,mask1)
        endif
      enddo
    enddo
  endsubroutine
  subroutine ring(x,y,age,strength)
    real,intent(in)::x,y,age,strength
    integer::i,j
    real::u,v,d,r,f,wave,amp,sigma
    if(age<0..or.age>.811)return
    r=.03+1.212*age
    sigma=.029+.101*age
    amp=strength*ramp(.0,.027,age)*ramp(.819,.04,age)
    do j=max(1,int((y-r-sigma*2.)*h)),min(h,ceiling((y+r+sigma*2.)*h))
      v=((j-.5)*px-y)*1.132
      do i=max(1,int((x-r-sigma*2.)*h)),min(w,ceiling((x+r+sigma*2.)*h))
        u=(i-.5)*px-x
        d=sqrt(u*u+v*v)
        if(abs(d-r)>2.*sigma)cycle
        f=d-r
        wave=amp*exp(-sq(f/sigma))*cos(f*(128.-68.*age))
        slope(:,i,j)=slope(:,i,j)+wave*[u,v]/max(.001,d)
      enddo
    enddo
  endsubroutine
  subroutine surface(t)
    real,intent(in)::t
    integer::i,j,k,ix,iy,id
    real::x,y,u,v,tx,ty,a,b,z,q,g,f,spark,flow,canopy,caustic,tree,sky,branch,streak,ray
    real::col(3),c(3),gold(3),reflection(3),waterc(3)
    slope=0.;water=pic
    call ring(tipx,tipy,t-touch,.489)
    call ring(tipx+.031,tipy+.013,t-touch-.106,.126)
    do k=1,9
      id=k*31
      x=ar*rnd(id);y=rnd(id+1)
      call ring(x,y,t-rnd(id+2),.117+.211*rnd(id+3))
    enddo
    do j=1,h
      y=(j-.5)*px
      do i=1,w
        x=(i-.5)*px
        a=fb3(9.47*x-2.11*t,12.43*y+.67*t)
        b=fb3(21.43*x-2.19*t,31.17*y+1.54*a)
        q=fb3(42.61*x+1.671*b-3.19*t,54.32*y+.731*a)
        z=fb3(93.16*x+q-.977*t,126.4*y+b*.961)
        tx=slope(1,i,j)+.356*(a-.5)+.113*(q-.5)
        ty=slope(2,i,j)+.343*(b-.5)+.143*(q-.5)
        ix=max(1,min(w,nint(i+tx*h*.029)))
        iy=max(1,min(h,nint(j+ty*h*.029)))
        c=water(:,ix,iy)
        u=x+.161*tx;v=y+.168*ty
        tree=fbm(3.171*u,3.241*v)
        canopy=fbm(11.31*u+tree*.78,12.13*v+.771*tree)
        g=fb3(49.41*u+canopy,42.8*v+tree)
        f=.311*tree+.389*canopy+.211*g+.089*z
        branch=ridge(4.2*u+.271*canopy,3.1*v+.317*tree)
        sky=ramp(.459,.631,f+.241*(branch-.311))
        gold=mix([.193,.106,.046],[.829,.524,.109],ramp(.361,.621,canopy+.316*(g-.5)))
        reflection=mix(gold,[.506,.803,.819]*(.67+.56*g),sky)
        ray=gauss((u-1.284)/.716,(v-.226)/.627)
        streak=gauss((u-.314)/.63,(v-.931)/.493)
        flow=abs(.463*(q-.5)+.451*(b-.5)+.426*(a-.5)+.124*(z-.5))
        caustic=ramp(.073,.011,flow)*(.627+.681*z)
        waterc=(.646+.197*caustic+.314*f)*c+[.007,.051,.059]
        col=mix(waterc,reflection,.059+.092*sky+.137*ray+.072*streak)
        spark=ramp(.569,.776,.39*g+.36*z+.27*q+.741*abs(tx+ty))*ray
        col=col+[1.241,.949,.447]*spark*.471
        col=col+[.714,.843,.729]*sat(.72*tx-.31*ty)*(.21+.53*sky)
        col=col*(1.-sat(-.39*tx+.34*ty))
        pic(:,i,j)=col
      enddo
    enddo
  endsubroutine
  subroutine maple(x0,y0,size0,angle,tilt,fold,hue,key,shadow)
    real,intent(in)::x0,y0,size0,angle,tilt,fold,hue
    integer,intent(in)::key
    logical,intent(in)::shadow
    integer::i,j,l
    real::x,y,u,v,p,q,r,d,theta,a,c,s,wing,margin,edge,off,vein,scar,freckle
    real::z,thick,twigs,shade,age1,grain1,r0
    real::col(3),gold(3),red(3),line(3),dark(3)
    real,parameter::lobe(0:3)=[0.,.714,1.371,2.141],length0(0:3)=[1.,.812,.643,.373]
    c=cos(angle);s=sin(angle)
    if(x0+1.16*size0<0..or.x0-1.16*size0>ar.or.y0+1.16*size0<0..or.y0-1.16*size0>1.)return
    red=mix([.521,.012,.009],[1.137,.276,.009],hue)
    gold=mix([1.211,.203,.009],[1.29,.876,.054],hue)
    dark=[.221,.041,.011]
    line=mix(red,gold,.79)
    r0=1.13*size0
    if(shadow)line=black
    call stroke(x0,y0,x0-size0*.581*c+size0*.117*s,y0-size0*.581*s-size0*.117*c,size0*.012,line,.89)
    do j=max(1,int(h*(y0-r0))),min(h,ceiling((y0+r0)*h))
      y=((j-.5)*px-y0)/size0
      do i=max(1,int(h*(x0-r0))),min(w,ceiling((x0+r0)*h))
        x=((i-.5)*px-x0)/size0
        u=x*c+y*s;v=(y*c-x*s)/tilt
        v=v+fold*(u*u-.11)
        r=sqrt(u*u+v*v)
        if(r>1.08)cycle
        theta=atan2(v,u)
        a=abs(theta)
        l=min(3,nint(a/.703))
        off=a-lobe(l)
        d=abs(off)
        length: block
          real::gain,whorl,tooth
          gain=length0(l)*(.954+.083*rnd(key*11+l))
          whorl=max(.0,1.-d/.389)
          margin=.291+(gain-.291)*whorl**.719
          tooth=.057*abs(2.*fract(a*15.4+key*.161+2.43*d)-1.)
          margin=margin+.051*sin(16.17*a+lobe_phase(key))+.11*exp(-sq((d-.199)/.049))+tooth-.081*exp(-sq((d-.113)/.071))
          margin=margin*ramp(2.473,1.821,a)
        endblock length
        if(r>margin+.004)cycle
        if(shadow)then
          pic(:,i,j)=pic(:,i,j)*.611
          cycle
        endif
        p=r*cos(off);q=r*sin(off)
        wing=p-abs(q)*1.56
        z=fb3(u*8.9+key,v*9.11)
        grain1=fb3(41.8*u+z,43.71*v)
        freckle=noise(u*63.1,v*62.3)
        scar=ramp(.76,.86,.617*grain1+.41*freckle)
        thick=.0037+.0079*max(0.,1.-r)
        vein=ramp(thick+.003,.0,abs(q))
        twigs=ramp(.049,.0,abs(fract(wing*8.7+.351*z)-.5))*.471*ramp(.0,.243,wing)
        shade=.829+.147*cos(theta*3.1)+.144*sin(21.41*q)+.123*(grain1-.5)
        age1=sat(.36+.491*z+.311*grain1-.48*r+.067*sin(off*16.61))
        col=mix(red,gold,age1)
        col=mix(col,dark,.59*scar)
        col=mix(col,line+[.247,.219,.094],max(vein,twigs))
        col=col*shade*(.89+.216*freckle)
        edge=ramp(.021,.0,margin-r)
        pic(:,i,j)=mix(pic(:,i,j),col+edge*[.371,.219,.044],ramp(.007,-.004,r-margin))
      enddo
    enddo
  endsubroutine
  pure real function lobe_phase(k)
    integer,intent(in)::k
    lobe_phase=rnd(7*k)*tau
  endfunction
  subroutine leafdrift(t)
    real,intent(in)::t
    real::x,y,z,p,q,a,b,r,tilt,fold,roll,angle,u,v,glow,ax,ay,bx,by,settle
    integer::k,idx
    bloom=.221;vignette=.397
    call riverbed
    pic=bed
    ax=.117+1.373*t;ay=.523-.257*t+.083*sin(5.31*t)
    bx=1.673-1.228*t;by=.451+.431*t+.071*sin(3.84*t)
    call carp(ax-.047,ay+.051,.621,-.216+.316*cos(5.31*t),34.77*t,1,.true.)
    call carp(bx-.041,by+.047,.429,pi-.359-.213*cos(3.84*t),29.87*t,2,.true.)
    call carp(ax,ay,.621,-.216+.316*cos(5.31*t),34.77*t,1,.false.)
    call carp(bx,by,.429,pi-.359-.213*cos(3.84*t),29.87*t,2,.false.)
    call surface(t)
    do k=1,34
      idx=k*37
      x=-.38+2.31*rnd(idx)
      y=-.062+1.123*rnd(idx+1)
      if(y>.173.and.y<.831.and.x>.127.and.x<1.467)cycle
      x=x+.176*t
      y=y+.041*sin(3.81*t+4.1*x)
      r=.033+.066*rnd(idx+2)
      angle=tau*rnd(idx+3)+.56*sin(3.31*t+x*2.71)
      call maple(x-.016,y+.014,r,angle,.91,.041,rnd(idx+5),k,.true.)
      call maple(x,y,r,angle,.91,.041,rnd(idx+5),k,.false.)
    enddo
    p=min(1.,t/touch);p=p*(1.+p*(1.-p));q=max(0.,t-touch)
    settle=ramp(.691,1.,p)
    x=tipx-.592*(1.-p)+.074*sin(tau*p)+.283*q
    y=tipy-.261*(1.-p)+.047*sin(3.*pi*p)+.141*q+.033*sin(9.7*q)
    roll=5.61*p+.671*sin(p*7.13)+.83*q
    tilt=.864+.083*settle-.536*sq(sin(p*7.44))*(1.-settle)
    fold=.387*sin(p*9.71)*(1.-settle)+.031
    r=.209-.054*p
    call maple(x-.207*(1.-p)-.019,y+.153*(1.-p)+.017,r*.971,roll,tilt,fold,.26,83,.true.)
    call maple(x,y,r,roll,tilt,fold,.079,83,.false.)
    if(q>.0)then
      do k=1,23
        idx=23*k
        a=r*.61*rnd(idx)
        b=(rnd(idx+1)-.5)*r*.28
        u=x+a*cos(roll)-b*sin(roll)
        v=y+a*sin(roll)+b*cos(roll)
        z=r*(.009+.053*rnd(idx+2)**5)*ramp(.0,.038,q)
        call dab(u,v,z,z,[.331,.031,.007],.911,3)
        call dab(u+.21*z,v-.38*z,z*.43,z*.37,[1.1,.894,.489],-.884,2)
      enddo
    endif
    do k=1,73
      idx=k*19
      x=.152+1.438*rnd(idx)+.06*t
      y=rnd(idx+1)
      a=.391+.511*sin(13.27*t+tau*rnd(idx+2))
      r=.00083+.0121*rnd(idx+3)**5
      glow=a*gauss((x-1.41)/.491,(y-.217)/.374)
      call dab(x,y,r,r,[1.213,1.113,.736],-max(0.,glow),2)
    enddo
  endsubroutine
end module
