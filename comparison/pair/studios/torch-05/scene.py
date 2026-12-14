"""The Rose Court. Everything, from the tesserae to the dancer, drawn here."""
import torch as T
import torch.nn.functional as F
from math import pi, sin, cos, exp, sqrt, atan2
from functools import lru_cache
import random

tau = 2*pi
D = 6.05
HC = 1.19
def vec(*xyz): return T.tensor(xyz,dtype=T.float32)
def xyz(x,y,z):
    a=next(i for i in (x,y,z) if T.is_tensor(i))
    return T.stack(T.broadcast_tensors(*[i if T.is_tensor(i) else a.new_tensor(i) for i in (x,y,z)]),-1)
def dot(a,b): return (a*b).sum(-1)
def unit(v): return v/T.linalg.vector_norm(v,dim=-1,keepdim=True).clamp_min(1e-9)
def cross(a,b): return T.linalg.cross(a,b)
def clamp(x): return x.clamp(0,1) if T.is_tensor(x) else max(0.,min(1.,x))
def ramp(a,b,x):
    u=clamp((x-a)/(b-a))
    return u*u*(3-2*u)
def gauss(x): return T.exp(-x.square()) if T.is_tensor(x) else exp(-x*x)
def blend(a,b,f): return a+(b-a)*f
def mix(a,b,f): return blend(a,b,f[...,None] if T.is_tensor(f) else f)
def mul(a,f): return a*(f[...,None] if T.is_tensor(f) else f)
def rot(yaw=0.,pitch=0.,roll=0.):
    c,s=cos(yaw),sin(yaw)
    a,b=cos(pitch),sin(pitch)
    u,v=cos(roll),sin(roll)
    return T.tensor([[c*u+s*b*v,-c*v+s*b*u,s*a],[a*v,a*u,-b],[-s*u+c*b*v,s*v+c*b*u,c*a]]).T
def rows(n): return T.linspace(0,1,n)[:,None]
def ring(n): return T.linspace(0,tau,n+1)[None,:]
def spline(keys,n):
    """Interpolating cardinal spline along the given vector-valued knots."""
    x=T.stack(keys) if T.is_tensor(keys[0]) else T.tensor(keys,dtype=T.float32)
    u=T.linspace(0,len(x)-1,n)
    i=u.long().clamp_max(len(x)-2)
    s=(u-i).unsqueeze(1)
    a,b,c,d=x[(i-1).clamp_min(0)],x[i],x[i+1],x[(i+2).clamp_max(len(x)-1)]
    return b+.5*s*(c-a+s*(2*a-5*b+4*c-d+s*(3*(b-c)+d-a)))

# Linear reflectances, with independently weighted specular and fuzz lobes
skin=vec(.525,.212,.123)
rouge=vec(.37,.055,.032)
scarlet=vec(.405,.005,.008)
garnet=vec(.21,.0018,.006)
silk=vec(.56,.008,.018)
bronze=vec(.32,.118,.018)
gold=vec(.96,.51,.097)
hair=vec(.012,.005,.007)
coal=vec(.005,.002,.003)
Z=vec(0,0,1); Y=vec(0,1,0); X=vec(1,0,0)
SATIN=(.040,.092,40.)
FLESH=(.037,.025,22.)
METAL=(.88,.10,64.)
GEM=(.38,.04,85.)
LOCKS=(.044,.02,64.)
DARK=(.012,0.,32.)

@lru_cache(maxsize=192)
def panels(m,n):
    a=(T.arange(m-1)[:,None]*n+T.arange(n-1)[None,:]).reshape(-1,1)
    return (a+T.tensor([0,1,n,1,n+1,n])).view(-1,3)
def derivative(v,dim,loop=False):
    w=v.transpose(0,dim)
    d=w[2:]-w[:-2]
    left=w[1]-w[-2] if loop else w[1]-w[0]
    right=left if loop else w[-1]-w[-2]
    return T.cat([left[None],d,right[None]],0).transpose(0,dim)
class Loom:
    def __init__(self,fine):
        self.fine=fine
        self.pieces=[];self.panels=[];self.count=0;self.shoulders=[]
    def surface(self,p,c,mat=SATIN,loop=False,normals=None):
        m,n=p.shape[:2]
        normals=unit(cross(derivative(p,1,loop),derivative(p,0))) if normals is None else normals
        self.pieces.append(T.cat([p,normals,c.expand_as(p),vec(*mat).expand_as(p)],-1).view(-1,12))
        self.panels.append(panels(m,n)+self.count)
        self.count+=m*n
    def tube(self,path,r,c,mat=SATIN,k=10,side=Z,ratio=1.):
        v=unit(derivative(path,0))
        a=unit(cross(v,side.expand_as(v)))
        b=unit(cross(a,v))
        q=ring(k)[...,None]
        radial=a[:,None,:]*q.sin()+ratio*b[:,None,:]*q.cos()
        p=path[:,None,:]+(r.reshape(-1,1,1) if T.is_tensor(r) else r)*radial
        self.surface(p,c,mat,True)
        return p
    def egg(self,o,r,c,mat=SATIN,M=None,k=18,m=12):
        a=ring(k);b=(rows(m)-.5)*(pi-.005)
        p=xyz(a.sin()*b.cos(),b.sin(),a.cos()*b.cos())*vec(*r)
        self.surface(o+(p if M is None else p@M),c,mat,True)
    def finish(self):
        pieces=T.cat(self.pieces)
        if self.shoulders:
            dermis=(pieces[:,9]==FLESH[0]).nonzero().view(-1)
            for anchor,axis,centre,M in self.shoulders:
                # A smooth union of chest and deltoid normal fields removes the
                # light discontinuity where the articulated surfaces intersect.
                delta=pieces[dermis,:3]-anchor
                radius=T.linalg.vector_norm(delta,dim=-1)
                mask=radius<.114
                ids=dermis[mask]
                q=pieces[ids,:3]
                rel=(q-centre)@M.T
                rel=rel/vec(.194,.094,.089)
                bod=(T.linalg.vector_norm(rel,dim=-1)-1.)*.087
                chest=unit(rel*vec(.48,.96,1.))@M
                w=q-anchor
                perp=w-mul(axis,(w@axis).clamp_min(.0))
                sleeve=T.linalg.vector_norm(perp,dim=-1)-.054
                norm=unit(mix(chest,unit(perp),ramp(.052,-.052,sleeve-bod)))
                n=pieces[ids,3:6]
                n=T.where((dot(n,norm)<0)[:,None],-n,n)
                pieces[ids,3:6]=unit(mix(n,norm,ramp(.114,.045,radius[mask])))
        return pieces,T.cat(self.panels)

# Rasterize screen-local triangle buckets. Resolve closest triangle first, then
# compute colour once at each covered sample, independent of overdraw.
@lru_cache(maxsize=36)
def raster_grid(lw,lh):
    x=T.arange(1<<lw); y=T.arange(1<<lh)
    return x.repeat(len(y))[None],y.repeat_interleave(len(x))[None]
