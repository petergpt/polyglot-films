# frozen_string_literal: true
require_relative 'plumage'
require_relative 'performance'

class Express
  def bird_init
    # Longitudinal separations in the vanes curve out from the rachis.
    vane=pattern(256) do |u,v|
      w=cos(TAU*u).abs
      b=TAU*(v*43-3.4*w+0.28*sin(4*TAU*v+3*w))
      (0.42*cos(b)+0.25*sin(2*b)+0.25*(@rng.rand-0.5))*smooth(0.025,0.09,w)
    end
    @vellum=material(gloss:32,spec:0.092,fuzz:0.29,map:vane,contrast:0.076)
    @ink=material(gloss:29,spec:0.11,fuzz:0.075,map:vane,contrast:0.139)
    @silk=material(gloss:17,spec:0.156,fuzz:0.16)
    @web=material(gloss:31,spec:0.085,fuzz:0.12)
    @foot=0xf28425
  end
  def plumage_tint(v,c,s,r)
    blend(0xc9dbe1,0xfff9e6,sat(c*0.62+0.66))
  end
  def body
    mass=loft(:breast,[
      [-2.122,2.931,0,0,0.004,0,0,0,0.004],[-1.873,2.849,0,0,0.292,0,0,0,0.332],
      [-1.403,2.78,0,0,0.53,0,0,0,0.55],[-0.89,2.743,0,0,0.648,0,0,0,0.697],
      [-0.567,2.746,0,0,0.694,0,0,0,0.726],[-0.128,2.763,0,0,0.665,0,0,0,0.67],
      [0.215,2.82,0,0,0.53,0,0,0,0.526],[0.471,2.929,0,0,0.329,0,0,0,0.329],
      [0.583,3.022,0,0,0.004,0,0,0,0.004]],48,56,&method(:plumage_tint))
    put(mass,WHITE,@plume)
    11.times do |i|
      v=(i-5)*0.2
      a=[-1.269,2.814,v*0.312]
      b=[-2.688+0.353*v.abs,3.053+0.084*v+0.053*sin(5*v+@t*5.1)+0.166*@gust,0.333*v]
      feather(a,b,0.153,Y,i.abs%2==1 ? :tail : :ivory)
    end
  end
  def neck
    x=@head[0];y=@head[1]
    spine=loft(nil,[
      [-0.038,2.733,0,0.333,0,0,0,0,0.383],
      [0.024,2.931,0,0.424,-0.012,0,0,0,0.431],
      [0.048,3.057,0,0.489,-0.027,0,0,0,0.461],
      [0.011,3.206,0,0.47,-0.022,0,0,0,0.45],
      [0.012,3.396,0,0.414,-0.018,0,0,0,0.409],
      [x*0.24,y-0.46,0,0.396,-0.09,0,0,0,0.376],
      [x*0.52,y-0.23,0,0.39,-0.166,0,0,0,0.399],
      [x*0.78,y-0.095,0,0.357,-0.194,0,0,0,0.357],
      [x,y+0.072,0,0.208,-0.188,0,0,0,0.265]],36,33) do |v,c,s,r|
      blend(0xe7e8df,0xfff8dd,0.6+0.25*c)
    end
    put(spine,WHITE,@plume)
  end
  def bill
    # A split, flattened upper mandible and hooked nail.
    group([0.174,-0.031,0],rz(@gape)) do
      group([-0.174,0.031,0]) do
        upper=loft(:culmen,[
          [0.237,0.018,0,0,0.049,0,0,0,0.394],[0.438,0.064,0,0,0.122,0,0,0,0.389],
          [0.723,0.006,0,0,0.125,0,0,0,0.324],[1.281,-0.095,0,0,0.105,0,0,0,0.263],
          [1.863,-0.206,0,0,0.092,0,0,0,0.193],[2.201,-0.276,0,0,0.081,0,0,0,0.148],
          [2.354,-0.315,0,0,0.073,0,0,0,0.117],[2.405,-0.339,0,0,0.027,0,0,0,0.042]],
          44,58) do |v,c,s,r|
            col=blend(0xf37515,0xffd163,sat(c*0.88+0.14))
            col=blend(col,0xeb4e24,smooth(0.71,1.0,v)*0.64)
            col=blend(col,0xffd8a4,0.69*smooth(0.965,1.0,c))
            col
          end
        put(upper,WHITE,@horn)
        pipe(:nail,[[2.159,-0.206,0,0.021,0.032],[2.283,-0.25,0,0.052,0.075],[2.386,-0.309,0,0.068,0.094],[2.414,-0.378,0,0.046,0.063],[2.382,-0.464,0,0.006,0.011]],0xee4b23,@horn,22,24)
        [-1,1].each do |f|
          pipe([:nostril,f],[[0.558,0.108,f*0.311,0.002],[0.601,0.104,f*0.302,0.012],[0.703,0.084,f*0.251,0.011],[0.808,0.061,f*0.234,0.001]],0x984321,@leather,8,12)
        end
      end
    end
    bottom=grid(nil,12,24,false) do |u,v|
      q=u*2-1
      x=0.16+v*2.2
      y=-0.014-0.374*v+0.036*sin(PI*v)
      width=0.443-0.338*v**0.83
      [[x,y-0.022*(1-q*q),width*q],nil,blend(0x70232b,0xe66b38,v*0.45)]
    end
    put(bottom,WHITE,@leather)
    ball([2.333,-0.382,0],[0.059,0.034,0.111],0xec6622,@horn,I,20)
    [-1,1].each do |f|
      ball([0.316,-0.043,f*0.396],[0.123,0.031,0.042],0x6d2b20,@leather,I,16)
      pipe([:lip,f],[[0.161,-0.018,f*0.433,0.012],[0.318,-0.045,f*0.403,0.022],[0.54,-0.047,f*0.377,0.022],[1.05,-0.134,f*0.300,0.017],[1.724,-0.253,f*0.218,0.017],[2.168,-0.327,f*0.166,0.014],[2.374,-0.366,f*0.103,0.01]],0x6d2b20,@leather,10,35)
    end
    # The gular membrane expands independent of the rigid mandible.
    pouch=grid(nil,40,43,false) do |u,v|
      a=PI*u
      x=0.154+2.206*v
      mouth=-0.014-0.374*v+0.036*sin(PI*v)
      inflate=1.0+@breath*(0.64+0.36*cos(v*TAU-@t*10))
      depth=0.038+inflate*(sin(PI*v**0.736)**0.63)*(0.845-0.511*v)
      radius=0.443-0.338*v**0.83
      rib=cos(22*a+v*3.65)*sin(PI*v)
      y=mouth-depth*sin(a)*(1+0.012*rib)
      z=radius*cos(a)*(1+0.154*sin(a)+0.012*rib)
      peach=blend(0xffb732,0xff6719,sat(sin(a)*0.98+0.16*v))
      peach=blend(peach,0xbc351f,0.24*smooth(0.84,1.0,sin(a)))
      [[x,y,z],nil,mul(peach,1+rib*0.049)]
    end
    put(pouch,WHITE,@web)
  end
  def eye(f)
    normal=nrm([0.396,0.052,f])
    across=nrm(cross(Y,normal))
    group([0.235,0.12,f*0.391],[across,cross(normal,across),normal]) do
      ball([0,-0.017,-0.008],[0.25,0.243,0.074],0xfda12b,@web,I,36)
      ball([0,-0.014,0.026],[0.206,0.207,0.054],0x79361b,@leather,I,32)
      ball([0,0,0.054],[0.182,0.184,0.086],0xfff7d9,@horn,I,38)
      group([0,0,0.058],compose(ry(f*@look),rx(@gaze))) do
        ball([0,0,0.063],[0.134,0.134,0.044],0x193146,@pupil,I,32)
        ball([0,0,0.076],[0.122,0.122,0.044],0x36aeb1,@pupil,I,32)
        torus([0,0,0.103],0.096,0.008,0x8ec671,@horn,I,36,6)
        ball([0,0,0.099],[0.094,0.096,0.034],0x081828,@pupil,I,32)
        ball([-0.042,0.041,0.133],[0.034,0.035,0.013],0xfffef5,@lit,I,16)
        ball([0.031,0.017,0.137],0.011,0xc5f8ff,@lit,I,10)
      end
      [-1,1].each do |side|
        lid=grid(nil,31,10,false) do |u,v|
          a=(u-0.5)*PI
          close_angle=mix(side*(side>0 ? 1.049-@brow : 1.129),-0.052,@blink)
          q=mix(close_angle,side*PI*0.5,v)
          p=[0.201*sin(a),0.203*sin(q)*cos(a),0.041+0.208*cos(a)*cos(q)]
          [p,nil,v<0.07 ? 0x5f3520 : 0xffb133]
        end
        put(lid,WHITE,@web)
      end
    end
  end
  def head
    skull=loft(:skull,[
      [-0.629,0.053,0,0,0.013,0,0,0,0.015],[-0.489,0.05,0,0,0.316,0,0,0,0.306],
      [-0.187,0.008,0,0,0.496,0,0,0,0.448],[0.053,0,0,0,0.514,0,0,0,0.502],
      [0.294,-0.014,0,0,0.433,0,0,0,0.43],[0.487,0.028,0,0,0.238,0,0,0,0.283],[0.576,0.091,0,0,0.007,0,0,0,0.006]],
      56,47) do |v,c,s,r|
      blend(0xf8ead5,0xfffcf0,sat(c*0.79+0.58))
    end
    put(skull,WHITE,@plume)
    9.times do |i|
      w=(i-4)/4.0
      ruffle=@gust*(0.2+0.1*cos(@t*16+i*0.7))
      a=[0.07,0.367-0.139*w*w,0.281*w]
      b=[-0.84+0.171*w.abs+0.035*cos(i),0.403+ruffle-0.276*w*w+0.045*sin(i*4+@t*6),w*0.487]
      feather(a,b,0.143,[0,1,0.6*w],i%2==0 ? :crest : :ivory)
    end
    [-1,1].each do |f|
      6.times do |i|
        a=[0.193,-0.058-i*0.024,f*(0.419-0.013*i)]
        b=[-0.537-0.071*cos(i),0.157-0.115*i+0.037*sin(i*2+@t*7)+@gust*0.137,f*(0.338-0.012*i)]
        feather(a,b,0.13,[0,0,f],:down)
      end
      eye(f)
      a=[0.446,0.262+0.076*(0.2-@brow),f*0.287]
      b=[-0.194,0.217+0.114*@brow,f*0.504]
      feather(a,b,0.083,[0,0.26,f],:ivory)
    end
    bill
  end
end
