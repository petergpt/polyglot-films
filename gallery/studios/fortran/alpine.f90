module alpine
  use terrain
  use clouds
  implicit none
  private
  public :: alpenglow
  real,allocatable,save :: ceiling_top(:,:),thickness(:,:)
contains
  ! A crag with distinct buttresses. Adjacent summits divide the shadowed faces.
  real function aiguille(x,z,height,angle,rate,lean)
    real,intent(in)::x,z,height,angle,rate,lean
    real::u,v,q,a,d
    u=x*cos(angle)+z*sin(angle)
    v=z*cos(angle)-x*sin(angle)
    a=max(.87*u+.36*v,.96*v-.48*u,-.782*u-.53*v,-.99*v+.273*u)
    d=sqrt(u*u+v*v)
    q=max(a*.617+.45*d-.71*min(1.81,d)*.34,0.)
    aiguille=height-rate*q**.887+u*lean
  endfunction
  subroutine range
    integer::i,j
    real::x,z,u,v,q,f,g,l,d,top,arcs,crag,base,peak,sharp,shadow,scar,front
    real::normal(3)
    if(allocated(rel))return
    call landscape(-10.9,13.5,.31,15.4,.0147)
    do j=1,nz
      z=zbase+(j-1)*du
      do i=1,nx
        x=xbase+(i-1)*du
        q=fb3(x*1.151,z*1.472)
        g=fb3(3.83*x+q*.87,3.47*z-.37*q)
        u=x+.04+.314*(q-.482)+.127*(g-.51)
        v=z-7.41+.234*(g-.582)
        d=sqrt(u*u+v*v)
        sharp=ramp(.0,.994,d)
        f=1.181*ridge(1.361*u+q*.719,.834*v+q*.556)+.462*ridge(3.734*u-.541*g,4.74*v+.299*q)
        l=.116*ridge(23.*u+q*.611,9.43*v-g*.623)
        arcs=.151*abs(sin(7.*atan2(v,u)+.947*g+2.63*q))
        peak=aiguille(u,v,4.417,.494,1.573,.214)
        peak=max(peak,aiguille(u-.38,v+.597,3.946,-.917,1.683,.137))
        peak=max(peak,aiguille(u+.454,v-.472,4.211,.884,1.419,.251))
        peak=max(peak,aiguille(u+.716,v+1.07,3.614,-.621,2.632,.141))
        top=max(peak,aiguille(u-1.011,v+.512,3.371,-1.17,1.82,.14),aiguille(u+1.22,v-.29,3.729,-.614,1.424,.014))
        top=max(top,aiguille(u+2.73,v+1.071,3.064,.713,1.26,-.127),aiguille(u+4.13,v+1.71,2.698,.816,1.23,.174))
        top=max(top,aiguille(u-2.37,v-.448,2.731,-.915,1.71,-.14))
        top=max(top,aiguille(u+1.63,v+1.46,2.71,.882,1.12,-.411))
        front=2.181-1.8*abs(z-4.26+.37*x+.15*q)-.384*max(0.,x+1.68)
        top=max(top,front)
        base=1.02+1.16*fbm(.426*x,.463*z)+2.27*ridge(.357*x,.318*z)+.271*g
        base=base*ramp(7.61,12.3,z)+.139
        scar=sharp*(.312*(q-.5)+.381*(g-.46)+.692*(f-.527)-arcs)*(.31+.674*ramp(10.1,7.8,z))
        crag=max(base,top)+scar+l
        rel(1,i,j)=crag
      enddo
    enddo
    ! Sweep the horizon of the rock map along the light direction.
    do j=nz,1,-1
      do i=nx,1,-1
        l=rel(1,i,j)
        if(i==nx.or.j==nz)then
          shadow=l
        else
          shadow=max(l,mix(rel(5,i+1,j),rel(5,i+1,j+1),.272)-du*.253)
        endif
        rel(5,i,j)=shadow
        normal=unit([rel(1,max(i-1,1),j)-rel(1,min(nx,i+1),j),2.*du,rel(1,i,max(1,j-1))-rel(1,i,min(nz,j+1))])
        rel(2:4,i,j)=normal
      enddo
    enddo
  endsubroutine
  subroutine sunrise(t,cam,sx,sy)
    real,intent(in)::t,sx,sy
    type(lens),intent(in)::cam
    real::x,y,u,v,z,d,q,f,g,a,b,r,warm,belt,veil,shade,haze,snow,scar,lit,thaw,crest
    real::sky(3),halo(3),ray(3),cold(3),fire(3),c(3),fog(3),sun(3),normal(3),rock(3),ice(3),dust(3)
    integer::i,j
    sun=unit([1.,.217,.252])
    warm=ramp(.0,.831,t)
    cold=mix([.036,.046,.163],[.086,.229,.431],warm)
    fire=mix([.953,.296,.238],[1.361,.723,.303],warm)
    do j=1,h
      y=(j-.5)*px
      do i=1,w
        x=(i-.5)*px
        d=dep(i,j)
        r=sqrt(sq(x-sx)+sq(y-sy))
        a=exp(-sq((x-sx)/.721))
        b=exp(-sq((y-.383)/.118))
        halo=fire*(.22+.63*a)*b
        if(d>15.)then
          belt=ramp(-.141,.429,y)
          sky=mix(cold,[.604,.382,.584]+.21*warm,belt)
          sky=mix(sky,fire,.697*exp(-sq((y-.31)/.096)))
          sky=sky+halo*.687
          u=(x-.41*t)*1.473;v=y*18.6
          q=fbm(u,v+.531*sin(4.31*u))
          f=fb3(4.73*u-q,4.26*v+q*2.368)
          g=fb3(13.7*u+1.83*f,11.19*v+q*3.31)
          veil=ramp(.433,.631,.511*q+.317*f+.181*g)*ramp(.346,.21,y)
          ray=mix([.316,.107,.274],[1.359,.413,.328],ramp(.241,.683,.591*q+.44*g))
          sky=mix(sky,ray,veil*(.121+.539*b+.424*a))
          sky=sky+fire*(.058/(r+.047)+4.8*ramp(.038,.035,r))*ramp(.413,.31,sy)
          c=sky
        else
          u=hit(1,i,j);v=hit(2,i,j);z=cam%y+(cam%hor-y)*d/cam%f
          normal=hit(3:5,i,j)
          q=fbm(8.6*u+z*.41,6.311*v+.26*z)
          f=fb3(u*43.+q*.174,v*31.+1.842*z)
          g=fb3(124.*u+q*1.54,163.*v+61.*z)
          scar=.52*q+.334*f+.146*g
          crest=ramp(3.51,4.271,z)
          snow=ramp(.351,.671,normal(2)+.351*(f-.5)+.4*(q-.5)+.241*(g-.5)+.276*crest)*ramp(1.73,3.07,z+.76*scar)
          rock=[.062,.073,.123]*(.51+.711*scar+.33*normal(2))
          ice=[.41,.471,.672]*(.527+.423*scar+.371*normal(2))*(.717+.293*warm)
          c=mix(rock,ice,snow)
          shade=ramp(.129,.0,hit(6,i,j)-z)
          thaw=ramp(4.141-3.46*t,4.681-3.46*t,z)
          lit=sat(dot_product(normal,sun)+.23*(scar-.481))*shade*thaw
          dust=mix([1.072,.259,.139],[1.252,.713,.338],warm)
          c=c+lit*dust*(.593+.732*snow)
          c=c*(.781+.327*f+.134*(g-.46))
          haze=.661*ramp(7.41,15.4,d)+.343*ramp(3.46,1.91,z)
          fog=mix([.349,.254,.419],[.883,.419,.327],.76*a)+.317*halo
          c=mix(c,fog,sat(haze))
          c=c+.141*halo*ramp(2.,12.,d)
        endif
        pic(:,i,j)=c
      enddo
    enddo
  endsubroutine
  subroutine inversion(t,cam,sx,sy)
    real,intent(in)::t,sx,sy
    type(lens),intent(in)::cam
    integer::i,j,k,ia,ib,ic,ja,jb,jc,idx,fr
    real::x,y,z,d,u,v,q,f,g,r,a,b,depth,weather,shadow,heat,scale
    real::s1,s2,s3,mass,occlusion,light,west,edge,dx,dy,local,clouds1,flame
    real::c(3),warm(3),blue(3),sky(3),base(3),p1(3)
    if(.not.allocated(ceiling_top))allocate(ceiling_top(w,h),thickness(w,h))
    fr=max(1,int(.352*h))
    heat=ramp(.12,.859,t)
    do j=fr,h
      y=(j-.5)*px
      d=cam%f*(cam%y-1.967)/(.113+.752*(y-cam%hor)+.278*(y-cam%hor)**2)
      do i=1,w
        x=(i-.5)*px
        u=cam%x+(x-cam%xoff)*d/cam%f-.57*t
        v=cam%z+d+.32*t
        q=fbm(.782*u,.78*v)
        f=fbm(2.482*u+.81*q,2.794*v+q*.163)
        g=fbm(6.473*u+.731*f+.291*t,7.23*v+1.83*q)
        a=fb3(17.3*u+q*1.31-.893*t,19.71*v+g*1.16)
        b=fb3(46.13*u+g*1.76,53.23*v-1.08*t)
        mass=.323*q+.374*f+.191*g+.087*a+.025*b
        ceiling_top(i,j)=mass
        thickness(i,j)=.997*mass+.281*(q-.51)+.169*(g-.482)
      enddo
    enddo
    do j=fr,h
      y=(j-.5)*px
      d=cam%f*(cam%y-1.967)/(.113+.752*(y-cam%hor)+.278*(y-cam%hor)**2)
      do i=1,w
        x=(i-.5)*px
        depth=dep(i,j)
        mass=ceiling_top(i,j)
        cloudS1=thickness(i,j)
        local=(.5-mass)*(.511+1.01*ramp(.451,.726,y))
        d=cam%f*(cam%y-1.967+local)/(.113+.752*(y-cam%hor)+.278*(y-cam%hor)**2)
        edge=ramp(-.91,.89,depth-d)*ramp(.398,.521,y+.083*(clouds1-.45))
        if(edge<.001)cycle
        dx=(sx-x)*.884
        dy=max(.044,y-sy)
        r=sqrt(dx*dx+dy*dy)
        dx=dx/r;dy=dy/r
        scale=max(.23,.234+1.63*(y-.42))
        ia=max(1,min(w,nint(i+dx*scale*.0091*h)))
        ib=max(1,min(w,nint(i+dx*scale*.0314*h)))
        ic=max(1,min(w,nint(i+dx*scale*.1137*h)))
        ja=max(fr,nint(j-dy*scale*.0062*h))
        jb=max(fr,nint(j-dy*scale*.0216*h))
        jc=max(fr,nint(j-dy*scale*.0794*h))
        s1=ceiling_top(ia,ja);s2=ceiling_top(ib,jb);s3=ceiling_top(ic,jc)
        light=(mass-s1)*1.12+(mass-s2)*.731+(mass-s3)*.347
        west=gauss((x-sx)/.716,(y-.461)/.401)
        shadow=ramp(-.18,.11,light+.44*(mass-.49))
        occlusion=ramp(.331,.624,clouds1)
        weather=.374*shadow+.514*occlusion+.123*west
        warm=mix([.287,.086,.161],[1.216,.671,.392],heat)
        blue=mix([.068,.074,.189],[.163,.191,.334],heat)
        base=mix(blue,[.509,.414,.573]+heat*[.123,.076,.017],sat(weather))
        sky=mix([.517,.254,.323],[1.19,.572,.231],heat)*(.437+.786*west)
        flame=sat(.26+1.52*(mass-.5)+1.61*light)*ramp(.08,.72,t)
        c=base+warm*flame*(.354+.437*west)
        c=mix(c,sky,.641*ramp(.697,.373,y)+.168*west)
        c=c*(.87+.261*clouds1)
        pic(:,i,j)=mix(pic(:,i,j),c,edge*.997)
      enddo
    enddo
    call seed_clouds
    ! A bank of cloud curls around the base and rises with the light.
    do k=1,467
      idx=43*k
      z=7.15-3.66*k/467.
      x=-4.49+9.93*rnd(idx)+.72*t
      y=1.883+.271*rnd(idx+1)+.116*sin(3.16*t+1.73*x)+.13*t
      p1=project(cam,x,y,z)
      r=cam%f*(.116+.311*rnd(idx+2))/p1(3)
      a=.091+.304*rnd(idx+3)
      west=gauss((p1(1)-sx)/.716,(p1(2)-.483)/.319)
      base=mix([.096,.113,.199],[.517,.419,.487],.194+.439*heat+.311*west)
      warm=mix([.367,.173,.219],[1.034,.551,.371],heat)
      call billow(p1(1),p1(2),r*1.41,r,k,.97*t+tau*rnd(idx+4),base,warm,a,black,p1(3),.264)
    enddo
    do k=1,862
      idx=47*k
      z=11.04-9.59*k/862.
      x=1.186+(rnd(idx)-.5)*2.379*z+.421*t-.221
      y=1.857+.424*rnd(idx+1)+.09*sin(3.*t+8.67*x)
      p1=project(cam,x,y,z)
      if(p1(3)<.6)cycle
      r=cam%f*(.109+.268*rnd(idx+2))/p1(3)
      a=.081+.208*rnd(idx+3)
      west=gauss((p1(1)-sx)/.68,(p1(2)-.463)/.403)
      base=mix([.096,.109,.213],[.546,.437,.499],.127+.413*heat+.393*west)
      warm=mix([.461,.239,.318],[1.134,.641,.387],heat)
      call billow(p1(1),p1(2),r*1.68,r,k,.831*t+tau*rnd(idx+4),base,warm,a,black,p1(3),.331)
    enddo
  endsubroutine
  subroutine alpenglow(t)
    real,intent(in)::t
    type(lens)::cam
    real::sx,sy,e,a,f,x,y
    integer::i,k
    cam=lens(1.462-.67*t,2.819+.09*t,-.293+.862*t,1.183,cx-.074+.064*t,.381)
    bloom=.251;vignette=.267
    sx=1.193+.043*t;sy=.429-.153*t
    call range
    call march(cam,.23,15.,.723)
    call sunrise(t,cam,sx,sy)
    call inversion(t,cam,sx,sy)
    e=ramp(.444,.731,t)
    call dab(sx,sy,.64,.579,[.966,.409,.067],-.263*e)
    call dab(sx,sy,.161,.154,[1.17,.774,.431],-.621*e)
    call dab(sx,sy,.983,.012,[.729,.226,.081],-.126*e)
    do i=1,10
      a=tau*i/10.+.011
      x=sx+.239*cos(a)
      y=sy+.239*sin(a)
      do k=1,17
        f=real(k)/17.
        call stroke(mix(sx,x,(k-1)/17.),mix(sy,y,(k-1)/17.),mix(sx,x,f),mix(sy,y,f),.00191*(1.1-f),[1.118,.816,.454],-.351*e*sq(1.-f))
      enddo
    enddo
  endsubroutine
end module
