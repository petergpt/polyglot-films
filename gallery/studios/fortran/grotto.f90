module grotto
  use clouds
  implicit none
  private
  public :: bluehole
  real,parameter:: waterline=.594,moon(3)=[.281,.997,1.329],aqua(3)=[.037,.686,1.191],violet(3)=[.341,.107,.917]
  real,save::slide,shaft
contains
  ! Eroded caves cut through three separate curtains of porous limestone.
  subroutine passage(layer,t)
    integer,intent(in)::layer
    real,intent(in)::t
    integer::i,j,lim
    real::x,y,u,v,q,f,g,p,d,face,form,scale,water,crack,glow
    real::hole,other,algae,deep,stone,edge,apex,slit
    real::c(3),cold(3),lime(3),under(3)
    select case(layer)
    case(1)
      scale=.196
    case(2)
      scale=.479
    case(3)
      scale=1.
    endselect
    lim=min(h,ceiling(h*waterline))
    do j=1,lim
      y=(j-.5)*px;v=y+.013*t*scale
      do i=1,w
        x=(i-.5)*px
        u=x+slide*scale
        q=fbm(4.923*u+layer*12.36,4.18*v+layer*.713)
        f=fbm(13.68*u+q*.413,11.346*v+.325*q)
        g=fb3(56.1*u+1.417*f,43.3*v+.853*q)
        p=fb3(163.61*u+.93*g,129.61*v+.719*f)
        form=.129*(q-.5)+.098*(f-.5)+.037*(g-.5)+.016*(p-.5)
        select case(layer)
        case(1)
          hole=sqrt(sq((u-1.176)*.741)+sq((v-.319)*1.284))-.181
          other=sqrt(sq((u-.682)*.891)+sq((v-.518)*1.414))-.127
          d=min(hole,other)+form
          if(d<0.)then
            glow=gauss((u-1.177)/.204,(v-.183)/.203)
            c=mix([.021,.197,.267],[.164,.491,.413],ramp(.514,.149,v))
            c=c+[.916,.836,.354]*glow*(.761+.529*g)*shaft
            c=c+.137*[.777,.944,.691]*(q+f)
            apex=.401-.191*fbm(8.16*u,13.11)-.041*fb3(47.63*u,1.1)-.061*gauss((u-1.413)/.191,.0)
            if(v>apex)then
              c=mix([.063,.237,.224],[.649,.677,.317],ramp(.31,.734,f+.371*(g-.5)))
              c=c*(.27+.63*glow)+[.021,.206,.184]
              c=c+[.591,.594,.143]*ramp(.016,.0,v-apex)*glow*shaft
              c=c*(.751+.474*fb3(96.17*u,103.6*v))
            endif
            apex=.521-.143*fb3(8.63*u,3.711)-.063*fb3(43.71*u,1.043)-.091*gauss((u-1.006)/.162,.0)
            if(v>apex)then
              c=mix([.047,.137,.154],[.236,.486,.257],ramp(.316,.719,f+.413*(g-.439)))
              c=c*(.776+.413*p)*(.617+.683*fb3(73.11*u,86.41*v))
            endif
            pic(:,i,j)=c
            cycle
          endif
        case(2)
          hole=sqrt(sq((u-1.116)*.871)+sq((v-.439)*1.117))-.389
          other=sqrt(sq((u-.469)*.851)+sq((v-.471)*1.114))-.207
          d=min(hole,other)+form*1.56
          if(d<.0)cycle
        case(3)
          hole=sqrt(sq((u-.978)*.694)+sq((v-.426)*1.307))-.559
          other=sqrt(sq((u-.342)*.817)+sq((v-.586)*1.11))-.241
          d=min(hole,other)+form*1.794+.021
          if(d<.0)cycle
        endselect
        crack=ridge(u*27.3+q*1.27+.716*g,v*8.93+1.047*f)
        slit=ridge(14.9*u+f*.613,31.44*v+.52*g)
        stone=.247*q+.213*f+.231*g+.103*p+.291*crack+.094*slit
        face=ramp(.287,.623,stone)
        edge=exp(-d*(25.-3.*layer))
        water=exp(-sq((v-.59)/.137))
        glow=gauss((u-1.117)/.413,(v-.341)/.371)*shaft
        deep=.927-.228*layer
        algae=ramp(.346,.596,.361*f+.413*g+.277*p-.121*layer)
        under=[.007,.016,.047]*(.846+.511*deep)
        cold=[.121,.183,.309]*(.71+.356*deep)
        lime=mix([.073,.369,.337],[.164,.447,.219],algae)
        c=mix(under,cold,face*deep)
        c=c+lime*glow*(.851*face+.331*edge)*deep
        c=c+edge*moon*(.041+.063*deep+.316*glow)*face
        c=c+water*aqua*(.113+.41*face)*(.69+.31*sin(39.*u+11.7*t+f*3.27))
        c=c*(.513+.393*g+.33*p)
        c=c+deep*deep*[.013,.167,.208]*(.347+.749*glow)
        pic(:,i,j)=c
      enddo
    enddo
  endsubroutine
  ! Calcite pillars grow down from the roof. Calcite ribs narrow towards a wet tip.
  subroutine calcite(x0,y0,width,height,seed,near,t,up)
    real,intent(in)::x0,y0,width,height,near,t
    integer,intent(in)::seed,up
    integer::i,j,ja,jb,ia,ib
    real::x,y,u,v,q,f,g,d,profile,curve,side,lit,rim,left,rib,tip,sun,chill,drip
    real::c(3),cold(3),shadow(3),mint(3)
    ja=max(1,int(h*min(y0,y0+up*height)))
    jb=min(h,ceiling(h*min(waterline,max(y0,y0+up*height))))
    side=sign(1.,.956-x0)
    curve=(rnd(seed*31)-.516)*.19
    cold=mix([.027,.077,.117],[.009,.015,.051],near)
    shadow=mix([.084,.244,.211],[.033,.084,.207],near)
    mint=mix([.239,.684,.591],[.073,.257,.511],near)
    do j=ja,jb
      y=(j-.5)*px
      v=sat((y-y0)*up/height)
      q=fb3(12.4*v,seed*.73)
      profile=(1.-v)**1.437+.066*sqrt(1.-v)+.171*exp(-sq((v-.0)/.147))
      if(up==-1)profile=profile**.58
      profile=profile*width*(.723+.411*q)
      left=x0+width*(curve*v+.069*(q-.5))
      ia=max(1,int(h*(left-profile*1.21)))
      ib=min(w,ceiling(h*(left+profile*1.21)))
      do i=ia,ib
        x=(i-.5)*px
        u=(x-left)/max(.0004,profile)
        f=fb3(x*124.+seed*.371,y*39.67)
        g=fb3(x*411.+q*1.73,y*131.751)
        d=abs(u)+.237*(f-.5)+.061*(g-.5)
        if(d>1.)cycle
        rib=ridge(11.1*u+f*.681+.491*q,v*2.93+.531*g)
        lit=sat(.211+.581*u*side+.273*sqrt(max(.0,1.-d*d))+.718*(rib-.316)+.147*(f-.5))
        rim=ramp(.871,1.,d)*ramp(-.131,.5,u*side)
        sun=gauss((x-1.17)/.57,(y-.341)/.416)
        chill=ramp(.367,.612,y)
        c=cold*(.536+.771*f)+shadow*lit
        c=c+mint*(.183*lit+.407*rim)*(.313+.697*sun*shaft)
        c=c+aqua*.424*chill*(.17+.631*g+.222*lit)
        c=c*(.741+.316*g+.129*f)
        tip=ramp(.936,.997,v)*merge(.529,.066,up==1)
        c=c+moon*tip
        pic(:,i,j)=mix(pic(:,i,j),c,ramp(.0,.093,v))
      enddo
    enddo
    if(up==1.and.height>.213.and.y0+height>0..and.y0+height<waterline)then
      x=x0+width*curve
      y=y0+height
      drip=fract(rnd(seed*3)+1.79*t)
      call dab(x,y,.0026,.0034,moon,-.523)
      call dab(x,y+(waterline-y)*sq(drip),.00113,.0017+.0072*drip,moon,-.791*ramp(1.,.73,drip))
    endif
  endsubroutine
  subroutine spires(layer,t)
    integer,intent(in)::layer
    real,intent(in)::t
    integer::k,id
    real::x,y,l,r,scale
    scale=merge(1.,.47,layer==3)
    do k=1,238
      id=k*31+layer*721
      x=-.131+2.111*rnd(id)
      y=-.124-.161*rnd(id+1)
      l=.128+.312*rnd(id+2)**1.7
      r=.016+.081*rnd(id+3)**2
      if(layer==2)then
        y=y+.092
        if(abs(x-1.163)<.324)l=l*.481
        if(abs(x-.697)<.072)l=l+.19
      else
        if(abs(x-.937)<.611)l=l*.487
        if(abs(x-.278)<.087.or.abs(x-1.593)<.078)l=l+.142
      endif
      if(y+l>.006)call calcite(x-slide*scale,y,r,l,k+layer*237,scale,t,1)
    enddo
    do k=1,87
      id=k*69+layer*813
      x=-.082+2.041*rnd(id)
      if(layer==2)then
        if(x>.382.and.x<1.479.and.abs(x-.666)>.051)cycle
      else
        if(x>.167.and.x<1.661)cycle
      endif
      l=.119+.331*rnd(id+1)**3
      r=.042+.136*rnd(id+2)
      call calcite(x-slide*scale,.666,r,l,k+381+layer*131,scale,t,-1)
    enddo
  endsubroutine
  subroutine lit_dust(t)
    real,intent(in)::t
    integer::i,j,k,id
    real::x,y,u,s,d,g,f,q,beam,depth,r,hot,light
    real::col(3)
    call seed_clouds
    do k=1,114
      id=k*61
      q=fract(.71*t+rnd(id))
      x=.441+.931*rnd(id+1)-.174*q-slide*.371
      y=.603-.083*q
      r=.064+.103*rnd(id+2)
      s=.16*ramp(.0,.137,q)*ramp(1.,.31,q)
      call billow(x,y,1.37*r,.67*r,k,6.31*rnd(id+3)+q,[.039,.261,.343],[.196,.418,.427],s,black,0.)
    enddo
    do j=1,ceiling(waterline*h)
      y=(j-.5)*px
      do i=1,w
        x=(i-.5)*px
        u=x+y*.647+slide*.321
        depth=ramp(.123,.287,y)
        beam=gauss((u-1.31)/.183,(y-.351)/.49)
        f=noise(u*29.3+.681*t,3.711)
        g=noise(u*123.4+t*1.13,6.72)
        q=fb3(6.71*x-1.14*t,8.14*y)
        d=.113+.553*f+.243*g+.147*q
        light=beam*depth*shaft*d
        hot=gauss((x-1.166+.331*slide)/.266,(y-.198)/.143)
        col=pic(:,i,j)
        col=col+[.323,.647,.461]*light+[.293,.354,.139]*hot*shaft
        col=col+moon*.113*gauss((x-.688)/.373,(y-.501)/.171)
        pic(:,i,j)=col
      enddo
    enddo
    do k=1,972
      id=k*17
      x=.473+.96*rnd(id)+.076*sin(6.29*rnd(id+2)+4.16*t)-slide*.611
      y=.197+.474*rnd(id+1)-.067*t
      beam=gauss((x+.647*y+slide*.321-1.31)/.216,(y-.371)/.271)
      if(beam<.03)cycle
      r=.00058+.0027*rnd(id+4)**5
      s=beam*shaft*(.31+.636*sq(sin(9.1*t+6.31*rnd(id+5))))
      call dab(x,y,r,r,[.941,1.159,.713],-s,3)
    enddo
  endsubroutine
  subroutine worms(t)
    real,intent(in)::t
    integer::k,id
    real::x,y,u,v,glow,r,p,q,a,band
    real::c(3)
    do k=1,14233
      id=k*31
      u=-.231+2.241*rnd(id);v=.519*rnd(id+1)
      x=u-slide*.913
      y=v
      if(x<-.017.or.x>ar+.017)cycle
      band=.071+.357*ramp(.551,.836,abs(u-.976))+.16*exp(-sq((u-.312)/.091))
      q=fbm(4.164*u,7.13*v)
      p=fb3(29.18*u+q,24.13*v)
      if(v>band+.221*(q-.45).or.p+.63*q<.719)cycle
      r=.000417+.00169*rnd(id+2)**3
      glow=.293+.767*sq(sin(4.79*t+12.37*u+4.21*v+1.33*rnd(id+3)))
      c=mix(aqua,[.103,1.73,1.53],rnd(id+4))
      c=mix(c,violet,exp(-sq((u-.369)/.217))*.771)
      call dab(x,y,r,r,c,-1.89*glow,3)
      if(r>.0012)call dab(x,y,r*8.1,r*7.1,c,-.161*glow)
      if(rnd(id+9)>.971)then
        a=.019+.063*rnd(id+7)
        call stroke(x,y,x-.007*sin(4.3*t+12.4*x),y+a,.00032,c,-.51*glow)
      endif
    enddo
  endsubroutine
  subroutine luminous(t)
    real,intent(in)::t
    integer::i,j,k,ia,ib,lim,id
    real::x,y,u,v,z,a,b,r,crest,flow,foam,wash,front
    real::q,f,g,fine,tide,rip,glow,hue,wake,eddy,shine,age,delta
    real::base(3),reflection(3),water(3),light(3),flash(3)
    lim=ceiling(waterline*h)
    do j=lim+1,h
      y=(j-.5)*px;v=y-waterline
      z=.13/(v+.137)
      do i=1,w
        x=(i-.5)*px;u=(x-cx)*z+slide*.317
        q=fbm(15.33*u-.911*t,19.73*z+2.317*t)
        f=fb3(41.61*u+q*1.311,74.4*z+q*1.419+7.49*t)
        g=fb3(123.83*u+f*.873,123.47*z+q+11.31*t)
        fine=noise(331.37*u+q,216.31*z+g*2.51+13.17*t)
        a=.531*q+.323*f+.146*g
        b=.464*f+.336*g+.2*fine
        tide=.764-.491*t+.083*sin(6.31*u+4.1*t)+.047*cos(16.8*u+2.37*t)
        delta=z-tide+.143*(q-.511)+.041*(f-.5)
        crest=exp(-sq(delta/.043))
        wash=exp(-sq((delta-.068)/.141))
        rip=exp(-sq((delta+.169)/.024))*ramp(.016,.146,v)
        front=crest*.917+rip*.631
        flow=(a-.5)*(.073+.681*v)+.037*front
        ia=max(1,min(w,nint(h*(x+flow))))
        ib=max(1,min(lim,nint(h*(waterline-v*1.711+.253*(a-.492)+.083*(g-.5)))))
        reflection=pic(:,ia,ib)
        eddy=fb3(9.31*u+.551*a,13.27*z+.398*t)
        glow=ramp(.534,.733,.496*f+.376*g+.237*eddy+.121*fine)
        foam=ramp(.297,.663,.36*q+.347*f+.214*g+.109*fine)
        wake=front*(.183+1.31*foam)+wash*(.14+.49*glow)
        wake=wake+(.16+.361*wash)*glow*ramp(.031,.236,v)
        hue=gauss((x-.313)/.427,(y-.891)/.296)
        flash=mix([.016,.741,1.371],[.16,.33,1.21],hue)
        base=mix([.002,.019,.069],[.021,.16,.228],ramp(.361,.684,a))
        water=mix(base,reflection,.571-.336*v+.166*(f-.5))
        light=flash*wake*(.321+.731*b)+[.249,.863,.711]*front*glow*.581
        water=water+light
        shine=gauss((x-.931+.238*slide)/.241,(y-.613)/.341)*shaft
        water=water+moon*shine*ramp(.514,.742,a)*.479
        water=mix(water,pic(:,i,lim),ramp(.008+.026*f,.0,v)*(.46+.38*g))
        pic(:,i,j)=water
      enddo
    enddo
    do k=1,11573
      id=k*31
      age=fract(rnd(id)+2.374*t)
      x=ar*rnd(id+1)
      u=(x-cx)*(.914-.416*t)+slide*.317
      tide=.764-.491*t+.083*sin(6.31*u+4.1*t)+.047*cos(16.8*u+2.37*t)
      x=cx+(u-slide*.317)/max(.094,tide)
      y=waterline+.13/max(.094,tide)-.137
      y=y+.039*(rnd(id+2)-.5)-.043*age*(1.-age)*rnd(id+3)
      x=x+.029*(rnd(id+4)-.5)*age
      r=.00031+.0017*rnd(id+5)**3
      glow=ramp(.0,.163,age)*ramp(1.,.614,age)*ramp(.59,.673,y)
      call dab(x,y,r,r*(.673+1.86*rnd(id+6)),[.391,1.313,1.715],-1.18*glow,3)
    enddo
  endsubroutine
  subroutine hanging(t)
    real,intent(in)::t
    integer::k,id,j,side,seg,nh
    real::u,v,p,q,r,a,b,x0,y0,x1,y1,heat,root,wind,shade,dx,dy,f,g,d,form,curl,rot
    real::lx,ly,bx,by,z,p2
    real::c(3),green(3)
    do k=1,79
      id=k*19
      u=.884+.631*rnd(id)
      ! Place every root at its first intersection with the far opening.
      root=.701
      do j=13,205
        v=j*.002
        q=fbm(4.923*u+12.36,4.18*v+.713)
        f=fbm(13.68*u+q*.413,11.346*v+.325*q)
        g=fb3(56.1*u+1.417*f,43.3*v+.853*q)
        p=fb3(163.61*u+.93*g,129.61*v+.719*f)
        form=.129*(q-.5)+.098*(f-.5)+.037*(g-.5)+.016*(p-.5)
        d=sqrt(sq((u-1.176)*.741)+sq((v-.319)*1.284))-.181
        if(d+form<0.)then
          root=v
          exit
        endif
      enddo
      if(root>.329)cycle
      b=.011+.043*rnd(id+2)+.094*exp(-sq((u-1.393)/.087))+.074*exp(-sq((u-.946)/.085))
      b=b*(.413+.81*rnd(id+3))
      root=root-.004-.013*t*.196
      x0=u-.196*slide;y0=root
      shade=.21+.49*rnd(id+4)
      nh=5+int(63.*b)
      curl=(rnd(id+9)-.5)*.59
      do j=1,nh
        a=real(j)/nh
        wind=.009*sin(6.71*t+8.63*u)+.008*cos(8.61*a+u*13.2)
        x1=u-.196*slide+a*wind*(.46+.71*b)+b*a*curl
        y1=root+b*a
        heat=gauss((x1-1.211)/.351,(y1-.237)/.23)
        c=[.031,.073,.045]+[.093,.117,.014]*heat
        call stroke(x0,y0,x1,y1,.00107*(1.19-.711*a),c,.969)
        if(rnd(id+j)>.211)then
          side=merge(-1,1,mod(j,2)==0)
          r=.004+.0123*rnd(id+17*j)
          rot=.241+1.323*rnd(id+j*11)
          dx=side*r*cos(rot);dy=r*sin(rot)
          green=mix([.031,.087,.073],[.429,.56,.093],heat*shade*(.38+.51*rnd(id+j+4)))
          lx=x1;ly=y1
          do seg=1,5
            z=seg/5.
            p2=(seg-.5)/5.
            bx=x1+dx*z
            by=y1+dy*z+r*.17*sq(z)
            call stroke(lx,ly,bx,by,r*.273*sin(pi*p2),green*(.816+.39*z),.961)
            lx=bx;ly=by
          enddo
          call stroke(x1+dx*.21,y1+dy*.157,x1+dx*.86,y1+dy*.983,r*.047,green*1.56,.896)
        endif
        x0=x1;y0=y1
      enddo
    enddo
  endsubroutine
  subroutine bluehole(t)
    real,intent(in)::t
    slide=.243*t-.126
    shaft=.48+.571*sq(sin(2.53*t+.291))
    bloom=.336;grain=.007;vignette=.331
    call passage(1,t)
    call hanging(t)
    call passage(2,t)
    call spires(2,t)
    call lit_dust(t)
    call passage(3,t)
    call spires(3,t)
    call worms(t)
    call luminous(t)
  endsubroutine
end module
