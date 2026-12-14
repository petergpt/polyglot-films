# frozen_string_literal: true

class Express
  REAR=[-1.46,0.723,0]
  FRONT=[1.45,0.723,0]
  BB=[-0.085,0.701,0]
  SEAT=[-0.485,1.698,0]
  CROWN=[1.111,1.432,0]
  STEM=[0.928,1.862,0]
  def polar(r,a,z=0)
    [r*cos(a),r*sin(a),z]
  end
  def collar(a,b,from,to,r,col,material=@brass)
    cylinder(blend(a,b,from),blend(a,b,to),r,col,material,24)
  end
  def enamelled(a,b,r,decor=true)
    cylinder(a,b,r,@red,@enamel,28)
    return unless decor
    collar(a,b,-0.008,0.092,r*1.07,0xcd171f,@enamel)
    collar(a,b,0.908,1.008,r*1.07,0xcd171f,@enamel)
    [0.095,0.116,0.881,0.901].each{|t| collar(a,b,t,t+0.008,r*1.09,@gold)}
  end
  def axle(r,z0,z1,col,mat=@mirror,n=24)
    cylinder([0,0,z0],[0,0,z1],r,col,mat,n)
  end
  def wheel(p,front)
    group(p) do
      group(O,rz(-@theta*30/18)) do
        tyre=grid(:tyre,136,40,true,true) do |u,v|
          a=u*TAU;t=v*TAU;c=cos(t);s=sin(t)
          r=0.667+0.063*c
          tint=c>0.22 ? 0x1b1b2b : c< -0.48 ? 0x442638 : 0xffe1ad
          tint=0x6a352b if (-0.405..-0.33).cover?(c)
          [polar(r,a,0.048*s),polar(c,a,s),tint]
        end
        put(tyre,WHITE,@rubber)
        torus(O,0.606,0.024,@steel,@mirror,I,136,12)
        torus(O,0.592,0.012,0x758e9b,@mirror,I,136,8)
        [-1,1].each do |side|
          torus([0,0,side*0.024],0.612,0.007,@gold,@brass,I,136,6)
        end
        16.times do |k|
          f=(k.even? ? -1 : 1)
          a=k*TAU/16-f*0.067
          point=polar(0.59,a)
          b=polar(0.073,a+f*0.25,0.081*f)
          cylinder(b,point,0.0054,f>0 ? 0xf7ead7 : 0x9caeba,@mirror,6)
          cylinder(blend(b,point,0.934),point,0.009,@gold,@brass,8)
          ball(b,0.009,@steel,@mirror,I,8)
        end
        cylinder([0.529,0,0],[0.59,0,0],0.011,@dark,@rubber,8)
        cylinder([0.523,0,0],[0.547,0,0],0.012,@gold,@brass,8)
        axle(0.063,-0.088,0.088,@steel)
        [-1,1].each do |f|
          axle(0.086,f*0.072,f*0.084,@gold,@brass)
          torus([0,0,f*0.085],0.073,0.009,@steel,@mirror,I,32,6)
          axle(0.045,f*0.081,f*0.126,@steel)
          axle(0.037,f*0.146,f*(front ? 0.17 : 0.178),@steel,@mirror,6)
        end
      end
      # Hand-rolled mudguards and wire stays
      a0=front ? 0.78 : 0.86
      a1=front ? 3.48 : 3.41
      fender=grid(front ? :fguard : :rguard,16,82,false) do |u,v|
        a=mix(a0,a1,v);q=(u-0.5)*2.68
        rad=0.713+0.095*cos(q)
        col= (u-0.5).abs<0.045 ? 0xffbf63 : @red
        [polar(rad,a,0.083*sin(q)),polar(cos(q),a,sin(q)),col]
      end
      put(fender,WHITE,@enamel)
      [-1,1].each do |f|
        rows=Array.new(21){|i|polar(0.734,mix(a0,a1,i/20.0),f*0.083)+[0.007]}
        pipe(front ? [:fg,f] : [:rg,f],rows,@steel,@mirror,6,72)
        cylinder([0,0,f*0.111],polar(0.756,3.046,0.073*f),0.007,@steel,@mirror,8)
      end
      unless front
        group(polar(0.81,2.746),rz(-0.41)) do
          ball(O,[0.049,0.085,0.058],@gold,@brass)
          ball([-0.028,0,0],[0.041,0.072,0.044],0xef2319,@enamel)
        end
      end
    end
  end
  def frame_and_fork
    enamelled(BB,STEM,0.059)
    enamelled(BB,SEAT,0.052)
    enamelled(SEAT,[0.995,1.705,0],0.045)
    enamelled(CROWN,STEM,0.071,false)
    collar(CROWN,STEM,-0.08,0.028,0.078,@gold)
    collar(CROWN,STEM,0.941,1.06,0.079,@gold)
    collar(CROWN,STEM,0.18,0.213,0.074,@gold)
    ball(CROWN,[0.08,0.06,0.153],@steel,@mirror)
    [-1,1].each do |f|
      rear=add(REAR,[0,0,0.124*f])
      cylinder(add(BB,[0,0,0.064*f]),rear,0.033,@red,@enamel,14)
      cylinder(add(SEAT,[0,0,0.035*f]),rear,0.026,@red,@enamel,14)
      ball(rear,[0.054,0.062,0.027],@red,@enamel,I,16)
      ball(add(FRONT,[0,0,0.124*f]),[0.048,0.061,0.028],@red,@enamel,I,16)
      pipe([:fork,f],[[1.108,1.43,0.115*f,0.044],[1.187,1.248,0.120*f,0.043],[1.279,0.92,0.123*f,0.034],[1.361,0.772,0.124*f,0.028],[1.45,0.73,0.124*f,0.023]],@red,@enamel,18,25)
      collar([1.108,1.43,0.115*f],[1.187,1.248,0.120*f],0.18,0.30,0.047,@gold)
    end
    cylinder([BB[0],BB[1],-0.157],[BB[0],BB[1],0.157],0.079,0xb5191a,@enamel,24)
  end
  def saddle
    post=[-0.584,1.94,0]
    cylinder(SEAT,post,0.037,@steel,@mirror,20)
    collar(SEAT,post,-0.038,0.089,0.064,@gold)
    [-1,1].each do |f|
      cylinder([-0.39,1.94,f*0.073],[-0.794,1.923,f*0.134],0.014,@steel,@mirror,10)
      helix=Array.new(61) do |i|
        a=i*TAU/15
        [-0.747+0.041*cos(a),1.907+0.113*i/60,0.124*f+0.041*sin(a),0.008]
      end
      pipe([:spring,f],helix,@gold,@brass,6,72,Y)
    end
    seat=loft(:leather_seat,[[-0.974,2.027,0,0,0.002,0,0,0,0.002],[-0.892,2.025,0,0,0.072,0,0,0,0.225],[-0.722,2.003,0,0,0.085,0,0,0,0.257],[-0.47,1.997,0,0,0.074,0,0,0,0.136],[-0.283,2.026,0,0,0.049,0,0,0,0.092],[-0.229,2.025,0,0,0.002,0,0,0,0.002]],24,36)
    put(seat,0x5c2a29,@leather)
    4.times{|i|ball([-0.894+i*0.071,1.998,0.225+0.018*sin(i)],[0.014,0.014,0.012],@gold,@brass,I,10)}
  end
  def handlebars
    hub=[1.108,2.164,0]
    pipe(:bar_post,[[0.924,1.877,0,0.034],[0.866,2.047,0,0.034],[0.902,2.13,0,0.034],[1.108,2.164,0,0.034]],@steel,@mirror)
    cylinder(add(hub,[0,0,-0.058]),add(hub,[0,0,0.058]),0.062,@gold,@brass,20)
    [-1,1].each do |f|
      pipe([:bar,f],[[1.108,2.164,0,0.027],[1.095,2.174,0.192*f,0.027],[1.04,2.22,0.356*f,0.027],[0.85,2.235,0.432*f,0.027],[0.65,2.22,0.452*f,0.027]],@steel,@mirror,14,22,Y)
      a=[0.63,2.22,0.454*f];b=[0.861,2.231,0.432*f]
      cylinder(a,b,0.046,0x5c2827,@leather,18)
      collar(a,b,-0.02,0.045,0.049,@gold)
      collar(a,b,0.939,1.02,0.049,@gold)
      ball(a,0.041,@gold,@brass,I,16)
      cylinder([0.876,2.231,0.431*f],[0.699,2.157,0.453*f],0.012,@steel,@mirror,10)
      pipe([:cable,f],[[0.87,2.231,0.431*f,0.009],[1.236,2.166,0.294*f,0.009],[1.305,1.976,0.13*f,0.009],[1.108,1.491,0.084*f,0.009]],0x312835,@rubber,6,24)
    end
    group([1.067,2.26,0.305]) do
      ball(O,[0.083,0.059,0.083],@gold,@brass)
      torus([0,-0.028,0],0.078,0.006,@steel,@mirror,rx(PI/2),28,6)
      ball([0,0.059,0],0.016,@steel,@mirror,I,12)
    end
    group([1.264,1.683,0],rz(-0.05)) do
      ball([-0.071,0,0],[0.157,0.116,0.116],@red,@enamel)
      torus(O,0.108,0.017,@gold,@brass,ry(PI/2),40,8)
      ball([0.018,0,0],[0.043,0.104,0.104],0xffdb92,material(spec:0.6,emit:0.83))
    end
  end
  def sprocket(p,r,teeth,angle)
    group(p,rz(angle)) do
      gear=grid([:gear,teeth],teeth*6,5,true,true) do |u,v,i,j|
        t=u*TAU
        tooth=([0,1,5].include?(i%6) ? 0.001 : -0.011)
        rad=(j<2 ? r+tooth : r-0.041)
        [polar(rad,t,[-0.009,0.009,0.009,-0.009,-0.009][j]),Z]
      end
      put(gear,@gold,@brass)
      torus([0,0,0.009],r-0.036,0.006,@steel,@mirror,I,72,6)
      axle(0.047,-0.039,0.038,@steel)
      5.times do |j|
        group(O,rz(j*TAU/5)) do
          ball([r*0.462,0,0],[r*0.46,0.021,0.012],@gold,@brass,I,16)
          ball([r-0.025,0,0.013],0.012,@steel,@mirror,I,10)
        end
      end
    end
  end
  def chain_link(p,q,i)
    # Bulged ends around the rollers and narrow waists on the link plates.
    id=grid(:link_plate,20,6) do |u,v,k,j|
      t=TAU*u
      radius=[0.0001,0.94,1,1,0.94,0.0001,0.0001][j]
      x=0.5+0.731*radius*cos(t)
      y=sin(t)*radius*(0.172+0.389*cos(t)**2)
      z=[-0.003,-0.003,-0.001,0.001,0.003,0.003,0.003][j]
      [[x,y,z]]
    end
    axis=sub(q,p)
    c=i%19==0 ? @gold : (i.even? ? 0x494554 : 0x2b2b39)
    cylinder(p,q,0.0095,0x211e29,@rubber,8)
    put(id,c,@leather,add(p,[0,0,i.even? ? 0.007 : 0.013]),[axis,[-axis[1],axis[0],0],Z])
    ball(add(p,[0,0,0.017]),[0.008,0.008,0.0048],i.even? ? @gold : @steel,@mirror,I,8)
  end
  def drive
    a=add(REAR,[0,0,0.189]);b=add(BB,[0,0,0.189])
    # Two external tangents and the two pitch arcs form an integral loop.
    axis=nrm(sub(b,a));dist=len(sub(b,a))
    pitch=0.052
    9.times do
      angle=asin(12*pitch/(TAU*dist))
      pitch=(2*dist*cos(angle)+2*angle*12*pitch/TAU)/(76-24)
    end
    big=pitch*30/TAU;small=pitch*18/TAU
    angle=asin((big-small)/dist)
    straight=dist*cos(angle)
    start=atan2(axis[1],axis[0])+PI/2+angle
    stop=start-PI-2*angle
    wrap=(PI+2*angle)*big
    sprocket(a,small,18,start-PI/18-@theta*30/18)
    sprocket(b,big,30,start+straight/big-PI/30-@theta)
    links=Array.new(76) do |i|
      t=((i+@theta*30/TAU)%76)*pitch
      if t<straight
        mad(add(a,polar(small,start)),polar(1,start-PI/2),t)
      elsif t<straight+wrap
        add(b,polar(big,start-(t-straight)/big))
      elsif t<2*straight+wrap
        mad(add(b,polar(big,stop)),polar(1,stop-PI/2),t-straight-wrap)
      else
        add(a,polar(small,stop-(t-2*straight-wrap)/small))
      end
    end
    links.each_with_index do |p,i|
      q=links[(i+1)%links.length]
      chain_link(p,q,i)
    end
    @pedals={}
    [1,-1].each do |f|
      a=@theta+(f==1 ? 0 : PI)
      group(BB,rz(-a)) do
        z=f*0.23
        axle(0.052,0,f*0.248,0xdfe3de)
        ball([0.18,0,z],[0.207,0.032,0.024],@steel,@mirror,I,18)
        ball([0,0,z],0.034,@gold,@brass,I,16)
        cylinder([0.367,0,z],[0.367,0,z+0.263*f],0.021,@steel,@mirror,10)
      end
      p=add(BB,polar(0.367,-a,f*0.397))
      tilt=0.145*sin(a-0.12)+0.017
      @pedals[f]=[p,tilt,a]
      group(p,rz(tilt)) do
        [-1,1].each do |j|
          cylinder([0.082*j,0,-0.121],[0.082*j,0,0.121],0.033,0x282235,@rubber,10)
          ball([0,0,0.122*j],[0.126,0.035,0.013],0x59484b,@mirror,I,16)
        end
        ball([0,0,0.133],[0.085,0.019,0.009],0xffb332,@enamel,I,12)
      end
    end
  end
  def tread_contact(at)
    k=((@distance+at[0])/1.44).floor
    c=blend(0xcc9173,0xf2c192,0.55+0.22*cos(k*17.880+2*94.26))
    id=grid(:tread_contact,32,8) do |u,v|
      x=cos(TAU*u)*v*0.222
      z=sin(TAU*u)*v*0.092
      [[x,0.00049,z],Y,mul(WHITE,mix(0.203,1.0,smooth(0.09,1.0,v)))]
    end
    put(id,c,@rock,[at[0],0,0])
  end
  def bicycle
    tread_contact(REAR);tread_contact(FRONT)
    wheel(REAR,false);wheel(FRONT,true)
    frame_and_fork
    drive
    saddle
    handlebars
  end
end
