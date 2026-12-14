module tropic
  use brush
  use clouds
  implicit none
  real,allocatable::mirror(:,:,:)
contains
  ! A pinnate leaf with a tapered rachis, branches curving away from the midrib.
  subroutine fern(x,y,angle,size1,id,t,glow)
    real,intent(in)::x,y,angle,size1,t,glow
    integer,intent(in)::id
    integer::i,ii,side,j,nleaf,nt
    real::a,b,xx,yy,ux,uy,u,v,aa,s,c,shade,wind,curve,rib,light(3),dark(3),col(3)
    real::bend,rad,x0,y0,x1,y1,droop,sc,life,wr
    dark=[.012,.042,.033];light=[.489,.693,.181]
    wind=.096*sin(7.*t+26.*x+4.1*y)+.036*sin(13.2*t+7.1*x)
    curve=1.36*(rnd(17*id)-.5)
    xx=x;yy=y
    nleaf=16+int(13.*rnd(id*31))
    nt=5
    life=.69+.64*rnd(id*71)
    do i=1,nleaf
      a=real(i)/nleaf
      ii=id*137+11*i
      aa=angle+a*curve+a*wind+.43*a*a*sign(1.,cos(angle))
      s=sin(aa);c=cos(aa)
      ux=xx+size1*c/nleaf;uy=yy+size1*s/nleaf
      call stroke(xx,yy,ux,uy,size1*(.0041-.0035*a),dark+[.341,.348,.09]*glow,.96)
      do side=-1,1,2
        aa=angle+(a-.01)*curve+a*wind+.46*a*a*sign(1.,cos(angle))+side*(.31+.24*rnd(ii+side))
        s=sin(aa);c=cos(aa)
        b=side*size1*(.061+.093*rnd(ii+side))*sin(.219+2.901*a)**.687*life
        shade=(.36+.71*rnd(ii+side*7))*glow*(1.+.249*side)
        col=mix(dark,light,shade)
        rib=size1*(.0084+.0072*rnd(ii-4*side))*sin(.08+3.04*a)**.58
        bend=.36+.76*rnd(ii+9*side)
        droop=.21+.36*rnd(ii+4*side)
        x0=ux;y0=uy
        do j=1,nt
          u=real(j)/nt
          v=u*b
          sc=side*(1.061-bend*u*.69)
          x1=ux+v*(c*sc-s)
          y1=uy+v*(s*sc+c)+abs(b)*droop*u*u
          wr=sin(.01+3.117*(j-.49)/nt)**.79
          rad=rib*wr
          call stroke(x0,y0,x1,y1,rad,col*(.67+.32*u+.13*rnd(ii*j*3+side)),.996)
          call stroke(x0,y0-rad*.31,x1,y1-rad*.34,rad*.212,col*(1.437+.15*rnd(ii*j+side)),.88)
          x0=x1;y0=y1
        enddo
      enddo
      xx=ux;yy=uy
    enddo
  endsubroutine
  subroutine grove(x,y,rad,k,t,bright)
    real,intent(in)::x,y,rad,t,bright
    integer,intent(in)::k
    real::a,b,r,p,q,rr,light,foliage(3),shade(3),s,az,dx,dy,tx,ty,wx,wy
    integer::i,idx,j,ii,x0,x1,y0,y1
    shade=[.013,.064,.057]+bright*[.061,.084,.017]
    x0=max(1,int((x-rad*1.3)*h));x1=min(w,ceiling((x+rad*1.3)*h))
    y0=max(1,int((y-rad*1.1)*h));y1=min(h,ceiling((y+rad*1.1)*h))
    if(x1<=x0.or.y1<=y0)return
    call dab(x,y,1.31*rad,rad*.973,shade,.918,0)
    do i=1,44
      idx=97*k+i*7
      a=tau*rnd(idx)
      b=rad*sqrt(rnd(idx+1))
      dx=b*cos(a);dy=b*.789*sin(a)
      p=x+dx+rad*.061*sin(t*6.77+4.71*x+2.3*y+a)
      q=y+dy
      r=rad*(.109+.191*rnd(idx+2))
      light=sat((y-q)/rad*.56+.294*(p-x)/rad+.27+.24*rnd(idx+3))*bright
      foliage=mix(shade,[.394,.561,.119],light)
      call dab(p,q,r*1.264,r*1.111,foliage,.926,0)
      do j=1,11
        ii=idx+21*j
        rr=r*(.079+.181*rnd(ii+2))
        s=.82+.53*rnd(ii+4)
        tx=p+r*(rnd(ii)-.45)*1.84;ty=q+r*(rnd(ii+1)-.58)*1.46
        az=tau*rnd(ii+9)
        wx=rr*cos(az);wy=rr*sin(az)*.85
        call stroke(tx,ty,tx+wx*1.19,ty+wy,rr*.42,foliage*s,.83)
        if(rr*h>1.3)call stroke(tx,ty-rr*.21,tx+wx,ty+wy-rr*.23,rr*.17,foliage*s*1.37,.79)
      enddo
    enddo
  endsubroutine
  subroutine veil(x,y,t,center,top,width,lean,base,c)
    real,intent(in)::x,y,t,center,top,width,lean,base
    real,intent(inout)::c(3)
    real::u,v,q,s,fall,dx,a,b,wind,alpha,bend,hue,fil,raw,light,jets,foam,col(3)
    if(y<top-.02.or.y>base.or.abs(x-center)>width*1.4+abs(lean)+.09)return
    v=sat((y-top)/(base-top))
    s=sqrt(v+.014)
    fall=s-1.372*t
    bend=lean*v+.014*v*v*sin(6.23*v+3.68*t+center*5.)
    wind=.015*v*noise(4.*fall,center*4.)
    dx=x-center-bend-wind+.027*v*(fb3(5.*fall,31.*center)-.5)
    u=dx/(width*(1.-.16*v+.69*v*v)*(.92+.16*noise(4.37*fall,center*31.)+.178*exp(-sq((fall+.14)/.22))))
    q=fb3(x*29.,11.1*fall)
    u=u+.163*(q-.55)*v+(.042+.226*v*v)*(fb3(46.*x,14.*fall)-.44)
    if(abs(u)>1.31)return
    raw=noise(14.61*u,11.13*center+.37*t)
    a=fb3(29.*u+q*.44,2.67*fall)
    b=fb3(67.*u+.6*q,7.5*fall)
    fil=fb3(143.*u+.68*q,19.91*fall)
    jets=.334*raw+.337*a+.23*b+.099*fil
    hue=fb3(23.14*u+.71*q,21.*fall+4.*center)
    foam=fb3(149.*x,129.*y-1.89*t)
    alpha=ramp(1.193,.682,abs(u)+.76*(.561-jets)+v*(q-.5)*.17)*ramp(.211,.574,jets)
    alpha=alpha*ramp(top-.016,top+.008,y)*ramp(base+.045,base-.031,y)
    light=.49*jets+.18*fil+.13*hue+.20*b
    light=light+.175*(v-.48)+.24*(q-.413)+.143*(foam-.493)+.071*ramp(.12,0.,v)
    col=mix([.149,.276,.277],[.929,1.073,1.076],ramp(.287,.771,light))
    col=col+[.072,.052,.026]*ramp(-.52,.51,u)
    c=mix(c,col,alpha)
  endsubroutine
  subroutine garden(t)
    real,intent(in)::t
    integer::i,j,k,l,idx,lim
    real::x,y,u,v,q,f,g,a,b,s,top,lip,r,d,terr,shade,light,basalt,vertical,moss,sun,shift
    real::c(3),base(3),green(3),posx
    lim=min(h,int(.798*h)+1)
    shift=.13*t-.068
    do i=1,w
      x=(i-.5)*px;u=x+shift
      top=.184-.142*fbm(u*4.36,7.)+.027*sin(8.13*u)-.073*ridge(9.*u,6.13)
      lip=.223-.082*fbm(u*3.71,3.72)+.019*fb3(u*51.,3.)
      if(u>.654.and.u<1.16)lip=mix(lip,.164+.013*fb3(u*14.,17.1),ramp(.284,.175,abs(u-.912)))
      do j=1,lim
        y=(j-.5)*px
        sun=gauss((x-1.249)/.418,(y+.026)/.331)
        if(y<top)then
          c=[.479,.737,.745]+sun*[.976,.647,.271]+.135*fb3(7.*u+1.14*t,19.*y)
        else if(y<lip)then
          q=fbm(19.*u,7.41*y)
          g=fb3(132.*u+q*3.71,107.*y)
          c=mix([.066,.201,.164],[.456,.546,.189],ramp(.21,.74,.41*q+.48*g))
          c=c+sun*[.692,.554,.208]
        else
          q=fbm(5.37*u,7.65*y)
          g=fb3(24.11*u+q*1.3,22.3*y-.475*q)
          f=fb3(132.*u+.833*g,94.*y+2.1*q)
          vertical=ridge(18.*u+.61*g+.17*f,4.72*y)
          terr=ridge(11.6*u+q*.91,25.46*y+q*.723)
          basalt=.63*vertical+.262*terr+.13*g
          shade=.718*q+.337*basalt+.12*(f-.52)
          base=mix([.031,.066,.071],[.254,.312,.276],ramp(.323,.652,shade))
          moss=ramp(.303,.536,.44*g+.49*q+.118*f+.236*terr)*ramp(.51,.29,vertical)
          green=mix([.027,.104,.071],[.326,.472,.159],ramp(.291,.749,g+.52*(f-.5)))
          c=mix(base,green,moss)
          c=c*(.76+.32*noise(262.*u,353.*y))
          c=c+[.129,.18,.089]*sun*(.768+.68*f)
          c=c*(.584+.488*ramp(.43,.95,u))
          c=mix(c,[.073,.248,.241],ramp(.536,.86,y)*.69)
        endif
        call veil(u,y,t,.827,.172,.102,.015,.801,c)
        call veil(u,y,t,1.03,.173,.071,.117,.802,c)
        call veil(u,y,t,.594,.185,.039,.061,.786,c)
        call veil(u,y,t,1.193,.182,.021,.11,.786,c)
        pic(:,i,j)=c
      enddo
    enddo
    ! Forest canopy and the two vine-covered walls.
    do k=1,318
      idx=k*31
      x=-.13+2.12*rnd(idx)
      y=.078+.129*rnd(idx+1)
      r=.014+.056*rnd(idx+2)
      if(abs(x-.916)<.229.and.y>.127-r*.31)cycle
      if(abs(x-.981)<.181.and.y<.216)cycle
      a=.271+.493*rnd(idx+3)
      call grove(x-shift,y,r,k,t,a)
    enddo
    do k=1,517
      idx=k*17
      x=-.119+2.037*rnd(idx)
      y=.031+.752*rnd(idx+1)
      if(abs(x-.904)<.361+.248*rnd(idx+2))cycle
      r=.019+.074*rnd(idx+3)**2
      call grove(x-shift*1.47,y,r,k,t,.194+.503*rnd(idx+4))
    enddo
    do k=1,156
      idx=k*37
      a=rnd(idx)
      x=.528+.864*a
      y=.788-.013*rnd(idx+1)
      r=.038+.11*rnd(idx+2)
      s=fract(.95*t+rnd(idx+3))
      q=ramp(.0,.14,s)*ramp(1.,.31,s)
      call billow(x-shift-.126*s,y-.149*s,r*1.25,r,k,6.*rnd(idx+4)+1.11*s,[.399,.647,.619],[.453,.414,.325],.51*q,black,0.)
    enddo
    ! Oblique shafts move through the moist air at canopy speed.
    do j=1,lim
      y=(j-.5)*px
      do i=1,w
        x=(i-.5)*px
        u=x+.73*y-.11*t+.027*sin(t*4.)
        q=noise(u*19.3+.231*t,5.16)
        f=noise(u*47.3+.67*t,4.71)
        sun=gauss((u-1.24)/.299,(y-.22)/.772)
        light=sun*(.057+.253*q+.142*f)*(.68+.32*sin(t*3.71))
        g=gauss((x-1.192+.051*t)/.247,y/.133)
        r=sqrt(sq(x-.637+.158*t)+sq(y-1.03))
        c=pic(:,i,j)+[1.,.871,.519]*light+[.628,.586,.24]*g
        d=gauss((x-.941)/.483,(y-.701)/.178)
        c=c+[.087,.149,.139]*d
        c=c+.291*d*[exp(-sq((r-.547)/.012)),exp(-sq((r-.536)/.012)),exp(-sq((r-.526)/.012))]
        pic(:,i,j)=c
      enddo
    enddo
    if(.not.allocated(mirror))allocate(mirror(3,w,h))
    mirror=pic
    do j=lim+1,h
      y=(j-.5)*px;v=y-.798
      do i=1,w
        x=(i-.5)*px
        u=x+shift
        q=fb3(21.*u+1.91*t,72.*v-7.87*t)
        f=fb3(63.*u+.951*q,187.*v-22.84*t)
        g=fb3(13.*u+q*1.71,39.*v-3.03*t)
        a=.51*q+.27*f+.22*g
        b=gauss((u-.892)/.509,v/.087)
        posx=x+.072*(f-.49)+.22*v*(g-.5)
        l=max(1,min(lim,int(h*(.798-1.367*v+.177*(a-.511)))))
        k=max(1,min(w,int(posx*h)))
        c=mix([.019,.178,.177],[.121,.543,.424],ramp(.251,.669,g))
        c=mix(c,mirror(:,k,l),.43+.137*f)
        c=c+[.453,.536,.477]*b*ramp(.273,.63,a)
        c=c+[.481,.584,.546]*ramp(.59,.712,a)
        pic(:,i,j)=c
      enddo
    enddo
  endsubroutine
  ! Butterfly at the edge of the spray. Separate forewings, hindwings and a narrow iridescent band.
  subroutine morpho(x,y,a,r,beat,light)
    real,intent(in)::x,y,a,r,beat,light
    real::c,s,u,v,rim,p,q,dx,dy,alpha,shine
    real::ink(3),blue(3),turq(3)
    integer::j,l,sign1
    c=cos(a)*r;s=sin(a)*r
    ink=[.014,.031,.046]
    do sign1=-1,1,2
      alpha=sin(beat+.17*sign1)
      shine=(.428+.572*sat(.57+alpha*.58))*(.82+.18*sign1)
      blue=[.061,.349,.936]*light*shine
      turq=[.12,.957,1.13]*light*shine
      do l=1,2
        do j=0,34
          u=j/34.
          if(l==1)then
            v=-.162-.136*u
            rim=(.297+.188*u)*sqrt(max(0.,1.-sq(1.849*u-1.)))
            q=.663*u
          else
            v=.028+.512*u*u
            rim=(.222+.231*u)*sqrt(max(0.,1.-sq(2.*u-1.)))
            q=u
          endif
          p=sign1*q*(.129+.873*abs(alpha))+.266*q*cos(beat)
          dx=x+c*v-s*p;dy=y+c*p+s*v
          call stroke(dx-c*rim,dy-s*rim,dx+c*rim,dy+s*rim,.022*r,ink,.969)
          if(u<.841.and.mod(j,6)/=0)then
            call stroke(dx-c*.84*rim,dy-s*.84*rim,dx+c*.84*rim,dy+s*.84*rim,.021*r,mix(blue,turq,u**2),.974)
          endif
          if(j==31)then
            call dab(dx,dy,r*.058,r*.039,[.967,.865,.523]*shine,.99,2)
          endif
        enddo
      enddo
      call stroke(x+c*.27,y+s*.27,x+c*.58-sign1*.16*s,y+s*.58+sign1*.16*c,r*.014,ink,1.)
    enddo
    call stroke(x-c*.418,y-s*.418,x+c*.278,y+s*.278,r*.061,ink,1.)
    call stroke(x-c*.312,y-s*.312,x+c*.23,y+s*.23,r*.018,[.103,.287,.368],.93)
    call dab(x+c*.314,y+s*.314,r*.09,r*.08,ink,.98,2)
  endsubroutine
  subroutine cataract(t)
    real,intent(in)::t
    integer::j,k,idx
    real::x,y,a,u,v,xx,yy,shift,ang,r,glow
    call seed_clouds
    bloom=.183;vignette=.361
    call garden(t)
    shift=.416*t-.226
    ! The near branches clear the plunge pool as the camera crosses.
    do k=1,39
      idx=k*27
      x=-.123+2.13*rnd(idx)
      if(x>.51.and.x<1.46)cycle
      y=-.09
      a=.234+.59*rnd(idx+1)
      xx=x-shift*.816;yy=y
      do j=1,40
        v=j/40.
        u=x-shift*.816+v*(.053*sin(4.3*t+6.147*x)+.031*sin(18.317*v+6.14*x))
        r=y+a*v
        call stroke(xx,yy,u,r,.0021*(1.1-.77*v),[.026,.091,.055],.91)
        if(mod(j,3)==0)then
          call dab(u+.013*sin(j*1.),r,.017,.008,[.106,.272,.083],.86,2)
        endif
        xx=u;yy=r
      enddo
    enddo
    do k=1,66
      idx=47*k
      if(mod(k,2)==0)then
        x=-.192+.648*rnd(idx)
        ang=-.19-1.56*rnd(idx+3)
      else
        x=1.446+.643*rnd(idx)
        ang=pi+.18+1.43*rnd(idx+3)
      endif
      y=.937+.171*rnd(idx+1)
      r=.136+.388*rnd(idx+2)
      glow=.119+.396*rnd(idx+4)
      call fern(x-shift*.817,y,ang,r,k,t,glow)
    enddo
    ! A drift of spray and bright, loose filaments.
    do k=1,18011
      idx=k*17
      a=fract(rnd(idx)+1.372*t)
      u=rnd(idx+1)-.5
      if(mod(k,3)==0)then
        x=1.03+.14*u+.117*a*a
      else
        x=.827+.203*u+.015*a*a
      endif
      y=.17+.61*a*a
      x=x-.13*t+.068+.012*a**4*sin(6.23*a*a+3.68*t+4.612)+.119*(rnd(idx+2)-.5)*a
      r=.00046+.00186*rnd(idx+3)**4
      call dab(x,y,r,r*(1.47+6.26*a),[.892,.954,.983],.302*ramp(.0,.17,a)*ramp(1.,.82,a),3)
    enddo
    ! Sunlit midges.
    do k=1,206
      idx=27*k
      x=ar*rnd(idx)-.117*t+.021*sin(12.*t+6.*rnd(idx+3))
      y=rnd(idx+1)-.057*t+.017*sin(15.*t+6.*rnd(idx+4))
      r=.00057+.00281*rnd(idx+5)**6
      glow=.24+.57*sq(sin(7.*t+tau*rnd(idx+6)))
      call dab(x,y,r,r,[1.36,1.08,.571],-glow,3)
    enddo
    do k=1,3
      a=t-.084*(k-1)
      x=.189+1.47*a+.074*sin(11.14*a)
      y=.557+.119*sin(9.13*a)+.052*cos(16.42*a)+.034*(k-1)*cos(16.1*t+3.39*k)
      ang=.416*cos(9.13*a)-.352*sin(16.42*a)+.174*k*cos(16.1*t+3.39*k)
      r=.037-.006*k+.006*cos(7.33*a)
      call morpho(x,y,ang,r,117.17*t+6.*sin(4.*t+k),.87+.136*sin(9.*a))
    enddo
  endsubroutine
end module
