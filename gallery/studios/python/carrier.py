"""Molecular choreography. A pair of stepping motor domains and a lipid cargo."""
from optics import *

PALETTE=np.asarray([
    [44,147,170],[79,191,195],[32,79,134],[78,131,172],
    [247,87,38],[255,144,62],[236,164,32],[255,216,98],
    [188,44,71],[218,79,98],[186,87,137],[234,153,174],
    [79,129,145],[154,199,205],[239,99,47],[219,183,82],
],dtype=F)
def bunch(rng,count,radius,material):
    # Fused envelope and small solvent-facing beads in a compact protein unit.
    d=rng.normal(size=(count,3))
    d/=np.linalg.norm(d,axis=1,keepdims=True)
    s=rng.uniform(.21,.53,count)
    d*=((1-s*.58)*radius)[:,None]
    return np.vstack((np.array([[0,0,0,radius*.89,material]]),np.column_stack((d,s*radius,material+rng.integers(0,2,count))))).astype(F)

def globules():
    rng=rs(1794)
    return [bunch(rng,13,.030,0),bunch(rng,12,.030,2),
            bunch(rng,123,.044,4),bunch(rng,125,.045,6),bunch(rng,44,.024,8)]

def vesicle():
    # Hexagonally staggered lipid head groups around a gently dimpled sphere.
    rng=rs(739)
    pts=[]
    for j in range(32):
        a=pi*(j+.5)/32
        N=int(66*sin(a))
        for i in range(N):
            b=(i+.42*(j%2))*tau/N
            r=.149+.0031*sin(4*b+7*a)+rng.normal(0,.0017)
            x=r*sin(a)*sin(b)
            y=r*cos(a)
            z=r*sin(a)*cos(b)
            pts.append((x,y,z,.0095+rng.uniform(-.0023,.0021),10+rng.integers(0,2)))
    return np.asarray(pts,dtype=F)

