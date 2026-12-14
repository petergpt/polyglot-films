# frozen_string_literal: true
require 'fiddle/import'
module Primitives
  extend Fiddle::Importer
  dlload File.expand_path('.work/primitives.dylib', __dir__)
  extern 'void setup(int,int)'
  extern 'void paint(int,int,void*)'
  extern 'void noise(int,double,double,double,int,double,int)'
  extern 'void blur(int,int,double,int)'
  extern 'void expr(int,int,void*,int,int,int,int)'
  extern 'void rgba_bytes(int,void*)'
end

# Array expressions are stored as a DAG and passed to the native block evaluator.
class Field
  attr_reader :index
  def initialize(program, index)
    @p, @index = program, index
  end
  def coerce(other)
    [@p.lit(other), self]
  end
  {:+ => 5, :- => 6, :* => 7, :/ => 8, min:9, max:10, atan2:20, ge:22}.each do |name,code|
    define_method(name){|other| @p.op(code, @index, @p.lit(other).index) }
  end
  {abs:11,sqrt:12,frac:13,floor:14,sin:15,cos:16,sat:17,smooth:18,exp:28}.each do |name,code|
    define_method(name){ @p.op(code, @index) }
  end
  def mix(other,t)
    @p.op(19,@index,@p.lit(other).index,@p.lit(t).index)
  end
  def **(power)
    @p.op(21,@index,0,0,power)
  end
  def -@
    self * -1
  end
  def sq
    self*self
  end
  def smoothstep(a,b)
    ((self-a)/(b-a)).smooth
  end
end
class Program
  def initialize(maps)
    @maps=maps
    @expr, @table = [], {}
  end
  def op(cmd, a=0, b=0, c=0, k=0)
    if [2,25,27].include?(cmd)
      raise ArgumentError,"Create noise map #{a} before sampling it" unless @maps[a]
    end
    if [1,24,26].include?(cmd)
      raise ArgumentError,"Layer out of range" unless (0...40).cover?(a)
    end
    args=[cmd,a,b,c,k]
    @table[args] ||= begin
      id=@expr.length/5
      @expr.concat(args)
      Field.new(self,id)
    end
  end
  def lit(v)
    v.is_a?(Field) ? v : op(0,0,0,0,v.to_f)
  end
  def x; op(3); end
  def y; op(4); end
  def xy; [x,y]; end
  def map(id,xx=nil,yy=nil)
    xx ? op(25,id,lit(xx).index,lit(yy).index) : op(2,id)
  end
  def pixel(id,channel=4,xx=nil,yy=nil)
    xx ? op(24,id,lit(xx).index,lit(yy).index,channel) : op(1,id,channel)
  end
  def rgb(id=0,xx=nil,yy=nil)
    [2,1,0].map{|c|pixel(id,c,xx,yy)}
  end
  def grad(id,ox,oy,c=4)
    op(26,id,c,ox,oy)-op(26,id,c,-ox,-oy)
  end
  def slope(id,ox=1,oy=0)
    op(27,id,0,ox,oy)-op(27,id,0,-ox,-oy)
  end
  def grain(seed=7)
    op(23,0,0,0,seed)-0.5
  end
  def emit(dst,fields)
    fields=fields+[1] if fields.length==3
    ids=fields.map{|v|lit(v).index}
    raise ArgumentError, "Too many operations in a single pass" if @expr.length>=7000
    Primitives.expr(dst, @expr.length/5, @expr.pack('d*'), *ids)
  end
end

