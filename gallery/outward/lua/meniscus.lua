-- A trapped-air pocket closes along the axis of the bottle. The bright lip
-- is sampled on a fine radial mesh so the lacy edge stays continuous.
local path=require("dive")
local function radius(f)
  local a=smooth(-1,14,f)
  local b=smooth(10,42,f)
  local c=smooth(28,46,f)
  return (.768-.441*a-.167*b)*(1-.993*c),(.761-.419*a-.153*b)*(1-.99*c)
end
local rings={}
for i=0,21 do rings[#rings+1]=i*.781/21 end
for i=1,52 do rings[#rings+1]=.781+.398*i/52 end
local C=require("camera")
local white={1.63,2.41,2.061}
return function(f,w,c)
  if f>=47 then return end
  local x,y,s,deg=path(f)
  local rx,ry=radius(f)
  local t=f/24
  local b=smooth(31,44,f)
  local ca,sa=cos(deg*pi/180),sin(deg*pi/180)
  local opening=smooth(0,10,f)
  local endSplash=gauss((f-37)*.29)
  local N=w>=1600 and 616 or 384
  local root={}
  for i=0,N do
    local a=tau*i/N
    local u,v=cos(a),sin(a)
    local k=2.61-.56*smooth(3,32,f)
    local p=(abs(u)^k+abs(v)^k)^(-1/k)
    local wave=.029*sin(3*a+t*4.1)+.021*cos(6*a-t*5.1)+.016*sin(9*a+3*t)
    local n=noise(4.7*u,4.7*v,t*2.37,3)
    local z=noise(15*u,15*v,t*2.76,3)
    local h=p*(1+wave+.118*(n-.5)+.048*(z-.5))
    local shade=.47+.53*cos(a+.51+1.41*t)^2
    local reflection=gauss((u+.64)*5)*smooth(.29,-.51,v)
    local motes=smooth(.47,.81,z)*.37+.74*smooth(.61,.83,n)
    root[i]={u=u,v=v,h=h,n=n,z=z,a=a,shade=shade,reflection=reflection,motes=motes}
  end
  -- Foam carried off the lip as the lens pulls away.
  local sea,width=C.project(c,.5,.5,2.821)
  local random=rng(2658)
  for j=1,467 do
    local a=random(tau)
    local lift=(random()+t*random(.27,.931))%1
    local r=(.079+.83*random()^4)*ry
    local h=root[floor(a/tau*N)].h
    local u=cos(a)*rx*h*(1+lift*.287)+.081*b
    local v=sin(a)*ry*h*(1+lift*.237)-.039*b-lift^2*.173
    u,v=x+u*ca-v*sa*9/16,y+u*sa*16/9+v*ca
    local k=smooth(0,.09,lift)*smooth(1,.41,lift)*smooth(.001,.037,ry)
    local radius=width*min(.0091,.029*r+.000717)*(1-.431*lift)
    point(sea,(u-.5)*width,(.5-v)*width*9/16,0,radius,white,k,j%3==1 and 0 or 2,7)
  end
  return mesh(N,#rings-1,function(_,__,i,j)
    local ray=root[i]
    local r=rings[j+1]
    local u,v=ray.u,ray.v
    local d=ray.h*r
    local dx=(rx*u*d+.081*b)*16/9
    local dy=ry*v*d-.039*b
    local U=x+(ca*dx-sa*dy)*(9/16)
    local V=y+sa*dx+ca*dy
    local phase=ray.a*16+8*t+3*sin(ray.a*7+t*2)
    local rip=.029*(ray.n-.5)+.013*sin(phase)*ray.z
    local edge=r+rip
    local rim=gauss((edge-.963)*87)
    local glint=gauss((edge-.907)*43)
    local crown=gauss((edge-1.023)*17)
    local foam=0
    if r>.788 then
      local a=ray.a
      local frost=noise(35.1*u*r,23.6*v*r,3.73*t+2.61*r,3)
      local swell=noise(11.1*u*r,7.3*v*r,1.46*t+3.91*r,3)
      foam=smooth(.54,.739,.57*frost+.43*swell)*gauss((r-.981)*8.19)
      local scar=gauss((edge-.934+.061*(swell-.5))*133)
      foam=foam+scar*.57*smooth(.39,.71,frost)
    end
    local light=min(1.681,ray.reflection*1.16+ray.motes+.061+endSplash*.49)
    local haze=opening*(.011+.019*smooth(3,37,f))
    local coverage=clamp(haze+(.177+.311*light)*glint+(.211+.779*light)*rim+
      .759*foam+.079*smooth(.681,.94,r)+smooth(.91,.993,edge))
    if r>=1.014 then coverage=1 end
    local dark=gauss((edge-.991)*69)
    local milk=.53*glint+.861*rim+.43*crown
    local tint=clamp((1-smooth(.94,1.154,r))*(.12+.431*light)+
      milk*(.461+.513*light)+1.43*foam+.241*dark)
    local over=tint*coverage
    local fader=(1-smooth(1.137,1.176,r))
    over=over*fader
    local silver=clamp(.34*ray.reflection+1.91*foam+milk*(.269+1.137*light))
    local wash=1-.51*dark
    local R=(.061+1.07*silver+.077*ray.n)*wash
    local G=(.613+.51*silver+.073*ray.shade)*wash
    local B=(.601+.491*silver+.117*ray.shade)*wash
    return U,V,coverage-over,clamp(R)*over,clamp(G)*over,clamp(B)*over,coverage
  end,true)
end