def deposit(screen,ax,ay,az,sizes,mat):
    # Packed integer depth and material. A maximum resolves all sphere overlaps
    # without depending on the order or relative size of the source atoms.
    h,w=screen.shape
    Z=screen.ravel()
    for lower,upper in ((0,8),(8,14),(14,21),(21,34),(34,60),(60,112),(112,1000)):
        ix=np.nonzero((sizes>lower)&(sizes<=upper))[0]
        if len(ix)==0:continue
        R=int(np.ceil(sizes[ix].max()))
        ring=np.arange(-R,R+1,dtype=np.int32)
        per=max(3,430000//((2*R+1)**2))
        for j in range(0,len(ix),per):
            sel=ix[j:j+per]
            x=ax[sel,None,None]
            y=ay[sel,None,None]
            z=az[sel,None,None]
            sx=x.astype(np.int32)+ring[None,None,:]
            sy=y.astype(np.int32)+ring[None,:,None]
            dz2=sq(sizes[sel,None,None])-sq(sx.astype(F)-x)-sq(sy.astype(F)-y)
            ids=np.clip(sy,0,h-1)*w+np.clip(sx,0,w-1)
            val=np.sqrt(np.maximum(dz2,0))/h+z
            value=((val+3)*262144).astype(np.int32)*16+mat[sel,None,None]
            valid=(dz2>0)&(sx>=0)&(sx<w)&(sy>=0)&(sy<h)
            np.maximum.at(Z,ids,np.where(valid,value,0))

def frame(f):
    t=f.t
    h,w=f.h,f.w
    f.sky((5,10,27),(78,39,76),.61,-.15,.99,rough=.31)
    f.dust(591,620,(129,143,201),.43,(-.31,.13),2.57)
    for cx,cy,r in ((-.681,.37,.53),(.719,-.56,.36),(.923,.327,.24)):
        x=cx-.08*t
        b=f.box(x,cy,r*1.32)
        if not b:continue
        u,v=f.xy(b,x,cy)
        rr=hypot(u,v)/r
        f.light(b,(25,53,91),(pulse(rr,.863,.125)+.74*gauss(rr))*ss(1.29,1.01,rr))
    blobs=f.memo('domains',globules)
    group=[]
    # Motor step n swaps the rear head over a planted leading head. Both
    # endpoints are held briefly for a readable double-contact phase.
    cycle=8*t
    n=int(cycle)
    s=cycle-n
    q=ss(.135,.833,s)
    lift=sin(pi*q)
    stride=.117
    lead=-.424
    centre=lead+(cycle+.50)*stride
    camera=centre*.43
    pivot=lead+(n+1)*stride
    flying=lead+(n+2*q)*stride
    # Thirteen chains of alternating globules form a microtubule.
    for j in range(-5,8):
        th=tau*j/13
        for i in range(-11,17):
            x=lead+(i+.11*j)*stride
            if abs(x-camera)>1.13:continue
            y=.342-.139*cos(th)
            z=.139*sin(th)
            for k in range(2):
                p=blobs[k].copy()
                p[:,3]*=1.065
                p[:,1],p[:,2]=turn(p[:,1],p[:,2],th+.14*sin(2*i))
                p[:,:3]+=(x+stride*.5*k,y,z)
                group.append(p)
    low=mix(pivot,flying,.5)
    joint=(.59*low+.41*centre,.021-.024*lift,.0)
    # Linker chains bend as the two heads exchange places.
    for i in range(2):
        airborne=i==n%2
        tip=(flying if airborne else pivot)
        side=(1 if i==0 else -1)
        amp=lift if airborne else 0
        footY=.126-.091*amp
        footZ=.008*side+side*.091*amp
        p=blobs[i+2].copy()
        p[:,0]*=1.07
        p[:,0],p[:,1]=turn(p[:,0],p[:,1],side*.18+.66*sin(tau*q)*amp)
        p[:,:3]+=(tip,footY,footZ)
        group.append(p)
        u=np.linspace(0,1,23,dtype=F)
        x=mix(tip,joint[0],u)+side*.027*np.sin(pi*u)
        y=mix(footY,joint[1],u)-.016*np.sin(pi*u)+.004*np.sin(7*tau*u)
        z=mix(footZ,0,u)+.027*side*np.sin(pi*u)
        group.append(np.stack((x,y,z,.012+.003*np.sin(5*tau*u),4+i*2+(np.arange(len(u))%2)),axis=1))
    centreX=centre-.056+.021*sin(12*t-.12)
    centreY=-.252-.014*sin(8*t+.83)-.005*sin(16*pi*t)
    centreZ=.025*sin(9*t)
    # Helical coiled stalk attached to the lower hemisphere of the cargo.
    for i in range(2):
        u=np.linspace(0,1,71,dtype=F)
        a=3.84*tau*u+i*pi+1.72*t
        x=mix(joint[0],centreX,u)+.009*np.sin(a)+.008*np.sin(pi*u+9*t)
        y=mix(joint[1],centreY+.138,u)
        z=mix(0,centreZ,u)+.008*np.cos(a)
        group.append(np.stack((x,y,z,np.full_like(u,.0093),np.full_like(u,8+i)),axis=1))
    anchor=blobs[-1].copy()
    anchor[:,:3]+=(centreX,centreY+.152,centreZ)
    group.append(anchor)
    membrane=f.memo('lipid',vesicle).copy()
    membrane[:,0],membrane[:,2]=turn(membrane[:,0],membrane[:,2],-.531*t)
    membrane[:,0],membrane[:,1]=turn(membrane[:,0],membrane[:,1],.087*sin(9*t))
    membrane[:,:3]+=(centreX,centreY,centreZ)
    group.append(membrane)
    # Orbit only a few degrees so both landing sites remain legible.
    pts=np.concatenate(group).astype(F)
    x,y,z,r,mat=pts.T
    x,z=turn(x-camera,z,-.502+.263*t)
    y,z=turn(y,z,.185)
    x,y=turn(x,y,.118-.063*t)
    depth=np.zeros((h,w),np.int32)
    deposit(depth,x*h+w*.5,y*h+h*.5,z,r*h,mat.astype(np.int32))
    mask=depth>0
    label=depth%16
    Z=(depth//16).astype(F)*(1/262144)-3
    material=PALETTE[label[mask]].T
    # Depth derivatives use the smaller jump at occlusion boundaries.
    def slope(axis):
        a=np.roll(Z,1,axis)[mask]-Z[mask]
        b=Z[mask]-np.roll(Z,-1,axis)[mask]
        return h*np.where(np.abs(a)<np.abs(b),a,b)
    nx,ny=slope(1),slope(0)
    nz=1/np.sqrt(1+nx*nx+ny*ny)
    nx*=nz;ny*=nz
    light=sat(.46*nz-.34*nx-.789*ny)
    reflection=gauss((nx+.21)*4.3)*gauss((ny+.545)*4.23)
    rim=sq(1-nz)*ss(-.41,.91,nx)
    ao=np.zeros_like(nz)
    for axis in (0,1):
        for ratio in (-.023,-.008,.009,.027):
            dz=np.roll(Z,round(h*ratio),axis)[mask]-Z[mask]
            ao+=ss(.001,.016,dz)*ss(.22,.064,dz)
    contact=1-.081*ao
    c=tint(material,(.31+.73*light)*contact)
    c=add(c,tint((88,103,108),reflection*contact))
    c=add(c,tint((49,124,178),rim+.31*sat(nx)))
    # A brief, local colour change marks the engagement of each head.
    def landing(pos):
        q=(pos-camera)*sin(.502-.263*t)
        xray,yray=turn((pos-camera)*cos(.502-.263*t),.183*cos(.185)+q*sin(.185),.118-.063*t)
        return gauss(hypot((f.x-xray)*.85,f.y-yray)/.067)[mask]
    on=.72*(landing(pivot)*m.exp(-(s/.24)**2)+landing(pivot+stride)*m.exp(-((s-1)/.24)**2))
    c=add(c,tint((44,131,96),on*(label[mask]<4)))
    for p,col in zip(f.data,c):p[mask]=col
    far=ss(.411,.882,np.abs(f.x))
    f.data=ink(blur(f.data,.48),blur(f.data,f.h*.005),far)
    f.dust(172,157,(214,96,138),.29,(-.52,.024),.95)
    return f.print(.213,1.23,.81,201,.013)