def raster(p,tri,w,h,colour=None):
    if colour is None:
        z=T.full((h*w,),100.)
    else:
        # Pack positive float depth and face ID. Shared edges and ties then have
        # a deterministic owner, including under multi-threaded scatter.
        win=T.full((h*w,),0x7fffffffffffffff,dtype=T.long)
    v=p[:,:2]
    a,b,c=v[tri].unbind(1)
    lo=T.minimum(T.minimum(a,b),c).ceil().long().clamp_min_(0)
    hi=T.maximum(T.maximum(a,b),c).floor().long()
    hi[:,0].clamp_max_(w-1);hi[:,1].clamp_max_(h-1)
    dim=(hi-lo+1)
    vi=((dim[:,0]>0)&(dim[:,1]>0)).nonzero().view(-1)
    typ=(dim[vi].float().log2().ceil().long()*T.tensor([1,16])).sum(1)
    codes,order=typ.sort()
    live=vi[order]
    ids,cnt=codes.unique_consecutive(return_counts=True)
    vtx=p[tri]
    e=vtx[:,1]-vtx[:,0];f=vtx[:,2]-vtx[:,0]
    den=e[:,0]*f[:,1]-e[:,1]*f[:,0]
    base=0
    for code,count in zip(ids.tolist(),cnt.tolist()):
        lx=code%16;ly=code//16
        dx,dy=raster_grid(lx,ly)
        step=max(1,300000>>(lx+ly))
        for sl in range(base,base+count,step):
            ix=live[sl:min(base+count,sl+step)]
            u=lo[ix,:1]+dx;v=lo[ix,1:]+dy
            x=u-vtx[ix,0,0:1];y=v-vtx[ix,0,1:2]
            d=den[ix,None]
            b=(x*f[ix,1:2]-y*f[ix,:1])/d
            c=(y*e[ix,:1]-x*e[ix,1:2])/d
            ok=(b>=-1e-5)&(c>=-1e-5)&(b+c<=1.00001)&(u<w)&(v<h)
            row,col=ok.nonzero(as_tuple=True)
            it=ix[row]
            k=u[row,col]+w*v[row,col]
            zz=vtx[it,0,2]+b[row,col]*e[it,2]+c[row,col]*f[it,2]
            if colour is None:
                z.scatter_reduce_(0,k,zz,'amin')
            else:
                win.scatter_reduce_(0,k,(zz.contiguous().view(T.int32).long()<<24)|it,'amin')
        base+=count
    if colour is None: return z.view(h,w)
    col=T.zeros((h*w,4))
    win.bitwise_and_(0xffffff)
    k=(win<len(tri)).nonzero().view(-1)
    for idx in k.split(240000):
        it=win[idx]
        x=idx%w-vtx[it,0,0];y=idx//w-vtx[it,0,1]
        b=((x*f[it,1]-y*f[it,0])/den[it])[:,None]
        c=((y*e[it,0]-x*e[it,1])/den[it])[:,None]
        va,vb,vc=colour[tri[it]].unbind(1)
        col[idx,:3]=va+(vb-va)*b+(vc-va)*c
        col[idx,3]=1.
    return col.view(h,w,4)

SUN=unit(vec(-.76,.86,-.38))
GLOW=vec(1.0,.755,.49)
def visibility(pos,tri,fine):
    """A small orthographic light field for self-shadowing and ruffle contact."""
    a=unit(cross(Y,SUN));b=cross(SUN,a)
    n=928 if fine else 480
    uv=pos@T.stack([a,b],1)*(n/3.1)+n*.5
    uv[:,1]-=n*.22
    depth=4.-pos@SUN
    shadow=raster(T.cat([uv,depth[:,None]],1),tri,n,n)
    uv=uv.round().long().clamp(2,n-3)
    dr=vec(-1.,0.,1.).long()
    taps=(uv[:,1:,None]+dr[:,None])*n+uv[:,:1,None]+dr
    test=shadow.reshape(-1)[taps]
    return ramp(-.016,.002,test-depth[:,None,None]+.003).mean((1,2))
def light(mesh,tri,fine):
    p,n,c,m=mesh.split(3,1)
    vis=visibility(p,tri,fine)
    eye=unit(vec(0,HC,D)-p)
    n=T.where((dot(n,eye)<0)[:,None],-n,n)
    ndv=clamp(dot(n,eye))
    spec,soft,power=m.unbind(1)
    key=unit(vec(.38,.68,.64))
    sun=clamp((dot(n,SUN)+.08)/1.08)*vis
    fill=clamp(dot(n,key)*.77+.23)
    diffuse=vec(.16,.18,.245)+mul(vec(.27,.27,.31),clamp(.54+n[:,1]*.54))
    diffuse+=mul(vec(1.,.83,.69),.82*fill)+mul(GLOW,4.23*sun)
    diffuse+=mul(vec(.09,.047,.035),clamp(-n[:,1]))
    colour=c*diffuse
    h0=clamp(dot(n,unit(SUN+eye)))**power
    h1=clamp(dot(n,unit(key+eye)))**power
    glint=(h0*vis*7.+h1*.82)*spec
    metallic=(spec>.5)
    additive=mul(T.where(metallic[:,None],vec(1.,.76,.37),vec(1.,.86,.72)),glint)
    rim=(1.-ndv)**3
    fuzz=mul(vec(1.,.48,.27),(rim*.52+sun*.60+rim*sun*3.8)*soft)
    return colour+additive+fuzz

# Choreography. Integrate the smooth acceleration ramps so the turn count is
# exact. Stem and eyes lead, while the skirt's moving hems are progressively late.
def orbit(t):
    q=min(3.,max(0.,t-1.5))
    a=.41
    d=min(q,3-q)
    s=d-.5*a if d>a else .5*d-.5*a/pi*sin(pi*d/a)
    return (s if q<1.5 else 3-a-s)*2*tau/(3-a)
def bell(t,a,b,c,d): return ramp(a,b,t)*ramp(d,c,t)
def pose(t):
    lift=bell(t,1.2,1.85,4.18,4.76)
    step=bell(t,.66,1.28,1.53,1.93)+bell(t,4.15,4.63,4.82,5.52)
    yaw=orbit(t)
    wind=-.39*ramp(1.16,.0,t)+.22*bell(t,.34,1.,1.06,1.49)-.3*bell(t,1.06,1.33,1.36,1.50)
    wind+=.27*bell(t,4.50,4.68,4.8,5.66)
    turn=wind+yaw
    hip=turn-.095*lift
    gyrate=.017*sin(yaw+1.9)*lift
    root=vec(-.008+.057*(1-lift)-.045*step+.03*sin(4*t)*step,
             -.047*step+.046*lift+.009*sin(2*t-.2)+gyrate,
             -.045+.009*lift*cos(yaw))
    R=rot(hip,.018*cos(t),.028*sin(3.4*t))
    torso=rot(turn+.15*lift+.06*sin(2*t),-.025-.044*lift-.04*step,-.09*sin(2.29*t+.1)*(1-.45*lift)+.04*lift*sin(yaw))
    waist=root+vec(0,1.05,0)
    def dress(p):return (p-vec(0,1.05,0))@torso+waist
    headturn=turn+.05-.78*sin(yaw)*lift-.15*cos(2*t)*(1-lift)
    head=rot(headturn,.145*ramp(1.16,0,t)-.09*lift+.075*step-.05*ramp(4.78,5.88,t),
             .12*cos(2.08*t+.4)*(1-lift)+.035*sin(yaw)*lift)
    chin=dress(vec(0,1.525,.023))+vec(0,0,-.017)@head
    def face(p):return p@head+chin
    return root,R,torso,dress,head,face,turn,lift

