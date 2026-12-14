# frozen_string_literal: true
require 'fiddle/import'
module Paint
  extend Fiddle::Importer
  dlload File.expand_path('.work/raster.dylib', __dir__)
  extern 'void geometry(int, int, int, void*, void*)'
  extern 'void texture(int, int, void*)'
  extern 'void raster(int, int, int, void*, void*, void*)'
end

class Workshop
  include Math
  TAU=Math::PI*2
  O=[0.0,0.0,0.0].freeze
  X=[1.0,0.0,0.0].freeze
  Y=[0.0,1.0,0.0].freeze
  Z=[0.0,0.0,1.0].freeze
  I=[X,Y,Z].freeze
  WHITE=[1.0,1.0,1.0].freeze
  def add(a,b)
    [a[0]+b[0],a[1]+b[1],a[2]+b[2]]
  end
  def sub(a,b)
    [a[0]-b[0],a[1]-b[1],a[2]-b[2]]
  end
  def mul(a,f)
    [a[0]*f,a[1]*f,a[2]*f]
  end
  def mad(a,b,f)
    [a[0]+b[0]*f,a[1]+b[1]*f,a[2]+b[2]*f]
  end
  def dot(a,b)
    a[0]*b[0]+a[1]*b[1]+a[2]*b[2]
  end
  def cross(a,b)
    [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
  end
  def len(a)
    sqrt(dot(a,a))
  end
  def nrm(a)
    mul(a,1.0/[len(a),1e-9].max)
  end
  def mix(a,b,f)
    (b-a)*f+a
  end
  def color(a)
    return a if a.is_a?(Array)
    @palette[a]||=[(a>>16)/255.0,(a>>8&255)/255.0,(a&255)/255.0]
  end
  def blend(a,b,f)
    a=color(a); b=color(b)
    [mix(a[0],b[0],f),mix(a[1],b[1],f),mix(a[2],b[2],f)]
  end
  def sat(x)
    x.clamp(0.0,1.0)
  end
  def smooth(a,b,x)
    r=sat((x-a)/(b-a))
    r*r*(3-2*r)
  end
  def peak(a,b,c,x)
    smooth(a,b,x)*smooth(c,b,x)
  end
  def rx(a)
    s=sin(a);c=cos(a);[X,[0,c,s],[0,-s,c]]
  end
  def ry(a)
    s=sin(a);c=cos(a);[[c,0,-s],Y,[s,0,c]]
  end
  def rz(a)
    s=sin(a);c=cos(a);[[c,s,0],[-s,c,0],Z]
  end
  def transform(b,p)
    [b[0][0]*p[0]+b[1][0]*p[1]+b[2][0]*p[2],
     b[0][1]*p[0]+b[1][1]*p[1]+b[2][1]*p[2],
     b[0][2]*p[0]+b[1][2]*p[1]+b[2][2]*p[2]]
  end
  def compose(a,b)
    [transform(a,b[0]),transform(a,b[1]),transform(a,b[2])]
  end
  def scale(b,s)
    [mul(b[0],s[0]),mul(b[1],s[1]),mul(b[2],s[2])]
  end
  def group(position,orientation=I)
    orig=@origin;basis=@basis
    @origin=add(orig,transform(basis,position));@basis=compose(basis,orientation)
    yield
    @origin=orig;@basis=basis
  end
  def spline(rows,t)
    n=rows.length-1
    s=sat(t)*n
    i=[s.to_i,n-1].min
    u=s-i
    a=rows[[0,i-1].max];b=rows[i];c=rows[i+1];d=rows[[i+2,n].min]
    ca=-0.5*u*(1-u)**2
    cb=1.0+u*u*(1.5*u-2.5)
    cc=u*(0.5+u*(2-1.5*u))
    cd=0.5*u*u*(u-1)
    Array.new(b.length){|j|ca*a[j]+cb*b[j]+cc*c[j]+cd*d[j]}
  end
  # Intrinsic material parameters, RGB multipliers and mesh data
  def material(gloss: 32,spec: 0.08,fuzz: 0.0,emit: 0.0,cast:1,receive:1,ao:1,metal:0,map:-1,contrast:0)
    [gloss,spec,fuzz,emit,cast,receive,ao,metal,map,contrast]
  end
  def initialize
    @palette={}
    @models={}
    @circular={}
    @patterns=0
    @matte=material
    @sky=material(spec:0,emit:1,cast:0,receive:0,ao:0)
    @lit=material(spec:0,emit:1.7,cast:0,receive:0,ao:0)
  end
  def frame_begin
    @origin=O;@basis=I
    @batch=[]
    @fresh=0
  end
  def pattern(n)
    t=Array.new(n*n){|k|yield((k%n).fdiv(n),(k/n).fdiv(n))}
    Paint.texture(@patterns,n,t.pack('f*'))
    @patterns+=1
    @patterns-1
  end
  def grid(key,nu,nv,wrap_u=true,wrap_v=false)
    if key.nil?
      @fresh+=1
      key=@fresh
    elsif @models.key?(key)
      return @models[key]
    end
    id=(@models[key]||=@models.length)
    ulen=nu+(wrap_u ? 0 : 1)
    vlen=nv+(wrap_v ? 0 : 1)
    va=[];ix=[]
    vlen.times do |j|
      v=j.fdiv(nv)
      ulen.times do |i|
        u=i.fdiv(nu)
        pos,norm,col,uv=yield(u,v,i,j)
        va.concat(pos).concat(norm||O).concat(col ? color(col) : WHITE)
        uv ? va.concat(uv) : va.push(u,v)
        if j<nv && i<nu
          a=j*ulen+i;b=j*ulen+(i+1)%ulen;c=(j+1)%vlen*ulen+(i+1)%ulen;d=(j+1)%vlen*ulen+i
          ix.push(a,b,c,c,d,a)
        end
      end
    end
    Paint.geometry(id,va.length/11,ix.length/3,va.pack('f*'),ix.pack('i*'))
    id
  end
  def put(id,col,mat=@matte,pos=O,basis=I)
    w=compose(@basis,basis)
    n=[cross(w[1],w[2]),cross(w[2],w[0]),cross(w[0],w[1])]
    @batch<<id
    @batch.concat(add(@origin,transform(@basis,pos)))
    w.each{|a|@batch.concat(a)}
    n.each{|a|@batch.concat(a)}
    @batch.concat(color(col)).concat(mat)
  end
  def frame_out(w,h,params)
    raise "Model data" unless @batch.length%35==0
    out="\0".b*(w*h*3)
    Paint.raster(w,h,@batch.length/35,params.flatten.pack('f*'),@batch.pack('f*'),out)
    STDOUT.write(out)
  end
  def ball(p,r,col,mat=@matte,orientation=I,n=24)
    id=grid([:ball,n],n,n/2) do |u,v|
      a=TAU*u;t=(v-0.5)*(PI-0.0001);c=cos(t)
      q=[c*cos(a),sin(t),c*sin(a)]
      [q,q]
    end
    put(id,col,mat,p,scale(orientation,r.is_a?(Array) ? r : [r,r,r]))
  end
  def cylinder(a,b,r,col,mat=@matte,n=12)
    axis=sub(b,a)
    normal=nrm(axis)
    right=nrm(cross(normal,normal[2].abs>0.9 ? X : Z))
    back=cross(right,normal)
    id=grid([:rod,n],n,3) do |u,v,i,j|
      c=cos(u*TAU);s=sin(u*TAU)
      rad=(j==0 || j==3) ? 0.0001 : 1.0
      norm= j==0 ? [0,-1,0] : (j==3 ? Y : [c,0,s])
      [[c*rad,j<2 ? 0 : 1,s*rad],norm]
    end
    put(id,col,mat,a,[mul(right,r),axis,mul(back,r)])
  end
  def torus(p,r,t,col,mat=@matte,orientation=I,n=72,m=10)
    id=grid([:ring,r,t,n,m],n,m,true,true) do |u,v|
      c=cos(u*TAU);s=sin(u*TAU);x=cos(v*TAU);y=sin(v*TAU)
      [[c*(r+t*x),s*(r+t*x),t*y],[c*x,s*x,y]]
    end
    put(id,col,mat,p,orientation)
  end
  def loft(key,rows,n=28,steps=44,&tint)
    row=nil
    grid(key,n,steps) do |u,v,i,j|
      row=spline(rows,v) if i.zero?
      c=cos(u*TAU);s=sin(u*TAU)
      p=[row[0]+row[3]*c+row[6]*s,row[1]+row[4]*c+row[7]*s,row[2]+row[5]*c+row[8]*s]
      [p,nil,tint && tint.call(v,c,s,row)]
    end
  end
  def pipe(key,rows,col,mat=@matte,n=12,steps=20,up=Z)
    base=side=axis=r=nil
    id=grid(key,n,steps) do |u,v,i,j|
      if i.zero?
        a=spline(rows,v)
        base=a[0,3];r=a[3]
        t=nrm(sub(spline(rows,v+0.001),spline(rows,v-0.001)))
        side=mul(nrm(cross(t,up)),r);axis=mul(nrm(cross(side,t)),a[4]||r)
      end
      [mad(mad(base,side,cos(u*TAU)),axis,sin(u*TAU))]
    end
    put(id,col,mat)
  end
end
