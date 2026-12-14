"""Pelican Express / La Corniche. All distances in world units, y up, right along x."""
import sys, ctypes as ct, math, os, time
from functools import lru_cache
import numpy as np
from numpy import sin,cos,pi,exp,sqrt,clip
arr=np.asarray
X,Y,Z=np.eye(3)
O=X*0
TAU=2*pi

def norm(v):return np.linalg.norm(v,axis=-1,keepdims=True)
def unit(v):return v/np.maximum(norm(v),1e-9)
def mix(a,b,t):return arr(a)+(arr(b)-arr(a))*t
def smooth(x):
    x=clip(x,0,1)
    return x*x*(3-2*x)
def ease(a,b,t):return smooth((t-a)/(b-a))
def bump(t,centre,radius):return exp(-((t-centre)/radius)**2)
def blend(a,b,t):return mix(a,b,arr(t)[...,None])
def v3(x,y,z):return np.stack(np.broadcast_arrays(x,y,z),axis=-1)
def vec(x):return arr(x)[...,None]
def ramp(n):return np.linspace(0,1,n)
def circle(n):return np.arange(n)*TAU/n
def rot(a,b,t):return a*vec(cos(t))+b*vec(sin(t))
def path(p,n):
    """Smoothly interpolate key sections, retaining the actual ends."""
    p=arr(p)
    t=ramp(n)*(len(p)-1)
    i=np.minimum(len(p)-2,t.astype(int))
    u=(t-i).reshape((n,)+(1,)*(p.ndim-1))
    a,b,c,d=p[np.maximum(0,i-1)],p[i],p[i+1],p[np.minimum(len(p)-1,i+2)]
    return b+.5*u*((c-a)+u*((2*a-5*b+4*c-d)+u*(3*(b-c)+d-a)))
@lru_cache(None)
def hexrgb(s):
    return np.array([int(s[i:i+2],16) for i in (0,2,4)])/255
def col(c):return hexrgb(c) if isinstance(c,str) else arr(c)
def tint(a,b,t):return blend(col(a),col(b),t)
# Each surface chooses ambient, diffuse, light wrap, Fresnel edge, gloss, gloss exponent,
# reflection, unlit emission, ambient occlusion, received shadow, haze and cast shadow.
materials=[]
def material(amb=1,diff=1,wrap=.12,rim=.10,spec=.08,power=40,metal=0,emit=0,ao=1,shadow=.86,fog=0,cast=1,opacity=1):
    materials.append([amb,diff,wrap,rim,spec,power,metal,emit,ao,shadow,fog,cast,opacity])
    return len(materials)-1
