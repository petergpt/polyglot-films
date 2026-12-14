# frozen_string_literal: true
require "fiddle/import"
module Backend
  extend Fiddle::Importer
  dlload File.expand_path(".work/ink.dylib", __dir__)
  extern "void start(int, int)"
  extern "void draw_batch(void*, long)"
  extern "void rgb(double)"
end

class Film
  include Math
  TAU = Math::PI*2
  ADD = 12
  OVER = 2
  SCREEN = 15
  MULTIPLY = 14
  def make_frame(t)
    @t=t
    @q=[]
    @grain=1.5
    layer(0)
    compose(t)
    flush
    Backend.rgb(@grain)
  end

  def flush
    bytes=@q.pack('d*')
    Backend.draw_batch(bytes,@q.length)
    @q=[]
  end

  def mod(a) ; a - a.floor ; end
  def sat(x) ; x<0 ? 0.0 : x>1 ? 1.0 : x ; end
  def mix(a,b,t) ; a+(b-a)*t ; end
  def smooth(a,b,x)
    t=sat((x-a).to_f/(b-a))
    t*t*(3-2*t)
  end
  def bell(x) ; exp(-x*x) ; end
  def hash1(n)
    x=(n*163761+875611)&0x7fffffff
    x=(((x^(x>>13))*1597334677)&0xffffffff)
    (x^(x>>17)) * (1.0/4294967296)
  end
  def noise(x)
    i=x.floor
    f=x-i
    mix(hash1(i),hash1(i+1),f*f*(3-2*f))*2-1
  end
  def fb(x)
    0.52*noise(x)+0.26*noise(x*2.14+310)+0.14*noise(x*4.26+50)+0.08*noise(x*8.5+125)
  end
  def tint(a,b,t)
    return a if t<=0
    return b if t>=1
    ar=a>>16; ag=(a>>8)&255; ab=a&255
    (mix(ar,b>>16,t).round<<16)|(mix(ag,(b>>8)&255,t).round<<8)|mix(ab,b&255,t).round
  end
  def palette(cols,x)
    x=sat(x)*(cols.size-1)
    i=x.floor
    return cols.last if i>=cols.size-1
    tint(cols[i],cols[i+1],x-i)
  end
  def lg(x,y,u,v,*steps)
    gradient([2,x,y,u,v],steps)
  end
  def rg(x,y,r,*steps)
    gradient([3,x,y,x,y,r],steps)
  end
  def gradient(a,steps)
    a << steps.size
    steps.each_with_index do |s,i|
      if s.is_a?(Array)
        a.push(s[0],s[1],s[2] || 1)
      else
        a.push(i.to_f/(steps.size-1),s,1)
      end
    end
    a
  end
  def ink(c,a=1)
    if c.is_a? Array
      @q.concat(c)
    else
      @q.push(1,c,a)
    end
  end
  def path0(pts)
    @q.push(4,pts[0],pts[1])
    i=2
    while i<pts.length
      p=pts[i]
      if p.is_a? Array
        @q.push(p.size==6 ? 6 : p.size==2 ? 5 : 4)
        @q.concat(p)
      elsif p==:z
        @q<<7
      else
        @q.push(5,p,pts[i+1]);i+=1
      end
      i+=1
    end
  end
  def path(pts,c,w=0,a=1)
    ink(c,a)
    path0(pts)
    @q.push(8,w)
  end
  def trace(pts,c,w=0,a=1)
    ink(c,a)
    @q.push(20,pts.length/2).concat(pts)<<w
  end
  def line(x,y,u,v,c,w=1,a=1)
    ink(c,a)
    @q.push(4,x,y,5,u,v,8,w)
  end
  def bez(x,y,x1,y1,x2,y2,x3,y3,c,w=1,a=1)
    ink(c,a)
    @q.push(4,x,y,6,x1,y1,x2,y2,x3,y3,8,w)
  end
  def rect(x,y,w,h,c,a=1,border=0)
    ink(c,a)
    @q.push(9,x,y,w,h,border)
  end
  def screen(c,a=1)
    rect(0,0,1920,1080,c,a)
  end
  def oval(x,y,w,h,c,a=1,r=0,border=0)
    ink(c,a)
    @q.push(10,x,y,w,h,r,border)
  end
  def dot(x,y,r,c,a=1)
    ink(c,a)
    @q.push(10,x,y,r,r,0,0)
  end
  def halo(x,y,r,c,a=1)
    dot(x,y,r,rg(x,y,r,[0,c,a],[0.36,c,a*0.42],[1,c,0]))
  end
  def save
    @q<<11
    yield
    @q<<12
  end
  def local(x,y,angle=0,s=1,sy=s)
    @q.push(11,14,x,y,angle,s,sy)
    yield
    @q<<12
  end
  def clip(pts)
    @q<<11
    path0(pts)
    @q<<13
    yield
    @q<<12
  end
  def layer(i,clear=true)
    @q.push(15,i,clear ? 1 : 0)
  end
  def paste(i,a=1,op=OVER,x=0,y=0)
    @q.push(16,i,a,op,x,y)
  end
  def blend(op=OVER) ; @q.push(19,op) ; end
  def blur(r,passes=3) ; @q.push(17,r,passes) ; end
  def warp(i,x,y,w,h,nx,ny)
    @q.push(18,x,y,w,h,nx,ny,i)
    (0..ny).each do |j|
      yy=y+h*j.to_f/ny
      (0..nx).each do |k|
        @q.concat(yield(x+w*k.to_f/nx,yy))
      end
    end
  end
  def cubic(p,t)
    s=1.0-t
    a=s*s*s;b=3*s*s*t;c=3*t*t*s;d=t*t*t
    [a*p[0]+b*p[2]+c*p[4]+d*p[6],a*p[1]+b*p[3]+c*p[5]+d*p[7]]
  end
  def smooth_path(pts)
    p=pts.flatten(1)
    q=p[0,2]
    (0...p.size-2).step(2) do |j|
      a=j==0 ? 0 : j-2
      b=j+4>=p.size ? j+2 : j+4
      q<<[p[j]+(p[j+2]-p[a])/6.0,p[j+1]+(p[j+3]-p[a+1])/6.0,
          p[j+2]-(p[b]-p[j])/6.0,p[j+3]-(p[b+1]-p[j+1])/6.0,p[j+2],p[j+3]]
    end
    q
  end
  def spline(pts,c,w=0,a=1)
    path(smooth_path(pts),c,w,a)
  end
  def vec(a,b,t)
    [mix(a[0],b[0],t),mix(a[1],b[1],t)]
  end
  def at(a,x,y) ; [a[0]+x,a[1]+y] ; end
  def dist(a,b) ; Math.hypot(a[0]-b[0],a[1]-b[1]) ; end
end
