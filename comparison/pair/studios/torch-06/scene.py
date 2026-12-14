"""Pelican Express | A film in PyTorch."""
import math
from math import sin, cos, pi, sqrt, exp, atan2
from functools import lru_cache
import torch as T
import torch.nn.functional as F

TAU = 2*pi
V = lambda *v: T.tensor(v,dtype=T.float32)
tensor = lambda v: v if isinstance(v,T.Tensor) else T.tensor(v,dtype=T.float32)
def xyz(x,y,z):
    return T.stack(T.broadcast_tensors(tensor(x),tensor(y),tensor(z)), -1)
def dot(a,b):
    return (a*b).sum(-1)
def norm(a):
    return a/T.linalg.vector_norm(a,dim=-1,keepdim=True).clamp_min(1.e-9)
def cross(a,b):
    return T.linalg.cross(*T.broadcast_tensors(a,b))
def sat(x):
    return x.clamp(0,1) if isinstance(x,T.Tensor) else min(1.,max(0.,x))
def ramp(a,b,x):
    k=sat((x-a)/(b-a))
    return k*k*(3-2*k)
def mix(a,b,k):
    if isinstance(k,T.Tensor): k=k[...,None]
    return a+(b-a)*k
def wave(x):
    return .5+.5*T.sin(x)
def gauss(x):
    return T.exp(-x*x) if isinstance(x,T.Tensor) else exp(-x*x)
def spline(knots,u):
    # Cardinal spline with equally spaced control rings.
    c=tensor(knots)
    p=sat(u)*(len(c)-1)
    i=p.long().clamp_max(len(c)-2)
    u=(p-i)[...,None]
    a,b,d,e=c[(i-1).clamp_min(0)],c[i],c[i+1],c[(i+2).clamp_max(len(c)-1)]
    return b+.5*u*((d-a)+u*((2*a-5*b+4*d-e)+u*(3*(b-d)+e-a)))
def ry(p,a):
    x,y,z=p.unbind(-1)
    return xyz(x*cos(a)-z*sin(a),y,x*sin(a)+z*cos(a))
def rz(p,a):
    x,y,z=p.unbind(-1)
    return xyz(x*cos(a)-y*sin(a),x*sin(a)+y*cos(a),z)
X,Y,Z=V(1,0,0),V(0,1,0),V(0,0,1)

@lru_cache(None)
def param(n,m):
    return T.linspace(0,1,n)[:,None],T.linspace(0,1,m)[None,:]
@lru_cache(None)
def gridface(n,m):
    a=T.arange(n*m).reshape(n,m)[:-1,:-1].reshape(-1,1)
    return (a+T.tensor([[0,1,m,m,m+1,1]])).reshape(-1,3)

# Surface families used by the light shader
DOWN, VANE, GOURD, HORN, ENAMEL, RUBBER, METAL, BRASS, EYE, LEATHER, SCALE, FLAT, VELVET = range(13)

class Mesh:
    def __init__(self):
        self.v=[]; self.f=[]; self.n=0
    def put(self,p,c,mat,normals=None,uv=None,closed=True):
        if p.ndim==3: p=p[None]
        b,n,m,_=p.shape
        if normals is None:
            du=T.cat([p[:,1:2]-p[:,:1],p[:,2:]-p[:,:-2],p[:,-1:]-p[:,-2:-1]],1)
            v0=p[:,:,1:2]-p[:,:,-2:-1] if closed else p[:,:,1:2]-p[:,:,:1]
            v1=v0 if closed else p[:,:,-1:]-p[:,:,-2:-1]
            dv=T.cat([v0,p[:,:,2:]-p[:,:,:-2],v1],2)
            normals=norm(cross(dv,du))
        if uv is None:
            u,v=param(n,m)
            uv=T.stack(T.broadcast_tensors(u,v),-1)
        attr=T.cat([p,normals.expand_as(p),tensor(c).expand_as(p),uv.expand(b,n,m,2),p.new_full((b,n,m,1),float(mat))],-1)
        self.v.append(attr.reshape(-1,12))
        self.f.append((gridface(n,m)[None]+(T.arange(b)*n*m+self.n)[:,None,None]).reshape(-1,3))
        self.n+=n*m*b
    def merge(self):
        return T.cat(self.v), T.cat(self.f)
    def balls(self,centres,r,c,mat,nu=12,nv=17,basis=None):
        u,v=param(nu,nv)
        u=u*(pi-.002)-pi/2+.001;v=v*TAU
        q=xyz(T.sin(u),T.cos(u)*T.cos(v),T.cos(u)*T.sin(v))
        r=tensor(r).expand(-1,3) if tensor(r).ndim==2 else tensor(r).expand(1,3)
        r=r[:,None,None,:]
        p=q*r;n=norm(q/r)
        if basis is not None: p=p@basis;n=n@basis
        p=p+tensor(centres).reshape(-1,1,1,3)
        self.put(p,c,mat,n)
    def tubes(self,path,r,c,mat,nv=10,axis=None):
        p=tensor(path)
        if p.ndim==2:p=p[None]
        a=norm(T.cat([p[:,1:2]-p[:,:1],p[:,2:]-p[:,:-2],p[:,-1:]-p[:,-2:-1]],1))
        if axis is None:
            side=T.where((a[:,0,2].abs()<.82)[:,None,None],Z,Y)
        else: side=tensor(axis)
        b=norm(cross(a,side));d=cross(a,b)
        phi=T.linspace(0,TAU,nv)[None,None,:,None]
        n=b[:,:,None]*T.cos(phi)+d[:,:,None]*T.sin(phi)
        self.put(p[:,:,None]+n*tensor(r)[...,None,None],c,mat,n)
    def pipe(self,path,r,c,mat,n=24,nv=10,axis=None):
        self.tubes(spline(path,T.linspace(0,1,n)),r,c,mat,nv,axis)
    def ring(self,o,r,rr,c,mat,n=129,m=12,axis=Z):
        a=T.linspace(0,TAU,n)
        p=xyz(T.cos(a),T.sin(a),0)
        if axis is Y: p=p[:,[0,2,1]]
        if axis is X: p=p[:,[2,0,1]]
        p=p*float(r)+tensor(o).reshape(-1,1,3)
        self.tubes(p,rr,c,mat,m,axis)
    def lathe(self,o,profile,c,mat,m=33,axis=Z):
        # Profile of a joint, turned about the axle.
        a=T.linspace(0,TAU,m)[None,:]
        z,r=tensor(profile).unbind(-1);r=r[:,None]
        p=xyz(r*T.cos(a),r*T.sin(a),z[:,None])
        if axis is Y:p=p[:,:,[0,2,1]]
        if axis is X:p=p[:,:,[2,0,1]]
        self.put(p+tensor(o).reshape(-1,1,1,3),c,mat)

class Camera:
    def __init__(self,w,h,t):
        # A dolly eases back as he spreads his wings. Pan into a true side view.
        swell=ramp(2.787,3.48,t)*(1-ramp(4.217,5.06,t))
        yaw=.328*(1-ramp(0,5.16,t))+.022
        self.w=w;self.h=h
        self.span=2.68+.055*ramp(0,2,t)+.675*swell
        self.d=6.05+1.65*ramp(.0,5,t)+1.6*swell
        self.f=h*self.d/self.span
        self.mid=V(.10-.286*swell,1.235+.295*swell,0)
        self.r=V(cos(yaw),0,-sin(yaw))
        radial=V(sin(yaw),0,cos(yaw))
        self.back=norm(radial+.029*Y)
        self.up=cross(self.back,self.r)
        self.eye=self.mid+self.d*self.back
        self.rot=T.stack([self.r,-self.up,-self.back],1)
        self.bias=V(w*.5,h*.5)
    def project(self,p):
        q=(p-self.eye)@self.rot
        k=self.f/q[...,2:3].clamp_min(.01)
        return T.cat([q[...,:2]*k+self.bias,k/self.h],-1)
    def ray(self,i,j):
        return -self.back+((i-self.w*.5)/self.f)[...,None]*self.r-((j-self.h*.5)/self.f)[...,None]*self.up

def spans(count):
    ends=count.cumsum(0)
    length=int(ends[-1])
    ix=T.repeat_interleave(count,output_size=length)
    return ix,(T.arange(length)-T.index_select(ends-count,0,ix))

def scan(p,f,w,h):
    """Scan-convert projected triangles. Pack depth and ownership into one key."""
    depth=T.zeros(h*w,dtype=T.int64)
    size=len(f)+1
    # Split before rasterization to keep intermediates bounded at full resolution.
    for head in range(0,len(f),8000):
        fi=f[head:head+8000]
        tri=T.index_select(p,0,fi.flatten()).view(-1,3,3)
        tri=T.gather(tri,1,tri[:,:,1].argsort(1)[:,:,None].expand(-1,-1,3))
        y=T.ceil(tri[:,:,1]-.5).long().clamp_(0,h)
        ar=y[:,2]-y[:,0]
        if not ar.any():continue
        faces,delta=spans(ar)
        row=y[faces,0]+delta
        a,b,c=T.index_select(tri,0,faces).unbind(1)
        mid=(row+.5<b[:,1])[:,None]
        l,r=T.where(mid,a,b),T.where(mid,b,c)
        k=((row+.5-a[:,1])/(c[:,1]-a[:,1]).clamp_min_(1e-8))[:,None]
        j=((row+.5-l[:,1])/(r[:,1]-l[:,1]).clamp_min_(1e-8))[:,None]
        ab=a+(c-a)*k;bc=l+(r-l)*j
        low=T.minimum(ab[:,0],bc[:,0]);high=T.maximum(ab[:,0],bc[:,0])
        start=T.ceil(low-.5).long().clamp_(0,w)
        widths=T.ceil(high-.5).long().clamp_(0,w)-start
        if not widths.any():continue
        ss,dx=spans(widths)
        xx=T.index_select(start,0,ss)+dx
        slope=(bc[:,2]-ab[:,2])*((bc[:,0]-ab[:,0]).reciprocal().nan_to_num_())
        z=T.index_select(ab[:,2],0,ss)+(xx+.5-T.index_select(ab[:,0],0,ss))*T.index_select(slope,0,ss)
        key=(z*1.e8).long()*size+T.index_select(faces,0,ss)+head+1
        index=T.index_select(row,0,ss)*w+xx
        depth.scatter_reduce_(0,index,key,reduce="amax",include_self=True)
    return depth.reshape(h,w)

