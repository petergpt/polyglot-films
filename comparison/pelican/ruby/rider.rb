# frozen_string_literal: true
require_relative 'shapes'
require_relative 'coast'
require_relative 'cycle'
require_relative 'pelican'

class Express < Workshop
  def initialize(w,h)
    super()
    @w=w;@h=h
    @enamel=material(gloss:100,spec:0.66,fuzz:0.12)
    @rubber=material(gloss:18,spec:0.085)
    @brass=material(gloss:115,spec:0.89,metal:0.81)
    @mirror=material(gloss:170,spec:1.13,metal:0.82)
    @leather=material(gloss:72,spec:0.19)
    @horn=material(gloss:64,spec:0.22,fuzz:0.075)
    @plume=material(gloss:22,spec:0.085,fuzz:0.36)
    @pupil=material(gloss:125,spec:0.15,fuzz:0.06)
    @white=0xfff8e9
    @red=0xef251e
    @gold=0xffb84d
    @steel=0xcde5eb
    @dark=0x202439
    @rng=Random.new(2718)
    coast_init
    bird_init
  end
  def camera(t)
    @t=t
    @theta=TAU*(t*0.77 + 0.075*sin(t*1.18)) + 0.62
    @distance=(@theta-0.62)*(30.0/18)*0.73
    @gust=peak(2.955,3.27,4.4,t)
    @open=smooth(3.08,3.64,t)*smooth(4.98,4.19,t)
    @pride=smooth(4.46,5.4,t)
    @yaw=mix(0.535,0.014,smooth(-0.8,5.38,t))
    @target=[0.045+0.115*cos(@yaw*2.2)+0.07*(1-@open),2.245+0.145*@open+0.058*@pride,0]
    @range=10.5
    @eye=add(@target,[@range*sin(@yaw),-0.41+0.65*smooth(0.1,4.7,t),@range*cos(@yaw)])
    @fwd=nrm(sub(@target,@eye));@right=nrm(cross(@fwd,Y));@up=nrm(cross(@right,@fwd))
    @lens=@range*@h/(5.154+0.334*@open+0.118*@pride)
    sunshine=nrm([0.64,0.535,-0.73])
    sx=nrm(cross(Y,sunshine));sy=cross(sunshine,sx)
    shadow_width=(@w<1200 ? 1152 : 2160)
    [@eye,[@right,@up,@fwd],@lens,
      sunshine,[0.65,0.426,0.222],[0.692,0.792,0.928],[0.458,0.378,0.406],
      nrm([-0.38,0.41,1]),[0.229,0.194,0.168],[1.15,0.786,0.422],[0.95,0.78,0.62],26,0,
      [0,2,0],[sx,sy,sunshine],9.8,shadow_width,14.fdiv(shadow_width),1.15,
      0.115,@range,3.9,@w/670.0,1.63,0.263,0.454,0.852,0.308,0.010]
  end
  def frame(t)
    frame_begin
    params=camera(t)
    coast
    lean=0.017*sin(@theta-0.46)+0.026*@gust*cos(@t*9.9)
    group(O,rx(lean)) do
      bicycle
      pelican
    end
    frame_out(@w,@h,params)
  end
end

id,w,h,first,count,total=ARGV.map(&:to_i)
abort 'usage: ./render 6 WIDTH HEIGHT FIRST COUNT TOTAL' unless id==6 && w>0 && h>0 && total>0 && first>=0 && count>0 && first+count<=total
STDOUT.binmode
shot=Express.new(w,h)
count.times{|i| shot.frame((i+first)*6.0/total)}
