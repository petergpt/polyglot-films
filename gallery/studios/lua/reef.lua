-- Modular marine geology and living surfaces. Every colony is grown here from a seed.
local R={}
local function palette(t)
  local p={}
  for i,c in ipairs(t) do p[i]=rgb(c) end
  return p
end

function R.fan(seed,depth)
  local out={}
  local rng=rng(seed)
  local function branch(x,y,z,a,r,len,n)
    local lean=rng(-.15,.15)
    local b=a+rng(-.11,.11)
    local xx,yy,zz=x+sin(b)*len,y+cos(b)*len,z+lean*len
    local thick=n<=1 and r*.06 or r*.72
    local seg=tube(4,3,function(t)
      local c=.76+.35*t
      return lerp(x,xx,t)+.022*len*sin(pi*t),lerp(y,yy,t),lerp(z,zz,t),lerp(r,thick,t),
        c,c*(1+.42*sq(1-n/depth)),c
    end)
    out[#out+1]=seg
    if n<=1 then return end
    local split=rng(.22,.58)
    local side=cos(a)>.16 and (a*.9) or (a*.82)
    branch(xx,yy,zz,side+split,r*.71,len*rng(.69,.91),n-1)
    branch(xx,yy,zz,side-split*rng(.78,1.1),r*.72,len*rng(.68,.9),n-1)
    if n>2 and (n%3==0 or rng()<.11) then
      branch(lerp(x,xx,.68),lerp(y,yy,.68),lerp(z,zz,.68),side+rng(-.19,.19),r*.62,len*.81,n-2)
    end
  end
  branch(0,0,0,0,.034,.29,depth)
  return out
end

function R.branches(seed,depth)
  local out={}
  local random=rng(seed)
  local function limb(x,y,z,ang,f,r,len,n)
    local X,Y,Z=x+sin(ang)*f*len,y+len*sqrt(1-f*f),z+cos(ang)*f*len
    local a=random(.8,1.1)
    local seg=tube(6,4,function(t)
      local tip=n==1 and smooth(.1,1,t) or 0
      local q=r*(1-.22*t)*sqrt(1-.999*tip^2)
      local c=a*(.64+.22*t+.44*(1-n/depth))
      return lerp(x,X,t)+sin(t*pi)*r*.32,lerp(y,Y,t),lerp(z,Z,t),q,
        c+tip*.65,c+tip*1.36,c+tip*1.25,tip*.22
    end)
    out[#out+1]=seg
    if n<=1 then return end
    local forks=n>=3 and 3 or 2
    for i=1,forks do
      local d=i==1 and 1 or random(.5,1)
      local p=ang+(i-1)*tau/forks+random(-.4,.4)
      limb(lerp(x,X,d),lerp(y,Y,d),lerp(z,Z,d),p,random(.27,.91),r*.68,len*random(.55,.86),n-1)
    end
  end
  for i=1,5 do limb(0,0,0,tau*i/5,random(.34,.83),.077,random(.36,.49),depth) end
  return out
end

function R.multi(items,m,mat,c,alpha)
  for _,id in ipairs(items) do put(m,id,mat,c,alpha) end
end

function R.build()
  R.stone=material{spec=.038,shine=.13,rough=.84,bump=.69,frequency=5,rim=.009,ambient=.86}
  R.sand=material{spec=.039,rough=.48,bump=.19,frequency=22,rim=.002}
  R.living=material{spec=.09,shine=.19,rough=.46,bump=.29,frequency=2,rim=.08,back=.26}
  R.soft=material{spec=.06,shine=.3,rough=.23,bump=.23,rim=.09,back=.37,emit=.15,shadow=0}
  R.pore=material{spec=.06,rough=.81,bump=.6,frequency=4,back=.12,rim=.082,emit=.08}
  R.rocks={}
  for k=1,4 do
    R.rocks[k]=ellipsoid(17+k,12,function(x,y,z,u,v)
      local a=noise(x*2,y*2,z*2+11*k,4)
      local b=noise(x*5,y*4,z*5+7*k,3)
      local q=1+(a-.5)*.61+(b-.5)*.12
      local l=(.45+.64*b+.31*a)*(1+.15*y)
      return x*q,y*q,z*q,l,l*(.88+.17*a),l*(.79+.29*b)
    end)
  end
  R.fans={R.fan(235,7),R.fan(302,6)}
  R.corals={R.branches(356,4),R.branches(83,3)}
  R.plate=mesh(44,9,function(u,v)
    local a=tau*u
    local r=(.016+.984*v)*(1+.12*sin(5*a)+.11*sin(3*a+.6)+.037*sin(17*a))
    local x,z=r*sin(a),r*cos(a)
    local h=.14*v+.06*v*v*sin(7*a)+.18*noise(2*x,2*z,2,3)+.11*v^5
    local c=.56+.31*noise(x*12,z*12,4)+.64*v^18
    return x,h,z,c,c*(1+.51*v^18),c
  end,true)
  R.sponge=mesh(23,10,function(u,v,j,i)
    local a=tau*u
    local x,y,z=cos(a),min(1,v*1.25),sin(a)
    local q=(.12+.035*sin(y*pi)+.08*y^5)*(1+.07*sin(a*7+y)+.07*sin(a*3+y*3))
    local l=(.45+.61*y)*(1+.19*sin(a*13+y*2))
    if i==8 then q=q*.96;l=l*1.45 end
    if i==9 then q=q*.725;y=.972;l=l*.83 end
    if i==10 then q=q*.18;y=.36;l=l*.022 end
    local h=y*(1+.082*x+.031*sin(4*a))
    return x*q+.15*y*y,h,z*q,l,l,l
  end,true)
  R.stones=palette{0x6d6550,0x504e3e,0x617979,0x965e46,0x5e5943,0x4a4f3e,0x887158}
  R.acropora=palette{0xff6331,0xf15938,0xe5ae5d,0xed9268,0xbd68ae,0xd85764,0xefa35d,0xdf6780}
  R.foliage=palette{0x892e3f,0xfa6c42,0xce4731,0xff8d50,0xe34c37,0xc4814d,0xf68146}
  R.sponges=palette{0xfcaf3d,0xff642c,0xb889a3,0xbd5479,0xff9633}
end

function R.floor(w,d,cx,cz,height,n)
  local N=n or 92
  return mesh(N,N,function(u,v)
    local x,z=(u-.5)*w+cx,(v-.5)*d+cz
    local h=height(x,z)
    local a=noise(x*1.4,z*1.4,823,4)
    local b=noise(x*.38,z*.38,33,3)
    local c=.56+.32*a+.28*b
    return x,h,z,c,c*(.88+.19*a),c*(.74+.35*b)
  end)
end

function R.mound(seed,x,y,z,scale,detail,palette)
  local random=rng(seed)
  local function pick(p) return p[1+floor(random(#p))] end
  local g=pose(x,y,z,0,0,0,scale)
  local surface=palette or R.stones
  local rockScale=detail>=2 and 1 or .91
  put(child(g,0,.04,0,random(tau),.14,-.07,1.24,.66,1.16),pick(R.rocks),R.stone,pick(surface))
  for i=1,3+2*detail do
    local a=random(tau)
    local r=random(.1,1)
    local px,pz=r*sin(a),r*cos(a)
    local y=.27+.3*(1-r)
    local s=random(.15,.46)*rockScale
    put(child(g,px,y,pz,a,random(-.3,.3),random(-.42,.42),s*1.3,s,s*1.4),pick(R.rocks),R.stone,pick(surface))
  end
  for i=1,2+detail do
    local a=random(tau)
    local x,z=random(.4,.95)*sin(a),random(.4,.95)*cos(a)
    local y=random(.32,.46)
    local s=random(.13,.36)
    local c=pick(R.foliage)
    for k=1,random(2,5) do
      local ss=s*(1+.15*k)
      put(child(g,x,.053*k+y,z,a+k*.3,random(-.24,.28),.08,ss,ss,ss*.88),R.plate,R.living,c)
    end
  end
  if detail<1 then return end
  for i=1,1+detail do
    local a=random(tau)
    local q=pick(R.sponges)
    local X,Z=random(-.82,.82),random(-.91,.21)
    local s=random(.34,.63)
    for j=1,5 do
      local f=j*tau/5
      local r=random(.62,1.23)*s
      put(child(g,X+.11*cos(f),.42,Z+.11*sin(f),a+f,random(-.33,.33),random(-.24,.23),s,r,s),R.sponge,R.pore,q)
    end
  end
  local m=child(g,.31,.4,.12,random(tau),.09,.15,random(.53,.94))
  R.multi(R.corals[detail>1 and 1 or 2],m,R.soft,pick(R.acropora))
  if detail>1 then
    R.multi(R.fans[1],child(g,-.36,.47,.14,random(-.65,.65),.12,random(-.51,.5),random(.82,1.21)),R.soft,pick(R.foliage))
  end
end

function R.pinnacles(seed,count,x,y,z,rx,ry,rz,colour)
  local random=rng(seed)
  for i=1,count do
    local X=x+random(-rx,rx)
    local Z=z+random(-rz,rz)
    local H=random(.29,1)*ry
    local s=random(.1,.23)*ry
    put(pose(X,y+H*.43,Z,random(tau),random(-.18,.2),random(-.17,.17),s,.78*H,s*1.04),R.rocks[i%4+1],R.stone,colour)
  end
end
return R
