# frozen_string_literal: true
# Overlapping lamellae under a hand-built meniscus. Two cap profiles are
# joined in height-squared space, so the neck and its optics share a surface.
class Film
  PRISM=[0x191250,0x232baa,0x265bdf,0x118df8,0x07b6e1,0x00c7b5,0x04b77c,0x52c15d,0xf0bf35,0xd56b18,0x631525].freeze
  DRIFT=0.438
  RAIN=[ [2.0,92.5],[3.5,101.5] ].freeze
  def compose(t)
    @bend=sin(2.74*t+0.32)+0.41*sin(5.23*t+0.5)
    @tx=19*sin(1.63*t)
    @ty=17*@bend
    layer(1)
    screen(0x020813)
    scales
    vein(false)
    vein(true)
    dew
    # Focus follows the line of travel and falls off at the wing margins.
    layer(2)
    paste(1)
    blur(4.6,2)
    layer(3)
    paste(2)
    blur(11,3)
    layer(0,false)
    paste(1)
    [2,3].each do |i|
      edge=i==2 ? 290 : 530
      warp(i,0,0,1920,1080,26,18) do |x,y|
        d=(y-548-(x-960)*0.38-@ty).abs
        [x,y,smooth(edge,edge+195,d)]
      end
    end
    screen(rg(980,510,1250,[0,0x041124,0],[0.57,0x041126,0.01],[1,0x020815,0.68]))
    rain(t)
    @grain=1.85
  end

  def wing_xy(x,y)
    [x+@tx+@bend*(15*sin(y*0.005)+16*cos(x*0.0048)),
     y+@ty+17*@bend*sin(x*0.0046+y*0.0031+0.48*@t)]
  end
  def scales
    @glints=[]
    25.downto(-5) do |j|
      29.downto(-7) do |i|
        r=Random.new((j+6)*321+i+70)
        x=(i-0.43*j+4.1)*91+11*sin(j*0.44+i*0.16)+10*(r.rand-0.5)
        y=j*58-50+0.125*(x-930)+29*sin(x*0.003+j*0.14)+12*(r.rand-0.5)
        x+=32*sin(y*0.0064+0.53)
        x,y=wing_xy(x,y)
        next if x< -136 || x>2110 || y< -175 || y>1147
        u=x*0.001;v=y*0.001
        phase=u*4.1-v*2.94+0.42*sin(v*5.2+1.3)
        axis=0.44+0.14*cos(v*4.1-u*1.75)+0.11*sin(u*4.2+v*2.3)+0.05*@bend+0.095*(r.rand-0.5)
        width=98*(0.92+0.14*r.rand+0.04*sin(phase))
        height=126+13*r.rand
        chroma=0.386+0.163*cos(phase-0.37)+0.093*sin(phase*2.2-@t*1.82)+
          0.099*sin(@t*2.64-0.95*phase-1.76*v)+0.032*@bend+0.08*(r.rand-0.5)
        band=v-0.23*u+0.116*sin(3.16*u+0.89*v)+0.05*r.rand
        gold=smooth(0.215,0.04,(band-0.67).abs)+smooth(0.17,-0.004,(band+0.16).abs)
        chroma=mix(chroma,0.801+0.052*sin(5*u-2.6*@t)+0.08*r.rand,gold)
        glint=(0.5+0.5*cos(phase*1.91+1.31*v-3.41*@t+0.65*r.rand))**6
        glint*=0.32+0.68*r.rand
        lit=0.28+0.46*r.rand+0.23*cos(3.61*u-0.73*v-@t*1.21)+0.12*sin(6.13*v+0.66*@t)
        shade=r.rand<0.081 ? 0.2 : 0.17+0.83*smooth(0.006,0.055,(band-0.495).abs)
        lit*=shade
        glint*=shade
        col=palette(PRISM,chroma)
        base=tint(0x020a1d,col,0.44+lit*0.62)
        light=tint(col,0xf1ffd7,0.15+glint*0.68)
        edge=tint(0x051127,palette(PRISM,chroma+0.063),0.39+lit*0.44)
        local(x,y,axis,width/100.0,height/134.0) do
          lamella(base,light,edge,r,glint)
        end
        if glint>0.71
          @glints << [x-113*sin(axis),y+113*cos(axis),glint]
        end
        flush if @q.size>350000
      end
    end
    @glints.each do |x,y,g|
      halo(x,y,g*53,0xa1ffe8,(g-0.71)*0.59)
      dot(x,y,g*2.4,0xeeffec,smooth(0.71,0.93,g)*0.75)
    end
  end
  def lamella(c,l,e,r,glint)
    # Eight irregular teeth close each scale. Every other raised ridge
    # terminates independently on the edge instead of at a fixed line.
    pts=[-14,2,[-47,28,-57,89,-43,121]]
    ends=[]
    8.times do |i|
      u=-43+i*10.8
      v=135-0.006*(u+5)**2+6*r.rand
      ends<<v
      pts<<[u+1,v-1,u+3,v+3,u+5.8,v]
      pts<<[u+8.1,v-1.2,u+10,v-8,u+10.8,v-10]
    end
    pts<<[55,72,40,30,12,4]
    dark=tint(0x01040d,c,0.29)
    tip=tint(e,l,0.24+glint*0.38)
    path(pts,lg(0,39,3,143,[0,dark],[0.32,tint(c,0x071023,0.74)],
                [0.62,tint(c,dark,0.24)],[0.86,c],[1,tip]))
    path(pts,0x000415,2.3,0.73)
    16.times do |k|
      i=k/2
      v=ends[i]-(k.even? ? 2.3 : 9.2)
      x=-43+10.8*i+(k.even? ? 5 : 10)
      r1=r.rand
      y=37+32*r.rand
      top=x*0.62-1.4
      w=0.55+0.73*r.rand
      bez(top,y,x*0.93,70,x*1.1,98,x,v,0x000b17,2.66,0.54+0.16*r1)
      bez(top+1.6,y+8,x*0.93+1.6,77,x*1.1+1.6,98,x+1.5,v,l,w,0.29+0.57*r1)
      line(x*1.024+1.4,v-(5+r.rand*14),x+1.6,v,l,0.73,r1*0.76)
    end
    8.times do |i|
      x=-37.5+10.8*i;yy=ends[i]
      bez(x-4,yy-2,x-1,yy+4,x+2,yy,x+5,yy-8,tip,1.35,0.62+glint*0.37)
    end
    # Fine cross-ribs and the lower occlusion fringe.
    12.times do |i|
      y=83+i*3.45
      x=70*r.rand-45
      line(x,y-1.8,x+15,y,l,0.51,0.29*r.rand)
    end
    7.times do
      dot(68*r.rand-35,93+r.rand*27,r.rand*1.55,l,0.38*r.rand)
    end
  end

  def vein(upper)
    pts=(0..24).map do |k|
      x=-110+k*90.0
      y=upper ? 103-0.11*x+33*sin(x*0.004) : 870+0.17*x-0.000095*(x-800)**2+33*sin(x*0.006)
      wing_xy(x,y)
    end
    spline(pts,0x031122,52,0.42)
    spline(pts,0x06121c,32)
    spline(pts,0x3d5349,18)
    spline(pts,0x0d302c,11)
    spline(pts.map{|x,y|[x,y-8]},0xffe69c,1.9,0.39)
    12.times do |j|
      off=(j-6)*2.5
      spline(pts.map{|x,y|[x,y+off+3*sin(x*0.086+j)]},j.odd? ? 0x09111a : 0x9ed779,0.75,0.28)
    end
  end

  def dew
    r=Random.new(14368)
    53.times do |i|
      x=r.rand*1920;y=r.rand*1080
      d=(y-538-(x-960)*0.46).abs
      next if d<238
      x,y=wing_xy(x,y)
      s=2.0+r.rand**2*11
      dot(x+1,y+3,s*1.12,0x000d18,0.59)
      dot(x,y,s,rg(x,y,s,[0,0x0b4752,0.33],[0.74,0x77eed6,0.31],[1,0x02152d,0.87]))
      oval(x-s*0.28,y-s*0.38,s*0.34,s*0.15,0xdffeff,0.89,-0.56)
      dot(x+s*0.37,y+s*0.52,s*0.21,0xb7feec,0.69)
    end
  end

  def travel(t)
    242*t-9*sin(4.55*t)
  end
  def centre(q)
    [266+q*cos(DRIFT)+@tx,210+q*sin(DRIFT)+@ty+10*sin(q*0.007+@t*1.12)]
  end
  def rain(t)
    r=142.0
    p=travel(t)
    ax,ay=centre(p)
    wobble=0.019*sin(7.4*t)
    contact=nil
    RAIN.each do |event,s|
      age=t-event
      step=smooth(0,0.35,age)
      x,y=centre(travel(event)+r+s)
      if age<0
        bead(x,y,s,0.017*cos(3*t+x),DRIFT)
      else
        if step<1
          d=mix(hypot(x-ax,y-ay),0,step*0.72)
          contact=[d,s*(1-step)**(1.0/3),age]
        end
        r=(r**3+s**3*step)**(1.0/3.0)
        wobble+=0.207*exp(-3.93*[age-0.21,0].max)*sin(24.6*(age-0.178))*smooth(0.11,0.28,age)
      end
    end
    bead(ax,ay,r,wobble,DRIFT,contact)
  end

  def cap(u)
    left=@b*@b*(1-(u/@a)**2)
    return [left,0] if @s<=0
    right=@s*@s-(u-@d)**2
    # Differentiable max, with blending limited to the capillary bridge.
    m=sat(0.5+0.5*(right-left)/@k)
    [mix(left,right,m)+@k*m*(1-m),m]
  end
  def silhouette(scale=1,offset=0)
    top=[];bottom=[]
    last=[@a,@d+@s].max
    121.times do |i|
      u=mix(-@a,last,0.5-0.5*cos(PI*i/120.0))
      h=sqrt([0,cap(u)[0]].max)
      top<<[u*scale,h*scale+offset]
      bottom<<[u*scale,-h*scale+offset]
    end
    (top+bottom.reverse).flatten
  end
  def bead(x,y,r,wob,angle,contact=nil)
    @a=r*(1+wob)
    @b=r/(1+wob)
    @d,@s,age=contact || [0,0,0]
    @k=[1,r*@s*(0.055+0.98*smooth(0,0.16,age))].max
    shape=silhouette
    # Cast shadow, with refracted lower crescent.
    local(x,y,angle) do
      path(silhouette(1.16,0.21*r),0x010509,0,0.14)
      path(silhouette(1.095,0.19*r),0x00010e,0,0.27)
      path(silhouette(1.047,0.14*r),0x00010e,0,0.47)
      path(silhouette(1.012,0.105*r),0x010819,0,0.56)
      local(0.074*r,0.975*r,-0.11,r*0.82,r*0.32) do
        halo(0,0,1,0x90ffdf,0.73)
        halo(0.14,0.03,0.55,0xc6fff3,0.37)
      end
      path(shape,0x04101c)
    end

    c=cos(angle);s=sin(angle)
    rx=[@a,@b].max
    right=[rx,@d*c+@s].max
    low=[rx,@d*s+@s].max
    ww=right+rx+6;hh=low+rx+6
    warp(1,x-rx-3,y-rx-3,ww,hh,(ww/2.25).ceil,(hh/2.25).ceil) do |px,py|
      dx=px-x;dy=py-y
      u=dx*c+dy*s
      v=dy*c-dx*s
      m,l=cap(u)
      g=m-v*v
      if g<0
        [0,0,0]
      else
        b2=mix(@b*@b,@s*@s,l)
        h=sqrt(sat(g/[b2,1].max))
        q=mix(u*@b*@b/(@a*@a),u-@d,l)
        bend=0.43+0.35*(1-h)**2
        du=-q*bend-0.041*r*h
        dv=-v*bend+0.044*r*h
        [px+du*c-dv*s,py+du*s+dv*c,sat(h*6.7)]
      end
    end
    local(x,y,angle) do
      clip(shape) do
        # Grazing reflections and a warm transmitted highlight on the low rim.
        path(shape,lg(-0.21*r,-r,0.19*r,r,[0,0x03131c,0.75],[0.17,0x001227,0.45],
          [0.55,0x0b465f,0.06],[0.85,0x9beddb,0.12],[1,0xa2f7ff,0.52]))
        glass(0,0,r,1,wob)
        if @s>0
          glass(@d,0,@s,1-smooth(0.03,0.24,age),0)
        end
        path(shape,0x000a1a,0.48*r,0.09)
        path(shape,0x000a1a,0.37*r,0.15)
        path(shape,0x000a1a,0.24*r,0.31)
        path(shape,0x001326,0.14*r,0.52)
        path(shape,lg(0,-r,0,r,[0,0xdbf8ff,0.87],[0.32,0x033049,0.66],
          [0.73,0x004455,0.45],[1,0xcafffd,0.85]),6.3)
      end
      path(shape,0x09131f,1.9,0.82)
      bez(-0.75*@a,-0.65*@b,-0.61*@a,-0.84*@b,-0.41*@a,-0.93*@b,-0.35*@a,-0.94*@b,0xe0fdff,1.75,0.95)
      halo(-0.538*@a,-0.841*@b,r*0.175,0xfff9e9,0.44)
      dot(-0.538*@a,-0.841*@b,r*0.016,0xffffff,0.94)
    end
  end
  def glass(x,y,r,p,w)
    return if p<=0
    local(x,y,0,r*(1+w),r/(1+w)) do
      # Dark total-internal-reflection rim, pale sky and tree-line glints.

      path([-0.89,0.14,[-0.7,0.66,-0.38,0.92,0.23,0.87],
            [0.49,0.82,0.75,0.54,0.86,0.24],[0.61,0.43,0.49,0.53,0.19,0.6],
            [-0.07,0.69,-0.55,0.49,-0.89,0.14]],lg(0,0.26,0,0.88,[0,0x5ce4ff,0.02*p],[1,0xb3fff5,0.57*p]))
      bez(-0.46,0.74,-0.06,0.94,0.48,0.79,0.72,0.45,0xc6fff5,0.024,p*0.79)
      bez(-0.42,0.765,-0.18,0.95,0.45,0.82,0.68,0.51,0xffc233,0.009,p*0.61)
      bez(-0.26,0.81,0.13,0.87,0.36,0.65,0.63,0.54,0xf6fff7,0.011,p*0.73)
      oval(0.25,0.735,0.18,0.039,0xf7fff8,0.60*p,-0.39)
      halo(0.41,0.65,0.29,0xc4fff3,0.42*p)
      path([-0.91,0.09,[-0.98,-0.67,-0.18,-1.06,0.45,-0.79],
            [0.75,-0.62,0.79,-0.42,0.83,-0.11],
            [0.52,-0.33,0.04,-0.63,-0.25,-0.49],[-0.51,-0.39,-0.8,-0.17,-0.91,0.09]],
            lg(-0.51,-0.74,0.03,-0.2,[0,0xbee8ff,0.51*p],[1,0xeaffff,0]))
      path([-0.72,-0.45,[-0.62,-0.76,-0.17,-0.96,0.11,-0.86],
           [0.05,-0.81,0.01,-0.73,-0.06,-0.7],[-0.32,-0.68,-0.47,-0.55,-0.57,-0.34]],
           lg(-0.28,-0.9,-0.39,-0.36,[0,0xf6fffd,0.93*p],[1,0xb7ecff,0.31*p]))
      bez(-0.75,-0.5,-0.68,-0.68,-0.33,-0.88,-0.062,-0.891,0xe4fbff,0.023,0.86*p)
      oval(-0.53,-0.625,0.19,0.068,0xffffff,0.85*p,-0.67)
      halo(-0.53,-0.62,0.29,0xe3ffff,0.51*p)
      dot(-0.32,-0.651,0.049,0xffffff,0.92*p)
      dot(-0.473,-0.441,0.022,0xe7ffff,0.8*p)
      bez(0.24,-0.86,0.57,-0.77,0.81,-0.57,0.91,-0.24,0xbdecff,0.014,0.85*p)
      bez(-0.85,-0.21,-0.95,0.12,-0.74,0.5,-0.65,0.59,0xb0eafb,0.015,0.79*p)
      oval(0.74,-0.34,0.056,0.017,0xf7ffff,0.77*p,1.21)
    end
  end
end
