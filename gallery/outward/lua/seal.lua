-- A young harbour seal. The long axis runs from the black tip of the nose
-- towards the hind flippers. Every skin ring has its own moving local frame.
local P={}
local plumage,fur,feet,skin,rostrum,iris,cornea,leather,muzzle
local obsidian={.0061,.0067,.0091}
local charcoal={.042,.036,.034}
local pearlWet={1.01,.89,.703}
local cream={1.21,1.104,.896}
local flank={.64,.591,.553}
local dark={.14,.114,.104}
local bristle={.791,.763,.639}

local function coat(w)
  -- Irregular dark rosettes with broken pale rims, then streaks of wet hair.
  local rand=rng(1162)
  local seeds={}
  local U,V=18,23
  for j=-1,V do
    local row={}
    for i=0,U-1 do
      row[i]={rand(.173,.861),rand(.24,.79),rand(.167,.49),rand(.191,.83),rand(.63,1.31)}
    end
    seeds[j]=row
  end
  return texture(w>=1600 and 704 or 384,w>=1600 and 744 or 401,function(u,v)
    local a=tau*u
    local x,y=cos(a),sin(a)
    local n=noise(x*5.17,y*5.17,27*v,4)
    local k=noise(x*17,y*17,63*v,3)
    local grain=noise(x*127,y*127,156*v,2)
    local px,py=u*U+.39*(k-.5),v*V+.51*(n-.5)
    local i0,j0=floor(u*U),floor(v*V)
    local stain,rim,mid=0,0,0
    for j=j0-1,j0+1 do
      local row=seeds[j]
      for i=i0-1,i0+1 do
        local s=row[i%U]
        local d=sqrt(sq(px-i-s[1])+sq(py-j-s[2])*s[5])/s[3]+.49*(grain-.51)+.57*(n-.5)
        stain=max(stain,smooth(1.074,.694,d)*s[4])
        rim=max(rim,gauss((d-1.14)*3.51))
        mid=max(mid,gauss(d*2.71)*s[4])
      end
    end
    local pattern=smooth(-.79,.064,y)*smooth(.143,.287,v)
    local k0=.47+.61*n+.344*k+.67*(grain-.449)
    local q=k0*(1+pattern*(.373*rim+.331*mid-1.027*stain))
    return q,q*(.917+.149*k),q*(.907+.226*k)
  end)
end

-- A continuously rounded muzzle. Reusing the same surface to place the
-- smile and every follicle keeps small details attached as the lips tuck in.
local function snout(a,b)
  local c=cos(b)
  local x,v,w=cos(a)*c,sin(b),sin(a)*c
  local cheek=gauss((abs(w)-.397)*3.71)
  local bridge=gauss(w*4.71)
  local X=-.202+.181*x*(1.027+.123*cheek-.071*bridge)
  local Y=-.056+.133*v+.026*bridge-.013*cheek+.071*w*w
  return X,Y,.271*w
end

function P.build(w)
  local maps=coat(w)
  plumage=material{texture=maps,spec=.173,shine=.73,bump=.193,rough=.31,frequency=4.1,
     rim=.103,wrap=.21,caustic=.371,back=.066}
  fur=material{spec=.119,rough=.41,bump=.22,shine=.51,rim=.093,frequency=1.1,wrap=.27,caustic=.53}
  feet=material{spec=.214,rough=.521,bump=.263,rim=.139,frequency=1.73,shine=.73}
  skin=material{rough=.23,bump=.097,spec=.141,rim=.073,shine=.37,caustic=.27}
  cornea=material{spec=.261,rim=.017,shine=.931,mirror=.113,ambient=.46}
  leather=material{spec=.27,shine=.763,rough=.531,bump=.239,frequency=.53,wrap=.161,caustic=.29}
  rostrum=ellipsoid(61,32,function(x,y,z)
    local k=.73+.271*y+.097*gauss((y-.47)*3)
    return .081*x-.078,.087*y+.036*abs(z)^.71-.016,.143*z*k
  end)
  muzzle=mesh(84,47,function(u,v)
    local a,b=tau*u,(v-.5)*pi
    local x,y,z=snout(a,b)
    local n=noise(x*32,y*41,z*29,3)
    local q=.731+.416*n+.241*y
    return x,y,z,q,q,q
  end,true)
  iris=mesh(72,19,function(u,v)
    local a=tau*u
    local x,y=cos(a),sin(a)
    local s=smooth(.604,.781,v)*smooth(.971,.813,v)
    local filaments=.87+.294*sin(39*a+2*v)+.24*sin(89*a-v)
    local c=s*filaments*(.71-.48*y)
    local glint=smooth(.193,.87,y)*(.32+.26*noise(13*x,7*y,v,3))
    return x*.109*v,y*.096*v,.066*sqrt(1-v*v),
      .0067+c*.47+.067*glint,.0079+.241*c+.171*glint,.0093+.047*c+.211*glint,1,u,v,.437*glint
  end,true)