class Atelier
  include Math
  TAU=2.0*PI
  DEG=PI/180.0
  OP={clear:0,source:1,over:2,atop:5,add:12,multiply:14,screen:15,overlay:16,darken:17,lighten:18}
  Ink=Struct.new(:data)
  def initialize(width,height)
    @w,@h=width,height
    @cache={}
    @maps={}
    @inks={}
    @pixels=Fiddle::Pointer.malloc(width*height*4)
    Primitives.setup(width,height)
  end
  def finish(src=0)
    check_layers(src)
    Primitives.rgba_bytes(src,@pixels)
    STDOUT.write(@pixels.to_s(@w*@h*4))
  end
  def check_layers(*ids)
    raise ArgumentError, "Use layer numbers 0 to 39" unless ids.all?{|i|i.is_a?(Integer) && (0...40).cover?(i)}
  end
  def shader(dst)
    check_layers(dst)
    s=Program.new(@maps)
    s.emit(dst,yield(s))
  end
  def noise(id,size,octaves=4,persistence=0.52,seed=1234,stretch=1,angle=0)
    check_layers(id)
    raise ArgumentError, "Noise needs a positive scale, stretch and octave count" if size<=0 || stretch<=0 || octaves<1
    Primitives.noise(id,size,stretch,angle,octaves,persistence,seed)
    @maps[id]=true
  end
  def blur(from,to,radius,passes=2)
    check_layers(from,to)
    Primitives.blur(from,to,radius,passes)
  end
  def once(key)
    return if @cache[key]
    yield
    @cache[key]=true
  end
  def layer(id=0,clear=true)
    check_layers(id)
    @d=clear ? [26] : []
    yield
    Primitives.paint(id,@d.length,@d.pack('d*'))
    @d=nil
  end
  def m(x,y); @d << 1 << x << y; end
  def l(x,y); @d << 2 << x << y; end
  def c(x,y,xx,yy,xxx,yyy); @d << 3 << x << y << xx << yy << xxx << yyy; end
  def z; @d << 4; end
  def newpath; @d << 0; end
  def subpath; @d << 31; end
  def arc(x,y,r,a,b); @d << (b>a ? 5 : 6) << x << y << r << a << b; end
  def rect(x,y,w,h); @d << 7 << x << y << w << h; end
  def save
    @d << 14
    yield
    @d << 15
  end
  def translate(x,y); @d << 16 << x << y; end
  def rotate(a); @d << 17 << a; end
  def scale(x,y=x); @d << 18 << x << y; end
  def transform(a,b,c,d,e=0,f=0); @d << 30 << a << b << c << d << e << f; end
  def at(x,y,angle=0,sx=1,sy=sx)
    save do
      translate(x,y)
      rotate(angle) if angle!=0
      scale(sx,sy) if sx!=1 || sy!=1
      yield
    end
  end
  def clip; @d << 13; end
  def evenodd(value=true); @d << 21 << (value ? 1 : 0); end
  def cap(mode); @d << 27 << mode; end
  def dash(lengths=[],start=0); @d << 28 << lengths.size << start; @d.concat(lengths); end
  def operator(op); @d << 19 << OP.fetch(op); end
  def blend(op)
    save do
      operator(op)
      yield
    end
  end
  def paste(id,alpha=1,x=0,y=0); check_layers(id); @d << 25 << id << x << y << alpha; end
  def mask(id,color,x=0,y=0)
    check_layers(id)
    ink(color)
    @d << 29 << id << x << y
  end
  def rgba(col)
    return col if col.is_a?(Array)
    @inks[col] ||= begin
      n=col.is_a?(String) ? col.hex : col
      [((n>>16)&255)/255.0,((n>>8)&255)/255.0,(n&255)/255.0,1]
    end
  end
  def alpha(col,a)
    v=rgba(col)
    [v[0],v[1],v[2],v[3]*a]
  end
  def mix(a,b,t)
    av,bv=rgba(a),rgba(b)
    4.times.map{|i|av[i]+(bv[i]-av[i])*t}
  end
  def tint(a,k)
    v=rgba(a)
    [v[0]*k,v[1]*k,v[2]*k,v[3]]
  end
  def ink(color)
    if color.is_a?(Ink)
      @d.concat(color.data)
    else
      @d << 8
      @d.concat(rgba(color))
    end
  end
  def gradient(header,colors)
    data=header << colors.length
    if colors.is_a?(Hash)
      colors.each{|x,col|data << x; data.concat(rgba(col))}
    else
      colors.each_with_index{|col,i|data << i.to_f/(colors.length-1); data.concat(rgba(col))}
    end
    Ink.new(data)
  end
  def linear(x0,y0,x1,y1,*colors)
    gradient([23,x0,y0,x1,y1],colors.length==1 ? colors[0] : colors)
  end
  def radial(x,y,r,*colors)
    gradient([24,x,y,0,x,y,r],colors.length==1 ? colors[0] : colors)
  end
  def paint(col,amount=1)
    ink(col)
    @d << 20 << amount
  end
  def fill(col,keep=false); ink(col); @d << (keep ? 12 : 10); end
  def stroke(col,width=1,keep=false)
    ink(col)
    @d << 9 << width << (keep ? 22 : 11)
  end
  def finish_path(col,edge=nil,width=1)
    fill(col,edge) if col
    stroke(edge,width) if edge
  end
  def shape(col,edge=nil,width=1)
    newpath
    yield
    z
    finish_path(col,edge,width)
  end
  def line(color,width=1)
    newpath
    yield
    stroke(color,width)
  end
  def segment(x,y,u,v,col,width=1)
    m(x,y)
    l(u,v)
    stroke(col,width)
  end
  def curve(color,width,*coords)
    m(coords[0],coords[1])
    c(*coords[2,6])
    stroke(color,width)
  end
  def chain(pts)
    m(*pts.first)
    j=1
    while j<pts.length
      l(*pts[j])
      j+=1
    end
  end
  def path(pts,col,width=1)
    chain(pts)
    stroke(col,width)
  end
  def polygon(pts,col,edge=nil,width=1)
    chain(pts)
    z
    finish_path(col,edge,width)
  end
  def box(x,y,w,h,color,edge=nil,width=1)
    rect(x,y,w,h)
    finish_path(color,edge,width)
  end
  def circle(x,y,r)
    subpath
    arc(x,y,r,0,TAU)
    z
  end
  def disk(x,y,r,col,edge=nil,width=1)
    circle(x,y,r)
    finish_path(col,edge,width)
  end
  def ellipse(x,y,rx,ry,a=0)
    at(x,y,a,rx,ry){circle(0,0,1)}
  end
  def oval(x,y,rx,ry,col,edge=nil,width=1,a=0)
    ellipse(x,y,rx,ry,a)
    finish_path(col,edge,width)
  end
  def soften(x,y,r,color,opacity)
    disk(x,y,r,radial(x,y,r,alpha(color,opacity),alpha(color,0)))
  end
  def star(x,y,r,ratio,n,col,edge=nil,width=1,a=0)
    pts=(2*n).times.map do |i|
      theta=a+i*PI/n
      rr=i.even? ? r : ratio*r
      [x+rr*cos(theta),y+rr*sin(theta)]
    end
    polygon(pts,col,edge,width)
  end
  def glint(x,y,r,col='fffadd',opacity=1,a=0)
    return if opacity<0.003 || r<0.1
    at(x,y,a) do
      soften(0,0,r*0.68,col,opacity*0.36)
      2.times do
        shape(alpha(col,opacity)) do
          m(-r,0); c(-0.02*r,-0.02*r,-0.03*r,-0.03*r,0,-r*0.1)
          c(r*0.025,-r*0.025,r*0.03,-r*0.02,r,0)
          c(r*0.03,r*0.02,r*0.025,r*0.025,0,r*0.1)
          c(-r*0.025,r*0.025,-r*0.03,r*0.02,-r,0)
        end
        rotate(PI/2)
        r*=0.7
      end
    end
  end
  def clamp(x)
    x<0 ? 0.0 : x>1 ? 1.0 : x
  end
  def ease(t)
    t=clamp(t)
    t*t*(3-2*t)
  end
  def smooth(a,b,t)
    ease((t-a).to_f/(b-a))
  end
  def lerp(a,b,t); a+(b-a)*t; end
  def point(a,b,t); [lerp(a[0],b[0],t),lerp(a[1],b[1],t)]; end
  def bez(a,b,c,d,t)
    u=1-t
    2.times.map{|j| a[j]*u**3+3*b[j]*t*u*u+3*c[j]*t*t*u+d[j]*t**3}
  end
  def coords(x,y,r,theta); [x+r*cos(theta),y+r*sin(theta)]; end
  def ring(x,y,r,a,b,color,width=1)
    subpath
    arc(x,y,r,a,b)
    stroke(color,width)
  end
  def samples(n); (0..n).map{|j|yield(j.to_f/n)}; end
end
