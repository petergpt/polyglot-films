! Thin, scalloped scales and a small train of colliding water lenses.
module scene
  use optics
  implicit none
  integer,parameter::nbead=15
  real :: bead(3,nbead),ang,flex,ex,ey,acc(2),aspect,join
  real,allocatable::soft(:,:,:)
  type scale
    real :: cx,cy,ht,wd,tip,rot,offset,gain,teeth
  end type
  type(scale) :: cells(-18:46,-15:40)
contains
  subroutine setup
    integer i,j
    real c,x,y
    do j=-15,40
      do i=-18,46
        x=i+.5*modulo(j,2)+.18*(rnd(i,j)-.5)
        y=j+.20*(rnd(51-i,j)-.5)
        c=.14*(rnd(i,j-21)-.5)
        cells(i,j)=scale(x,y,1.33+.26*rnd(i,j+19),.515+.18*rnd(i+581,j),.12+.16*rnd(i+7,j-402),c, &
          rnd(i,j+300),.73+.36*rnd(i+5,j+85),4+floor(5*rnd(52+i,9-j)))
      enddo
    enddo
    flex=.24*sin(1.64*t+.8)+.135*sin(3.25*t+.6)
    ex=17*sin(1.38*t)+7*sin(2.63*t);ey=14*sin(1.61*t-.7)
    ang=.27
  end subroutine
  pure function prism(u) result(c)
    real,intent(in)::u
    real c(3)
    c=mix([22.,10.,60.],[31.,68.,182.],smooth(-.22,.16,u))
    c=mix(c,[12.,167.,224.],smooth(.12,.37,u))
    c=mix(c,[13.,190.,140.],smooth(.37,.57,u))
    c=mix(c,[32.,119.,68.],smooth(.57,.72,u))
    c=mix(c,[255.,179.,60.],smooth(.70,.93,u))
    c=mix(c,[202.,79.,22.],smooth(.98,1.24,u))
  end function
  pure function wing(x,y) result(c)
    real,intent(in)::x,y
    real c(3),u,v,a,b,f,g,s,p,h,k,w,r,edge,shade,frac,gain,wave,hue,delta,stripe,glint,depth,sh,tip,lum,trans
    real rr,mini,sharp,d,wide,light,facet,bump
    integer i,j,j0,i0,mm
    type(scale) z
    ! The wing bows and twists. Each scale has an independent tilted plane.
    wave=sin(.0034*x-.002*y+t*1.7)
    u=(.962*x-ang*y+69*sin(.0032*y+.0015*x)-960.)/83.
    v=(ang*x+.962*y+72*sin(.0034*x+.0006*y))/70.
    j0=floor(v+.1)
    c=[5.,13.,17.];shade=1.;frac=1.
    do j=j0-1,j0
      i0=floor(u-.5*modulo(j,2))
      do mm=0,1
        i=i0+mm
        z=cells(i,j)
        b=(v-z%cy)/z%ht
        if(b<-.05.or.b>1.09)cycle
        a=u-z%cx-z%rot*b-.048*sin(4.*b+z%offset)
        w=z%wd*(.99-.4*(b-.76)**2)
        a=a/w
        if(abs(a)>1.13)cycle
        h=.5+.5*cos((a*.5+.5)*tau*z%teeth+z%offset*4.)
        tip=1.-a*a*z%tip-.043*h**2-.045*a**6+.035*z%rot*a
        s=tip-b
        d=min((1-abs(a))*43.,s*90.)
        if(d< -8.)cycle
        if(d<0.)then
          shade=min(shade,.24+.76*smooth(0.,8.,-d))
          cycle
        endif
        wide=3.66+1.52*z%offset
        r=(a*(.92-.09*b)+.035*b*b)*wide*2.6+z%gain*21
        delta=sat(5.8/(dx*wide))
        stripe=.5+.5*cos(tau*r)
        mini=.5+.5*sin(2.7*b*100.+r*.9+1.2*sin(2.5*r))
        rr=.75+.25*mini
        glint=stripe**4*delta
        bump=.022*sin(19.*a+4.*b)+.05*cos(5.*a+3.*b)
        facet=.13*sin(.0026*x+.005*y-t*1.85)+.21*wave+flex
        hue=.40+.24*sin(.006*x+.003*y+.4)+.14*sin(.004*y-.002*x-.6)+facet+ &
            .13*(z%offset-.5)+.21*(b-.55)+.13*a+bump+.11*z%rot
        ! Longitudinal ridges on the chitin, interrupted by fine cross ribs.
        hue=hue+.19*bell((x-.42*y-1080.-97.*sin(.011*y)) /130.)
        light=.54+.45*cos(2.3*a-.35)+.07*sin(11*b+a)
        depth=(.39+.61*smooth(.1,.64,b))*(.50+.5*smooth(0.,8.,d))
        glint=glint*rr
        gain=(.66+.21*mini*delta+.43*(stripe-.5)*delta+.41*glint)*z%gain
        lum=(.49+.64*light)*depth*gain
        edge=bell((d-1.2)/.82)
        sharp=.28+.72*bell((b+.355*a-.83+facet)/.095)
        c=prism(hue)*lum
        c=c+([157.,215.,246.]*glint*sharp*.57+[237.,226.,173.]*edge*.46)*z%gain*depth
        trans=bell((a+.43-.31*b)/.12)
        c=c+[11.,14.,23.]*trans*rr
        c=c*shade+5.
        return
      enddo
    enddo
  end function
  pure function travel(q) result(p)
    real,intent(in)::q
    real p(2)
    p=[282.+196.*q+2.8*q*q+15.*sin(2.13*q),201.+102.*q+14.*sin(2.65*q-.72)-9.*sin(1.22*q)]
  end function
  subroutine water
    integer k
    real tc,r,rr,phi,small(2),recoil,elapsed,cum(2),vec(2),p(2),m,eta,osc
    real,parameter::hit(2)=[2.,3.5],rad(2)=[89.,101.]
    real,parameter::specks(3,nbead-3)=reshape([ &
      138.,698.,30., 162.,757.,13., 615.,923.,46., 699.,896.,12., 555.,940.,9., &
      1607.,189.,57., 1700.,147.,17., 1322.,230.,15., 1337.,207.,6., 1049.,913.,23., &
      374.,438.,7., 923.,103.,12.],[3,nbead-3])
    bead(:,4:)=specks
    p=travel(t);r=148.;cum=0.;join=0.;aspect=1.028+.013*sin(t*9.)
    acc=[.89442719,.4472136]
    do k=1,2
      tc=hit(k);rr=rad(k)
      vec=(r+rr)*acc
      small=travel(tc)+cum+vec
      elapsed=t-tc
      m=rr**3/(r**3+rr**3)
      eta=smooth(-.018,.43,elapsed)
      osc=sin(20.*elapsed)*exp(-max(0.,elapsed)*5.1)
      if(elapsed>=0.)then
        aspect=aspect+.19*osc-.096*bell((elapsed-.24)/.11)
        p=p+vec*m*(eta+.21*osc)
      endif
      cum=cum+vec*m
      if(elapsed>-.2.and.elapsed<.46)then
        join=.485*smooth(-.035,.14,elapsed)*(1.-smooth(.2,.45,elapsed))
      endif
      bead(1:2,k+1)=small+eta*(p-small)
      bead(3,k+1)=rr*(1.-eta**2)
      r=(r**3+rr**3*eta)**(1./3.)
    enddo
    bead(:,1)=[p,r]
  end subroutine
  pure function lens(x,y,base) result(c)
    real,intent(in)::x,y,base(3)
    real c(3),v(2),g(2),n(2),d,h,r,d2,opacity,atten,sh,dist,f,ell,local,gr,rr,dd,nn,curvature,xx,yy
    real rim,z,st,rad,sky,sun,ref,ghost,caustic,fresnel,alt,foc,dxl,dyl,gloss,flare
    real p(2),axis(2),point(2),q(2),buf(3)
    integer i,k
    c=base;dist=1.e8;sh=1.;g=0.;rad=1.
    do i=1,nbead
      r=bead(3,i)
      if(r<.8)cycle
      v=[x,y]-bead(1:2,i)
      if(maxval(abs(v))>r*1.78)cycle
      if(i==1)then
        alt=dot_product(v,acc)
        v=v+acc*alt*(1./aspect-1.)
      endif
      dd=sqrt(sum(v*v)+1.e-6)
      d=dd-r
      if(d>0.)then
        ell=sqrt((v(1)-.17*r)**2+(v(2)-.26*r)**2)
        sh=sh*(1.-.52*smooth(1.41,.85,ell/r))*(1.-.36*exp(-d/(.09*r)))
        c=c+[79.,80.,45.]*bell((ell-r)/(.166*r))*smooth(.12,.94,(v(1)+v(2))/r)
      endif
      if(d>.54*r)cycle
      local=merge(join*bead(3,1),0.,i<=3)
      f=merge(sat(.5+.5*(dist-d)/max(.0001,local)),merge(1.,0.,d<=dist),local>.001)
      g=g*(1.-f)+(v/r)*f
      rad=rad+(r-rad)*f
      dist=dist*(1.-f)+d*f-f*(1.-f)*local
    enddo
    c=c*sh
    if(dist>dx*.72)return
    ! Smooth union in the neck. A spherical incidence model bends the camera ray.
    r=rad
    nn=dot_product(g,g)
    z=sqrt(max(.00001,1-min(1.,nn)))
    v=g
    ref=.19+.05/(z+.2)+.19*z
    point=camera([x,y])-v*(r*ref)
    xx=point(1)*px-.5;yy=point(2)*py-.5
    buf=bilerp(screen,xx,yy)
    rr=smooth(-.19,0.,dist/r)
    callcolor: block
      real rgb(3)
      rgb=bilerp(screen,xx+1.65*px*v(1),yy+1.65*py*v(2));buf(1)=rgb(1)
      rgb=bilerp(screen,xx-1.65*px*v(1),yy-1.65*py*v(2));buf(3)=rgb(3)
    end block callcolor
    st=.54*v(1)+.842*v(2)
    n=v*(2*z)
    sky=smooth(.08,-.76,n(2)+.21*n(1))*(.42+.58*smooth(0.,.51,z))
    sun=bell((v(1)+.354-.038*sin(t*1.26))/.12)*bell((v(2)+.548+.32*(v(1)+.354))/.049)
    ghost=bell((v(1)+.20)/.042)*bell((v(2)+.61)/.03)
    flare=bell((v(1)+.413)/.266)*bell((v(2)+.5)/.24)
    fresnel=.075+.925*(1.-z)**3
    rim=bell((dist/r+.047)/.025)*(.38+.62*max(0.,-st))
    caustic=smooth(.09,.91,st)*bell((dist/r+.171+.02*v(1))/.074)
    gloss=bell((dist/r+.322)/.088)*smooth(0.,-.92,st)
    buf=buf*(1.14-.68*smooth(-.30,0.,dist/r))*(1.-.51*sky)
    buf=buf+[197.,227.,248.]*(.075+.24*sky+sky*fresnel*.67+.16*gloss+.34*flare)
    buf=buf+[255.,255.,255.]*(1.75*sun+ghost*1.65+rim*.76)+[213.,226.,159.]*caustic*.89
    buf=buf*(.4+.6*smooth(0.,.025,-dist/r))
    c=mix(c,buf,sat(.5-dist/dx))
  end function
  pure function camera(p) result(q)
    real,intent(in)::p(2)
    real q(2)
    q=p+[ex-.034*(p(2)-540.)*sin(t*1.9)+12.*sin(.0034*p(1)-.002*p(2)+t*1.7),&
           ey+.023*(p(1)-960.)*sin(t*1.9)+21.*sin(.003*p(1)+t*1.60)]
  end function
  pure function material(x,y) result(p)
    real,intent(in)::x,y
    real p(2)
    p=[x,y]
    p=p+p-camera(p)
    p=[x,y]+p-camera(p)
  end function
  subroutine paint
    integer i,j
    real x,y,q,cd,b,focus,xx,yy,shade,grain
    real,allocatable::result(:,:,:)
    real rgb(3),pos(2)
    allocate(soft(3,0:nx-1,0:ny-1),result(3,0:nx-1,0:ny-1))
    call setup
    call water
    do j=0,ny-1
      y=(j+.5)*dy
      do i=0,nx-1
        x=(i+.5)*dx
        pos=material(x,y)
        screen(:,i,j)=wing(pos(1),pos(2))
      enddo
    enddo
    soft=screen
    if(nx>900)then
      do j=1,ny-2
        do i=1,nx-2
          screen(:,i,j)=.61*soft(:,i,j)+.0975*(soft(:,i+1,j)+soft(:,i,j-1)+soft(:,i-1,j)+soft(:,i,j+1))
        enddo
      enddo
    endif
    call boxblur(soft,max(1,nint(px*4.8)),max(1,nint(py*4.8)))
    call boxblur(soft,max(1,nint(px*4.8)),max(1,nint(py*4.8)))
    do j=0,ny-1
      y=(j+.5)*dy;yy=y-ey
      do i=0,nx-1
        x=(i+.5)*dx;xx=x-ex
        focus=abs(y-.436*x-95.-52.*sin(.005*x+t*1.8))
        b=.97*smooth(68.,590.,focus)
        rgb=mix(screen(:,i,j),soft(:,i,j),b)
        pos=material(x,y)
        rgb=lens(pos(1),pos(2),rgb)
        shade=1.-.28*((x-960.)/1130.)**2-.24*((y-540.)/610.)**2
        grain=3.*(rnd(i,j)-.5)
        result(:,i,j)=shade*rgb+grain
      enddo
    enddo
    screen=result
    deallocate(soft,result)
  end subroutine
end module
