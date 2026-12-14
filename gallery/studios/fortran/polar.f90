module polar
  use brush
  implicit none
  real,allocatable:: lum(:,:,:), shore(:,:,:)
  integer,parameter :: lut=512
contains
  subroutine streamer(t,trail)
    real,intent(in)::t
    integer,intent(in)::trail
    integer::j,k,idx,ix,j0,j1,nn
    real::p,s,x,y,xx,alt,d,gain,sr,scale,fold,knot,wind,warp,am,skew,diff,offset
    real::em(3,0:lut),c(3),inner(3),rim(3),tip(3)
    select case(trail)
    case(1)
      inner=[.181,1.39,.521];rim=[.584,.459,.378];tip=[.591,.094,.564]
      scale=1.29;offset=0.
    case(2)
      inner=[.069,.795,.597];rim=[.214,.852,.418];tip=[.201,.094,.434]
      scale=.65;offset=1.74
    case default
      inner=[.372,.141,.647];rim=[.659,.239,.514];tip=[.38,.044,.362]
      scale=.29;offset=2.38
    endselect
    do k=0,lut
      p=real(k)/lut
      em(:,k)=ramp(.004,.065,p)*ramp(.985,.162,p)*(.37+.81*exp(-4.43*abs(p-.082)))*inner
      em(:,k)=em(:,k)+(.47*exp(-sq((p-.035)*38.)))*rim+.72*exp(-sq((p-.57)*3.44))*ramp(1.,.73,p)*tip
    enddo
    nn=5*w
    do k=0,nn
      s=real(k)/nn
      p=t+.114*trail
      wind=tau*(s-.22*p)+offset
      warp=.16*sin(7.31*s+2.81*p)+.11*sin(23.5*s-2.5*p)
      ulight: block
        real::a1,a2,depth
        a1=4.25*wind+2.63*p+1.36*sin(15.77*s+1.71*p+offset)
        a2=2.05*wind+1.58*p+1.57*sin(5.58*s+3.17*p)
        x=-.527+2.847*s+.115*sin(a1)+.096*sin(a2)+.034*sin(2.14*a1+.9*p)+.042*(fbm(23.*s-.97*t,13.*trail)-.5)
        depth=1.+.166*cos(a1)+.116*cos(a2)+.044*cos(2.14*a1+.9*p)+.196*(fbm(18.*s-1.84*t,11.*trail)-.5)
        select case(trail)
        case(1)
          y=.648-(.344+.115*cos(6.17*s+2.03*t-.86)+.068*sin(8.5*s+3.1*t))*depth+.041*warp
        case(2)
          y=.674-(.174+.081*sin(8.62*s-1.37*t))*depth+.053*warp
          x=x+.14*t
        case(3)
          y=.639-(.339+.139*sin(5.91*s-1.13*t+2.32))*depth-.066*warp
          x=x-.19*t
        endselect
      endblock ulight
      y=y+.096*(fbm(34.17*s-1.12*t,14.191*trail+.41*t)-.5)+.024*(fbm(116.9*s-1.82*t,31.48*trail)-.5)
      x=x+.034*(fb3(46.14*s-2.39*p,9.7*trail)-.5)
      if(x<-.13.or.x>ar+.13.or.y<-.013)cycle
      knot=.54*noise(121.*s-3.91*t,9.*trail+t*1.16)+.46*noise(497.*s-12.98*t,54.*trail+t*2.2)
      fold=fb3(20.*s-2.76*p,19.*trail+1.06*p)
      am=.225+.99*fold+.66*exp(-sq((s-.19-.614*t)/.057))
      gain=(.173+.96*knot)*am*scale*.177
      alt=(.19+.36*fold+.17*knot)*(.74+.71*abs(.69-y))
      skew=(cx+.143-x)*.342+.033*sin(7.65*s+2.*p)
      sr=1./alt
      j0=max(1,floor((y-alt)*h));j1=min(h,ceiling(y*h))
      do j=j0,j1
        d=y-(j-.5)*px
        xx=(x+skew*d)*h+.5
        ix=int(xx)
        if(ix<1.or.ix>=w)cycle
        idx=max(0,min(lut,int(d*sr*lut)))
        c=em(:,idx)*gain
        diff=xx-ix
        lum(:,ix,j)=lum(:,ix,j)+(1.-diff)*c
        lum(:,ix+1,j)=lum(:,ix+1,j)+diff*c
      enddo
    enddo
  endsubroutine
  subroutine ice_sky(t)
    real,intent(in)::t
    integer::i,j,k,limit,idx
    real::x,y,d,q,mist,u,v,am,phase,a,rad
    real::c(3),lc(3),sky(3),tone(3)
    if(.not.allocated(lum))allocate(lum(3,w,h),shore(3,w,h))
    lum=0.
    do k=1,3
      call streamer(t,k)
    enddo
    limit=min(h,ceiling(.717*h))
    ! Integrate light from adjacent field lines. Keep caustic folds soft but bright.
    do j=1,limit
      y=(j-.5)*px
      lc=0.
      do i=1,w
        lc=mix(lum(:,i,j),lc,.548)
        lum(:,i,j)=lc
      enddo
      lc=0.
      do i=w,1,-1
        lc=mix(lum(:,i,j),lc,.548)
        lum(:,i,j)=1.-exp(-lc*1.28)
      enddo
      do i=1,w
        x=(i-.5)*px
        u=x-.062*t
        v=y+.029*t
        q=fbm(u*6.2,v*6.2)
        d=.254+.327*u-y+.152*(q-.49)
        sky=mix([.027,.042,.117],[.074,.216,.275],ramp(.043,.649,y))
        a=fbm(25.*u+q,25.*v)
        mist=exp(-sq(d/.106))*(.48*q+.73*a)
        sky=sky+[.172,.102,.207]*mist+.046*(q-.46)
        sky=sky+[.037,.119,.083]*gauss((x-.428)/.73,(y-.59)/.191)
        c=sky+lum(:,i,j)
        pic(:,i,j)=c
      enddo
    enddo
    do k=1,9225
      idx=23*k
      x=-.127+2.06*rnd(idx)+.062*t
      y=-.10+.88*rnd(idx+1)-.029*t
      if(x<.0.or.x>ar.or.y<.0.or.y>.631)cycle
      phase=.81+.19*sin((4.37+rnd(idx+2)*9.)*t+tau*rnd(idx+3))
      rad=.00054+.00118*rnd(idx+4)**13
      am=(.22+.88*rnd(idx+5)**3)*phase*ramp(.654,.37,y)
      tone=mix([.514,.742,1.],[1.01,.811,.592],rnd(idx+6))
      if(k<19)then
        rad=rad+.00058;am=am+.57
        call dab(x,y,rad*7.,rad*7.,tone,-am*.177,1)
        call stroke(x-rad*5.,y,x+rad*5.,y,.00038,tone,-am*.24)
        call stroke(x,y-rad*5.,x,y+rad*5.,.00038,tone,-am*.24)
      endif
      call dab(x,y,rad,rad,tone,-am,3)
    enddo
  endsubroutine
  subroutine fir(x,y,r,k,base)
    real,intent(in)::x,y,r,base(3)
    integer,intent(in)::k
    real::dx,dy,xx,yy,q,s,a,stem,tilt,extent,brush1,sw,tip,ink(3),blue(3),anchor
    integer::i,side,ii,l,nseg,shoot
    nseg=merge(44,15,r*h>80.)
    tilt=.04*(rnd(k*113)-.5)
    call stroke(x,y,x+tilt*r*.66,y-.66*r,.0071*r,base,.99)
    call stroke(x+tilt*r*.66,y-.65*r,x+tilt*r,y-.968*r,.0031*r,base,.99)
    call stroke(x+tilt*r,y-.966*r,x+tilt*r,y-r,.0013*r,base,.99)
    blue=[.228,.422,.521]
    do i=1,nseg
      q=real(i)/nseg
      yy=y-r+.811*q*r
      anchor=x+tilt*(y-yy)
      do side=-1,1,2
        ii=53*k+7*i+side
        dx=side*r*(.061+.114*rnd(ii))*q**.711
        dy=r*(.008+.062*rnd(11*ii))*(.56+.601*q)
        stem=r*(.004+.003*rnd(ii+17))*q**.414
        ink=base+[.016,.036,.042]*rnd(ii+2)
        call stroke(anchor,yy,anchor+dx,yy+dy,stem,ink,.98)
        if(r*h>14.)then
          shoot=merge(13,4,r*h>80.)
          do l=1,shoot
            a=real(l)/shoot
            s=rnd(ii+l*7)
            xx=anchor+a*dx; tip=yy+a*dy
            extent=dx*(.077+.141*rnd(ii+2*l))
            brush1=r*(.76*s-.416)*(.057+.033*rnd(ii+3*l))*q**.56
            call stroke(xx,tip,xx+extent,tip+brush1,stem*.62,ink*.84,.95)
            if(r*h>80.)then
              sw=ramp(.666,.859,rnd(ii+7*l-3))
              if(brush1<0.)call stroke(xx,tip-stem,xx+extent,tip+brush1-stem,stem*.48,mix(ink,blue,.48*sw),.73)
              call stroke(xx+extent*.63,tip+.64*brush1,xx+extent*.7,tip+1.25*brush1,stem*.36,ink*.63,.87)
            endif
          enddo
        endif
      enddo
    enddo
  endsubroutine
  subroutine cabin(t)
    real,intent(in)::t
    real::x,y,u,v,roof,f,flame,c(3),door(3),age,sz
    integer::i,j,k
    x=.679;y=.689
    flame=.98+.03*sin(27.*t)
    door=[1.89,.813,.188]*flame
    call dab(x,y-.013,.132,.077,[.467,.139,.014],-.38,1)
    do i=max(1,int((x-.043)*h)),min(w,int((x+.044)*h))
      u=((i-.5)*px-x)/.045
      v=min(1.,abs(u+.494)*2.)
      if(u>-.49)v=min(v,(u+.49)*.133)
      roof=y-.043+v*.019
      do j=max(1,ceiling(roof*h)),min(h,floor(y*h))
        f=(j-.5)*px
        c=[.135,.069,.046]
        if(u<.023)c=[.092,.053,.028]
        if(f<roof+.003.or.(u>-.49.and.f<y-.022.and.u>(f-y+.043)*21.-.494))c=[.329,.42,.504]
        pic(:,i,j)=c
      enddo
    enddo
    call stroke(x-.058,y+.001,x+.052,y+.001,.0048,[.072,.113,.157],.94)
    call dab(x-.016,y+.001,.069,.006,[.722,.378,.092],-.36,3)
    do k=0,4
      u=x-.038+.0165*k
      if(k==2)cycle
      call dab(u,y-.009,.018,.016,[1.,.463,.081],-.61,1)
      do i=max(1,ceiling((u-.0036)*h)),min(w,floor((u+.0036)*h))
        do j=max(1,ceiling((y-.015)*h)),min(h,floor((y-.006)*h))
          c=door*(.62+.44*rnd(k*13))
          if(abs(i-u*h)<.00056*h.or.abs(j-(y-.011)*h)<.00054*h)c=c*.31
          pic(:,i,j)=c
        enddo
      enddo
    enddo
    call stroke(x+.024,y-.042,x+.024,y-.05,.0019,[.051,.062,.075],.96)
    call stroke(x-.046,y-.024,x-.021,y-.042,.0017,[.076,.131,.18],.91)
    call stroke(x-.021,y-.042,x+.001,y-.022,.0018,[.129,.188,.215],.92)
    call dab(x-.021,y-.026,.0024,.0024,door,.66,2)
    do k=1,37
      age=fract(1.28*t+rnd(15*k))
      u=x+.024+.042*age+.004*age*sin(12.*age+3.*t)
      v=y-.05-.061*age
      sz=.003+.009*age
      call dab(u,v,sz,sz*1.53,[.354,.392,.471],.064*ramp(.0,.18,age)*ramp(1.,.23,age),1)
    enddo
  endsubroutine
  subroutine lake(t)
    real,intent(in)::t
    integer::i,j,k,idx,l,lim,ii,jj
    real::x,y,q,r,v,f,snow,edge,shorey,wave,rim,g,m,sy,sx,c(3),shade(3),light(3),ice
    real::crest(3),shadow
    lim=int(.696*h)
    do i=1,w
      x=(i-.5)*px
      light=lum(:,i,max(1,int(.392*h)))
      do l=1,3
        crest(l)=.525+.046*l-.103*fbm(x*(4.61+l),17.+28.*l)-.141*ridge(4.31*x,27.*l)-.018*fb3(51.77*x,13.*l)
        crest(l)=crest(l)+.137*exp(-sq((x-.846)/.314))-.046*cos(7.51*x+.78*l)
      enddo
      do j=max(1,int(minval(crest)*h)),lim
        y=(j-.5)*px
        do l=1,3
          edge=y-crest(l)
          if(edge<=0.)cycle
          q=ridge(16.7*(x-.617*y)+13.*l,8.*y)
          f=.67*fbm(69.*x-22.*y+q*1.76,29.*y+7.*l)+.33*fbm(118.*x+q*3.42,89.*y)
          shadow=fb3(23.*x+13.*l,6.*y)
          snow=ramp(.04,.18,.46*q+.53*(f-.52)-.91*edge+.046)
          shade=[.051,.075,.141]-.012*l
          c=shade+(.58+.42*shadow)*snow*([.226,.322,.456]+.28*light)*(1.18-.19*l)
          c=c+sat(edge*4.)*[.051,.094,.105]
          pic(:,i,j)=c
        enddo
      enddo
    enddo
    do k=1,1641
      idx=k*19
      x=ar*rnd(idx+2)
      y=.683+.017*rnd(idx+3)
      r=(.021+.045*rnd(idx+1))*(.272+1.35*abs(x-cx))
      call fir(x,y,r,k,[.014,.035,.061]+.019*rnd(idx+4))
    enddo
    ! Distorted reflection, sampled from the sky and from the opposing forest.
    call cabin(t)
    shore=pic
    do j=lim+1,h
      y=(j-.5)*px;v=y-.696
      do i=1,w
        x=(i-.5)*px
        wave=fb3(27.*x+2.1*t,243.*v-3.*t)-.5
        g=noise(63.*x+1.64*t,473.*v+.5*wave)-.5
        m=sin(11.34*x+46.*v-5.3*t)
        sy=.695-1.083*v+.57*sqrt(max(0.,v+.00051))*(.26*wave+.049*g)+.031*m*v
        sx=x+.018*wave+.037*v*g
        ii=min(w,max(1,nint(sx*h)));jj=min(lim,max(1,nint(sy*h)))
        c=shore(:,ii,jj)
        c=c*(.777-.17*v+.118*g)+[.011,.024,.059]
        ice=fbm(x*3.+7.,v*11.)
        if(ice>.565.and.v>.14)then
          c=mix(c,[.094,.181,.231]+.087*wave+.15*lum(:,i,max(1,lim-jj)),ramp(.601,.721,ice)*ramp(.14,.33,v))
        endif
        pic(:,i,j)=c
      enddo
    enddo
    ! Two snowbound spurs frame the view across the narrows.
    do i=1,w
      x=(i-.5)*px
      r=min(x,ar-x+.098)
      if(r>.42)cycle
      q=fb3(x*9.,6.)
      shorey=.734+.349*sq(1.-r/.42)+.032*(q-.5)
      rim=shorey+.023*(1.-r/.42)+.046*(fbm(x*23.,84.)-.50)+.021*(fb3(x*122.,37.)-.5)
      do j=max(1,int((shorey-.104*(1.-r/.42))*h)),min(h,int(rim*h))
        y=(j-.5)*px
        f=fbm(x*13.,y*67.)
        c=mix([.018,.033,.061],[.198,.281,.365]+.14*lum(:,i,max(1,int(.34*h))),ramp(.29,.61,f)*ramp(rim+.004,rim-.024,y))
        pic(:,i,j)=c
      enddo
    enddo
    do k=1,116
      idx=23*k
      r=.39*(1.-real(k)/116.)
      x=r;if(mod(k,2)==0)x=ar-r+.096
      if(x>ar+.041)cycle
      y=.734+.349*sq(1.-r/.42)+.032*(fb3(x*9.,6.)-.50)-.041*(1.-r/.42)
      f=.034+.517*sq(1.-r/.441)*(.26+.953*rnd(idx+3))
      call fir(x,y,f,k,[.008,.022,.037]+.018*rnd(idx+4))
    enddo
  endsubroutine
  subroutine aurora(t)
    real,intent(in)::t
    bloom=.31;vignette=.353;grain=.0057
    call ice_sky(t)
    call lake(t)
  endsubroutine
end module
