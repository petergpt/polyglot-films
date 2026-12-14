! Offshore Wind. Dry bowed string voices and a travelling line of breaking water.
program offshore
  use iso_fortran_env, only: int8,int64,real64,error_unit
  use iso_c_binding, only: c_int,c_size_t,c_intptr_t,c_int8_t
  use ieee_arithmetic, only: ieee_is_finite
  implicit none
  integer,parameter :: dp=real64,rate=48000,frames=8*rate
  real(dp),parameter :: dt=1.0_dp/rate,pi=acos(-1.0_dp),tau=2*pi,concert=293.664768_dp
  real(dp),parameter :: preroll=.75_dp,beat=.75_dp
  real(dp),save :: audio(2,0:frames-1)
  integer(int64),save :: seed
  character(12) :: kind
  type resonance
    real(dp) :: b=0, a=0, w=0, x=0, y=0
  end type
  interface
    function push(fd,buf,count) bind(C,name='write') result(used)
      import
      integer(c_int),value :: fd
      integer(c_int8_t),intent(in) :: buf(*)
      integer(c_size_t),value :: count
      integer(c_intptr_t) :: used
    end function
  end interface
  audio=0
  seed=170362
  call get_command_argument(1,kind)
  select case(kind)
  case('music')
    call phrase
    call finish(.762_dp)
  case('note')
    call string(.020_dp,1.50_dp,concert,1._dp,.0_dp,1,0._dp,.79_dp)
    call finish(.716_dp)
  case('world')
    call sea
    call finish(.794_dp)
  case default
    error stop 'Expected music, note or world'
  end select
