-- Rotational profiles, chamfered hard surfaces and little fasteners.
local F={}
function F.turn(n,profile,displace)
  return mesh(n,#profile-1,function(u,v,i,j)
    local row=profile[j+1]
    local a,r,y=tau*u,row[2],row[1]
    local c=row[3] or 1
    if displace then return displace(a,r,y,c,u,v,i,j) end
    return r*cos(a),y,r*sin(a),c,c,c
  end,true)
end

function F.init()
  F.cylinder=F.turn(40,{{-.5,0,.71},{-.5,.94,.81},{-.464,1,.96},{.47,1},{.5,.94},{.5,0}})
  F.compact=F.turn(12,{{-.5,.001},{-.5,.953},{-.43,1},{.43,1},{.5,.953},{.5,.001}})
  F.disc=F.turn(68,{{-.5,.01},{-.5,.944},{-.464,1},{.344,1},{.498,.978},{.5,.01}})
  F.torus=ring(68,9,1,.017)
  F.chain=ring(20,6,1,.17)
  F.bolt=F.turn(6,{{-.5,.1},{-.5,1},{.26,1},{.5,.86},{.5,.01}})
  F.tile=mesh(16,5,function(u,v,i,j)
    local side=floor(i/4)%4
    local x=({-1,-.91,0,.91,1})[i%4+1]
    local a=pi*side/2
    local y=({-.5,-.5,-.422,.422,.5,.5})[j+1]
    local q=({.001,.919,1,1,.919,.001})[j+1]
    local r=abs(x)>.93 and .972 or 1
    return (x*cos(a)+sin(a))*q*r,y,(-x*sin(a)+cos(a))*q*r
  end,true)
end

function F.rivet(m,shape,n,mat,c,radius,h,size)
  for j=1,n do
    local a=tau*j/n
    put(child(m,radius*sin(a),h,radius*cos(a),a,0,0,size),shape,mat,c)
  end
end
return F
