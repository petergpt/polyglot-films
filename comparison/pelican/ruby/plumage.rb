# frozen_string_literal: true

class Express
  def feather(a,b,w,n,kind=:ivory)
    is_long=kind==:prime || kind==:tail
    id=grid([:feather,kind],is_long ? 24 : 16,is_long ? 28 : 18) do |u,v,i,j|
      v=0.5-0.5*cos(PI*v)
      q=TAU*u;c=cos(q);s=sin(q)
      envelope=sin(PI*(0.000006+0.999988*v))**(is_long ? 0.489 : 0.484)
      envelope*=0.68+0.56*v
      envelope*=1-0.084*(1-v) if is_long
      width=c*envelope
      width+=0.097*sin(PI*v)
      z=0.28*envelope*s+0.47*sin(PI*v)
      z+=0.041*envelope*s if c.abs<0.045
      tint=blend(0xe0e7e3,0xfff8e6,sat(v+0.22+0.06*c))
      if kind==:prime
        black=blend(0x0b1529,0x38546a,0.47-0.24*c+0.18*sin(PI*v))
        tint=blend(tint,black,smooth(0.245,0.447,v+c*0.045))
      elsif kind==:crest
        tint=blend(0xfff6da,0xfac573,smooth(0.33,1.0,v)*0.92)
      elsif kind==:tail
        tint=blend(tint,0xfad58a,smooth(0.74,1.0,v)*0.27)
      end
      tint=mul(tint,0.94+0.07*s.abs+0.038*c+(c.abs<0.025 ? 0.048 : 0))
      [[v,width,z],nil,tint,[u>0.5 ? 1-u : u,v]]
    end
    axis=sub(b,a)
    y=nrm(cross(n,axis))
    zz=nrm(cross(axis,y))
    put(id,WHITE,kind==:prime ? @ink : @vellum,a,[axis,mul(y,w),mul(zz,w)])
  end
end

class Express
  def wing_point(f,s,t,amount,layer=0)
    arc=sqrt([0.02,sin(PI*(0.081+0.856*s.clamp(0,1)))].max)
    fold=[0.228-1.99*s-0.171*(1-t),
          2.821+0.179*s+(t-0.5)*1.02*arc,
          f*(0.378+0.346*arc-0.104*(2*t-1)**2+layer)]
    high=(f==1 ? 0.42 : 1.153)+0.117*sin(@t*8.4+0.9*f)
    lift=0.08*sin(@t*8.1-1.05*s+0.4*f)
    spread=[0.159-1.119*s-(0.676-0.234*f)*(1-t)-0.069*sin(PI*s),
            2.914+high*s+(t-0.5)*(0.84+0.02*f)*arc+lift,
            f*(0.437+1.422*s+0.204*(1-t))+layer]
    blend(fold,spread,amount)
  end
  def wing(f)
    lag=f==1 ? 0.053 : -0.031
    phase=@t-lag
    amount=smooth(3.06,3.645,phase)*smooth(4.933,4.191,phase)
    fwd=[-0.04,0.21*amount,1]
    skeleton=grid(nil,22,29) do |u,v|
      a=u*TAU
      p=wing_point(f,v,0.5+0.5*cos(a),amount,0.179*sin(a))
      p[2]-=0.06
      [p,nil,blend(0xd4dada,0xfffaeb,0.52+0.48*cos(a))]
    end
    put(skeleton,WHITE,@plume)
    11.times do |i|
      v=i/10.0
      delay=0.048+v*0.079
      fan=smooth(3.08,3.63,phase-delay)*smooth(4.977,4.16,phase-delay)
      splay=sin(v*PI)
      quiver=(0.011+0.032*@gust)*sin(14*@t-3.8*v+f*0.8)
      a=wing_point(f,0.565+0.111*v,0.18+0.65*v,amount,0.115)
      b=[-2.115-0.694*v-0.118*splay,
          2.533+0.686*v+0.058*splay+quiver, f*(0.37+0.071*(1-v))]
      if f==1
        c=[-2.735+0.946*v*v-0.18*splay,2.221+1.80*v+0.159*splay,1.706+1.423*v]
      else
        c=[-3.082+1.702*v*v-0.23*splay,4.168+1.282*v+0.151*splay,-2.038-1.655*v]
      end
      c[1]+=0.136*sin(@t*8.44-v+f*0.92)+quiver
      c[0]+=0.058*sin(@t*7.312-v*2.1)
      feather(a,blend(b,c,fan),mix(0.093,0.157,fan),fwd,:prime)
    end
    12.times do |i|
      s=i/11.0
      root=wing_point(f,0.024+s*0.701,0.61+0.019*sin(i),amount,0.162)
      b=[-0.331-1.709*s,2.349+0.542*(s-0.283)**2+0.104*s+0.027*cos(4.2*i),f*(0.521+0.132*sin(s*PI))]
      c=wing_point(f,0.095+s*0.892,0.057,amount,0.18)
      c[0]-=0.23+0.523*s
      c[1]-=0.375-0.145*s
      c[1]+=sin(@t*10.8-i*0.41)*0.046
      c[2]+=0.124
      feather(root,blend(b,c,amount),0.162,fwd,i%2==0 ? :tail : :ivory)
    end
    [[12,0.739,0.205,0.191,0.311,0.147],[11,0.916,0.445,0.217,0.264,0.143],[10,0.955,0.723,0.161,0.226,0.124]].each_with_index do |(n,t0,t1,layer,l,w),j|
      n.times do |i|
        u=i.fdiv(n-1)
        s=0.025+0.728*u
        root=wing_point(f,s,t0,amount,layer*0.76)
        edge=wing_point(f,s+l,t1+0.081*u+0.018*cos(i*3.9),amount,layer)
        edge[0]-=0.113+0.021*sin(i*3.4)
        edge[1]+=0.016*sin(i*1.6+@t*6)+0.028*@gust*sin(15*@t-0.83*i)
        feather(root,edge,w,fwd,:ivory)
      end
    end
    # Scapular plumes soften the shoulder joint.
    7.times do |i|
      t=i/6.0
      a=wing_point(f,0.008,0.55+t*0.43,amount,0.018)
      a[0]+=0.07
      b=wing_point(f,0.107+0.171*t,0.189+0.764*t,amount,0.174)
      feather(a,b,0.131,fwd,:down)
    end
  end
end
