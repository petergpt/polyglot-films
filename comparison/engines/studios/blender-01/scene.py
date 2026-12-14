"""Courser. A horse made of running wire, a black tarn and a cold night.

All distances in metres.  World +X is forward, -Y is the near flank, +Z is up.
"""
import bpy
import math as m
from math import cos, sin, sqrt, atan2, acos, pi, exp, floor, log1p
from mathutils import Vector
import numpy as np

tau = pi*2

def clamp(x,a=0.,b=1.):
    return min(b,max(a,x))

def ease(x):
    x = clamp(x)
    return x*x*(3-2*x)

def soft(x, w=1.):
    return w * log1p(exp(x/w))

def phase(t):
    return .426 + 1.246*t + .202*soft(t-3,.19)

MID = phase(3.)

def lengthen(n):
    return 1./(1.+exp((MID-n)/.22))

def track(n):
    return 4.46*n + 1.08*soft(n-MID,.22)

def profile(n):
    # The weight transfer starts at the croup. The shoulder follows on the next beat.
    a = n*tau
    f = lengthen(n)
    rise = (.055+.009*f)*cos(a-.847*tau)+.007*cos(2*a+.25)
    pitch = .063*sin(a-tau*.373)
    return rise+pitch,rise-pitch,f

def spline(q, keys):
    i=0
    while i<len(keys)-2 and keys[i+1][0]<q:
        i+=1
    a,b,c,d=keys[max(0,i-1)],keys[i],keys[i+1],keys[min(len(keys)-1,i+2)]
    w=c[0]-b[0]
    u=clamp((q-b[0])/w)
    return tuple(b[k]+(c[k]-b[k])*u*u*(3-2*u) + w*u*(1-u)*(
        (1-u)*(c[k]-a[k])/(c[0]-a[0])-u*(d[k]-b[k])/(d[0]-b[0])) for k in range(1,len(b)))

def limb_clock(front,side):
    # Transverse gallop. Trailing hind, leading hind, trailing fore, leading fore.
    return (.379 if front else 0.)+(.151 if side<0 else 0.)

def duration(front,n):
    return (.194 if front else .205)-.016*lengthen(n)

def strike(front,side,n):
    f=lengthen(n)
    return (1.101 if front else -.210)-side*(.178+.023*f) + (.067 if front else .052)*f

def joint(p,q,A,B,direction):
    # 2D inverse kinematics with signed pole. Angle measured from the vertical down.
    dx, dz = q[0]-p[0], p[1]-q[1]
    l = sqrt(dx*dx+dz*dz)
    angle = atan2(dx,dz)+direction*acos(clamp((l*l+A*A-B*B)/(2*l*A),-1.,1.))
    return p[0]+A*sin(angle),p[1]-A*cos(angle)

def leg(n,front,side):
    beat=limb_clock(front,side)
    t0=floor(n-beat)+beat
    q=n-t0
    a,b,f=profile(n)
    h=duration(front,t0)
    td=strike(front,side,t0)
    to=td-track(t0+h)+track(t0)
    tn=strike(front,side,t0+1)
    # Hoof centre, pastern pitch, hoof pitch. Stance is an exact world-space lock.
    lead=-side
    if q<h:
        load=sin(pi*q/h)
        x=td-track(n)+track(t0)
        z=.058
        ankle=-.52-.23*load+.61*ease((q/h-.62)/.38)
        sole=0.
    elif front:
        x,z,ankle,sole=spline(q,[
            (h-.03,to+.145,.058,-.10,0.),(h,to,.058,.09,0.),
            (.238,to-.154-.055*f,.144,.425,-.65),
            (.32,-.189+.124*lead-.071*f,.310,.89,-1.13),
            (.418,-.042+.088*lead,.469,1.12,-1.52),
            (.541,.276+.076*lead,.609,1.18,-1.62),
            (.65,.627+.083*lead,.619,1.01,-1.32),
            (.765,1.081+.104*lead+.105*f,.529,.58,-.89),
            (.855,1.433+.133*lead+.137*f,.339,-.046,-.17),
            (.91,1.389+.157*lead+.138*f,.204,-.194,-.02),
            (.956,tn+.151+.036*f,.115,-.411,.085),
            (1.,tn,.058,-.52,0.),(1.027,tn-.13,.058,-.60,0.)])
    else:
        x,z,ankle,sole=spline(q,[
            (h-.03,to+.146,.058,-.11,0.),(h,to,.058,.09,0.),
            (.25,to-.172-.064*f,.121,.55,-.65),
            (.322,-1.603+.127*lead-.155*f,.281,.91,-1.28),
            (.42,-1.412+.090*lead-.127*f,.476,1.09,-1.51),
            (.519,-1.116+.083*lead-.078*f,.482,1.15,-1.53),
            (.627,-.787+.096*lead,.361,1.04,-1.35),
            (.728,-.419+.104*lead,.247,.78,-.97),
            (.811,-.064+.124*lead+.054*f,.219,.36,-.58),
            (.88,.077+.134*lead+.081*f,.191,.08,-.21),
            (.938,tn+.193+.039*f,.141,-.22,-.014),
            (1.,tn,.058,-.52,0.),(1.027,tn-.125,.058,-.6,0.)])
    z=max(z,.057*cos(sole)+abs(.069*sin(sole)))
    foot=(x,z)
    fet=(x+.154*sin(ankle),z+.154*cos(ankle))
    if front:
        root=(.634+(.129+.021*f)*cos(tau*(q+.111))+.026*lead,1.171+b-.032*cos(tau*q))
        A,B,C=.342,.425,.363
        eff,=spline(q,[(0,.782),(.15,.781),(.231,.781),(.32,.711),(.413,.551),
                       (.558,.409),(.678,.519),(.765,.639),(.849,.763),(.946,.785),(1,.782)])
        pole=-1
    else:
        root=(-.636+.054*cos(tau*(q+.18))+.021*lead,1.306+a)
        A,B,C=.455,.492,.381
        eff,=spline(q,[(0,.837),(.11,.787),(.197,.846),(.304,.864),(.395,.743),
                       (.525,.570),(.649,.616),(.772,.752),(.88,.838),(1,.837)])
        pole=1
    dx,dz=fet[0]-root[0],fet[1]-root[1]
    r=sqrt(dx*dx+dz*dz)
    # Scapular glide / pelvic rotation when the leg is reaching fully out.
    off=soft(r-(A+B+C-.019),.014)
    root=root[0]+dx*off/r,root[1]+dz*off/r
    r-=off
    eff=max(eff,r-A+.012)
    elbow=joint(root,fet,A,eff,pole)
    knee=joint(elbow,fet,B,C,-pole)
    yd=.159 if front else .172
    def depth(p,y):
        return p[0],side*y,p[1]
    return (depth(root,yd),depth(elbow,yd+.020),depth(knee,yd-.012+.012*sin(q*tau)),
            depth(fet,yd-.027),depth(foot,yd-.027),sole,q)

# Geometry ------------------------------------------------------------
# A single dynamic quad stream per material. All skeins have different
# filaments and finite thickness. There are no textures on the horse.
V=np.asarray
def unit(x):
    return x/np.maximum(np.linalg.norm(x,axis=-1,keepdims=True),1.e-10)

def fill(x):
    return np.maximum(0,np.minimum(1,x))

def gauss(x):
    return np.exp(-x*x)

