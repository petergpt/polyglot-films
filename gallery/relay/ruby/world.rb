# frozen_string_literal: true
# The physical sea and the little stones from which it is assembled.
class Sea
  # The near animal advances 1,780 * 1.18 design units per 143 film frames.
  # Project the same trajectory into the stereo field. The rear two enter
  # the picture later and travel a smaller acoustic arc, like their images.
  def track(t,delay=0.0,offset=0)
    x=6+1780*(0.171+1.18*t*24/143-delay)+offset
    ((x-800)/1012.0).clamp(-0.78,0.78)
  end

  def world
    tide
    # The leading animal is already breaching as we arrive. A little water
    # is left hanging at each exit. Its re-entry is beyond the right edge.
    spray(0.007,0.87,-0.71,-0.35,0.85)
    spray(0.97,0.67,-0.78,-0.5,0.41)
    spray(2.30,0.92,-0.74,-0.34,0.64)
    spray(3.76,0.43,-0.66,-0.45,0.32)
    spray(4.10,1.18,0.82,0.64,0.97)
    spray(4.88,0.83,-0.75,-0.44,0.51)
    spray(5.76,0.61,0.79,0.64,0.23)
    tesserae
    # Fragments converge in pitch and timing into two calls as they cross
    # the gilt disc. A distant last animal only squeaks above a wave.
    whistle(1.33,0.58,0.0,0.049,1.0)
    whistle(1.99,0.145,0.0,0.031,1.19)
    whistle(4.38,0.46,0.59,0.035,1.08)
    whistle(5.37,0.197,1.014,0.023,1.34)
  end

  def tide
    # Four moving rows of curls, different on each shore of the stereo image.
    # A broad low wash supports short, brighter crests of breaking foam.
    [-1,1].each do |side|
      l,r=place(side*0.69)
      deep=green=wash=surface=0.0
      i=0
      while i<LENGTH
        if (i%48)==0
          t=(i-PICTURE).to_f/RATE
          front=0.5+0.5*cos(12*t*24/143+2.46-0.67*side)
          foam=0.5+0.5*cos(9*t*24/143+0.82+side)
          level=ease((t+0.58)/1.19)*ease((7.25-t)/1.42)
          curl=level*(0.19+0.34*front*front+0.23*foam)
        end
        air=noise
        deep+=0.0031*(air-deep)
        green+=0.024*(air-green)
        wash+=0.118*(air-wash)
        surface+=0.42*(air-surface)
        q=((green-deep)*0.47+(wash-green)*0.11)*level*0.32+(surface-wash)*0.087*curl
        @left[i]+=q*l
        @right[i]+=q*r
        i+=1
      end
    end
  end

  def spray(t,duration,from,to,weight)
    # A deep hollow displacement and then light airborne drops. Turbulent
    # noise passes through independent filters as the aperture collapses.
    first=PICTURE+(t*RATE).round
    n=(duration*RATE).round
    i=0
    a=b=c=d=0.0
    attack=0.0
    bubble=0.0
    velocity=exp(-11.0/n)
    compression=1.0
    while i<n
      if i%32==0
        u=i.to_f/n
        rise=ease(u/0.083)
        sweep=ease([1,u*1.51].min)
        bass=rise*(1-u)**6
        mist=rise*(1-u)**1.82
        aperture=0.14+0.43*(1-u)
        l,r=place(from+(to-from)*sweep)
      end
      x=noise
      a+=0.006*(x-a)
      b+=0.052*(x-b)
      c+=0.16*(x-c)
      d+=aperture*(x-d)
      attack=0.58*attack+0.42*(b-a)
      bubble+=RAD*(74+128*compression+15*attack)
      compression*=velocity
      hollow=sin(bubble)*compression*0.122*rise
      q=(1.17*attack*bass+((c-b)*0.292+(d-c)*0.14)*mist+hollow)*weight
      @left[first+i]+=q*l
      @right[first+i]+=q*r
      i+=1
    end
    # Low gulp just under the surface. Smaller bubbles ring higher as they
    # contract. Each bubble gets its own release time and geometric position.
    (29+34*weight).to_i.times do |j|
      u=@rng.rand**1.71
      pan=from+(to-from)*u+0.15*noise
      f=171+2024*@rng.rand**2
      size=0.017+0.077*(1-u)*@rng.rand
      gain=weight*(0.026+0.063*@rng.rand)*(1-0.55*u)*(300/f)**0.38
      drop(t+duration*(0.024+0.93*u),pan.clamp(-0.97,0.97),f,size,gain)
    end
  end

  def drop(t,pan,f,duration,weight)
    first=PICTURE+(t*RATE).round
    l,r=place(pan)
    n=(RATE*duration).round
    omega=f*RAD
    accel=(0.37+0.72*@rng.rand)*omega/n
    phase=0.0
    fall=exp(-5.93/n)
    v=weight
    j=0
    while j<n
      phase+=omega
      omega+=accel
      q=sin(phase)*v*[1,j*0.016].min
      @left[first+j]+=q*l
      @right[first+j]+=q*r
      v*=fall
      j+=1
    end
  end

  def crest(u,lag=0)
    return 1511+578*sin(2.61*u+0.53)+271*sin(9.75*u-2.19)+68*sin(47*u) if lag==0.59
    return 1071+587*u+151*sin(14.1*u) if lag>1
    1307+921*sin(3.25*u-0.23)+367*sin(u*9.16)+52*sin(32*u)
  end

  def tesserae
    # Exactly one thousand small stone strikes. Farther from the two
    # crests they scatter in pitch. At the crests they approach a whistle.
    1000.times do |i|
      lag=i<551 ? 0 : i<848 ? 0.59 : 1.014
      if lag==0
        t=0.016+5.54*@rng.rand
        u=(t-1.33)/0.58
        weight=0.83
      elsif lag==0.59
        t=2.26+3.74*@rng.rand
        u=(t-4.38)/0.46
        weight=0.63
      else
        t=4.89+1.11*@rng.rand
        u=(t-5.37)/0.197
        weight=0.44
      end
      # At the crest the loose clicks gather into a short accelerando.
      gather=(i<13 || (551...564).cover?(i))
      if gather
        phase=(i<13 ? i : i-551)/12.0
        t=(i<13 ? 0.91 : 3.96)+0.41*(2*phase-phase*phase)
        u=-0.64+0.61*phase
      end
      k=lag==0 ? 1.04 : lag==0.59 ? 0.76 : 0.51
      join=1-ease((u-0.51).abs/0.81)
      pan=track(t,lag,(-295+413*noise*(1-join))*k)*(0.87+0.13*k)
      focus=lag==0 ? 1.0 : lag==0.59 ? 1.08 : 1.34
      f=(804+3063*@rng.rand**1.18)*(1-join)+crest(u,lag)*focus*join
      force=weight*(0.017+0.056*@rng.rand**2)*(1-0.23*join)
      seconds=0.009+0.044*@rng.rand+0.018*join
      if gather
        force=0.11*weight
        f=1393+671*phase+45*noise
        seconds=0.021
      elsif i%19==0
        force=0.167*weight
        seconds+=0.051
      else
        force*=0.76
      end
      strike(t,pan,f,force,seconds)
    end
  end

  def strike(t,pan,f,force,seconds)
    first=PICTURE+(t*RATE).round
    l,r=place(pan)
    n=(RATE*seconds).round
    mode=f*RAD
    edge=mode*(1.61+0.16*noise)
    high=mode*(2.66+0.18*noise)
    drop=exp(-6.3/n)
    v=force
    i=0
    while i<n
      q=v*(sin(mode*i)+0.49*sin(edge*i)+0.23*sin(high*i))*[1,i*0.08].min
      @left[first+i]+=q*l
      @right[first+i]+=q*r
      v*=drop
      i+=1
    end
  end

  def whistle(t,duration,lag,level,ratio)
    first=PICTURE+(t*RATE).round
    n=(duration*RATE).round
    phase=0
    i=0
    while i<n
      u=i.to_f/n
      phase+=crest(u,lag)*ratio*RAD
      envelope=ease(u/0.21)*ease((1-u)/0.45)*(0.76+0.18*cos(9*u)+0.07*sin(41*u))
      tone=level*envelope*(sin(phase)+0.16*sin(2*phase+u*5.12))
      l,r=place(track(t+u*duration,lag,-135))
      @left[first+i]+=tone*l
      @right[first+i]+=tone*r
      i+=1
    end
  end
end
