# frozen_string_literal: true
# A moving sea print. The upper and lower contours of a curling sheet of
# water are linked by nested current lines. Foam is born along the moving
# crest, with an additional field of jets and rollers after the break.
class Film
  def compose(t)
    @sky=565+14*sin(2.18*t)+5*cos(4.67*t)
    @lift=smooth(-0.14,2.27,t)
    @curl=smooth(0.41,2.36,t)
    @fall=sat((t-1.72)/2.03)**2.19
    @collapse=smooth(3.76,5.93,t)
    @cx=423+124*t+118*@curl+574*@collapse
    @cy=@sky-229-222*@lift+190*@collapse+11*sin(t*2.9)
    @floor=@sky+218+31*sin(t*1.64)+76*@collapse
    @lx=@cx+128+254*@curl+72*@fall
    @ly=mix(@cy+71+135*@curl,@floor-38+91*@collapse,@fall)
    @sun=1628
    @gold=@sky-109
    @rng=Random.new(8265)
    aurora
    sea(0)
    green_wall
    current
    crest
    breakwater
    sea(1)
    if t>4.2
      layer(0,false)
      foam_band(4)
    end
    screen(rg(1330,422,1511,[0,0x172e3c,0],[0.6,0x1a3056,0.015],[1,0x03162d,0.36]))
    @grain=1.82
  end
  def rnd ; @rng.rand ; end

  def aurora
    screen(lg(0,0,0,@sky+12,0x366e8a,0x81b6be,0xf9d69b,0xffaa65))
    halo(@sun,@gold,728,0xffd568,0.86)
    halo(@sun,@gold,351,0xffee98,0.90)
    61.times do |j|
      x=rnd*2410-140-@t*11
      y=rnd*491
      len=76+395*rnd
      c=y<286 ? 0xfff1cf : 0xfa8e57
      a=rnd*0.29
      s=1.4+11*rnd
      bez(x,y,x+len*0.3,y-22,x+len*0.7,y-21,x+len,y-26,c,s,a)
      5.times do |i|
        oval(x+len*0.09+i*len*0.19,y-10*sin(i*0.46)-11*rnd,len*(0.06+rnd*0.09),s*1.1,c,a*0.59,-0.06)
      end
    end
    24.times do |i|
      a=TAU*i/24.0
      local(@sun,@gold,a,rnd*0.54+0.73,0.015+0.02*rnd) do
        halo(0,0,530,0xfff3ac,0.32)
      end
    end
    halo(@sun,@gold,204,0xfff7c4,0.94)
    halo(@sun,@gold,106,0xfffecd,0.98)
    dot(@sun,@gold,61,0xffffe9)
    9.times do
      x=@sun-295+552*rnd
      oval(x,@gold+rnd*65,83+186*rnd,0.7+rnd*1.5,0xfffcbd,0.65)
    end
  end
  def sea(front)
    r=Random.new(2365+front)
    if front==0
      rect(0,@sky,1920,1128-@sky,lg(0,@sky,0,1030,0x2a606b,0x088d90,0x0c3950,0x07192f))
      line(0,@sky,1920,@sky,0xffce7c,3.7)
      local(@sun,@sky,0,0.63,1.52) do
        halo(0,74,388,0xffac58,0.79)
      end
    end
    # Independent near and far travelling ripples; the near bands overlap
    # the large wave as the moving viewpoint dips behind smaller crests.
    bands=front==0 ? 21 : 13
    bands.times do |j|
      z=j.to_f/bands
      deep=front==1
      y0=deep ? @sky+203+z*369+@collapse*90+39*sin(1.7*@t+z*4) : @sky+6+z*z*282
      amp=deep ? 28+z*56 : 3+z*19
      size=deep ? 109+134*z : 12+78*z
      speed=deep ? 130+11*j : 29+44*z
      arr=[]
      dx=deep ? 9 : 6
      (-24..1950).step(dx) do |x|
        u=(x-@t*speed)/size
        y=y0+amp*(0.31*sin(u*1.77+j*14+0.66*@t)+
          0.27*sin(u*3.74+j*1.2+0.88*@t)+0.68*noise(u*1.76+25*j)+0.14*noise(u*9.6-j))
        arr.push(x,y)
      end
      top=deep ? tint(0x147f87,0x102c45,z) : tint(0x468d96,0x0a4a5d,z)
      btm=deep ? 0x021a30 : 0x043451
      path=arr+[1950,y0+amp*3+94,-24,y0+amp*3+94]
      trace(path,lg(0,y0-amp,0,y0+amp*1.33,top,btm),0,0.92)
      trace(arr,lg(1295,0,1930,0,[0,0x86d9d4,0.39],[0.52,0xffdc7c,1],[1,0x63c4bb,0.49]),deep ? 3 : 1.8)
      (deep ? 165 : 101).times do |k|
        m=r.rand*(arr.size/2-3)
        n=m.floor*2
        q=mod(m)
        x=mix(arr[n],arr[n+2],q)
        h=mix(arr[n+1],arr[n+3],q)
        shine=(0.1+0.9*r.rand)*bell((x-@sun-38*sin(m*0.42+@t*3.19))/(109+z*214.0))
        flicker=0.5+0.5*sin(m*1.61+j+4.38*@t)
        col=deep ? 0x59adb9 : 0x94dfd9
        l=1.2+r.rand*(deep ? 43 : 18)
        slope=atan2(arr[n+3]-arr[n+1],dx)
        oval(x,h+r.rand*amp*0.86,l,0.8+r.rand*1.3,col,(0.075+0.47*flicker)*r.rand,slope*0.87)
        if (k%2)==0
          oval(x,h+1.2,l*(0.61+shine),1.25+3*shine,0xffe694,shine*(0.49+0.49*flicker),slope*0.66)
          halo(x,h,5+27*shine,0xffbb4e,shine*flicker*0.54)
          oval(x,h,l*0.66,1.2+1.3*shine,0xffffd7,shine*flicker,slope)
        end
      end
      if deep && j%3==0
        7.times do |k|
          n=r.rand(arr.size/2-22)*2
          trail=arr[n,42]
          3.times do |m|
            pairs=trail.each_slice(2).with_index.map{|(x,y),i|[x,y+(m+1)*4.9*sin(PI*i/20.0)*(1+sin(i*0.7+@t*2.46))]}
            spline(pairs,0xc2eee0,1.7-m*0.2,0.24)
          end
        end
      end
    end
  end

  def back_y(x)
    u=(x-@cx-21)/(460+103*@lift)
    height=(@sky-@cy)*(0.79-0.24*@collapse)
    @sky+40-height*bell(u)-38*bell((x-@cx-565)/413.0)+
       22*fb(x*0.007-@t*0.73)+5*noise(x/16.0-@t*1.3)
  end
  def green_wall
    ridge=(-60..1996).step(6).flat_map{|x|[x,back_y(x)]}
    p=ridge+[2000,@floor+163,-70,@floor+190]
    trace(p,lg(0,@cy+140,0,@floor,0xb9fac2,0x1bac90,0x086572,0x092b4c,0x061e32))
    clip(p) do
      halo(@cx+325,@cy+151,464,0xc5ff81,0.74)
      halo(@sun-94,@gold,390,0xfed75a,0.41)
      # Refracted sheets passing down the far side of the crest.
      250.times do |i|
        x=@cx-118+rnd*1362
        y=back_y(x)
        dx=55*sin(x*0.011+1.59*@t)-77
        l=105+267*rnd
        c=i%4==0 ? 0xfff9ac : i.odd? ? 0xc0f19c : 0x05446a
        w=0.85+rnd**3*17
        a=0.052+rnd*0.15
        bez(x,y-13,x+dx,y+l*0.31,x+dx*1.61,y+l*0.79,x+2.1*dx,y+l,lg(x,y,x,y+l,[0,c,a*1.6],[1,c,0]),w)
      end
      # Deep water is visible between the face and the falling curtain.
      local(@cx+148,@cy+370,0,1.04,0.83) do
        halo(0,0,408,0x001323,0.99*@curl)
        halo(34,35,291,0x001323,0.94*@curl)
        halo(-5,36,205,0x020e23,0.81*@curl)
      end
      131.times do |i|
        r=0.32+0.75*rnd
        x=@cx+172
        y=@cy+402
        a=0.048+rnd*0.14
        bez(x+258*r,y+383*r,x-286*r,y+286*r,x-304*r,y-343*r,x+91*r,y-198*r,
            lg(x-226,y,x+68,y,[0,i.even? ? 0x66bda0 : 0x086479,@curl*a],[1,0x1d899c,0]),0.7+1.1*rnd)
      end
    end
    trace(ridge,0xfff49e,3.9,0.87)
    275.times do |i|
      x=1920*rnd
      h=back_y(x)
      oval(x,h-1,2+5*rnd,0.9+4*rnd,0xecffdd,rnd*0.8,-0.31)
      dot(x+4,h-rnd*21,rnd*2.4,0xfffadd,rnd*0.86)
    end
  end
  def section
    a,b=@cx,@cy
    w=0.12+0.88*@curl
    h=@floor
    left_y=@sky+43-68*@lift+164*@collapse
    @outer_a=[-132,left_y,a-620,left_y-25,a-296,b-3,a,b]
    @outer_b=[a,b,a+0.59*(@lx-a),b-17,@lx-14,b+55+0.14*(@ly-b),@lx,@ly]
    @inside_a=[@lx-58,@ly+14,a+267*w,b+146,a+63*w-39,b+107,a-70,b+193]
    @inside_b=[a-70,b+193,a-265,b+349,a-233,h-39,a+256,h+36]
    [*@outer_a[0,2],@outer_a[2,6],@outer_b[2,6],@lx-58,@ly+14,
      @inside_a[2,6],@inside_b[2,6],a+373,h+182,-190,h+186]
  end
  def flow(u)
    a,b=@cx,@cy
    q=u**1.9
    x=mix(-455,a+240,q)
    y=@floor+91
    k=0.15+0.85*@curl
    x1=a-378+311*u
    y1=b+55+137*u
    p=[x,y,x-271*u,@floor-102,a-789+494*u,b+188+186*u,x1,y1]
    s=[x1,y1,a-175+162*u,b-79+137*u,a+233*k-143*u,b-23+126*u,a+(@lx-a)*0.64-58*u,b+46+92*u]
    t=[s[6],s[7],@lx-69*u-59,b+128+17*u,@lx-56*u-24,@ly-220*@fall-35,@lx-61*u,@ly+12*u]
    [p,s,t]
  end
  def current
    body=section
    a,b=@cx,@cy
    path(body,lg(a-341,b-61,a-215,@floor,0xb8ffd6,0x13cc95,0x048b82,0x0a5366,0x04293a,0x062337))
    clip(body) do
      halo(a+111,b+153,594,0xfff86b,0.67)
      halo(a+16,b+46,316,0xfff7b4,0.37)
      halo(a-354,b+137,436,0x78ffd0,0.34)
      halo(a-134,b+536,416,0x04122f,0.66)
      halo(@lx,@ly,246,0x93ffcb,0.51)
      285.times do |j|
        v=(j+rnd)/285.0
        drift=0.014*cos(v*41+1.26*@t)+0.009*sin(v*97+1.1*@t)
        r,s,t=flow(sat(v+drift))
        c=j%5==1 ? 0xe6ffac : j%4==0 ? 0x93ffe2 : j%2==0 ? 0x004260 : 0x1ea790
        line_width=0.55+14*rnd**4
        opacity=0.035+0.24*rnd**2
        p=[*r[0,2],r[2,6],s[2,6],t[2,6]]
        path(p,c,line_width,opacity)
        4.times do |i|
          q=mod(rnd+@t*(0.33+0.01*sin(v*TAU)))
          segment=q<0.52 ? r : q<0.78 ? s : t
          u=q<0.52 ? q/0.52 : q<0.78 ? (q-0.52)/0.26 : (q-0.78)/0.22
          x,y=cubic(segment,u)
          tx,ty=cubic(segment,u+0.012)
          length=hypot(tx-x,ty-y)
          size=rnd
          oval(x,y,1+length*(0.46+1.48*size),0.38+1.4*rnd,c,0.11+0.21*rnd,atan2(ty-y,tx-x))
          dot(x,y-2,rnd*1.92,0xd9ffe8,rnd*0.47)
        end
      end
      88.times do |i|
        x=a-992+rnd*1400
        y=b+38+rnd*413
        local(x,y,-0.46,1,0.25) do
          halo(0,0,49+125*rnd,i%3==0 ? 0x0a5968 : 0x95ffdc,0.068+rnd*0.089)
        end
      end
    end
    edge=[*@inside_a[0,2],@inside_a[2,6],@inside_b[2,6]]
    path(edge,0x0a6c74,10,0.38)
    path(edge,0x8ae7b5,2.1,0.47)
    62.times do |j|
      f=rnd
      dx=f*49-36
      dy=24*f-11
      q=@inside_a
      c=@inside_b
      path([q[0]+dx,q[1], [q[2]+dx,q[3]+dy,q[4],q[5]+dy,q[6]+dx,q[7]+dy],
          [c[2]+dx,c[3],c[4]+dx*1.6,c[5],c[6],c[7]+dy]],j.even? ? 0x043e59 : 0x70c4ae,0.8+1.66*rnd,0.16*rnd)
    end
    56.times do |i|
      q=i/56.0
      r,s,t=flow(0.86+0.139*q)
      path([*s[0,2],s[2,6],t[2,6]],0x97ffaf,0.64+rnd,0.19*rnd)
    end
  end
