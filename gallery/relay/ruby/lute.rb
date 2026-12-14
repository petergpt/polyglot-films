# frozen_string_literal: true
# A short, round-backed lute. The pick crosses both strings of a course
# before the bridge drives the common wooden shell.
class Sea
  # Entries are beats, equal-tempered displacement in semitones from D4,
  # duration of finger contact, and individual right-hand strokes.
  # Offsets inside a phrase are in beats, paired with pick velocities.
  PHRASES=[
    [0,   -4,1.56,[[0,1.0],[0.84,0.43],[1.004,0.47],[1.154,0.52],[1.28,0.61],[1.397,0.73]]],
    [1.5,  3,0.61,[[0,0.88],[0.242,0.56],[0.385,0.64]]],
    [2,   10,1.49,[[0,0.94],[0.116,0.77],[0.235,0.71],[0.355,0.67],[0.478,0.64],[0.607,0.52],
                    [0.757,0.46],[1.07,0.41],[1.189,0.56],[1.295,0.65],[1.4,0.77]]],
    [3.5, 12,0.54,[[0,1.0],[0.108,0.71],[0.227,0.58],[0.37,0.42]]],
    [4,    5,1.08,[[0,0.9],[0.508,0.52],[0.658,0.57],[0.783,0.62],[0.902,0.71]]],
    [5,   12,1.38,[[0,1.0],[0.111,0.68],[0.226,0.64],[0.348,0.68],[0.46,0.73],[0.564,0.72],
                    [0.671,0.65],[0.783,0.62],[0.906,0.52],[1.046,0.44]]],
    [6.5, 10,3.10,[[0,0.91],[0.119,0.62],[0.247,0.54],[0.379,0.49],[0.526,0.45],[0.714,0.34]]]
  ].freeze
  D4=293.664768
  def lute(note)
    @bridge=Array.new(LENGTH,0.0)
    @resonance_end=0
    phrases=note ? [[0,0,10,[[0,1.0]]]] : PHRASES
    phrases.each_with_index do |(beat,pitch,duration,strokes),j|
      first=note ? 960 : PICTURE+(beat*BEAT).round
      mute=first+(duration*BEAT).round
      freq=D4*2.0**(pitch/12.0)
      hits=strokes.map.with_index do |(offset,velocity),k|
        direction=(k+j).even? ? 1 : -1
        pos=0.193+0.035*sin(0.81*k+2.9*j)+0.013*noise
        [first+(offset*BEAT).round,velocity,direction,pos]
      end
      [-1,1].each{|side|course(freq,side,hits,mute,note)}
    end
    soundboard
  end

  def course(f,side,hits,mute,note)
    # The delay line describes one round trip from nut to bridge and back.
    # A symmetric three-tap filter removes a little treble at each reflection.
    # Its single-sample phase lag is subtracted from the length below. A
    # fractional all-pass accounts for tuning between integer delay lengths.
    cents=side*(note ? 2.55 : 4.8)
    pitch=f*2.0**(cents/1200.0)
    period=RATE/pitch
    length=period.floor-1
    rope=Array.new(length,0.0)
    tension=period-length-1
    decay=exp(-1.0/(pitch*(side<0 ? 0.619 : 0.472)))
    loss=side<0 ? 0.135 : 0.235
    x1=x2=prev=reflect=0.0
    cursor=0
    pan=(0.116*log2(f/D4)+side*0.301).clamp(-0.46,0.46)
    l,r=place(pan)
    g=side<0 ? 1.0 : 0.78
    # Two releases of the same pick are separated by a few milliseconds.
    # Reverse the crossing order and string displacement on the upstroke.
    hits=hits.map do |time,strength,direction,pos|
      after=side==direction
      offset=after ? (period*(1.02+0.117*noise)).round : 0
      [time+offset,strength*(after ? 0.872 : 1.0),direction,pos+(after ? 0.039 : 0)]
    end
    i=hits.first[0]
    e=[mute+4288,hits.last.first+(side<0 ? 3.83 : 3.16)*RATE,LENGTH].min.to_i
    end_mute=[mute,e-3888].min
    @resonance_end=[@resonance_end,[LENGTH,e+12108].min].max
    stroke=0
    pick=0.0
    wood=0.0
    edge=0.0
    motion=0.0
    snap=0.0
    until_pick=hits.first[0]
    pos=1.0
    velocity=base=0.0
    start=i
    previous_noise=0.0
    # The tiny tension excess immediately after release settles over 25 ms.
    extra=0.0
    af=0.0
    first=i
    while i<e
      if i==until_pick
        _,velocity,direction,pos=hits[stroke]
        base=velocity*direction*g
        start=i
        extra=velocity*0.004
        motion=1.0
        snap=1.0
        stroke+=1
        until_pick=stroke<hits.size ? hits[stroke][0] : LENGTH+5000
      end
      age=i-start
      if (i-first)%16==0 || age==0
        # Vibrato is a very small left-hand rocking motion on the long notes.
        wobble=note ? 0 : 0.00161*sin(5.17*RAD*(i-first))*ease((i-first)/9300.0)
        frac=[tension-period*(extra+wobble),0.012].max
        af=(1-frac)/(1+frac)
      end
      extra*=0.9988
      motion*=0.99930
      snap*=0.996
      x=rope[cursor]
      wave=x1+loss*(0.5*(x2+x)-x1)
      x2=x1
      x1=x
      reflect=prev+af*(wave-reflect)
      prev=wave
      # The finger arrests the old vibration just before the next stroke.
      absorb=until_pick-i<length*1.8 ? 0.51 : 1.0
      excitation=0.0
      if age<period
        # A triangular deflection sends two opposed force steps to the bridge.
        # The finite width of the pick rounds each edge.
        phase=age/period
        edge_width=0.047+(1-velocity)*0.039
        pulse=phase<pos ? 1.0 : 0.0
        if phase<edge_width
          pulse=ease(phase/edge_width)
        elsif phase>pos-edge_width && phase<pos+edge_width
          pulse=ease((pos+edge_width-phase)/(2*edge_width))
        end
        wood=wood*0.51+noise*0.49
        excitation=base*(pulse-pos+0.5*edge_width+wood*0.131)
      end
      rope[cursor]=reflect*decay*absorb+excitation
      cursor+=1
      cursor=0 if cursor==length
      # A short scrape and the change in pick pressure excite the shell
      # during contact. They die away well before the transverse motion.
      if age<2664
        n=noise
        previous_noise=0.72*previous_noise+0.28*n
        edge+=0.168*(previous_noise-edge)
        weight=(1.0-snap)*(0.31*motion*motion*motion+1.36*snap)
        pick=base*(previous_noise-edge)*weight
      else
        pick=0.0
      end
      silence=i<end_mute ? 1 : ease((e-i).to_f/(e-end_mute))
      q=(x*(0.48+0.74*motion)+pick*0.96)*silence
      @bridge[i]+=q
      @left[i]+=q*l*0.26
      @right[i]+=q*r*0.26
      i+=1
    end
  end

  def soundboard
    # Coupled air, top and rib resonances. Short ring times keep the many
    # small attacks articulate. Mode gain and position depend on the plate.
    [[221,5.4,0.67,-0.11],[313,5.6,0.96,0.12],[462,7.3,0.77,-0.06],
     [631,6.4,0.76,0.10],[856,9.0,0.69,-0.19],[1102,7.3,0.74,0.15],
     [1626,8.4,0.55,0.28],[2138,9.9,0.54,-0.21],[3032,7.1,0.29,0.17],
     [4027,8.9,0.18,-0.16]].each do |freq,q,amp,pan|
      radius=exp(-PI*freq/(q*RATE))
      c=2*radius*cos(RAD*freq)
      s=radius*radius
      gain=(1-radius)*amp
      l,r=place(pan)
      a=b=0.0
      old=older=0.0
      i=0
      while i<@resonance_end
        input=@bridge[i]
        u=(input-older)*gain+c*a-s*b
        older=old
        old=input
        b=a
        a=u
        @left[i]+=l*u
        @right[i]+=r*u
        i+=1
      end
    end
    # A short path from the back of the bowl to the listener's ears.
    # Keep this local to the instrument, ahead of the ensemble acoustics.
    i=81
    while i<@resonance_end
      @left[i]+=0.137*@bridge[i-46]-0.063*@bridge[i-77]
      @right[i]+=0.127*@bridge[i-27]-0.069*@bridge[i-66]
      i+=1
    end
  end
end