def falda(g,t,root,turn):
    """The underdress and five independently cut and gathered silk flounces."""
    count=488 if g.fine else 260
    a=ring(count)
    def skirt(v,tier,vv):
        free=tier>=0
        v2=v*v
        f=ramp(1.40+.21*v,2.06+.33*v,t)*ramp(5.04+.62*v,4.15+.29*v,t)
        f=clamp(f+.043*gauss((t-5.71)/.16)*v)
        lag=(orbit(t)-orbit(t-.262))*v**1.26
        lag+=.23*v*exp(-((t-4.86)/.32)**2)*sin(10*t+.7)
        angle=a+turn-lag-.055*v2*sin(t*4)
        # The travelling crests slip relative to the turning fabric. Even the
        # finest gathers therefore have a legible phase at 24 frames/s.
        phase=orbit(t)
        pleat=13*(a+.236*phase)+v*.87+T.sin(v*3.+a*4.)*.59
        small=(a+.53*phase)*24.-v*2.3+1.4*T.sin(3.*a)+.34*sin(t*3.7)
        roll=1.3*T.sin(pleat)+.52*T.sin(small)+.41*T.sin(a*7-v*3.2+.66)
        sway=t*3.5+1.3*turn-2.9*lag
        hip=.116+.061*ramp(0.,.151,v)
        hem=.162*clamp(a.cos()+.24)*v**3.4
        relaxed=hip+.403*v**1.72+(.002+.036*v**1.12)*roll
        full=hip+.99*v**1.38+.036*roll*v
        radius=blend(relaxed,full,f)+.135*f*(1.-f)*v
        yc=blend(1.063-1.010*v+hem+.016*roll*v2,
                 1.063-.35*(1-(-3.72*v).exp())-.101*v,f)
        fan=.149*T.sin(angle-t*2.45)+.091*T.sin(3*angle-t*5.3+1.03*v)
        fan+=.022*T.sin(7*angle-sway+3*v)+.016*roll
        yc+=fan*v**1.55*f+.025*T.sin(4*a+t*4)*v2
        # Fabric cannot penetrate the pool. A slight upturn at the train.
        yc=.016+.5*((yc-.016)+T.sqrt((yc-.016)**2+.00035))
        if free:
            waves=(22+tier*2)*(a+.625*phase)+1.68*T.sin(5.*a+.37*tier)+v*2.6+vv*.47-.7*t
            waves+=.41*T.sin(12*a+vv*.46+t*3)
            flap=.057+.025*T.sin(waves)+.009*T.cos(waves*2.)+.009*T.sin(pleat*2.)
            trim=(.003+.007*vv+flap*vv**1.63)*(.67+.5*v)*(1.-.25*f)
            fringe=(.008*T.sin(waves+.61)+.011*T.cos(waves+1.7)*vv)*vv
            radius+=trim*(1.-.67*f)+fringe*f
            yc+=trim*(.34+.67*f)-fringe*(1-f)
            pat=(.69+.31*T.cos(pleat+.4))*(.35+.65*ramp(.14,.73,vv))
            pat*=.80+.19*T.sin(waves+.42)*vv
            if tier==0:
                pat=blend(.39+.15*T.sin(pleat),pat,ramp(.0,.38,vv))
            pat*=1.-.32*ramp(.63,.9,vv)+.21*ramp(.89,.97,vv)
            c=mul(blend(scarlet,silk,.13+.12*tier),pat)
            # Thin soutache and an embroidered line with a scalloped inner edge.
            goldwork=.55+.42*T.cos(a*(88+8*tier)+vv*4.3)**2
            c=mix(c,mul(gold,goldwork),((vv>=.967)|(abs(vv-.895)<.008)).float())
            c=mix(c,bronze,gauss((vv-.823-.034*T.sin(a*44))*82)*.79)
            bead=gauss((vv-.783+.026*T.sin(a*44))*31.)*T.cos(22*a)**12
            c=mix(c,gold,bead*.65)
            c=mix(c,scarlet,gauss((vv-.716-.045*T.sin(a*66))*32)*.24)
        else:
            yc=yc+(.036-.011*f)*v**9
            c=mul(garnet,(.52+.18*T.sin(pleat))+.19*ramp(.45,0.,v))
        x=radius*T.sin(angle)+.041*v2*sin(3.4*t)
        z=radius*T.cos(angle)+.027*v2*cos(3.4*t)
        p=xyz(x,yc,z)+root
        p[...,1].clamp_min_(.013)
        return p,c
    v=rows(29 if g.fine else 21)
    p,c=skirt(v,-1,v)
    g.surface(p,c,SATIN,True)
    g.tube(p[-1],.00265,bronze,METAL,6,Y)
    # Nonuniform sampling gives a genuinely thin bevel along each braid.
    vv=T.tensor([0.,.10,.24,.38,.49,.60,.67,.73,.78,.815,.84,.875,.889,.896,.904,.918,.946,.962,.972,.991,1.])[:,None]
    for i in range(5):
        v=.118+.165*i+vv*.224
        v=v+(.011+.009*vv)*T.sin(a*3.-.74*i+.14*sin(t*4))*ramp(0.,.33,v)*ramp(1.05,.93,v)
        p,c=skirt(v,i,vv)
        g.surface(p,c,SATIN,True)
        g.tube(p[-1],.0031,mul(gold,.75+.25*T.cos(a.T*92)),METAL,5,Y)

def legs(g,t,root,R,turn,lift):
    for side in [-1,1]:
        hip=root+vec(.077*side,.91,-.006)@R
        if side<0:
            yaw=turn-.46+.22*lift
            pitch=.239+.365*lift
            extent=sqrt((.067*sin(pitch))**2+(.032*cos(pitch))**2)
            bottom=(.067**2-.032**2)*sin(pitch)*cos(pitch)/extent
            toe=vec(-.026,.0,.079)-vec(0,.016*sin(pitch)-extent,bottom-.016*cos(pitch))@rot(yaw)
            M=rot(yaw,pitch)
        else:
            kick=lift*(.78+.16*cos(t*3.3)+.15*sin(orbit(t)))
            yaw=turn+.64+kick*.55
            M=rot(yaw,.43+.67*kick)
            toe=root+vec(.31-.05*lift-.13*kick,
                .036+.17*kick+.065*kick*sin(orbit(t)-.5)-float(root[1]),-.12-.17*kick)@rot(turn)
        ankle=toe+vec(0,.03,-.149)@M
        d=ankle-hip
        aim=unit(d)
        front=vec(side*.30,0,1)@rot(turn)
        knee=(ankle+hip)/2+unit(front-dot(aim,front)*aim)*sqrt(max(0.,.419**2-float(dot(d,d))*.25))
        def k(p,r): return T.cat([p,vec(r)])
        marks=[k(hip,.092),k(blend(hip,knee,.16),.096),k(blend(hip,knee,.55),.078),
               k(blend(hip,knee,.83),.057),k(knee,.052),k(blend(knee,ankle,.19),.052),
               k(blend(knee,ankle,.34),.055),k(blend(knee,ankle,.62),.041),
               k(blend(knee,ankle,.92),.026),k(ankle,.028)]
        line=spline(marks,29)
        g.tube(line[:,:3],line[:,3],mul(skin*.76,.31+.69*ramp(.82,.22,line[:,1:2])),FLESH,18,X@rot(turn),1.02)
        def shoe(x,y,z):return toe+vec(x,y,z)@M
        g.egg(shoe(0,.007,-.083),(.035,.035,.098),skin*.86,FLESH,M)
        # Satin dance slippers with crossed straps and a tapered heel
        g.egg(shoe(0,.0,-.016),(.041,.032,.067),garnet,SATIN,M)
        g.egg(shoe(0,.001,-.151),(.034,.034,.044),scarlet*.61,SATIN,M)
        g.egg(shoe(0,-.026,-.082),(.035,.013,.106),coal,DARK,M)
        q=T.linspace(0,pi,13)
        for j in [-1.,1.]:
            p=xyz(.037*q.cos(),.009+.034*q.sin(),-.083+j*.042*q.cos())
            g.tube(toe+p@M,.0058,garnet,SATIN,7,Z@M)
        g.egg(shoe(0,.031,-.027),(.013,.007,.013),gold,METAL,M,12,7)
        path=shoe(0,-.019,-.159)
        g.tube(T.stack([path,vec(float(path[0]),max(.007,float(path[1])-.049),float(path[2]))]),vec(.016,.009),garnet,SATIN,10)

def bodice(g,t,dress,R):
    tab=spline([[1.019,.121,.098,0.],[1.064,.112,.089,.0],[1.104,.114,.094,-.003],
        [1.183,.135,.107,.0],[1.245,.152,.111,.009],[1.295,.162,.127,.014],
        [1.339,.159,.114,.008],[1.38,.164,.087,.003],[1.415,.186,.081,.0],
        [1.445,.169,.071,-.009],[1.466,.105,.062,-.012],[1.485,.055,.053,-.013],
        [1.524,.046,.049,-.007],[1.574,.047,.047,0.]],65)
    a=ring(88)
    def bust(y,w,d,b,A):
        x=w*A.sin()
        z=d*A.cos()+b+.014*gauss((abs(x)-.075)/.043)*gauss((y-1.303)/.052)*clamp(A.cos())
        return xyz(x,y,z)
    y,w,d,b=tab.T[:,:,None]
    p=bust(y,w,d,b,a)
    dermis=mul(skin,1.-.123*gauss((y-1.436+.044*a.cos())/.007)*clamp(a.cos())**6)
    dermis=mul(dermis,.69+.31*ramp(1.55,1.47,y))
    g.surface(dress(p),dermis,FLESH,True)
    # Stay seams follow the curved body, under a double sweetheart neckline
    def corsage(v,h,extra=0.):
        top=1.313+.044*T.sin(1.55*T.acos(h.cos().clamp(-1,1))).abs()*(.3+.7*h.cos())+.008*T.cos(h)
        top=top+.020*gauss((abs(h.sin())-.52)/.33)*clamp(h.cos())
        y=blend(1.021,top,v)
        j=T.searchsorted(tab[:,0].contiguous(),y.contiguous()).clamp(1,len(tab)-1)
        f=(y-tab[j-1,0])/(tab[j,0]-tab[j-1,0])
        nd=mix(tab[j-1],tab[j],f)
        w,d,b=nd[...,1],nd[...,2],nd[...,3]
        extra=.005+.0016*T.cos(v*8+h*12)+extra
        return dress(bust(y,w+extra,d+extra,b,h))
    a=ring(112);v=rows(39)
    p=corsage(v,a)
    col=mul(scarlet,.55+.22*clamp(a.cos())+.072*T.sin(16*a+.6*T.sin(11*v))+.16*v)
    g.surface(p,col,SATIN,True)
    for h in [.0,.284,.81,1.42,2.07,2.74]:
        for sign in ([-1,1] if h else [1]):
            a1=sign*(h+.105*T.sin(v*4.7+.3*h)*sin(h))
            seam=corsage(v,a1,.001)[:,0]
            g.tube(seam,.0025,bronze,METAL,6)
    for y,r,c in [(1.,.004,gold),(.945,.002,gold),(.18,.005,bronze),(.087,.009,gold)]:
        g.tube(corsage(y,a,.002)[0],r,c,METAL,7,Y)
    # central enamel and interlaced leaves
    for s in [-1.,1.]:
        u=rows(43)
        for j in range(3):
            h=s*(.19+.14*T.sin(u*tau)+j*.03)
            f=.23+.207*j+.19*u-.036*T.cos(u*tau)
            g.tube(corsage(f,h,.004)[:,0],.0022,gold*.78,METAL,5)
    y=1.498
    a=ring(54)[0]
    for j in range(2):
        g.tube(dress(xyz(.057*a.sin(),y+j*.011-.025*clamp(a.cos())**3,-.011+.064*a.cos())),.0033,gold,METAL,8,Y)
    g.egg(dress(vec(0,1.461,.063)),(.012,.018,.009),gold,METAL,R)
    g.egg(dress(vec(0,1.46,.071)),(.008,.011,.005),garnet,GEM,R)

