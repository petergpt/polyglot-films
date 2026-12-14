local C={}
function C.scene(f)
  local t=f/24
  local plunge=smooth(4,62,f)
  local drift=smooth(36,146,f)
  local focus=smooth(78,132,f)
  local eye={-.286+.451*drift,.23-1.31*plunge+.376*drift,-3.61-1.41*plunge-1.49*drift}
  local at={-.113+.321*drift,.337-.281*plunge+.237*drift,.03}
  return {time=t,eye=eye,at=at,roll=-.026+.064*sin(t*1.14-.51),
    fov=60.9+2.71*plunge-1.69*drift,sun={-.283,.514,.819},key={1.93,1.753,1.217},
    top={.231,1.147,1.231},haze={.002,.079,.131},fill={.214,.311,.39},glint={6.31,5.71,3.271},
    density=.073,absorb={1.619,.92,1.056},caustic=.726,causticSize=5.01,sky=1.093,
    shafts=.97,breaks=1.37,shaftTint={.47,.83,.514},focus=3.64+1.39*plunge+.69*drift-2.741*focus,
    lens=.013,scatter=.134,contrast=1.391,bloom=.371,vignette=.574,exposure=1.126,
    grain=.67,shadows=773,shadowWidth=8.31,shadowAt={0,.11,.1}}
end
function C.basis(c)
  local a,b=c.eye,c.at
  local x,y,z=unit(b[1]-a[1],b[2]-a[2],b[3]-a[3])
  local rx,ry,rz=unit(z,0,-x)
  local ux,uy,uz=cross(x,y,z,rx,ry,rz)
  local m=affine(a[1],a[2],a[3],rx,ry,rz,ux,uy,uz,x,y,z)
  return child(m,0,0,0,0,0,c.roll)
end
function C.project(c,X,Y,depth)
  local h=2*depth*math.tan(c.fov*pi/360)
  return child(C.basis(c),h*(X-.5),h*(.5-Y)*9/16,depth),h
end
return C
