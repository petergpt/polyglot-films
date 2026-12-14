"""Girdle, areolae and radial ribs of a glass valve."""
from optics import *

def valve(Fm,x,y,r,angle,tilt,spin,phase,defocus=0):
    b=Fm.box(x,y,r*1.09+defocus*4)
    if b is None: return
    U,V=turn(*Fm.xy(b,x,y),angle)
    U/=r; V/=r
    ct=cos(tilt); st=sin(tilt)
    thick=.102
    h=st*thick
    pix=1/(Fm.h*r)
    d=pix*1.15
    # The stack is a solid cylinder with a slightly curved front face.
    v=(V-h)/ct
    rho=hypot(U,v)+1e-7
    full=hypot(U,(np.minimum(V+h,np.maximum(V-h,0)))/ct)
    alpha=ss(1+d,1-d,full)
    q=np.arctan2(v,U)
    a=q+spin
    fr=np.maximum(0,1-rho)
    light=.5+.5*np.cos(q+angle+1.93)
    refl=gauss(np.sin(q+angle-.24-.44*phase+.42*fr)*3.1)
    # A lattice with 24 sectors, one extra areola per sector at each ring.
    wrho=rho+.0013*np.cos(24*a)+.002*np.sin(11*a+phase)*np.sin(26*rho)
    row=(wrho-.136)*33.2
    band=np.floor(row+.5)
    ang=a*(np.floor((band+4)*.303+.5)*30/tau)
    u=frac(ang+.25+.5*band)-.5
    s=row-band
    dist=hypot(u,s)
    aa=.027+.47*pix*33
    pores=ss(.297+aa,.245-aa,dist)
    rims=pulse(dist,.355,.05+aa)*(.73+1.55*(-u*cos(angle)-s*sin(angle)))
    grid=ss(.102,.153,rho)*ss(.91,.898,rho)
    spokes=np.power(.5+.5*np.cos(30*a+.45*np.sin(42*rho)),12)
    radial=np.power(.5+.5*np.cos(60*a+1.4*np.sin(20*rho)),8)
    # Golden cytoplasm, folded under the silica lace.
    iris=ss(.11,.31,rho)*ss(.87,.74,rho)
    threads=np.sin(19*a+3*np.sin(rho*14+a*4)+3.5*rho+phase)
    folded=np.sin(42*a+6*rho+phase+.5*threads+np.cos(30*rho))
    core=.57+.23*threads+.12*folded+.08*np.cos(77*a+phase+3*rho)
    inner=iris*(.15+.85*core)*(.4+.6*np.sin(3*a+.62*phase+13*rho)**2)
    # Tessellated central boss and the toothed outer periphery.
    tooth=.5+.5*np.cos(180*a)
    ring1=pulse(rho,.984,.007+d)*1.6+pulse(rho,.939,.018)*(.46+.97*tooth)
    ring1+=pulse(rho,.909,.004+d)*1.2+pulse(rho,.962,.003+d)
    ring1+=pulse(rho,.121+.016*np.sin(15*a),.007+d)+pulse(rho,.064,.009+d)
    ring1+=pulse(rho,.043,.012)*(.3+.7*np.cos(a*6))
    ring1+=pulse(rho,.161,.005+d)*.62
    rim=.17+light*.45+refl*1.2
    silica=(.195+.33*light+.78*refl)*(1-.42*pores*grid)
    silk=grid*(rims*.83+.31*spokes+.105*radial)
    glow=rim*ring1+silica*silk
    # The bright edge of each radial chamber has a differently folded lining.
    fleck=np.sin(46*rho+3*np.cos(14*a+13*rho)+np.cos(18*rho+48*a))
    trem=.90+.07*fleck+.14*np.sin(rho*80+12*a+.22*phase)
    inner*=1.02+.44*fleck
    # Annular pit with seven raised spokes in the centre.
    ros=ss(.10,.04,rho)
    glow+=ros*ss(.003,.024,rho)*np.power(.5+.5*np.cos(a*7+rho*29),4)*.9
    glow+=pulse(rho,.019,.007+d)*1.15
    silica*=1.-ros
    glow*=ss(.004,.016,rho)

    base=silica*trem
    rch=12+45*base+inner*262+87*glow
    gch=30+93*base+inner*118+119*glow
    bch=33+134*base+inner*9+141*glow
    # Tiny amber inclusions and chromatic flashes along the ring.
    glint=(ring1+.87*grid*rims)*gauss(np.sin(q-.18+phase*.46+rho*.2)*10)
    rch+=glint*126;gch+=glint*76;bch+=glint*54
    # Exposed barrel and its thin siliceous girdle bands.
    z=(V+ct*np.sqrt(np.maximum(0,1-U*U)))/(h+.000001)
    side=ss(1-d,1+d,rho)
    butt=(.5+.5*np.sin(348*np.arcsin(np.clip(U,-1,1))+20*spin))
    rings=pulse(z,-.92,.085+8*d)+pulse(z,.02,.046+8*d)+pulse(z,.86,.087+8*d)
    sidelight=.31+.49*butt+.21*np.cos(9*z)+1.18*rings
    sidelight*=.21+1.23*gauss((U-.4)*2.7)+.65*gauss((U+.5)*3.2)
    c=ink((rch,gch,bch),add((9,23,31),tint((51,112,127),sidelight)),side)
    # Glass lets some of the second valve show through the pores.
    alpha*=1-.43*pores*grid*(1-side)-.053
    Fm.blend(b,c,alpha,defocus)

def frame(f):
    t=f.t
    f.sky((2,7,16),(10,66,87),-.48,-.28,.71,rough=.23)
    # Faint stray light threads through the liquid and the cover slip.
    s=f.x+.72*f.y+.04*np.sin(f.y*8+t*4)+.06*np.sin(f.x*9+t*4)
    rays=(.5+.5*np.cos(16*s+t*3.1))**4
    f.light(np.s_[:,:], (7,16,19), rays*ss(.23,-.5,f.y))
    # Secondary variants in and out of the focal plane.
    for j,(x,y,r,an,ti,bl) in enumerate(((-.80,.41,.214,-.72,1.18,.009),(.59,-.49,.25,1.28,.59,.016),(-.45,-.54,.088,.75,.39,.003),(.84,.35,.122,.36,1.21,.003),(.45,.16,.08,.72,.78,.009),(-.56,-.24,.07,.54,.65,.005),(-.19,.41,.09,.24,1.13,.01))):
        valve(f,x+t*.16,y-.14*t,r,an-.53*t,ti+.17*sin(6*t+j),j+t*.28,t,bl)
    f.dust(434,982,(154,223,245),power=.65,drift=(.20,-.06))
    # Two newly divided halves shear apart against their long axes, then roll.
    k=ss(.13,.96,t)
    pull=ss(.07,.59,t)
    x=-.109+.17*t
    y=.016*sin(t*5-.75)
    a=1.19+.29*sin(t*5+.35)
    tx=.059+.057*pull+.308*k
    ty=.010+.070*k+.021*sin(8*t)
    valve(f,x+tx,y-ty,.402-.043*k,a-.82*k,1.08-.35*k+.18*sin(t*8),.9+.35*t+.5*k,2+4*t,.0018+.0011*sin(5*t))
    valve(f,x-tx,y+ty,.414-.041*k,a+.36*k,1.03-.51*ss(0,.57,t)+.12*cos(6*t),.28-.68*t-.35*k,1+5*t)
    f.dust(540,165,(175,221,233),power=.34,drift=(.52,.08),scale=1.5)
    return f.print(.26,1.46,.71)