def path(p,u):
    p=V(p,dtype=float)
    v=fill(u)*(len(p)-1)
    i=np.minimum(v.astype(int),len(p)-2)
    k=(v-i)[...,None]
    a,b,c,d=p[np.maximum(i-1,0)],p[i],p[i+1],p[np.minimum(i+2,len(p)-1)]
    return b + .5*k*(c-a+k*(2*a-5*b+4*c-d+k*(3*(b-c)+d-a)))

def blend(a,b,t):
    return a+(b-a)*t

def heat(s,white=.0):
    # wire heat in scene-linear red units, with just the hottest spots yellow-white
    g=fill(.144+.85*white)
    return np.stack(np.broadcast_arrays(s,s*g,s*(.016+.59*white*white)),axis=-1)

def pos(x,y,z):
    return np.stack(np.broadcast_arrays(x,y,z),axis=-1)

def add(ob):
    bpy.context.scene.collection.objects.link(ob)
    return ob

class Stream:
    def __init__(self,name,material,mirror=False):
        self.name=name
        self.mat=material
        self.mesh=None
        self.mirror=mirror
        self.reset(0.)
    def reset(self,n):
        self.sheets=[]
        self.n=n
    def sheet(self,xyz,c,mirror=False):
        # Arrays ordered as batch, station, meridian, xyz
        if xyz.ndim==3:
            xyz=xyz[None,...]
        self.sheets.append((xyz,np.broadcast_to(c,xyz.shape),mirror and self.mirror))
    def ribbon(self,p,half,col,mirror=False):
        # Binormals orthogonal to the rail and the viewing direction keep sub-pixel
        # incandescent wire bright even when its section is seen obliquely.
        ax=np.empty_like(p)
        ax[:,1:-1]=p[:,2:]-p[:,:-2]
        ax[:,0]=p[:,1]-p[:,0]
        ax[:,-1]=p[:,-1]-p[:,-2]
        ortho=unit(np.cross(ax,p-[0.,-10.3,.86]))
        d=ortho*V(half)[...,None]
        self.sheet(np.stack((p+d,p-d),axis=2),V(col)[...,None,:],mirror)

    def commit(self):
        pt=[]
        colors=[]
        index=[]
        offset=0
        def put(p,c):
            nonlocal offset
            flat=p.reshape(-1,3)
            pt.append(flat)
            colors.append(c.reshape(-1,3))
            if self.mesh is None:
                ns,nh,nw=p.shape[:3]
                ids=np.arange(offset,offset+len(flat),dtype=np.int32).reshape(ns,nh,nw)[:,:-1,:-1]
                index.append(np.stack((ids,ids+nw,ids+nw+1,ids+1),axis=-1).reshape(-1,4))
                offset+=len(flat)
        for p,c,r in self.sheets:
            put(p,c)
            if r:
                refl=p.copy()
                x,y,z=refl[...,0],refl[...,1],refl[...,2]
                # Intersect the mirror ray with the ground before perturbing it;
                # a hoof and its reflection meet exactly at contact.
                f=.86/(.86+np.maximum(z,0))
                s=((y+10.3)*f-10.3)
                t=(x*f+track(self.n))
                wave=.52*np.sin(t*4.7+s*13.2)+.27*np.sin(s*38.-6.6*t)+.21*np.cos(s*19.6-14.1*t)
                x += .026*wave*fill(6*z)
                z[:] = -z*(1.+.020*wave)
                put(refl,c*.56)
        verts=np.concatenate(pt).astype(np.float32)
        rgba=np.ones((len(verts),4),dtype=np.float32)
        rgba[:,:3]=np.concatenate(colors)
        if self.mesh is None:
            self.mesh=me=bpy.data.meshes.new(self.name)
            quads=np.concatenate(index)
            me.vertices.add(len(verts))
            me.loops.add(quads.size)
            me.polygons.add(len(quads))
            me.loops.foreach_set('vertex_index',quads.ravel())
            me.polygons.foreach_set('loop_start',np.arange(0,quads.size,4,dtype=np.int32))
            me.polygons.foreach_set('use_smooth',np.ones(len(quads),dtype=bool))
            me.color_attributes.new(name='Flux',type='FLOAT_COLOR',domain='POINT')
            me.materials.append(self.mat)
            self.ob=add(bpy.data.objects.new(self.name,me))
            if hasattr(self.ob,'visible_shadow'):
                self.ob.visible_shadow=False
        self.mesh.vertices.foreach_set('co',verts.ravel())
        self.mesh.color_attributes['Flux'].data.foreach_set('color',rgba.ravel())
        self.mesh.update()

# Six numbers per loft station, a spine point, signed vertical radius vector and breadth.
def span(x,z,up,wide,y=0.,lean=0.):
    return (x,y,z,lean,up,wide)

def band(p,normal,r,w):
    return (*p,normal[0]*r,normal[2]*r,w)

def orient(p):
    return unit(V([p[2],0.,-p[0]]))

def axis(p,q):
    return unit(q-p)

def ring(p,a):
    h=np.sin(a)
    return pos(p[...,0]+p[...,3]*h,p[...,1]-p[...,5]*np.cos(a),p[...,2]+p[...,4]*h)