def brace(g,p,m,k,r):
    q=ring(31)[0]
    a=unit(cross(k,m));b=unit(cross(a,k))
    ringp=p+(q.cos()[:,None]*a+q.sin()[:,None]*b)*r
    g.tube(ringp,.0034,gold,METAL,7,k)
def arms(g,t,dress,R,turn,lift):
    for s in (-1,1):
        raised=ramp(.03 if s<0 else .28,1.28 if s<0 else 1.48,t)
        cast=(bell(t,1.77,2.48,2.68,3.45) if s>0 else bell(t,2.61,3.36,3.79,4.58))
        finish=ramp(4.24 if s>0 else 4.53,5.26 if s>0 else 5.63,t)
        openhand=ramp(4.82+.10*s,5.81+.10*s,t)
        elbow=blend(-.61-.31*s,1.057,raised)+.092*sin(t*3.4+1.3*s)
        elbow=blend(elbow,.018+.16*s,cast)
        elbow=blend(elbow,-.46+.13*s+.085*sin(5*t+s),finish)
        wrist=blend(-.55-.37*s,2.16+.12*s,raised)+.18*cos(t*5.08+.3*s)
        wrist=blend(wrist,.19-.14*s,cast)
        wrist=blend(wrist,-.27+.28*openhand+.10*s,finish)
        palm=blend(-1.22-.13*s,2.75,raised)+.23*sin(5*t+s*1.33)
        palm=blend(palm,-.23-.35*cos(4*t),cast)
        palm=blend(palm,-.93+1.15*openhand+.12*s,finish)
        def direction(a,b): return vec(s*cos(a)*cos(b),sin(a)*cos(b),sin(b))@R
        shoulder=dress(vec(.166*s,1.409+.016*raised,-.002))
        A=direction(elbow,.092+.13*cos(t*2.2+s))
        B=direction(wrist,.20-.063*s+.11*sin(t*3.3)*s)
        C=direction(palm,.09+.14*sin(t*3.8+s))
        g.shoulders.append((shoulder,A,dress(vec(0,1.395,.0)),R))
        e=shoulder+.292*A;w=e+.246*B
        back=Z@R
        def k(p,r):return T.cat([p,vec(r)])
        line=spline([k(shoulder-.048*A,.017),k(shoulder-.034*A,.044),k(shoulder,.055),k(shoulder+.042*A,.055),
             k(shoulder+.113*A,.045),k(shoulder+.173*A,.041),k(e-.043*A,.031),
             k(e,.032),k(e+.05*B,.035),k(e+.106*B,.031),k(e+.18*B,.023),
             k(w,.020),k(w+.028*C,.018)],38)
        g.tube(line[:,:3],line[:,3],skin,FLESH,19,back,1.035)
        g.egg(shoulder,(.052,.055,.055),skin,FLESH,R,22,16)
        for j in range(3):
            brace(g,w-B*(.013+.012*j),back,B,.0215+j*.0013)
        brace(g,shoulder+A*.116,back,A,.046)
        twist=1.17-.64*raised+.28*sin(t*4.1)+.56*cast+.33*finish-.83*openhand
        across=unit(cross(C,back))*s
        over=unit(cross(across,C))*s
        U=across*cos(twist)+over*sin(twist)
        V=over*cos(twist)-across*sin(twist)
        palmline=spline([k(w,.018),k(w+.022*C,.029),k(w+.064*C,.035),k(w+.081*C,.031),
                        k(w+.089*C,.021)],12)
        g.tube(palmline[:,:3],palmline[:,3],skin,FLESH,12,V,.48)
        spread=.27+.17*cos(t*3.6+s)+.61*openhand
        for j in range(4):
            d=j-1.5
            start=w+C*(.080-.003*d*d)+U*(d*.0162)
            length=(.078,.088,.081,.065)[j]
            curl=.22+.45*(.5+.5*sin(5.2*t+s*2+.83*j))+.11*j-.25*openhand
            f1=unit(C+U*(d*.23*spread)-V*(.09+curl*.28))
            f2=unit(C+U*(d*.24*spread)-V*curl)
            f3=unit(C+U*(d*.21*spread)-V*(curl*1.39))
            p=start+length*.48*f1
            q=p+length*.28*f2
            r=q+length*.24*f3
            finger=spline([k(start,.009),k(p,.008),k(q,.0064),k(r,.0054),k(r+f3*.004,.002)],10)
            g.tube(finger[:,:3],finger[:,3],skin,FLESH,8,U)
        a=w+.026*C-.019*U
        b=a+.027*C-.022*U-.008*V
        end=b+.036*C-.016*U-.014*V
        thumb=spline([k(a,.014),k(b,.0108),k(end,.007),k(end+.005*C,.002)],10)
        g.tube(thumb[:,:3],thumb[:,3],skin,FLESH,9,U)
