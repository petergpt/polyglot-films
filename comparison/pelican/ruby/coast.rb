# frozen_string_literal: true

class Express < Workshop
  def coast_init
    @stone_tex=pattern(256) do |x,y|
      @rng.rand-0.5 + 0.23*sin(TAU*(x*23+7*y+sin(y*12*TAU)))+0.45*sin(TAU*(3*x+4*y))*sin(TAU*(2*y+7*x))
    end
    @rock=material(gloss:20,spec:0.04,cast:0,map:@stone_tex,contrast:0.052)
    @flat=material(spec:0.0,cast:0,emit:1.0,receive:0,ao:0)
    @foam=material(gloss:38,spec:0.3,emit:0.56,fuzz:0.32,cast:0,receive:0,ao:0)
    @water=material(gloss:48,spec:0.44,emit:0.74,fuzz:0.34,cast:0,receive:0,ao:0)
    @sun_az=0.326
    @sun_alt=0.047
    @clouds=Array.new(46){[@rng.rand*2.0-1.42,0.065+@rng.rand*0.23,0.045+@rng.rand*0.145,0.004+@rng.rand*0.025,@rng.rand*6]}
  end
  def sky_color(az,a)
    q=sat((a-0.008)/0.29)
    base=blend(0xffc58c,0x6cabc4,q**0.58)
    base=blend(base,0x306991,smooth(0.16,0.38,a))
    d=sqrt(((az-@sun_az)*0.80)**2+(a-@sun_alt)**2)
    base=blend(base,0xffd68e,0.79*exp(-d*4.0))
    add(base,mul([1.4,0.69,0.23],0.72*exp(-d*17.0)))
  end
  def sky_world(az,a,rad)
    [rad*sin(az),rad*a,-rad*cos(az)]
  end
  def sky
    group(@eye) do
      dome=grid(:dome,150,28,false) do |u,v|
        az=mix(-1.56,0.99,u);a=mix(-0.09,0.41,v)
        [sky_world(az,a,166),Y,sky_color(az,a)]
      end
      put(dome,WHITE,@sky)
      @clouds.each_with_index do |(az,a,w,h,q),k|
        body=grid([:cloud,k],24,4,false) do |u,v|
          at=az+w*(2*u-1)
          top=0.66+0.2*cos(q+u*15)+0.19*cos(u*27-q)
          alt=a+sin(u*PI)**0.68*h*(v*top-0.3)+0.0012*cos(u*5+q)
          pink=blend(0xffdbad,0xf4aaa1,v*0.82)
          [sky_world(at,alt,138-0.225*k),Y,blend(sky_color(at,alt),pink,(0.31+0.21*cos(q))*sin(u*PI)**0.42)]
        end
        put(body,WHITE,@sky)
      end
      axis=ry(-@sun_az)
      ball(sky_world(@sun_az,@sun_alt,124),[3.48,3.48,0.26],[1.52,1.31,0.88],@lit,axis,64)
    end
  end
  def shore
    [[-58,96,0x9389a1,0xffc796],[-37,75,0x777793,0xe6ac8f],[-25,55,0x455e7e,0xb59493]].each_with_index do |(z,width,c,b),k|
      id=grid([:shore,k],164,5,false) do |u,v|
        x=(u-0.5)*width*2.3
        noise=sin(x*0.66)+0.47*cos(1.9*x)+0.22*sin(4.8*x)
        hill=1.8+0.93*cos(x*0.24+2*k)+0.92*sin(x*0.108-1.3*k)+0.3*noise
        hill+=5.5*exp(-((x-1.0+22*k)/19.0)**2)
        cut=36-14.1*k
        h=hill*(1.0-smooth(cut-18,cut+6,x))*(1-k*0.23)-0.56*smooth(cut-4,cut+6,x)
        shade=blend(c,b,0.59-0.27*v+0.12*noise+0.3*smooth(-9,25,x))
        [[x,-0.22+v*(h+0.21),z+0.75*noise+1.2*(1-v)],Y,shade]
      end
      put(id,WHITE,@sky,[-@distance,0,0])
    end
    headland(-17.8-@distance,-13.6,1.0)
    sail(5.2-@distance,-15.3,1.27)
    sail(30.7-@distance,-11.5,0.83)
    sail(41.1-@distance,-22,1.38)
  end
  def headland(x,z,s)
    group([x,0,z],scale(I,[s,s,s])) do
      19.times do |i|
        x=-3.4+i*0.39
        h=1.74*exp(-(x/2.4)**2)+0.19*cos(7*i)+0.3
        c=blend(0x273f57,0x847283,(0.53+0.4*sin(i*7.8)))
        ball([x,-0.08,0.2*cos(i*8.12)],[0.7,h,0.8],c,@flat,rz(sin(i*3.6)*0.4),10)
        ball([x,h-0.16,0.1],[0.52,0.17,0.58],0x626d64,@flat,rz(0.18*sin(i*5.7)),10)
      end
      group([-0.34,1.64,0]) do
        pillar=loft(:light_tower,[[0,0,0,0.46,0,0,0,0,0.46],[0,1,0,0.345,0,0,0,0,0.345],[0,2.18,0,0.292,0,0,0,0,0.292]],28,20) do |v,c,q,_|
          blend(v>0.63 && v<0.87 ? 0xb3423d : 0xfbd8a7,0x5d5a73,0.52-0.37*c)
        end
        put(pillar,WHITE,@flat)
        cylinder([0,2.16,0],[0,2.26,0],0.42,0x443d55,@flat,32)
        cylinder([0,2.26,0],[0,2.62,0],0.235,0xffdda2,@lit,24)
        7.times do |j|
          r=0.248*sin(j*TAU/7);q=0.248*cos(j*TAU/7)
          cylinder([r,2.25,q],[r,2.62,q],0.028,0x4b3948,@flat,8)
        end
        ball([0,2.65,0],[0.335,0.16,0.335],0x632b40,@flat, I,16)
        cylinder([0,2.77,0],[0,3.0,0],0.025,0x4a4251,@flat,8)
        [0.53,1.12].each{|y|ball([0.03,y,0.38-0.058*y],[0.054,0.10,0.043],0x384658,@flat,I,10)}
      end
    end
  end
  def sail(x,z,s)
    group([x,0.04+0.028*sin(@t*3+x),z],scale(rz(0.045*sin(x*0.4)),[s,s,s])) do
      hull=loft(:sailboat,[[-0.604,0.184,0,0,0.004,0,0,0,0.014],[-0.39,0.117,0,0,0.084,0,0,0,0.136],[0.169,0.107,0,0,0.088,0,0,0,0.168],[0.482,0.144,0,0,0.067,0,0,0,0.11],[0.659,0.237,0,0,0.005,0,0,0,0.012]],12,21)
      put(hull,0x663f4c,@flat)
      ball([0,0.042,0.083],[1.06,0.019,0.335],0xb1d2bf,@flat,I,12)
      ball([-0.125,0.192,0],[0.23,0.051,0.084],0xffd3a2,@flat,I,12)
      cylinder([-0.512,0.31,0],[0.011,0.304,0],0.014,0x493e4b,@flat,6)
      cylinder([0,0.17,0],[0,1.69,0],0.018,0x645765,@flat,6)
      [-1,1].each do |f|
        id=grid([:sail,f],6,8,false) do |u,v|
          [[f*(0.029+(1-v)*u*0.54*(1-0.32*v)),0.31+v*(f<0 ? 1.25 : 0.94)+0.045*u*(1-v),sin(u*PI)*(1-v)*0.085],Y,
           blend(f<0 ? 0xfff1c9 : 0xffc192,0xbe8b80,0.24+0.2*cos(u*PI))]
        end
        put(id,WHITE,@flat)
      end
    end
  end
  def sea
    x0=z=step=y0=nil
    id=grid(nil,136,68,false) do |u,v,i,j|
      if i.zero?
        z=-2.38-2.1*(exp(3.74*v)-1)
        step=0.115-z*0.012
        xc=@distance+@eye[0]+(z-@eye[2])*tan(@yaw)*1.28
        x0=((xc/step).floor-68)*step
        y0=sin(z*3.8-@t*2.8)
      end
      x=x0+i*step
      r=sin(x*3.67+z*2.73-@t*2.33)
      q=sin(x*0.84-z*4.71+@t*3.24)
      p=cos(x*5.55-z*8.73-@t*3.34)
      y=0.024+(y0+q*1.1+r*0.42+p*0.35)*0.042*(1.0-smooth(0.48,0.86,v))
      wave=y0*0.11+r*0.16+p*0.076+q*0.145
      deep=blend(0x065d72,0x5ac6bf,sat(0.55-v*0.38+wave))
      deep=blend(deep,0xe7bf99,0.70*smooth(0.39,1.0,v))
      spec=((x-@distance-@eye[0])/(@eye[2]-z))-tan(@sun_az)
      shine=exp(-spec*spec*38)*0.86
      c=blend(deep,0xffbe73,shine*sat(0.47+wave))
      c=add(c,mul([1.7,1.19,0.53],shine*smooth(0.21,0.48,wave)))
      [[x-@distance,y,z],Y,c]
    end
    put(id,WHITE,@sky)
    135.times do |i|
      z=-2.3-0.0031*(i%80)**2
      x=(((i*47.927-@distance)+21)%42)-21
      a=sin(i*123.27+@t*3)
      shine=((x-@eye[0])/(@eye[2]-z)-tan(@sun_az)).abs<0.16
      ball([x,0.14+0.062*a,z],[0.095+0.13*(1+a),0.012+0.006*a,0.067],shine ? 0xffdc8d : 0xa5ddd7,shine ? @lit : @flat,I,8)
    end
  end
  def slab(p,w,h,d,col,b=0.022)
    id=grid([:block,w,h,d,b],8,5) do |u,v,i,j|
      x=[1,1,1,-1,-1,-1,-1,1][i]
      z=[-1,1,1,1,1,-1,-1,-1][i]
      bx=[0,0,1,1,0,0,1,1][i]
      bz=1-bx
      yy=[0.0001,0.0001,b,h-b,h,h][j]
      bevel=(j==1 || j==4) ? b : 0
      wx=(w*0.5-b*bx-bevel)*x;wz=(d*0.5-b*bz-bevel)*z
      if j==0 || j==5
        wx*=0.0;wz*=0.0
      end
      n=j<=1 ? [0,-1,0] : j>=4 ? Y : [x*(1-bx),0,z*(1-bz)]
      [[wx,yy,wz],n,nil,[wx*0.7,wz*0.7+yy]]
    end
    put(id,col,@rock,p)
  end
  def promenade
    slab([-0.5,-0.166,0.375],23.0,0.145,5.97,0x905449)
    base=(@distance/1.44).floor
    17.times do |i|
      k=base+i-10
      x=k*1.44-@distance
      slab([x,0,-2.38],1.439,0.43,0.53,blend(0xbc8b68,0x966960,0.41+0.21*sin(k*88.1)))
      slab([x+0.38,0.427,-2.38],1.439,0.143,0.67,blend(0xf5ca91,0xe7a773,0.4+0.3*sin(k*93.2)))
      slab([x,0.235,-2.106],1.44,0.074,0.019,0x32646e,0.005)
      7.times do |j|
        c=blend(0xcc9173,0xf2c192,0.55+0.22*cos(k*17.880+j*94.26))
        c=0xc07c5e if j==0
        slab([x+(j%2)*0.72,-0.107,-1.705+j*0.84],1.441,0.107,0.841,c,0.009)
      end
    end
  end
  def coast
    sky
    shore
    sea
    promenade
    breaker
  end