# Light probes for a cool open sky, warm paving, a large bounce from the right,
# and the gold key reflected from the sea. A separate orthographic depth map
# catches the moving shadows of the feathers, legs and bicycle.
KEY=norm(V(.55,.52,-.76))
FILL=norm(V(.54,.67,.62))
SHADOW_BASIS=T.stack([norm(cross(Y,KEY)),norm(cross(KEY,cross(Y,KEY))),KEY],1)
MAT= tensor([
# gloss, gloss exponent, reflection, fuzz, soft transmission
 [.055,16.,.01,.29,.43], [.08,24.,.01,.22,.41],
 [.10,27.,.018,.04,.57],[.28,59.,.028,.034,.15],
 [.85,96.,.15,.0,.0],[.08,18.,.033,.0,.0],
 [1.3,125.,.74,.0,.0],[1.1,85.,.57,.0,.0],
 [1.3,158.,.22,.0,.0],[.17,28.,.05,.0,.0],
 [.17,39.,.02,.0,.08],[0.,1.,0.,0.,0.],
 [.05,12.,.006,.11,.2]])

def shadow_map(p,f,w):
    dim=min(1728,max(608,w//2))
    basis=SHADOW_BASIS*V(dim/5,dim/5,.1)
    off=V(dim/2,dim/2,.5)-V(-.2,1.27,0)@basis
    z=scan(p@basis+off,f,dim,dim)
    depth=T.div(z,len(f)+1,rounding_mode='floor').float()/1.e8
    return depth,basis,off

def shade(attr,cam,shadow,ao):
    p,n,c,uv,layer=attr.split([3,3,3,2,1],1)
    n=norm(n)
    toeye=norm(cam.eye-p)
    n=T.where((dot(n,toeye)<0)[:,None],-n,n)
    edge=(1-dot(n,toeye)).clamp_min_(0)
    kind=layer[:,0].round().long()
    spec,hard,polish,fluff,transmit=T.index_select(MAT,0,kind).unbind(1)
    depth,basis,off=shadow
    q=(p+.007*n)@basis+off
    dim=depth.shape[0]
    shadowing=0.
    for i,j in ((.75,.19),(-.75,-.19),(-.19,.75),(.19,-.75),(1.4,-1.13),(-1.4,1.13),(-1.13,-1.4),(1.13,1.4)):
        d=depth[(q[:,1]+j).long().clamp_(0,dim-1),(q[:,0]+i).long().clamp_(0,dim-1)]
        shadowing=shadowing+sat((d-q[:,2]-.00032)*1150)
    sun=1-shadowing*.125
    # Fine variations follow the growth lines of the feathers, folds of the
    # gular sac and transverse scales of the toes.
    u,v=uv.unbind(1)
    a=(v-.5).abs()
    barb=(u-.22*a-.045*T.sin(6*u+v))*315
    line=(T.sin(barb)+.48*T.sin(barb*1.57))*(.022+.033*a)
    vein=gauss((v-.49)*68)*(.12-.08*u)-gauss((v-.475)*90)*.08
    feather=(kind==VANE)*((line+vein)*(.86+.14*T.sin(u*18))-.16*ramp(.38,.52,a))
    duvet=(kind==DOWN)*(.013*T.sin(v*374+u*72+T.sin(u*15)*5)+.007*T.sin(v*957+u*178))
    sac=(kind==GOURD)*(.056*T.sin(u*139+T.sin(9*v)*1.7)+.023*T.cos(u*322+v*4.3))*T.sin(v*pi)
    scales=(kind==SCALE)*(.036*T.sin(u*126)+.03*T.cos(v*113+T.sin(u*63)))
    c=c*(1+feather+duvet+sac+scales)[:,None]
    air=sat(.48+.52*n[:,1])
    key=dot(n,KEY)
    bounce=sat(dot(n,FILL)*.70+.30)
    # Warm reflected light along the underside of white plumage
    base=mix(V(.47,.31,.285),V(.49,.62,.75),air)
    base+=bounce[:,None]*V(.335,.315,.264)
    base+=sat(-n[:,1])[:,None]*V(.13,.115,.106)
    lit=sun*sat((key+.1)/1.1)
    lit+=sun*transmit*(.14+.32*edge)
    fabric=((kind==DOWN)|(kind==VANE))[:,None]
    base+=fabric*V(.065,.084,.102)
    ambient=base*(1.-.465*ao[:,None])
    col=c*(ambient+lit[:,None]*V(.74,.525,.24))
    # A curved chrome surface samples the horizon and the long softbox in
    # front of the rider. The same map is present faintly in the enamel.
    reflected=2*dot(n,toeye)[:,None]*n-toeye
    ry=reflected[:,1]
    mirror=mix(V(43,44,59),V(202,141,103),sat(-ry*1.55-.15))
    mirror=mix(mirror,V(247,237,207),ramp(-.04,.12,ry))
    mirror=mix(mirror,V(58,111,154),ramp(.20,.92,ry))
    mirror+=gauss((ry-.55-.16*reflected[:,0])*29)[:,None]*V(182,190,209)
    mirror*=1-.52*ao[:,None]
    mirror*=T.where((kind==BRASS)[:,None],V(1.21,.79,.33),V(1,1,1))
    gloss=polish*(.68+.46*edge**3)
    col=mix(col,mirror,gloss)
    star=sat(dot(reflected,KEY))**(hard*.62)
    silk=sat(dot(reflected,FILL))**(hard*.53)
    col+=(sun*spec*star)[:,None]*V(387,282,135)+(silk*spec)[:,None]*V(173,182,210)
    col+=((edge**3)*(.31+.69*sun)*(.9*fluff+.31*spec))[:,None]*V(168,197,213)
    rim=sun*(edge**2)*sat(key+transmit)*(transmit+fluff+.46)
    col+=rim[:,None]*V(214,134,44)
    return T.where((kind==FLAT)[:,None],c,col)

def model(img,M,cam):
    w,h=cam.w,cam.h
    v,f=M.merge()
    p=cam.project(v[:,:3])
    shadows=shadow_map(v[:,:3],f,w)
    keys=scan(p,f,w,h)
    size=len(f)+1
    inverse=T.div(keys,size,rounding_mode='floor').float()*(1.e-8*h/cam.f)
    z=1/inverse.clamp_min_(.001)
    for start in range(0,h, max(20,225000//w)):
        stop=min(h,start+max(20,225000//w))
        zkey=keys[start:stop]
        y,x=T.where(zkey!=0)
        if not len(y):continue
        k=zkey[y,x].remainder(size)-1
        ids=T.index_select(f,0,k)
        a,b,c=T.index_select(p,0,ids.flatten()).reshape(-1,3,3).unbind(1)
        rx=x+.5-a[:,0];ry=y+start+.5-a[:,1]
        bx=b[:,0]-a[:,0];by=b[:,1]-a[:,1]
        cx=c[:,0]-a[:,0];cy=c[:,1]-a[:,1]
        det=bx*cy-by*cx
        j=sat(((rx*cy-ry*cx)/det).nan_to_num_())
        l=sat(((ry*bx-rx*by)/det).nan_to_num_())
        wa=(1.-j-l).clamp_min_(0.)*a[:,2]; wb=j*b[:,2]; wc=l*c[:,2]
        attrs=(T.index_select(v,0,ids[:,0])*wa[:,None]+T.index_select(v,0,ids[:,1])*wb[:,None]+T.index_select(v,0,ids[:,2])*wc[:,None])/(wa+wb+wc)[:,None]
        y=y+start
        # A short ray fan in the depth buffer grounds overlapping forms.
        zc=z[y,x]; ao=0.
        for m in range(12):
            r=.009+.082*((m%4)/3)**1.45
            a=2.394*m
            dx=round(cos(a)*r*h/cam.span);dy=round(sin(a)*r*h/cam.span)
            dz=zc-z[(y+dy).clamp(0,h-1),(x+dx).clamp(0,w-1)]
            ao=ao+sat((dz/r-.44)*1.1)*sat(1-dz/.29)
        img[y,x]=shade(attrs,cam,shadows,ao/8.7)
    return inverse

# A small French roadster
RED=(245,42,31)
VERM=(238,25,18)
OXB=(116,14,24)
INK=(25,26,35)
STEEL=(164,176,188)
EN=(247,209,142)
GILT=(220,134,41)
SADDLE=(104,40,23)
WHEEL=.412
REAR=-.755
FRONT=.772
BB=-.025
PED=.202
D=BB-REAR
PITCH=.025
for _ in range(9):
    R1,R2=PITCH*34/TAU,PITCH*18/TAU
    ALPHA=math.asin((R1-R2)/D)
    LINE=D*cos(ALPHA)
    PERIM=LINE*2+R1*(pi+2*ALPHA)+R2*(pi-2*ALPHA)
    PITCH=PERIM/84

def movement(t):
    # Slow half a beat as the wind hits, then get his cadence back.
    return TAU*(.891*t+.013*sin(2*TAU*.891*t)-.114*ramp(3.02,4.32,t)+.044*t*t/6)

def pedal(theta,s):
    return V(BB+s*PED*cos(theta),WHEEL-s*PED*sin(theta),s*.227)

def chain_point(s):
    a=s/LINE
    b=(s-LINE)/R1
    c=(s-LINE-R1*(pi+2*ALPHA))/LINE
    d=(s-LINE*2-R1*(pi+2*ALPHA))/R2
    x=REAR-R2*sin(ALPHA)+s*cos(ALPHA)
    y=R2*cos(ALPHA)+s*sin(ALPHA)
    x=T.where(a<1,x,BB+R1*T.sin(b-ALPHA))
    y=T.where(a<1,y,R1*T.cos(b-ALPHA))
    x=T.where(c<0,x,BB-R1*sin(ALPHA)-c*LINE*cos(ALPHA))
    y=T.where(c<0,y,-R1*cos(ALPHA)+c*LINE*sin(ALPHA))
    return xyz(T.where(d<0,x,REAR-R2*T.sin(d+ALPHA)),T.where(d<0,y,-R2*T.cos(d+ALPHA))+WHEEL,.138)

def roadster(m,theta):
    spin=theta*34/18
    for x in [REAR,FRONT]:
        o=V(x,WHEEL,0)
        # Radial tire profile includes a cream pinstripe, a narrow braking
        # surface and a little compression at the contact patch.
        profile=tensor([[.342,-.013],[.351,-.025],[.364,-.032],[.369,-.033],[.379,-.034],[.382,-.034],[.394,-.030],[.407,-.022],[.415,-.011],[.416,0.],[.415,.011],[.407,.022],[.394,.030],[.382,.034],[.379,.034],[.369,.033],[.364,.032],[.351,.025],[.342,.013],[.342,-.013]])
        r,z=profile.unbind(1)
        a=T.linspace(0,TAU,171)[None,:]
        p=xyz(x+r[:,None]*T.cos(a),(WHEEL+r[:,None]*T.sin(a)).clamp_min(.002),z[:,None])
        tc=tensor([INK,(33,31,34),(37,36,39),(216,177,117),(255,229,166),INK,INK,(46,42,43),(32,33,37),(29,29,32)])
        m.put(p,T.cat([tc,tc.flip(0)])[:,None,:],RUBBER)
        m.lathe(o,[(-.016,.356),(-.018,.345),(-.012,.335),(0,.331),(.012,.335),(.018,.345),(.016,.356)],STEEL,METAL,157)
        m.ring([o.tolist()],.335,.004,INK,RUBBER,151,6)
        m.lathe(o,[(-.123,.008),(-.11,.016),(-.069,.016),(-.063,.032),(-.058,.039),(-.053,.039),(-.052,.024),(.052,.024),(.053,.039),(.058,.039),(.063,.032),(.069,.016),(.11,.016),(.123,.008),(.123,0)],STEEL,METAL,27)
        a=T.arange(32)*TAU/32-spin
        b=a+1.1*(T.arange(32)%4<2).float()-.55
        sp=.055*(-1+2*(T.arange(32)%2))
        start=o+xyz(.035*T.cos(b),.035*T.sin(b),sp)
        end=o+xyz(.332*T.cos(a),.332*T.sin(a),0)
        m.tubes(T.stack([start,end],1),.00168,(156,160,174),METAL,5)
        m.tubes(T.stack([start*.056+end*.944,end],1),.0032,STEEL,METAL,6)
        valve=o+V(cos(spin+.27)*.318,-sin(spin+.27)*.318,0)
        m.tubes(T.stack([valve,o+(valve-o)*1.063]),.005,INK,RUBBER,8)
        m.balls(valve,.006,GILT,BRASS,7,9)
        # A small amber reflector clipped across two adjacent spokes gives
        # a visible rotation reference even when the lacing strobes.
        ang=-spin+(.54 if x<0 else 3.25)
        vec=V(cos(ang),sin(ang),0)
        rot=rz(T.eye(3),ang)
        tab=o+.285*vec+.017*Z
        m.balls(tab,(.018,.051,.007),STEEL,METAL,9,15,rot)
        m.balls(tab+.005*Z,(.014,.045,.006),(255,137,14),HORN,9,15,rot)
        markers=T.linspace(-.033,.033,5)[:,None]*rot[1]+tab+.011*Z
        m.balls(markers,(.003,.003,.002),(255,198,47),BRASS,6,7,rot)
        # Painted steel mudguards with a rolled brass edge
        angle=T.linspace(.32 if x<0 else .82,3.14 if x<0 else 2.77,76)[:,None]
        arc=T.linspace(-1.33,1.33,11)[None,:]
        rad=.401+.048*T.cos(arc)
        shell=o+xyz(rad*T.cos(angle),rad*T.sin(angle),.047*T.sin(arc))
        m.put(shell,RED,ENAMEL,closed=False)
        m.tubes(shell[:,[0,-1]].transpose(0,1),.0034,GILT,BRASS,6,Z)
        for s in [-1,1]:
            m.tubes(T.stack([o+Z*s*.081,shell[65,0 if s<0 else -1]]),.0045,STEEL,METAL,7)
    # Lugged frame
    crank=V(BB,WHEEL,0);seat=V(-.291,.957,0)
    lo=V(.583,.739,0);hi=V(.492,1.003,0)
    m.tubes(T.stack([T.stack([crank,lo]),T.stack([crank,seat]),T.stack([seat,hi])]),.028,VERM,ENAMEL,17)
    m.tubes(T.stack([lo,hi]),.043,RED,ENAMEL,19)
    for a,b in [(seat,hi),(crank,seat),(crank,lo),(hi,seat),(lo,crank)]:
        d=norm(b-a)
        m.tubes(T.stack([a,a+.064*d]),.032,RED,ENAMEL,13)
        for u in [.052,.072]:
            m.tubes(T.stack([a+u*d,a+(u+.005)*d]),.033,EN,BRASS,13)
    v=norm(hi-lo)
    m.tubes(T.stack([lo-.035*v,hi+.024*v]),.034,STEEL,METAL,18)
    for y in [0,.028,.241,.274]:
        m.tubes(T.stack([lo+y*v,lo+(y+.009)*v]),.045,GILT,BRASS,18)
    for s in [-1,1]:
        a=V(REAR,WHEEL,.084*s);b=V(FRONT,WHEEL,.084*s)
        m.tubes(T.stack([a,seat+Z*.026*s]),.0147,RED,ENAMEL,11)
        m.tubes(T.stack([a,crank+Z*.054*s]),.018,RED,ENAMEL,11)
        m.pipe(T.stack([b,b+V(-.061,.052,0),V(.641,.595,.063*s),lo+V(.01,-.03,.047*s),lo]),.0186,RED,ENAMEL,n=21)
        m.balls(T.stack([a,b]),(.032,.032,.013),VERM,ENAMEL)
        m.balls(T.stack([a,b])+s*Z*.021,(.018,.018,.015),GILT,BRASS,9,11)
    # Brown leather saddle and nickel springs
    m.tubes(T.stack([seat,seat+V(-.051,.137,0)]),.022,STEEL,METAL)
    m.balls((-.354,1.041,0),(.193,.049,.118),SADDLE,LEATHER,16,25)
    m.balls((-.248,1.046,0),(.173,.032,.065),SADDLE,LEATHER,12,20)
    m.lathe(crank,[(-.16,0),(-.16,.026),(-.094,.026),(-.09,.047),(.09,.047),(.094,.026),(.16,.026),(.16,0)],STEEL,METAL)
    for r,loc,phase,n in [(R1,BB,theta,34),(R2,REAR,spin,18)]:
        o=V(loc,WHEEL,.133)
        m.ring(o,r-.014,.011,STEEL,METAL,87,10)
        a=T.arange(n)*TAU/n-phase
        v=xyz(T.sin(a),-T.cos(a),0)
        m.tubes(T.stack([o+v*(r-.014),o+v*(r+.004)],1),.0056,STEEL,METAL,6,Z)
        a=T.arange(5)*TAU/5-phase
        v=xyz(T.cos(a),T.sin(a),0)
        m.tubes(T.stack([o+v*.019,o+v*(r-.013)],1),r*.085,STEEL,METAL,8,Z)
        m.balls(o+v*(r-.016)+.008*Z,(.006,.006,.006),GILT,BRASS,5,7)
    # Each chain roller travels the true pair of common tangents.
    links=chain_point((T.arange(84)*PITCH+theta*R1)%PERIM)
    ribbon=T.stack([links,links.roll(-1,0)],1)
    m.tubes(ribbon,.0077,INK,RUBBER,7,Z)
    m.tubes(ribbon+.006*Z,.0058,(116,104,85),METAL,6,Z)
    m.balls(links+.011*Z,(.0051,.0051,.0029),GILT,BRASS,5,7)
    for s in [-1,1]:
        p=pedal(theta,s)
        q=crank+Z*.165*s
        m.tubes(T.stack([q,p-.062*s*Z]),.0165,STEEL,METAL,12)
        m.balls(q,(.024,.024,.017),STEEL,METAL,10,13)
        m.tubes(T.stack([p-.072*s*Z,p+.118*s*Z]),.013,INK,RUBBER,10)
        m.balls(p,(.093,.017,.119),INK,RUBBER,10,16)
        m.balls(p+.104*s*Z,(.061,.012,.013),GILT,BRASS,8,11)
    # Sweep of the bars, brake cable, leather grips, bell and lamp
    m.pipe([[.49,1,0],[.453,1.12,0],[.462,1.162,0],[.544,1.19,0],[.627,1.196,0]],.0205,STEEL,METAL)
    m.balls((.627,1.196,0),(.035,.034,.047),GILT,BRASS)
    for s in [-1,1]:
        m.pipe([[.627,1.196,0],[.647,1.195,s*.14],[.65,1.216,s*.225],[.594,1.225,s*.284],[.437,1.21,s*.30]],.0145,STEEL,METAL,axis=Y)
        a=V(.588,1.224,.284*s);b=V(.437,1.21,.30*s)
        m.tubes(T.stack([a,b]),.023,SADDLE,LEATHER,14)
        m.balls(b,(.012,.023,.023),GILT,BRASS,9,12)
        m.balls(a,(.014,.025,.025),GILT,BRASS,9,12)
        m.pipe([[.592,1.209,.28*s],[.587,1.175,.283*s],[.484,1.154,.295*s]],.006,STEEL,METAL,n=9)
        m.pipe([[.589,1.194,.26*s],[.757,1.114,.24*s],[.829,.947,.144*s],[.69,.813,.055*s],[.593,.758,.044*s]],.0042,INK,RUBBER,n=29)
    m.lathe((.619,1.22,.214),[(-.015,.006),(.016,.01),(.018,.035),(.028,.036),(.042,.03),(.052,.015),(.053,0)],GILT,BRASS,23,Y)
    m.tubes([[.57,.854,0],[.674,.91,0]],.012,STEEL,METAL)
    m.lathe((.699,.929,0),[(-.081,0),(-.065,.041),(-.028,.058),(.021,.064),(.023,.055)],RED,ENAMEL,29,X)
    m.ring((.72,.929,0),.061,.006,STEEL,METAL,41,9,X)
    m.balls((.72,.929,0),(.029,.057,.057),(254,227,151),BRASS)


SNOW=(255,250,239)
IVORY=(255,244,217)
CREAM=(255,231,175)
ASH=(185,192,206)
CHAR=(43,47,62)
BLOOD=(97,21,25)
TOE=(254,137,36)

def quills(m,a,b,c,r,front,col=SNOW,tip=None,steps=19,curve=.31,ruff=0.,indices=0.):
    """Cupped vanes out of a central curved rachis. Different tips and nicks
    for every feather. Net tangent and camber change throughout a wingbeat."""
    a,b,c=[tensor(j).reshape(-1,3) for j in (a,b,c)]
    u,v=param(steps,9)
    u=u[None];v=v[None]
    k=T.arange(len(c))[:,None,None]+indices
    split=gauss((u-.735-.164*T.sin(26.9*k))*59)*(v-.5).abs()**4
    u=u-.67*split+.0045*T.sin(u*96+16*k)*v*(1-v)
    w=2*v-1
    front=tensor(front).reshape(-1,3)
    bend=norm(cross(front,c-a))
    r=tensor(r).reshape(-1,1,1)
    width=r*(.27+.73*ramp(.0,.48,u))*(1-.989*ramp(.62+.123*T.sin(k*5.2),1,u)**1.7)**.56
    width=width*(1+.021*T.sin(79*u+k*8.68)+.014*T.sin(32*u+8.2*k))
    axis=norm(cross(c-a,bend))
    p=mix(mix(a[:,None,None],b[:,None,None],u),mix(b[:,None,None],c[:,None,None],u),u)
    bulge=width*(curve*(1.-w*w)-.15*w+.04*gauss(w*15))
    bulge=bulge+u**3*ruff*T.sin(u*7+k*4.6)
    p=p+(w*width)[...,None]*bend[:,None,None]+bulge[...,None]*axis[:,None,None]
    shade=(.91+.102*ramp(.05,.61,u)+.028*T.sin(k*32))*(1-.043*w**2)
    tint=tensor(col)
    if tint.ndim>1:tint=tint[:,None,None,:]
    if tip is not None:tint=mix(tint,tensor(tip),ramp(.41+.06*T.sin(6.1*k),.605+.04*T.sin(3.6*k),u+.04*w))
    m.put(p,tint*shade[...,None],VANE,closed=False)

def feathers(m,side,bob,opening,beat,wind,t):
    s=side
    outward=V(0,0,s)
    lift=beat if s==1 else -beat
    def loc(data):
        return tensor(data)*V(1,1,s)+bob
    # The shoulders always ride with the ribcage. The wrist sweeps out of
    # the folded position. The two wings bank and flex at different times.
    f0=loc([[.079,1.493,.232],[-.211,1.676,.267],[-.488,1.681,.316],[-.761,1.58,.303],[-.948,1.528,.222]])
    f1=loc([[.032,1.285,.227],[-.322,1.122,.303],[-.714,1.139,.324],[-.995,1.221,.265],[-1.241,1.274,.171]])
    if s==1:
        g0=loc([[.079,1.493,.232],[.031,1.751,.54],[-.129,1.992,.914],[-.318,2.041+lift*.62,1.251],[-.525,2.183+lift,1.49]])
        g1=loc([[-.383,1.30,.233],[-.578,1.462,.614],[-.709,1.478,.958],[-.873,1.45+lift*.45,1.341],[-.995,1.521+lift,1.586]])
    else:
        g0=loc([[.079,1.493,.232],[-.182,1.803,.627],[-.362,2.059,.971],[-.347,2.358+lift*.54,1.294],[-.247,2.547+lift,1.48]])
        g1=loc([[-.358,1.30,.233],[-.623,1.552,.602],[-.762,1.75,1.034],[-.855,1.968+lift*.68,1.285],[-.891,2.258+lift,1.516]])
    start=mix(f0,g0,opening)
    end=mix(f1,g1,opening)
    def surface(u,v):
        a=spline(start,u);b=spline(end,u)
        bulge=(.053+.068*(1.-u))*(T.sin(v*pi).clamp_min_(0)**.67)*(.77+.23*T.sin(pi*u))
        return mix(a,b,v)+bulge[...,None]*outward
    # Broad primaries terminating in long fingers
    k=T.linspace(0,1,11)
    a=surface(.55+.22*k,.17+.59*k)
    b=surface(.94-.1*k,.0+.79*k)
    tip=xyz(-1.598+.24*k**2-.05*T.sin(k*4),1.282+.17*(1.-k)**2-.073*T.sin(k*3.2),s*(.115+.051*k))+bob
    if s==1:
        open_tip=xyz(-1.425-.27*T.sin(k*3.22)+.458*k*k,2.651-.921*k+.102*T.sin(k*4.1)+1.17*lift,2.12-.536*k)+bob
    else:
        open_tip=xyz(1.231-1.831*k+.094*T.sin(k*4.8),3.066+.287*T.sin(k*3.122)-.427*k+lift*.77,-2.049+.455*k)+bob
    tip+=V(0,0,.043*s)
    tip=mix(tip,open_tip,opening)
    tip+=xyz(.021*T.sin(k*32+9*t),.014*T.sin(31*k+25*t),s*.012*T.cos(31*k+24*t))*(.4+wind)
    b=mix(b,(a+tip)*.5+Y*.128,opening*.59)
    front=mix(outward,V(.13,-.38,.9),opening)
    quills(m,a,b,tip,.060+.022*opening-.009*k,front,ASH,CHAR,39,ruff=.009*wind)
    # Continuously deforming leading edge, upper and lower skins
    u,v=param(35,17)
    u,v=T.broadcast_tensors(u,v)
    p=surface(.918*u,v*.82)
    m.put(p,tensor(IVORY),DOWN,closed=False)
    m.put(p-((T.sin(v*pi)+.03)*.119)[...,None]*outward,tensor(ASH),DOWN,closed=False)
    # Secondaries and mantle. Stack small vanes in the order in which the
    # rows lap, to preserve the shadows at their rounded ends.
    for level,(n,beg,stop,spread,width) in enumerate([(16,.21,1.04,.31,.076),(15,.09,.846,.339,.087),(15,.024,.632,.261,.086),(14,.004,.46,.24,.08),(13,.0,.291,.177,.068)]):
        j=T.arange(n);k=(j+.4)/n
        halt=(stop+.028*T.sin(16.9*j+level)+.021*T.sin(7.3*k)).clamp_max(1)
        u=(k*.936+.14*level/5).clamp_max(1)
        aa=surface((u-spread*.98).clamp_min(.002),T.full_like(k,beg))
        bb=surface((u-.104).clamp_min(.005),T.full_like(k,.51*(beg+stop)))+outward*(.024+.009*level)
        cc=surface(u,halt)+outward*(.011+.014*level)+Y*.012*T.sin(j*8.7)[:,None]
        cc+=xyz(-.064-.034*j/n-.019*T.sin(k*148),-.017*T.sin(k*7.432),.008*s*T.cos(j*5.9))
        cc+=xyz(-.017,s*.037*T.sin(j*18.42+23*t+1.27*level),.014*s*T.sin(12*j+t*25))*wind
        quills(m,aa,bb,cc,(width+.016*opening)*(.9+.16*T.cos(j*4.91)),front,IVORY if level>1 else SNOW,steps=16,curve=.27,ruff=.006*wind,indices=level*9.)
    # Long coverts follow the wrist and hide the primary roots.
    k=T.linspace(0,1,12)
    a=surface(.458+.126*k,.117+.633*k)
    b=surface(.895-.022*k,.033+.771*k)+outward*.071
    end=surface(.982-.037*k,.079+.798*k)+outward*.067
    reach=spline(tip,k)
    c=mix(end,reach,.264+.112*T.sin(pi*k)+.073*T.sin(k*78.))
    quills(m,a,b,c,.062+.025*opening,front,SNOW,steps=22,curve=.318,ruff=.007*wind)
    # Round the leading edge where it tucks into the shoulder.
    m.balls(loc([[-.114,1.475,.205]]),(.175,.145,.104),SNOW,DOWN,22,26)

def pedal_legs(m,theta,bob):
    for s in [-1,1]:
        q=pedal(theta,s)
        flex=.5+.5*s*sin(theta)
        z=.238*s
        heel=q+V(-.126,.071+.019*flex,0)
        # The two bony links between the tucked knee and the ball of
        # the foot keep a fixed length. Backward hock solution in the
        # bending plane of this side of the bird.
        joint=V(-.226,1.151,.227*s)+bob*V(.72,.68,0)
        direction=heel-joint
        length=T.linalg.vector_norm(direction)
        forward=direction/length
        along=(.496**2-.431**2+length**2)/(2*length)
        back=(.496**2-along**2).clamp_min(0).sqrt()
        knee=joint+forward*along+cross(forward,Z)*back
        hip=V(-.229+.041*s*cos(theta),1.403,z*.66)+bob
        shank=norm(heel-knee); thigh=norm(knee-hip)
        # Orange tarsi and feathered leggings
        u,v=param(22,19)
        path=mix(knee,heel,u)
        r=.032+.015*gauss((u-.024)*9)+.006*gauss((u-.91)*9)
        ring=norm(cross(shank,Z))
        p=path+r[...,None]*(T.cos(TAU*v)[...,None]*Z+T.sin(TAU*v)[...,None]*ring)
        m.put(p,tensor(TOE)*(.983+.025*T.sin(u*107))[...,None],SCALE)
        m.balls(knee,(.057,.056,.051),(241,109,30),SCALE,14,20)
        m.tubes(T.stack([hip,knee]),.039,TOE,SCALE,14)
        path=mix(hip,knee,.783*u)
        ring=norm(cross(thigh,Z))
        r=.044+.128*(1.-u**1.83)
        p=path+r[...,None]*(T.cos(TAU*v)[...,None]*Z+T.sin(TAU*v)[...,None]*ring)
        m.put(p,IVORY,DOWN)
        j=T.linspace(-1,1,8)
        a=mix(hip,knee,.31)+s*Z*.09+(j*.112)[:,None]*ring
        b=mix(hip,knee,.57)+s*Z*.138+(j*.083)[:,None]*ring
        c=mix(hip,knee,.836)+s*Z*.038+(j*.052)[:,None]*ring+Y*(.042*j*j+.017*T.sin(j*28))[:,None]
        quills(m,a,b,c,.039,Z*s,IVORY,steps=14)
        # A skirt of soft feathers over the folded upper leg.
        j=T.linspace(-1,1,13)
        start=hip+xyz(.134*j,.01-.03*j*j,s*.086)
        mid=hip+xyz(.166*j-.039,-.164,s*(.243-.06*j*j))
        end=mix(hip,knee,.448)+xyz(.139*j-.024,.097*j*j+.018*T.sin(j*37),s*(.149-.053*j*j))
        quills(m,start,mid,end,.046,Z*s,SNOW,steps=15,curve=.19)

        # Webbed toes cradle the pedal. The outside fingers flex into a
        # slight curl at the end of the stroke.
        m.balls(heel,(.054,.048,.048),TOE,SCALE,12,19)
        m.balls(q+V(-.03,.048,0),(.094,.038,.087),TOE,SCALE,14,20)
        fingers=[]
        for f in [-1,-.333,.333,1]:
            v=V(.218-.072*f*f,.026+.008*f*f-.019*flex-.086*f*s,.166*f*s)
            ctrl=T.stack([heel,q+V(-.062,.057,.048*s*f),q+V(.043,.055-.029*s*f,.109*s*f),q+v*.847+Y*.018,q+v])
            finger=spline(ctrl,T.linspace(0,1,22))
            fingers.append(finger)
            m.tubes(finger,.021-.012*T.linspace(0,1,22)**2,(252,150,46),SCALE,10,Y)
            m.balls(q+v,(.012,.011,.011),(188,86,29),HORN,7,9)
        u,v=param(20,13)
        for p1,p2 in zip(fingers,fingers[1:]):
            depth=sat(u-.077*u**3*T.sin(v*pi))
            idx=depth*20.99
            i=idx.long()
            f=mix(mix(p1[i],p1[i+1],idx-i),mix(p2[i],p2[i+1],idx-i),v)
            f=f+Y*(.012*T.sin(pi*v))[...,None]+Y*.004
            m.put(f,(252,113,20),GOURD,closed=False)

def plumage(m,bob,wind,t):
    # Seventeen sculpted rib and tail rings
    u,v=param(75,67)
    x,y,h,z=spline([[-1.431,1.376,.002,.002],[-1.367,1.38,.061,.079],[-1.234,1.389,.136,.144],[-1.061,1.414,.198,.196],[-.878,1.42,.249,.259],[-.711,1.406,.292,.307],[-.517,1.4,.338,.344],[-.346,1.403,.354,.358],[-.162,1.409,.358,.341],[.014,1.415,.341,.302],[.148,1.43,.30,.266],[.262,1.443,.225,.231],[.324,1.474,.13,.162],[.349,1.493,.005,.01]],u).unbind(-1)
    p=xyz(x,y+h*T.cos(TAU*v),z*T.sin(TAU*v))+bob
    c=mix(V(197,197,210),tensor(SNOW),ramp(.0,.48,u))
    m.put(p,c,DOWN)
    j=T.linspace(-1,1,11)
    quills(m,xyz(-.86,1.40,j*.17)+bob,xyz(-1.213,1.357+j*.074,j*.187)+bob,
           xyz(-1.579+.113*j*j,1.3+.079*j+.024*T.sin(18*j+21*t)*(.25+wind),j*.123)+bob,
           .058,V(0,.7,.7),(219,218,219),steps=20,ruff=.012*wind)

def head_and_neck(m,bob,wind,t,theta):
    proud=ramp(4.22,5.38,t)
    flinch=ramp(3.017,3.227,t)*(1.-ramp(3.29,3.81,t))
    look=ramp(.44,1.16,t)*(1-ramp(1.64,2.49,t))
    gasp=ramp(3.102,3.341,t)*(1.-ramp(3.467,4.147,t))
    gulp=ramp(.67,.83,t)*(1-ramp(.84,1.116,t))
    stretch=.053*proud-.084*flinch+.017*sin(theta+.18)
    o=V(.263+.072*proud-.115*flinch+.031*sin(theta-.61),2.082+stretch,0)+bob
    pitch=-.148+.035*sin(theta+.34)+.038*look-.063*flinch+.228*proud+.133*gasp
    turn=.095+.14*look+.055*wind+.023*sin(5.37*t)
    def H(p):
        return o+ry(rz(tensor(p),pitch),turn)
    basis=ry(rz(T.eye(3),pitch),turn)
    # Loosely curved, muscular neck
    u,v=param(57,51)
    neck=tensor([[.013,1.212,.184,.178],[.054,1.287,.262,.218],[.099,1.447,.258,.261],[.11,1.568,.24,.245],[.091,1.689,.209,.214],[.071,1.804,.179,.179],[.076,1.896,.178,.178],[.13,1.994,.177,.169],[.185,2.087,.152,.146],[.234,2.21,.061,.098]])
    neck[:,:2]+=(o-bob-V(.263,2.082,0))[:2]*ramp(.21,.86,T.linspace(0,1,len(neck)))[:,None]
    x,y,w,z=spline(neck,u).unbind(-1)
    p=xyz(x+w*T.cos(TAU*v),y,z*T.sin(TAU*v))+bob
    m.put(p,mix(tensor(SNOW),tensor(IVORY),ramp(.5,.98,u)),DOWN)
    for s in [-1,1]:
        j=T.linspace(0,1,16)
        x,y,w,z=spline(neck,.362+.439*j).unbind(-1)
        a=xyz(x-.088,y+.024,s*z*.58)+bob
        b=xyz(x-.87*w,y-.026,s*z*.68)+bob
        c=xyz(x-1.13*w-.058-.054*T.cos(29*j+t*24)*wind,y-.144+.027*T.cos(47*j),s*z*.46)+bob
        quills(m,a,b,c,.045,Z*s,SNOW,steps=15,ruff=.017*wind)
    # Scapular hackles soften the twisting join of breast and neck.
    for s in [-1,1]:
        j=T.linspace(0,1,13)
        aa=xyz(-.021+.193*j,1.664+.042*j,s*(.145-.022*j))+bob
        bb=xyz(.018+.199*j,1.562+.067*j,s*(.296-.066*j))+bob
        cc=xyz(-.083+.273*j,1.434+.053*j+.016*T.sin(69*j),s*(.342-.073*j))+bob
        quills(m,aa,bb,cc,.034,Z*s,IVORY,steps=16,curve=.22)
    # Crown and trailing crest
    m.balls(o,(.291,.252,.224),IVORY,DOWN,37,53,basis)
    j=T.linspace(-1,1,13)
    a=xyz(.035,.186-.08*j*j,.108*j)
    b=xyz(-.17,.297-.085*j*j,.158*j)
    c=xyz(-.413+.063*T.sin(72*j)-.042*wind,.137+.068*T.sin(16*j+1.6)-.1*j*j+(.012+.078*wind)*T.sin(31*j+21*t),.103*j)
    quills(m,H(a),H(b),H(c),.042, V(0,.63,.77),IVORY,steps=21,ruff=.012*wind)
    for s in [-1,1]:
        # Short cheek feathers fan out under the eye
        j=T.linspace(0,1,10)
        aa=H(xyz(.137,.034-.124*j,.166*s))
        bb=H(xyz(-.071,.013-.134*j,(.296-.047*j)*s))
        cc=H(xyz(-.266+.085*j+.022*T.sin(j*27),.083-.221*j,.139*s))
        quills(m,aa,bb,cc,.035,Z*s,IVORY,steps=16)

    # The upper bill has an arched bridge, flat blade, hooked nail and
    # dark cutting edge. A second deforming shell hangs from the lower jaw.
    u,v=param(89,33)
    x,y,d,w=spline([[.048,-.037,.046,.097],[.134,-.008,.067,.158],[.252,-.002,.069,.154],[.338,-.018,.067,.137],[.525,-.036,.053,.111],[.723,-.041,.044,.093],[.898,-.044,.034,.074],[1.107,-.052,.027,.063],[1.238,-.061,.024,.067],[1.317,-.073,.023,.058],[1.354,-.086,.025,.033],[1.377,-.117,.012,.011],[1.371,-.138,.005,.004]],u).unbind(-1)
    bridge=xyz(x,y+d*T.cos(TAU*v),w*T.sin(TAU*v))
    bridge_c=mix(V(251,111,21),V(255,190,56),sat(T.cos(TAU*v)*.87+.28))
    bridge_c=mix(bridge_c,V(228,65,28),ramp(1.217,1.354,x))
    m.put(H(bridge),bridge_c,HORN)
    # Hollow throat with springy, loose skin. A gulp moves from bill tip to neck.
    u,v=param(141,47)
    x,r,deep,w=spline([[.008,-.076,.144,.114],[.116,-.048,.246,.196],[.243,-.058,.319,.204],[.384,-.064,.347,.195],[.531,-.071,.322,.174],[.714,-.074,.256,.138],[.899,-.077,.176,.112],[1.107,-.082,.103,.078],[1.235,-.087,.064,.068],[1.29,-.097,.034,.051],[1.346,-.104,.005,.007]],u).unbind(-1)
    hinge=.112*gasp+.036*gulp
    sag=1+.048*sin(theta-.94)+.09*wind*sin(22*t)+.08*gulp
    base=r-.016-x*hinge
    zz=T.cos(pi*v)*w*(1-.37*T.sin(pi*v))
    yy=base-deep*sag*T.sin(pi*v).clamp_min(0)**1.46
    yy+=.012*T.sin(pi*v)*T.sin(x*14-theta*2.0)+.0018*T.sin(127*x+v*4)*T.sin(pi*v)
    p=xyz(x+.028*T.sin(2*pi*x)*T.sin(pi*v),yy,zz)
    skin=mix(V(243,95,17),V(255,168,37),ramp(.0,.93,T.sin(pi*v)))
    skin=mix(skin,V(254,197,74),ramp(.08,.48,x)*ramp(1.19,.58,x)*.59)
    skin=mix(skin,V(215,58,23),ramp(.19,.009,x))
    m.put(H(p),skin,GOURD,closed=False)
    # Interior and lip
    p=xyz(x,base-.012*T.sin(pi*v),w*T.cos(pi*v))
    m.put(H(p),BLOOD,LEATHER,closed=False)
    for s in [-1,1]:
        upper=xyz(x,r+.002,w*s*.91)[:,0]
        bottom=xyz(x,base,w*s)[:,0]
        m.tubes(H(upper),.009,(108,26,14),LEATHER,9)
        m.tubes(H(bottom),.011,(243,100,33),HORN,9)
        m.tubes(H(bottom+V(0,-.012,0)),.006,(255,182,48),HORN,8)
        m.balls(H([.318,.009,.138*s]),(.037,.008,.005),(115,40,20),LEATHER,10,15,basis)
        m.balls(H([.319,.018,.136*s]),(.036,.004,.005),(255,191,59),HORN,8,13,basis)
    # Expressive eyelids and irises. Both eyes converge on the road ahead.
    blink=max(exp(-((t-t0)/.052)**2) for t0 in (.541,2.293,3.184,4.478,5.622))
    for s in [-1,1]:
        centre=H([.136,.066,.179*s])
        gaze=V(.485+.129*proud-.214*look,-.051+.146*proud-.184*flinch,.92*s)
        gaze=norm(gaze@basis)
        # Soft orbital skin, dark limbal ring, flecked amber iris
        eyeaxis=norm(cross(Y,gaze))*s
        eyey=norm(cross(gaze,eyeaxis))*s
        eye_matrix=T.stack([eyeaxis,eyey,gaze])
        m.balls(centre,(.094,.088,.033),(217,111,53),GOURD,17,23,eye_matrix)
        centre=centre+.017*gaze
        m.balls(centre,(.08,.078,.035),(121,163,164),LEATHER,17,27,eye_matrix)
        radius=.065+.007*gasp
        centre=centre+.014*gaze
        m.balls(centre,radius+.004,(36,26,37),LEATHER,23,31)
        u,v=param(27,66)
        phi=TAU*v
        a=u*1.296
        sphere=xyz(T.sin(a)*T.cos(phi),T.sin(a)*T.sin(phi),T.cos(a))
        body=centre+radius*1.096*(sphere@eye_matrix)
        amber=mix(V(212,100,16),V(255,221,90),wave(phi*53+T.sin(87*phi)+a*2))
        amber=mix(amber,V(255,229,150),ramp(.794,1.113,a))
        amber=mix(amber,V(20,19,28),ramp(.643,.588,a+.082*look+.061*proud))
        m.put(body,amber,EYE)
        # The closing lid rides just outside the cornea.
        for lid in (-1,1):
            u,v=param(11,31)
            lat=lid*((1-blink)*(1.015 if lid==1 else 1.14)+u*(pi*.5-(1-blink)*(1.015 if lid==1 else 1.14)))
            lon=pi*(v-.5)
            hood=xyz(T.cos(lat)*T.sin(lon),T.sin(lat),T.cos(lat)*T.cos(lon))
            hood=centre+(radius+.011)*(hood@eye_matrix)
            m.put(hood,CREAM,DOWN,closed=False)
            m.tubes(hood[0],.0045,CHAR,LEATHER,7,Y)
        if blink<.64:
            for x,y,r0 in [(-.288,.394,.012),(.256,-.221,.005)]:
                sparkle=centre+(radius+.007)*norm(gaze+eyeaxis*x+eyey*y)
                m.balls(sparkle,r0,(285,286,281),FLAT,8,11)
        # Brow arc rises in surprise
        arch=V(0,.012*look+.036*gasp-.009*blink,0)
        brow=H([[-.053,.12,.18*s],[.063,.165,.203*s],[.144,.152,.199*s],[.219,.096,.157*s]])+arch
        m.pipe(brow,.018,IVORY,DOWN,n=16,nv=9)

def pelican(m,t,theta):
    wind=ramp(2.931,3.22,t)*(1-ramp(3.69,4.989,t))
    bob=V(.011*sin(theta-.42),.019*cos(theta*2-.36)+.014*sin(theta)-.022*wind,.022*sin(theta+.62))
    pedal_legs(m,theta,bob)
    plumage(m,bob,wind,t)
    for s in [1,-1]:
        lag=.046 if s>0 else -.012
        opening=ramp(3.064+lag,3.586+lag,t)*(1-ramp(4.049+lag,4.891+lag,t))
        beat=.146*sin((t-3.311)*10.03)+.032*sin(t*16.)
        feathers(m,s,bob,opening,beat,wind,t)
    head_and_neck(m,bob,wind,t,theta)


# Background is evaluated in world space on the moving camera rays.
# The same periodic field is sampled at different footprints for weathered
# limestone, whitecaps and the streaks of cloud.
def sea_field(seed):
    state=T.Generator().manual_seed(seed)
    grid=T.rand((512,512),generator=state)
    field=F.pad(grid[None,None],(0,1,0,1),mode='circular')
    def n(x,y):
        xy=T.stack(T.broadcast_tensors(x,y),-1)
        uv=xy.mul_(1./512)
        uv=uv.sub_(uv.floor()).mul_(2.).sub_(1.)
        return F.grid_sample(field,uv[None],align_corners=True)[0,0]
    return n

def weather(x,y,n):
    return n(x,y)*.56+n(-1.863*y,2.213*x)*.258+n(3.873*x,4.861*y)*.129+n(-8.728*y,9.028*x)*.053

def sky(u,v,n,t):
    r2=(u-.218)**2+(v-.042)**2
    sky=mix(V(255,204,134),V(110,176,203),ramp(-.003,.134,v))
    sky=mix(sky,V(39,112,160),ramp(.074,.242,v))
    sky+=gauss(v*29)[:,:,None]*V(8,14,20)
    sky+=gauss((u-.216)*3.8)[:,:,None]*V(34,18,3)
    # Backlit cloud ribbons stretch along the wind.
    a=u*10.8-.021*t
    b=v*48+1.8*T.sin(4.5*u)
    cloud=weather(a,b+.93*n(a*.67,b*.67),n)
    veils=ramp(.49,.75,cloud)*ramp(.203,.012,v)
    puffs=mix(V(232,158,135),V(255,228,177),ramp(.579,.674,cloud))
    sky=mix(sky,puffs,veils*.724)
    trail=ramp(.604,.797,weather(a*3.31,b*3.86,n))*ramp(.18,.079,v)
    sky=mix(sky,V(252,213,189),trail*.53)
    sky+=T.exp(-r2*34)[...,None]*V(64,34,9)
    sky+=T.exp(-T.sqrt(r2)*24)[...,None]*V(118,105,62)
    sky+=ramp(.000106,.000086,r2)[...,None]*V(194,257,352)
    return sky

def surf(d,cam,t,n,travel):
    # A short frequency spectrum of travelling swells with a clipped
    # crest. Displaced intersection is followed by the wave normal and
    # capillary ripples, reflecting a broken path of sunlight.
    ex,ey,ez=cam.eye
    x,y,z=d.unbind(-1)
    distance=(ey+.48)/(-y).clamp_min(.003)
    a=ex+travel+x*distance
    b=ez+z*distance
    rolling=T.sin(a*1.38+b*2.37-3.17*t)+.43*T.sin(b*4.87-a*.73-4.86*t)
    impact=gauss((t-2.918)*4.6)*gauss((a-13.0)/2.47)
    distance=distance*(1.-(.033*rolling+.257*impact*gauss((b+3.41+5.6*(t-3))*1.11)))
    a=ex+travel+x*distance
    b=ez+z*distance
    rip=n(a*1.77+.41*t,b*4.81-1.47*t)
    choppy=n(a*5.41-.29*t-1.74*rip,b*13.37-t*1.72)
    fine=n(a*14.54+.61*t,b*38.76-1.9*t)
    ripple=(rip-.5)*.51+(choppy-.5)*.34+(fine-.5)*.15
    w1=1.47*a+2.377*b-3.17*t+ripple
    w2=4.87*b-.73*a-4.86*t+rip
    w3=3.78*a+11.07*b+4.03*t+2.57*ripple
    c1,c2,c3=T.cos(w1),T.cos(w2),T.cos(w3)
    nx=.078*c1-.033*c2+.028*c3+.227*ripple
    nz=.135*c1+.112*c2+.094*c3+.278*(choppy-.5)+.146*(fine-.5)
    slope=.51+nz*.92+.097*T.sin(w2)+ripple*.29
    surf=mix(V(12,78,115),V(18,147,163),sat(.4+.51*T.sin(w1)+.28*T.sin(w2)))
    surf=mix(surf,V(109,191,200),ramp(.312,.849,slope))
    surf=mix(surf,V(28,92,130),ramp(11,41,distance)*.64)
    foam=(.45*choppy+.21*rip+.19*fine+.15*T.sin(w1))
    cap=ramp(.707,.819,foam)*(.72+.26*T.cos(w2))
    cap+=ramp(.738,.89,.44*T.sin(w1)+.23*T.sin(w2)+.29*rip+.16*ripple)
    surf=mix(surf,V(210,237,224),sat(cap)*ramp(38,8,distance))
    # Two lobes. One broad bounce, one narrow sun path.
    bearing=x/(-z)
    side=bearing-.218
    f=gauss(side*3.68)
    main=gauss((side+.14*nx+.027*ripple)*10.71)
    glitter=gauss((nz+.34*nx-.48*y-.019)*19.41)*gauss((side+.38*nx)*16.1)
    surf+=f[...,None]*V(42,19,1)
    surf+=main[...,None]*sat(.49+.95*nz+.51*ripple)[...,None]*V(131,71,22)
    surf+=glitter[...,None]*V(436,313,129)
    surf+=ramp(.79,.94,choppy*.53+fine*.51)[...,None]*V(113,97,68)
    haze=ramp(13,159,distance)**.54
    surf=mix(surf,mix(V(139,170,182),V(250,198,135),f),haze*.829)
    return surf

def distant(img,d,cam,t,n,travel):
    # Receding coastal headlands. The light is on a small rocky islet
    # 57 m offshore. All profiles stay planted as the camera moves.
    x,y,z=d.unbind(-1)
    u=x/-z
    v=y/-z
    ex,ey,ez=cam.eye
    for i,(depth,offset,length,rise,c) in enumerate(((750,-211,286,58,(154,145,159)),(325,-136,123,25,(127,119,138)),(172,-94,70,12,(97,100,123)))):
        q=(ex+travel+u*(ez+depth)-offset)/length
        h=rise*sat(1.-q*q)**.79*(.862+.126*T.sin(q*8.1+3*i)+.071*T.cos(q*14+3*i)+.043*T.cos(q*39-4*i)+.034*T.sin(q*87.3)+.013*T.cos(q*305))
        yy=(ey+.48)+v*(ez+depth)
        haze=ramp(0,.8,yy/rise)
        tone=mix(V(218,166,137),tensor(c),.48+.47*haze)
        tone+=T.sin(q*16.52+yy*.28)[...,None]*V(6,4,2)
        img=T.where(((yy>=.04)&(yy<h))[...,None],tone,img)
    # Layered rocks, foamy seam, lantern balcony and red roof
    px=ex+travel+u*(ez+57.)-10.53
    py=ey+v*(ez+57.)+.48
    q=px-.26
    coast=1.18*sat(1-(px/4.06)**2)+.174*T.cos(px*1.71)+.088*T.sin(px*4.23)+.119*T.sin(px*7.17)+.061*T.cos(px*15.1)+.036*T.sin(px*34.7)
    rock=mix(V(73,80,99),V(155,116,91),wave(px*10.41+T.sin(px*7.2+py*3))*ramp(-5,2,px))
    rock=mix(rock,V(250,186,121),ramp(.18,.0,coast-py)*.38)
    mask=(py>.0)&(py<coast)&(px.abs()<4.06)
    img=T.where(mask[...,None],rock,img)
    # Low lighthouse, painted every other course.
    taper=.528-.048*py
    side=q/taper.clamp_min(.212)
    tower=mix(V(161,161,161),V(255,227,179),ramp(-.76,.85,side))
    tower=mix(tower,tower*V(.805,.34,.285),((py>2.08)&(py<2.77)).float())
    m=(q.abs()<taper)&(py>1.076)&(py<3.81)
    img=T.where(m[...,None],tower,img)
    dark=((q.abs()<.493)&(py>3.737)&(py<3.891))|((q.abs()<.271)&(py>3.883)&(py<4.353))|((q.abs()<.087)&(py>1.21)&(py<1.65))|((q.abs()<.058)&(py>3.07)&(py<3.33))
    img=T.where(dark[...,None],V(59,62,74),img)
    glow=(q.abs()<.175)&(py>4.)&(py<4.304)
    roof=(q.abs()<.432-(py-4.332)*1.29)&(py>4.332)
    img=T.where(glow[...,None],V(255,219,129),img)
    img=T.where(roof[...,None],V(159,64,41),img)
    img=mix(img,V(237,225,199),ramp(.122,.0,(py-.054*T.cos(4.1*px+t)).abs())*ramp(5.,3.3,px.abs())*.84)
    # Distant gulls turn and beat their wings in the onshore breeze.
    for j,(bx,by,bz,r) in enumerate(((-20,6.2,44,.95),(-32,8.3,59,.64),(-27,8.1,55,.74),(-4.2,6.3,53,.63),(20,9.,74,.83),(18.,10.4,78,.73))):
        wing=(ex+travel+u*(ez+bz)-bx-t*(1.16+.13*j))/r
        hh=(ey+v*(ez+bz)-by-.49*sin(1.41*t+3.76*j))/r
        a=wing.abs()
        path=.184*wing+.117*T.sin(3.27*a)+a*.34*sin(6.87*t+2.8*j)
        mask=(a<1.)&((hh-path).abs()<.056-.032*a)
        img=T.where(mask[...,None],V(94,77,83),img)
    return img

def limestone(d,cam,t,travel,n):
    ex,ey,ez=cam.eye
    x,y,z=d.unbind(-1)
    scale=-ey/y
    a=ex+travel+scale*x
    b=ez+scale*z
    wet=n(a*1.55,b*1.56)
    tooth=n(a*17,b*17)
    sand=n(a*119,b*121)
    mottled=.66*tooth+.34*sand
    row=T.floor((b+.047)/.417)
    seam=((b+.047).remainder(.417)-.2085).abs()
    joint=((a+row*.347).remainder(.834)-.417).abs()
    grit=.012*(tooth-.5)+.009*(sand-.5)
    distance=T.minimum(.2085-seam,.417-joint)+grit
    variation=wave(row*547+T.floor((a+row*.347)/.834)*37.9)
    color=mix(V(154,100,76),V(248,206,146),wet*.34+variation*.17+mottled*.49)
    color+=((sand-.5)*.61+tooth-.5)[...,None]*V(28,29,29)
    color=mix(color,V(95,57,47),ramp(.008,.0005,distance)*.71)
    color+=gauss((distance-.011)*172)[...,None]*V(12,12,13)
    color*=mix(V(.63,.66,.72),V(1,1,1),ramp(-1.53,-1.2,b))
    spill=gauss((x/(-z)-.212)*5.81)*ramp(.36,.72,wet*.46+tooth*.24+sand*.3)
    color+=spill[...,None]*V(147,93,35)
    # Tire contact shadow on the flagstones
    for x0 in [REAR,FRONT]:
        shadow=gauss((a-travel-x0)/.14)*gauss(b/.033)
        shadow+=.343*gauss((a-travel-x0)/.245)*gauss(b/.119)
        color*=1.-sat(shadow)[...,None]*V(.87,.88,.81)
        # Long, soft sun shadows. Back-project each paving sample onto
        # the plane of the wheel and its rotating spokes.
        source_y=.265*b
        source_x=a-travel-x0+.56*b
        rad=T.sqrt((source_y-WHEEL)**2+source_x**2)
        stripe=ramp(.071,.019,(rad-.374).abs())
        angle=T.atan2(source_y-WHEEL,source_x)+travel/WHEEL+.791*34/18
        spokes=gauss(T.sin(16*angle)*2.13)*ramp(.421,.316,rad)
        penumbra=(stripe+.214*spokes)*ramp(-.05,.076,b)*ramp(1.95,.39,b)
        color*=1.-sat(penumbra)[...,None]*V(.55,.47,.34)
    # Trace a low sea wall with rounded worn joints.
    front=(ez+1.496)/-z
    wall_x=ex+travel+front*x
    wall_y=ey+front*y
    top=(.327-ey)/y
    slab_x=ex+travel+top*x
    slab_z=ez+top*z
    iftop=(slab_z> -1.917)&(slab_z< -1.496)
    exists=((wall_y>=0)&(wall_y<.327))|iftop
    aa=T.where(iftop,slab_x,wall_x)
    bb=T.where(iftop,-slab_z-1.496+.327,wall_y)
    c=n(aa*4.741,bb*6.37)
    grain=n(aa*73.2,bb*78.66)
    veins=n(aa*25.15,bb*33.1)
    joint=((aa+.117).remainder(.884)-.442).abs()
    mortar=.442-joint+.012*(veins-.5)+.011*(grain-.5)
    cap=V(244,194,132)+(c*.34+veins*.44+grain*.22-.5)[...,None]*V(89,84,71)
    frontcolor=mix(V(84,72,77),V(150,116,86),.64*c+.21*veins+.15*grain)
    frontcolor*=mix(V(.49,.5,.57),V(1,1,1),ramp(-.016,.104,bb))
    frontcolor*=1-gauss((bb-.245)*157)[...,None]*.36
    wall=T.where(iftop[...,None],cap,frontcolor)
    wall+=gauss((bb-.329)*73)[...,None]*V(68,56,34)
    wall+=gauss((bb-.733)*86)[...,None]*V(62,64,37)
    wall+=gauss((bb-.262)*121)[...,None]*V(35,26,17)
    wall=mix(wall,V(65,49,47),ramp(.014,.002,mortar)*.66)
    wall+=(veins+grain-1.)[...,None]*V(25,27,31)
    wall+=gauss((mortar-.017)*185)[...,None]*V(24,19,15)
    if 2.887<t<5.1:
        # Runoff on the face of the stones underneath the spray.
        contact=gauss((aa-13.61)*.395)
        runoff=(t-2.934-.049*(aa-13.48).abs()).clamp_min(0.)
        wet_amount=ramp(0,.15,runoff)*contact
        wall*=1.-wet_amount[...,None]*V(.22,.195,.175)
        lace=gauss((bb-.346+.157*runoff+.117*c)*17.)
        lace+=ramp(.358,.615,bb)*ramp(.731,.492,bb)*.52
        wall=mix(wall,V(255,239,220),wet_amount*ramp(.94,.43,runoff)*lace*(.43+.57*grain))
    road=T.where(exists[...,None],wall,color)
    # Horizontal shutter travel of the paving in the tracking shot.
    width=2*max(1,round(cam.h*.0037))+1
    road=F.avg_pool2d(road.permute(2,0,1)[None],kernel_size=(1,width),stride=1,padding=(0,width//2),count_include_pad=False)[0].permute(1,2,0)
    return road,(y<0)&(exists|(b>=-1.496))

def landscape(cam,t,n,travel):
    w,h=cam.w,cam.h
    result=T.empty(h,w,3)
    i=T.arange(w)[None,:]+.5
    stride=min(h//6,max(16,176000//w))
    for start in range(0,h,stride):
        stop=min(start+stride,h)
        j=T.arange(start,stop)[:,None]+.5
        d=cam.ray(i,j)
        x,y,z=d.unbind(-1)
        if start<h*.46:
            img=sky(x/-z,y/-z,n,t)
        if stop>h*.401 and start<h*.837:
            sea=surf(d,cam,t,n,travel)
            if start>=h*.46:img=sea
            else:img=T.where((y<0)[...,None],sea,img)
        if start<h*.548:
            img=distant(img,d,cam,t,n,travel)
        if stop>h*.654:
            wall,mask=limestone(d,cam,t,travel,n)
            if start>=h*.837:img=wall
            else:img=T.where(mask[...,None],wall,img)
        result[start:stop]=img
    return result


# Surf striking the coping. Neighboring parcel groups share launch position
# and momentum, keeping the water coherent on the way up. The smallest
# droplets escape the sheet as their trajectories fan out.
def spray(seed):
    g=T.Generator().manual_seed(seed)
    def rnd(a,b):
        return T.rand((a,b),generator=g)
    p=rnd(4100,8)
    q=rnd(len(p)*39,10)
    a,b,c,d,e,f,h,k=p.repeat_interleave(39,0).unbind(1)
    x=4.98*(a-.51)
    curl=.55+.45*T.sin(x*3.65+T.sin(x*7.58))
    born=2.847+.072*x.abs()+.149*b**2+.049*T.sin(x*4.24)+b*.094+.058*(c-.5)+.034*(q[:,0]-.5)
    center=gauss((x+.07)*.48)
    impulse=(.35+.65*center)*(.77+.27*curl)*(.9+.11*T.sin(x*10.87))
    x0=13.47+x+.076*(q[:,1]-.5)
    y0=.146+.126*c
    z0=-1.947-.31*d+.047*q[:,2]
    vx=.671*x+.46+.632*(e-.5)+.77*T.sin(x*11.38)
    vy=(3.34+3.87*f+.73*(.67-b))*impulse
    vz=.41+1.31*(h-.23)
    loose=q[:,3]**4
    vx=vx+(.37+loose*4.31)*(q[:,4]-.5)
    vy=vy+(.61+loose*3.16)*(q[:,5]-.5)
    vz=vz+(.46+loose*1.56)*(q[:,6]-.5)
    return T.stack((born,x0,y0,z0,vx,vy,vz,loose,q[:,7],q[:,8],q[:,9]),1)

def rescale(x,h,w):
    if x.ndim==3:
        return F.interpolate(x.permute(2,0,1)[None],size=(h,w),mode='bilinear',align_corners=False)[0].permute(1,2,0)
    return F.interpolate(x[None,None],size=(h,w),mode='bilinear',align_corners=False)[0,0]

def soften(x,r):
    if r<1:return x
    k=2*r+1
    if x.ndim==3:
        y=x.permute(2,0,1)[None]
    else:y=x[None,None]
    y=F.avg_pool2d(y,(1,k),stride=1,padding=(0,r),count_include_pad=False)
    y=F.avg_pool2d(y,(k,1),stride=1,padding=(r,0),count_include_pad=False)
    if x.ndim==3:return y[0].permute(1,2,0)
    return y[0,0]

def spraymap(x,y,w,h,val):
    grid=T.zeros(h*w)
    i=x.long();j=y.long()
    u=x-i;v=y-j
    for r,s,a in [(0,0,(1-u)*(1-v)),(1,0,u*(1-v)),(0,1,(1-u)*v),(1,1,u*v)]:
        grid.scatter_add_(0,((j+s).clamp(0,h-1)*w+(i+r).clamp(0,w-1)),a*val)
    return grid.reshape(h,w)

def splash(img,cam,t,travel,particles):
    if not 2.78<t<4.88:return
    born,x0,y0,z0,vx,vy,vz,loose,gain,radius,ice=particles.unbind(1)
    dt=t-born
    height=y0+dt*(vy-4.905*dt)
    z=z0+dt*vz
    a=(dt>0)&(height>.282)&(z>-3.23)
    if not a.any():return
    pos=xyz(x0+dt*(vx-dt*1.22)-travel,height,z)
    q=cam.project(pos)
    a&=(q[:,0]>0)&(q[:,0]<cam.w)&(q[:,1]>0)&(q[:,1]<cam.h)
    if not a.any():return
    h=min(cam.h,922)
    w=round(h*cam.w/cam.h)
    x=q[a,0]*(w/cam.w)-.5;y=q[a,1]*(h/cam.h)-.5
    density=ramp(.276,.39,height[a])*(1.-ramp(1.062,1.54,dt[a]))
    val=density*(.5+gain[a])*(h/610)**2
    field=spraymap(x,y,w,h,val*(1.-loose[a]*.75))
    mist=soften(soften(field,round(.013*h)),round(.009*h))
    body=soften(soften(field,max(1,round(.0041*h))),max(1,round(.0024*h)))
    salt=soften(field,1)
    opacity=1.-T.exp(-(.534*mist+.923*body+.572*salt))
    # Bright shoulders of the jets and colder, thicker centres
    contour=(body.roll(2,0)-body.roll(-2,0))*.67+(body.roll(2,1)-body.roll(-2,1))*.4
    froth=mix(V(49,151,176),V(253,244,223),sat(.417+contour*.48+.39*sat(salt*.87)+.13*sat(mist)))
    froth+=gauss((body-.25)*2.14)[...,None]*V(18,11,6)
    froth+=ramp(.0,.7,field)[...,None]*V(19,22,18)
    # Limited tiles avoid large copies of the 4K plate on the splash pass.
    opacity=rescale(opacity,cam.h,cam.w)
    froth=rescale(froth,cam.h,cam.w)
    img.lerp_(froth,opacity[...,None])
    del froth,opacity
    # Fine drops and lens highlights on a parabolic path. The screen
    # footprints include some shutter length at high vertical speed.
    a&=(radius>.661)&(loose>.121)
    pt=q[a]
    if not len(pt):return
    dr=pt[:,2]*cam.h*(.002+.008*ice[a]**4)+.39
    slope=(vy[a]-9.81*dt[a])*.0032*cam.h*pt[:,2]
    intensity=(.26+.74*gain[a])*ramp(.291,.46,height[a])
    dx0=T.ceil(dr).long()
    dy0=T.ceil(dr+slope.abs()*.53).long()
    rows,yd=spans(2*dy0+1)
    ids,xd=spans(2*dx0[rows]+1)
    key=rows[ids]
    ix=(pt[key,0].long()+xd-dx0[key]).clamp(0,cam.w-1)
    iy=(pt[key,1].long()+yd[ids]-dy0[key]).clamp(0,cam.h-1)
    u=(ix+.5-pt[key,0])/dr[key]
    v=(iy+.5-pt[key,1])/(dr[key]+slope[key].abs()*.51)
    sq=u*u+v*v
    gain=sat(1.-sq)*intensity[key]
    color=img[iy,ix]
    bright=mix(V(237,249,246),V(348,301,195),gauss((u-.17)*2.11)*gauss((v+.43)*3.16))
    # Resolve overlapping highlights with the most opaque sample.
    owner=T.zeros(cam.h*cam.w,dtype=T.long)
    size=len(gain)+1
    pix=iy*cam.w+ix
    owner.scatter_reduce_(0,pix,(gain*1000).long()*size+T.arange(len(gain)),reduce='amax')
    keep=(owner[pix].remainder(size)==T.arange(len(gain)))
    img[iy[keep],ix[keep]]=mix(color[keep],bright[keep],gain[keep])

def breaker(img,cam,t,travel,n):
    if t<2.78 or t>4.24:return
    # The thick lamella under the spray is attached to the back edge of
    # the coping. Thin stretched branches transmit light through the foam.
    w,h=cam.w,cam.h
    ex,ey,ez=cam.eye
    rows=int(h*.817)
    d=cam.ray(T.arange(w)[None,:]+.5,T.arange(rows)[:,None]+.5)
    x,y,z=d.unbind(-1)
    dist=(ez+1.911)/-z
    x=ex+x*dist+travel-13.43
    y=ey+y*dist-.321
    age=t-2.868
    a=(x-.41*age+1.19*age**2)/(1+.737*age)
    dt=(age-.057*a.abs()-.033*T.sin(4.24*a)).clamp_min(0)
    j=n(a*4.15,y*1.9-3.11*dt)
    k=n((a+j*.178)*13.34,(y-4.623*dt)*4.68)
    granules=n(a*36.19+y*1.19,(y-3.63*dt)*18.95)
    body=.56+.44*T.sin(a*3.65+T.sin(a*7.58))
    vx=(.28+.72*gauss(a*.52))*(.71+.28*body)*(.89+.098*T.sin(a*10.87))
    height=dt*(5.83*vx-4.905*dt)
    thick=height-y+(.38*j+.218*k+.065*granules-.307)*ramp(.01,.16,dt)
    near_edge=gauss((thick-.072)*5.82)
    surface=V(51,147,165)+(j*.48+k*.37+granules*.15)[...,None]*V(55,54,50)
    foam=ramp(.39,.673,.43*k+.22*granules+.297*near_edge+.14*j)
    surface=mix(surface,V(255,240,219),foam)
    opacity=ramp(-.047,.164,thick)*ramp(0,.047,y)*ramp(2.46,1.93,a.abs())*.91*ramp(4.19,3.65,t)
    img[:rows].lerp_(surface,opacity[...,None])

def finish(img):
    # Halation from the wide sky and bright flecks, followed by a mild
    # shoulder on the whites and subpixel smoothing of fast edges.
    h,w,_=img.shape
    small=img[::4,::4]
    bloom=(small-196).clamp_min_(0)
    bloom=soften(soften(bloom,max(1,h//173)),max(1,h//273))
    halo=rescale(bloom,h,w)
    out=T.empty((h,w,3),dtype=T.uint8)
    x=T.linspace(-1,1,w)[None]
    y=T.linspace(-1,1,h)[:,None]
    for i in range(0,h,118):
        stop=min(h,i+118)
        sa=max(i-1,0)
        sb=min(stop+1,h)
        part=img[i:stop]
        soft=soften(img[sa:sb],1)[i-sa:stop-sa]
        v=(x*x+.721*y[i:stop]**2)**1.58
        tone=part*.706+soft*.294
        tone+=halo[i:stop]*V(.215,.161,.138)
        tone=(tone-92)*V(1.036,1.037,1.042)+V(94,93,94)
        tone*=1-v[...,None]*V(.054,.061,.052)
        excess=(tone-219.).clamp_min_(0)
        tone=tone-excess+excess/(1.+excess/46.)
        out[i:stop]=tone.round_().clamp_(0,255).byte()
    return out

def build(w,h,final):
    field=sea_field(145)
    particles=spray(5913)
    def draw(t):
        phase=movement(t)
        theta=phase+.791
        cam=Camera(w,h,t)
        travel=phase*34/18*WHEEL
        # Landscape is outside the focal plane. Its angular footprint is
        # intentionally coarser than the sharp native subject and spray.
        bg=Camera(min(w,1488),min(h,837),t)
        img=landscape(bg,t,field,travel)
        breaker(img,bg,t,travel,field)
        img=soften(img,1)
        if w!=bg.w:img=rescale(img,h,w).contiguous()
        splash(img,cam,t,travel,particles)
        m=Mesh()
        roadster(m,theta)
        pelican(m,t,theta)
        model(img,m,cam)
        return finish(img)
    return draw
