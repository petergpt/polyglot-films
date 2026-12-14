module springs
  use terrain
  use clouds
  implicit none
contains
  pure real function pressure(t)
    real,intent(in)::t
    pressure=.054+.939*exp(-sq((t-.311)/.132))+.604*exp(-sq((t-.582)/.093))
  endfunction
  subroutine terraces(cam,t)
    type(lens),intent(in)::cam
    real,intent(in)::t
    integer::i,j
    real::x,z,y,d,u,v,ux,uz,slag,wave,f,g,q,c(3),pigment(3),strata,vein,radial,algae,oxide,frost
    real::r,rr,rim,wash,halo,hot,caustics,filament,foil,glint,rough,disturb,back,spout,diff,shadow,scum,basin,nth,bend,z1,x1,sn,cs
    spout=pressure(t-.129)
    sn=sin(.44*t-.21);cs=cos(.44*t-.21)
    do j=1,h
      y=(j-.5)*px
      d=cam%y*cam%f/(y-cam%hor)
      z1=cam%z+d-2.
      do i=1,w
        x1=((i-.5)*px-cam%xoff)*d/cam%f+cam%x
        x=cs*x1-sn*z1;z=sn*x1+cs*z1
        r=sqrt(x*x+z*z+.00001)
        ux=x/r;uz=z/r
        f=fbm(1.423*x,1.568*z)
        g=fbm(4.7*x+.74*f,4.7*z-.56*f)
        q=fb3(17.4*x+1.81*g,17.4*z+1.33*f)
        rr=r+.614*(f-.51)+.306*(g-.563)+.121*(q-.5)
        hot=exp(-sq((x+1.14)/1.52)-sq((z-1.66)/2.07))
        if(rr<1.367)then
          wave=fb3(7.61*x+1.94*t,17.2*z-1.33*t)
          rough=fb3(26.*x+1.93*wave+4.1*t,48.*z+2.77*wave-3.19*t)
          rim=.667*wave+.333*rough
          disturb=pressure(t-r*.53)
          diff=exp(-sq((r-1.84*(t-.273))/.181))+.51*exp(-sq((r-2.07*(t-.484))/.188))
          halo=sin(50.2*r-92.61*t+4.48*wave+2.16*rough)*(.21+.31*diff+.22*disturb)
          wash=rr+.031*(rough-.5)+.022*halo
          c=mix([.013,.153,.296],[.012,.468,.622],ramp(.039,.76,wash))
          c=mix(c,[.045,.808,.787],ramp(.589,1.056,wash))
          c=mix(c,[.581,.91,.613],ramp(.991,1.27,wash))
          caustics=ridge(23.*x+.96*wave-2.39*t,23.*z+1.37*rough+2.68*t)
          c=c+[.327,.33,.23]*ramp(.30,.473,caustics)*ramp(.86,1.33,wash)
          c=c+[.038,.131,.133]*(.63*halo+(rough-.53))
          c=c+[.13,.208,.226]*diff*ramp(.34,.584,halo)
          glint=ramp(.618,.84,rim+.107*halo)
          c=c+[.68,.79,.86]*glint*(.267+.97*hot)
          shadow=gauss((x-.38*spout)/(.431+.516*spout),(z+.247*spout)/(.221+.19*spout))
          c=c*(1.-shadow*.62*spout)
          c=mix(c,[.849,.867,.471],ramp(1.213,1.371,wash))
        else
          ! Veining follows the radial drainage from the vent.
          u=ux+.039*g+.071*sin(2.14*r+uz*6.14)
          v=uz+.036*f+.107*sin(2.43*r-ux*4.11)
          strata=fbm(11.*u+.48*r,11.*v+.84*r)
          vein=fbm(28.*u+strata*.91,28.*v+strata*.61)
          filament=ridge(61.*u+.53*vein+q*.47,61.*v+1.26*vein)
          slag=fb3(x*111.,z*99.)
          radial=r+.779*(strata-.35)+.38*(vein-.42)+.234*(g-.54)
          algae=.49*strata+.31*vein+.12*filament+.16*slag
          oxide=ramp(.246,.696,algae)
          c=mix([.312,.089,.049],[.973,.521,.067],oxide)
          c=mix([.979,.876,.339],c,ramp(1.331,1.619,rr+.321*(vein-.5)))
          c=mix(c,[.629,.261,.083],ramp(1.683,2.38,radial)*ramp(.371,.681,f))
          frost=.497*fbm(2.771*x+strata,2.982*z+g)+.324*g+.171*q
          c=mix(c,[.724,.687,.538],ramp(.446,.617,frost)*ramp(1.55,2.61,rr))
          scum=ramp(1.68,3.06,r+.52*strata)*ramp(.441,.737,.57*vein+.43*g)
          c=mix(c,[.189,.261,.189],scum)
          foil=abs(fract(6.42*rr+2.31*g+.63*strata)-.5)
          c=c+(.109*(slag-.5)+.145*(q-.47)+.17*(filament-.23))*[1.,1.,.88]
          c=c+[.441,.364,.181]*ramp(.391,.484,filament)*ramp(1.49,2.01,r)
          c=mix(c,[1.,.964,.791],ramp(.034,.001,foil)*.27)
          c=c+[.171,.149,.097]*hot
          bend=fb3(.976*x,.782*z)
          c=mix(c,[.492,.537,.511]*(.24+.60*bend+.29*f),ramp(1.879,3.19,rr)*.713)
          c=c*(.742+.346*bend)
          basin=min(sqrt(sq(x-2.139)+sq(z-1.327))/.565,sqrt(sq(x+2.329)+sq(z-2.135))/.967,sqrt(sq(x-2.83)+sq(z-3.043))/.311)
          basin=basin+1.09*(g-.5)+.269*(q-.5)+.313*(vein-.5)
          nth=.76*ramp(1.74,.893,basin)
          pigment=mix([.18,.509,.528],[.664,.778,.54],ramp(.36,.893,basin))
          pigment=mix(pigment,[.818,.576,.271],ramp(.781,1.201,basin))
          pigment=pigment+.19*(q-.537)+.114*(f-.471)
          c=mix(c,pigment,nth)
          c=c*(1.-.42*ramp(2.124,4.378,z)*ramp(.14,.689,bend))
          c=c+[.117,.169,.229]*ramp(2.631,5.633,z)*.47
        endif
        back=ramp(5.91,13.64,d)
        pic(:,i,j)=mix(c,[.939,.87,.712],.22*back)
        dep(i,j)=d
      enddo
    enddo
  endsubroutine
  subroutine fountains(cam,t)
    type(lens),intent(in)::cam
    real,intent(in)::t
    integer::k,idx,j,plume
    real::a,x,y,z,r,head,age,birth,spread,vy,vx,vz,alpha,rad
    real::p(3),q(3),c(3),mist(3)
    ! Warm mineral steam rises from the rim and streams west.
    do k=1,98
      idx=k*27
      age=fract(rnd(idx+1)+.561*t)
      a=tau*rnd(idx)
      r=.88+.286*rnd(idx+2)
      x=cos(a)*r-.413*age
      z=2.+sin(a)*r+.174*age
      y=age*.43
      p=project(cam,x,y,z)
      rad=(.11+.34*age+.148*rnd(idx+3))*cam%f/p(3)
      alpha=ramp(.0,.16,age)*ramp(1.,.164,age)*.087
      call billow(p(1),p(2),rad*1.36,rad*.895,k,age*2.12+7.*rnd(idx+7),[.891,.947,.967],[.31,.25,.19],alpha,black,p(3)-.128,.25)
    enddo
    do k=1,137
      idx=23*k
      age=fract(rnd(idx+3)+1.52*t)
      birth=t-.615*age
      head=pressure(birth)
      x=(rnd(idx)-.5)*(.31+.791*age)-.917*age*age
      z=2.+(rnd(idx+1)-.5)*(.378+.515*age)
      y=age*(.237+(.27+.64*rnd(idx+2))*head)+.051*rnd(idx+4)
      p=project(cam,x,y,z)
      rad=(.058+.14*age+.236*age*head+.071*rnd(idx+5))*cam%f/p(3)
      alpha=(.116+.289*head)*ramp(.0,.151,age)*ramp(1.,.361,age)
      mist=mix([.484,.731,.791],[.931,.992,.975],rnd(idx+11))
      call billow(p(1),p(2),rad*1.13,rad*1.076,k,age*2.4+tau*rnd(idx+7),mist,[.295,.271,.186],alpha,black,p(3)-.098,.233)
    enddo
    ! Ribbons of water retain the pressure and direction from their launch.
    do j=1,239
      idx=41*j
      q=0.
      do k=0,82
        age=.565*k/82.
        birth=t-age
        head=pressure(birth)
        plume=mod(j,9)
        a=tau*plume/9.+.513*sin(17.*birth+plume)
        vx=cos(a)*(.071+1.091*head)+(rnd(idx+1)-.5)*.522
        vz=sin(a)*(.065+.779*head)+(rnd(idx+2)-.5)*.518
        vy=(.719+8.647*head)*(.563+.517*rnd(idx+3))*(.743+.31*rnd(4*plume+11))
        spread=.073+.046*rnd(idx+6)
        x=.037*cos(a)+age*vx-.61*age**2+spread*(rnd(idx+4)-.5)
        z=2.+.047*sin(a)+age*vz+spread*(rnd(idx+5)-.5)
        y=vy*age-19.7*age*age
        if(y<.0)then
          q=0.
          cycle
        endif
        p=project(cam,x,y,z)
        alpha=.106*ramp(.31,.059,age)*ramp(.063,.36,head)
        c=mix([.163,.489,.554],[1.04,1.163,1.15],ramp(-.066,.19,-x+.126*rnd(idx+9)))
        r=(.00242+.00673*rnd(idx+7))*cam%f/p(3)
        if(q(3)>.01.and.alpha>.005)call stroke(p(1),p(2),q(1),q(2),r,c,alpha,p(3)-.014)
        q=p
      enddo
    enddo
    do k=1,76244
      idx=47*k
      age=fract(rnd(idx)+t*1.491)*.671
      birth=t-age
      head=pressure(birth)
      plume=mod(k,9)
      a=tau*plume/9.+.513*sin(17.*birth+plume)
      vx=cos(a)*(.071+1.091*head)+(rnd(idx+1)-.5)*.648
      vz=sin(a)*(.065+.779*head)+(rnd(idx+2)-.5)*.621
      vy=(.719+8.647*head)*(.563+.513*rnd(idx+3))*(.743+.318*rnd(4*plume+11))
      spread=.064+.081*rnd(idx+6)
      x=.037*cos(a)+age*vx-.61*age**2+spread*(rnd(idx+4)-.5)
      z=2.+.047*sin(a)+age*vz+spread*(rnd(idx+5)-.5)
      y=vy*age-19.7*age*age
      if(y<0.)cycle
      p=project(cam,x,y,z)
      r=(.00151+.00611*rnd(idx+7)**7)*cam%f/p(3)
      alpha=.217+.43*rnd(idx+8)
      c=mix([.21,.51,.567],[1.173,1.238,1.185],ramp(-.064,.234,-x+.235*rnd(idx+9)))
      if(rnd(idx+10)<.67)then
        q=project(cam,x+vx*.00295,y+.00295*(vy-39.4*age),z+.00295*vz)
        call stroke(p(1),p(2),q(1),q(2),r*.73,c,alpha,p(3))
      else
        call dab(p(1),p(2),r,r*1.51,c,alpha,2,p(3))
      endif
    enddo
    do k=1,15122
      idx=k*17
      age=fract(3.71*t+rnd(idx))
      birth=t-age*.271
      a=tau*rnd(idx+1)
      r=(.19+.661*pressure(birth-.131))*sqrt(rnd(idx+3))
      x=cos(a)*r;z=2.+sin(a)*r
      y=.019+.194*(1.-abs(2.*age-1.))*rnd(idx+4)**3*pressure(birth-.05)
      p=project(cam,x,y,z)
      rad=(.00096+.0051*rnd(idx+5)**5)*cam%f/p(3)
      c=mix([.47,.767,.772],[1.19,1.19,1.14],rnd(idx+6))
      call dab(p(1),p(2),rad,rad*.91,c,.736*ramp(.0,.19,age)*ramp(1.,.574,age),2,p(3)-.032)
    enddo
  endsubroutine
  subroutine boil(t)
    real,intent(in)::t
    type(lens)::cam
    call seed_clouds
    cam=lens(-.446+.869*t,2.387-.122*t,-1.641-.627*t,1.312+.113*t,cx-.314+.621*t,-.242+.033*t)
    bloom=.105;vignette=.371
    call terraces(cam,t)
    call fountains(cam,t)
  endsubroutine
end module