end

class Express
  def breaker
    return if @t<2.08 || @t>4.63
    # The wave moves shoreward in world coordinates, independent of the rider.
    x0=TAU*(3.0*0.77+0.075*sin(3.0*1.18))*30/18*0.73-2.531-@distance
    tau=@t-3.0
    if tau<0.237
      gain=smooth(-0.91,-0.149,tau)*smooth(0.237,0.031,tau)
      z0=-2.66+3.83*[tau,0].min
      swell=grid(nil,102,24,false) do |u,v|
        a=u*2-1
        x=x0+3.02*a
        z=z0+1.418*(v-0.61)-a*a*0.673
        str=(1-a*a)**2
        crest=0.536+0.109*cos(a*6+tau*5)+0.034*sin(a*23+tau*5)
        choppy=0.76+0.103*cos(14*a)+0.065*sin(25*a-3*tau)+0.041*cos(56*a)
        y=0.08+gain*str*choppy*exp(-((v-crest)*3.876)**2)
        shade=sat(0.39+0.14*sin(a*34+v*7)+0.57*y)
        c=blend(0x016c80,0x4ce3d8,shade)
        c=blend(c,0xe1fff1,0.84*exp(-((v-crest)*14)**2)*gain)
        [[x,y,z],nil,c]
      end
      put(swell,WHITE,@water)
    end
    return if tau< -0.036
    fade=smooth(1.52,0.407,tau)
    # An irregular water curtain, with a forward curl and aerated edge.
    if tau<0.94
      surge=grid(nil,158,21,false) do |u,v|
        a=2*u-1
        q=0.74+0.08*cos(5.3*a)+0.084*sin(14.3*a)+0.033*cos(78.1*a+tau*3.6)
        d=[0.0,tau+0.062-a.abs*0.059].max
        h=[0.0,14.52*q*d-17.7*d*d].max
        edge=(1-a*a)**1.11
        x=x0+a*1.92+v*d*(2.59+3.46*a)+0.142*v*sin(a*9.2+d*5.01)
        y=0.35+v*edge*(0.384+h)
        z=-2.541-0.521*sin(v*PI)+0.319*v+0.178*cos(a*17.88+5.5*v)
        striation=sin(a*57+v*6.39)+0.51*sin(a*116+v*8.3)+0.19*sin(a*258-v*4.754)
        c=blend(0x036a82,0x60ddd4,sat(0.32+0.56*v+0.129*striation))
        c=blend(c,0xe7ffff,sat((v-0.467)*2.068+0.241*striation))
        [[x,y,z],nil,c]
      end
      put(surge,WHITE,@water)
    end
    # Wind draws narrow filaments from the crest. Their tips follow
    # individual ballistic arcs, while the bases curl back into the sheet.
    if tau<0.785
      79.times do |i|
        a=(i-39)/39.0
        d=tau+0.060-0.032*a.abs-0.009*cos(i*14.74)
        next if d<=0.0
        speed=(12.77+0.78*sin(i*17.6)+0.683*cos(3.13*i))*(1-0.706*a*a)
        height=d*speed-18.84*d*d
        next if height<=0
        vel=1.68+3.93*a+0.82*sin(31.5*i)
        ox=x0+1.78*a
        oz=-2.519+0.151*sin(i*6.71)
        factor=0.9+0.21*cos(i*9.51)
        tuft=grid(nil,6,10) do |u,v|
          q=TAU*u
          bend=0.165*sin(PI*v)
          r=0.137*(1.0-v**1.28)*factor+0.018*(sin(PI*v)**0.4)+0.007
          x=ox+vel*v*d+0.071*sin(9*v+i)*v-0.179*sin(PI*v)+0.143*v**3
          y=0.472+height*v+0.124*sin(v*PI+0.17*i)*v
          z=oz-1.731*bend+v*0.126*cos(i)
          tint=blend(0x108396,0xe3fff4,sat(0.054+v+0.165*cos(q+i)))
          [[x+r*cos(q),y,z+r*0.7*sin(q)],nil,tint]
        end
        put(tuft,WHITE,@foam)
      end
    end
    @drops||=Array.new(2390) do |i|
      a=@rng.rand*2-1
      # Launch time, angular offset, speed, depth, pellet radius and glint.
      [a,@rng.rand,@rng.rand,@rng.rand,@rng.rand,@rng.rand,@rng.rand]
    end
    @drops.each_with_index do |(a,q,r,m,n,j,k),i|
      foam=i<1260
      launch=foam ? 0.077*q+0.034*a.abs-0.071 : q**1.54*0.252-0.041
      d=tau-launch
      next if d<0
      speed=foam ? 11.812+2.281*r : 12.34+5.62*r
      speed*=1-0.59*a*a
      vx=1.543+4.485*a+2.116*(n-0.5)
      x=x0+1.78*a+d*vx
      y=0.526+d*speed-18.78*d*d+0.112*(m-0.5)
      z=-2.62+0.435*(j-0.5)+d*(2.77*m-0.33)
      next if y<0.196
      rad=(foam ? 0.006+0.037*j : 0.0055+0.026*j*j)*fade*smooth(0.0,0.044,d)*smooth(0.198,0.52,y)
      next if rad<0.003
      gleam=(!foam && (k>0.36 || y>2.88))
      col=foam ? blend(0xb3f2eb,0xfff9dc,k) : blend(0xc3f0ed,0xffdb89,k)
      scale_y=foam ? 1.463 : [1.63,0.051*(speed-37.56*d).abs+1.076].max
      axis=rz(-atan2(vx,speed-37.56*d))
      ball([x,y,z],[rad,rad*scale_y,rad*0.897],col,gleam ? @lit : @foam,axis,8)
    end
  end
end