def portrait(g,t,head,face,lift):
    # A single continuous cheek, nose bridge and chin surface. Additional
    # geometry for the almond eyes, lids, mouth, hairline and jewellery.
    profile=spline([[.0,.014,.052,.015],[.008,.030,.039,.040],[.025,.051,.018,.064],
           [.053,.070,.004,.080],[.082,.081,-.004,.090],
           [.108,.083,-.008,.093],[.131,.084,-.005,.096],[.164,.084,-.007,.092],
           [.195,.072,-.009,.080],[.218,.045,-.011,.054],[.231,.006,-.013,.004]],81)
    def cheek(x,y):
        return (.016*gauss(x/.010)*gauss((y-.095)/.034)+.024*gauss(x/.012)*gauss((y-.078)/.012)
           +.011*gauss((abs(x)-.012)/.007)*gauss((y-.074)/.007)
           +.006*gauss((abs(x)-.047)/.021)*gauss((y-.085)/.018)
           -.008*gauss((abs(x)-.034)/.022)*gauss((y-.111)/.011)
           +.004*gauss((abs(x)-.032)/.028)*gauss((y-.126)/.007)
           +.006*gauss(x/.027)*gauss((y-.045)/.013))
    def surface(x,y,offset):
        i=T.searchsorted(profile[:,0].contiguous(),y.contiguous()).clamp(1,len(profile)-1)
        val=mix(profile[i-1],profile[i],(y-profile[i-1,0])/(profile[i,0]-profile[i-1,0]))
        _,w,b,d=val.unbind(-1)
        z=b+d*clamp(1-abs(x/w)**2.28)**.45+cheek(x,y)+offset
        return face(xyz(x,y,z))
    y,w,b,d=profile.T[:,:,None]
    a=ring(115)
    x=w*a.sin()
    z=b+d*clamp(1-abs(a.sin())**2.28)**.45*a.cos().sign()+cheek(x,y)*clamp(a.cos()*5)
    blush=gauss((y-.082)/.026)*gauss((abs(x)-.054)/.018)*.48
    eyeshadow=gauss((y-.113)/.011)*gauss((abs(x)-.036)/.025)*.54
    col=mix(skin*1.08,rouge,blush+eyeshadow)
    col=mul(col,.65+.35*ramp(.006,.044,y))
    g.surface(face(xyz(x,y,z)),col,FLESH,True)
    eye=.91-.24*ramp(1.35,.1,t)+.18*ramp(4.98,5.57,t)
    for bt in [1.07,2.84,4.57,5.69]:
        eye*=1.-.94*exp(-((t-bt)/.054)**2)
    for s in (-1.,1.):
        g.egg(face(vec(s*.081,.08,-.001)),(.013,.023,.017),skin,FLESH,head,14,10)
        u=T.linspace(-1,1,27)
        shape=clamp(1-u*u)**.84
        eyeX=s*(.0335+.0217*u)
        eyey=.108+.0025*u
        lo=eyey-.005*shape*eye
        hi=eyey+.0091*shape*eye
        g.surface(surface(eyeX,blend(lo,hi,rows(8)),.0022),
                  mul(vec(.72,.56,.44),(.52+.41*shape)),FLESH)
        q=ring(20);r=rows(7)
        irisX=s*.033+.0069*r*q.cos()
        irisY=.1094+.0057*eye*r*q.sin()
        colour=mix(coal,vec(.061,.029,.007),clamp(1.-abs(r-.69)*4))
        g.surface(surface(irisX,irisY,.0032),colour,LOCKS,True)
        g.egg(surface(vec(s*.033-.002),vec(.11),.004),(.00165,.0016,.0011),vec(2.1,1.61,1.14),DARK,head,6,4)
        lash=surface(eyeX,hi+.0007,.0044)
        g.tube(lash,.0006+.0014*shape,coal,DARK,7,Z@head)
        g.tube(surface(eyeX,lo,.0035),.00052,hair,DARK,5,Z@head)
        g.tube(surface(eyeX,hi+.004,.0015),.00065,rouge*.25,DARK,5,Z@head)
        qb=.127+.007*gauss((u-.24)/.8)-.004*gauss((u-.97)/.29)
        brow=surface(s*(.035+.027*u),qb,.002)
        g.tube(brow,.00036+.00236*clamp(1.-(u*.9+.21)**2),hair,LOCKS,8,Z@head)
        g.egg(surface(vec(.010*s),vec(.071),.001),(.0037,.0016,.001),rouge*.13,DARK,head,10,6)
        # Enamel ear stud and tear-shaped openwork earrings
        stud=face(vec(.086*s,.068,.009))
        g.egg(stud,(.006,.006,.005),gold,METAL,head,12,8)
        swing=-lift*s*.021+.011*sin(6.2*t+s*1.9)
        hoop=ring(25)[0]
        h=.5-.5*hoop.cos()
        path=xyz(s*(.014*hoop.sin()*(.52+.62*h)+.016*h*lift),-.067*h,swing*h)
        g.tube(stud+path@head,.0025,gold,METAL,7,Z@head)
        g.egg(stud+vec(s*.012*lift,-.055,swing*.8)@head,(.006,.011,.006),silk,GEM,head,12,7)
    u=T.linspace(-1,1,28)
    x=.026*u
    y=.043+(.0041+.0027*ramp(4.58,5.84,t))*u*u
    v=rows(7)
    upper=.0054*(1-u*u)+.0027*gauss((abs(u)-.33)/.18)
    g.surface(surface(x,y+v*upper,.004+.003*(1-v*v)*(1-u*u)),vec(.265,.006,.012),SATIN)
    g.surface(surface(x,y-.0082*v*(1-u*u),.004+.003*(1-v*v)*(1-u*u)),vec(.445,.014,.023),FLESH)
    g.tube(surface(x,y,.0072),.00084,coal,DARK,5,Z@head)
    # Glossy drawn-back hair and coiled chignon
    a=ring(102);v=rows(26)
    start=-.47+.996*a.cos()+.075*T.cos(4*a+.3)*clamp(a.cos())-.23*gauss((a.sin()-.56)/.27)
    f=blend(start,pi*.499,v)
    r=.097+.0013*T.cos(a*31.+.8*v)
    crown=xyz(r*a.sin()*f.cos(),.117+.127*f.sin(),-.011+.115*a.cos()*f.cos())
    g.surface(face(crown),mul(hair,1.3+.45*T.sin(32*a+1.5*v)),LOCKS,True)
    for j in [0,2,4,7]:
        g.tube(face(crown[j]),.00215,hair*1.3,LOCKS,6,Y@head)
    # Marcel curls follow the temple. The ends drift behind the ears.
    for side in [-1.,1.]:
        u=T.linspace(0.,1.,27)
        swing=.009*lift*sin(5.5*t+side)
        arc=xyz(side*(.056+.029*T.sin(u*1.87)+.005*T.sin(u*13)),
                .194-.126*u+.007*T.sin(u*7.),.062-.059*u+.006*T.sin(12.*u)+swing*u)
        g.tube(face(arc),.001+.006*(1-u*u),hair*1.23,LOCKS,9,Z@head)
        arc2=xyz(side*(.068+.028*T.sin(u*1.71)+.004*T.sin(u*17)),
                .173-.097*u,.051-.027*u+.008*T.sin(11.*u)+swing*u)
        g.tube(face(arc2),.0008+.002*(1-u),hair,LOCKS,7,Z@head)
    bun=face(vec(0,.173,-.114))
    g.egg(bun,(.084,.079,.081),hair,LOCKS,head,32,23)
    for j in range(6):
        a=ring(36)[0]; b=.3+.39*j
        g.tube(bun+xyz(.081*a.sin()*sin(b),.076*a.cos()*sin(b),.082*cos(b))@head,.009,hair*(1+j*.08),LOCKS,8,Z@head)
    for j in range(3):
        a=.36*j-.18
        pin=face(vec(.054*sin(a),.245,.0)-vec(.003,.0,.091))
        g.egg(pin,(.006,.009,.007),gold,METAL,head,10,7)
    # A pin of tightly nested curling rose petals above the left ear
    for size,offset,ang in [(1.,vec(.086,.157,-.024),1.05),(.72,vec(.066,.207,-.041),.74)]:
        M=rot(ang,-.25,.12)@head
        center=face(offset)
        for j in range(12):
            a=j*2.4
            d=rows(6);u=T.linspace(-1,1,9)
            w=(.011+.017*j/12)*(.44+.56*d)*size
            p=xyz(u*w,d*size*(.009+.024*j/12)+.002*j*size,
                 .01+size*(.018*d-.009*u*u-.008*d*d*j/12-.001*j))
            g.surface(center+p@rot(roll=a)@M,mul(silk,.31+.75*d),SATIN)
def develop(col):
    x=col.clamp_min(0.)
    x=(x*(1.94*x+.031)/(x*(1.96*x+.57)+.14)).clamp(0,1)
    return (x.sqrt()*255+.49).to(T.uint8)

def camera(w,h,t):
    zoom=1.+.092*ramp(1.32,0.,t)+.082*ramp(4.25,6.35,t)
    scale=.357*h*zoom
    cx=.50*w+.009*w*sin(1.16*t)
    cy=(.832+.017*ramp(1.36,.05,t)+.021*ramp(4.51,6.,t))*h-HC*scale
    return cx,cy,D*scale

def project(p,cam,reflect=False):
    cx,cy,f=cam
    x,y,z=p.unbind(1)
    z=D-z
    return xyz(cx+x*f/z,cy+(HC+(-1 if not reflect else 1)*y)*f/z,z)
def composite(img,p,tri,color,ss):
    h,w=img.shape[:2]
    lim=p[:,:2].amin(0).floor().long().clamp_min_(0)
    high=(p[:,:2].amax(0).ceil().long()+1).minimum(T.tensor([w,h]))
    x0,y0=lim.tolist();x1,y1=high.tolist()
    if x0>=x1 or y0>=y1:return
    p=p.clone()
    p[:,:2]=(p[:,:2]-lim+.5)*ss-.5
    overlay=raster(p,tri,(x1-x0)*ss,(y1-y0)*ss,color)
    if ss>1:
        overlay=overlay.view(y1-y0,ss,x1-x0,ss,4).mean((1,3))
    img[y0:y1,x0:x1]=img[y0:y1,x0:x1]*(1.-overlay[...,3:])+overlay[...,:3]