end

-- Cubic Hermite interpolation with tangents expressed per frame.
local function interpolate(keys,x)
  local k=1
  while k<#keys-1 and keys[k+1][1]<x do k=k+1 end
  local a,b,c,d=keys[max(1,k-1)],keys[k],keys[k+1],keys[min(#keys,k+2)]
  local h=c[1]-b[1]
  local t=clamp((x-b[1])/h)
  local r={}
  for i=2,#b do
    local m=(c[i]-a[i])*h/(c[1]-a[1])
    local n=(d[i]-b[i])*h/(d[1]-b[1])
    r[i-1]=b[i]+t*(m+t*(3*(c[i]-b[i])-2*m-n+t*(2*(b[i]-c[i])+m+n)))
  end
  return table.unpack(r)
end
local course={
  {0,-5.1,-3.31,2.71,.631,.489,.113},
  {24,-2.74,-1.539,1.484,.469,.467,.041},
  {42,-1.849,-.916,.737,.407,.293,.09},
  {55,-.941,-.546,.221,.541,.241,-.091},
  {66,-.314,-.329,-.134,.531,.163,-.162},
  {73,.041,-.206,-.298,.457,.304,-.094},
  {78,.361,.051,-.387,.411,.527,-.046},
  {82,.454,.219,-.521,.413,.673,.093},
  {89,.617,.28,-.996,.743,.387,.214},
  {99,.551,.067,-1.991,1.147,-.181,.051},
  {111,.329,-.173,-2.891,1.461,-.298,-.231},
  {122,.173,-.291,-3.476,1.681,-.319,-.089},
  {134,-.131,-.261,-3.873,2.111,-.216,.213},
  {143,-.536,-.123,-3.893,2.684,-.031,.231}}
local profile={
  {0,.017,.009,.014},{.071,-.009,.069,.104},{.159,-.021,.154,.209},
  {.262,-.004,.216,.263},{.393,.019,.317,.331},{.539,.044,.365,.371},
  {.689,.031,.369,.373},{.836,.001,.356,.361},{1.06,-.041,.403,.413},
  {1.329,-.069,.461,.473},{1.639,-.066,.479,.469},{1.891,-.051,.436,.416},
  {2.174,-.026,.367,.336},{2.431,-.013,.261,.244},{2.686,.017,.149,.167},
  {2.912,.013,.086,.091},{3.064,.031,.011,.007}}
local N=123
local function spine(f)
  local x,y,z,a,b,bank=interpolate(course,f)
  local t=f/24
  local m=child(pose(x,y,z,a,0,b),0,0,0,0,bank,0)
  local phase=t*4.28
  local step=3.064/N
  local frames={}
  for j=0,N do
    local d=j*step
    local h=smooth(.57,2.89,d)
    local turn=smooth(75,124,f)
    local yaw=a+h*(.693*sin(phase-d*1.496)+.27*sin(phase*1.73-.89*d)-.781*turn)
    local rise=b*(1-.826*h)+.21*h*sin(phase*.77-d*1.91)+.094*h
    local g=child(pose(x,y,z,yaw,0,rise),0,0,0,0,bank+.25*h*sin(phase-.31*d),0)
    local cy,ry,rz=interpolate(profile,d)
    frames[j]={m=g,d=d,y=cy,ry=ry,rz=rz}
    x,y,z=transform(g,-step,0,0)
  end
  return frames,m
end
local function body(frames,t)
  local bodyMesh=mesh(73,N,function(u,v,i,j)
    local a=tau*u
    local s,c=sin(a),cos(a)
    local p=frames[j]
    local x,y,z=-p.d,p.y+p.ry*s,p.rz*c
    local eyes=gauss((x+.359)*6.71)*gauss((y-.141)*7.63)
    local cheek=gauss((x+.318)*4.41)*gauss((y+.063)*7.54)
    local brow=gauss((x+.399)*6.61)*gauss((y-.241)*15.3)
    local crease=gauss((x+.81)*6.49)*.017*cos(53*x+2*s)
    local undulate=1+.019*gauss((v-.424)*5.71)*sin(t*3.67)
    local r=undulate-.086*eyes+.051*brow+.021*cheek+crease
    local X,Y,Z=transform(p.m,0,y*r,z*r)
    local mask=smooth(.561,-.501,s)+.23*smooth(.27,.02,v)
    local pigment=hue(dark,flank,clamp(mask))
    pigment=hue(pigment,cream,smooth(.079,-.81,s)*.761)
    pigment=hue(pigment,pearlWet,.427*cheek)
    local q=1-.54*eyes+.34*brow
    return X,Y,Z,pigment[1]*q,pigment[2]*q,pigment[3]*q,1,u,v
  end,true)
  put(nil,bodyMesh,plumage)
end
local function paw(base,side,t,rear)
  local swing=sin(t*3.713+.61)
  local function shape(a,v)
    local r=cos(a)
    local chord=(rear and .176 or .137)*(.761+.374*sin(v*pi))
    local edge=sqrt(1-(rear and .411 or .964)*v^5)
    local toe=sin(5*pi*(r*.5+.5))
    local width=chord*r*edge
    local thickness=(rear and .043 or .066)*(1-.683*v)*sin(a)*edge*sqrt(1-v^13)
    local digits=v^2*(.333+.663*toe^2)
    local x,y,z
    if rear then
      x=-.857*v-.053*v^5*(.37+.63*toe^2)+.127*width
      y=.221*v*v+.191*v*swing+width+side*.127*v*sin(t*3.81+.79)
      z=side*(.081+.261*v)+thickness+.23*v*sin(4.06*t-v)
    else
      x=.049-.87*v+.23*v*swing+width*.42
      y=-.163-.313*v+.17*swing*v+width
      z=side*(.261+.394*v+.12*v*swing+thickness+.213*width)
    end
    local tone=(1-.319*digits)*(.967+.079*sin(tau*a))
    local k=smooth(.73,.11,v)
    return x,y,z,tone*(.061+.16*k),tone*(.066+.139*k),tone*(.077+.15*k)
  end
  local flipper=mesh(41,29,function(u,v) return shape(tau*u,v) end,true)
  put(base,flipper,feet)
  for j=1,5 do
    local a=math.acos(-.763+.381*(j-1))
    if side<0 then a=-a end
    local tendon=tube(6,15,function(v)
      local x,y,z=shape(a,.341+.583*v)
      return x,y,z,.014*(1-.816*v)
    end)
    put(base,tendon,leather,{.14,.117,.109})
  end
end
local function eye(m,f,side)
  local t=f/24
  local open=1-.881*gauss((f-79.4)/1.87)-.631*gauss((f-116.6)/1.43)
  local e=child(m,-.317,.117,side*.233,side==1 and .893 or pi-.893,.147,.039)
  local aim=.053*sin(t*2.27)
  local socket=child(e,0,0,.003,side*aim,0,.074*side,1,open,1)
  bead(socket,skin,charcoal,0,0,-.026,.113,.101,.051,0,0,0,ball)
  put(child(socket,0,0,.007),iris,cornea)
  bead(socket,gleam,{1.47,2.01,2.16},side*.031,.041,.066,.017,.014,.007,0,0,0,pearl)
  bead(socket,gleam,{.81,1.04,1.16},side*.053,.023,.065,.005,.006,.004,0,0,0,pearl)
  for row=-1,1,2 do
    local rim=tube(8,32,function(v)
      local a=pi*v
      local h=sin(a)
      return .111*cos(a),row*h*(.021+.079*open),-.017+.017*h,.021+.006*h
    end)
    local lash=tube(6,31,function(v)
      local a=pi*v
      return .107*cos(a),row*.091*open*sin(a),.021,.006+.006*sin(a)
    end)
    put(e,rim,fur,row==1 and {.167,.151,.133} or {.411,.38,.316})
    put(e,lash,skin,obsidian)
  end
end
local function face(m,f)
  local t=f/24
  local push=gauss((f-78.39)*.341)
  local lower=child(m,-.231,-.144,0,0,0,-.031*cos(t*3.19))
  bead(lower,fur,pearlWet,0,0,0,.166,.083,.184,0,0,0,ball)
  local pad=child(m,-.017*push,0,0,0,0,0,1-.061*push,1,1+.077*push)
  put(pad,muzzle,fur,cream)
  local rand=rng(775)
  for side=-1,1,2 do
    eye(m,f,side)
    bead(m,skin,charcoal,-.731,.087,side*.358,.031,.021,.013,0,0,.42,pearl)
    local lip=tube(8,29,function(u)
      local x,y,z=snout(side*1.19*u,-.714+.163*u*u)
      return x+.002,y-.003,z,.006+.001*sin(pi*u)
    end)
    put(pad,lip,skin,charcoal)
    for j=1,21 do
      local h=((j-1)%7)/6
      local r=(j-1)//7
      local phi=rand(tau)
      local x,y,z=snout(side*(.347+.691*h+.046*r),.247-.279*r+.163*h+.051*sin(phi))
      local base=rand(.005,.009)
      bead(pad,fur,dark,x,y,z,base,base,1.11*base,0,0,0,pearl)
      local l=rand(.261,.479)
      local shade=j%6==1 and dark or bristle
      local X0,Y0,Z0,R0
      for k=0,17 do
        local v=k/17
        local X=x+.091*sin(pi*v)-.109*v*v-.071*push*v
        local Y=y+(.051-.061*r-.081*h)*v+.007*sin(pi*v)-.087*v*v+.029*v*sin(t*3.41+phi)
        local Z=z+side*l*v*(.94+.07*sin(t*2.8+phi))
        X,Y,Z=transform(pad,X,Y,Z)
        local R=.0036*(1-.86*v)
        if X0 then
          local brightness=.761+.351*sin(pi*v)+.371*gauss((v-.44)*4.11)
          D.fibre(X0,Y0,Z0,X,Y,Z,R0,R,shade[1]*brightness,shade[2]*brightness,shade[3]*brightness,.93)
        end
        X0,Y0,Z0,R0=X,Y,Z,R
      end
    end
  end
  put(child(m,-.009*push,.031,0,0,0,0,1-.11*push,1,1),rostrum,leather,charcoal)
  for side=-1,1,2 do
    bead(m,leather,obsidian,-.013-.008*push,.049,side*.047,.009,.039,.018,.45*side,-.53*side,.24,orb)
  end
  local cleft=tube(6,13,function(v)
    local x,y,z=snout(0,.193-.907*v)
    return x+.003,y,z,.0071
  end)
  put(pad,cleft,skin,charcoal)
end
function P.draw(f)
  local frames,m=spine(f)
  local t=f/24
  body(frames,t)
  face(m,f)
  for side=-1,1,2 do
    paw(frames[42].m,side,t,false)
    paw(frames[112].m,side,t,true)
  end
  lamp(m,.459,.739,-1.47,4.31,{.961,.817,.613})
  return m
end
return P