class Courser:
    def __init__(self,wire,core,n,t):
        self.n=n
        self.t=t
        self.a,self.b,self.f=profile(n)
        self.w=wire
        self.k=core
        self.rng=np.random.default_rng(493103)
        self.form=np.zeros((265,481))
    def rand(self,num):
        return self.rng.random((num,1))
    def pulse(self,x):
        # A warm front passes from the breast to the tail, white at the narrow crest.
        return gauss((self.t-2.94+.115*(x-.78))/.139)
    def loft(self,pts,num=64,l=24,power=1.,drift=.26,w=.00136,mirror=False,
             tint=.0,pad=.0016,core=True,wrap=.0,edge=1.,mix=1.,sweep=0.):
        # A stream tube with a family of azimuthally drifting, tapered wire paths.
        # Local differential rotation gathers strands into muscle bundles.
        if core:
            # Sample the near skin in body coordinates for long dressing hairs
            # that pass continuously over several underlying muscle groups.
            if pts[len(pts)//2][1]<=.0:
                xsec=path(pts,np.linspace(0.,1.,l*3)[:,None])
                az=np.arcsin(np.linspace(-1.,1.,max(16,num//2)))[None,:]
                surf=ring(xsec,az)
                i=np.clip(np.rint(100.*surf[...,0]+240).astype(int),0,480)
                j=np.clip(np.rint(100.*surf[...,2]+11).astype(int),0,264)
                np.maximum.at(self.form,(j,i),-surf[...,1])
            along=path(pts,np.linspace(0.,1.,l)[:,None])
            alpha=np.linspace(-pi,pi,23)[None,:]
            co=ring(along,alpha)
            c=.011+power*(.032+.028*np.sin(alpha))*(.82+.35*np.sin(co[...,0]*22.-co[...,2]*9))
            self.k.sheet(co,heat(c,.017),mirror)
        a=self.rand(num)
        b=self.rand(num)
        c=self.rand(num)
        d=self.rand(num)
        u=np.linspace(0,1,l)[None,:]
        h=fill(np.sin(pi*u))**.54
        o=(np.arange(num)[:,None]+a)/num
        az=(o-.5)*3.55+(b-.5)*.063
        freq=1.+.5*self.rand(num)
        ridges=.041*np.sin(az*17.+1.2)
        phase=self.n*tau
        s=path(pts,u)
        base=np.sin(u*pi)
        flow= drift*(.69*np.sin(2*pi*u+.52)+.41*np.cos(1.1*pi*u-az)-.36)
        az=az+ridges+flow*np.cos(az*.91)+wrap*(u-.5)+sweep*base
        az+=.064*np.sin(u*2*pi*freq+a*tau)+.036*np.sin(2.*phase*.48-az*4+u*6)
        az+=(c-.5)*.14
        p=ring(s,az)
        r=unit(p-s[...,:3])
        p+=r*(pad*(1.35+.91*b+.77*np.sin(d*tau+u*5.6)))[...,None]
        p[...,1]-=.0006
        gleam=fill(1.-np.cos(az))**4
        power_base=.19+1.18*c**2+2.1*d**8
        flutter=.23+.58*np.cos(u*3.43+b*2.6-az*2.2)**2+.82*gauss((np.sin(u*5.+az*3.1-phase*.75+5.2*a))/.27)
        pulse=self.pulse(p[...,0])*(.15+.85*fill((p[...,2]-.89)*2.1))
        f=power*power_base*(flutter+.11)*(1.+edge*1.92*gleam)*(.4+.7*h)
        f*=1.+1.62*pulse
        temp=.012+.23*b**3+.13*gleam+.22*pulse+.06*fill((f-1.)*.33)+tint
        wid=w*(.43+.81*a**1.4+.31*d)*(.17+.94*h)*(.88+.28*gleam)
        flick=.78+.22*np.sin(u*9.-a*11+phase*.51)
        self.w.ribbon(p,wid,heat(f*flick*mix,temp),mirror)
    def line(self,pts,energy=3.,r=.0019,white=.2,L=19,mirror=False):
        u=np.linspace(0.,1.,L)[None,:]
        p=path(pts,u)
        taper=fill(np.sin(pi*u))**.58
        self.w.ribbon(p,r*(.11+taper),heat(energy*(.38+.72*taper),white),mirror)
    def oval(self,ctr,dx,dz,tone,ir=0.,n=30):
        a=np.linspace(0,tau,n)[None,:]
        r=np.linspace(ir,1.,4)[:,None,None]
        p=V(ctr)+r*(np.cos(a)[...,None]*V(dx)+np.sin(a)[...,None]*V(dz))
        self.w.sheet(p,tone)
    def torso(self):
        def body(x,lo,hi,width):
            shift=blend(self.a,self.b,clamp((x+.66)/1.25))
            return span(x,.5*(lo+hi)+shift,.5*(hi-lo),width)
        self.loft([body(*row) for row in [
            (-1.014,1.238,1.286,.038),(-.984,1.141,1.389,.136),
            (-.889,1.053,1.481,.217),(-.754,.997,1.536,.248),
            (-.608,1.021,1.544,.261),(-.445,1.024,1.495,.253),
            (-.273,.978,1.470,.262),(-.077,.922,1.474,.291),
            (.129,.885,1.516,.303),(.341,.871,1.585,.274),
            (.514,.885,1.567,.234),(.675,.943,1.471,.218),
            (.775,1.020,1.357,.169),(.812,1.144,1.252,.050)]],
            168,59,power=.78,drift=.49,wrap=.36,sweep=-.121,pad=.0022,w=.00135)
    def limbs(self,front,side):
        root,arm,knee,fet,foot,angle,q=leg(self.n,front,side)
        R,E,K,F,H=map(V,(root,arm,knee,fet,foot))
        U=axis(R,E)
        T=axis(E,K)
        C=axis(K,F)
        P=axis(F,H)
        u,v,w=orient(U),orient(T),orient(C)
        near=side<0
        power=1.08 if near else .521
        if front:
            s=V([.36+.21*(R[0]-.64),side*.094,1.562+self.b])
            m1=blend(s,R,.5)
            m1[1]=side*.155
            self.loft([span(s[0],s[2],.015,.018,s[1],.04),
                band(blend(s,m1,.47),V([.95,0.,.33]),.148,.09),
                band(m1,V([.90,0.,.46]),.222,.146),
                band(blend(m1,R,.62),V([.952,0.,.3]),.224,.152),
                band(R,V([1.,0.,.08]),.194,.156),
                band(R+[.013,0,-.086],V([.98,0.,-.14]),.139,.132),
                band(R+[.009,0,-.14],V([.96,0.,-.18]),.057,.064)],
                82,28,power=power*.63,drift=.39,wrap=.38,sweep=.49,w=.00154)
            arm0=R+[0.,0.,.073]
            self.loft([band(arm0,u,.046,.051),
                band(R,u,.128,.128),
                band(R+.10*U,u,.138,.13),
                band(blend(R,E,.68),u,.119,.108),
                band(E,u,.084,.082),
                band(E+.038*U,u,.059,.056),
                band(E+.061*U,u,.022,.022)],
                50,24,power=power*.66,drift=.16,wrap=-.7,w=.00128,mirror=True)
        else:
            # Gluteal mass and quadriceps. The broad end is tied into the rump,
            # the lower end travels with the stifle.
            s=V([-.674,side*.087,1.531+self.a])
            mid=R.copy()
            mid[1]=side*.137
            self.loft([band(s,V([1.,0.,.05]),.053,.029),
                band(blend(s,mid,.30),V([1.,0.,.01]),.223,.124),
                band(blend(s,mid,.67),V([1.,0.,-.08]),.288,.167),
                band(mid,V([1.,0.,-.14]),.305,.179),
                band(blend(mid,E,.34),unit(V([1.,0.,.06])-u*.17),.261,.17),
                band(blend(mid,E,.66),-u,.179,.134),
                band(E,-u,.096,.077),
                band(E+.044*U,-u,.073,.053),
                band(E+.068*U,-u,.015,.017)],
                118,32,power=power*.66,drift=.49,wrap=.68,sweep=-.19,w=.00148,mirror=True)
            # Hamstring gathers and opens as the hock flexes.
            a=V([-.884,side*.116,1.325+self.a])
            r=blend(E,K,.28)
            d=orient(r-a)
            self.loft([band(a,d,.032,.036),band(blend(a,r,.19),d,.108,.099),
                 band(blend(a,r,.42),d,.124,.124),band(blend(a,r,.73),d,.097,.096),
                 band(r,d,.054,.052),band(r+T*.066,d,.013,.02)],
                 40,24,power=power*.75,drift=.28,wrap=.67,w=.00124,mirror=True)
        big=.104 if front else .121
        self.loft([band(E-.054*T,v,.018,.035),
            band(E,v,.078,.074),band(E+T*.077,v,big,big*.826),
            band(blend(E,K,.39),v,big*.826,big*.73),
            band(blend(E,K,.64),v,.057 if front else .069,.043 if front else .048),
            band(K-.056*T,v,.042,.034),
            band(K,v,.047 if front else .059,.043),
            band(K+.029*T,v,.031,.029),band(K+.048*T,v,.011,.014)],
            42,23,power=power*1.01,drift=.283,wrap=-.56,w=.00114,mirror=True)
        self.loft([band(K-.043*C,w,.012,.013),band(K,w,.051 if front else .059,.043),
            band(K+.043*C,w,.042,.032),
            band(K+.098*C,w,.031,.023),
            band(blend(K,F,.6),w,.029,.021),
            band(F-.043*C,w,.033,.026),band(F,w,.046,.037),
            band(F+C*.028,w,.037,.029),band(F+C*.042,w,.009,.014)],
            27,20,power=power*1.04,drift=.19,wrap=.27,w=.00107,mirror=True)
        # Tendons define the back of the cannon. Low mass, bright long glints.
        for dt in (-1,1):
            delta=V([0,-.007,0])
            self.line([K+w*(dt*.035),K+.065*C+w*(dt*.04)+delta,
                       blend(K,F,.55)+w*(dt*.032)+delta,F+w*(dt*.04),F+.035*P+w*dt*.024],
                       power*2.09,.00167,.127,mirror=True)
        via=orient(P)
        self.loft([band(F-P*.032,via,.011,.019),band(F,via,.042,.034),
                   band(F+.051*P,via,.031,.025),band(F+.107*P,via,.044,.042),
                   band(H,via,.040,.042)],24,16,power=power,drift=-.16,wrap=.58,w=.0011,mirror=True)
        self.hoof(H,angle,power,q)
    def hoof(self,H,angle,power,q):
        ex=V([cos(angle),0.,sin(angle)])
        up=V([-sin(angle),0.,cos(angle)])
        def center(x,z):
            return H+ex*x+up*z
        self.loft([band(center(-.014,.058),ex,.035,.037),
                   band(center(-.013,.036),ex,.053,.049),
                   band(center(-.003,-.013),ex,.059,.056),
                   band(center(.008,-.051),ex,.067,.059),
                   band(center(.008,-.056),ex,.066,.057)],
                   25,12,power=power*1.11,drift=.13,wrap=.31,w=.00123,mirror=True)
        for x,z,rad,color in ((-.013,.037,.054,2.7),(.008,-.047,.067,3.),(.008,-.055,.067,5.9)):
            a=np.linspace(-pi*.55,pi*.55,23)[None,:]
            p=center(x,z)+ex*(rad*np.sin(a))[...,None]-V([0.,1.,0.])*(.90*rad*np.cos(a))[...,None]
            self.w.ribbon(p,.00203,heat(power*color*(1.+1.6*exp(-(q/.097)**2)),.212),True)
    def head(self):
        p=self.n*tau
        l=self.f
        lift=.105*cos(p-1.11)-.026*sin(2*p+.43)
        poll=V([1.195+.036*sin(p-1.8)+.074*l,0.,1.827+lift-.057*l])
        tilt=-.702+.089*sin(p-.19)+.071*l
        dx=V([cos(tilt),0,sin(tilt)])
        dz=V([-sin(tilt),0,cos(tilt)])
        dy=V([0.,1.,0.])
        def at(x,y,z):
            return poll+x*dx+z*dz+y*dy
        # The two rails are the neckline and the ventral jugular groove.
        crest=V([[.313,0.,1.558+self.b],[.513,0.,1.624+self.b],
                 [.682+.017*l,0.,1.706+.71*self.b+.29*lift],
                 [.884+.031*l,0.,1.784+.45*self.b+.55*lift-.018*l],
                 poll+[-.139,0.,.004],poll+[.019,0.,.012]])
        low=V([[.622,0.,.998+self.b],[.766,0.,1.101+self.b],
               [.874+.026*l,0.,1.285+.71*self.b+.29*lift],
               [1.024+.053*l,0.,1.444+.42*self.b+.58*lift-.04*l],
               at(.09,0.,-.238),at(.151,0.,-.143)])
        neck=[]
        for a,b,w in zip(crest,low,[.153,.179,.161,.119,.097,.065]):
            neck.append((*(.5*(a+b)),(a[0]-b[0])*.5,(a[2]-b[2])*.5,w))
        self.loft(neck,112,42,power=1.,drift=.351,wrap=-.69,sweep=.12,pad=.0019,w=.00127)
        def jaw(x,lo,hi,r):
            return band(at(x,0.,(lo+hi)*.5),dz,(hi-lo)*.5,r)
        self.loft([jaw(*k) for k in [
            (-.055,-.129,-.051,.038),(-.029,-.211,-.003,.073),
            (.015,-.256,.025,.099),(.092,-.273,.062,.124),
            (.161,-.249,.079,.125),(.231,-.217,.073,.113),
            (.29,-.164,.053,.097),(.382,-.144,.021,.078),
            (.457,-.147,.009,.071),(.517,-.167,.017,.079),
            (.566,-.181,.028,.089),(.621,-.163,.017,.082),
            (.652,-.114,-.011,.067),(.666,-.077,-.044,.035)]],
            87,46,power=.954,drift=.28,wrap=.51,sweep=.067,pad=.00172,w=.00128)
        self.loft([jaw(.238,-.177,-.12,.034),jaw(.441,-.177,-.124,.047),
                   jaw(.522,-.207,-.121,.066),jaw(.609,-.196,-.133,.063),
                   jaw(.629,-.157,-.147,.022)],22,18,power=.68,wrap=-.43)
        self.dressing(crest,low,poll,dx,dz)
        # Paired pinnae, with a dark interior lip. The two ears listen independently.
        for i in (-1,1):
            a=at(.021+.032*i,.057*i,.009)
            tip=a+V([.04+i*.056+.048*sin(1.9*self.t+i+.65*sin(p)),.042*i,.164+.012*i])
            e=unit(tip-a)
            sideways=V([e[2],0.,-e[0]])
            self.loft([band(a,sideways,.026,.024),
                   band(blend(a,tip,.28),sideways,.04,.025),
                   band(blend(a,tip,.573),sideways,.034,.021),
                   band(blend(a,tip,.9),sideways,.014,.009),
                   band(tip,sideways,.002,.003)],17,18,power=.91 if i<0 else .54,
                   drift=.24,wrap=.41,w=.00113)
            self.line([a+.019*sideways-.020*dy,blend(a,tip,.44)+.029*sideways-.019*dy,tip],
                      4.,.00187,.21)
        # Eye cut into the whorl, iris and the little mirrored pin of sky.
        eye=at(.201,-.129,.001)
        self.oval(eye,.040*dx,.026*dz,V([.009,.001,.001]))
        self.oval(eye-.0006*dy,.032*dx,.014*dz,heat(1.2,.14),.86)
        self.oval(eye-.0013*dy+.004*dx,.015*dx,.014*dz,heat(1.28,.09))
        self.oval(eye-.0017*dy+.005*dx,.011*dx,.011*dz,V([.013,.003,.001]))
        self.oval(eye-.0028*dy+.009*dx+.005*dz,.0043*dx,.003*dz,heat(11.,.72))
        self.line([at(.119,-.117,-.031),at(.169,-.134,.017),at(.191,-.137,.027),
                   at(.223,-.133,.021),at(.252,-.108,-.03)],4.36,.0022,.23)
        self.line([at(.079,-.132,-.105),at(.169,-.132,-.041),
                   at(.214,-.134,-.029),at(.276,-.101,-.046)],2.,.0017,.12)
        # Flared nostril and two lines defining lip and lower jaw.
        nostril=at(.581,-.095,-.034)
        self.oval(nostril,dx*.032+dz*.014,dz*.021-dx*.014,V([.013,.002,.001]))
        self.oval(nostril-.0006*dy,dx*.032+dz*.014,dz*.021-dx*.014,heat(1.18,.16),.94)
        self.line([at(.501,-.073,-.054),at(.554,-.094,-.018),at(.591,-.097,-.004),
                   at(.621,-.082,-.021),at(.629,-.074,-.074)],4.6,.0021,.24)
        self.line([at(.454,-.053,-.133),at(.507,-.077,-.12),at(.563,-.093,-.137),
                  at(.637,-.067,-.136)],.003,.005,.0)
        self.line([at(.454,-.054,-.138),at(.52,-.082,-.128),at(.588,-.091,-.149),
                   at(.626,-.082,-.151)],2.4,.00167,.24)
        self.line([at(.007,-.089,-.211),at(.095,-.108,-.244),at(.20,-.111,-.197),
                  at(.291,-.095,-.142),at(.425,-.082,-.13)],3.1,.002,.216)
        self.hair(crest,poll,dx,dz)
    def dressing(self,crest,low,poll,dx,dz):
        # Comb a second system of long filaments over the moving muscle envelopes.
        # They remain continuous across the shoulder, scapula, croup and jaw.
        field=self.form
        for i in range(2):
            q=[np.roll(field,dx,axis=ax) for ax in range(2) for dx in (-1,1)]
            field=np.maximum(field,np.maximum.reduce(q)-.004)
        for i in range(2):
            q=[np.roll(field,di,axis=ax) for ax in range(2) for di in (-1,1)]
            field=.50*field+.125*sum(q)
        rng=np.random.default_rng(66142)
        def coat(keys,num,power=.78,r=.00128,n=45,mir=False):
            a,b,c,d,e,f=[rng.random((num,1)) for i in range(6)]
            u=np.linspace(0.,1.,n)[None,:]
            mu=(np.arange(num)[:,None]+a)/num
            phase=self.n*tau
            v=2.*mu-1.+.061*np.sin(51.*mu)+.152*np.cos(11.*mu+u*5.6)
            v+=.042*np.sin(7.6*u+5.*a+phase*.45)+.052*(c-.5)
            m=path(keys,u)
            x=m[...,0]+v*m[...,2]
            z=m[...,1]+v*m[...,3]
            ix=np.clip(100.*x+240,1,478)
            iz=np.clip(100.*z+11,1,262)
            i=ix.astype(int)
            j=iz.astype(int)
            val=blend(blend(field[j,i],field[j,i+1],ix-i),
                blend(field[j+1,i],field[j+1,i+1],ix-i),iz-j)
            p=pos(x,-val-.0045-.0039*e,z)
            h=fill(np.sin(pi*u))**.56
            pulse=self.pulse(x)*(.17+.83*fill((z-.917)*1.86))
            half=(.51+.74*b+.19*c)*r*h*fill((val-.057)*24.)
            glint=gauss(np.sin(u*5.8+v*.78+.48*phase+5.14*e)/.32)
            bright=(.25+1.33*d*d+1.9*f**8)*power*(.4+.59*np.sin(v*5.+u*6.+e)**2+.91*glint)
            bright*=.24+.82*h
            self.w.ribbon(p,half,heat(bright*(1.+1.41*pulse),.026+.17*b+.23*glint+.211*pulse),mir)
        a,b=self.a,self.b
        # Topline streams round the scapula and across the crest.
        coat([(-.94,1.285+a,0.,.026),(-.763,1.435+a,-.036,.051),
              (-.552,1.465+a,.023,.046),(-.143,1.391+.55*a+.45*b,.059,.059),
              (.238,1.476+b,.038,.066),(.412,1.499+b,.024,.063),
              (.697,1.523+b*.78,.029,.085),(.962,crest[3,2]-.147,-.053,.082),
              (poll[0]-.064,poll[2]-.076,-.024,.031),
              (poll[0]+.089,poll[2]-.043,.002,.018)],44,.72,n=68)
        coat([(-.84,1.211+a,-.018,.013),(-.732,1.277+a,.005,.049),
              (-.55,1.309+a,.013,.089),(-.25,1.268+.68*a+.32*b,.061,.102),
              (.092,1.251+.27*a+.73*b,.04,.109),
              (.333,1.346+b,-.016,.098),(.518,1.361+b,.025,.07),
              (.715,1.248+b,.006,.017)],39,.76,n=57)
        # A long slip from the withers down each forearm.
        for front in (False,True):
            R,E,K,F,H=map(V,leg(self.n,front,-1)[:5])
            u,v,w=orient(E-R),orient(K-E),orient(F-K)
            def mid(P,N,m):
                return P[0],P[2],m*N[0],m*N[2]
            if front:
                keys=[(-.079,1.419+a*.34+b*.66,.038,.029),
                      (.199,1.487+b,.008,.054),
                      (.393,1.437+b,.083,.064),
                      (.493+.39*(R[0]-.629),1.321+b,.106,.036),
                      mid(R+[-.046,0.,.007],V([1.,0.,.0]),.118)]
                u,v,w=-u,-v,-w
                p=.77
            else:
                keys=[(-.086,1.396+a*.5+b*.5,.021,.016),
                      (-.388,1.387+a,.012,.052),
                      (-.611,1.395+a,.042,.079),
                      (-.757,1.309+a,-.113,.044),
                      mid(R+[-.116,0.,-.114],V([-1.,0.,0.]),.133)]
                p=.84
            keys+= [mid(blend(R,E,.72),u,.077),
                    mid(E,unit(u+v),.063),
                    mid(blend(E,K,.35),v,.069),
                    mid(blend(E,K,.78),v,.039),
                    mid(K,unit(v+w),.024),
                    mid(blend(K,F,.35),w,.012)]
            coat(keys,45,p,.00115,n=58,mir=True)
        # Jowl to throat, then along the side of the neck.
        A=poll+.204*dx-.188*dz
        B=poll+.042*dx-.173*dz
        coat([(.471,1.141+b,-.011,.036),(.639,1.322+b,-.033,.065),
              (.891,low[3,2]+.072,-.041,.074),
              (B[0]-.1,B[2]-.031,-.056,.063),
              (B[0],B[2],-.013,.075),(A[0],A[2],.014,.038)],
              31,.79,.00112,n=35)
    def hair(self,crest,poll,dx,dz):
        n=self.n
        t=self.t
        f=self.f
        phase=tau*n
        def strand_color(p,u,a,b,c,base):
            dt=t-2.904+.136*(p[...,0]-1.036)+.042*(a-.5)
            pulse=.807*gauss(dt/.092)+.207*gauss((dt-.047)/.177)
            spark=gauss(np.sin(phase*.63+12*u+b*6.)/.33)
            energy=base*(.16+c**3*2.3+1.53*b**9)*(.68+.55*np.sin(5.*u+a*4.4)**2+.45*spark)
            energy*=1.+4.91*pulse
            temp=.019+.203*a**3+.084*spark+.454*pulse
            return heat(energy,temp)
        def hairset(k,L):
            a,b,c,d,e,g,h,j=[self.rand(k) for _ in range(8)]
            return np.linspace(0.,1.,L)[None,:],a,b,c,d,e,g,h,j
        # A delayed travelling wave runs through each tuft. Locks are coherent
        # at the root and divide progressively into finer flights of hair.
        u,a,b,c,d,e,g,h,j=hairset(315,46)
        lock=np.floor(a*9.)/9.
        l=lock+.057*(d-.5)
        loose=(b**6)
        length=.78+.526*g+.172*loose+.048*f
        s=u*length
        z0=1.414+self.a
        wave=phase-s*4.43-l*1.95
        broad=(.100+.084*loose)*np.sin(2.24*s+2.4+3.56*l)
        x=-.918-s-.019*np.cos(7*s-phase*.41+6*l)*u
        y=(l-.5)*.097+.031*(c-.5)+(.125*np.sin(4.*s+8*l-.47*phase)+.123*(d-.5))*u
        z=z0+.041*(e-.5)+.047*(l-.5) + .045*np.sin(np.minimum(3.8,s*4.8))
        z+=(-.15-.26*l+.087*f)*s + (.34*(l-.5)+.053*(h-.5))*s**.84
        z+=u*(-.75*self.a+.081*np.sin(wave)+.052*np.sin(7.*s-.57*phase+5*l))
        z+=broad*s + (.049+.024*f)*np.sin(7.3*s-.69*phase+10.*l)*s**.62
        z+=.017*np.sin(11*s+6.28*c-1.33*phase)*u+(.23*(j-.5)*loose)*s
        p=pos(x,y,z)
        taper=np.maximum(0,1-u)**.51
        half=(.00076+.00154*h+.00038*e)*taper*(1.-.41*loose)
        self.w.ribbon(p,half,strand_color(p,u,a,e,c,1.06)*(1.-.48*u)[...,None])
        # Main crest and shorter, windblown fringe. Near-side hair sweeps across
        # the neck; a narrow row of backlit flyaways describes the top contour.
        u,a,b,c,d,e,g,h,j=hairset(276,37)
        lock=np.floor(a*12.)/12.
        lam=.21+.783*(lock+.084*b)
        root=path(crest,lam)
        l=lock+.061*(d-.5)
        loose=g**7
        length=.451+.281*lam+.190*loose+.224*(h-.5)+.084*f
        s=u*length
        x=root[...,0]-s+.026*np.sin(u*5.4)
        y=root[...,1]+.055*(b-.5)+(-.081+.153*(d-.5))*np.sin(2.08*u)+.032*np.sin(7*l+4*u-.38*phase)*u
        z=root[...,2]-.019+.051*(d-.5)+(.091+.042*l+.063*loose)*np.sin(u*3.55)
        z+=(-.221+.080*f+.33*(l-.5)-.45*(d-.514))*s+.054*np.sin(7.7*s-.83*phase+8.*l)*u
        z+=.049*np.sin(10.2*s+5.*l-phase*.61)*u+.013*np.sin(17.*s+j*6.-phase*.87)*u
        z+=.085*loose*u
        p=pos(x,y,z)
        half=(.00069+.00124*h+.00039*c)*np.maximum(0,1-u)**.65
        self.w.ribbon(p,half,strand_color(p,u,a,e,g,1.15))
        u,a,b,c,d,e,g,h,j=hairset(32,20)
        p=poll + (dx*.071+dz*.042)[None,None,:]
        x=p[...,0]+.083*np.sin(3.8*u)-u*(.083+.156*c)
        y=-.046-a*.052-.011*np.sin(u*6.+4*c)
        z=p[...,2]+.027*(b-.5)+.08*np.sin(3.6*u)+.02*u*np.sin(phase-5*a)
        p=pos(x,y,z)
        self.w.ribbon(p,.00124*(.39+h)*(1.-u),strand_color(p,u,a,b,d,.98))

# Lighting and optics --------------------------------------------------
def graph(name):
    mat=bpy.data.materials.new(name)
    mat.use_nodes=True
    nt=mat.node_tree
    nt.nodes.clear()
    add=nt.nodes.new
    out=add('ShaderNodeOutputMaterial')
    return mat,add,nt.links.new,out

def thread_material(brass=False):
    mat,node,link,out=graph('Banked embers' if brass else 'Filaments')
    attr=node('ShaderNodeAttribute')
    attr.attribute_name='Flux'
    if brass:
        s=node('ShaderNodeBsdfPrincipled')
        s.inputs['Base Color'].default_value=(.021,.004,.002,1)
        s.inputs['Metallic'].default_value=.77
        s.inputs['Roughness'].default_value=.48
        link(attr.outputs['Color'],s.inputs['Emission Color'])
        s.inputs['Emission Strength'].default_value=.75
    else:
        s=node('ShaderNodeEmission')
        link(attr.outputs['Color'],s.inputs['Color'])
    link(s.outputs[0],out.inputs[0])
    return mat

def lighting(scene):
    world=bpy.data.worlds.new('Over the pass')
    scene.world=world
    world.use_nodes=True
    bg=world.node_tree.nodes.get('Background')
    bg.inputs['Color'].default_value=(.013,.026,.056,1)
    bg.inputs['Strength'].default_value=.44
    for name,p,aim,color,energy,size in [
        ('Cool rim',(-2.1,1.4,3.9),(-.21,0,1.15),(.41,.61,1.),84.,2.3),
        ('Copper strip',(1.9,-1.8,2.98),(.18,0,1.25),(1.,.39,.13),62.,1.63),
        ('Skim',(-2.48,-.73,.3),(-.26,0,1.2),(1.,.20,.043),48.,.83)]:
        data=bpy.data.lights.new(name,type='AREA')
        data.color=color
        data.energy=energy
        data.size=size
        data.use_shadow=False
        ob=add(bpy.data.objects.new(name,data))
        ob.location=p
        ob.rotation_euler=(Vector(aim)-Vector(p)).to_track_quat('-Z','Y').to_euler()

def halation(scene):
    tree=bpy.data.node_groups.new('Copper halation','CompositorNodeTree')
    scene.compositing_node_group=tree
    tree.interface.new_socket(name='Image',in_out='OUTPUT',socket_type='NodeSocketColor')
    image=tree.nodes.new('CompositorNodeRLayers')
    out=tree.nodes.new('NodeGroupOutput')
    bloom=tree.nodes.new('CompositorNodeGlare')
    bloom.inputs['Type'].default_value='Fog Glow'
    bloom.inputs['Quality'].default_value='High'
    for label,value in [('Threshold',.54),('Strength',1.52),('Size',.68)]:
        if bloom.inputs.get(label):
            bloom.inputs[label].default_value=value
    tree.links.new(image.outputs['Image'],bloom.inputs['Image'])
    tree.links.new(bloom.outputs['Image'],out.inputs[0])

def build(width,height,final):
    scene=bpy.context.scene
    scene.render.engine='BLENDER_EEVEE'
    scene.eevee.taa_render_samples=20 if final else 8
    scene.view_settings.view_transform='AgX'
    scene.view_settings.look='AgX - Medium High Contrast'
    scene.view_settings.exposure=.12
    scene.render.use_motion_blur=False
    lens=bpy.data.cameras.new('Low track')
    lens.lens=68.
    lens.sensor_width=36.
    lens.clip_end=650.
    cam=add(bpy.data.objects.new('Low track',lens))
    cam.location=(0.,-10.3,.86)
    cam.rotation_euler=(Vector((0.,0.,.775))-cam.location).to_track_quat('-Z','Y').to_euler()
    scene.camera=cam
    lighting(scene)
    halation(scene)
    wiremat=thread_material()
    wire=Stream('Filaments',wiremat,True)
    core=Stream('Underglow',thread_material(True),True)
    scenery=skyline(wiremat)
    wet=water()
    def draw(t):
        dist=track(phase(t))
        for ob in scenery:
            ob.location.x=-dist
        wet.default_value=(dist,0.,0.)
        n=phase(t)
        wire.reset(n)
        core.reset(n)
        runner=Courser(wire,core,n,t)
        runner.torso()
        for side in (1,-1):
            for front in (False,True):
                runner.limbs(front,side)
        runner.head()
        glints(wire,n)
        splashes(wire,t,n)
        drift(wire,t,n)
        wire.commit()
        core.commit()
    return draw

# Environment --------------------------------------------------------
def skyline(mat):
    """Separate, long mountain ridges in perspective, blue with distance."""
    rng=np.random.default_rng(75112)
    objects=[]
    def station(name,depth):
        s=Stream(name,mat)
        k=(depth+10.3)/10.3
        def place(x,z):
            return pos(x*k,depth,.86+(z-.86)*k)
        return s,place
    sky,place=station('Night over the tarn',318.)
    x=np.linspace(-4.2,5.,284)[None,:]
    z=np.linspace(.7,2.64,86)[:,None]
    cloud=np.zeros((len(z),x.size))
    for j in range(1,24):
        cloud+=np.sin(x*(1.33+.54*j)+z*6.*j+rng.random()*tau+
                    .47*np.sin(2.15*x-6.*z))*j**-.81
    cloud=.55+.45*np.tanh(cloud+.57)
    v=gauss((z-.95)/.822)
    c=V([.0022,.0051,.014])+v[...,None]*V([.028,.071,.112])
    c=c+((.48+.82*cloud)*gauss((z-1.027)/.452))[...,None]*V([.019,.049,.061])
    c+=gauss((x-1.62)/1.43)[...,None]*v[...,None]*V([.017,.018,.018])
    sky.sheet(place(x,z),c)
    n=700
    x=rng.uniform(-3.6,5.2,(n,1,1))
    z=rng.uniform(1.,2.43,(n,1,1))
    r=.00084+.0013*rng.random((n,1,1))
    stars=place(x+r*V([[-1,1],[-1,1]]),z+r*V([[-1,-1],[1,1]]))
    stars[...,1]-=.02
    sky.sheet(stars,(.085+1.42*rng.random((n,1,1,1))**4)*V([.54,.68,1.]))
    sky.commit()
    objects.append(sky.ob)
    for i,(depth,h,amplitude,dye) in enumerate([
        (179.,1.225,.346,[.026,.063,.106]),
        (94.,1.121,.289,[.013,.038,.068]),
        (42.,1.012,.288,[.007,.021,.042]),
        (21.,.929,.166,[.004,.011,.023]),
        (9.,.777,.127,[.002,.005,.011])]):
        stream,place=station('The five ridges %02d'%i,depth)
        start=-3.4
        end=3.4+43.*10.3/(depth+10.3)
        x=np.linspace(start,end,int(180*(end-start)))[None,:]
        hgt=np.zeros_like(x)
        for scale in (1.,.38,.18,.088,.037,.016,.007):
            amp=scale**.82
            q=np.arange(start-1.,end+1.,scale)
            rr=rng.uniform(-1.,1.,len(q))
            r=(x-q[0])/scale
            u=r-np.floor(r)
            ix=np.floor(r).astype(int)
            hgt+=amp*blend(rr[ix],rr[ix+1],.63*u+.37*u*u*(3.-2.*u))
        hgt=amplitude*hgt+h
        if i==0:
            hgt+=.225*gauss((x+1.86)/.684)+.123*gauss((x-2.39)/.74)
        foot=.86-.86*10.3/(10.3+depth)
        hgt=np.maximum(hgt,foot+.016)
        f=np.linspace(0.,1.,19)[:,None]**1.56
        z=hgt-f*(hgt-foot)
        slope=np.gradient(hgt,axis=1)/np.gradient(x,axis=1)
        facet=.62+.38*np.tanh(slope*1.43+.2)
        # A cold broken edge beneath each summit, then overlapping banks of mist.
        frost=np.exp(-f*27.)*facet*(.5+.37*np.sin(11.*x+6.*z))
        c=(.93+.091*np.cos(1.56*x-2.2*z))[...,None]*V(dye)
        c+=(.0031*(5.-i)*frost)[...,None]*V([.55,.71,1.])
        haze=gauss((z-.862+.039*i)/(.139-.006*i))*(.72+.23*np.sin(2.74*x+i +z*5.2)+.16*np.sin(x*6.1-z*13.2))
        c+=haze[...,None]*V([.014,.032,.056])*(.92 if i<4 else .39)
        c+=((.8+.2*np.sin(3.61*x))*gauss((z-.628)/.048))[...,None]*V([.004,.012,.022])
        stream.sheet(place(x,z),c)
        if i>=3:
            # A black comb of wind-bent firs on the two nearest ridges.
            count=int((end-start)*(120 if i==3 else 81))
            tx=rng.uniform(start,end,(count,1))
            h=(.014+.064*rng.random((count,1))**2.3)*(.62 if i==3 else 1.)
            z0=np.interp(tx,x[0],hgt[0])-.013
            f0=V([0.,.27,.23,.49,.46,.73,.69,1.])[None,:]
            widths=V([.31,.12,.225,.08,.185,.05,.11,.0008])[None,:]
            xx=tx+.071*h*f0
            zz=z0+h*f0
            p=place(xx[...,None]+(h*widths)[...,None]*V([-1.,1.]),zz[...,None])
            p[...,1]-=.065
            col=(.91+.44*rng.random((count,1,1,1)))*V(dye)
            stream.sheet(p,col)
        stream.commit()
        objects.append(stream.ob)
    # Moonlight catches shallow ripples on the distant side of the track.
    # Their real perspective motion gives the foreground an independent pace.
    s=Stream('Moonlit shallows',mat)
    count=12564
    rng=np.random.default_rng(1623)
    def random():
        return rng.random((count,1))
    x=rng.uniform(-4.,49.,(count,1))
    y=-4.6+13.45*random()
    z=.00051+.0034*random()
    u=np.linspace(-1.,1.,5)[None,:]
    length=.009+.195*random()**2
    xx=x+length*u
    yy=y+.014*u*np.sin(x*1.84)
    height=.00064+.00188*random()**2
    light=.022+.092*random()**3+.247*random()**19
    amp=(.38+.94*gauss((y-6.)/2.11))*(.94+.6*np.sin(1.61*x+y*1.48))
    cols=(amp*light*(1.-.69*u*u))[...,None]*V([.32,.62,1.])
    s.ribbon(pos(xx,yy,z),height*(1.-u*u),cols)
    s.commit()
    objects.append(s.ob)
    return objects

def water():
    # A thin, partially transparent skin above the displaced virtual images.
    # Two scales of stretched noise interrupt the specular paths with dark wavelets.
    mat,node,link,out=graph('Hammered water')
    mat.surface_render_method='BLENDED'
    if hasattr(mat,'use_transparency_overlap'):
        mat.use_transparency_overlap=False
    def math(op,a,b):
        p=node('ShaderNodeMath')
        p.operation=op
        for i,x in enumerate((a,b)):
            if isinstance(x,(float,int)):
                p.inputs[i].default_value=x
            else:
                link(x,p.inputs[i])
        return p.outputs[0]
    def offset(x):
        m=node('ShaderNodeVectorMath')
        m.operation='ADD'
        link(x,m.inputs[0])
        return m
    def noise(x,scale):
        m=node('ShaderNodeVectorMath')
        m.operation='MULTIPLY'
        link(x,m.inputs[0])
        m.inputs[1].default_value=scale
        a=node('ShaderNodeTexNoise')
        link(m.outputs[0],a.inputs['Vector'])
        a.inputs['Scale'].default_value=1.
        a.inputs['Detail'].default_value=2.
        return a.outputs[0]
    geom=node('ShaderNodeNewGeometry')
    uv=offset(geom.outputs['Position'])
    a=noise(uv.outputs[0],(2.29,5.4,1.))
    b=noise(uv.outputs[0],(6.23,13.42,1.))
    v=math('ADD',math('MULTIPLY',a,.71),math('MULTIPLY',b,.29))
    coverage=math('MULTIPLY',math('SUBTRACT',v,.452),8.78)
    coverage=math('MINIMUM',.88,math('MAXIMUM',coverage,.058))
    attr=node('ShaderNodeAttribute')
    attr.attribute_name='Flux'
    tint=node('ShaderNodeVectorMath')
    tint.operation='SCALE'
    link(attr.outputs['Color'],tint.inputs[0])
    light=math('POWER',math('MULTIPLY',v,2.),4.)
    link(light,tint.inputs['Scale'])
    em=node('ShaderNodeEmission')
    link(tint.outputs[0],em.inputs[0])
    clear=node('ShaderNodeBsdfTransparent')
    mx=node('ShaderNodeMixShader')
    link(coverage,mx.inputs[0])
    link(em.outputs[0],mx.inputs[1])
    link(clear.outputs[0],mx.inputs[2])
    link(mx.outputs[0],out.inputs[0])
    s=Stream('Vitreous track',mat)
    x=np.linspace(-6.,6.,92)[None,:]
    y=np.concatenate((np.linspace(-6.2,5.,85),np.linspace(5.1,44.,36)))[:,None]
    p=pos(x*(10.3+y)/10.3,y,0.)
    moon=gauss((x-1.86)*.819)*.83+.11
    l=.0084+.015*moon+.043*gauss((y-6.)/5.)
    c=l[...,None]*V([.28,.59,1.])
    # A diffuse copper spill on the shallow water, broadest underneath the chest.
    c+=((.067*gauss((x-.62)/.69)+.044*gauss((x+.81)/.76))*gauss((y+.90)/1.20))[...,None]*V([1.,.27,.065])
    s.sheet(p,c)
    s.commit()
    return uv.inputs[1]

def splashes(w,t,n):
    # A new fan is launched from each actual hoof print. The print, splash
    # and spreading ellipse are stationary in track coordinates.
    for front in (True,False):
        for side in (-1,1):
            beat=limb_clock(front,side)
            t0=floor(n-beat)+beat
            age=(n-t0)/(1.246+.202*lengthen(t0))
            x0=strike(front,side,t0)+track(t0)-track(n)
            y0=side*(.132 if front else .145)
            rng=np.random.default_rng(2300+int(10*floor(n-beat))+4*int(front)+side)
            count=112
            def rnd():
                return rng.random((count,1))
            dirn=tau*rnd()
            vx=.19+2.68*rnd()
            vy=np.sin(dirn)*vx*.68
            vx=np.cos(dirn)*vx-1.99*rnd()**2
            vz=.26+2.82*rnd()**1.77
            lum=rnd()
            a0=age-.016*rnd()**3
            onset=rnd()
            a=a0-np.linspace(.0,1.,5)[None,:]*(.004+.029*onset**2)
            a=np.maximum(0.,a)
            x=x0+.059*np.cos(dirn)+a*vx+.005
            y=y0+.048*np.sin(dirn)+a*vy
            z=(vz-6.78*a)*a+.007
            p=pos(x,y,z)
            alive=fill(z*118.)*fill(2.-6.*a)*fill(1.+200.*a0)
            tail=V([.91,1.,.76,.48,.07])[None,:]
            tint=rnd()
            energy=(1.25+21.*lum**2)*(.48+1.9*np.exp(-a*9.))
            col=heat(energy,.196+.21*onset)
            col=np.where((tint>.70)[...,None],energy[...,None]*V([.052,.112,.176]),col)
            w.ribbon(p,(.00076+.00297*rnd()**2)*tail*alive,col*(alive*tail)[...,None],True)
            # Broken concentric wavefronts, brightest at first contact.
            u=np.linspace(0.,1.,10)[None,:]
            start=rnd()*tau
            ang=start+u*(.056+.48*rnd())
            r=(.049+age*(.49+1.34*rnd()))*(1.+.061*np.sin(ang*6.4+4.*start))
            x=x0+r*np.cos(ang)
            y=y0+r*.84*np.sin(ang)
            z=.006+.003*rnd()+.0018*np.sin(ang*10)
            fade=exp(-8.6*age)
            p=pos(x,y,z)
            e=fade*(.3+5.9*rnd()**4)*(.28+.72*np.sin(u*pi))
            w.ribbon(p,(.0005+.0029*rnd())*fill(np.sin(pi*u))**.49,heat(e,.17))
            # A brief hot puddle beneath the moving iron.
            u=np.linspace(0.,1.,13)[None,:]
            x=x0+(rnd()-.5)*.116+(u-.5)*(.045+.151*rnd())
            y=y0+.104*(rnd()-.5)
            z=.009+.005*rnd()
            p=pos(x,y,z)
            r=fill(np.sin(pi*u))**.66
            flash=exp(-age*28.)
            w.ribbon(p,.0024*r*flash,heat((2.+9*rnd())*r*flash,.28))

def drift(w,t,n):
    # A few unspooled embers. Their path begins up in the crest or behind the croup.
    rng=np.random.default_rng(44341)
    count=265
    def rnd():
        return rng.random((count,1))
    a,b,c,d,e,f,g,h=[rnd() for _ in range(8)]
    crest=a<.52
    age=np.mod(d+t*(.627+.21*e),1.)
    x0=np.where(crest,.49+.39*e,-1.11-.56*e)
    y0=.097*(d-.5)
    z0=np.where(crest,1.84+.074*np.sin(n*tau-7.*age),1.26+.132*np.sin(n*tau-8.*age))
    vx=np.where(crest,-3.3,-2.08)*(1.+.61*c)
    vy=(a-.5)*.844
    vz=(b-.35)*1.342
    fall=1.54+.42*f
    u=np.linspace(0.,1.,5)[None,:]
    a0=age-u*(.00072+.0064*f**3)
    x=x0+vx*a0
    y=y0+vy*a0-.121
    z=z0+vz*a0-a0*a0*fall
    p=pos(x,y,z)
    v=fill(age*9.)*fill(1.43-1.9*age)
    pulse=gauss((t-3.23-.61*age)/.29)
    half=(.00083+h**4*.00213)*(.13+.87*np.sin(u*pi))**.41
    col=heat(v*(.32+4.88*g**2)*(1.+3.73*pulse),.114+.123*g+.314*pulse)
    w.ribbon(p,half*v,col)

def glints(w,n):
    # Stretch a small fraction of the mirror returns over cross-wave crests.
    # The plane between these glints stays transparent to the deeper image.
    p=np.concatenate([v[:,:,0,:].reshape(-1,3)[::11] for v,c,r in w.sheets if r])
    col=np.concatenate([c[:,:,0,:].reshape(-1,3)[::11] for v,c,r in w.sheets if r])
    rng=np.random.default_rng(78514)
    def rnd():
        return rng.random((len(p),1))
    a,b,c,d,e=[rnd() for _ in range(5)]
    h=p[:,2:3]
    sc=.86/(.86+h)
    x=p[:,0:1]*sc
    y=(p[:,1:2]+10.3)*sc-10.3
    wave=np.sin(43.*y+7.2*(x+track(n)))
    u=np.linspace(-1.,1.,7)[None,:]
    k=fill(.38+2.*h)
    x=x+k*((a-.56)*.183+.032*wave+u*(.011+.085*b**2))
    y=y+(c-.5)*.152+.0081*np.sin(d*tau+u*2.8)
    z=.0007+.0031*d
    half=.00119*(.24+e)*fill(1.-u*u)**.71
    energy=(.062+.19*d**2)*(.89+.376*wave)*(.94-.34*u**2)
    color=(.84*col+.12*V([1.,.26,.08]))[:,None,:]*energy[...,None]
    w.ribbon(pos(x,y,z),half,color)