def build(width,height,final):
    env=mirror_map(width,height)
    def draw(t):
        g=Loom(final)
        root,R,torso,dress,head,face,turn,lift=pose(t)
        legs(g,t,root,R,turn,lift)
        bodice(g,t,dress,torso)
        arms(g,t,dress,torso,turn,lift)
        portrait(g,t,head,face,lift)
        falda(g,t,root,turn)
        mesh,tri=g.finish()
        petalsg=Loom(final)
        petals(petalsg,t)
        pm,pt=petalsg.finish()
        pt=pt+len(mesh)
        mesh=T.cat((mesh,pm))
        tri=T.cat((tri,pt))
        cam=camera(width,height,t)
        colour=light(mesh,tri,final)
        img=courtyard(width,height,t,cam,env,mesh,tri,colour)
        composite(img,project(mesh[:,:3],cam),tri,colour,2)
        return develop(grainlight(img,t,width,height))
    return draw

# Architectural ray intersections. The virtual reflected camera shares the
# original horizon. All of the galleries are laid out to real world scale.
PITCH=3.32
NEAR=5.27
SPR=1.93
INNER=1.37
def frac(x): return x-T.floor(x)
def noise(x,y):
    u=frac(x);v=frac(y)
    a=T.floor(x);b=T.floor(y)
    def h(X,Y):
        return frac((X*127.1+Y*311.7+.41).sin()*3421.378)
    return blend(blend(h(a,b),h(a+1,b),ramp(0,1,u)),
                 blend(h(a,b+1),h(a+1,b+1),ramp(0,1,u)),ramp(0,1,v))
def stone(x,y):
    return (.73+.235*noise(x*3,y*3)+.16*noise(x*21,y*21)+.15*noise(x*109,y*109))
def brick(x,y,w,h):
    r=frac(x/w+.5*T.floor(y/h));s=frac(y/h)
    return (.82+.17*noise(T.floor(x/w+.5*T.floor(y/h)),T.floor(y/h))
             +.13*ramp(.0,.017,s)-.13*ramp(.97,1.,s)-.31*ramp(.027,0.,r))
def zellige(x,y,size):
    """Inlaid eight-point stars and little white-tin crosses."""
    u=frac(x/size)-.5;v=frac(y/size)-.5
    a=T.maximum(abs(u),abs(v))
    b=(abs(u)+abs(v))*.7071
    star=T.minimum(a,b)
    c=mix(vec(.016,.124,.135),vec(.013,.038,.066),ramp(.38,.25,star))
    c=mix(c,vec(.52,.34,.146),ramp(.044,.008,abs(star-.283)))
    c=mix(c,vec(.41,.365,.234),ramp(.036,.009,abs(a-b))*clamp(star*2.5))
    return mix(c,vec(.22,.46,.36),ramp(.19,.04,star))
def colrad(y):
    # Shafts, square plinth, torus mouldings and spreading capitals
    v=.153-.028*clamp(y/1.4)+.009*T.sin(2.4*y)
    v+=.024*gauss((y-.247)/.021)+.02*gauss((y-.281)/.014)
    v+=.027*gauss((y-1.312)/.017)+.042*gauss((y-1.356)/.023)
    v+=.133*ramp(1.34,1.58,y)
    v+=.028*gauss((y-1.513)/.035)
    return T.where(y<.196,.207+.061*ramp(.18,.166,y),T.where(y>1.55,.305,v))
def gallery(xray,yray,alt):
    # Compact material records permit deferred shading of only the closest bay.
    far=T.zeros_like(xray)+31.
    kind=T.zeros_like(xray,dtype=T.int32)
    data=T.zeros(xray.numel(),3)
    def hit(d,m,mask,r,q,s=0.):
        live=mask & (far>d)
        far[live]=d[live] if T.is_tensor(d) else d
        kind[live]=m
        data[live]=xyz(r[live],q[live],s[live] if T.is_tensor(s) else s)
    for i in range(7):
        d=NEAR+i*PITCH
        x=d*xray
        y=alt+d*yray
        axis=(T.floor(x/PITCH)+.5)*PITCH
        dx=x-axis
        radius=colrad(y)
        valid=(abs(dx)<.35)&(y>-.12)&(y<1.74)
        # Intersection of tapered marble column with local viewing ray
        sd=(radius**2*(1+xray*xray)-dx.square()).clamp_min(0).sqrt()
        offset=(sd+xray*dx)/(1+xray*xray)
        offset=T.where((y<.195)|(y>1.55),radius,offset)
        yy=y-offset*yray;xx=dx-offset*xray
        h=colrad(yy)
        sq=(yy<.195)|(yy>1.55)
        hit(d-offset,1,valid&(yy>=0)&(yy<1.645)&T.where(sq,abs(xx)<=h,(sd>0)),xx,yy,h)
        # Broad piers support the alternating voussoirs
        def arch(j,k):
            h=alt+j*yray
            s=abs(frac(j*xray/PITCH+.5)-.5)*PITCH
            r=(s.square()+(h-SPR).square()).sqrt()
            hit(j,k,(h>=1.591)&(r>=INNER),s,h,r)
        arch(d-.245,2)
        arch(d+.245,3)
    for j in range(3):
        for k in (.0,.48):
            d=(PITCH*(.5+j)-.24+k)/abs(xray).clamp_min(1e-6)
            h=alt+d*yray
            s=abs(frac((d-NEAR)/PITCH)-.5)*PITCH
            r=(s.square()+(h-SPR).square()).sqrt()
            hit(d,4 if k==0 else 5,(d>NEAR-.1)&(h>1.591)&(r>=INNER),s,h,r)
    front=(alt>0)
    live=T.ones_like(far,dtype=T.bool) if not front else ((alt+far*yray)>=-.00001)
    out=T.zeros_like(data)
    sky=live & (kind==0)
    if sky.any():
        d=far[sky];x=xray[sky]*d;y=alt+yray[sky]*d
        haze=ramp(5.,.9,y)
        col=mix(vec(.22,.79,1.22),vec(2.31,1.64,.82),haze)
        grove=ramp(.42,.65,noise(x*.6,y*.7)+.19*noise(x*3,y*4))*ramp(3.6,.53,y)
        col=mix(col,vec(.051,.081,.036),grove)
        edge=ramp(1.4,4.,abs(x))
        shrubs=ramp(.19,.0,y-1.27-.69*noise(x*.47,y*.34)-.3*noise(x*1.37,y*2.))
        leaves=vec(.037,.072,.018)+mul(vec(.38,.38,.058),noise(x*4.,y*5.)**3)
        col=mix(col,leaves,edge*shrubs)
        col=mix(col,zellige(x,y,.32),ramp(.86,.80,y)*.72)
        col=mix(col,vec(.46,.30,.17),ramp(.31,.24,y))
        out[sky]=col
    for m in range(1,6):
        livehit=(kind==m)&live
        if not livehit.any():continue
        d=far[livehit]
        x=d*xray[livehit]; y=alt+d*yray[livehit]
        s,h,r=data[livehit].unbind(1)
        dusty=stone(x+d*.18,y)
        if m==1:
            nx=(s/r).clamp(-1,1)
            a=T.asin(nx)
            plain=vec(.56,.407,.259)
            albedo=mul(plain,dusty)
            carved=.16*T.sin(a*21)+.09*T.sin(a*34+3*y)
            albedo=mul(albedo,1.+carved*ramp(.029,.16,abs(nx))*.47)
            terra=(y<.18)|(abs(y-1.317)<.038)|(abs(y-.236)<.02)|(abs(y-1.555)<.015)
            albedo=mix(albedo,vec(.117,.065,.031),terra.float())
            cap=((y>1.37)&(y<1.554))|((y>.09)&(y<.18))
            albedo=mix(albedo,zellige(s+.06,y+.027,.089),cap.float())
            filigree=gauss((y-1.305)/.009)+gauss((y-1.348)/.009)+gauss((y-1.566)/.012)
            filigree+=gauss((y-.083)/.007)+gauss((y-.199)/.009)+gauss((y-.263)/.008)
            albedo=mix(albedo,vec(.81,.377,.071),clamp(filigree))
            # Hard carve shadows under each collar
            ao=.56+.44*ramp(.0,.107,y)
            ao*=1-.53*gauss((y-1.287)/.034)-.56*gauss((y-1.538)/.024)-.32*gauss((y-.206)/.018)
            ao*=.94+.21*T.sin(78*y)*ramp(1.25,1.35,y)
            sun=ramp(.19,.66,-nx)*clamp(1.28-y*.72)
            sun+=.42*ramp(.65,.98,nx)*ramp(.61,.07,y)
            sun*=.12+.88*ramp(-.65,-.07,T.cos(x*2.7+d*.82-y*2.2))
            c=mul(vec(.23,.271,.335),.5+.55*T.sqrt(clamp(1-nx*nx)))
            c+=mul(vec(.35,.23,.14),.71+.5*nx)
            c+=mul(vec(2.48,1.846,1.037),sun)
            c+=mul(vec(.64,.374,.178),gauss((nx+.49)/.083)*sun)
            out[livehit]=mul(c*albedo,ao)
        else:
            side=m>3
            bottom=(m%2==1)
            a=T.atan2(s,h-SPR)
            ring=frac(a*23/pi+.5)
            wedge=(T.cos(23.*a)>0).float()
            c=mix(vec(.59,.439,.29),vec(.348,.073,.031),wedge)
            c=mul(c,1.-.44*ramp(.042,.01,abs(ring-.5))*.22)
            c=mul(c,1.-.56*ramp(.044,0.,T.minimum(ring,1-ring)))
            sill=r-INNER
            # Turquoise interlocking tesserae around the carved outer moulding
            wall=mul(vec(.448,.295,.17),brick(s,h,.31,.137))
            wall=mix(wall,zellige(s,h,.159),.68*ramp(.0,.08,sill-.35))
            c=mix(c,wall,ramp(.263,.269,sill))
            c=mix(c,zellige(a*1.39,sill,.066),ramp(.026,.015,abs(sill-.301)))
            c=mix(c,vec(.714,.485,.236),clamp(gauss((sill-.018)/.015)+gauss((sill-.259)/.012)+gauss((sill-.339)/.011)))
            ao=1.-.62*gauss((sill-.062)/.012)-.62*gauss((sill-.241)/.012)-.66*gauss((sill-.361)/.014)
            ao*=1.-.43*gauss((sill-.281)/.008)
            if side:
                sun=ramp(.26,.76,x.sign())*ramp(-.24,.32,T.cos(d*2.5-1.4*y))
                illum=vec(.232,.193,.171)+mul(vec(1.42,.901,.51),sun)
            else:
                sun=ramp(.34,.75,T.sin(x*.97+y*2.48+.64*d))*.13
                illum=vec(.46,.371,.296)+mul(vec(1.8,1.21,.73),sun)
            if bottom:
                illum*=.54
                c=mix(c,vec(.162,.082,.038),.24)
            out[livehit]=mul(c*illum,ao*dusty)
    # Warm scattered air and shafts of light crossing the galleries
    x=far*xray
    y=alt+far*yray
    haze=clamp((far-5.)/22.)
    beam=gauss((x+.96*y+.83)/.86)+.23*gauss((x+1.22*y-.40)/.21)
    shade=ramp(.48,.09,abs(xray))*.55+.45
    deep=ramp(.007,.205,abs(yray))
    occl=clamp((.37+.44*shade+.16*haze)*(1.-.45*deep))
    occl=clamp(occl+ramp(.12,.23,-xray)*.18)
    out=out*mix(vec(.08,.155,.235),vec(1.08,1.15,1.24),occl**1.76)
    out=mix(out,vec(1.45,.99,.58),(.009+.32*haze**2.8)*(.48+.57*beam))
    out+=mul(vec(.55,.36,.155),.049*beam)
    out+=mul(vec(1.,.62,.25),.54*gauss((xray+.24)/.069)*gauss((yray-.165)/.124))
    return T.cat([out*live[:,None],live[:,None]],1)

