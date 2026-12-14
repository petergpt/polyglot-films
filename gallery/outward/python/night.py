"""A pinhole star projector and airborne motes in the cobalt cone."""
from light import *

@lru_cache(maxsize=1)
def catalogue():
    rng=rand(702)
    pts=rng.random((8,6422),dtype=fp)
    r=(pts[0]**1.25)*1.81
    a=pts[1]*tau
    arm=pts[2]<.76
    a[arm]=(np.log(.12+r[arm])*.90-.57+
             (pts[3,arm]>.5)*pi+rng.normal(0,.219,int(arm.sum())))
    return r,a,*pts[4:]

def star(f,x,y,z,r,power,c=(175,222,255),tilt=.0):
    p=f.patch(x,y,r,r,z)
    if not p:return
    u,v=p.xy(z)
    a,b=turn((u-x)/r,(v-y)/r,tilt)
    dist=hypot(a,b)
    soft=f.pix/r+.012
    body=1.9*bell(dist/(.046+soft))+.76*bell(dist/.174)+.19*bell(dist/.386)
    spike=bell(a/soft)*bell(b/.46)+bell(b/soft)*bell(a/.46)
    spike+=.57*(bell((a+b)/soft)+bell((a-b)/soft))*bell(dist/.308)
    p.light(c,power*(body+spike))

@lru_cache(maxsize=1)
def silver():
    # A continuous emulsion texture for the projection. The very fine
    # specks can twinkle, but its broad nebula must stay fixed to the paper.
    state=rand(88)
    a=np.zeros((1024,1024),fp)
    for size,amp in ((9,.58),(27,.37),(81,.34),(187,.28),(427,.23),(893,.13)):
        q=state.normal(0,amp,(size,size)).astype(fp)
        a+=np.asarray(Image.fromarray(q).resize((1024,1024),Image.Resampling.BICUBIC))
    return Image.fromarray(a)

def expose_emulsion(f,z):
    # Project the same field in full frames or independent horizontal tiles.
    u=np.array([f.ca,f.sa,-.5*f.W*f.ca+(f.top-.5*f.H)*f.sa])/f.H
    v=np.array([-f.sa,f.ca,.5*f.W*f.sa+(f.top-.5*f.H)*f.ca])/f.H
    denom=np.array([0,0,f.ct])+v*(f.st/F)
    k=(f.h*f.ct-z/F)
    x=((f.x+2)*denom+u*k)*256
    y=((f.y+2+z*f.st/f.ct)*denom+v*k/f.ct)*256
    coeff=np.r_[x,y,denom[:2]]/denom[2]
    return np.asarray(silver().transform((f.W,f.bottom-f.top),Image.Transform.PERSPECTIVE,
                      coeff,Image.Resampling.BILINEAR),dtype=fp)

def field(f):
    if f.t<64:return
    t=f.t
    open=ease(63,81,t)
    grow=ease(69,106,t)
    rise=ease(76,144,t)
    phi=.19-.009*(t-84)
    p=f.full
    x,y=p.xy(.043)
    y-=.03
    d=hypot(x,y)+1e-5
    cone=fade(-.103,.023,(1.44*grow+.028)-d)
    # First a blade of pale light from the opening iris, then the negative
    # goes blue as the projection comes into focus.
    beam=bell((y-.085*x)/(.017+.084*clip(1-x)))*fade(-.14,.05,x)
    p.light((74,137,243),beam*(.71*f.flash+.081*open))
    if t>69:
        grain=expose_emulsion(f,.043)
        cloud=np.sin(np.arctan2(y,x)-phi-.90*np.log(.12+d)+.57+grain*.037)
        spread=bell(cloud/.193)
        p.shade(1-cone*(.43+.08*spread+.047*grain)*fade(.082,.236,d))
        mist=(.19*bell(cloud/.56)+.30*spread)*cone*np.maximum(.0,1+grain*.61)
        p.light((39,105,199),mist)
        p.light((57,104,184),bell((cloud-.02)/.051)*cone*np.maximum(0,grain-.28))
        # Light diffracted at the expanding circular projection boundary.
        ring=rim(d,1.44*grow,.023)
        p.light((80,155,250),ring*(.145+.052*grain)*fade(.15,.45,grow))
    if t<70:return
    # The central foil rises from the envelope. Distance from its source
    # controls when each mote catches light and how far it comes forward.
    r,angle,density,height,hue,blink=catalogue()
    a=angle+phi+height*rise*.25
    radius=r*(.65+.37*grow)
    sx=radius*np.cos(a)
    sy=.03+radius*np.sin(a)
    z=.058+height**5*rise*1.95
    u,v=f.project(sx,sy,z)
    x0=f.W*.5+u*f.H-.5
    y0=(v+.5)*f.H-.5-f.top
    live=fade(-.06,.1,1.57*grow-radius)
    alpha=live*fade(.061,.139,radius)*(.66+.34*np.sin(blink*27+t*(.053+height*.10)))
    good=(x0>=0)&(y0>=0)&(x0<f.W-1)&(y0<f.shape[0]-1)&(alpha>.002)
    xx,yy=x0[good],y0[good]
    i,j=xx.astype(np.int32),yy.astype(np.int32)
    dx,dy=xx-i,yy-j
    b=alpha[good]*(.138+1.71*density[good]**4)*(f.H/600)**1.13
    sparkle=np.zeros(f.shape,fp)
    for ox,oy,weight in ((0,0,(1-dx)*(1-dy)),(1,0,dx*(1-dy)),(0,1,(1-dx)*dy),(1,1,dx*dy)):
        np.add.at(sparkle,(j+oy,i+ox),b*weight)
    if f.H>=920:
        sparkle=blur(104*sparkle,f.H/1480)/77
    p.light((189,226,255),sparkle)
    for n in np.where((density>.987)&(live>.018)&(radius>.127))[0]:
        r0=.015+.057*hue[n]**2
        color=(249,185,94) if blink[n]<.21 else (149,207,255)
        star(f,float(sx[n]),float(sy[n]),float(z[n]),r0,float(alpha[n]),color,phi+.08)
    # The sharp white fleck on the hot seal becomes our pole star.
    flare=ease(71,83,t)*(.62+.143*sin(.17*t)+.29*f.flash)
    star(f,-.009,.019,.073,.184+.109*flare,flare,(169,227,255),phi-.11)
    p.light((74,156,242),bell(d/.229)*flare*.36)
    p.light((47,123,202),bell((y+.012)/.008)*bell(x/.628)*flare*.46)

def air(f):
    # Defocused, near-camera glass specks glitter in the moving beam.
    for a,b,r,k,seed in rand(96).random((26,5)).tolist():
        x=(a-.5)*2.73+.07*sin(f.t*.043+seed*15)
        y=(b-.5)*2.19-.073*sin(f.t*.028+5*k)
        z=.85+.43*k
        if abs(x)<.49 and abs(y)<.28:continue
        size=(.018+.052*r*r)
        p=f.patch(x,y,size*1.6,size*1.6,z)
        if not p:continue
        X,Y=p.xy(z)
        dist=hypot(X-x,Y-y)/size
        disk=.69*gate(dist-.9,.46)+.26*rim(dist,.88,.21)
        c=ink((255,101,37),(98,183,250),f.blue)
        a=(.053+.188*seed)*(.52+.48*sin(.091*f.t+k*21))
        p.light(c,disk*a)
