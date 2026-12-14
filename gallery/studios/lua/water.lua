-- World space uses metres, with y up and positive z away from the opening camera.
D=depth
pi=math.pi
tau=2*pi
sin,cos,exp,sqrt,abs,min,max,floor,atan=math.sin,math.cos,math.exp,math.sqrt,math.abs,math.min,math.max,math.floor,math.atan
noise=D.noise
mesh,draw,material,texture,sprite,light=D.mesh,D.draw,D.material,D.texture,D.sprite,D.light
function clamp(t) return min(1,max(0,t)) end
function lerp(a,b,t) return a+(b-a)*t end
function smooth(a,b,t) t=clamp((t-a)/(b-a));return t*t*(3-2*t) end
function gauss(t) return exp(-t*t) end
function sq(x) return x*x end
function rng(seed)
  local x=seed
  return function(a,b)
    x=(x*1664525+1013904223)&0xffffffff
    local u=x*2.3283064365386963e-10
    if b then return a+(b-a)*u end
    return u*(a or 1)
  end
end
function rgb(hex,gain)
  local k=(gain or 1)/(255*255)
  return {sq((hex>>16)&255)*k,sq((hex>>8)&255)*k,sq(hex&255)*k}
end
function tint(c,k) return {c[1]*k,c[2]*k,c[3]*k} end
function hue(a,b,k) return {lerp(a[1],b[1],k),lerp(a[2],b[2],k),lerp(a[3],b[3],k)} end
function colour(c,k) k=k or 1;return c[1]*k,c[2]*k,c[3]*k end
function unit(x,y,z)
  local f=1/sqrt(max(1e-20,x*x+y*y+z*z))
  return x*f,y*f,z*f
end
function cross(x,y,z,X,Y,Z) return y*Z-z*Y,z*X-x*Z,x*Y-y*X end
function affine(x,y,z,xx,xy,xz,yx,yy,yz,zx,zy,zz)
  return {xx,yx,zx,x, xy,yy,zy,y, xz,yz,zz,z}
end
function pose(x,y,z,a,b,c,sx,sy,sz)
  a,b,c=a or 0,b or 0,c or 0
  sx,sy,sz=sx or 1,sy or sx or 1,sz or sx or 1
  local sa,ca,sb,cb,sc,cc=sin(a),cos(a),sin(b),cos(b),sin(c),cos(c)
  return {
    sx*(ca*cc-sa*sb*sc),sy*(-ca*sc-sa*sb*cc),sz*sa*cb,x,
    sx*cb*sc,sy*cb*cc,sz*sb,y,
    sx*(-sa*cc-ca*sb*sc),sy*(sa*sc-ca*sb*cc),sz*ca*cb,z
  }
end
function transform(m,x,y,z)
  if not m then return x,y,z end
  return m[1]*x+m[2]*y+m[3]*z+m[4],m[5]*x+m[6]*y+m[7]*z+m[8],m[9]*x+m[10]*y+m[11]*z+m[12]
end
function times(m,n)
  if not m then return n end
  local r={}
  for i=0,8,4 do
    for j=1,4 do r[i+j]=m[i+1]*n[j]+m[i+2]*n[j+4]+m[i+3]*n[j+8]+(j==4 and m[i+4] or 0) end
  end
  return r
end
function put(m,id,mat,c,a)
  if c then draw(id,mat,m,c[1],c[2],c[3],a or 1) else draw(id,mat,m) end
end
function child(m,x,y,z,a,b,c,sx,sy,sz) return times(m,pose(x,y,z,a,b,c,sx,sy,sz)) end
function ellipsoid(n,h,fn)
  return mesh(n,h,function(u,v,i,j)
    local a,b=u*tau,(v-.5)*pi
    local x,y,z=cos(b)*cos(a),sin(b),cos(b)*sin(a)
    if fn then return fn(x,y,z,u,v,i,j) end
    return x,y,z
  end,true)
end
function bead(m,mat,c,x,y,z,rx,ry,rz,a,b,g,lod,alpha)
  put(child(m,x,y,z,a,b,g,rx,ry,rz),lod or orb,mat,c,alpha)
end
function line(m,mat,c,x,y,z,X,Y,Z,ra,rb,segments)
  local vx,vy,vz=X-x,Y-y,Z-z
  local ax,ay,az=unit(vx,vy,vz)
  local bx,by,bz=unit(cross(ax,ay,az,.197,.963,.052))
  local cx,cy,cz=cross(ax,ay,az,bx,by,bz)
  local p=affine(x,y,z,bx*ra,by*ra,bz*ra,vx,vy,vz,cx*ra,cy*ra,cz*ra)
  put(times(m,p),segments or rod,mat,c,rb)
