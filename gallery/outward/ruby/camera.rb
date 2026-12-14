# frozen_string_literal: true
# The stamp follows a shrinking rectangle. Its registration point is
# (318,-167) in letter coordinates. Both track and renderer use this camera.
module Camera
  include Math
  def ease_between(a,b,t)
    k=((t-a).to_f/(b-a)).clamp(0.0,1.0)
    k*k*(3-2*k)
  end
  def stamp(frame)
    pull=ease_between(0,41,frame)
    scale=exp(-1.78*pull-0.0081*frame)
    angle=0.108*pull-0.052*ease_between(31,54,frame)
    x=800+314*pull
    y=450-145*pull
    [x,y,scale,angle]
  end
  def card(frame)
    x,y,z,a=stamp(frame)
    k=z*1600/192.0
    x-=(318*cos(a)+167*sin(a))*k
    y-=(318*sin(a)-167*cos(a))*k
    flight=ease_between(54,95,frame)
    x-=521*flight-976*ease_between(91,156,frame)
    y-=88*ease_between(56,69,frame)-276*ease_between(68,92,frame)+293*ease_between(98,144,frame)
    a+=flight*1.32-0.48*ease_between(54,69,frame)-1.55*ease_between(88,125,frame)
    pitch=3.56*ease_between(59,85,frame)+3.42*ease_between(93,125,frame)
    k*=exp(-0.033*[0,frame-57].max*ease_between(57,76,frame))
    [x,y,k,a,pitch]
  end
end