end

class Film
  def top(q)
    if q<0.69
      cubic(@outer_a,q/0.69)
    else
      cubic(@outer_b,(q-0.69)/0.31)
    end
  end
  def crest
    @rng=Random.new(355)
    # A porous dentate edge. The faster water overtakes the current below.
    gust=@t*1.14
    layer(2)
    175.times do
      q=rnd
      x,y=top(q)
      d=0.26+sin(PI*q)*0.68
      l=58+139*rnd
      local(x-40*d,y-18*d,0.23+0.12*sin(q*16+gust),1,0.36) do
        halo(0,0,l*d,0xd7ffed,0.091)
      end
    end
    blur(9,2)
    layer(0,false)
    paste(2)
    5.times do |j|
      trail=[]
      175.times do |i|
        q=i/174.0
        x,y=top(q)
        m,n=top(q+0.007)
        a=atan2(n-y,m-x)
        h=(4.8+4.3*j)+fb(q*66-@t*2+j)*30+11*noise(q*152-@t*3.43)
        trail.push(x+h*sin(a),y-h*cos(a))
      end
      trace(trail,j<2 ? 0x97ded2 : 0xe0fff2,14-j*1.3,0.64)
    end
    555.times do |j|
      q=mod(rnd+0.08*@t)
      x,y=top(q)
      m,n=top(q+0.006)
      a=atan2(n-y,m-x)
      h=21+fb(q*67-@t*2.42)*32
      x+=h*sin(a);y-=h*cos(a)
      size=rnd*12+1
      v=0.5+0.5*sin(q*218+@t*3.5)
      col=tint(0xc0eadd,0xffffd2,q)
      oval(x,y,size*1.7,size,col,0.67+0.25*v,a)
      4.times do
        dx=38*rnd-19;dy=13-rnd*32
        dot(x+dx,y+dy,0.52+rnd**1.7*7,col,0.34+0.64*rnd)
      end
      if j%4==0
        ll=21+46*rnd
        local(x,y,a) do
          bez(0,0,ll*0.25,-18,ll*0.34,-26,ll*0.84,-ll*0.18,col,2.7,0.81)
          bez(0,0,ll*0.17,11,ll*0.18,24,ll*0.72,29,col,1.6,0.78)
          dot(ll*0.84,-ll*0.18,2+v*3,col,0.86)
        end
      end
    end
    # Wind pulls mist back over the crest. Each numbered particle has its
    # own period and follows a continuous arc between births.
    2850.times do |i|
      q=0.21+rnd*0.703
      x,y=top(q)
      age=mod(rnd+@t*(0.73+0.92*rnd))
      v=0.34+0.71*sin(q*3.6)
      d=(80+rnd*289)*age*v
      h=(31+137*rnd)*sin(PI*age)*v
      u=x-d-7*sin(6*age+i)
      w=y-h-0.12*d-20*rnd
      rad=0.4+rnd**2*3.1
      alpha=sin(PI*age)*(0.23+rnd*0.71)
      col=i.odd? ? 0xfeffdd : 0xcaf5ea
      if i%8==0
        line(u,w,u+rad*4.5,w+rad*0.98,col,rad*0.8,alpha)
      else
        dot(u,w,rad,col,alpha)
      end
    end
    # Water hanging below the pitching lip.
    198.times do
      q=rnd
      x=@lx-58+76*q
      y=@ly+8+12*sin(14*q-9*@t)
      phase=mod(@t*(1.43+rnd)+rnd)
      l=(26+183*rnd)*@curl*(1-@fall*0.82)
      c=q>0.6 ? 0xffffd1 : 0xc4f6d2
      bez(x,y-19,x+7,y+8,x-8+24*q,y+28,x-17+q*35,y+l*0.64,lg(x,y-14,x,y+0.65*l,[0,c,0.61],[1,c,0]),0.8+rnd*2.6)
      oval(x+phase*q*52,y+l*phase**2,0.5+rnd*1.76,2+rnd*4,c,(1-phase)*0.91,-0.18*q)
      dot(x+phase*q*63,y+l*phase*phase,1+3*rnd,c,(1-phase)*0.89)
    end
  end
  def breakwater
    return if @t<3.59
    @rng=Random.new(43837)
    # Each successive longitudinal section arrives slightly later.
    4.times { |band| foam_band(band) }
    detonator
    # Ballistic jets rebound from the first contact then chase the shoulder.
    r=Random.new(7833)
    4300.times do |i|
      x=r.rand*1960
      from=3.75+[x-1436,0].max/215.0+[1436-x,0].max/3850.0
      speed=r.rand
      a=mod((@t-from)*0.91+speed)
      age=@t-from
      dx=(r.rand-0.43)*490
      vy=486+826*r.rand
      rad=0.75+5*r.rand**2
      next if age<0
      dt=a*smooth(0,0.5,age)
      u=x+dx*dt
      y=@floor-26-vy*dt+958*dt*dt-185*smooth(0.22,0.89,age)
      alpha=sat(1.39-a*1.22)*smooth(0,0.21,age)
      oval(u,y,rad*0.74,rad*1.63,i.odd? ? 0xd7faff : 0xffffde,alpha,-dx*0.0016)
    end
    age=@t-3.74
    return if age<0
    650.times do |i|
      a=age-rnd*0.43
      u=1435+(rnd-0.5)*274
      v=758+rnd*811
      dx=(rnd-0.47)*825
      r=rnd**2*5.6+1
      next if a<0 || a>1.1
      x=u+dx*a
      y=753-v*a+1147*a*a
      line(x,y,x-dx*0.011,y+(v-2294*a)*0.011,0xfffdd9,r,0.93*(1-a/1.1))
    end
  end
  # Rebound at the falling edge remains attached to the current point of
  # contact even as the far shoulder starts to pitch forward.
  def detonator
    t=@t-3.72
    return if t<0 || @lx>2250
    k=smooth(0,0.29,t)
    sc=0.44+0.89*k
    x=@lx-31
    y=@floor-8
    local(x,y,0,sc) do
      halo(0,-51,209,0xd3ffe8,0.56)
      120.times do |j|
        q=(j-60)/60.0
        h=139-118*q*q+28*noise(q*12-@t*4)
        dx=q*161
        dy=-h
        d=29+16*noise(q*15+@t*3.13)
        oval(dx,dy+0.31*h,d,0.8*h,lg(0,dy,0,42,[0,0xf3ffe3,0.61],[1,0x5fc9c1,0.07]),1,q*0.43)
        dot(dx,dy,d,0xc5e8d5,0.59)
        dot(dx,dy-15,d*0.67,0xfffdd5,0.74)
      end
      780.times do |j|
        f=mod(hash1(j)+t*(0.73+hash1(381+j)))
        u=(hash1(j+997)-0.5)*471*f
        v=sin(f*PI)*(89+175*hash1(j+417))
        dot(u,-v,0.54+4.5*hash1(j+890),0xfffcdc,sin(f*PI)*0.78)
      end
    end
  end
  # A chain of moving cusps, sampled simultaneously by the body of the
  # roller, its cap and the escaping flecks. Each layer has its own phase.
  def foam_band(band)
    t=@t-3.74
    fg=band==4
    base=fg ? 1180 : @floor+44+56*band
    s=fg ? 0.48 : 1.0
    pts=[]
    r=Random.new(77783+band*1884)
    (-190..2090).step(12) do |x|
      u=x/205.0-t*0.89+11.1*band
      age=t-[x-1436,0].max/224.0-[1436-x,0].max/3850.0-band*0.089
      age-=0.28 if fg
      grow=1-exp(-2.92*[age,0].max)
      h=447-49*band+166*noise(u)+114*noise(2.31*u+0.28*t)+
        74*noise(5.3*u+21.4+1.26*t)+34*noise(u*13.75+34.2)+18*noise(u*23.7+3.3*t)
      h+=124*bell((x-1173+98*t)/327.0)*bell((age-0.82)/0.66)
      h*=s
      h+=137*bell((x-628-116*t)/558.0) if fg
      y=base-h*grow
      pts<<[x,y,grow]
    end
    return if pts.all? { |_,_,g|g<0.012 }
    p=pts.map{|x,y,_|[x,y]}.flatten
    top=[0xfffed6,0xd6f2e3,0xd6f7e7,0xcff3dd,0xb9ede4][band]
    low=[0x519daa,0x60a6b4,0x31818a,0x175668,0x0e4157][band]
    body=p+[2210,1280,-172,1280]
    dark=0x173e59
    trace(body,lg(0,base-408*s,0,base,top,0x80c3c4,low,dark))
    trace(p,top,4.2)
    pts.each_with_index do |(x,y,g),j|
      u=r.rand
      v=r.rand
      phase=r.rand*TAU+t*(1.83+v*1.36)
      next if g<0.024
      w=(29+36*u)*sqrt(g)
      x+=9*g*sin(phase)
      y+=11*g*cos(phase)
      col=tint(0x95cec9,top,0.37+0.51*v)
      oval(x,y+13,w,w*(0.35+u*0.28),col,0.88,-0.13+0.29*sin(phase))
      if j%4==0
        # An asymmetrical wheel of foam lifts, curls and falls forward.
        sz=w*(0.83+0.43*cos(phase*0.73+1.2))
        local(x,y+sz*0.85,-0.24+0.29*sin(phase),(j%12==0 ? -1 : 1)*sz/70.0,sz/70.0) do
          path([-44,153,[-107,68,-77,-65,4,-80],[65,-89,118,-32,94,25],
            [78,68,17,79,-2,41],[-17,18,18,-8,37,6],[55,22,23,49,10,29],
            [41,45,51,-7,25,-12],[-64,-12,-18,91,31,112]],
            lg(6,-76,-33,129,[0,top,1],[0.45,col,0.91],[1,low,0]))
          bez(-40,128,-132,43,-34,-131,55,-59,top,5.2,0.46)
          bez(50,-54,126,1,30,105,1,27,top,3.2,0.51)
          bez(-5,48,-42,1,33,-29,38,17,0xedfff0,3,0.79)
        end
      end
      if j%2==0
        18.times do |i|
          a=i*2.928+phase
          d=13+48*hash1(17*i+j*9+133*band)
          u=x+d*cos(a)*g
          v=y+14+d*sin(a)*g
          rad=(1.4+9*hash1(61*j+i))*g
          dot(u,v,rad,top,0.41+0.33*cos(a))
        end
      end
      if j%3==1
        # Backwind spindrift: scalloped outlines may throw off loose spray.
        21.times do |k|
          age=mod(hash1(k*7+j)+t*(0.58+hash1(k+band*877)))
          dx=(hash1(k*141+j)-0.72)*193*age
          dy=sin(age*PI)*(39+94*hash1(j*34+k))
          l=(0.8+3.6*hash1(k+514*j))*g
          dot(x+dx,y-dy*g,l,0xfffee2,sin(age*PI)*0.86)
        end
      end
    end
  end
end