end
-- Parallel transport keeps the outside of a swept tube aligned across bends.
function tube(n,k,fn)
  local nodes={}
  for j=0,k do nodes[j]={fn(j/k,j)} end
  local bx,by,bz=0,0,1
  for j=0,k do
    local p=nodes[j]
    local a,b=nodes[max(0,j-1)],nodes[min(k,j+1)]
    local dx,dy,dz=unit(b[1]-a[1],b[2]-a[2],b[3]-a[3])
    if abs(bx*dx+by*dy+bz*dz)>.999 then bx,by,bz=1,0,0 end
    local cx,cy,cz=unit(cross(dx,dy,dz,bx,by,bz))
    bx,by,bz=cross(cx,cy,cz,dx,dy,dz)
    local r=p[4]
    p.a,p.b,p.c=bx*r,by*r,bz*r
    r=p[9] or r
    p.d,p.e,p.f=cx*r,cy*r,cz*r
  end
  return mesh(n,k,function(u,v,i,j)
    local p=nodes[j]
    local a,b=cos(tau*u),sin(tau*u)
    return p[1]+a*p.a+b*p.d,p[2]+a*p.b+b*p.e,p[3]+a*p.c+b*p.f,
      p[5] or 1,p[6] or 1,p[7] or 1,p[10] or 1,u,v,p[8] or 0
  end,true)
end
function ring(n,k,r,minor,fn)
  return mesh(n,k,function(u,v)
    local a,b=tau*u,tau*v
    local q=r+minor*cos(b)
    local x,y,z=q*cos(a),minor*sin(b),q*sin(a)
    if fn then return fn(x,y,z,a,b) end
    return x,y,z
  end,true,true)
end
function point(m,x,y,z,r,c,a,kind,k)
  local X,Y,Z=transform(m,x,y,z)
  sprite(X,Y,Z,r,c[1],c[2],c[3],a or 1,kind or 0,k or 1)
end
function lamp(m,x,y,z,r,c)
  local X,Y,Z=transform(m,x,y,z)
  light(X,Y,Z,r,c[1],c[2],c[3])
end
function particles(seed,t,n,x0,y0,z0,w,h,d,c,dim,flow)
  local random=rng(seed)
  for i=1,n do
    local x=random(-.5,.5)*w+x0
    local y=random(-.5,.5)*h+y0
    local z=random(-.5,.5)*d+z0
    local r=(dim or .009)*(.23+random()^3)
    local phi=random(tau)
    local u=t*(flow or .7)
    local a=(.2+random()*.8)*(.68+.32*cos(u*3.8+phi))
    sprite(x+.09*sin(phi+u)+.19*u,y+.07*sin(phi+u+z)+u*.045,z+.15*cos(u+phi),r,c[1],c[2],c[3],a,0,2)
  end
end
function bubbles(seed,t,count,m,c,span,height,speed,size)
  local random=rng(seed)
  for i=1,count do
    local p=(random()+t*speed*(.82+random()*.36))%1
    local phase=6*p+random(tau)
    local d=(.25+.75*p)*span
    local x=random(-d,d)+.1*d*sin(phase*3)
    local z=random(-d,d)+.1*d*cos(phase*3)
    local r=size*(.14+.86*random()^3)*(1+.5*p)
    point(m,x,p*height,z,r,c,smooth(0,.08,p)*smooth(1,.91,p),2)
  end
end
function commons()
  orb=ellipsoid(22,13)
  ball=ellipsoid(40,24)
  pearl=ellipsoid(10,7)
  grainOrb=ellipsoid(6,4)
  rod=mesh(10,1,function(u,v) return cos(tau*u),v,sin(tau*u) end,true)
  tinyRod=mesh(5,1,function(u,v) return cos(tau*u),v,sin(tau*u) end,true)
  matte=material{spec=.07,rough=.08,rim=.04}
  wet=material{shine=.68,spec=.57,rim=.16,mirror=.25}
  blackGlass=material{shine=.62,spec=.87,rim=.04,mirror=.44}
  gleam=material{unlit=1,shadow=0}
  gold=material{spec=.99,rim=.12,shine=.53,mirror=.32,rough=.27,bump=.09,frequency=4}
end