def optical_blur(im,px):
    m=im.permute(2,0,1)[None]
    k=max(1,round(px*2.7))
    g=T.exp(-.5*(T.arange(-k,k+1)/px).square())
    g=(g/g.sum()).expand(im.size(2),1,1,-1)
    m=F.pad(m,(k,k,0,0),mode='replicate')
    m=T.cat([F.conv2d(part,g,groups=im.size(2)) for part in m.split(160,2)],2)
    m=F.pad(m,(0,0,k,k),mode='replicate')
    m=T.cat([F.conv2d(part,g.transpose(2,3),groups=im.size(2)) for part in m.split(240,3)],3)
    return m[0].permute(1,2,0)

def mirror_map(w,h):
    unit=2.16*h
    upper,lower=.218,.331
    a0,a1=.042,.335
    n=round(.894*unit)
    def synth(y0,y1,alt):
        m=round((y0-y1)*unit)
        q=T.linspace(-.447,.447,n)
        u=T.linspace(y0,y1,m)
        z=T.empty(m,n,4)
        for k,lines in enumerate(u.split(60)):
            rays=T.meshgrid(lines,q,indexing='ij')
            z[k*60:k*60+len(lines)]=gallery(rays[1].reshape(-1),rays[0].reshape(-1),alt).view(-1,n,4)
        return optical_blur(z,max(.59,1.85*h/1080))
    main=synth(upper,-lower,HC)
    refl=synth(a1,a0,-HC)
    def get(x,y,reflect=False):
        if reflect: mm=refl;u,v=a1,a0
        else:mm=main;u,v=upper,-lower
        return texture(mm,x/.447,2*(y-u)/(v-u)-1)
    return get

def texture(im,u,v):
    out=F.grid_sample(im.permute(2,0,1).unsqueeze(0),T.stack([u,v],-1).unsqueeze(0),align_corners=True,padding_mode='border')
    return out[0].permute(1,2,0)
def pool(x,z,t):
    # Overlapping packets of circular waves and a faint travelling capillary
    # texture. The packet derivative drives both reflection and glancing sun.
    u=x+.026;v=z-.079
    r=T.sqrt(u*u+v*v+.00001)
    slope=T.zeros_like(x)
    for event,energy in [(-1.26,.43),(-.11,.57),(1.18,.83),(1.62,1.),(2.38,.66),(3.02,.82),(3.63,.66),(4.21,.8),(4.62,1.),(5.09,.38)]:
        dt=t-event
        if dt<0 or dt>3.8:continue
        wave=r-1.08*dt
        width=.081+.096*dt
        slope+=ramp(.0,.18,dt)*energy*gauss(wave/width)*T.sin(49*wave+3.8*dt)*exp(-.53*dt)
    slope*=ramp(.04,.10,r)*ramp(3.42,2.48,r)
    du=slope*u/r;dv=slope*v/r
    grain=.25*T.sin(41*x+73*z+3.3*t)+.36*T.sin(30*z+14*x+1.4*t)
    current=.53*T.sin(19*x+33*z-1.2*t+grain)+.47*T.sin(-7*x+57*z+2.2*t)
    du+=.053*current+.026*T.cos(38*x+grain*7.)
    dv+=.046*grain+.081*current
    return du,dv,slope,current

def tiles(x,z,d,t,slope,cur):
    x=x-.003*slope;z=z-.016*slope-.003*cur
    # Glazed lozenges in a water-worn terracotta and turquoise mosaic
    u=(x+z)*1.307;v=(x-z)*1.307
    i=T.floor(u);j=T.floor(v)
    a=frac(u)-.5;b=frac(v)-.5
    line=T.maximum(abs(a),abs(b))
    odd=((i+j)%2)
    base=mix(vec(.056,.203,.195),vec(.188,.323,.301),odd)
    base=mul(base,.78+.18*frac((i*73.4+j*5.3).sin()*831.)+.13*cur)
    base=mix(base,vec(.033,.089,.077),ramp(.467,.49,line))
    base=mix(base,vec(.465,.376,.241),gauss((line-.447)/.008))
    shape=T.maximum(line,(abs(a)+abs(b))*.7071)
    base=mix(base,vec(.041,.096,.095),gauss((shape-.417)/.011)*.73)
    small=zellige(x,z,.54)
    base=mix(base,small,ramp(.26,.09,shape)*.59)
    border=abs(abs(x)-1.63)
    base=mix(base,zellige(x,z,.184),ramp(.193,.17,border))
    base=mix(base,vec(.595,.423,.17),gauss((border-.188)/.012))
    # Patches of sun; each column also interrupts the shaft.
    caustics=clamp(.34+.39*cur+.33*slope)
    shafts=ramp(-.51,.47,T.sin(2.16*x-3.1*z+.45*cur+.3))
    sun=(.36+.64*shafts)*ramp(7.98,5.39,d)
    shade=vec(.225,.293,.34)+mul(vec(1.15,.846,.51),(.61+.66*caustics)*sun)
    shade=mul(shade,1.-.83*gauss((abs(x)-1.66)/.49)*gauss((z-.77)/.52))
    return mix(base*shade,vec(.026,.057,.066),ramp(8.,16.,d)*.75)