clay=material()
feather=material(1.04,.93,.29,.34,.05,22)
quill=material(.98,1,.16,.10,.06,36)
bill=material(1.04,1.08,.30,.21,.24,76,.04)
skin=material(1.02,.94,.21,.14,.1,42)
eye=material(.96,.88,.15,.09,.65,107,.14)
silk=material(1,1.04,.18,.10,.09,45)
rubber=material(.9,.8,.1,.04,.06,16)
paint=material(1.04,1.19,.22,.16,.53,94,.11)
leather=material(1,1,.12,.12,.2,41,.04)
metal=material(.68,.84,.14,.14,.98,68,1.35)
brass=material(.98,1.09,.14,.12,.84,60,.45)
steel=material(.72,.88,.1,.12,.77,39,.60)
tarmac=material(1,.93,.16,.025,.07,40,.04,ao=.75,cast=0)
land=material(.94,.96,.07,.04,.02,26,shadow=0,cast=0,ao=0,fog=.86)
flat=material(0,0,emit=1,ao=0,cast=0)
mist=material(0,0,emit=1,ao=0,cast=0,fog=.87)
water=material(.76,.66,.18,.15,.21,34,.04,emit=.224,ao=.25,shadow=0,cast=0)
foam=material(.79,.66,.28,.116,.114,22,emit=.194,ao=.10,shadow=0,cast=0)
contactmat=material(0,0,emit=1,ao=0,cast=0,opacity=.23)
spoke=material(.62,.79,.14,.12,.91,67,1.16,ao=0,opacity=.466)
blurred=material(0,0,emit=1,ao=0,cast=0,opacity=.119)
def surfaces():
    """Generate normalized, continuous detail on the material itself and filter for distance."""
    rng=np.random.default_rng(8701)
    u=np.arange(256)[None,:]/256
    v=np.arange(256)[:,None]/256
    grain=rng.normal(0,1,(256,256))
    across=abs(v*2-1)
    barbs=(u-.17*across**1.51)*TAU*32+.6*sin(7*TAU*u+5*across)+.084*grain
    vane=1+.031*sin(barbs)+.016*sin(2*barbs+1.3)+.011*grain-.027*across**2
    wisps=TAU*(42*v+1.72*sin(3*u+8*v)+.18*cos(34*v-3*u))
    down=1+.016*sin(wisps)+.009*sin(1.9*wisps+.21*grain)+.011*grain
    stone=np.ones_like(grain)
    for level in [4,7,12,29,59]:
        g=rng.normal(0,.018,(level,level))
        x=(u*level).astype(int);y=(v*level).astype(int)
        a=smooth(u*level-x);b=smooth(v*level-y)
        stone+=mix(mix(g[y,x],g[y,(x+1)%level],a),mix(g[(y+1)%level,x],g[(y+1)%level,(x+1)%level],a),b)
    stone+=.018*grain+.086*(grain>2.1)-.093*(grain<-1.95)
    pouch=1+.012*grain+.012*sin(68*TAU*v+2*cos(4*TAU*u+v))+.01*cos(19*TAU*u-4*v)
    layers=[]
    for tex in [vane,down,stone,pouch]:
        for n in [256,128,64,32,16,8,4,2,1]:
            layers.append(tex.ravel())
            if n>1:tex=tex.reshape(n//2,2,n//2,2).mean(axis=(1,3))
    return np.ascontiguousarray(np.concatenate(layers),np.float32)
textures=surfaces()
class Mesh:
    def __init__(self):
        self.total=0
        self.vertices=[]
        self.faces=[]
        self.points=[]
    def grid(self,p,c,m=clay,n=None,closed=True,loop=False,uv=None):
        p=arr(p)
        h,w=p.shape[-3:-1]
        if n is None:
            du=np.roll(p,-1,-3)-np.roll(p,1,-3)
            if not loop:
                du[...,0,:,:]=p[...,1,:,:]-p[...,0,:,:]
                du[...,-1,:,:]=p[...,-1,:,:]-p[...,-2,:,:]
            dv=np.roll(p,-1,-2)-np.roll(p,1,-2)
            if not closed:
                dv[...,0,:]=p[...,1,:]-p[...,0,:]
                dv[...,-1,:]=p[...,-1,:]-p[...,-2,:]
            n=unit(np.cross(du,dv))
        v=np.empty((*p.shape[:-1],12),np.float32)
        v[...,:3]=p
        v[...,3:6]=n
        v[...,6:9]=col(c)
        v[...,9:]=uv if uv is not None else 0
        self.vertices.append(v.reshape(-1,12))
        i=np.arange(self.total,self.total+p.size//3,dtype='i').reshape(-1,h,w)
        if closed:i=np.concatenate([i,i[:,:,:1]],axis=2)
        if loop:i=np.concatenate([i,i[:,:1,:]],axis=1)
        a,b,c,d=[z.ravel() for z in (i[:,:-1,:-1],i[:,1:,:-1],i[:,1:,1:],i[:,:-1,1:])]
        f=np.empty((len(a),2,4),np.int32)
        f[:,0,0],f[:,0,1],f[:,0,2]=a,b,c
        f[:,1,0],f[:,1,1],f[:,1,2]=c,d,a
        f[:,:,3]=m
        self.faces.append(f.reshape(-1,4))
        self.total+=p.size//3
    def flecks(self,p,c,r,hard=1):
        t=np.empty((*arr(p).shape[:-1],8),np.float32)
        t[...,:3]=p;t[...,3:6]=col(c);t[...,6]=r;t[...,7]=hard
        self.points.append(t.reshape(-1,8))
def grid(*args,**kw):return mesh.grid(*args,**kw)
def points(*args,**kw):return mesh.flecks(*args,**kw)
def loft(p,a,b,c,m=clay,s=16,loop=False,profile=None):
    """p is an array of centre lines. a and b are the two varying radial sections."""
    t=circle(s)
    u,v=cos(t),sin(t)
    if profile is not None:u,v=profile(u,v)
    q=arr(p)[...,None,:]+arr(a)[...,None,:]*u[:,None]+arr(b)[...,None,:]*v[:,None]
    grid(q,c,m,loop=loop)
def pipe(p,r,c,m=clay,guide=Z,s=12,loop=False,squash=1):
    p=arr(p)
    tang=np.roll(p,-1,-2)-np.roll(p,1,-2)
    if not loop:
        tang[...,0,:]=p[...,1,:]-p[...,0,:]
        tang[...,-1,:]=p[...,-1,:]-p[...,-2,:]
    tang=unit(tang)
    a=unit(np.cross(tang,guide))
    b=np.cross(a,tang)
    loft(p,a*vec(r),b*vec(arr(r)*squash),c,m,s,loop)
def rod(a,b,r,c,m=clay,s=12,guide=None):
    a,b=map(arr,(a,b))
    t=unit(b-a)
    if guide is None:guide=np.where(np.abs(t[...,2:])>.8,X,Z)
    u=unit(np.cross(t,guide))
    v=np.cross(u,t)
    loft(np.stack(np.broadcast_arrays(a,b),axis=-2),vec(r)[...,None,:]*u[...,None,:],vec(r)[...,None,:]*v[...,None,:],c,m,s)
def ell(p,r,c,m=clay,n=12,s=20,A=X,B=Y,C=Z):
    p,r=arr(p),arr(r)
    if r.ndim==0:r=np.array([r,r,r])
    axes=arr([arr(a) for a in (X,Y,Z)]) if A is X and B is Y and C is Z else None
    u=(ramp(n)[:,None]-.5)*pi
    v=circle(s)[None,:]
    uv=v3(cos(u)*cos(v),sin(u),cos(u)*sin(v))
    if axes is not None:
        q=uv*r[...,None,None,:]
        normal=unit(uv/r[...,None,None,:])
    else:
        axes=np.stack(np.broadcast_arrays(A,B,C),axis=-2)
        q=(uv*r[...,None,None,:])@axes[...,None,:,:]
        normal=unit((uv/r[...,None,None,:])@axes[...,None,:,:])
    grid(p[...,None,None,:]+q,c,m,normal)
def ring(p,r,t,c,m=metal,A=X,B=Y,n=48,s=10,squash=1):
    a=rot(A,B,circle(n))
    loft(arr(p)[...,None,:]+a*r,a*t,np.cross(A,B)*(t*squash),c,m,s,True)
def capsule(a,b,r,c,m=clay,n=9,s=12):
    a,b=map(arr,(a,b));d=unit(b-a)
    v=unit(np.cross(d,np.where(abs(d[...,2:])>.85,X,Z)))
    ell(.5*(a+b),v3(norm(b-a)[...,0]*.5+r*.28,r,r),c,m,n,s,d,v,np.cross(d,v))
def line(a,b,n):return blend(a,b,ramp(n))
def brasscap(pt,axis,r,length):
    rod(pt,pt+axis*length,r,'d79537',brass,20)
    ell(pt+axis*length,r*.92,'f7bd5d',brass,8,16)

# Dimensions of the step-through tourer. The ratio is also used for distance travelled.
RW=.557
wheelbase=2.24
PEDAL=.317
BB=np.array([-.073,.592,0])
rear=np.array([-.5*wheelbase,RW-.006,0])
front=np.array([.5*wheelbase,RW-.006,0])
seat=np.array([-.405,1.535,0])
# A 46/17 tooth transmission. Converge the pitch to exactly 116 links on
# both straight runs and both circular arcs so the rollers do not crawl.
LINKS=116
PITCH=.025
distance=np.linalg.norm(BB-rear)
for _ in range(10):
    PLATE=PITCH*46/TAU
    SPROCKET=PITCH*17/TAU
    wrap=math.acos((SPROCKET-PLATE)/distance)
    run=math.sqrt(distance*distance-(PLATE-SPROCKET)**2)
    PITCH=(2*run+2*wrap*PLATE+SPROCKET*(TAU-2*wrap))/LINKS
RED='e51816'
HOT='ff3a20'
OXIDE='800c1a'
GOLD='f6bd57'
CHROME='aeb6b9'
TYRE='24202a'
def bike_clock(t):
    # Small cadence dip against the headwind. The integral is shared by tyres and chain.
    return TAU*(.468*t-.032*ease(2.9,3.87,t)+.021*ease(4.12,5.18,t))+.49
def pedalpos(sign):
    return BB+sign*(PEDAL*rot(X,-Y,phase)+.215*Z)
def wheels():
    for wheel in (rear,front):
        a=circle(144)
        border=circle(32)
        grooves=.037+.00071*sin(border*12)
        tyre=wheel+rot(X,Y,a)[:,None,:]*vec(.520+grooves*cos(border))+Z*vec(.92*grooves*sin(border))
        tyre[...,1]=np.maximum(-.0043,tyre[...,1])
        tread=tint('1b1723','312b32',.5+.47*cos(12*border))
        grid(tyre,tread,rubber,loop=True)
        ring(wheel,.493,.016,'cac4ad',metal,n=140,s=10,squash=1.16)
        ring(wheel,.480,.0055,'676a6e',steel,n=140,s=8)
        ring(wheel,.506,.004,'ffcb79',brass,n=140,s=6)
        ring(wheel,.540,.011,TYRE,rubber,n=140,s=7,squash=2.66)
        for d in (-1,1):
            ring(wheel+d*.024*Z,.505,.008,'ffdaa0',leather,n=140,s=8,squash=.97)
            ring(wheel+d*.028*Z,.512,.004,'fbe7bb',leather,n=140,s=7)
            ring(wheel+d*.030*Z,.530,.0022,'0d0d16',rubber,n=140,s=5)
            # Tangential lacing with a distinct angular offset at the two flanges.
            odd=np.where(np.arange(14)%2,1,-1)
            theta=circle(14)+d*.117-turn+.025*odd
            at=wheel+rot(X,Y,theta)*.479+d*.005*Z
            stem=wheel+rot(X,Y,theta+odd*.98)*.044+d*.069*Z
            sweep=.059
            tip=wheel+rot(X,Y,theta+sweep)*.479+d*.005*Z
            inner=wheel+rot(X,Y,theta+sweep+odd*.98)*.044+d*.069*Z
            grid(np.stack([np.stack([at,tip],1),np.stack([stem,inner],1)],1),'cad9da',blurred,Z,False)
            rod(at,stem,.00255,'a8adb0',spoke,5)
            rod(at,mix(at,stem,.058),.0048,'ede6d1',metal,6)
            rod(wheel+d*.052*Z,wheel+d*.077*Z,.047,'95949b',metal,24)
            ring(wheel+d*.073*Z,.044,.006,'e4e5df',metal,n=22,s=8)
            ell(wheel+d*.078*Z,[.036,.036,.016],'797d88',steel,9,16)
        rod(wheel-.1*Z,wheel+.1*Z,.032,'dbd8ca',metal,24)
        valve=rot(X,Y,1.094-turn)
        rod(wheel+.431*valve,wheel+.481*valve,.0073,'262232',steel,8)
        ell(wheel+.431*valve,.009,GOLD,brass,6,8)
        fenders=path(np.linspace(.13,pi-.30 if wheel is rear else pi-.48,5),68)
        if wheel is front:fenders=fenders+.15
        a=rot(X,Y,fenders)
        arc=circle(18)
        panel=wheel+a[:,None,:]*(.579+.011*cos(arc))[:,None]+Z*(vec(sin(arc))*.049)
        grid(panel,RED,paint)
        pipe(wheel+.581*a+.047*Z,.0028,GOLD,brass,s=6)
        pipe(wheel+.586*a-.044*Z,.0028,HOT,paint,s=6)
        alpha=fenders[-5]
        for d in (-1,1):
            rod(wheel+.09*d*Z,wheel+.566*rot(X,Y,alpha)+.035*d*Z,.0065,CHROME,metal,7)
def drivetrain():
    center=BB+Z*.149
    back=rear+Z*.149
    for pt,r,k in ((center,PLATE,46),(back,SPROCKET,17)):
        ring(pt,r-.012,.013,'e6d6ba',metal,n=70,s=8)
        ring(pt,r-.020,.007,'47444a',steel,n=70,s=8)
        offset=math.atan2(center[1]-back[1],center[0]-back[0])+wrap-.5*PITCH/r
        teeth=circle(k)+offset+(run/PLATE-phase if pt is center else -turn)
        rod(pt+(r-.021)*rot(X,Y,teeth),pt+(r-.001)*rot(X,Y,teeth),.007,'77756e',steel,6)
        a=rot(X,Y,circle(5)+.22-phase)
        rod(pt+.014*a,pt+(r-.016)*a,.0125 if pt is center else .0085,'ece2c9',metal,9)
        if pt is center:
            ell(pt+a*.131+.012*Z,.009,GOLD,brass,6,8)
            ring(pt,.044,.010,'9c999e',steel,n=32,s=7)
    # Tangent sections joined by the two circular wraps, traversed at the pitch velocity.
    axis=unit(center-back);normal=np.cross(Z,axis)
    d=float(norm(center-back)[0])
    alpha=math.acos((SPROCKET-PLATE)/d)
    length1=math.sqrt(d*d-(PLATE-SPROCKET)**2)
    length2=PLATE*alpha*2
    length=2*length1+length2+SPROCKET*(TAU-alpha*2)
    count=LINKS
    root=rot(axis,normal,alpha);low=rot(axis,normal,-alpha)
    def belt(s):
        s=s%length
        a=s-length1;b=a-length2;e=b-length1
        return np.where(vec(a<0),blend(back+SPROCKET*root,center+PLATE*root,s/length1),
            np.where(vec(b<0),center+PLATE*rot(axis,normal,alpha-a/PLATE),
            np.where(vec(e<0),blend(center+PLATE*low,back+SPROCKET*low,b/length1),
                     back+SPROCKET*rot(axis,normal,-alpha-e/SPROCKET))))
    links=belt(np.arange(count)*length/count+phase*PLATE)
    pipe(links,.0095,'282635',steel,s=6,loop=True)
    rod(links[::2]+Z*.006,links[1::2]+Z*.006,.006,'867864',steel,6)
    ell(links+Z*.009,[.0055,.0055,.0038],'f2dca5',brass,4,6)
    rod(BB-.186*Z,BB+.186*Z,.036,CHROME,metal,20)
    ell(BB,[.076,.076,.113],RED,paint,11,20)
    for d in (-1,1):
        end=pedalpos(d)
        start=BB+.179*d*Z
        rod(start,end-.036*d*Z,.018,'e5dbcd',metal,12)
        ell(start,[.037,.037,.016],'f2e9d8',metal,9,16)
        ell(start+.015*d*Z,.018,'67636b',steel,8,12)
        rod(end-d*.05*Z,end+d*.125*Z,.012,CHROME,metal)
        ell(end+d*.048*Z,[.084,.022,.087],'231b20',rubber,9,12)
        rod(end+d*.12*Z-X*.075,end+d*.12*Z+X*.075,.015,'ecaa3b',brass,8)
def frame():
    joint=arr([-.36,1.36,0])
    head=arr([.881,1.33,0])
    stem=arr([.809,1.50,0])
    tilt=unit(stem-head)
    rod(BB,seat,.028,'ddd8c5',metal)
    rod(BB,joint,.037,RED,paint,20)
    rod(joint,head,.032,RED,paint,20)
    rod(joint+.031*Z,head+.031*Z,.0021,GOLD,brass,6)
    rod(head-.153*tilt,stem,.042,RED,paint,19)
    for r in [-.146,-.121,.107,.134,.157]:
        a=head+r*tilt
        rod(a,a+.014*tilt,.046,GOLD if r!=.157 else CHROME,brass if r!=.157 else metal,18)
    lower=head-.106*tilt
    rod(BB,lower,.045,RED,paint,20)
    rod(BB+.044*Z,lower+.044*Z,.0033,GOLD,brass,7)
    for ratio in (.23,.29,.70,.76):
        rod(mix(BB,lower,ratio),mix(BB,lower,ratio+.013),.047,GOLD,brass,17)
    for d in (-1,1):
        p=rear+.098*d*Z
        rod(p,BB+.083*d*Z,.022,RED,paint)
        rod(p,joint+.022*d*Z,.0185,RED,paint)
        ell(p,.0335,RED,paint,9,12)
        fork=path([head-.147*tilt,[.98,1.08,.063*d],[1.015,.86,.093*d],[1.05,.66,.10*d],front+d*.10*Z],23)
        pipe(fork,mix(.032,.021,ramp(len(fork))),RED,paint,s=14)
        pipe(fork[2:5],.033,'f1be4d',brass,s=12)
        for ax in (rear,front):
            brasscap(ax+d*.107*Z,d*Z,.021,.017)
    ell(joint,.045,RED,paint)
    # Riveted suspended leather saddle
    for d in (-1,1):
        rod(seat-.055*Y,seat-.152*X+.084*d*Z-.063*Y,.013,CHROME,metal)
        u=ramp(48);q=seat-.169*X+.083*d*Z+(u[:,None]-.92)*Y*.077+.028*rot(X,Z,u*TAU*3.5)
        pipe(q,.0085,CHROME,metal,guide=Y,s=6)
    p=path([[-.235,0,.006,.007],[-.213,.018,.046,.126],[-.115,.021,.058,.162],[.057,.008,.043,.106],[.25,-.02,.032,.057],[.27,-.03,.006,.01]],30)
    loft(seat+v3(p[:,0],p[:,1],0),Y*vec(p[:,2]),Z*vec(p[:,3]),'5a2821',leather,s=23)
    for d in (-1,1):
        pipe(seat+v3(p[:,0],p[:,1],p[:,3]*d),.005,'d3894b',leather,s=6)
        ell(seat+v3(p[4::4,0],p[4::4,1],p[4::4,3]*d),.009,GOLD,brass,5,8)
    # Sweep bars with cork grips, a bell and the front oil lamp
    high=stem+tilt*.134
    bar=high+[.17,.035,0]
    pipe(path([stem,high,high+.037*Y+X*.047,bar],18),.024,CHROME,metal,s=14)
    for d in (-1,1):
        grip=path([bar,bar+[.006,0,.125*d],bar+[-.029,.015,.224*d],bar+[-.131,.01,.266*d],bar+[-.269,-.011,.283*d]],23)
        pipe(grip,.019,CHROME,metal,guide=Y,s=12)
        pipe(grip[-8:],.029,'673029',leather,guide=Y,s=14)
        for i in [-9,-3]:
            pipe(grip[i:i+2],.032,GOLD,brass,guide=Y,s=14)
        ell(grip[-1],.027,CHROME,metal)
        wire=path([grip[-11],bar+[.10,-.056,.204*d],bar+[.153,-.188,.14*d],lower+[.04,.11,.07*d],lower],27)
        pipe(wire,.005,'2c2730',rubber,s=6)
    bell=bar+[-.018,.048,.171]
    ell(bell,[.054,.044,.054],GOLD,brass)
    ring(bell-.007*Y,.054,.006,'372725',steel,X,Z,20,6)
    ell(bell+Y*.044,.012,CHROME,metal)
    lamp=arr([1.116,1.308,0])
    rod(lamp-.066*Y,lower,.013,CHROME,metal)
    ell(lamp,[.113,.085,.085],OXIDE,paint)
    ring(lamp+X*.069,.072,.012,CHROME,metal,Y,Z,30,10)
    ell(lamp+X*.073,[.037,.069,.069],'ffdf9b',brass)
    ell(lamp+X*.103,[.012,.042,.042],np.array([1.7,1.43,.87]),flat)
    points(lamp+.117*X,[.21,.135,.06],.158)
def bicycle():
    wheels()
    frame()
    drivetrain()
# --- environment ---
def slab(origin,size,color,mat=land):
    """A box or a batch of boxes with independent face normals."""
    origin=arr(origin)
    size=arr(size)
    for i in range(3):
        a,b,n=np.eye(3)[[(i+1)%3,(i+2)%3,i]]
        for d in (-1,1):
            unit_panel=n*d+a*np.array([[[-1]],[[1]]])+b*np.array([[[-1],[1]]])
            grid(origin[...,None,None,:]+unit_panel*size[...,None,None,:]*.5,color,mat,n*d,False)
def paving():
    rng=np.random.default_rng(43234)
    # Travertine slabs, contact pools under the tyres and thin wet seams.
    nx,nz=15,9
    n=np.arange(-8,8)+math.floor(travel)
    z=np.arange(-3,5)
    zx,ix=np.meshgrid(z,n)
    ox=ix+.42*(zx%2)-travel
    oz=zx*.557
    g=ramp(nx)
    f=ramp(nz)
    x=ox[...,None,None]+.496*(2*g-1)
    z=oz[...,None,None]+.275*(2*f[:,None]-1)
    x,z=np.broadcast_arrays(x,z)
    q=v3(x,-.004,z)
    tiles=.046*sin(ix*19.271+zx*83.057)+.025*cos(ix*2.311-zx*91.7)
    sea=.071*cos(z*12+sin(5*x+travel*5))+.037*cos(z*17+x*12+travel*12)
    pits=.029*cos((x+travel)*51+78*z)+.015*cos(89*z+(x+travel)*121)
    contact=(bump(x,-1.12,.144)+bump(x,1.12,.144))*bump(z,0,.145)
    amb=bump(x,-.13,1.44)*bump(z,-.01,.52)
    shade=.858+tiles[...,None,None]+.27*sea+pits-.24*contact-.091*amb
    shade[...,0,:]*=.902
    shade[...,-1,:]*=.980
    shade[...,:,0]*=.925
    warm=hexrgb('dcbe9c')*vec(shade)
    warm=blend(warm,hexrgb('736776'),.24*amb)
    grid(q,warm,tarmac,Y,False,uv=v3(x+travel,z,3))
    grid(v3(np.arange(-10,11,2)[None,:],-.009,np.arange(-2,6)[:,None]),'977866',tarmac,Y,False)
    # Rough stone sea wall and a bullnose coping in the sun.
    ix=np.arange(-9,10)+math.floor(travel)
    for k in range(2):
        x=.995*ix-travel+.493*k
        center=v3(x,.097+.192*k,-1.466)
        c=tint('74655e','a08a77',.50+.48*sin(ix*53.033+k*3.115))[:,None,None,:]
        slab(center,[.986,.187,.43],c,tarmac)
    x=.995*ix-travel+.228
    strip=arr([[-1.748,.378],[-1.766,.415],[-1.76,.465],[-1.722,.485],[-1.197,.485],
             [-1.161,.452],[-1.164,.403],[-1.19,.38],[-1.745,.378]])
    xx=x[:,None,None]+np.array([-.494,.494])[:,None]
    p=v3(xx,strip[:,1],strip[:,0])
    c=tint('d1af84','e8c994',.5+.49*cos(ix*37.881))[:,None,None,:]
    grid(p,c,tarmac,closed=False,uv=v3(p[...,0]+travel,p[...,1]+p[...,2],3))
    slab(v3(x,.420,-1.46),[.993,.081,.555],'b9986f',tarmac)
    # Intermittent shell fragments in the near foreground, fixed to the promenade.
    x=rng.uniform(-9,38,4100);z=rng.uniform(-1.13,2.702,len(x))
    mask=(abs(x-travel)<5.1)&(z<2.1)
    x=x[mask]-travel;z=z[mask]
    size=rng.uniform(.004,.022,len(mask))[mask]
    q=v3(x,.0001,z)
    ell(q,v3(size,size*.12,size*.59),tint('997761','f6d6ac',rng.random(len(mask))[mask])[:,None,None,:],tarmac,3,5)
def ripples(x,z,t):
    u=-4.891*z+.776*x+3.78*t
    v=-9.52*z-1.348*x+5.39*t+.61*sin(u)
    w=-17.437*z+1.953*x+7.474*t+.79*sin(v+.83)
    return -.147+.071*sin(u)+.042*sin(v)+.029*sin(w)
def sea(t):
    rng=np.random.default_rng(2786)
    # Long rolling bands taper into the distance.
    for dx,z in [(.123,np.linspace(-18,-1.62,188)),(.41,-18-np.geomspace(.06,146,78)+.06)]:
        x=np.arange(-180,127)[None,:]*dx+math.floor(travel/dx)*dx
        z=z[:,None]
        y=ripples(x,z,t)
        if dx>.2:y=-.147+(y+.147)*ease(-57,-18,z)
        p=v3(x-travel,y,z)
        tone=.74*sin(5.6*z+x*.717-4.16*t)+.42*sin(13*z-1.17*x-5.137*t)+.22*cos(2.69*x+z*7.5-4.857*t)
        turquoise=tint('078997','064d73',ease(-1,-26,z))
        offshore=blend(turquoise,hexrgb('8eb6c5'),ease(-11,-79,z))
        c=offshore+vec(.093*tone)*[.46,1,1]
        c+=vec(.175*ease(.67,1.42,tone))*[.76,1,.92]
        # A long golden path to the sun, broken up by the wind.
        reflection=travel+eye_world[0]+.266*(eye_world[2]-z)
        rr=abs(x-reflection)/(.66-.086*z)
        glitter=exp(-rr**2)*(.114+.73*ease(.09,1.14,tone))
        c+=vec(glitter)*[1.21,.63,.12]
        grid(p,c,flat,closed=False,n=Y)
    count=4850
    x=rng.uniform(-31,52,count)
    z=-2.1-rng.uniform(0,1,count)**1.29*38
    mask=(abs(x-travel)<26)&(z>-32)
    x,z=x[mask],z[mask]
    k=rng.uniform(0,TAU,len(mask))[mask]
    h=ripples(x,z,t)+.019
    r=rng.uniform(.037,.143,len(mask))[mask]*(1-.032*z)
    sheen=(.5+.5*sin(k+t*3.86))**2
    gold=bump(x,travel+eye_world[0]+.266*(eye_world[2]-z),.95-.139*z)
    c=tint('4cc8cf','ffffff',sheen)
    c=blend(c,arr([2.45,1.64,.679]),gold*sheen)
    stripe=v3(x-travel,h,z)
    p=stripe[:,None,None,:]+vec(r[:,None,None])*np.array([[[-1,0,0],[.0,-.063,.025],[1,0,0]],
             [[-1,0,0],[0,.079,.030],[1,0,0]]])
    grid(p,c[:,None,None,:],flat,n=Y,closed=False)
    points(stripe,vec((.19+.88*gold)*sheen)*[1.1,.944,.646],r*(.31+.64*gold))
def atmosphere(t):
    rng=np.random.default_rng(233)
    # Distant sun and haze. Geometry is at infinity relative to camera travel.
    sun=unit(arr([.269,.052,-1]))
    pos=eye_world+sun*201
    ell(pos,[3.07,3.07,3.07],[3.02,2.42,1.21],flat,17,31)
    for r,c in [(52,[.37,.121,.006]),(24,[.45,.203,.019]),(10,[.41,.284,.076]),(5,[.51,.262,.061])]:
        points(pos,c,r)
    points(eye_world+sun*4.1,[.079,.045,.012],1.23)
    # Broken cloud ribbons, their slightly irregular domes edge-lit in peach.
    for i in range(17):
        x=rng.uniform(-107,57)+.238*t;z=-96
        width=rng.uniform(12,29)
        y=rng.uniform(3.83,17.38)
        size=rng.uniform(.61,1.83)
        u=ramp(73)
        h=sum(rng.uniform(.13,.92)*bump(u,rng.uniform(.2,.81),rng.uniform(.036,.148)) for j in range(7))
        h=(.012+h**.51)*sin(pi*u)**.6
        height=size*h
        base=y-.146*sin(pi*u)
        p=v3(x+width*(u-.5),base+height*ramp(5)[:,None],z)
        c=tint('f6d6ad','fff5ce',ramp(5)[:,None])*(.943+min(.12,abs(x)/600))
        grid(p,c,flat,n=Z,closed=False)
    # Atmospheric ridges bridge the two more detailed promontories.
    for i in range(3):
        x=np.linspace(-154,107,331);z=-84+12*i
        y=2.18-1.08*i+(3-.57*i)*sin(x*.111+2*i)+1.3*sin(.306*x-.36*i)+.73*cos(.817*x+i)+.37*sin(x*2.735)
        y=np.maximum(-.14,.76*y-.29)
        y=np.convolve(y,[.14,.23,.26,.23,.14],mode="same")
        p=v3(x-travel,mix(-.44,y,ramp(4)[:,None]),z)
        c=tint(['e2c29f','b4b2b3','89aabe'][i],['c5a7a3','9a9bad','6d97ac'][i],ramp(4)[:,None])
        c=blend(c,hexrgb("f8b272"),.62*bump(x,travel+eye_world[0]+.266*(eye_world[2]-z),16))
        grid(p,c,flat,n=Z,closed=False)
def cypress(p,size):
    t=ramp(8)
    q=p[:,None,:]+Y*vec(t*size[:,None])
    radius=path([.03,.127,.155,.14,.101,.071,.008],len(t))*size[:,None]
    loft(q,X*vec(radius),Z*vec(radius),tint('104a49','316a5f',t)[:,None,:],land,s=8)
def cottage(c,size,roof,walls):
    c,size=arr(c),arr(size)
    slab(c,size,walls)
    x,y,z=c;w,h,d=size
    roofpts=arr([[-.55,0],[0,.267],[.55,0],[.55,-.052],[0,.18],[-.55,-.052]])
    p=v3(x+w*roofpts[:,0],y+h*.5+w*roofpts[:,1],z+d*np.array([[-.568],[.568]]))
    grid(p,roof,land)
    for off in (-.236,.236):
        slab([x+w*off,y+.043*h,z+.501*d],[.161*w,.313*h,.033*d],'234856')
    slab([x,y-.265*h,z+.508*d],[.205*w,.46*h,.025*d],'265260')
def cape(cx,z,style):
    rng=np.random.default_rng(47+style)
    x=cx-travel
    n=35
    u=np.linspace(-1,1,n)
    m=1.23 if style else .85
    width=(5.69 if style else 8.13)
    ridge=(.97-u*u)*(1.72+.23*sin(u*7.83)+.138*cos(u*21.6)+.111*sin(u*44.6))*m
    p=v3(x+u*width,ridge*ramp(6)[:,None]-.131,z+1.41*(1-ramp(6)[:,None]))
    grid(p,tint('385367','9d6c4d',ramp(6)[:,None]),land,closed=False)
    for j in range(2):
        heights=(.36+.55*rng.random(n))*m*ridge+.18
        rocks=v3(x+u*width,.19*heights,z+1.32+j*.41+rng.normal(0,.185,n))
        sizes=v3(.31+.23*rng.random(n),heights*(1-j*.35),.326+.327*rng.random(n))
        pal=tint('254658','af7451',rng.random(n)*.66)[:,None,None,:]
        ell(rocks,sizes,pal,land,6,8)
    # Italian cypresses scaled to the houses.
    u=rng.uniform(-.875,.87,28)
    pos=v3(x+u*width,np.interp(u,np.linspace(-1,1,n),ridge)-.128,z+.094)
    cypress(pos,rng.uniform(.36,1.09,len(u)))
    if style:
        lighthouse=arr([x-.46,1.512,z+.475])
        levels=arr([0,1.39,1.86,2.572,2.83,3.021,3.13,3.454])
        radius=arr([.535,.402,.364,.318,.452,.45,.318,.275])
        colors=['ffeac8','d64c29','ffeacb','d33423','334451','eadabc','ffcc5a']
        for j in range(len(levels)-1):
            r=radius[j:j+2]
            loft(lighthouse+vec(levels[j:j+2])*Y,vec(r)*X,vec(r)*Z,colors[j],land,s=21)
        for h in (.89,1.73,2.44):
            ell(lighthouse+h*Y+Z*(.55-.089*h),[.067,.128,.032],'193d4a',land,6,8)
        loft(lighthouse+vec([3.453,3.806])*Y,vec([.436,.015])*X,vec([.436,.015])*Z,'903828',land,14)
        ring(lighthouse+3.068*Y,.469,.034,'364052',land,X,Z,20,5)
        points(lighthouse+3.34*Y+.312*Z,[.75,.58,.24],.452)
        cottage([x+.691,2.39,z+.11],[1.28,.95,.978],'b84626','e8bb83')
        cottage([x-1.719,1.733,z+.21],[1.02,1.073,.771],'a43c25','ffe7a4')
    else:
        for j in range(12):
            u=(j-6)*.146
            y=np.interp(u,np.linspace(-1,1,n),ridge)
            size=rng.uniform(.694,1.173)
            cottage([x+u*width,y+size*.322,z+rng.uniform(-.37,.321)],
                    [size,size*rng.uniform(.813,1.44),size*.76],'bb4b29',
                    ['f5cc85','fbefd1','e88f58'][j%3])
        cottage([x-.53,2.407,z-.61],[.93,3.64,1.01],'9e412c','f8d8a1')
        for off in (-.219,.219):
            ell([x-.53+off,3.831,z-.076],[.127,.206,.056],'614e4e',land,8,11)
            slab([x-.53+off,3.649,z-.075],[.25,.361,.1],'5b4a4d',land)
        for h in (3.42,4.186):slab([x-.53,h,z-.61],[1.166,.104,1.102],'b6764b',land)
        for j in range(3):
            edge=arr([x+2.173,1.85+j*.487,z-.182])
            cottage(edge+[-.33*j,0,-.634*j],[.738,.731,.745],'bf4828','fcd6a7')

        loft(arr([[x-.53,4.36,z-.61],[x-.53,5.26,z-.61]]),vec([.62,.024])*X,vec([.62,.024])*Z,'56746d',land,6)
def fleet(t):
    # Lateen rigs rotate independently in the long swell.
    for i,(x,z,scale) in enumerate([(-6,-12,.64),(2,-18,1.02),(13,-31,.70),(23,-13,.685),(31,-24,1),(36,-29,.77)]):
        origin=arr([x-travel+.117*t,-.057+.047*sin(t*4.7+i),z])
        angle=.104*sin(t*1.707+3.21*i)
        a=rot(X,Y,angle)*scale
        b=rot(Y,-X,angle)*scale
        ell(origin,[1.204*scale,.201*scale,.349*scale],'9a4631',land,6,13,unit(a),unit(b),Z)
        rod(origin,origin+b*2.37,.023*scale,'6e4835',land,6)
        for d in (1,-1):
            u=ramp(9)[:,None];v=ramp(10)
            p=origin+(.243+2.01*u[:,:,None])*b+vec((.061+(1-u)*v*(.862-.142*d))*d)*a+vec((1-u)*.23*sin(pi*v))*Z
            grid(p,['fff2cf','ed8840','f4dbac'][(i+d+1)%3],land,closed=False)
        points(origin+[0,.17,.39],[.45,.354,.191],.213)
def breaker(t):
    if t<1.939 or t>4.555:return
    rng=np.random.default_rng(7941)
    foot=RW*(bike_clock(3)-.49)*PLATE/SPROCKET-1.156-travel
    period=t-2.952
    lift=ease(1.96,2.993,t)*(1-ease(3.082,3.836,t))
    # Curl the last wave of the set over itself at the coping.
    def wave(u,v):
        roll=(v-.705)*pi
        form=bump(u,.019,.729)*(.929+.092*sin(10*u)+.114*sin(16*u+1.13))
        detail=sin(61*u+v*6)+.56*sin(94*u-7*v+2*t)
        x=foot+u*3.26+.081*detail*v*v
        y=-.195+lift*form*(1.333*bump(v,.746,.196)+.29*bump(v,.53,.36)+.056*detail*v**2)
        z=-1.813-4.57*max(0,-period)-.48*u*u+2.11*(v-.93)+.61*lift*form*cos(roll*2.32)-.19*ease(.745,1,v)
        return v3(x,y,z)
    u=np.linspace(-1.1,1.1,135)[None,:]
    v=ramp(36)[:,None]
    s=wave(u,v)
    c=tint('0c6c7a','21ccbf',smooth((v-.28)*2.12))
    bubbles=.54*sin(78*u+cos(v*17+t*3))+.46*sin(139*u+7*v)+.26*cos(188*u-8*v)
    c=blend(c,hexrgb('f3fbf1'),ease(.673,.753,v+.058*bubbles)*ease(.999,.812,v)*ease(.2,1,lift))
    c+=vec(.039*bubbles)
    grid(s,c,water,closed=False)
    u=rng.uniform(-.716,.667,248)
    p=wave(u,rng.normal(.764,.044,len(u)))
    radii=rng.uniform(.011,.056,len(u))*lift
    radii=np.maximum(.0002,radii)
    ell(p,v3(radii*1.58,radii*.80,radii),'e6f5da',foam,7,10)
    if period<0:return
    # Three curved thin sheets rise from different points on the break.
    for k,(offset,amplitude,width,delay) in enumerate([(-.45,2.35,1.265,.0),(.363,1.65,1.131,.039),(-1.09,1.437,.842,.083)]):
        rng=np.random.default_rng(948+k)
        age=max(0,period-delay)
        rise=ease(0,.242,age)*(1-ease(.303,.682,age))
        if rise<.001:continue
        def crest(u,v):
            noise=.041*sin(28*u+8*k)+.023*sin(54*u+8*v)+.013*cos(114*u-3*v)
            form=(.546+.47*cos(u*2.519))*(.794+.116*cos(u*10+jitter)+noise*1.22)
            curl=(.389+k*.016)*u+.116*sin(11*u)
            x=foot+offset+u*width+(curl-.68*rise)*v*v+.083*noise*v
            y=-.034+v*(.416+amplitude*rise*form)+.191*(sin(pi*v)**2)+noise*.363*v
            z=-1.912+.078*k+v**2*(.48+.33*cos(7*u))+.133*noise
            return v3(x,y,z)
        jitter=k*2.683
        u=np.linspace(-1,1,92)[None,:]
        v=ramp(21)[:,None]
        p=crest(u,v)
        tinting=.71*sin(u*58+2*v)+.27*sin(u*114-4*v)
        a=smooth(v+.047*tinting)
        c=tint('07617c','55d6d3',a)
        c=blend(c,hexrgb('f8fff1'),ease(.72,.95,v+.145*tinting))
        grid(p,c,foam,closed=False)
        u=rng.uniform(-.93,.94,163)
        q=crest(u,rng.uniform(.71,1,len(u)))
        r=rng.uniform(.015,.056,len(u))*rise
        p=q+rng.normal(0,.036,q.shape)
        ell(p,v3(r,r*1.706,r*.742),tint('97e7df','fffadc',rng.random(len(u)))[:,None,None,:],foam,7,10)
        # Threadlike runnels emerge from the vertical face and break up at the lip.
        u=rng.uniform(-.92,.92,28)[:,None]
        v=.122+ramp(14)*.89
        p=crest(u,v)+Z*.011
        r=.008*rise*(.32+.744*rng.random(len(u))[:,None])*(1-.72*v[None,:])
        pipe(p,r,tint('83dddc','fffceb',v)[:,None,:],foam,s=5)
    # Fan jets: common velocity per strand, finer droplets break off and fly free.
    rng=np.random.default_rng(6398)
    k=54
    amount=16
    origin=rng.normal(-.218,.693,(k,1))
    vel=rng.uniform(-5.7,4.9,(k,1))
    speed=rng.uniform(5.2,10.93,(k,1))
    dispersion=rng.uniform(.42,3.52,(k,1))
    spawn=rng.uniform(-.015,.108,(k,1))
    age=period-spawn
    u=ramp(amount)[None,:]
    x=foot+origin+age*(vel*(.40+.60*u)-.98)
    y=.714+age*(speed*(.59+.412*u)-13.420*age)
    z=-1.837+dispersion*age*(.731+.29*u)
    p=v3(x,y,z)+rng.normal(0,.087,(k,amount,3))*max(0,period)*2
    r=rng.uniform(.013,.052,(k,amount))*(1-.568*u)*ease(-.015,.027,age)
    valid=(r>.001)&(p[:,:,1]>.313)&(abs(p[:,:,0])<5.15)
    q=p[valid];r=r[valid]
    if len(q):
        colors=tint('b5f0e0','fff9d8',rng.random(valid.shape)[valid])
        vx,vy,vz=np.broadcast_arrays(vel*(.4+.6*u)-.98,speed*(.59+.412*u)-26.84*age,dispersion*(.731+.29*u))
        direction=unit(v3(vx,vy,vz)[valid])
        side=unit(np.cross(Z,direction))
        ell(q,v3(r*.77,r*1.28,r*.68),colors[:,None,None,:],foam,7,10,side,direction,np.cross(side,direction))
        points(q+.006*Y+.009*Z,colors*.091,r*1.86)
    # A low scalloped edge spills over the capstones after impact.
    reach=ease(.023,.206,period)*(1-ease(.417,.869,period))
    if reach>.0003:
        u=np.linspace(-1.02,1.02,149)
        v=ramp(12)[:,None]
        crest=.82+.12*sin(54*u+.6)+.051*cos(u*106+1.3)+.044*cos(196*u)
        flow=reach*(1-(u*.923)**2)*crest
        xx=foot+u*2.886+.044*sin(u*19)*v
        zz=-1.806+(.071+.971*flow)*v
        yy=.489+.038*flow*sin(v*pi)-.076*ease(-1.160,-.966,zz)
        q=v3(xx,yy,zz)
        color=tint('2baca8','c0eee7',smooth(.496*crest+v*.46))
        grid(q,color,foam,closed=False)
        pipe(q[-1],.004+flow*.012,'cce9df',foam,s=7,guide=Y)
        # Short threads and linearly advancing drops reach the promenade.
        seeds=np.random.default_rng(397)
        ix=seeds.uniform(-.75,.75,230)
        age=period-seeds.uniform(.174,.398,len(ix))
        active=(age>0)&(age<.302)
        xx=foot+ix*2.421+age*.161
        zz=-1.142+age*seeds.uniform(.17,.87,len(ix))
        yy=.462-4.91*age**2
        radii=seeds.uniform(.005,.016,len(ix))*ease(0,.025,age)
        p=v3(xx,yy,zz)[active]
        r=radii[active]
        if len(p):ell(p,v3(r,1.44*r,r),'c0e7dd',foam,6,8)
    # Finest spray catches the sun, carried forward in a gust over the rider.
    rng=np.random.default_rng(12346)
    n=1582
    dt=period-rng.uniform(-.012,.21,n)
    radius=rng.uniform(.006,.024,n)*ease(0,.053,dt)
    vx=rng.normal(-.52,3.37,n)+1.886
    vy=rng.uniform(4.3,11.64,n)
    vz=rng.uniform(.54,5.86,n)
    x=foot+rng.normal(-.16,.743,n)+dt*vx
    y=rng.uniform(.58,1.041,n)+dt*(vy-12.42*dt)
    z=-1.794+dt*vz
    valid=(abs(x)<5.25)&(y>.014)&(radius>.0001)&(z<2.611)
    q=v3(x,y,z)[valid]
    r=radius[valid]
    if not len(q):return
    shade=tint('9be6e5','fff6b5',rng.random(n)[valid])
    front=q[:,2]>-.69
    r[front]*=.632
    direction=unit(v3(vx,vy-24.84*dt,vz)[valid])
    side=unit(np.cross(Z,direction))
    ell(q,v3(r*.74,r*1.63,r*.68),shade[:,None,None,:],foam,6,8,side,direction,np.cross(side,direction))
    points(q+Z*vec(r),shade*.51,r*1.146,1.71)
    points(q+Z*vec(r),shade*.086,r*3.14)
    # Backlit, unresolved vapour behind the droplets.
    heavy=ease(.021,.228,period)*(1-ease(.429,.887,period))
    fogpoint=arr([foot-.11,1.465,-.937])+rng.normal([0,0,0],[.776,.624,.168],(43,3))
    points(fogpoint,arr([.017,.025,.025])*heavy,rng.uniform(.36,1.14,len(fogpoint)))

def harbourbirds(t):
    # A small company far out toward the cliffs. The wing bends trail the beat.
    for j,(x,y,z,dx) in enumerate([(-16.7,4.484,-13,4.35),(-18.1,4.063,-13.8,4.51),
                (-17.08,4.799,-15.3,4.143),(29.64,4.706,-16.9,-.61),(30.64,4.149,-17.8,-.49)]):
        at=arr([x+dx*t-travel,y+.171*sin(1.718*t+j*3),z+1.074*sin(t*.627+.722*j)])
        if abs(at[0])>23:continue
        s=.823 if j in (1,2,4) else 1.14
        scale=arr([.125,.038,.058])*s
        shade=tint('4b6c83','786968',j/5)
        ell(at,scale,shade,mist,6,10)
        for d in (1,-1):
            p=ramp(12)
            a=t*5.7+3.88*j
            ripple=(.34*sin(a-.824*p)+.075)*sin(.637*pi*p)
            q=at+v3(d*(.495*p+.142*sin(.66*pi*p)),ripple+.125*sin(pi*p),-d*.138*p)*s
            r=(.005+.049*(1-p*p))*s
            loft(q,vec(r)*Y,vec(1.8*r)*Z,shade,mist,6)
def wear():
    # The pressure patch under each tyre receives almost no indirect light.
    for ax in (front,rear):
        angle=circle(32)
        profile=rot(X,Z,angle)
        for radius in [1,.74,.52]:
            base=ax*X-.002*Y
            a=profile*arr([.126,0,.054])*radius
            grid(base+np.stack([a*0,a],axis=0),[.169,.115,.106],contactmat,Y)

def coast():
    t=beat.t
    atmosphere(t)
    sea(t)
    cape(-23.5,-23,0)
    cape(17.1,-25,1)
    fleet(t)
    breaker(t)
    paving()
    wear()
    harbourbirds(t)
# --- performer ---
IVORY='fffaf0'
PEARL='eee9e0'
SHADOW='c6c8cd'
SUNSET='e87618'
ORANGE='ffae29'
EMBER='b33e17'
NAVY='141b2d'
class Beat:
    """Pose curves. The shorter envelopes lead or lag the major gesture."""
    def __init__(self,t):
        self.t=t
        self.wind=bump(t,3.43,.53)
        self.shock=bump(t,3.205,.164)
        self.fly=ease(3.086,3.61,t)*(1-ease(3.87,4.728,t))
        self.pride=ease(4.32,5.36,t)
        self.breath=.008*sin(t*4.24)
        self.bob=.029*sin(2*phase-.62)+.011*sin(phase+.32)
        self.push=.032*cos(2*phase-.15)
        self.lean=.053*sin(phase-.76)+.082*bump(t,3.27,.23)-.06*bump(t,3.69,.22)
        self.crouch=.127*bump(t,3.24,.214)-.038*bump(t,3.87,.29)+.045*bump(t,4.39,.206)
        self.stride=self.bob+self.breath-self.crouch*.32
        self.neck=arr([self.push-.09*self.shock+.078*self.fly-.019*self.pride,
                       self.bob+self.breath-self.crouch+.064*self.pride,self.lean])
        self.h=arr([.464,2.757,0])+self.neck+[.014*cos(2*phase-.78),.013*sin(2*phase-.95),.016*sin(phase)]
        self.lift=.031*sin(2*phase-.91)+.015*sin(t*3.88)-.047*bump(t,1.43,.23)+.091*self.shock-.096*bump(t,3.47,.209)+.151*self.pride
        self.look=.103*bump(t,.62,.53)+.162*bump(t,2.77,.35)-.064*self.fly+.023*self.pride
        x=rot(X,Y,self.lift)
        z=rot(Z,-X,self.look)
        self.axes=np.array([x[0]*X*cos(self.look)+x[1]*Y+Z*x[0]*sin(self.look),
                            -X*sin(self.lift)*cos(self.look)+Y*cos(self.lift)-Z*sin(self.lift)*sin(self.look),z])
        self.blink=max(bump(t,.945,.054),bump(t,2.382,.055),bump(t,3.110,.092),bump(t,4.594,.071),bump(t,5.792,.052))
        self.surprise=bump(t,3.47,.38)
        self.gape=.022+.012*sin(t*5.9)+.143*bump(t,3.479,.236)+.037*bump(t,4.16,.154)
def body():
    b=beat
    # Split topline and keel allow a rounded chest and a single uninterrupted S neck.
    rows=arr([[-1.617,2.205,-1.633,2.153,.049],
              [-1.396,2.352,-1.376,1.902,.261],
              [-1.022,2.409,-1.049,1.685,.392],
              [-.681,2.428,-.692,1.584,.470],
              [-.417,2.421,-.274,1.556,.493],
              [-.235,2.393,.097,1.608,.453],
              [-.137,2.39,.326,1.786,.374],
              [-.101,2.448,.419,2.012,.312],
              [-.095,2.524,.409,2.242,.259],
              [.009,2.696,.385,2.416,.241],
              [.180,2.796,.491,2.615,.238],
              [.276,2.855,.515,2.749,.159]])
    r=path(rows,62)
    t=ramp(len(r));factor=ease(.42,.91,t)
    base=v3(.02*cos(phase)*t,b.stride*(.81-.32*sin(t*pi)),b.lean*.55)
    delta=blend(base,b.neck,factor)
    delta[:,1]+=np.maximum(0,.45-t)*(.10*sin(phase+.16)+.15*b.wind)
    top=v3(r[:,0],r[:,1],0)+delta
    bottom=v3(r[:,2],r[:,3],0)+delta
    c=.5*(top+bottom)
    a=.5*(top-bottom)
    theta=circle(50)
    p=c[:,None,:]+a[:,None,:]*vec(cos(theta))+Z*vec(r[:,4,None]*sin(theta))
    color=tint('dcd6c8',IVORY,smooth(.53+.56*cos(theta)))
    color=blend(color,hexrgb(IVORY),ease(.39,.73,t)[:,None]*.93)
    grid(p,color,feather,uv=v3(t[:,None],.5+.5*cos(theta),2))
    # Layered rear fan, lifted by each pedal stroke.
    delta=delta[0]
    for j in range(-4,5):
        base=arr([-1.09,2.156,j*.037])+delta
        dist=1-abs(j)/7
        end=base+[-.628-.185*dist,.131+.047*dist+.07*sin(phase+.63)+.218*b.wind,.053*j]
        fillet(base,end,[0,.068,.012*j],unit(arr([0,.25,j*.25+.1])),.081,.033,'e8e2d9',IVORY,11,9)

def fillet(start,end,bow,side,width,thick,ca,cb,n=14,s=10,mat=feather):
    t=ramp(n)
    tang=unit(end-start)
    side=unit(side-tang*np.dot(tang,side))
    up=np.cross(tang,side)
    line=blend(start,end,t)+vec(4*t*(1-t))*bow
    shape=(.012+sin(t*pi)**.68)*(.60+.78*t)
    c=tint(ca,cb,smooth(.13+t))[:,None,:]
    loft(line,side*vec(width*shape),up*vec(thick*shape),c,mat,s)

def legs():
    b=beat
    for d in (1,-1):
        legstart=len(mesh.vertices)
        center=pedalpos(d)+.050*d*Z
        angle=.159*d*sin(phase+.981)-.075
        A=rot(X,Y,angle);B=rot(Y,-X,angle)
        ankle=center-.136*A+.098*B
        hip=arr([-.318+.038*sin(phase)*d,1.67+b.stride,.231*d+b.lean*.42])
        delta=ankle-hip
        length=np.linalg.norm(delta)
        tang=delta/length
        perp=unit(np.cross(Z,tang))
        thigh=.653;shank=.693
        x=(thigh*thigh-shank*shank+length*length)/(2*length)
        knee=hip+x*tang+perp*sqrt(max(0,thigh*thigh-x*x))+.072*Z*d
        upper=unit(hip-knee)
        lower=unit(ankle-knee)
        # Soft narrow ankle, thicker above the flexing joint.
        r=path(np.array([.084,.069,.063,.079,.064,.049,.042,.051,.058]),33)
        p=path([hip,mix(hip,knee,.31),mix(hip,knee,.81),knee,knee+.094*lower,
                mix(knee,ankle,.44),mix(knee,ankle,.745),mix(knee,ankle,.93),ankle],33)
        color=tint('d6671d','ffac27',.37+.55*sin(ramp(33)*pi))[:,None,:]
        pipe(p,r,color,skin,s=18)
        ell(knee,.074,'f4901d',skin,9,16)
        for pct in (.12,.18,.24,.65,.71,.77,.83,.88,.92):
            q=mix(knee,ankle,pct)
            radius=np.interp(pct,[.12,.24,.65,.77,.92],[.065,.058,.046,.046,.053])
            ring(q,radius,.00225,'e08121',skin,unit(np.cross(Z,lower)),unit(np.cross(lower,np.cross(Z,lower))),14,5)
        # Breeches are volumes extending down from the breast.
        t=ramp(15)
        p=blend(hip+.104*Y,mix(hip,knee,.69),t)
        width=path([.062,.149,.161,.152,.102,.026],len(t))
        pipe(p,width,tint('d5cebb',IVORY,1-smooth(t))[:,None,:],feather,s=20)
        for k in range(4):
            t=.345*(k-1.5)
            side=d*Z*cos(t)+X*sin(t)
            u=mix(hip,knee,.156)+.138*side
            v=mix(hip,knee,.63+.037*cos(k*3))+.087*side
            fillet(u,v,.006*side,unit(np.cross(upper,side)),.049,.027,'e7decf',IVORY,10,8)
        # The webbing descends slightly between the toe bones and reaches the pedal.
        palm=center-.082*A+.048*B
        ell(center+.036*Y,[.078,.019,.062],ORANGE,skin,9,16)
        ell(ankle,[.078,.064,.064],'e8811d',skin,A=A,B=B)
        ell(palm,[.121,.046,.07],ORANGE,skin,A=A,B=B)
        row=ramp(14)[:,None]
        cross=np.linspace(-1,1,25)[None,:]
        tip=.309-.061*abs(cross)**1.8-.034*sin(cross*pi)**2
        z=(.039+.092*row)*cross
        q=palm+vec(row*tip)*A+vec(-.013*row+.017*row**4-.016*sin(cross*pi)**2*row)*B+vec(z)*(Z-.24*d*Y)
        shade=tint('ee7614','ffc141',.83-.53*row-.28*sin(cross*pi)**2)
        grid(q,shade,skin,closed=False)
        grid(q-.012*B,shade*.92,skin,closed=False)
        for i in (-1,0,1):
            path1=q[:,(i+1)*12,:]
            pipe(path1,.024-.012*ramp(len(path1)),'ff9c23',skin,guide=B,s=10)
            ell(path1[-1],[.022,.014,.014],'ffc453',bill,6,10,A=A,B=B)
        pipe(q[-1]-.005*B,.006,'d85419',skin,guide=B,s=7)
        capsule(ankle,ankle-.073*A-.026*B,.016,ORANGE,skin)

        if d<0:
            for v in mesh.vertices[legstart:]:v[:,6:9]*=[.825,.658,.60]

def face():
    b=beat
    # Anisotropic volume, narrower at the chin than at the temple.
    v=circle(54);t=(ramp(36)[:,None]-.5)*pi
    p=v3(.387*cos(t)*cos(v)-.022+.030*sin(t),.331*sin(t),.298*cos(t)*sin(v))
    grid(p,tint('e6dbc8',IVORY,smooth(sin(t)*.7+.52)),feather,uv=v3(.5+.5*cos(t)*cos(v),.5+.5*sin(t),2))
    for d in (1,-1):
        # Cheek tufts, high temple coverts and the little sweep under the eye.
        for j in range(6):
            h=.036-j*.032
            q=arr([.00,h,(.29-j*.003)*d])
            v=arr([-.335-.038*cos(j),h-.012*j+.044*(j%2),d*(.151-.011*j)])
            fillet(q,v,[.006,-.011,.047*d],Y,.034,.018,'eee3ca',IVORY,13,9)
        for j in range(3):
            q=arr([.04,.117+j*.035,d*(.255-j*.021)])
            v=arr([-.327+.033*j,.121+.056*j,d*(.157-j*.016)])
            fillet(q,v,[0,.026,.041*d],Y,.046,.025,'f7f1e3',IVORY,13,9)
    # Tousled crown with staggered plumes.
    for j in range(-3,4):
        u=j/3
        q=arr([.073-.022*abs(j),.274-.067*u*u,.168*u])
        height=.044+.117*b.wind+.037*sin(phase+1.4*j)*(.24+b.wind)
        v=arr([-.435+.052*abs(j)+.016*sin(j*8),.255+height-.102*u*u,.242*u])
        fillet(q,v,[.011,.071+.014*cos(j*3),.009*u],Z,.066,.036,'eee3cb',IVORY,18,11)
    for d in (-1,1):oculus(d)
    beak()

def oculus(d):
    b=beat
    forward=unit(arr([.279,.107,d]))
    A=unit(np.cross(Y,forward))*d
    B=unit(np.cross(forward,A))*d
    orb=arr([.159,.067,.243*d])
    # Bare orbital skin tapers forward into the base of the bill.
    ell(orb-.014*forward,[.166,.145,.075],'f3a227',skin,20,34,A,B,forward)

    center=orb+.016*forward
    radius=.116
    ell(center,radius,'fff3cf',eye,28,48)
    # Curved iris, pupil and three highlights move as one gaze.
    glance=.162-.27*bump(b.t,2.778,.247)-.13*b.wind+.057*sin(b.t*1.33)
    inspect=.03-.16*bump(b.t,1.31,.184)+.068*b.surprise
    gaze=unit(forward+glance*A+inspect*B)
    ax=unit(np.cross(B,gaze))*d
    ay=unit(np.cross(gaze,ax))*d
    a=circle(44)
    u=ramp(15)
    r=.089*(1+.073*b.surprise)
    rho=u*r
    hh=sqrt((radius+.002)**2-rho**2)
    cap=center+vec(hh[:,None])*gaze+vec(rho[:,None])*rot(ax,ay,a)
    colors=tint('55a89c','143646',np.clip(.41+.40*sin(a)+.08*cos(11*a)+.08*cos(15*a),0,1))
    colors=blend(colors,hexrgb('091625'),ease(.88,.98,u[:,None]))
    colors=blend(colors,hexrgb('080e19'),ease(.77,.712,u[:,None]))
    grid(cap,colors,eye,n=unit(cap-center))
    for x,y,size in [(.031,.041,.022),(-.032,-.042,.008),(.058,.021,.006)]:
        pos=center+ax*x+ay*y+gaze*sqrt((radius+.003)**2-x*x-y*y)
        ell(pos,[size,size*.95,size*.26],[1.83,1.79,1.59],flat,8,13,ax,ay,gaze)
    # Two lids sweep along the globe. Their edges carry the acting.
    ang=np.linspace(-1.54,1.54,37)
    brow=.85+.171*b.surprise-.081*b.pride+.041*sin(phase)
    lid=(1-b.blink)*brow-.134*b.blink
    for sign in (1,-1):
        start=lid if sign>0 else -.906*(1-b.blink)-.134*b.blink
        edge=start+sign*.07*cos(ang)+(.127*b.pride-.076*b.surprise)*(-sin(ang))
        beta=blend(edge,1.59*sign+ang*0,ramp(11))
        normal=vec(sin(ang))*A+vec(cos(ang))*(vec(sin(beta))*B+vec(cos(beta))*forward)
        q=center+normal*(radius+.008)
        grid(q,tint('db8733','fcde96',ramp(11)[:,None]),skin,n=normal,closed=False)
        pipe(q[0],(.003+.006*sin(ramp(len(ang))*pi))*(1 if sign>0 else .58),'44211c',rubber,guide=B,s=7)
    # A lifted supraorbital feather supplies the raised brow after the splash.
    a=orb-.144*A+(.111+.014*b.surprise)*B+.006*forward
    c=orb+.127*A+(.11-.023*b.pride+.047*b.surprise)*B+.023*forward
    fillet(a,c,(.045+.032*b.surprise)*B+.027*forward,B,.036,.038,'eac786',IVORY,21,12)
def beak():
    b=beat
    # Rigid maxilla. The short hooked nail sits over a long shallow smile.
    u=ramp(61)
    a=circle(32)
    l=1.800
    x=.075+l*u
    seam=-.027-.11*u-.049*sin(pi*u)**.73+.042*exp(-(u/.087)**2)
    width=path([.205,.243,.227,.184,.143,.091,.007],len(u))
    height=path([.023,.113,.133,.112,.091,.074,.067,.058,.007],len(u))
    base=v3(x,seam,0)
    upper=base[:,None,:]+vec(width[:,None]*sin(a))*Z+vec(height[:,None]*(.18+.82*np.maximum(cos(a),-.21)))*Y
    upper[:,:,1]-=vec(.016*ease(.92,1,u))
    grad=tint('eb6920','ffbe31',ease(0,.28,u))
    grad=blend(grad,hexrgb('ea5816'),ease(.66,.99,u))
    shade=tint('ef6321','ffbd21',smooth(.15+cos(a)))
    color=blend(grad[:,None,:],shade[None,:,:],.38)+vec(.04*cos(a*4))
    grid(upper,color,bill)
    # Warm ridge and slim pale rails.
    pipe(upper[:,0,:],.001+.009*sin(u*pi)**.6,'ffd25a',bill,guide=Z,s=7)
    for d in (-1,1):
        pipe(base+vec(width*d)*Z+vec(height*.19)*Y,.006+.006*sin(pi*u),'ffc441',bill,s=8)
        pipe(upper[8:29,5*d,:],.005,'ffa72d',bill,s=7)
        ell(upper[12,6*d],[.043,.008,.007],'9b451e',rubber,6,14)
    # Mouth cavity, then elastic ribbed pouch and the separate lower mandible.
    jaw=b.gape*ease(.08,1,u)
    lower=base-vec(jaw+.016)*Y
    depth=.022+(.285+.036*sin(2*phase-1.16)+.045*bump(b.t,3.56,.249))*sin(pi*u)**.72*(1.53-1.09*u)
    depth+=.047*b.wind*sin(2*pi*u+b.t*10)*sin(pi*u)
    width2=width*(.95+.16*sin(pi*u))
    flesh=base+vec(-.008-.51*jaw)*Y
    loft(flesh,vec(.011+.5*jaw)*Y,vec(width*.85)*Z,'5b1c22',rubber,s=19)
    a=np.linspace(-.5*pi,.5*pi,41)
    rib=1+.018*sin(a*18)+.011*sin(a*27+.7)
    pouch=lower[:,None,:]+vec(width2[:,None]*sin(a)*rib)*Z-vec(depth[:,None]*cos(a)*rib)*Y
    pouch[:,:,0]-=.125*exp(-(u[:,None]/.162)**2)*cos(a)
    grad=tint('cf3f18','ffa41a',ease(.01,.429,u))
    grad=blend(grad,hexrgb('fe7e24'),ease(.61,1,u))
    pigment=vec(1+.068*sin(a*18)+.028*sin(a*26))*grad[:,None,:]
    pigment=blend(pigment,hexrgb('f65421'),(cos(a)**3)*.30)
    grid(pouch,pigment,skin,closed=False,uv=v3(u[:,None],.5+a/pi,4))
    for d in (-1,1):
        pipe(lower+vec(width2*d)*Z,.013+.008*sin(pi*u),'ff9923',bill,s=10)
        pipe(base+vec(width*d*.99)*Z-.004*Y,.007,'79281b',rubber,s=8)
        pipe(lower+vec(width2*d)*Z-.022*Y,.007,'ffbe38',skin,s=7)
    q=path([base[-5]+.035*Y,base[-1]+.001*Y,base[-1]+.022*X-.042*Y,base[-1]-.023*X-.095*Y],17)
    pipe(q,path([.024,.035,.023,.002],17),'df4219',bill,s=17,squash=1.19)

def interp(points,t):
    points=arr(points)
    a=np.clip(t,0,1)*(len(points)-1)
    i=np.minimum(len(points)-2,a.astype(int))
    u=vec(a-i)
    p,q,r,s=points[np.maximum(i-1,0)],points[i],points[i+1],points[np.minimum(len(points)-1,i+2)]
    return q+.5*u*((r-p)+u*((2*p-5*q+4*r-s)+u*(3*(q-r)+s-p)))
class Wing:
    """A deforming mantle between the curved leading bone and a movable fan.
       Stations run from inside elbow to outer wrist. Every vane has its own section."""
    shut=arr([[.076,1.897,.307],[.148,2.067,.319],[.093,2.236,.309],
              [-.099,2.344,.302],[-.355,2.405,.244],[-.584,2.421,.198],[-.842,2.410,.172]])
    behind=arr([[-.523,1.762,.439],[-.842,1.696,.350],[-1.138,1.734,.269],
              [-1.411,1.835,.201],[-1.728,1.956,.153],[-1.914,2.121,.12],[-2.054,2.225,.089]])
    def __init__(self,d):
        self.d=d
        self.b=beat
        self.t=beat.t-(.029 if d==1 else -.04)
        if d==1:
            self.open=arr([[.103,1.951,.340],[-.007,2.178,.718],[-.197,2.484,.99],
                [-.514,2.614,1.23],[-.733,2.701,1.418],[-.854,2.779,1.647],[-.937,2.84,1.81]])
            self.ends=arr([[-.692,1.751,.543],[-1.180,1.715,.851],[-1.676,1.933,1.013],
                [-2.073,2.104,1.346],[-2.367,2.358,1.756],[-2.406,2.98,2.145],[-1.781,3.453,2.442]])
        else:
            self.open=arr([[.04,2.064,.345],[-.092,2.367,.673],[-.315,2.591,.961],
                [-.296,2.879,1.244],[-.183,3.088,1.497],[-.10,3.216,1.735],[-.028,3.267,1.875]])
            self.ends=arr([[-.802,2.173,.531],[-1.362,2.424,.764],[-1.827,2.752,.962],
                [-1.871,3.367,1.391],[-1.303,3.828,1.793],[-.642,4.012,2.097],[.126,4.045,2.462]])
    def surface(self,t,u):
        b=self.b
        t,u=np.broadcast_arrays(t,u)
        front=interp(self.shut,t)
        rear=interp(self.behind,t)
        folded=blend(front,rear,u)
        folded[...,2]+=(.241-.113*t**3)*4*u*(1-u)
        folded[...,1]+=(.058*sin(phase+.36)+.033*self.d*sin(phase+.73))*u*u
        section=interp(self.open,t)
        edge=interp(self.ends,t)
        extended=blend(section,edge,u)
        extended[...,2]+=.113*4*u*(1-u)
        extended[...,1]+=(.103+.052*t)*sin(u*pi)
        lag=.111*t+.108*u
        a=ease(3.038+lag,3.46+lag,self.t)*(1-ease(3.822+lag,4.468+lag,self.t))
        flap=(-.151*bump(self.t-lag*.6,3.812,.16)+.125*bump(self.t-lag,4.054,.186))
        arm=blend(folded,extended,a)
        arm[...,1]+=a*flap*(t+.65*u)+a*(1-a)*.317*(t+.45*u)
        arm[...,0]-=a*(1-a)*.537*t
        arm[...,2]+=a*(1-a)*.64*t
        arm[...,2]*=self.d
        arm+=v3(.016*cos(phase),b.stride*.90,b.lean*.58)
        return arm
    def basis(self,t,u):
        p=self.surface(t,u)
        length=unit(self.surface(t,u+.017)-self.surface(t,u-.017))
        w=self.surface(t+.012,u)-self.surface(t-.012,u)
        w=w-length*(w*length).sum(-1,keepdims=True)
        rate=norm(w)[...,0]/.024
        w=unit(np.cross(length,arr([.172,.04,1])))
        n=unit(np.cross(w,length))
        return p,w,n,rate
    def vanes(self,layer,k,lo,hi,lift):
        a,d=self.t,self.d
        station=np.linspace(.009,.995,k)
        s=station[:,None]
        n=27 if not layer else 19
        u=ramp(n)[None,:]
        j=np.arange(k)[:,None]
        wave=.5+.5*sin(j*19+3*layer)
        # A short feather has its own delay relative to both wrist and neighbours.
        puff=bump(a-.014*sin(j*7),3.152+.091*s,.142)+bump(a,4.49+.122*s,.208)
        tremor=(.003+.012*puff)*sin(j*3.764+a*(11+layer))
        if layer==0: finish=hi+.017*sin(j*4.368)-.038*(j==0)-.06*(j==k-1)
        else: finish=hi+.026*sin(j*3.673)+.012*cos(j*21)+.086*(.55-s)
        h=lo+(finish-lo)*u
        code=s+(.019 if layer else .013)*sin(u*pi)*sin(13*s+layer)
        p,w,N,rate=self.basis(code,h)
        p+=N*vec(lift+.018*sin(pi*u)+u**3*(tremor+.041*puff))
        p+=vec((u**3)*(.005+.016*puff)*sin(7*j+a*5.7))*Y
        # Slightly dished vanes with localized splitting on the outer edge.
        rho=(.015+sin(pi*u**(1.42 if layer else 1.63))**(.61 if layer else .50))
        span=(.043 if layer else .031)+(.50 if layer else .388)*rate/(k-1)
        span=np.minimum(span,.134 if layer else .166)
        if layer==0:
            span*=1-.22*ease(.53,.85,s)*ease(.60,.998,u)
            split=1-.18*bump(u,.69+.18*wave,.017)-.12*bump(u,.85-.092*wave,.018)
            span=span*split
        radius=(.021 if layer else .016)*rho
        v=circle(16)
        camber=.87*sin(v)-.21*cos(v)**2
        q=p[:,:,None,:]+w[:,:,None,:]*vec((rho*span)[:,:,None]*cos(v))+N[:,:,None,:]*vec(radius[:,:,None]*camber)
        base=tint('d4d0ca',IVORY,ease(.12,.847,u))
        if layer==0:
            ink=tint('404c63','101626',ease(.17,.99,u))
            ink+=vec(.078*bump(u,.755,.094))*[.5,.81,1]
            dark=ease(.34,.435,s)
            base=blend(base,ink,dark)
        else:
            dark=0*s
            if layer==2:base=tint('e7dfd0','fffcef',ease(.02,.65,u))
            base=np.broadcast_to(base,(k,n,3)).copy()
        vertex_color=base[:,:,None,:]*vec(.988+.021*cos((h[:,:,None]*21)*pi+abs(cos(v))*4)+.025*wave[:,:,None])
        grid(q,vertex_color,quill if layer==0 else feather,uv=v3(u[:,:,None],.5*(1-cos(v)),1))
        # The convex shaft catches the light at both extremes of the stroke.
        if layer<3:
            shaft=p+N*vec(.87*radius)
            rc=(.0027 if layer else .0035)*(.16+sin(pi*u)**.5)
            rc=np.broadcast_to(rc,(k,n))
            tone=blend(hexrgb('fef6df'),hexrgb('77716d'),dark*.93)[:,None,:,:]
            pipe(shaft[:,2:-2],rc[:,2:-2],tone,quill,guide=w[:,2:-2],s=5)
    def draw(self):
        t=ramp(48)[:,None]
        a=circle(31)[None,:]
        u=.246*(1-cos(a))
        p,w,n,_=self.basis(t,u)
        q=p+vec((.067-.032*t)*sin(a))*n
        grid(q,tint('ded8cc','fff8e6',.56+.40*cos(a)),feather)
        self.vanes(0,19,.157,1.018,.018)
        self.vanes(1,15,.063,.582,.055)
        self.vanes(2,14,.017,.414,.085)
        self.vanes(3,12,.001,.237,.107)
        a=self.surface(t[:,0],0)
        radius=.069+.038*sin(pi*t[:,0])-.037*t[:,0]
        pipe(a,radius,IVORY,feather,s=18)
        ell(a[0],.066,IVORY,feather,9,14)

def scarf():
    b=beat
    tone='00747d'
    light='00acaf'
    trim='ffbb4c'
    # Rolled silk around the neck, pulled down very slightly at the knot.
    c=arr([.151,2.373,0])+b.neck*.84
    t=ramp(16)[:,None];theta=circle(42)
    rr=.337-.038*t+.009*sin(t*pi*3.15)+.006*sin(4*theta)
    z=(.325-.028*t+.009*sin(t*pi*3.15))*sin(theta)
    q=c+v3(rr*cos(theta)-.039*t,.153*(t-.5)-.023*cos(theta)+.006*cos(3*theta+2*t),z)
    grid(q,tint(tone,light,.56+.44*sin(pi*t*3.15)),silk)
    for i in (2,13):
        pipe(q[i],.0051,trim,brass,guide=Y,s=7,loop=True)
    knot=c+[-.151,.007,.306]
    for j in range(2):
        u=ramp(42)
        v=circle(16)
        gust=b.wind
        length=1.734 if j==0 else 1.221
        direction=1 if j==0 else -1
        flutter=sin(5.37*b.t-9.09*u+j*2)*(.063+.079*gust)*u
        x=-u*(length+.096*gust)
        y=.173*sin(u*pi)+(.139+.36*gust)*u+direction*.116*u
        y+=flutter+.044*sin(8*phase-13*u)*u*u
        z=.165*sin(pi*u)+.138*u-.173*gust*u+.065*cos(b.t*7-u*4)*u
        center=knot+v3(x,y,z)
        twist=.296*sin(3*phase-9*u+j)+.33*cos(pi*u)+.24*direction
        width=.071+.024*sin(u*pi)+.026*u
        side=rot(Y,Z,twist)
        axis=rot(Z,-Y,twist)
        q=center[:,None,:]+side[:,None,:]*vec(width[:,None]*cos(v))+axis[:,None,:]*vec(.012*sin(v))
        q[:,:,0]+=.114*vec(u**12)*(1-abs(cos(v)))
        q[:,:,2]+=.016*(cos(v)**2)*vec(sin(phase-2*u))
        grid(q,tint(tone,light,.39+.218*sin(u*9+j)+.13*j)[:,None,:],silk)
        for idx in (1,7):
            pipe(q[:,idx],.0048,trim,brass,s=6)
        for idx in (-3,-5):
            pipe(q[idx],.004,trim,brass,guide=X,s=6,loop=True)
    ell(knot,[.119,.104,.086],light,silk,14,19)
    ell(knot+.032*X+.018*Y+.046*Z,[.071,.099,.048],tone,silk,14,16,
        rot(X,Y,.48),rot(Y,-X,.48),Z)
    ell(knot+.039*X+.011*Y+.086*Z,.023,trim,brass,9,12)

def rider():
    legs()
    body()
    Wing(-1).draw()
    Wing(1).draw()
    scarf()
    # A rigid transform of the entire head, performed on the animated local meshes.
    begin=len(mesh.vertices)
    face()
    for v in mesh.vertices[begin:]:
        v[:,:3]=v[:,:3]@beat.axes+beat.h
        v[:,3:6]=v[:,3:6]@beat.axes
# --- photography ---
lib=ct.CDLL('./.work/raster.so')
lib.render_frame.argtypes=[ct.c_int,ct.c_int,ct.c_int,ct.c_void_p,ct.c_int,ct.c_void_p,ct.c_int,ct.c_void_p,ct.c_void_p,ct.c_void_p,ct.c_void_p,ct.c_void_p,ct.c_void_p]
lib.render_frame.restype=None
def photograph(w,h,t):
    global mesh,phase,turn,travel,beat,eye_world
    start=time.monotonic()
    mesh=Mesh()
    phase=bike_clock(t)
    turn=phase*PLATE/SPROCKET
    travel=RW*(phase-.49)*PLATE/SPROCKET
    yaw=.49*(1-ease(-.32,2.97,t))+.037+.065*bump(t,3.5,.61)
    pitch=.070-.026*ease(0,3.04,t)
    reach=ease(2.46,3.48,t)*(1-ease(4.30,5.49,t))
    dist=8.70+.66*reach
    field=3.69+.78*reach
    target=arr([.19-.267*reach+.023*sin(2*phase-.74),1.559+.354*reach,0])
    toward=rot(Z,X,yaw)
    right=rot(X,-Z,yaw)
    up=rot(Y,-toward,pitch)
    forward=-rot(toward,Y,pitch)
    origin=target-dist*forward
    eye_world=origin
    focal=h*dist/field
    light=unit(arr([.961,.604,-.287]))
    lr=unit(np.cross(Y,light));lu=np.cross(light,lr)
    camera=[*origin,*right,*up,*forward,focal,.024]
    lighting=[*light,*lr,*lu,0,1.46,0,6.34,min(2496,max(768,w*.73)),
              .84,.59,.323, # key
              .679,.781,.94,  # sky
              .609,.536,.502, # ground
              1.31,.795,.42, # rim
              1.0,.797,.654, # fog
              12,65]
    lens=[.068,.272,.465,dist,1.80,6.7,.00126,.0113,.792,.103,.32,.014,.888,1.027,1,.997]
    opts=np.array(camera+lighting+lens,np.float32)
    height=ramp(h)/(.5-np.tan(pitch)*focal/h)
    sky=tint('297fbc','9ad6dc',smooth(height*1.12))
    sky=np.ascontiguousarray(blend(sky,hexrgb('ffc375'),ease(.34,1.024,height)),np.float32)
    beat=Beat(t)
    coast()
    start_subject=mesh.total
    start_lights=sum(len(q) for q in mesh.points)
    bicycle()
    rider()
    vertices=np.concatenate(mesh.vertices)
    # A small roll about the tyre contacts follows the power stroke, then
    # counters the gust. Steering and tracking stay parallel to the shore.
    tilt=.016*sin(phase-.825)+.033*bump(t,3.24,.192)-.027*bump(t,3.65,.283)+.018*bump(t,4.114,.183)
    bank=np.array([[cos(tilt),sin(tilt)],[-sin(tilt),cos(tilt)]],np.float32)
    for sl in (slice(1,3),slice(4,6)):
        vertices[start_subject:,sl]=vertices[start_subject:,sl]@bank
    faces=np.concatenate(mesh.faces)
    pts=np.concatenate(mesh.points) if mesh.points else np.empty((0,8),np.float32)
    pts[start_lights:,1:3]=pts[start_lights:,1:3]@bank
    mats=np.array(materials,np.float32)
    pixels=np.empty((h,w,3),np.uint8)
    mid=time.monotonic()
    lib.render_frame(w,h,len(vertices),vertices.ctypes.data,len(faces),faces.ctypes.data,len(pts),pts.ctypes.data,mats.ctypes.data,opts.ctypes.data,sky.ctypes.data,pixels.ctypes.data,textures.ctypes.data)
    if os.environ.get('PROFILE'):
        print('triangles',len(faces),'scene %.3f raster %.3f'%(mid-start,time.monotonic()-mid),file=sys.stderr)
    return pixels
if __name__=='__main__':
    scene,w,h,first,count,total=map(int,sys.argv[1:])
    assert scene==6
    for index in range(first,first+count):
        sys.stdout.buffer.write(photograph(w,h,6*index/total))