contains
  real(dp) function rand01()
    seed=mod(48271_int64*seed,2147483647_int64)
    rand01=real(seed,dp)/2147483647._dp
  end function
  real(dp) function noise()
    noise=1.73205080757_dp*(rand01()*2-1)
  end function
  pure real(dp) function smooth(x)
    real(dp),intent(in)::x
    real(dp)::a
    a=min(1._dp,max(0._dp,x))
    smooth=a*a*(3-2*a)
  end function
  pure real(dp) function bump(x)
    real(dp),intent(in)::x
    bump=exp(-x*x)
  end function
  pure function lr(pan) result(pair)
    real(dp),intent(in)::pan
    real(dp)::theta,pair(2)
    theta=(1+max(-1._dp,min(1._dp,pan)))*pi/4
    pair=[cos(theta),sin(theta)]
  end function
  ! Bandpass in transposed form, peak gain one. z^-2 numerator gives DC rejection.
  subroutine tune(r,f,q)
    type(resonance),intent(out)::r
    real(dp),intent(in)::f,q
    real(dp)::u,v
    u=tau*dt*f;v=sin(u)/(2*q)
    r%b=v/(1+v)
    r%a=2*cos(u)/(1+v)
    r%w=(1-v)/(1+v)
    r%x=0;r%y=0
  end subroutine
  pure subroutine step(r,v,z)
    type(resonance),intent(inout)::r
    real(dp),intent(in)::v
    real(dp),intent(out)::z
    z=r%b*v+r%x
    r%x=r%a*z+r%y
    r%y=-r%b*v-r%w*z
  end subroutine
  pure function read_string(buffer,i,lag) result(v)
    real(dp),intent(in)::buffer(0:1023),lag
    integer,intent(in)::i
    real(dp)::v,a
    integer::k
    k=int(lag);a=lag-k
    v=buffer(iand(i-k,1023))*(1-a)+buffer(iand(i-k-1,1023))*a
  end function
  subroutine string(at,duration,freq,level,pan,player,cents,gesture)
    real(dp),intent(in)::at,duration,freq,level,pan,cents,gesture
    integer,intent(in)::player
    integer,parameter:: count=14
    real(dp),parameter:: formants(count)=[102.,176.,232.,283.,367.,479.,548.,697.,893.,1153.,1623.,2352.,3314.,4780.]
    real(dp),parameter:: quality(count)=[7.3,5.1,6.4,7.6,4.8,5.4,6.9,4.6,3.8,4.1,3.6,2.8,3.3,2.1]
    real(dp),parameter:: weights(count)=[1.26,.971,1.49,1.137,1.01,.831,1.16,.731,.57,.633,.56,.87,.629,.211]
    real(dp)::upper(0:1023),lower(0:1023),stringtime,delay,from_nut,from_bridge
    real(dp)::bout(0:127),radiated(2)
    real(dp)::fraction,variant,frequency,pitch,t,contact,pressure,hand,bow,lift,drop
    real(dp)::delta,transmission,speed,down,filtered,tone,scratch,rough,p
    real(dp)::stereo(2),radiation(2,count),out(2),s,z,noise1,noise2,scale
    real(dp)::detail,bodytone,body1,phase,baseenv,pressurevar
    real(dp)::vib,beatphase,vibspeed,accel,body_scale,expression,shift
    integer::i,k,j,offset,last
    type(resonance)::mode(count),rosin,scrape
    bout=0;upper=0;lower=0;filtered=0;rough=0
    stereo=lr(pan)
    select case(player)
    case(1) ! bridge and ribs of the lead cello
      fraction=.1191_dp;body_scale=1;vibspeed=5.27_dp;scale=1
    case(2) ! bass, stopped above the neck
      fraction=.1537_dp;body_scale=.648_dp;vibspeed=4.48_dp;scale=1.039_dp
    case default ! second bass in the back desk
      fraction=.1416_dp;body_scale=.694_dp;vibspeed=4.89_dp;scale=.971_dp
    end select
    variant=rand01()
    beatphase=tau*variant
    do k=1,count
      shift=body_scale*(1+.014_dp*sin(player*2.91_dp+k*5.372_dp))
      call tune(mode(k),formants(k)*shift,quality(k))
      radiation(:,k)=lr(pan+(.064_dp+.013_dp*k)*sin(k*3.93_dp+player*.333_dp))*weights(k)
    end do
    call tune(rosin,2751._dp*body_scale,1.43_dp)
    call tune(scrape,6821._dp*body_scale,1.04_dp)
    phase=0;body1=0;pressurevar=0
    offset=nint(at*rate);last=min(frames-offset-1,nint((duration+1.198_dp)*rate))
    do i=0,last
      j=iand(i,1023)
      t=i*dt;p=min(1._dp,t/duration)
      lift=max(0._dp,t-duration)
      hand=smooth(t/.009_dp)*(1-smooth(lift/.043_dp))
      bow=smooth(t/(.049_dp-.019_dp*gesture))*(1-smooth(lift/.033_dp))
      drop=exp(-lift*merge(5.43_dp,9.61_dp,duration>1.22_dp))
      expression=(.86_dp+.167_dp*sin(pi*p)+.156_dp*(p-.51_dp)*gesture)
      if(duration>1.28_dp)expression=expression*(1-.338_dp*smooth((p-.63_dp)/.38_dp))
      vib=sin(beatphase+tau*(vibspeed*t+.157_dp*t*t)+.273_dp*sin(11.7_dp*t))
      pitch=cents+(8.9_dp+8.71_dp*gesture)*vib*smooth(t/.196_dp)
      pitch=pitch-9.8_dp*exp(-t*34.3_dp)+.72_dp*sin(19.273_dp*t+beatphase)
      if(kind=="note")pitch=pitch*.461_dp
      frequency=freq*exp(pitch*log(2._dp)/1200)
      stringtime=rate/frequency
      ! Each travelling wave returns to the bow once. Correct for the
      ! fractional sample of phase delay in the one-pole bridge loss.
      delay=fraction*stringtime
      from_nut=-.99972_dp*read_string(upper,i,stringtime-delay)
      down=read_string(lower,i,delay-.59_dp)
      filtered=.631_dp*down+.369_dp*filtered
      from_bridge=-.9967_dp*filtered
      noise1=noise()
      call step(rosin,noise1,scratch)
      call step(scrape,noise1,noise2)
      rough=.953_dp*rough+.047_dp*noise1
      pressure=(3.43_dp-.392_dp*gesture+.236_dp*p+.112_dp*vib)*scale
      if(freq<159._dp)pressure=pressure*(1.041_dp+.061_dp*smooth(t/.173_dp))
      accel=.036_dp*exp(-t*33.7_dp)
      speed=(.146_dp+.024_dp*gesture)*bow*expression+accel*hand
      speed=speed*(1+.013_dp*rough+.004_dp*scratch)
      delta=speed-from_bridge-from_nut
      transmission=min(1._dp,(.743_dp+pressure*abs(delta))**(-4))
      contact=delta*transmission*hand
      upper(j)=from_bridge+contact
      lower(j)=from_nut+contact
      ! The bridge radiates into a set of independent wooden body modes.
      pressurevar=.99927_dp*pressurevar+.0382_dp*noise1
      phase=phase+tau*dt*frequency
      baseenv=bow*expression*(.159_dp+.432_dp*(1-smooth((freq-155._dp)/44._dp)))
      ! A short, coherent fundamental in the bridge's first attack,
      ! before the multiple slip events have settled into one period.
      bodytone=baseenv*(sin(phase)+.174_dp*sin(2*phase-.11_dp)+.073_dp*sin(3*phase-.47_dp))
      body1=.791_dp*body1+.209_dp*down
      detail=down-body1
      tone=.961_dp*down+.127_dp*filtered+.397_dp*detail+bodytone*exp(-4.716_dp*t)
      tone=tone*(1+.021_dp*pressurevar+.013_dp*rough)
      out=stereo*.173_dp*tone
      do k=1,count
        call step(mode(k),tone,z)
        out=out+radiation(:,k)*z
      end do
      s=hand*(.0141_dp+.0327_dp*exp(-t*23.1_dp))*(1+.411_dp*gesture)
      out=out+stereo*s*(scratch+.551_dp*noise2)
      ! Different transit times for sound radiated from the two bouts
      ! of the instrument. The strongest path is still the near bridge.
      bout(iand(i,127))=sum(out)*.5_dp
      radiated(1)=bout(iand(i-23-7*player,127))-.47_dp*bout(iand(i-51-12*player,127))
      radiated(2)=bout(iand(i-34-9*player,127))-.47_dp*bout(iand(i-66-11*player,127))
      out=out+.219_dp*radiated
      if(duration>1.29_dp)out=out*(1-.371_dp*smooth((p-.717_dp)/.307_dp))
      audio(:,offset+i)=audio(:,offset+i)+level*drop*out
    end do
  end subroutine
  subroutine phrase
    real(dp),parameter:: times(5)=[0._dp,1.5_dp,2._dp,3.5_dp,4._dp]
    real(dp),parameter:: pitch(5)=[concert*.5_dp,220._dp,329.627557_dp,349.228231_dp,concert]
    real(dp),parameter:: span(5)=[1.111_dp,.362_dp,1.114_dp,.366_dp,1.413_dp]
    real(dp),parameter:: volume(5)=[.674_dp,.701_dp,.894_dp,.961_dp,1.02_dp]
    real(dp),parameter:: drive(5)=[.31_dp,.63_dp,.77_dp,.94_dp,.71_dp]
    integer::k
    real(dp)::on
    do k=1,5
      on=preroll+beat*times(k)
      call string(on,span(k),pitch(k),volume(k),.137_dp,1,0._dp,drive(k))
      if(k<=2)then
        call string(on+.0041_dp,span(k)-.011_dp,pitch(k),.47_dp,-.37_dp,2,-3.7_dp,drive(k))
        call string(on+.0093_dp,span(k)-.025_dp,pitch(k),.397_dp,.323_dp,3,4.6_dp,drive(k))
      else if(k==5)then
        call string(on+.007_dp,span(k)-.136_dp,.5_dp*pitch(k),.427_dp,-.236_dp,2,-2.7_dp,.53_dp)
      endif
    end do
  end subroutine
  ! Local turbulence packet. Each scale is excited independently, with
  ! a short asymmetric attack and a breakup rate proportional to its size.
  subroutine eddy(at,attack,decay,center,res,pan,level,flutter)
    real(dp),intent(in)::at,attack,decay,center,res,pan,level,flutter
    type(resonance)::r,v
    real(dp)::stereo(2),color,e,g,breath,y,z,coarse,fine,t
    integer::i,j,last,offset
    offset=nint((preroll+at)*rate)
    last=min(frames-offset-1,nint((attack+6.23_dp*decay)*rate))
    call tune(r,center,res)
    call tune(v,min(14200._dp,center*1.316_dp),res*.731_dp)
    stereo=lr(pan)*level
    coarse=0;fine=0
    do i=0,last
      t=i*dt
      e=smooth(t/attack)*exp(-max(0._dp,t-attack)/decay)
      breath=noise()
      call step(r,breath,y)
      call step(v,y,z)
      coarse=.99932_dp*coarse+.03687_dp*breath
      fine=.99493_dp*fine+.10051_dp*breath
      g=1+flutter*tanh(.631_dp*coarse+.243_dp*fine)
      color=(.673_dp*y+.537_dp*z)/sqrt(r%b)
      j=offset+i
      if(j>=0)audio(:,j)=audio(:,j)+stereo*(color*e*g)
    end do
  end subroutine
  ! An entrained air pocket rings upward as its mouth pinches closed.
  subroutine bubble(at,level,freq,pan,life,rise)
    real(dp),intent(in)::at,level,freq,pan,life,rise
    integer::i,j,last,offset
    real(dp)::stereo(2),w,x,env,t,phase,angle
    offset=nint((preroll+at)*rate)
    last=min(frames-offset-1,nint(5.97_dp*life*rate))
    stereo=lr(pan)*level
    angle=tau*freq*dt;phase=0
    do i=0,last
      t=i*dt/life
      w=angle*(1+rise*(1-exp(-t*1.881_dp)))
      phase=phase+w
      env=smooth(t*5.44_dp)*exp(-t)
      x=sin(phase)+.143_dp*sin(phase*1.771_dp)*exp(-t*1.87_dp)
      j=offset+i
      if(j>=0)audio(:,j)=audio(:,j)+stereo*(env*x)
    end do
  end subroutine
  pure function impact(x) result(s)
    real(dp),intent(in)::x
    real(dp)::s
    ! Match the travelling phase in the surf surface, offset to the
    ! instant when the overhanging sheet starts to hit the trough.
    s=6*(.438_dp+.232_dp+.345_dp*x-.017_dp*sin(5.63_dp*x))
  end function
  subroutine barrel
    integer::i
    real(dp)::t,crest,drain,hold,fold,air,band,noise1,body,noise2,z,sub,pan,freq
    real(dp)::prev,next,state,pressure,feed,near,rip
    type(resonance)::deep,wind,throat
    call tune(deep,74._dp,.842_dp)
    call tune(wind,471._dp,.706_dp)
    call tune(throat,138._dp,1.32_dp)
    state=0;prev=0;next=0
    do i=0,frames-1
      t=i*dt-preroll
      crest=smooth((t+.181_dp)/2.871_dp)
      drain=smooth((t-3.421_dp)/2.37_dp)
      hold=.119_dp+.746_dp*crest-.438_dp*drain
      fold=smooth((t-.283_dp)/3.83_dp)
      noise1=noise()
      noise2=noise()
      call step(deep,noise1,sub)
      call step(wind,noise2,air)
      call step(throat,noise2,z)
      state=.99974_dp*state+.0228_dp*noise1
      rip=.29_dp*tanh(.61_dp*state)
      ! Moving cavity resonance of the rolling lip. It deepens and opens out
      ! as the cylinder folds over the near side of the picture.
      freq=243._dp-163._dp*fold+24._dp*sin(t*2.73_dp)+11._dp*rip
      band=2*sin(pi*dt*freq)
      feed=.536_dp+.326_dp*drain
      prev=prev+band*next
      next=next+band*(noise1-prev-feed*next)
      pressure=prev*sqrt(2*feed/band)
      body=.324_dp*sub/sqrt(deep%b)+.117_dp*z/sqrt(throat%b)+.297_dp*pressure
      body=body*(1+rip)*hold
      pan=-.43_dp+.873_dp*smooth((t-1.464_dp)/4.356_dp)
      near=air/sqrt(wind%b)*(.062_dp+.051_dp*crest+.045_dp*fold)
      audio(:,i)=audio(:,i)+(lr(pan*.471_dp)*body+lr(pan)*near)* &
        smooth((t+.73_dp)/.817_dp)*(1-smooth((t-5.71_dp)/1.386_dp))
    end do
  end subroutine
  subroutine whoomp(at,pan,amount,diameter)
    ! Oscillation of a compressed pocket of air. The pulse drops in
    ! frequency as the wall bursts, so it reads as a slap, not a drum note.
    real(dp),intent(in)::at,pan,amount,diameter
    integer::i,j,last
    real(dp)::f,phase,t,c,v,env,vary
    real(dp)::stereo(2)
    type(resonance)::splash
    call tune(splash,192._dp/diameter,.611_dp)
    phase=0;vary=0
    stereo=lr(pan)
    last=nint(.494_dp*rate)
    do i=0,last
      t=i*dt
      vary=.992_dp*vary+.126_dp*noise()
      f=(33._dp+101._dp*exp(-t*53._dp)+11._dp*exp(-t*11._dp))/diameter
      phase=phase+f*dt*tau*(1+.104_dp*vary)
      env=exp(-t*19.43_dp)*smooth(t/.0038_dp)
      call step(splash,noise(),v)
      c=.718_dp*sin(phase)+.19_dp*sin(1.731_dp*phase-.713_dp)
      c=c+.376_dp*v/sqrt(splash%b)
      j=i+nint((preroll+at)*rate)
      if(j>=0.and.j<frames)audio(:,j)=audio(:,j)+stereo*(amount*env*c)
    end do
  end subroutine
  subroutine lap(at,pan,level)
    ! Wet splatter nearby, with a low body and several delayed bubbles.
    real(dp),intent(in)::at,pan,level
    real(dp)::freq,size1,delay,duration,r,a
    integer::k
    call eddy(at,.0061_dp,.041_dp,317._dp,.864_dp,pan,.137_dp*level,.873_dp)
    call eddy(at+.011_dp,.018_dp,.103_dp,1367._dp,.94_dp,pan,.071_dp*level,1._dp)
    do k=1,73
      r=rand01();delay=.162_dp*r*r
      a=rand01()
      freq=281._dp*exp(2.136_dp*a)
      duration=(.0058_dp+.0037_dp*r)*sqrt(864._dp/freq)
      size1=(.041_dp+.166_dp*rand01()**3)*level*exp(-delay*9.39_dp)
      call bubble(at+delay,size1,freq,pan+.117_dp*(a-.5_dp),duration,.13_dp+.18_dp*r)
    end do
  end subroutine
  subroutine sea
    integer::k
    real(dp)::t,at,pan,drift,f,level,x,life,rise
    real(dp),parameter:: hit(6)=[1.844_dp,2.397_dp,3.202_dp,3.887_dp,4.393_dp,5.117_dp]
    real(dp),parameter:: mass(6)=[.271_dp,.381_dp,.641_dp,1._dp,.914_dp,.647_dp]
    real(dp),parameter:: pos(6)=[-.751_dp,-.536_dp,-.361_dp,-.139_dp,.148_dp,.475_dp]
    call barrel
    ! Trough chop and capillary fizz already moving in front of the lens.
    do k=1,67
      at=-.316_dp+rand01()*6.14_dp
      pan=rand01()*1.831_dp-.916_dp
      life=.091_dp+.283_dp*rand01()
      level=(.027_dp+.066_dp*rand01())*(1-.343_dp*smooth((at-2.2_dp)/1.91_dp))
      f=213._dp+1167._dp*rand01()**1.7_dp
      call eddy(at,.026_dp+.37_dp*life,life,f,.971_dp,pan,level,.869_dp)
      call eddy(at+.021_dp,.041_dp,.761_dp*life,2.63_dp*f,.871_dp,pan,level*.571_dp,.92_dp)
    end do
    ! Offshore wind pulls spray left from the lip before it reaches the sea.
    do k=1,59
      t=k/59._dp
      at=-.247_dp+3.681_dp*t+.172_dp*rand01()
      pan=-.893_dp+1.057_dp*t+.231_dp*(rand01()-.5_dp)
      life=.083_dp+.243_dp*rand01()
      level=(.049_dp+.066_dp*rand01())*(.316_dp+.817_dp*t)
      f=991._dp+2846._dp*rand01()
      call eddy(at,.19_dp,life,f,1.34_dp,pan,level,.713_dp)
      call eddy(at+.098_dp,.121_dp,life*.716_dp,1.89_dp*f,1.17_dp,pan-.094_dp,level*.349_dp,.87_dp)
    end do
    ! Collapsing sections of the lip compress air in the barrel. Low thuds
    ! precede a midrange slap and a much more diffuse cloud of droplets.
    do k=1,6
      at=hit(k);level=mass(k);pan=pos(k)
      f=87._dp-39._dp*level
      call whoomp(at,pan*.57_dp,level*1.12_dp,.819_dp+.171_dp*level)
      call whoomp(at+.029_dp,pan,.691_dp*level,.763_dp+.36_dp*level)
      call eddy(at-.128_dp,.174_dp,.297_dp,f,1.267_dp,pan*.61_dp,.657_dp*level,.319_dp)
      call eddy(at-.023_dp,.057_dp,.181_dp,f*2.781_dp,1.174_dp,pan*.871_dp,.423_dp*level,.431_dp)
      call eddy(at-.007_dp,.044_dp,.091_dp,436._dp,1.147_dp,pan,.349_dp*level,.457_dp)
      call eddy(at+.019_dp,.082_dp,.319_dp,1343._dp,.777_dp,pan,.264_dp*level,.731_dp)
      call eddy(at+.041_dp,.191_dp,.638_dp,3317._dp,.961_dp,pan*.671_dp,.164_dp*level,.617_dp)
    end do
    ! A travelling, porous front with lopsided bursts. Foam lingers where
    ! each section struck while the sharp contact moves off to the right.
    do k=1,113
      x=-1.161_dp+2.045_dp*(k-.5_dp)/113
      at=impact(x)+.116_dp*(rand01()-.5_dp)
      pan=.734_dp*x+.381_dp*(rand01()-.521_dp)
      level=(.317_dp+.613_dp*bump((x-.114_dp)/.827_dp))*(.591_dp+.611_dp*rand01())
      life=.131_dp+.317_dp*rand01()
      f=113._dp+193._dp*rand01()
      call eddy(at-.059_dp,.103_dp,life*.79_dp,f,.846_dp,pan*.791_dp,.136_dp*level,.73_dp)
      call eddy(at,.051_dp,life,f*3.119_dp,.891_dp,pan,.087_dp*level,.937_dp)
      call eddy(at+.053_dp,.149_dp,life*1.38_dp,f*9.381_dp,.834_dp,pan,.062_dp*level,.841_dp)
      drift=rand01()*.713_dp-.344_dp
      call eddy(at+.079_dp,.251_dp,life*1.743_dp,4831._dp,.993_dp,pan*.41_dp+drift,.061_dp*level,.717_dp)
    end do
    ! A few nearby catches of water, then thousands of smaller torn bubbles.
    do k=1,13941
      x=rand01()*2.13_dp-1.141_dp
      if(k<=1381)then
        at=rand01()*5.93_dp
        pan=rand01()*1.81_dp-.923_dp
        level=.026_dp*rand01()**2
      else
        at=impact(x)+.773_dp*rand01()**1.427_dp
        if(at>6.01_dp)cycle
        pan=x*.561_dp+.736_dp*(rand01()-.5_dp)
        level=.176_dp*rand01()**2*(.616_dp+.521_dp*bump(x))
      endif
      f=283._dp*exp(rand01()*3.11_dp)
      life=(.00221_dp+.0031_dp*rand01())*sqrt(1916._dp/f)
      rise=.051_dp+.174_dp*rand01()
      call bubble(at,level,f,pan,life,rise)
    end do
    do k=1,26
      at=.203_dp+1.391_dp*rand01()
      f=324._dp+921._dp*rand01()
      pan=rand01()*1.73_dp-.859_dp
      level=.091_dp+.093_dp*rand01()
      call bubble(at,level,f,pan,.0137_dp,.241_dp)
    end do
    call lap(.173_dp,.613_dp,.726_dp)
    call lap(.414_dp,.177_dp,.817_dp)
    call lap(.756_dp,-.463_dp,.953_dp)
    call lap(1.274_dp,.814_dp,.721_dp)
    call lap(2.136_dp,-.611_dp,1.17_dp)
    call lap(3.346_dp,-.33_dp,1.04_dp)
    call lap(3.931_dp,-.463_dp,1.39_dp)
    call lap(4.261_dp,.216_dp,1.37_dp)
    call lap(4.53_dp,-.677_dp,1.851_dp)
    call lap(4.93_dp,.621_dp,1.79_dp)
    call lap(5.436_dp,-.191_dp,1.94_dp)
    call lap(5.732_dp,.369_dp,1.576_dp)
    do k=1,51
      at=3.941_dp+rand01()*1.91_dp
      pan=rand01()*1.914_dp-.971_dp
      level=.037_dp+.077_dp*rand01()
      call eddy(at,.137_dp,.417_dp,268._dp,.813_dp,pan,.736_dp*level,.96_dp)
      call eddy(at+.017_dp,.11_dp,.236_dp,4971._dp,.951_dp,pan,.673_dp*level,.838_dp)
    end do
  end subroutine
  subroutine finish(target)
    real(dp),intent(in)::target
    real(dp)::x(2),y(2),v(2),hp,maxvol,gain,t,fade,mid,side,peak
    integer(int8),allocatable::raw(:)
    integer(c_intptr_t)::k,len,amount
    integer::i,j,b,m
    if(.not.all(ieee_is_finite(audio)))error stop 'Non-finite sample'
    x=0;y=0
    hp=exp(-tau*14.6_dp*dt)
    do i=0,frames-1
      t=i*dt
      v=audio(:,i)
      y=v-x+hp*y
      x=v
      fade=smooth(t/.014_dp)*smooth(((frames-i-1)*dt)/.18_dp)
      audio(:,i)=y*fade
    end do
    if(kind=="world")then
      peak=maxval(abs(audio))
      ! The soft knee tames the occasional coincident crests. Follow it
      ! with a second DC blocker because it is a nonlinear process.
      x=0;y=0;hp=exp(-tau*9.53_dp*dt)
      do i=0,frames-1
        mid=.5_dp*(audio(1,i)+audio(2,i))
        side=.627_dp*(audio(1,i)-audio(2,i))
        v=tanh((mid+[side,-side])*(1.496_dp/peak))
        y=v-x+hp*y
        x=v
        audio(:,i)=y*smooth((frames-i-1)*dt/.163_dp)
      end do
    endif
    maxvol=maxval(abs(audio))
    if(maxvol<1.e-9_dp)error stop 'Empty performance'
    gain=target/maxvol
    len=frames*4;allocate(raw(len))
    m=0
    do i=0,frames-1
      do j=1,2
        b=nint(audio(j,i)*gain*32767)
        raw(m+1)=int(ibits(b,0,8)-merge(256,0,btest(b,7)),int8)
        raw(m+2)=int(ibits(b,8,8)-merge(256,0,btest(b,15)),int8)
        m=m+2
      end do
    end do
    k=0
    do while(k<len)
      amount=push(1,raw(k+1),len-k)
      if(amount<=0)error stop 'PCM write failed'
      k=k+amount
    end do
  end subroutine
end program