def courtyard(w,h,t,cam,env,mesh,tri,colour):
    cx,cy,f=cam
    x=T.arange(w,dtype=T.float32)[None]
    y=T.arange(h,dtype=T.float32)[:,None]
    ux,uy=T.broadcast_tensors((x-cx)/f,(cy-y)/f)
    room=env(ux,uy)
    k=max(0,int(cy+.033*f))
    top=room[k:]
    u=ux[k:];v=-uy[k:]
    d=HC/v
    xx=u*d;zz=D-d
    du,dv,slope,cur=pool(xx,zz,t)
    detail=.19+.81*ramp(13.3,7.9,d)
    du*=detail;dv*=detail;cur*=detail
    panel=env(u,v,True)[...,:3].contiguous()
    reflect=(cx,cy-k,f)
    composite(panel,project(mesh[:,:3],reflect,True),tri,colour*.91,1)
    reflected=texture(panel,2*x/(w-1)-1.+du*.024,2*(y[k:]-k)/(h-k-1)-1.+dv*.114)
    tiled=tiles(xx,zz,d,t,slope,cur)
    # Penumbra cast by the actual moving silhouette projected onto the floor.
    p=mesh[:,:3]
    foot=p-(p[:,1:2]/SUN[1])*SUN
    sc=project(foot,reflect)
    ratio=.35
    sc[:,:2]*=ratio
    shadow=(raster(sc,tri,round(w*ratio),round((h-k)*ratio))<50.).float()
    shadow=optical_blur(shadow[...,None],max(1.,h*.0044))
    shadow=F.interpolate(shadow.permute(2,0,1)[None],(h-k,w),mode='bilinear')[0,0]
    contact=gauss((xx+.022)/.164)*gauss((zz-.063)/.187)
    contact+=.67*gauss((xx-.31)/.29)*gauss((zz+.07)/.21)*ramp(1.12,.44,t)
    tiled=mul(tiled,(1.-.75*shadow)*(1.-.69*contact))
    fresnel=.18+.60*(1.-v)**5
    fresnel=clamp(fresnel+.20*abs(slope)-.13*contact)
    wet=mix(tiled,reflected*vec(.907,1.,1.063),fresnel)
    sun=gauss((xx+1.17-.24*zz)/.73)
    gleam=(clamp(.36*cur+.6*slope+.38)**4)*(.011+.73*sun)
    glints=clamp((cur+.4*slope-.841)*9.)**3
    wet=mul(wet,1.-.54*gauss((abs(xx)-1.66)/.48)*gauss((zz-.77)/.49))
    wet+=mul(vec(1.,.867,.56),gleam+glints*(.016+sun*1.32)+.18*slope.abs())
    top[...,:3]+=mul(wet,1.-top[...,3])
    return room[...,:3].contiguous()
def petals(g,t):
    rng=random.Random(14450)
    u=T.linspace(-1,1,8)[None]
    v=rows(8)
    for i in range(126):
        # A few dry petals on the tiles and two overlapping entrained clouds
        launch=rng.uniform(1.17,2.78)
        summit=launch+rng.uniform(1.29,2.03)
        summit=min(4.31,summit)
        drop=rng.uniform(max(4.4,summit+.55),6.23)
        strength=rng.uniform(.72,2.37)
        baseangle=rng.random()*tau
        dist=rng.uniform(.58,2.42)
        size=rng.uniform(.018,.039)
        if i>102:
            launch=8.
            summit=10.
            drop=11.
        elif 82<=i<90:
            drop=6.47-.029*(i-82)
        if 90<=i<=102:
            launch=-3.
            summit=-.76
            drop=rng.uniform(.49,2.73)
            dist=rng.uniform(1.2,2.57)
        gain=ramp(launch,summit,t)
        fall=clamp((t-summit)/(drop-summit))
        flight=gain*(1.-fall**1.78)
        twirl=rng.uniform(.33,.76)*max(0.,orbit(t)-orbit(max(launch,0.)))
        if i>=90:twirl*=.31
        twist=twirl+.56*gain+.81*fall
        angle=baseangle+twist+.062*flight*sin(6.1*t+baseangle)
        radius=dist+(.37+.31*cos(2.5*t+baseangle))*flight+.26*fall
        y=max(.0,flight*(strength+.084*cos(angle*6.3+t)))
        x=radius*sin(angle)+.05*sin(.84*t+baseangle)
        z=radius*cos(angle)+.04*sin(.66*t-baseangle)
        y*=1.-.48*ramp(.23,.948,cos(angle))*ramp(.88,1.87,y)
        # Keep the paths inside the two foreground columns
        x*=1.-.33*ramp(1.15,1.75,abs(x))*gauss((z-.6)/1.22)
        # Roll and pitch evolve at incommensurate rates. The blades flatten
        # again when they land and drift on the shallow sheet of water.
        air=ramp(0.,.105,y)
        tumble=rng.uniform(4.,10.)*t+baseangle
        M=rot(angle+2.*gain,air*(1.34*cos(tumble)+.44),air*1.61*sin(tumble*1.5))
        w=clamp(1.-(2*v-1)**2)**.47*(.47+.54*v)+.038
        petal=xyz(u*w,.34*u*u*w+.33*v*v-.24*v+.14*u*v,2*v-1.-.19*gauss(u/.37)*v**3)*size
        p=vec(x,y+.006,z)+petal@M
        p[...,1].clamp_min_(.003)
        c=mix(vec(.189,.002,.008),vec(.844,.024,.045),ramp(-.2,.94,v))
        c=c+mul(vec(.13,.057,.026),gauss((v-.97)/.13)+.34*u.abs()**3)
        c=mul(c,.27+rng.random()*.71+.24*air)
        g.surface(p,c,SATIN)

def grainlight(img,t,w,h):
    # Subtle motes, golden diffusion and shaded corners
    rng=random.Random(342)
    for i in range(127):
        x=int((rng.random()+.023*cos(t*1.1+i*3.3))*w)
        y=int((rng.random()*.88+.039*sin(t*1.42+i*1.74))*h)
        r=rng.uniform(.45,1.84)*h/1080
        brightness=rng.uniform(.24,1.63)*(.49+.51*sin(t*3.4+i))
        k=max(2,round(3.1*r))
        if x<k or y<k or x>=w-k or y>=h-k:continue
        grid=T.arange(-k,k+1).float()
        disc=(grid[:,None]**2+grid**2)/(r*r)
        img[y-k:y+k+1,x-k:x+k+1]+=mul(vec(1.,.73,.32),brightness*(.86*clamp(1.47-disc)+.22*(-disc*.39).exp()))
    low=F.avg_pool2d(img.permute(2,0,1).unsqueeze(0),4,4)[0].permute(1,2,0)
    glare=optical_blur((low-.47).clamp_min(0),max(1.3,h*.0048))
    haze=optical_blur(low[::3,::3],max(1.4,h*.0052))
    a=F.interpolate(glare.permute(2,0,1)[None],(h,w),mode='bilinear')[0].permute(1,2,0)
    b=F.interpolate(haze.permute(2,0,1)[None],(h,w),mode='bilinear')[0].permute(1,2,0)
    img+=a*vec(.27,.23,.174)+b*vec(.052,.048,.044)
    x=T.linspace(-1,1,w)[None];y=T.linspace(-1,1,h)[:,None]
    radial=.59*x*x+.41*y*y
    img=mul(img,1.045-.46*radial)
    return img
