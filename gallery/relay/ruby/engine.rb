# frozen_string_literal: true
# All signals are 48 kHz floats until the final interleave.
class Sea
  include Math
  RATE = 48_000
  LENGTH = RATE*8
  PICTURE = 36_000
  BEAT = 36_000
  TURN = PI*2
  RAD = TURN/RATE
  def initialize
    @rng=Random.new(57719)
    @left=Array.new(LENGTH,0.0)
    @right=Array.new(LENGTH,0.0)
  end
  def noise
    @rng.rand*2.0-1.0
  end
  def clamp(f)
    f>1 ? 1.0 : f<0 ? 0.0 : f
  end
  def ease(f)
    f=clamp(f)
    f*f*(3-2*f)
  end
  def place(pan)
    a=(pan+1)*PI*0.25
    [cos(a),sin(a)]
  end
  def edge(samples)
    # Remove anything below the lowest physical mode and fade the file ends.
    a=exp(-RAD*18.0)
    prev=hp=0.0
    i=0
    finish=LENGTH-1
    while i<LENGTH
      x=samples[i]
      hp=x-prev+a*hp
      prev=x
      env=i<196 ? ease(i/196.0) : (i>finish-11760 ? ease((finish-i)/11760.0) : 1.0)
      samples[i]=hp*env
      i+=1
    end
    samples
  end
  def output
    edge(@left)
    edge(@right)
    lo,hi=@left.minmax
    l,r=@right.minmax
    peak=[hi,r,-l,-lo].max
    raise 'Invalid amplitude' unless peak.finite? && peak>0
    gain=0.72*32767/peak
    pcm=Array.new(LENGTH*2)
    i=0
    while i<LENGTH
      pcm[2*i]=(@left[i]*gain).round
      pcm[2*i+1]=(@right[i]*gain).round
      i+=1
    end
    STDOUT.binmode
    STDOUT.write(pcm.pack('s<*'))
  end
end
