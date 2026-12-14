! The overhang is parameterised by angle around the barrel, independent of
! the rising face behind it. The same parametric crest emits the spindrift.
module scene
  use ink
  implicit none
  type section
    real cx,cy,rx,ry,angle,amp,fall,horizon
  end type
  real,parameter::sunx=1623.,suny=411.
  real,parameter::cold(3)=[9.,33.,45.],jade(3)=[34.,184.,139.],ivory(3)=[255.,232.,182.]
  type(section) :: front
contains
  pure function geom(q)result(s)
    real,intent(in)::q
    type(section) s
    real a,f,v
    a=smooth(-.38,2.57,q);f=smooth(3.77,5.82,q)
    s%amp=a;s%fall=f
    s%cx=313.+112.*q+128.*smooth(1.15,3.4,q)+266.*f
    s%cy=511.+18.*sin(1.62*q)+128.*f
    s%rx=524.+78.*a+34.*f
    s%ry=207.+242.*a-133.*f
    s%angle=min(2.37,-.082+.52*q+.032*q*q-1.32*f)
    s%horizon=552.+11.*sin(q*2.09)
  end function
  pure real function rough(u,v)
    real,intent(in)::u,v
    rough=noise(u,v)+.5*noise(2.03*u+18.9,2.03*v)+.25*noise(4.27*u,4.17*v+79.)-.875
  end function
  pure function heaven(x,y) result(c)
    real,intent(in)::x,y
    real c(3),p,q,r,h,b,f
    p=x-sunx;q=y-suny;r=sqrt(p*p+q*q)
    h=rough(x*.002-t*.012,y*.009)*.93+.33*rough(x*.011,y*.049+t*.082)
    c=mix([40.,85.,117.],[243.,193.,132.],smooth(-63.,554.,y+113.*h))
    c=c+[52.,39.,27.]*h+[19.,16.,14.]*smooth(.13,.21,h)
    c=c+[92.,71.,45.]*exp(-r/361.)+[106.,67.,28.]*exp(-r/120.)
    c=c+[253.,246.,214.]*smooth(62.,56.,r)
    c=c+[44.,32.,17.]*bell(q/26.)*bell(p/390.)
  end function
  pure function chop(x,y,h) result(c)
    real,intent(in)::x,y,h
    real c(3),u,v,q,d,p,a,b,w,r,light,g,z,fl,detail,glint
    d=max(0.,y-h)
    w=rough(.0038*x+.38*t,.013*y+t*.92)
    z=1700./(d+82.+33.*w*smooth(71.,357.,d))
    u=(x-941.)*z*.003
    v=z*9.8+t*1.07
    p=rough(.69*u+.21*t,v*.38)
    r=rough(u*2.2-p*1.8,v*1.4-t*.62)
    q=noise(u*11.+.44*t,v*7.5+r*2.)-.5
    a=sin(v*.81+u*.64+3.4*p+2.7*r)
    w=sin(v*2.13-u*.93+3.4*r+.73*t+3.2*p)
    b=.55*p+.41*r+.18*q+.093*w+.15*a
    g=bell((x-sunx+99.*b+117.*a)/(82.+d*.56))
    light=smooth(870.,1655.,x)
    c=mix([2.,20.,32.],[11.,77.,79.],smooth(-.46,.06,b))
    c=mix(c,mix([46.,106.,116.],[188.,171.,133.],light),smooth(.044,.55,b))
    c=c*[.74,1.,1.]+(smooth(-.036,.28,b)**3)*[39.,46.,39.]
    glint=smooth(.03,.38,b+.144*w+.21*q)
    c=c+ivory*(.14+.52*glint)*g+ivory*g*g*glint**4*1.36
    c=c+ivory*light*smooth(.39,.56,b+.2*q)*.49
    c=c*(.72+.28*light)
    c=c+[86.,129.,132.]*smooth(.33,.48,b+.11*q)*smooth(101.,376.,d)*(.52+.36*r)
    c=c+[167.,194.,168.]*smooth(.12,.22,a*.12+w*.086+q*.13)*smooth(190.,414.,d)*sat(r+.26)
    c=mix(c,[153.,161.,153.],.59*exp(-d/21.))
  end function
  pure function wall(x,y,z,under)result(c)
    real,intent(in)::x,y,under(3)
    type(section),intent(in)::z
    real c(3),s(3),lip(3),glass(3)
    real a,b,u,v,dx0,dy0,theta,rd,r,dh,tip,rtop,f,sw,level,ys,base,depth,g,bb,cut,edge,trough
    real h,k,l,st,w,foam,high,beam,lum,face,roughen,flash,fade,thin,underlit,slope,feather
    real ao,froth,trail,after,twist,arc,inner,outer,thick,d1,d2,crest,xt,yt,layer,turn
    c=under
    u=(x-z%cx)/z%rx
    v=(y-z%cy)/z%ry
    u=u-.42*min(.87,max(0.,v))**2
    if(y<z%cy-z%ry-70.)return
    ! Far swell is visible through the mouth of the barrel.
    h=rough(x*.0073-.36*t,y*.004+t*.11)
    w=rough(x*.028+.46*t,y*.013-t*.74)
    k=noise(x*.23,y*.24+t)-.5
    level=z%horizon-(132.+67.*z%amp)*smooth(1973.,1250.,x)*(.31+.69*z%amp)+22.*h+6.*w+3.*k+39.*sin(x*.0028+t*.45)
    trough=814.+35.*sin(1.48*t+x*.002)+31.*h+19.*w
    fade=smooth(trough+26.,trough-39.,y)
    if(y>=level)then
      depth=(y-level)/257.
      beam=bell((x-1476.)/387.)
      st=rough(.012*x+.0048*y-t*.48,y*.042+.002*x+t*.59)
      s=mix([3.,40.,53.],[23.,140.,120.],sat(.67+st*.23+.26*h-.73*depth))
      s=s+[97.,102.,47.]*(.66+st*.39)*beam*exp(-depth*1.28)
      s=s+[68.,101.,79.]*(.26*rough(.023*x+.014*y+1.53*h-t*.41,y*.011+t*.89)+.23*st+.17*w)
      s=s+[116.,151.,104.]*smooth(.34,.79,h+.31*w+.26*st)*smooth(.71,.06,depth)
      s=s+ivory*bell((y-level)/7.)*(.86+.35*k)
      c=mix(c,s,fade*smooth(1955.,1550.,x))
    endif
    if(u>1.31)return
    ! Water coordinates which run with the front. The angular clock continues
    ! past the shock. Individual laminae therefore move even when it peaks.
    r=sqrt(u*u+v*v+.000001)
    theta=atan2(u,-v)
    if(theta< -1.7)theta=theta+tau
    a=theta-.77*t+.064*h+.029*w
    b=r+.041*sin(theta*5.-t*2.4)+.068*h+.019*w
    turn=.59+.07*sin(theta*2.-t*.24)
    rtOp=z%cy-z%ry*(1.-.085*max(-2.6,min(.0,u))**2)
    if(u>0.)rtop=z%cy-z%ry*sqrt(max(0.,1.-min(1.,u*u)))
    dh=rtop+17.*h+8.*w+4.*k
    topmass: block
      real height,alpha,overlap,low,key,lighting,dir,cau,detail
      ! The left face turns into a deep dark trough behind the thin falling sheet.
      height=dh+max(0.,level-dh)*smooth(-.35,.75,u)
      if(u>0.)height=min(height,level)
      if(u>.68)height=level
      if(y<height-25.)exit topmass
      key=max(smooth(.91,.07,u),.79*smooth(4.19,5.22,t)*smooth(1215.,1810.,x))
      if(y<level)key=1.
      depth=max(0.,(y-height)/(435.+116.*z%amp))
      dir=(x/z%rx+.19*sin(y*.0043+1.45*t)+.096*h)
      st=rough(dir*16.-t*.34,y*.0085+t*1.12)
      detail=rough(dir*56.-t*.71,y*.022+t*2.1)
      flash=bell((dir+.096*t-.63)/.44)*.33+.30
      layer=rough((r+.043*h)*14.+.34*t,dir*3.61+y*.0034+t*1.6)
      g=sat(.96-depth*1.02+.24*st+.093*detail+.18*layer+.16*h)
      s=mix([3.,20.,33.],[3.,85.,83.],smooth(.015,.72,g))
      s=mix(s,[54.,182.,140.],smooth(.55,1.04,g))
      s=s+[86.,92.,47.]*flash*bell((g-.88)/.215)
      low=bell((u-.13)/.61)*bell((v-.13)/.69)
      s=s*(1.-.84*low)
      cau=bell((st-.19+.17*detail)/.028)*smooth(.57,.14,depth)
      s=s+[49.,87.,67.]*(.53*cau+.18*detail)
      s=s+[66.,104.,91.]*smooth(.39,.79,st+.24*detail+.34*layer)*(.95-.64*depth)
      s=s+[179.,215.,191.]*smooth(.062,.003,depth+.061*detail+.011*k)*.76
      s=s+[35.,72.,68.]*smooth(.25,.71,layer+.31*detail)*.42
      alpha=fade*key*smooth(height-3.,height+2.,y)
      c=mix(c,s,alpha)
    end block topmass
    ! A hanging curl with a thick crest and a thin, accelerating lip.
    if(theta>3.1.or.theta< -1.38)return
    thick=.390+.087*bell((theta-.52)/.57)-.197*smooth(.92,2.2,theta)
    inner=1.-thick+.088*h+.042*w+.083*sin(theta*3.1-3.*t)*smooth(.1,1.36,theta)
    outer=1.+.056*h+.026*w+.017*k+.067*sin(theta*2.1-2.*t)*smooth(.11,1.46,theta)
    tip=z%angle-.19*max(0.,1.-r)+.19*h+.085*w+.032*k
    if(r<inner-.14.or.r>outer+.11.or.theta>tip+.19)return
    layer=rough(b*32.+sin(a*6.)*.31,a*4.35)
    st=rough(b*121.+a*.86+.76*layer,a*12.2)
    trail=rough(a*16.+b*3.+h*1.8,b*5.3+2.*w)
    thin=rough(a*84.+b*3.+h+w,b*18.+w)
    d1=min(outer-r,r-inner);d2=tip-theta
    edge=min(d1,d2)
    arc=smooth(-1.36,-.42,theta)*smooth(.038,.27,z%amp)
    if(theta<0.)arc=arc*smooth(-.7,-.09,u)
    if(edge<-.041)return
    g=sat((r-inner)/max(.01,outer-inner))
    beam=.63+.49*smooth(-.37,1.34,theta)
    lum=sat((.22+.64*g+.16*h+.15*layer+.14*trail+.072*st)*beam)
    lip=mix([3.,36.,44.],[3.,119.,100.],smooth(.0,.49,lum))
    lip=mix(lip,[74.,205.,147.],smooth(.39,.82,lum))
    lip=mix(lip,[246.,233.,154.],smooth(.79,1.,lum))
    underlit=bell((r-inner-.064)/.093)
    lip=lip+[23.,86.,59.]*(.42+.24*layer+.22*st)*underlit
    lip=lip+[26.,52.,44.]*(trail+.55*thin+.41*st)
    lip=lip+ivory*(.19*bell((layer-.11+.16*st)/.04)+.086*bell((trail+.14*thin-.28)/.05))*g
    froth=smooth(.16,-.009,min(outer-r,d2)-.074*st-.047*k-.088*trail)
    froth=max(froth,smooth(.56,.82,st+.54*thin+.25*trail))
    feather=smooth(.022,-.009,r-inner+.015*thin)
    high=bell((outer-r-.058)/.037)
    lip=mix(lip,[239.,246.,225.]*(.84+.19*thin+.10*st+.12*k),froth*.92)
    lip=lip+ivory*(feather*.31+high*.14)
    c=mix(c,lip,arc*smooth(-.023,.016,edge+.028*st))
  end function
  pure function breaking(x,y,q)result(c)
    real,intent(in)::x,y,q
    real c(3),f(3),transmission,base_col(3)
    real a,b,z,r,u,v,w,k,h,g,ht,m,n,alpha,d,light,foam,phase,slope,filigree,roll,back,tt,base
    integer j
    c=0.
    transmission=1.
    ! The front trips in succession along the crest. Three transverse bores
    ! advance at different speeds. The detail circulates with each bore.
    if(q>=3.57)then
    do j=3,1,-1
      tt=q-3.56-.23*(j-1)-.00467*max(0.,x-1340.+37.*j+83.*rough(.007*x-j,.006*y-.91*q))-.00017*abs(x-1086.)
      if(tt<=0.)cycle
      m=smooth(0.,1.26,tt)
      z=1.-(j-1)*.213
      u=(x+283.*j-138.*q+38.*sin(.0041*y+q*2.14))/z
      base=831.+(j-1)*47.+tt*(116.+32.*j)+57.*rough(.008*x-1.17*q,tt*.73)
      if(y>base+45.)cycle
      h=rough(.0043*u,.56*tt+j*4.1)
      ht=(629.-161.*j+68.*h+29.*sin(.006*u+tt*.8))*m+112.*bell((tt-.47)/.38)
      a=780.+(j-1)*67.-ht
      if(y<a-189.)cycle
      v=(y-117.*q+113.*j+49.*sin(.0047*x+2.49*q))/z
      roll=2.41*q+.0057*v+.52*h
      w=rough(.006*u+.25*cos(roll*1.1),.007*v+.31*sin(roll*1.1)-.24*q)
      k=rough(.020*u+w*1.12,.021*v+w*1.28-q*.76)
      r=rough(.063*u+w*1.89+k,.064*v+w*1.18+k-q*1.64)
      b=noise(.265*u+.71*k,.257*v-tt*3.1)-.5
      d=y-a+128.*w+59.*k+28.*r+16.*b
      alpha=smooth(-31.,24.,d)*smooth(0.,.18,tt)*smooth(base+44.,base-52.,y+45.*k)
      if(alpha<.001)cycle
      n=sin(roll*3.3+.0029*u+2.1*w)
      light=sat(.67+.45*w+.27*k+.15*r+.14*b+.23*n-.111*(j-1)-.19*smooth(25.,475.,d))
      foam=sat(.84+.38*w+.26*k+.28*r+.27*b-.35*smooth(135.,435.,d)+.19*smooth(113.,0.,d))
      filigree=bell((k+.28*r+.13*b-.19)/.095)
      f=mix([11.,63.,74.],[59.,122.,128.],smooth(.1,.65,light))
      f=mix(f,mix([85.,127.,144.],[268.,258.,225.],light),smooth(.06,.80,foam))
      f=f+[37.,40.,31.]*(.53*filigree+.61*r+.66*b+.14*n)
      f=f+ivory*.23*smooth(69.,2.,d)
      f=f+[38.,24.,5.]*bell((x-sunx)/354.)*sat(foam)
      c=c+transmission*alpha*f
      transmission=transmission*(1.-alpha)
      if(transmission<.00001)return
    enddo
    endif
    if(y<front%horizon)then
      base_col=heaven(x,y)
    else
      base_col=chop(x,y,front%horizon)
    endif
    c=c+transmission*wall(x,y,front,base_col)
  end function
  pure function strip(s,f,q)result(p)
    type(section),intent(in)::s
    real,intent(in)::f,q
    real p(2),u,v,h,l,z,a
    if(f<.52)then
      p(1)=-35.+(35.+s%cx)*f/.52
      u=(p(1)-s%cx)/s%rx
      p(2)=s%cy-s%ry*(1.-.085*max(-2.6,min(.0,u))**2)
      l=s%horizon-(187.+52.*s%amp)*(.49+.51*s%amp)
      p(2)=p(2)+max(0.,l-p(2))*smooth(-.35,.75,u)
    else
      a=max(0.,s%angle)*(f-.52)/.48
      p=[s%cx+s%rx*(sin(a)+.42*max(0.,-cos(a))**2),s%cy-s%ry*cos(a)]
    endif
    h=rough(p(1)*.0073-.36*q,p(2)*.004+q*.11)
    p(2)=p(2)+17.*h
  end function
  subroutine spindrift
    integer i,k
    real u,v,r,rate,q,age,theta,light,ret,w,h,m,sz,alpha,drift,wind,side,boost
    real p(2),start(2),vel(2),c(3),d(2),old(2),tint(3)
    type(section) s
    real,parameter::mist(3)=[164.,201.,208.]
    ! Each airborne drop retains the position of its crest at emission.
    do i=1,12716
      u=rnd(i,1);v=rnd(i,2);r=rnd(i,3)
      rate=.18+.86*rnd(i,6)
      age=modulo(t+rnd(i,7),rate)
      q=t-age;s=geom(q)
      start=strip(s,u,q)
      theta=max(0.,s%angle*(u-.52)/.48)
      light=1.-smooth(3.79,4.79,q)
      if(u>.52)light=light*smooth(.008,.45,s%angle)
      if(light<=.01)cycle
      w=smooth(.18,1.6,theta)
      vel=[-165.-415.*v+602.*w,-87.-425.*r*r+382.*w]
      p=start+vel*age+[0.,465.*age*age]+[13.*(r-.5),21.*(v-.5)]
      p(2)=p(2)-.006*sin(t*3.12)*(p(1)-960.)-7.*sin(t*4.15)
      alpha=.58*light*(1.-age/rate)**1.4
      alpha=alpha*(.31+.69*smooth(-.21,2.,q))
      c=mix(mist,ivory,.22+.65*w)
      if(i<1230)then
        sz=22.+(23.+47.*v)*(.5+age)
        call dab(p,sz*1.47,sz,c,.081*alpha,soft=1.,angle=-.58)
      else
        d=(vel+[0.,930.*age])*.0036
        call stroke(p,p+d,.47+1.46*rnd(i,97)**3,c,alpha*(.23+.61*v),.true.)
      endif
    enddo
    ! Rim sheets peel back into the wind. Larger sheets fall from the leading lip.
    do i=1,1780
      r=rnd(i,69);v=rnd(i,711)
      age=modulo(t+rnd(i,291),.48)
      q=t-age;s=geom(q)
      if(s%angle<.11.or.q>4.36)cycle
      theta=s%angle-(1.-r)*.181
      u=.64+.36*v+.07*smooth(.86,1.6,s%angle)
      start=[s%cx+s%rx*(sin(theta)*u+.42*max(0.,-cos(theta)*u)**2),s%cy-s%ry*cos(theta)*u]
      vel=[162.+226.*cos(theta)+123.*(v-.5),128.+273.*sin(theta)+168.*r]
      p=start+vel*age+[0.,554.*age*age]
      alpha=smooth(.48,.00,age)*smooth(.11,.54,s%angle)*smooth(4.36,4.0,q)
      if(p(2)>864.)cycle
      w=.56+1.68*rnd(i,219)**4
      call stroke(p,p+vel*.009,w,[201.,228.,209.],alpha*.45,.true.)
      if(i<275)call dab(p,25.+18.*r,19.,mist,.051*alpha,.true.,1.)
    enddo
  end subroutine
  subroutine storm
    integer i,k
    real u,v,r,w,q,age,m,l,entry,x,y,alpha,theta,sz
    real p(2),start(2),vel(2),c(3)
    if(t<3.6)return
    do i=1,17521
      u=rnd(i,86);r=rnd(i,67);v=rnd(i,89)
      x=1221.+1723.*(u-.64)
      entry=3.59+max(0.,x-1294.)*.00442+.21*abs(x-1099.)/1128.
      age=modulo(t+rnd(i,16),.62+.61*v)
      q=t-age-entry
      if(q<0.)cycle
      m=smooth(0.,1.18,q)
      y=777.-m*(454.+97.*rough(x*.004-.72*q,q*.55)+49.*sin(x*.014-q))
      start=[x,y]
      vel=[706.*(v-.65)+233.*sin(.015*x),-292.-677.*r]
      p=start+vel*age+[0.,722.*age**2]
      alpha=smooth(.95,.09,age)*smooth(0.,.089,q)*smooth(3.17,.83,q)*smooth(1750.,1399.,p(1))
      c=mix([184.,213.,228.],ivory,smooth(501.,1728.,x))
      if(i<2410)then
        sz=(32.+41.*r+32.*v)*(.79+age)
        call dab(p,sz*1.25,sz,c,.088*alpha,soft=1.)
      else
        call stroke(p,p+(vel+[0.,1444.*age])*.0032,.33+1.46*r**3,c,alpha*.62,.true.)
      endif
    enddo
  end subroutine
  subroutine paint
    integer i,j
    real x,y,c(3),z,tilt
    front=geom(t)
    tilt=.006*sin(t*3.12)
    do j=0,ny-1
      do i=0,nx-1
        x=(i+.5)*dx
        y=(j+.5)*dy+tilt*(x-960.)+7.*sin(t*4.15)
        screen(:,i,j)=breaking(x,y,t)
      enddo
    enddo
    call spindrift
    call storm
    call diffuse(16.,.157,170.)
    do j=0,ny-1
      do i=0,nx-1
        c=screen(:,i,j)
        c=0.91*c+max(0.,c-142.)*.14
        c=merge(189.+89.*(1.-exp(-max(0.,c-189.)/82.)),c,c>189.)
        screen(:,i,j)=c+4.*(rnd(i,j)-.5)
      enddo
    enddo
  end subroutine
end module
