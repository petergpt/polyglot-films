module glacier
  use mesh
  use clouds
  implicit none
  type face
    real,allocatable :: body(:,:,:)
  endtype
  type serac
    type(face):: skin(5)
    real::x,y,z,width,height,thick,angle,bank,release
  endtype
  type(serac),allocatable :: glacier_field(:)
  real,allocatable :: plane(:,:,:)
contains
  subroutine init_ramparts
    integer :: k
    real :: x,z,wi,ht,da
    allocate(glacier_field(24),plane(3,w,h))
    do k=1,12
      x=(k-6.54)*.527
      z=.612+.26*rnd(72*k)
      wi=.608+.119*rnd(13*k)
      ht=.912+.388*rnd(19*k)+.24*sin(3.24*x)
      da=.85*(rnd(37*k)-.5)
      call mass(k,x,-.135,z,wi,ht,.55,da,.128*(rnd(k)-.5),9.)
    enddo
    call mass(13,-2.08,-.105,.063,1.065,.826,.408,.31,.127,9.)
    call mass(14,-1.49,-.153,.128,.76,1.23,.317,-.324,-.084,9.)
    call mass(15,-1.064,-.103,.021,.47,.936,.418,.18,.068,9.)
    call mass(16,-.721,-.108,.072,.45,1.064,.517,.261,.049,9.)
    call mass(17,-.398,-.067,.163,.42,1.248,.314,-.097,-.097,.269)
    call mass(18,-.035,-.072,.087,.541,1.34,.426,.047,.056,.203)
    call mass(19,.361,-.049,.052,.393,1.176,.397,.145,-.017,.151)
    call mass(20,.614,-.089,.135,.33,1.029,.51,-.192,-.132,.241)
    call mass(21,.993,-.101,.16,.545,.957,.44,.217,.083,9.)
    call mass(22,1.422,-.133,.057,.64,1.29,.435,-.22,-.12,9.)
    call mass(23,1.964,-.115,.108,.713,1.19,.41,.282,.043,9.)
    call mass(24,2.43,-.136,.125,.624,1.397,.47,.488,-.093,9.)
  endsubroutine
  subroutine mass(k,x,y,z,wi,ht,th,angle,bank,release)
    integer,intent(in)::k
    real,intent(in)::x,y,z,wi,ht,th,angle,bank,release
    integer::ix,jy,iz,i,j,side,ni,nj
    real::gap,a,b,c,px1,py1,pz1,strata,rib,cap,weather,wrinkle,grain1,crack,q,d0,sqz
    real::norm(3),us(3),vs(3)
    gap=max(.0058,5.9/h)
    ix=max(9,nint(wi/gap));jy=max(12,nint(ht/gap));iz=max(8,nint(th/gap))
    if(k<=12)then
      ix=ix*2/3;jy=jy*2/3;iz=iz*2/3
    endif
    associate(rock=>glacier_field(k))
      rock%x=x;rock%y=y;rock%z=z;rock%width=wi;rock%height=ht;rock%thick=th
      rock%angle=angle;rock%bank=bank;rock%release=release
      do side=1,merge(5,4,rock%release<1.)
        select case(side)
        case(1,5)
          ni=ix;nj=jy
        case(2)
          ni=ix;nj=iz
        case(3:4)
          ni=iz;nj=jy
        endselect
        allocate(rock%skin(side)%body(9,0:ni,0:nj))
        associate(body=>rock%skin(side)%body)
          do j=0,nj
            do i=0,ni
              a=real(i)/ni;b=real(j)/nj;c=0.
              if(side==2)then
                c=b;b=1.
              else if(side==5)then
                c=1.
              else if(side>=3)then
                c=a;a=real(side-3)
              endif
              px1=(a-.5)*wi
              py1=b*ht;pz1=(c-.5)*th
              q=27.62*k
              d0=px1+q+.413*pz1+.029*py1
              strata=fbm(11.*d0,1.54*py1-3.4*pz1)
              rib=ridge(18.*d0+strata,.93*py1+1.03*pz1)
              wrinkle=fb3(43.*d0+rib,12.*py1+3.*pz1)
              grain1=fb3(99.*d0,54.*py1-21.*pz1)
              weather=fbm(6.31*px1+q,5.88*pz1+2.7*py1)
              crack=abs(noise(9.*d0+.68*weather,.83*py1+q)-.49)
              cap=.966+.246*(weather-.50)+.166*(strata-.5)+.129*(rib-.25)-.112*exp(-36.*crack)
              sqz=1.-.379*ramp(.61,1.24,b)*ramp(.31,.54,abs(a-.5))
              body(1,i,j)=px1*sqz+.026*(strata-.5)+.079*(weather-.5)+.019*(wrinkle-.5)
              body(2,i,j)=py1*cap+.013*(grain1-.5)
              body(3,i,j)=pz1+.119*(strata-.5)+.137*(rib-.25)+.026*(wrinkle-.5)+.051*exp(-36.*crack)+.009*(grain1-.5)
              body(7,i,j)=ramp(.23,1.143,b+.27*(weather-.5)+.171*(grain1-.5))
              body(8,i,j)=.34*wrinkle+.414*grain1+.246*weather
              body(9,i,j)=ramp(.007,.059,crack)*(.57+.58*strata)
            enddo
          enddo
          do j=0,nj
            do i=0,ni
              us=body(1:3,min(i+1,ni),j)-body(1:3,max(i-1,0),j)
              vs=body(1:3,i,min(j+1,nj))-body(1:3,i,max(j-1,0))
              norm=unit(cross(vs,us))
              if(side==3.or.side==5)norm=-norm
              select case(side)
              case(1,5)
                norm=unit(norm+[0.,0.,merge(-.32,.32,side==1)])
              case(2)
                norm=unit(norm+[0.,.61,0.])
              case(3)
                norm=unit(norm+[-.24,0.,0.])
              case(4)
                norm=unit(norm+[.24,0.,0.])
              endselect
              body(4:6,i,j)=norm
            enddo
          enddo
        endassociate
      enddo
    endassociate
  endsubroutine
  subroutine draw_berg(cam,k,t)
    type(lens),intent(in)::cam
    integer,intent(in)::k
    real,intent(in)::t
    integer::side,i,j,ni,nj
    real :: time,fall,tumble,rocking,turn,twist,tilt,st,ct,sw,cw,sn,cn
    real :: basis(3,3),anchor(3),point(3),dn(3),base(3),frost(3),c(3),light(3),snow(3),a,b,f,shade,edge,oc,weak
    real,allocatable::vertices(:,:,:)
    light=unit([-.88,.56,-.06])
    associate(rock=>glacier_field(k))
      time=max(0.,t-rock%release)
      fall=sat((time/.422)**1.61)
      rocking=max(0.,time-.418)
      tumble=sin(rocking*16.)*exp(-rocking*4.)
      turn=rock%angle+(.51-rnd(7*k))*.31*fall
      twist=rock%bank+.23*fall*(rnd(k*51)-.5)
      tilt=-.033-1.398*fall-.325*tumble
      st=sin(turn);ct=cos(turn);sw=sin(twist);cw=cos(twist);sn=sin(tilt);cn=cos(tilt)
      basis(:,1)=[ct*cw,sw,-st*cw]
      basis(:,2)=[-sw*ct*cn+st*sn,cw*cn,st*sw*cn+ct*sn]
      basis(:,3)=[ct*sw*sn+st*cn,-cw*sn,-st*sw*sn+ct*cn]
      anchor=[rock%x+.173*fall*(rnd(7*k)-.5),rock%y-.047*fall+.054*tumble,rock%z-.19*fall-.61*rocking]
      do side=1,merge(5,4,rock%release<1.)
        associate(body=>rock%skin(side)%body)
          ni=size(body,2)-1;nj=size(body,3)-1
          allocate(vertices(7,0:ni,0:nj))
          do j=0,nj
            do i=0,ni
              point=anchor+matmul(basis,body(1:3,i,j))
              dn=matmul(basis,body(4:6,i,j))
              a=body(7,i,j);b=body(8,i,j);f=body(9,i,j)
              shade=max(0.,dot_product(light,dn))
              edge=sat(.27+.67*f+.51*a+.72*(b-.55))
              oc=.58+.48*f
              base=mix([.026,.209,.326],[.151,.711,.847],edge)
              frost=[.693,.827,.926]+.147*b
              snow=mix(base,frost,ramp(.05,.931,a+.51*(b-.5)+.19*dn(2)))
              c=snow*(.61+.17*b+.126*dn(2)+.195*a)*oc
              c=c+[.61,.44,.259]*shade*(.17+.73*a)*(.16+.81*f)
              weak=1.-.29*exp(-sq(point(2)/.115))
              if(k<=12)weak=weak*(.69+.26*a)
              c=c*weak
              c=c+[.016,.121,.143]*ramp(.19,.012,abs(point(2)))
              vertices(:,i,j)=vertex(cam,point,c)
            enddo
          enddo
          call sheet(vertices,.true.)
          deallocate(vertices)
        endassociate
      enddo
    endassociate
  endsubroutine
  subroutine glacial_tide(cam,t)
    type(lens),intent(in)::cam
    real,intent(in)::t
    integer::i,j,ii,jj,top
    real::x,y,u,v,d,rad,phase,wave,sy,sx,bump,advect,crest,froth,ring,front
    real::c(3),sky(3),sea(3)
    plane=pic
    do i=1,w
      x=(i-.5)*px
      top=ceiling((cam%hor+cam%f*cam%y/(.89-cam%z))*h)
      do j=top,h
        y=(j-.5)*px
        d=cam%f*cam%y/(y-cam%hor)
        if(d>=dep(i,j))cycle
        u=(x-cam%xoff)*d/cam%f+cam%x
        v=cam%z+d
        rad=sqrt(sq((u-.078)*.76)+sq(v+.925))
        front=(t-.527)*3.44
        ring=rad-front
        phase=ring*39.
        advect=.17*t+.012*sin(7.*u+3.*v)
        bump=fb3(9.*u-3.61*t,29.*v+2.*t)
        wave=fbm(18.*u+2.4*bump,84.*v+4.15*t)+.49*(bump-.5)
        crest=ramp(.0,.09,front)*exp(-sq(.35*ring/.185))*sin(phase+.71*bump)
        wave=wave+.36*crest
        sy=2.*(cam%hor+cam%f*cam%y/(-cam%z)) - y +(.034+.49*max(0.,y-.66))*(wave-.5)
        sx=x+.04*(bump-.5)+.011*crest
        ii=max(1,min(w,nint(sx*h)));jj=max(1,min(top-3,nint(sy*h)))
        sky=plane(:,ii,jj)
        sea=mix([.036,.181,.239],[.051,.373,.435],sat(.42+.72*(wave-.50)+.29*bump))
        c=mix(sea,sky,ramp(.91,.56,y)*.76+.125)
        c=c+[.102,.132,.131]*ramp(.527,.871,wave)
        froth=ramp(.34,.78,bump)*exp(-sq((ring+.071)/.154))*ramp(.0,.12,front)
        c=mix(c,[.75,.87,.946],froth)
        c=c+[.416,.536,.583]*ramp(.813,1.03,wave)
        pic(:,i,j)=c;dep(i,j)=d+.183*(wave-.5)+.078*(bump-.5)
      enddo
    enddo
  endsubroutine
  subroutine surge(cam,t)
    type(lens),intent(in)::cam
    real,intent(in)::t
    real::x,y,z,q,rad,col(3),p(3),s(3),age,rise,hit,tilt,shade
    integer::k,idx
    do k=1,147
      idx=31*k
      hit=.493+.139*rnd(idx+1)+.078*rnd(idx+2)
      age=t-hit
      if(age<0.)cycle
      rise=3.06*age-7.63*age*age
      tilt=rnd(idx+5)-.5
      q=sign(.314,rnd(idx+4)-.5)
      x=.09+q+.794*tilt+age*(2.51*tilt+q)
      z=-.84-.49*rnd(idx+3)-1.12*age
      y=.001+max(0.,rise)*(.25+1.02*rnd(idx+6))
      p=project(cam,x,y,z)
      rad=(.026+.143*sqrt(age)+.031*age+.074*rnd(idx+7))*cam%f/p(3)
      shade=sat(1.-(x+.19)*.33)
      col=mix([.375,.592,.701],[.884,.937,.984],.15+.39*shade+.153*rnd(idx+9))
      call billow(p(1),p(2),rad*.88,rad*1.27,k,tilt*5.+t*tilt*4.,col,[.432,.293,.193],.79*ramp(.0,.04,age)*ramp(.448,.21,age),black,p(3)-.123,.284)
      s=project(cam,x,0.,z)
      call dab(s(1),s(2),rad*1.9,rad*.224,col,.39*ramp(.0,.041,age)*ramp(.55,.26,age),1,p(3)-.173)
    enddo
    do k=1,19940
      idx=k*19
      hit=.496+.156*rnd(idx+1)+.061*rnd(idx+2)
      age=t-hit
      if(age<0.)cycle
      x=.093+1.013*(rnd(idx+4)-.5)+age*(rnd(idx+5)-.54)*3.3
      z=-.868-.448*rnd(idx+3)-age*(.76+2.08*rnd(idx+8))
      y=.013+age*(.68+4.53*rnd(idx+6)**2)-11.73*age*age
      if(y<0..or.z<=cam%z+.09)cycle
      p=project(cam,x,y,z)
      rad=(.00073+.00286*rnd(idx+7)**8)*cam%f/p(3)
      call dab(p(1),p(2),rad,rad*1.4,[1.13,1.2,1.23],.71,2,p(3)-.034)
    enddo
  endsubroutine
  subroutine breach(t)
    real,intent(in)::t
    type(lens)::cam
    real::x,y,xx,cap,dx,q,r,a,u,v,z,light,shade,c(3),p(3)
    integer::i,j,k,idx
    if(.not.allocated(glacier_field))call init_ramparts
    call seed_clouds
    bloom=.139;vignette=.281
    cam=lens(-.24+.31*t,.207+.012*sin(9.*t),-2.71+.098*t,1.24,cx-.119+.132*t,.559-.014*sin(6.*t))
    do i=1,w
      x=(i-.5)*px
      xx=x+.016*t
      cap=.306-.194*fbm(xx*3.5,2.53)-.149*ridge(8.*xx,3.13)-.032*fb3(53.*xx,4.76)-.117*gauss((xx-.21)/.16,0.)
      do j=1,min(h,ceiling(.78*h))
        y=(j-.5)*px
        light=gauss((x-.024)/.715,(y-.113)/.31)
        if(y<cap)then
          q=fbm(5.*xx+1.13*t,26.*y)
          c=mix([.121,.366,.552],[.667,.808,.91],ramp(-.02,.27,y))
          c=c+.134*ramp(.38,.69,q)+light*[.687,.36,.116]
        else
          dx=y-cap
          u=ridge((xx-.76*y)*17.,y*6.)
          v=fbm(xx*87.+u*3.72,y*32.)
          shade=ramp(.22,.452,u+.46*(v-.5))*.69
          c=mix([.271,.371,.492],[.898,.92,.969],shade*ramp(.296,.006,dx))
          c=c+[.25,.112,.009]*light+.134*ramp(.0,.44,dx)
        endif
        pic(:,i,j)=c
      enddo
    enddo
    do k=1,size(glacier_field)
      call draw_berg(cam,k,t)
    enddo
    ! Fracture curtains fall before the large blocks detach.
    do k=1,4260
      idx=7*k
      a=fract(2.14*t+rnd(idx))
      x=-.225+.326*mod(k,3)+.043*mod(k,3)**2+.084*(rnd(idx+1)-.50)+a*a*(rnd(idx+4)-.5)*.127
      z=-.287-.316*a*a-.28*t
      y=1.078+.144*rnd(idx+3)-1.344*a*a
      if(y<0.)cycle
      p=project(cam,x,y,z)
      r=.00047+.00337*rnd(idx+2)**7
      call dab(p(1),p(2),r,1.71*r,[.793,.864,.964],.70*ramp(.60,.31,t)*ramp(.0,.14,a)*(.39+.61*exp(-sq((t-.081*mod(k,3))/.117))),2,p(3))
    enddo
    do k=1,58
      idx=31*k
      a=fract(1.68*t+rnd(idx))
      x=-.225+.326*mod(k,3)+.043*mod(k,3)**2+.118*(rnd(idx+1)-.50)+a*a*(rnd(idx+4)-.5)*.154
      z=-.343-.186*a*a-.22*t
      y=1.016+.145*rnd(idx+3)-1.139*a*a
      if(y<0.)cycle
      p=project(cam,x,y,z)
      r=(.011+.046*a+.014*rnd(idx+2))*cam%f/p(3)
      call billow(p(1),p(2),r,r*2.,k,a*5.,[.693,.785,.894],[.21,.19,.13],.37*ramp(.55,.19,t)*ramp(.0,.21,a)*(.33+.67*exp(-sq((t-.094*mod(k,3))/.109))),black,p(3))
    enddo
    call glacial_tide(cam,t)
    ! Rafts of brash ice occupy the far end of the inlet.
    do k=1,1726
      idx=23*k
      x=(rnd(idx)-.5)*4.61+.074*t
      z=-.043-.897*rnd(idx+1)**2
      y=.001
      p=project(cam,x,y,z)
      r=(.00071+.011*rnd(idx+2)**7)*cam%f/p(3)
      c=[.601,.782,.846]+.25*rnd(idx+3)
      call dab(p(1),p(2),r*1.31,r*.326,c,.69,2,p(3)-.047)
      call dab(p(1)+r*.31,p(2)-r*.19,r*.61,r*.52,c*.91,.84,2,p(3)-.047)
    enddo
    call surge(cam,t)
  endsubroutine
end module
