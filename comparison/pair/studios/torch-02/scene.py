"""Monsoon Matinee. All distances in metres. The street runs towards +Z."""
import math, random
from math import sin, cos, pi, sqrt, exp, atan2
import torch
import torch.nn.functional as F

TAU=2*pi
FOCAL=.792
AXIS=.465
EYE=.66
HORIZON=.579

def mix(a,b,t): return a*(1-t)+b*t
def mul(a,w): return tuple(v*w for v in a)
def plus(a,b): return tuple(x+y for x,y in zip(a,b))
def minus(a,b): return tuple(x-y for x,y in zip(a,b))
def cross(a,b):
    x,y,z=a; u,v,w=b
    return (y*w-z*v,z*u-x*w,x*v-y*u)
def unit(a): return mul(a,1/max(1e-9,sqrt(sum(v*v for v in a))))
def tint(a,b,f): return tuple(x*y for x,y in zip(a,b)) if f is None else plus(mul(a,1-f),mul(b,f))
def sat(x): return x.clamp(0,1)
def smooth(x):
    x=sat(x)
    return x*x*(3-2*x)
def norm(x): return F.normalize(x,dim=-1)
def arr(x): return torch.tensor(x,dtype=torch.float32)
def resize(img,h,w,aa=False):
    if img.shape[:2]==(h,w): return img
    return F.interpolate(img.permute(2,0,1)[None],(h,w),mode='bilinear',align_corners=False,antialias=aa)[0].permute(1,2,0)
def sample(img,x,y):
    g=torch.stack([2*x-1,2*y-1],-1)
    return F.grid_sample(img.permute(2,0,1)[None],g[None],padding_mode='border',
                         align_corners=False)[0].permute(1,2,0)
def rnd(shape,seed):
    return torch.rand(shape,generator=torch.Generator().manual_seed(seed))

# Analogue negative. Colour triples in this film are light, before the print curve.
DARK=(.007,.013,.016)
INK=(.013,.028,.038)
IRON=(.032,.065,.079)
CEMENT=(.127,.176,.22)
COPPER=(.36,.124,.044)
GOLD=(.97,.44,.092)
VERMILION=(.53,.022,.014)
LAMP=(6.,2.58,.71)
TUBE=(3.9,.163,.045)
WHITE=(.52,.54,.52)
STEEL=(.32,.39,.42)

class Mesh:
    """Triangle soup with optional split normals and coating index."""
    def __init__(self,paint=False):
        self.data=[]
        self.paint=paint
        self.coat=0.
    def tri(self,a,b,c,col,n=None,cb=None,cc=None):
        if not self.paint:
            self.data.extend((a+col,b+(cb or col),c+(cc or col)))
        else:
            if n is None:
                f=unit(cross(minus(b,a),minus(c,a)))
                n=(f,f,f)
            m=(self.coat,)
            self.data.extend((a+col+n[0]+m,b+(cb or col)+n[1]+m,c+(cc or col)+n[2]+m))
    def quad(self,a,b,c,d,col,n=None,cols=None):
        cs=cols or (col,col,col,col)
        if n is None:
            self.tri(a,b,c,cs[0],None,cs[1],cs[2])
            self.tri(a,c,d,cs[0],None,cs[2],cs[3])
        else:
            self.tri(a,b,c,cs[0],n[:3],cs[1],cs[2])
            self.tri(a,c,d,cs[0],(n[0],n[2],n[3]),cs[2],cs[3])
    def box(self,x,y,z,w,h,d,col,k=1.):
        a=x-w*.5; b=x+w*.5; c=y-h*.5; e=y+h*.5; f=z-d*.5; g=z+d*.5
        q=self.quad
        q((a,c,f),(a,e,f),(b,e,f),(b,c,f),col)
        q((a,c,f),(a,c,g),(a,e,g),(a,e,f),mul(col,k*.83 if not self.paint else k))
        q((b,c,f),(b,e,f),(b,e,g),(b,c,g),mul(col,k*.70 if not self.paint else k))
        q((a,e,f),(a,e,g),(b,e,g),(b,e,f),mul(col,k*1.5 if not self.paint else k))
        q((a,c,f),(b,c,f),(b,c,g),(a,c,g),mul(col,k*.5 if not self.paint else k))
        if self.paint:
            q((a,c,g),(b,c,g),(b,e,g),(a,e,g),col)
    def grid(self,points,col,ns=None,cols=None):
        for j in range(len(points)-1):
            for i in range(len(points[0])-1):
                def ring(p):
                    return p[j][i],p[j][i+1],p[j+1][i+1],p[j+1][i]
                self.quad(*ring(points),col,None if ns is None else ring(ns),
                          None if cols is None else ring(cols))
    def rod(self,a,b,r,col,segs=7,r2=None):
        u=unit(minus(b,a))
        v=unit(cross(u,(1,0,0) if abs(u[0])<.65 else (0,0,1)))
        w=cross(u,v)
        dirs=[plus(mul(v,cos(TAU*i/segs)),mul(w,sin(TAU*i/segs))) for i in range(segs+1)]
        p=[plus(a,mul(n,r)) for n in dirs]
        q=[plus(b,mul(n,r if r2 is None else r2)) for n in dirs]
        for i in range(segs):
            m,n=dirs[i:i+2]
            c=col if self.paint else mul(col,.78+.38*m[1]-.22*m[2]+.18*m[0])
            self.quad(p[i],p[i+1],q[i+1],q[i],c,(m,n,n,m))
    def rope(self,pts,r,col,segs=5):
        for u,v in zip(pts,pts[1:]): self.rod(u,v,r,col,segs)
    def ball(self,pos,rad,col,lon=10,lat=6):
        if type(rad) not in (tuple,list): rad=(rad,)*3
        p=[]; ns=[]; cs=[]
        for j in range(lat+1):
            phi=(j/lat-.5)*pi
            row=[]; ns0=[]; cs0=[]
            for i in range(lon+1):
                a=i*TAU/lon
                d=(cos(phi)*sin(a),sin(phi),cos(phi)*cos(a))
                n=unit(tuple(x/r for x,r in zip(d,rad)))
                row.append(plus(pos,tint(d,rad,None))); ns0.append(n)
                cs0.append(mul(col,.66+n[1]*.42-n[2]*.23+n[0]*.1))
            p.append(row); ns.append(ns0); cs.append(cs0)
        self.grid(p,col,ns,None if self.paint else cs)
    def finish(self):
        d=arr(self.data).reshape(-1,3,10 if self.paint else 6)
        self.data.clear()
        return d

class Lens:
    def __init__(self,w,h,reflect=False,scale=1):
        self.W=w; self.H=h; self.ref=reflect; self.scale=scale
        self.f=FOCAL*w*scale
        self.eye=-EYE if reflect else EYE
        self.sign=1 if reflect else -1
        self.left=-round(w*.048) if reflect else 0
        self.top=int(h*.49) if reflect else 0
        self.w=round((w-2*self.left)*scale)
        self.h=round((h*(1.10 if reflect else 1)-self.top)*scale)
        self.cx=(AXIS*w-self.left)*scale
        self.cy=(HORIZON*h-self.top)*scale
    def proj(self,p):
        iz=p[...,2].clamp(min=.035).reciprocal()
        return self.cx+p[...,0]*self.f*iz,self.cy+(p[...,1]-self.eye)*(self.f*self.sign)*iz,iz
    def rect(self,l,t,r,b):
        ln=Lens(self.W,self.H,self.ref,self.scale)
        ln.w=r-l; ln.h=b-t
        ln.cx=self.cx-l; ln.cy=self.cy-t
        return ln

def raster(tri,ln,static=False,wind_time=None):
    """Project, bin into covered scanline segments and Z test. Shade the winners only."""
    W,H=ln.w,ln.h
    x,y,q=ln.proj(tri)
    # Trivial clipping including vehicles passing the left edge of the film gate.
    keep=(x.amax(1)>=0)&(x.amin(1)<W)&(y.amax(1)>=0)&(y.amin(1)<H)&(tri[:,:,2].amax(1)>.04)
    tri=tri[keep]; x=x[keep]; y=y[keep]; q=q[keep]
    y0=(y.amin(1)-.5).ceil().clamp(0,H).long()
    y1=(y.amax(1)-.5).ceil().clamp(0,H).long()
    buf=torch.zeros(H*W,dtype=torch.long)
    # Edges are evaluated at pixel centres. The low 24 bits break coplanar ties.
    dy=y[:,[1,2,0]]-y; dx=x[:,[1,2,0]]-x
    det=dx[:,0]*dy[:,1]-dy[:,0]*dx[:,1]
    k=torch.where(det.abs()>1.e-10,det.reciprocal(),0.)
    a=(q[:,1]-q[:,0])*k; b=(q[:,2]-q[:,0])*k
    x2=x[:,2]-x[:,0]; y2=y[:,2]-y[:,0]
    dzx=a*y2-b*dy[:,0]; dzy=b*dx[:,0]-a*x2
    counts=torch.where(k==0,0,y1-y0)
    # Splitting rows before expanding them bounds temporary storage on tall geometry.
    if len(counts):
        offsets=counts.cumsum(0)
        limits=(torch.searchsorted(offsets,torch.arange(0,int(offsets[-1])+120000,120000),right=True)).tolist()
        for start,end in zip(limits,limits[1:]):
            if start==end: continue
            idx=torch.repeat_interleave(torch.arange(start,end),counts[start:end])
            r=y1[idx]+torch.arange(len(idx))-offsets[idx]+(int(offsets[start-1]) if start else 0)
            ty=r.float()+.5
            cut=ty[:,None]-y[idx]
            step=dy[idx]
            act=(cut>=0)!=(cut>=step)
            inter=x[idx]+cut*(dx[idx]/step)
            xl=(torch.where(act,inter,1.e6).amin(1)-.5).ceil().clamp(0,W).long()
            xr=(torch.where(act,inter,-1.e6).amax(1)-.5).ceil().clamp(0,W).long()
            lens=(xr-xl).clamp(min=0)
            cum=lens.cumsum(0)
            ranges=torch.searchsorted(cum,torch.arange(0,int(cum[-1])+480000,480000),right=True).tolist()
            for j,l in zip(ranges,ranges[1:]):
                if j==l: continue
                rr=torch.repeat_interleave(torch.arange(j,l),lens[j:l])
                xx=xr[rr]+torch.arange(len(rr))-cum[rr]+(int(cum[j-1]) if j else 0)
                ii=idx[rr]; yy=r[rr]
                iz=q[ii,0]+dzx[ii]*(xx.float()+.5-x[ii,0])+dzy[ii]*(yy.float()+.5-y[ii,0])
                packed=((iz*8.e7).long()<<24)+ii
                buf.scatter_reduce_(0,yy*W+xx,packed,reduce='amax',include_self=True)
    depth=torch.full((W*H,),300.)
    out=torch.zeros(W*H,3)
    for offset in range(0,len(buf),240000):
        segment=buf[offset:offset+240000]
        ix=torch.where(segment>0)[0]
        hit=segment[ix]; ix=ix+offset
        if not len(ix):continue
        ii=hit&0xffffff
        iz=(hit>>24).float()/8.e7
        z=iz.reciprocal()
        depth[ix]=z
        X=(ix%W).float()+.5; Y=(ix//W).float()+.5
        sx=X-x[ii,0]; sy=Y-y[ii,0]
        u=(sx*y2[ii]-sy*x2[ii])*k[ii]
        v=(sy*dx[ii,0]-sx*dy[ii,0])*k[ii]
        weights=torch.stack([1-u-v,u,v],1)*q[ii]*z[:,None]
        features=(tri[ii,:,3:]*weights[:,:,None]).sum(1)
        rgb=features[:,:3]
        if static is None:
            pass
        elif static:
            # Sodium-lit lower atmosphere beneath a cyan monsoon sky.
            height=ln.eye+ln.sign*(Y-ln.cy)*z/ln.f
            mist=(.034+.105*torch.exp(-height.clamp(min=0)*.38))[:,None]
            fog=arr((.45,.77,1.12))*mist*2.1
            trans=torch.exp(-((z-4.)*.020).clamp(min=0).pow(1.4))
            rgb=torch.lerp(fog,rgb,trans[:,None])
        else:
            ray=norm(torch.stack(((X-ln.cx)/ln.f,ln.sign*(Y-ln.cy)/ln.f,torch.ones_like(X)),1))
            rgb=bodylight(rgb,features[:,3:6],features[:,6],ray,z,ln,wind_time)
        out[ix]=rgb
    return out.reshape(H,W,3),depth.reshape(H,W)

def cinema(m,lights,R):
    """A curving, two-tiered, Deco marquee and a ribbed ocean-liner tower."""
    box=m.box
    bronze=(.32,.133,.039); wine=(.22,.011,.013)
    ochre=(.50,.275,.135); jade=(.03,.14,.15)
    champagne=(2.05,.894,.256)
    # Brick behind the canopy and entrance.
    box(11.,5.,17.5,8.6,10.,14.,(.16,.157,.161))
    box(8.6,6.6,15.,4.,4.,7.,(.26,.219,.166))
    for j in range(17):
        x=6.65+.38*j
        box(x,6.7,10.42,.14,5.9,.27,ochre)
        box(x,6.7,10.265,.026,5.9,.025,GOLD)
    for j in range(18):
        z=11.+.742*j
        box(6.58,6.97,z,.09,5.9,.61,(.036,.056,.07))
        for y in (5.62,7.47,9.16):
            if R.random()<.45:
                box(6.51,y,z,.05,1.3,.54,mul(champagne,R.uniform(.16,.83)))
            box(6.49,y-.42,z,.015,.055,.61,DARK)
        box(6.48,6.96,z-.34,.23,6.2,.14,(.41,.313,.204))
        box(6.35,6.95,z-.34,.04,6.2,.028,(.89,.45,.128))
    for y in [4.5,4.68,6.42,8.28,10.,10.16]:
        box(6.51,y,17.47,.51,.11,14.28,ochre)
        box(6.23,y-.026,17.47,.07,.026,14.34,champagne)
    # Graduated flutes rise behind the curved tip of the canopy.
    for j in range(-5,6):
        z=14.5+.235*j
        x=5.78+.106*abs(j)
        height=12.-.53*abs(j)
        box(x+.18,height/2,z,.66,height,.232,wine)
        box(x-.18,height/2+1.,z,.09,height-2.,.149,bronze)
        box(x-.23,height/2+1.,z,.025,height-2.2,.078,
            (3.4,.75,.138) if j%2 else (4.8,1.93,.42))
    # Warm glass foyer behind the pillars. Faceted bronze frames.
    box(6.58,1.57,17.15,.13,3.1,13.5,(.36,.12,.022))
    for j in range(19):
        z=10.71+j*.715
        c=mul((1.65,.478,.080),R.uniform(.60,1.49))
        for y,h,x,col in ((1.45,1.68,6.46,c),(2.61,.55,6.455,mul(champagne,.97))):
            m.quad((x,y-h*.5,z-.31),(x,y-h*.5,z+.31),(x,y+h*.5,z+.31),(x,y+h*.5,z-.31),
                   col,cols=[mul(col,.30),mul(col,.43),mul(col,1.65),col])
        for y in (.62,1.06,2.31,2.39,2.9):
            box(6.42,y,z,.045,.041,.71,bronze)
        box(6.415,1.58,z-.352,.07,2.64,.081,(.24,.056,.012))
        box(6.392,1.65,z-.33,.065,2.53,.021,GOLD)
        if j%3:
            box(6.30,1.18,z+.24,.05,.36,.029,bronze)
            box(6.267,1.19,z+.24,.014,.34,.01,GOLD)
        else:
            # Frames of amber fluted privacy glass.
            for k in range(5):
                box(6.38,1.45,z-.25+k*.125,.028,1.7,.028,GOLD)
    for j in range(4):
        x=4.03+j*.28
        box((x+6.56)*.5,.166+j*.073,16.47,6.56-x,.10,13.53,
            mul((.25,.137,.095),.75+.16*j))
        box(x,.203+j*.073,16.46,.049,.024,13.54,(.8,.37,.098))
    # Columns with polished brass capitals and milk-glass wall lights.
    for z in [10.66,13.04,17.53,20.,22.84]:
        x=5.23
        m.rod((x,.38,z),(x,3.2,z),.246,wine,18)
        for y,r,h,c in [(.59,.298,.38,bronze),(.81,.286,.044,GOLD),(.91,.255,.089,bronze),
                        (2.85,.26,.085,bronze),(2.95,.31,.066,GOLD),(3.048,.36,.106,ochre)]:
            m.rod((x,y-h*.5,z),(x,y+h*.5,z),r,c,18)
        for a in range(0,16):
            xm=x+.25*cos(a*TAU/16); zm=z+.25*sin(a*TAU/16)
            m.rod((xm,.89,zm),(xm,2.91,zm),.015,bronze,4)
        box(4.956,1.95,z,.16,1.6,.25,bronze)
        for k in range(-1,2):
            xx=4.85
            box(xx,1.94,z+.062*k,.088,1.31-abs(k)*.18,.051,(4.97,2.32,.602))
        lights.append((4.78,1.95,z,.048,3.,1.07,.18,-1))
    # Coiffered ceiling with recessed light wells.
    box(5.79,3.16,15.81,2.89,.16,10.16,(.595,.267,.088))
    for j in range(26):
        z=10.93+.395*j
        box(5.65,3.095,z,2.6,.038,.024,COPPER)
        for i in range(5):
            x=4.51+i*.451
            if z<12.56 and x<6.15 and (x-6.15)**2+(z-12.56)**2>1.77**2:continue
            lights.append((x,3.055,z,.045,5.2,2.43,.66,-1))
    # An arclength parameterisation keeps the bulbs continuous around the nose.
    x0=4.12; z0=10.17; r=1.69
    arc0=21.92-z0-r; arc1=arc0+r*pi*.5; total=arc1+4.9
    def point(s,y,out=0.):
        if s<arc0: return (x0-out,y,21.92-s)
        if s>arc1: return (x0+r+s-arc1,y,z0-out)
        a=(s-arc0)/r
        return (x0+r-(r+out)*cos(a),y,z0+r-(r+out)*sin(a))
    steps=round(total/.09)
    def band(lo,hi,a,b,c):
        p=point(0,lo,a); q=point(0,hi,b)
        for j in range(1,steps+1):
            s=j*total/steps
            l=point(s,lo,a); h=point(s,hi,b)
            k=.88+.12*sin(s*1.61)+.16*cos(s*3.23)
            m.quad(p,q,h,l,mul(c,k))
            p,q=l,h
    for lo,hi,a,b,col in [
        (3.069,3.078,-2.14,.135,(.62,.253,.055)),
        (3.078,3.122,.135,.151,champagne),
        (3.122,3.177,.151,.151,wine),
        (3.177,3.202,.15,.15,TUBE),
        (3.202,3.245,.15,.08,bronze),
        (3.245,3.424,.08,.08,(.052,.011,.011)),
        (3.424,3.46,.08,.126,champagne),
        (3.46,3.48,.126,.0,COPPER),
        (3.48,3.881,0.,0.,(.37,.016,.018)),
        (3.881,3.905,0.,.112,(2.3,.51,.096)),
        (3.905,4.08,.112,.112,(.088,.016,.005)),
        (4.08,4.13,.112,.153,GOLD),
        (4.13,4.171,.153,.153,TUBE),
        (4.171,4.245,.153,.11,wine),
        (4.245,4.274,.11,.11,TUBE),
        (4.274,4.318,.11,.2,COPPER),
        (4.318,4.373,.2,.2,(2.15,.802,.10)),
        (4.373,4.381,.2,-2.,IRON)]: band(lo,hi,a,b,col)
    for j in range(int(total/.163)):
        s=(j+.5)*.163
        for y,d in [(3.334,.108),(3.987,.14)]:
            p=point(s,y,d)
            lights.append((*p,.056,10.4,5.38,1.53,j/10.+(.257 if y>3.6 else 0.)))
    # Overlapping brass palm fans on red lacquer; lit pearls set into the brass.
    count=round(total/.837)
    for j in range(count):
        s=(j+.5)*total/count
        root=point(s,3.485,.031)
        for k in range(-6,7):
            a=k*.221
            def tip(ang,r=1.):return point(s+r*sin(ang)*.419,3.488+r*cos(ang)*.386,.026)
            m.tri(root,tip(a-.107),tip(a+.107),GOLD if k%2 else bronze)
            m.rod(root,tip(a-.1),.009,champagne,4)
        lights.append((*point(s,3.54,.086),.038,3.54,1.36,.36,-1))
    # Stepped sunburst crest on the bend, projecting above the roof.
    s0=arc0+1.089
    for i in range(-8,9):
        s=s0+.127*i
        h=4.66+.56*(1.-abs(i)/9.)
        p0=point(s,4.35,.14);p1=point(s,h,.14)
        m.rod(p0,p1,.087,wine,7)
        m.rod(point(s,4.33,.242),point(s,h-.02,.242),.032,champagne,6)
    for r,c,d in [(.789,bronze,.286),(.74,wine,.318),(.64,GOLD,.349),(.56,wine,.381)]:
        cen=point(s0,4.28,d)
        for i in range(36):
            def edge(k): return point(s0+r*cos(pi*k/36),4.28+r*sin(pi*k/36),d)
            m.tri(cen,edge(i),edge(i+1),c)
    for i in range(17):
        s=s0+.679*cos(pi*i/16); y=4.28+.679*sin(pi*i/16)
        lights.append((*point(s,y,.43),.042,8.,4.1,1.3,-1))
    for j in range(13):
        a=pi*(j+.5)/13
        def leaf(k,r=.549):return point(s0+r*cos(k),4.28+r*sin(k),.41)
        m.tri(point(s0,4.285,.41),leaf(a-.074),leaf(a+.074),champagne)

def buildings(m,lights,R):
    """Layers of cracked stone, balcony rails, shutters and the last light in the flats."""
    box=m.box
    shades=[(.083,.135,.17),(.134,.15,.17),(.123,.151,.152),(.041,.095,.129),(.117,.131,.165)]
    for side in (-1,1):
        z=2. if side<0 else 22.66
        while z<92:
            w=R.uniform(5.1,8.2)
            x=R.uniform(4.85,6.22)
            levels=R.choice([2,3,3,4,5]) if z<36 else R.randint(2,8)
            h=2.91*levels+.22
            wall=R.choice(shades)
            box(side*(x+3),h*.5,z+w*.5,6.,h,w,wall)
            for k in range(levels):
                y=.024+k*2.91
                box(side*(x-.175),y+2.87,z+w*.5,.53,.211,w+.09,wall)
                box(side*(x-.088),y+2.66,z+w*.5,.265,.129,w+.042,mul(wall,.48))
                if k==0:continue
                for i in range(4):
                    zz=z+w*(i+.5)/4
                    color=R.choice([(.021,.051,.068),(.044,.08,.122),DARK,
                                    (.27,.188,.104),(.013,.038,.058),(.68,.316,.092)])
                    if R.random()<.084:color=(1.69,.615,.156)
                    box(side*(x-.06),y+1.59,zz,.14,2.,1.02,mul(wall,.42))
                    box(side*(x-.137),y+1.59,zz,.023,1.76,.817,color)
                    box(side*(x-.159),y+1.59,zz,.023,1.76,.072,DARK)
                    box(side*(x-.159),y+1.86,zz,.023,.063,.817,DARK)
                    if z<36 and R.random()<.63:
                        for p in (-.507,.507):
                            box(side*(x-.26),y+1.56,zz+p,.33,1.81,.102,INK)
                        for b in range(6):
                            box(side*(x-.19),y+2.104+b*.059,zz,.051,.038,.89,INK)
                if R.random()<.76:
                    box(side*(x-.452),y+.148,z+w*.5,1.,.18,w,wall)
                    for q in (.302,.481,1.032,1.101):
                        box(side*(x-.923),y+q,z+w*.5,.079,.048,w,DARK)
                    for i in range(round(w*6)):
                        box(side*(x-.923),y+.674,z+i/6,.037,.799,.03,INK)
                    for i in range(5):
                        box(side*(x-.921),y+1.486,z+i*w/4,.102,2.83,.094,mul(wall,.71))
                if z<36:
                    for j in range(6):
                        zz=z+R.random()*w
                        box(side*(x-.024),y+2.19,zz,.055,R.random(),.124,mul(wall,.73))
            if z>21:
                box(side*x,h+.64,z+w*.26,1.62,1.28,2.18,INK)
                for k in range(3):
                    zz=z+w*.26
                    box(side*x,h+.14+.421*k,zz,1.65,.066,2.2,DARK)
                m.rod((side*x,h,z),(side*x,h+R.uniform(1.,3.8),z),.041,DARK,5)
                for b in range(3):
                    box(side*x,h+1.68+b*.23,z,.97,.041,.07,INK)
            z+=w+R.uniform(.05,.45)
    # Across the end of the lane.
    for j in range(19):
        x=-24.+j*2.8
        z=R.uniform(64.,102.)
        h=R.uniform(4.,22.)
        box(x,h*.5,z,4.8,h,5.,R.choice(shades))
        for i in range(int(h//2.6)):
            for d in [-.62,.62]:
                box(x+d,1.52+2.6*i,z-2.552,.76,1.52,.18,
                    R.choice([INK,INK,INK,(1.25,.442,.105)]))
    # Dark stone curb, slabs, peeling yellow kerbs and water in the gutter.
    for side in (-1,1):
        x=2.63 if side<0 else 3.72
        for j in range(88):
            z=3+j*.531
            c=R.choice([(.06,.111,.14),(.04,.077,.088),(.065,.094,.105)])
            box(side*(x+1.52),.046,z,3.04,.119,.524,c)
            box(side*(x+.075),.092,z,.172,.142,.524,mul(c,1.43) if j%4 else (.301,.178,.047))
            if j%2==0 and j<36:
                box(side*(x+.052),.167,z,.068,.007,.22,mul(c,2.6))
    # Painted cast-iron bollards under the awning.
    for z in [7.,9.,11.,13.4,15.6,18.22,21.,24.]:
        x=3.97
        for y0,y1,rad,col in [(.132,.29,.131,DARK),(.29,.46,.089,INK),(.46,.517,.082,GOLD),
                              (.517,.76,.077,DARK),(.76,.839,.088,COPPER)]:
            m.rod((x,y0,z),(x,y1,z),rad,col,9)
        m.ball((x,.853,z),.09,(.22,.121,.044),8,4)

def market(m,lights,R):
    box=m.box
    fruits=[(.99,.328,.016),(.95,.133,.014),(.222,.32,.049),(1.18,.624,.071)]
    tarps=[((.39,.019,.022),(.94,.441,.149)),((.009,.145,.188),(.17,.373,.318)),
           ((.37,.114,.033),(.59,.305,.105)),((.075,.205,.246),(.39,.31,.18))]
    for sign in [-1,1]:
        for j in range(7):
            z0=(4.35 if sign<0 else 23.2)+4.62*j
            x0=(2.341 if sign<0 else 3.44)+R.random()*.29
            clr1,clr2=tarps[(j+(0 if sign<0 else 1))%4]
            Y=2.38+R.uniform(-.18,.25)
            box(sign*(x0+1.71),1.31,z0+2.238,.24,2.61,4.42,DARK)
            box(sign*(x0+1.5),2.03,z0+2.238,.18,.194,4.42,(.236,.061,.024))
            for y in range(14):
                box(sign*(x0+1.56),.23+.114*y,z0+2.238,.059,.043,4.414,IRON)
            for zz in [z0+.06,z0+4.478]:
                m.rod((sign*(x0+.15),.12,zz),(sign*(x0+.15),Y+.11,zz),.028,COPPER,5)
                m.rod((sign*(x0-.0),Y,zz),(sign*(x0+2.35),Y+.85,zz),.032,INK,5)
            m.rod((sign*x0,Y-.032,z0),(sign*x0,Y-.032,z0+4.56),.027,DARK,5)
            # Stitched seams, catenary sag and damp folded valance.
            def canvas(i,k,valance=False):
                u=i/80; v=k/5
                ripple=.028*cos(i*1.571)+.009*cos(i*.82)
                y=Y+.78*v-.104*sin(pi*v)-.138*sin(pi*u)+ripple
                x=x0+2.51*v+.024*sin(i*.58)*sin(v*pi)
                if valance:
                    x-=.021*sin(i*1.571)+.018
                    y-=.19+.064*abs(sin(i*pi/4))+.013*sin(i)
                return sign*x,y,z0+u*4.55
            for i in range(80):
                c=clr1 if i//4%2==0 or j%2 and i%8 else clr2
                damp=.53+.18*sin(i*pi/2)+R.random()*.135
                for k in range(5):
                    gain=damp+(.691 if i%4==0 else .271)*exp(-k*.5)
                    m.quad(canvas(i,k),canvas(i+1,k),canvas(i+1,k+1),canvas(i,k+1),mul(c,gain))
                m.quad(canvas(i,0),canvas(i+1,0),canvas(i+1,0,True),canvas(i,0,True),mul(c,damp*.88))
                a=canvas(i,0,True); b=canvas(i+1,0,True)
                off=(-sign*.002,.019,0.)
                m.quad(a,b,plus(b,off),plus(a,off),(.78,.399,.117))
                if j<4 and R.random()<.20:
                    lights.append((*a,.008,.57,1.23,1.47,-1))
            for k in range(3):
                z=z0+.71+k*1.48
                x=sign*(x0+.316)
                h=Y-R.uniform(.45,.61)
                m.rod((x,Y,z),(x,h,z),.008,DARK,4)
                m.rod((x,h+.041,z),(x,h-.041,z),.056,DARK,7,.169)
                m.ball((x,h-.071,z),(.054,.08,.054),LAMP,7,4)
                lights.append((x,h-.072,z,.047,7.,4.291,1.34,-1))
            # Hanging marigolds.
            if j%3==0:
                for i in range(26):
                    a=i/25
                    x=sign*(x0+.24)
                    y=Y-.21-.31*abs(sin(2*pi*a))
                    m.ball((x,y,z0+.12+a*4.24),(.044,.071,.074),
                           (.469,.061,.005) if i%4==0 else (.86,.256,.012),5,3)
            for k in range(4):
                x=sign*(x0+.73)
                z=z0+.60+1.104*k
                h=R.uniform(.62,.91)
                box(x,h*.5,z,.85,h,1.06,(.12,.057,.035))
                for i in range(5):
                    box(x-sign*.442,.182+i*(h-.17)/5,z,.064,.075,1.01,mul((.29,.106,.029),R.uniform(.52,1.05)))
                for off in [-.43,.43]:
                    box(x-sign*.46,h*.5,z+off,.04,h,.055,IRON)
                box(x,h-.018,z,.97,.12,1.073,(.53,.174,.061))
                if j<3:
                    c=fruits[(j+k)%4]
                    for ii in range(35 if j==0 else 17):
                        p=R.uniform(-.353,.353); q=R.uniform(-.464,.464)
                        y=h+.24-.56*(q*q+p*p)+R.uniform(-.043,.043)
                        r=R.uniform(.055,.105)
                        m.ball((x+p,y,z+q),(r,r*.94,r),mul(c,R.uniform(.55,1.37)),9 if j==0 else 6,5 if j==0 else 4)
        for j in range(52):
            z=(21. if sign<0 else 24.)+R.random()*23
            lights.append((sign*R.uniform(2.2,4.9),R.uniform(.45,3.18),z,
                           R.uniform(.027,.109),*R.choice([LAMP,TUBE,(.48,1.62,1.68)]),-1))

def tree(m,R,x,y,z,slant):
    col=(.017,.037,.042)
    def stem(a): return (x+slant*(a*a*.75+a*.25),a*y,z+.45*sin(pi*a))
    for i in range(15):
        m.rod(stem(i/15),stem((i+1)/15),.202-i*.005,mul(col,R.uniform(.67,1.62)),7,.175-i*.004)
    X,Y,Z=stem(1.)
    for j in range(17):
        l=R.uniform(1.78,3.94)
        a=j*2.4111; dr=R.uniform(.55,2.18); up=R.uniform(1.35,3.28)
        def leaf(f,offset=0.):
            return X+f*l*cos(a)-offset*sin(a),Y+up*f-(dr+1.41)*f*f,Z+f*l*sin(a)+offset*cos(a)
        c=mul((.019,.053,.048),R.uniform(.36,1.21))
        for i in range(12):
            m.rod(leaf(i/12),leaf((i+1)/12),.038-i*.0021,c,3)
        for i in range(28):
            f=(i+R.uniform(-.22,.22))/28.
            for sign in (-1,1):
                d=(.14+.44*sin(pi*f))*R.uniform(.6,1.12)
                tip=plus(leaf(f+.151,sign*d),(.0,-d*R.uniform(.72,1.52),.0))
                mid=plus(leaf(f+.053,sign*d*.69),(0.,-.28*d,0.))
                end=leaf(f+.057)
                m.quad(leaf(f),mid,tip,end,c)

def cables(m,lights,R):
    segments=[]
    for j,z in enumerate([11.16,20.52,32.05,43.6,58.9]):
        x=-2.556;h=4.073
        m.rod((x,.122,z),(x,h+.81,z),.066,IRON,9,.032)
        for y0,y1,r in [(.19,.53,.144),(.53,.71,.097),(.81,.89,.106),(2.76,2.84,.074),(3.43,3.51,.078)]:
            m.rod((x,y0,z),(x,y1,z),r,DARK,8)
        def arc(a):return (x+.69*(1-cos(a*pi*.5)),h-.632+.692*sin(a*pi*.5),z)
        m.rope([arc(i/14.) for i in range(15)],.042,INK,6)
        x1=x+.9
        m.rod((x+.65,h+.06,z),(x1,h+.06,z),.04,IRON,6)
        m.rod((x1,h+.09,z),(x1,h-.069,z),.11,INK,12,.315)
        m.rod((x1,h-.063,z),(x1,h-.088,z),.314,COPPER,12)
        m.ball((x1,h-.102,z),(.223,.092,.156),LAMP,10,4)
        lights.append((x1,h-.121,z,.125,7.4,3.91,.92,-1))
        for dx in [-.304,.016,.336]:
            m.rod((x-.453,4.66,z),(x+.42,4.66,z),.032,DARK,5)
            m.rod((x+dx,4.52,z),(x+dx,4.82,z),.051,DARK,5)
            if j==0: continue
            segments.append(((x+dx,4.77,z),(x+dx,4.77,[11.16,20.52,32.05,43.6][j-1]),
                             R.uniform(.35,.77),.016))
        for a in range(3 if j==0 else 2):
            segments.append(((x,4.65-a*.13,z),(6.2,5.29-a*.13,z+2.7+a*.43),
                             .91+a*.237,.012 if a else .022))
        if j==0:
            for d in range(4):
                segments.append(((x-.12*d,4.37-d*.054,z),(-4.97,5.57+d*.37,6.63+1.45*d),
                                R.uniform(.53,1.24),.013))
    for u,v,k,r in segments:
        def point(t):return plus(tint(u,v,t),(0.,-4*t*(1-t)*k,0.))
        m.rope([point(i/18.) for i in range(19)],r,DARK,4)
    for a in [(-3.52,5.97,17.3,1.16),(4.72,8.13,24.43,-1.83),(-4.46,8.52,37.7,3.38),
              (5.42,6.47,47.1,-2.62)]:
        tree(m,R,*a)

def background():
    m=Mesh(); lights=[]; R=random.Random(1937)
    buildings(m,lights,R); cinema(m,lights,R); market(m,lights,R); cables(m,lights,R); finishing(m,lights)
    return m.finish(),arr(lights)

def spots(img,depth,ln,dots,t,mode):
    """A filament at subpixel scale should still deliver the right energy."""
    x,y,q=ln.proj(dots)
    r=dots[:,3]*ln.f*q
    phase=dots[:,7]
    r_eff=(r.square()+.20).sqrt()
    H,W=img.shape[:2]
    sel=(x>-16)&(y>-16)&(x<W+16)&(y<H+16)
    if mode=='bulbs':sel&=phase>=0
    if mode=='fixed':sel&=phase<0
    if not sel.any(): return
    r=r[sel]; x=x[sel]; y=y[sel]; q=q[sel]; rad=r_eff[sel]
    c=dots[sel,4:7]
    if mode=='bulbs':
        # Three bright lamps pass a low filament pedestal at each step of the chase.
        power=(.006+.994*(.5+.5*torch.cos((phase[sel]-1.31*t)*TAU))**2.46)
        c=c*power[:,None]
    c=c*(r/rad).square()[:,None]
    for a,b in [(0.,1.4),(1.4,4.),(4.,10.),(10.,31.)]:
        s=(r>a)&(r<=b)
        if not s.any():continue
        lim=math.ceil(float(rad[s].max())*1.71)
        delta=torch.arange(-lim,lim+1)
        i=x[s,None,None].long()+delta.view(1,1,-1)
        j=y[s,None,None].long()+delta.view(1,-1,1)
        d=((i+.5-x[s,None,None])**2+(j+.5-y[s,None,None])**2)/rad[s,None,None]**2
        mask=(i>=0)&(i<W)&(j>=0)&(j<H)&(d<2.8)
        ix=(j*W+i)[mask]
        bright=(.84*sat(1.29-1.11*d)+.16*torch.exp(-d*1.27))[mask]
        hit=(q[s,None,None].expand_as(mask)[mask].reciprocal()-.22)<depth.view(-1)[ix]
        col=c[s,None,None,:].expand(*mask.shape,3)[mask]*bright[:,None]
        img.view(-1,3).index_add_(0,ix[hit],col[hit])

def staticpass(tri,lights,ln):
    img,depth=raster(tri,ln,True)
    for j in range(0,ln.h,128):
        v=(ln.cy-torch.arange(j,min(j+128,ln.h))-.5)/ln.f*(-ln.sign)
        u=(torch.arange(ln.w)+.5-ln.cx)/ln.f
        x=u[None,:].expand(len(v),-1);y=v[:,None].expand_as(x)
        cloud=torch.zeros_like(x)
        for k in range(6):
            cloud+=tile(rnd((9,14,1),37212+k),.472+x*(.35*2**k),.5+y*(.51*2**k))[...,0]*(.72**k)
        # Last streak of warm rose beneath a slate thunderhead.
        sky=torch.lerp(arr((.73,.731,.805)),arr((.051,.204,.396)),smooth(y[...,None]*2.93))
        sky*=.62+.22*cloud[...,None]
        part=img[j:j+128]
        part.copy_(torch.where((depth[j:j+128]>260.)[...,None],sky,part))
    patina(img,depth,ln)
    spots(img,depth,ln,lights,0.,'fixed')
    base=Lens(ln.W,ln.H,ln.ref)
    rgb=resize(img,base.h,base.w,True).contiguous()
    d=F.interpolate(depth[None,None],size=(base.h,base.w),mode='nearest')[0,0]
    return rgb,d

def bloom(color):
    h,w=color.shape[:2]
    t=color.permute(2,0,1)[None]
    bright=(t-.57).clamp(0,10)
    for size,k in [(480,.147),(240,.138),(120,.147),(60,.151),(30,.128)]:
        dim=min(w,size)
        b=F.adaptive_avg_pool2d(bright,(round(dim*h/w),dim))
        b=F.avg_pool2d(b,5,1,2,count_include_pad=False)
        t.add_(F.interpolate(b,(h,w),mode='bilinear',align_corners=False),alpha=k)
    return t[0].permute(1,2,0)

def print_curve(c):
    h,w=c.shape[:2]
    x=(torch.arange(w)+.5)/w-.5
    y=(torch.arange(h)+.5)/h-.5
    v=(1.149-.822*(x[None,:]**2+y[:,None]**2))
    c=(v[:,:,None]*c*arr((.957,1.014,1.113))-.0078).clamp(min=0.)
    c+=(arr((.002,.008,.014))*torch.exp(-c*5.))
    color=(c/(c+.648))**.568
    return (255.99*color).clamp(0,255).byte()

# Vehicle materials. Split normals distinguish pressed sheet, rubber, polished
# metal, a filament/lens, toughened glass, and the soft cloth of the hood.
ENAMEL=1
CHROME=2
HOT=3
GLASS=4
RUBBER=5
CANVAS=6
SHADE=7
YELLOW=(1.17,.494,.009)
BLACK=(.014,.027,.037)
TYRE=(.016,.023,.027)
ALUMINIUM=(.32,.34,.35)

def molded(m,fn,nu,nv,col,ci=None):
    pts=[]; ns=[]; cs=[]
    for j in range(nv+1):
        p=[];n=[];c=[]
        for i in range(nu+1):
            u=i/nu; v=j/nv
            p.append(fn(u,v))
            dx=minus(fn(u+.0005,v),fn(u-.0005,v))
            dy=minus(fn(u,v+.0005),fn(u,v-.0005))
            n.append(unit(cross(dx,dy)))
            if ci is not None:c.append(ci(u,v))
        pts.append(p);ns.append(n);cs.append(c)
    m.grid(pts,col,ns,cs if ci is not None else None)

def lathe(m,prof,col,center,axis,segments=24):
    """Spin a lathe profile (radius,axial offset) around a wheel, lens or hub."""
    cx,cy,cz=center
    for (r0,t0),(r1,t1) in zip(prof,prof[1:]):
        def fn(u,v):
            a=TAU*u; r=mix(r0,r1,v); t=mix(t0,t1,v)
            if axis=='x':return (cx+t,cy+r*cos(a),cz+r*sin(a))
            return (cx+r*sin(a),cy+r*cos(a),cz+t)
        molded(m,fn,segments,1,col)

def cab_shape(u,v):
    a=(u-.5)*pi
    y=.451+v*.619
    r=.459+.137*v+.031*sin(pi*v)
    z=-.011-.081*v-.065*sin(pi*v)
    return (r*sin(a),y,z+(.407+.066*v)*(1-cos(a))+.022*sin(a)**2)
def pane(u,v):
    a=(u-.5)*pi
    r=.597+.041*v+.013*sin(pi*v)
    z=-.088+.254*v
    return (r*sin(a),1.070+.672*v,z+(.491-.103*v)*(1-cos(a)))
def frontoff(fn,u,v,r):
    a=(u-.5)*pi
    return plus(fn(u,v),(r*sin(a),0.,-r*cos(a)))

def auto_body():
    m=Mesh(True); glass=Mesh(True)
    # Stamped apron. An amber waist band rounds into the side sill.
    m.coat=ENAMEL
    molded(m,cab_shape,28,10,BLACK)
    for lo,hi,c in [(.044,.132,YELLOW),(.144,.156,COPPER),(.928,.947,GOLD),(.95,1.,YELLOW)]:
        molded(m,lambda u,v:frontoff(cab_shape,u,mix(lo,hi,v),.0024),28,1,c)
    def trim(fn,y,r,c,off=.004,span=(0.,1.)):
        m.rope([frontoff(fn,mix(*span,i/28.),y,off) for i in range(29)],r,c,6)
    m.coat=CHROME
    for y,r in [(.021,.018),(.179,.006),(.923,.007)]:
        trim(cab_shape,y,r,STEEL)
    # Continuous tubular crash rail, central dark rubber insert.
    trim(cab_shape,.211,.023,ALUMINIUM,.097)
    for u in (.133,.322,.678,.867):
        m.rod(cab_shape(u,.211),frontoff(cab_shape,u,.211,.099),.016,STEEL,7)
        m.rod(frontoff(cab_shape,u,.12,.101),frontoff(cab_shape,u,.284,.1),.023,IRON,8)
    m.coat=ENAMEL
    for side in [-1,1]:
        def sill(u,v):
            z=.387+u*2.11
            x=(.491+.164*min(1.,u*3.2)+.077*v)*side
            return x,.369+.611*v,z+.043*v
        molded(m,sill,16,3,BLACK)
        molded(m,lambda u,v:plus(sill(u,.127+.073*v),(.004*side,0.,0.)),16,1,YELLOW)
        # Open passenger cutaway in the upper half of the sill.
        m.box(.598*side,.779,1.403,.093,.493,1.331,BLACK)
        m.box(.667*side,.405,1.426,.056,.084,1.712,IRON)
        m.coat=CHROME
        m.rod((.658*side,.402,.43),(.722*side,.402,2.485),.019,STEEL,9)
        m.coat=ENAMEL
        m.box(.703*side,.32,1.14,.164,.074,1.204,BLACK)
        m.coat=CHROME
        m.rod((.78*side,.342,.541),(.78*side,.342,1.749),.013,STEEL,7)
        m.coat=ENAMEL
        # Pressed reinforcing flutes, chromed fasteners and a rubber kick strip.
        for v in [.258,.304,.75,.786]:
            pts=[plus(sill(.061+.794*i/16.,v),(.006*side,0.,0.)) for i in range(17)]
            m.rope(pts,.0076,BLACK,6)
        for u in [.046,.242,.333,.671,.847]:
            m.coat=CHROME
            for v in (.206,.818):
                m.ball(plus(sill(u,v),(.009*side,0.,0.)),.0096,STEEL,6,4)
        m.coat=RUBBER
        for u in (.333,.671):
            m.rod(plus(sill(u,.03),(.009*side,0.,0.)),plus(sill(u,.963),(.009*side,0.,0.)),.011,DARK,6)
        m.coat=CHROME
        for u in (.389,.613):
            m.rod(plus(sill(u,.837),(.0,0.,0.)),plus(sill(u,.837),(.047*side,0.,0.)),.011,STEEL,6)
        m.rod(plus(sill(.389,.837),(.047*side,0.,0.)),plus(sill(.613,.837),(.047*side,0.,0.)),.012,STEEL,7)
        m.coat=ENAMEL
    # Floor, passenger compartment and backrest.
    m.coat=SHADE
    m.box(0.,.402,1.32,1.271,.145,2.14,DARK)
    m.box(0.,.61,1.854,1.303,.349,.932,IRON)
    m.box(0.,.769,1.79,1.235,.17,.639,(.121,.064,.044))
    m.box(0.,1.067,2.112,1.22,.536,.125,(.159,.068,.03))
    for j in range(-5,6):
        m.box(.109*j,1.073,2.04,.087,.479,.068,(.193,.081,.041))
    m.box(.0,1.257,2.322,1.318,.953,.057,BLACK)
    m.box(.0,.751,2.346,1.36,.729,.181,BLACK)
    for side in [-1.,1.]:
        x=.634*side
        m.coat=CHROME
        for z in [.584,1.261,2.066]:
            m.rod((x,.701,z),(x,1.799,z+.071),.0235,ALUMINIUM,8)
        m.coat=RUBBER
        m.rod((x,1.321,.613),(x,1.431,.626),.031,TYRE,8)
        m.coat=ENAMEL
        m.box(.677*side,.81,2.104,.133,.654,.591,BLACK)
        m.box(.71*side,.963,2.12,.077,.081,.553,YELLOW)
        # Skirt and lip over the rear wheel.
        def guard(u,v):
            a=mix(-1.487,1.484,u)
            return side*(.532+v*.232),.249+.336*cos(a)+.03*sin(v*pi),1.982+.358*sin(a)
        molded(m,guard,23,4,BLACK)
        m.coat=CHROME
        m.rope([guard(i/19,1.) for i in range(20)],.012,STEEL,5)
        # Roof rigging, rolled black vinyl curtains and brass fasteners.
        m.coat=CANVAS
        m.rod((side*.672,1.677,.622),(side*.672,1.677,2.08),.068,BLACK,12)
        for z in [.73,1.237,1.823,1.99]:
            m.rod((side*.673,1.675,z),(side*.673,1.675,z+.044),.071,(.121,.084,.049),10)
        def sidecurtain(u,v):
            return (side*(.674+.026*sin(u*31.+v*2.)+.018*v),.973+.817*v,1.978+.406*u+.042*cos(v*3.+u*2.))
        molded(m,sidecurtain,22,6,BLACK)
    # Rounded hood with tension lines and a rain gutter.
    def lid(u,v):
        a=mix(-pi*.5,pi*.5,u)
        z=mix(.087,2.435,v)
        # The roof in plan is rounded as well as in elevation.
        x=.702*sin(a)*(.927+.073*sin(pi*v))
        z+=.282*(sin(a)**2)*cos(pi*v)
        edge=abs(2*v-1)
        y=1.775+.194*cos(a)+.043*sin(pi*v)-.122*edge**7
        y+=.008*sin(v*10*pi)*cos(a)**2
        return (x,y,z)
    m.coat=CANVAS
    molded(m,lid,30,23,YELLOW)
    def brow(u,v):
        x,y,z=lid(u,0.)
        a=(u-.5)*pi
        return x,y-.117*v-.016*sin(16*a)*v,z-.027*sin(pi*v)
    molded(m,brow,48,5,YELLOW)
    for u in (0.,1.):
        m.rope([lid(u,j/25.) for j in range(26)],.026,YELLOW,7)
        m.rope([plus(lid(u,j/25.),(0.,-.049,0.)) for j in range(26)],.019,BLACK,6)
    for v in [.176,.379,.624,.861]:
        m.rope([plus(lid(i/24.,v),(0.,.003,0.)) for i in range(25)],.007,(.62,.245,.004),5)
    m.coat=RUBBER
    m.rope([brow(i/48,1.) for i in range(49)],.014,BLACK,6)
    # Sweep of glass. The rolled steel bead catches the street lamps.
    glass.coat=GLASS
    molded(glass,pane,34,6,(.081,.147,.136),lambda u,v:(u,v,0.))
    m.coat=RUBBER
    for u in (0.,1.,.186,.814):
        m.rod(pane(u,0.),pane(u,1.),.023 if u in [0.,1.] else .014,BLACK,8)
    for y in (0.,.983):
        trim(pane,y,.027,BLACK,.006)
        m.coat=CHROME
        trim(pane,y+.006,.008,STEEL,.031)
        m.coat=RUBBER
    m.coat=ENAMEL
    for u in (.009,.991):
        m.rod(pane(u,-.04),pane(u,1.05),.033,YELLOW,9)
    for side in (-1,1):
        m.coat=CHROME
        a=side*.54
        m.rope([(a,1.14,.213),(.723*side,1.217,.181),(.799*side,1.349,.081)],.014,STEEL,8)
        m.coat=RUBBER
        m.ball((.798*side,1.414,.083),(.089,.116,.063),BLACK,12,7)
        m.coat=CHROME
        m.ball((.798*side,1.414,.079),(.09,.117,.039),ALUMINIUM,12,7)
        m.coat=ENAMEL
        m.ball((.798*side,1.414,.058),(.088,.115,.051),BLACK,12,7)
        # Amber side indicator integrated into a sculpted return.
        x=.405*side
        m.ball((x,.889,.052),(.109,.082,.105),BLACK,12,7)
        m.coat=CHROME
        m.ball((x,.902,.005),(.082,.059,.06),ALUMINIUM,10,6)
        m.coat=HOT
        m.ball((x,.902,-.015),(.073,.046,.059),(2.35,.365,.014),11,6)
    m.coat=RUBBER
    for u in (.18,.82):
        m.rod(pane(u,0.),pane(u,.977),.015,BLACK,8)
    # Lensed headlamp and grille.
    center=(.0,.777,-.121)
    m.coat=ENAMEL
    lathe(m,[(.217,.062),(.204,.018),(.161,-.078),(.134,-.103)],BLACK,center,'z',36)
    m.coat=CHROME
    lathe(m,[(.162,-.066),(.161,-.077),(.145,-.111),(.125,-.116),(.114,-.102)],STEEL,center,'z',36)
    m.coat=HOT
    lathe(m,[(.122,-.105),(.103,-.118),(.06,-.126),(.0,-.129)],(15.,10.25,4.47),center,'z',36)
    m.coat=CHROME
    for j in range(3):
        trim(cab_shape,.764+.047*j,.0069,STEEL,.025,(.408+.011*j,.592-.011*j))
    for side in [-1.,1.]:
        mid=.5+.178*side
        m.coat=RUBBER
        for i in range(6):
            v=.345+i*.041
            trim(cab_shape,v,.008,DARK,.009,(mid-.046,mid+.046))
        m.coat=CHROME
        for v in (.286,.614):
            for u in (mid-.047,mid+.047):
                m.ball(frontoff(cab_shape,u,v,.008),.009,STEEL,6,4)
        m.rope([frontoff(cab_shape,.5+.289*side,v*.171+.245,.009) for v in range(5)],.007,STEEL,6)
    # Marigold toran under the windscreen.
    for j in range(35):
        u=.221+.558*j/34.
        r=.030+.009*sin(j*.678)**2
        y=.954-.093*abs(sin(j*pi*2./34))
        m.coat=0
        m.ball(frontoff(cab_shape,u,y,.039),r,COPPER if j%5==0 else (1.35,.317,.004),6,4)
    # Slim vertical fork, yellow pinstriping and the curved mudguard.
    for side in [-1,1]:
        m.coat=CHROME
        m.rod((.093*side,.196,0.),(.093*side,.615,.147),.029,STEEL,8)
        m.coat=RUBBER
        m.rod((.093*side,.321,.039),(.093*side,.473,.093),.034,BLACK,8)
    def mud(u,v):
        a=-1.344+2.719*v
        r=.261+.031*sin(pi*u)
        return (.134*(2*u-1),.215+r*cos(a),-.011+r*sin(a))
    m.coat=ENAMEL
    molded(m,mud,9,24,BLACK)
    for u in (0.,1.):
        m.rope([mud(u,i/24.) for i in range(25)],.01,YELLOW,6)
    m.coat=CHROME
    m.rope([mud(i/12.,.038) for i in range(13)],.008,STEEL,6)
    # Seat, controls and a driver with bent elbows and hands on the bars.
    m.coat=SHADE
    m.box(0.,.586,.949,.477,.297,.462,BLACK)
    m.box(0.,.816,1.061,.393,.374,.105,(.264,.147,.068))
    m.rod((0.,.597,.326),(0.,1.12,.341),.052,INK,9)
    m.rod((-.367,1.116,.361),(.367,1.116,.361),.028,IRON,9)
    skin=(.53,.211,.081); hair=(.025,.019,.021); cloth=(.633,.501,.321)
    m.ball((0.,1.169,.821),(.219,.352,.15),cloth,14,9)
    m.ball((0.,1.343,.796),(.252,.094,.134),cloth,12,6)
    m.rod((.0,1.36,.779),(.0,1.525,.742),.079,skin,10)
    m.ball((0.,1.551,.702),(.121,.167,.118),skin,16,9)
    m.ball((0.,1.651,.725),(.137,.082,.141),hair,14,7)
    m.ball((0.,1.52,.589),(.029,.044,.024),skin,8,5)
    m.ball((0.,1.484,.596),(.061,.011,.012),hair,9,4)
    for side in [-1,1]:
        m.ball((.051*side,1.571,.591),(.029,.006,.011),hair,7,4)
        m.ball((.051*side,1.543,.593),(.014,.007,.007),DARK,7,4)
        m.ball((.122*side,1.548,.706),(.021,.042,.025),skin,6,4)
        shoulder=(.194*side,1.319,.781)
        elbow=(.296*side,1.085,.712)
        hand=(.296*side,1.119,.367)
        m.ball(shoulder,.066,cloth,9,5)
        m.rod(shoulder,elbow,.071,cloth,8,.056)
        m.ball(elbow,.057,skin,9,5)
        m.rod(elbow,hand,.055,skin,8,.036)
        m.ball(hand,(.058,.044,.046),skin,9,5)
        knee=(.226*side,.755,.517)
        m.rod((.122*side,.771,.854),knee,.112,INK,9,.093)
        m.rod(knee,(.222*side,.46,.626),.087,INK,9,.058)
    # Hanging tassel and rear-view mirror.
    m.coat=RUBBER
    m.rod((0.,1.719,.222),(0.,1.66,.243),.01,BLACK,6)
    m.box(0.,1.635,.245,.184,.05,.041,BLACK)
    m.rod((-.072,1.633,.229),(-.072,1.451,.24),.006,YELLOW,5)
    m.rod((-.072,1.48,.233),(-.072,1.407,.24),.012,VERMILION,8,.029)
    return m.finish(),glass.finish()

def tire():
    m=Mesh(True); center=(0.,0.,0.)
    m.coat=RUBBER
    lathe(m,[(.112,-.045),(.156,-.069),(.202,-.064),(.219,-.039),(.223,.0),
             (.219,.039),(.202,.064),(.156,.069),(.112,.045)],TYRE,center,'x',30)
    for i in range(31):
        a=i*TAU/31
        for side in [-1,1]:
            def p(b,x,r):return (side*x,cos(b)*r,sin(b)*r)
            m.quad(p(a,0.,.225),p(a+.034,.0,.225),p(a+.119,.048,.219),p(a+.079,.048,.219),DARK)
    for side in [-1,1]:
        m.coat=CHROME
        lathe(m,[(.128,.047*side),(.124,.061*side),(.111,.062*side),(.104,.03*side),
                 (.057,.047*side),(.053,.062*side),(.0,.061*side)],STEEL,center,'x',24)
        for i in range(5):
            a=i*TAU/5
            m.ball((.049*side,.077*cos(a),.077*sin(a)),.012,ALUMINIUM,5,3)
    return m.finish()

def bodylight(rgb,n,material,ray,z,ln,wind_time=None):
    """Wet clear coat lit by a blue sky, linear shop lights and the cinema facade."""
    n=norm(n)
    n=torch.where((n*ray).sum(1,True)>0.,-n,n)
    eye=-(ray*n).sum(1).clamp(-1.,0.)
    refl=ray+2*n*eye[:,None]
    a,b,c=refl.unbind(1)
    nx,ny,nz=n.unbind(1)
    f0=(1-eye)**4
    side=sat(.67*nx+.76*ny-.12*nz)
    side2=sat(-.88*nx+.41*ny-.26*nz)
    gold=sat((z-4.5)*.178)*sat((24.-z)*.125)
    lighting=(arr((.254,.414,.585))*(.76+.71*ny[:,None])+
              arr((1.1,.496,.134))*(side*(.54+gold*.59))[:,None]+
              arr((.92,.593,.283))*side2[:,None]*.47)
    sky=arr((.23,.53,.809))*sat(.31+b*.95)[:,None]
    goldfac=sat((a-.013)*2.3)
    ri=sat(1.-(b-.39).abs()*3.24)*goldfac
    # Bright arrays and intermittent bands reflected across the wet panels.
    w=(b+.13*c)*38.+2.1*a
    rows=(.5+.5*torch.cos(w))**7
    windows=sat(.34+torch.sin(16*c+.017*z)*.55+torch.cos(29*c)*.37)
    cinema=(ri*(.32+rows*3.63+windows*.87)+sat(1.-b.abs()*2.49)*goldfac*windows)*(.599+gold*.82)
    shop=sat(-a)*sat(1.-(b-.31).abs()*3.21)*(.3+.73*windows+.52*rows)
    pearl=sat(.17*a+.68*b-.713*c)**160
    env=sky+arr((2.2,.829,.157))*cinema[:,None]+arr((1.67,.86,.321))*shop[:,None]
    env+=arr((3.67,3.21,2.63))*pearl[:,None]
    mat=material.round().long()
    strength=arr((.006,.047,.66,0.,.122,.009,.016,.001))[mat]
    grazing=arr((.061,.67,.34,0.,.69,.135,.126,.018))[mat]
    diff=torch.where((mat==CHROME)[:,None],rgb*.16,rgb)*lighting
    diff=torch.where((mat==SHADE)[:,None],diff*.319,diff)
    lit=diff+(strength+f0*grazing)[:,None]*env
    lit=torch.where((mat==HOT)[:,None],rgb,lit)
    # Rain-darkened open compartment or wet windshield reflection.
    if wind_time is not None:
        # Toughened glass beads in its own UV space. Time since the last wiper
        # sweep is the lesser distance to the two roots of the crank angle.
        u,v=rgb[:,0],rgb[:,1]
        x=(u-.493)/.584; y=(v-.053)/1.434
        radius=torch.sqrt(x*x+y*y)
        angle=torch.atan2(x,y)
        phi=wind_time*5.16-.73
        theta=((angle-.21)/.75)
        alpha=theta.clamp(-1.,1.).asin()
        elapsed=torch.minimum((phi-alpha)%TAU,(phi+alpha-pi)%TAU)
        wetness=torch.where((theta.abs()<=1.)&(radius<.59)&(radius>.09),sat(.23*elapsed),1.)
        glints=torch.zeros_like(u)
        for scale in [63.,137.]:
            sx=u*scale; sy=(v+.021*wind_time)*scale*.399
            ix=sx.floor().long(); iy=sy.floor().long()
            h=(ix*15485863+iy*472882049+4718551)
            h=((h^(h>>13))*9781)%16777213
            p=(h%256)/256.; q=((h//256)%256)/256.; r=((h//65536)%256)/256.
            dx=(sx-ix-.22-.587*p)/(.046+.201*r*r)
            dy=(sy-iy-.238-.541*q)/(.066+.22*r*r)
            bead=sat((1.-dx*dx-dy*dy)*3.71)
            sparkle=sat(.33-.749*dy+.316*dx)**3.5
            glints+=(.091+.92*sparkle)*bead*sat((wetness+.21-r*.78)*4.3)
        wipe_rim=torch.exp(-((radius-.588)*229.)**2)*sat((1.051-theta.abs())*21.)
        lit=env*(.046+f0*.359)[:,None]+arr((.007,.017,.019))
        lit+=arr((.63,.84,.929))*(.92*glints+.072*wipe_rim)[:,None]
    haze=torch.exp(-((z-5.)*.021).clamp(min=0).pow(1.38))
    return torch.lerp(arr((.086,.158,.211)),lit,haze[:,None])

def wiper(t):
    m=Mesh(True); m.coat=RUBBER
    a=.75*sin(t*5.16-.73)+.21
    def p(r):return frontoff(pane,.493+sin(a)*r*.584,.053+cos(a)*r*1.434,.023)
    m.rod(p(0.),p(.333),.0084,BLACK,6)
    m.rope([p(.102+.485*i/8) for i in range(9)],.011,BLACK,5)
    m.coat=CHROME
    m.ball(p(0.),.021,STEEL,6,4)
    return m.finish()

def auto_pos(t):
    dt=t-4.
    z=5.74-4.76*dt+.047*dt*dt-.279*max(dt-.35,0.)**2
    x=-.564+.171*(z-5.74)-.153*math.log1p(exp((z-7.)*.95))
    x+=.044*sin(.32*z)
    slope=.171-.14535/(1.+exp(-(z-7.)*.95))+.014*cos(.32*z)
    return x,z,atan2(slope,1.)
def car_mesh(t,body,glass,wheel):
    x,z,yaw=auto_pos(t)
    dt=max(0.,t-4.)
    impact=exp(-4.*dt)*sin(18.*dt)
    rise=.008*sin(12.65*t)+.005*cos(18.8*t)-.042*impact
    roll=.011*sin(8.1*t)+.006*sin(4.24*t)+.024*impact
    pitch=.004*cos(10.4*t)+.018*impact
    ct,st=cos(yaw),sin(yaw)
    X=arr([[ct,0.,-st],[0.,1.,0.],[st,0.,ct]])
    offset=arr([x,0.,z])
    tilt=arr([[cos(roll),sin(roll),0.],[-sin(roll),cos(roll),0.],[0.,0.,1.]])
    tilt=tilt@arr([[1.,0.,0.],[0.,cos(pitch),-sin(pitch)],[0.,sin(pitch),cos(pitch)]])
    tr=tilt@X
    def world(obj):
        res=obj.clone()
        res[:,:,:3]=obj[:,:,:3]@tr+offset+arr([0.,rise,0.])
        res[:,:,6:9]=obj[:,:,6:9]@tr
        return res
    spin=(z-5.74)/.223
    rot=arr([[1.,0.,0.],[0.,cos(spin),sin(spin)],[0.,-sin(spin),cos(spin)]])@X
    components=[world(body),world(wiper(t))]
    for p in [[.0,.224,0.],[-.611,.224,1.982],[.611,.224,1.982]]:
        a=wheel.clone()
        a[:,:,:3]=wheel[:,:,:3]@rot+offset+arr(p)@X
        a[:,:,6:9]=wheel[:,:,6:9]@rot
        components.append(a)
    lamp=arr([.0,.777,-.25])@tr+offset+arr([0.,rise,0.])
    whole=torch.cat(components)
    window=world(glass)
    for comp in (whole,window):
        comp[:,:,0]=x+(comp[:,:,0]-x)*1.065
    return whole,window,lamp

def draw_auto(img,depth,ln,tri,pane,final,time):
    if tri is None:return
    x,y,z=ln.proj(tri)
    vis=(x>=-5)&(x<ln.w+5)&(y>=-5)&(y<ln.h+5)&(z<8)
    if not vis.any():return
    reserve=round(ln.w*.019) if time>4.3 else 5
    l=max(0,int(x[vis].min())-reserve); r=min(ln.w,int(x[vis].max())+reserve)
    t=max(0,int(y[vis].min())-reserve); b=min(ln.h,int(y[vis].max())+reserve)
    if x.min()<0:l=0
    if x.max()>ln.w:r=ln.w
    if y.min()<0:t=0
    if y.max()>ln.h:b=ln.h
    w=r-l; h=b-t
    if min(h,w)<1:return
    ss=3. if w<235 else (2. if w*h<445000 else (1.35 if final else 1.))
    if ln.ref:ss=max(1.,ss-1.)
    hi=Lens(ln.W,ln.H,ln.ref,ss).rect(l*ss,t*ss,r*ss,b*ss)
    hi.w=round(hi.w);hi.h=round(hi.h)
    image,d=raster(tri,hi)
    gl,gd=raster(pane,hi,wind_time=time)
    glassmask=gd<d
    image=torch.where(glassmask[:,:,None],image*arr((.819,.868,.849))+gl,image)
    m=(d<270.)[:,:,None].float()
    alpha=resize(m,h,w,True).clamp(0.,1.)
    col=resize(image*m,h,w,True)
    dv=F.interpolate(d[None,None],size=(h,w),mode='nearest')[0,0]
    # Exposure blur on the passing vehicle. Use its own Z buffer to project
    # motion and accumulate premultiplied radiance into a padded rectangle.
    if time>=4.04 and not ln.ref and min(h,w)>8:
        x0,z0,_=auto_pos(time-.01)
        x1,z1,_=auto_pos(time+.01)
        u=torch.arange(w)[None,:]+.5; v=torch.arange(h)[:,None]+.5
        z=dv.clamp(max=max(.42,z1+1.18))
        gain=.579*max(.04,min(1.,(time-4.)*1.81))
        dx=gain*((x1-x0)*ln.f-(z1-z0)*(u+l-ln.cx))/z
        dy=-gain*(v+t-ln.cy)*(z1-z0)/z
        col_alpha=torch.cat((col,alpha),2)
        taps=13 if final and time>4.6 else 9
        blend=col_alpha.clone()
        weight=1.
        for j in range(1,taps//2+1):
            f=j/taps
            k0=1.-1.61*f*f
            weight+=2*k0
            blend+=sample(col_alpha,(u+f*dx)/w,(v+f*dy)/h)*k0
            blend+=sample(col_alpha,(u-f*dx)/w,(v-f*dy)/h)*k0
        blend/=weight
        col=blend[:,:,:3]; alpha=blend[:,:,3:]
    target=img[t:b,l:r]
    target.mul_(1.-alpha).add_(col)
    depth[t:b,l:r]=torch.minimum(dv,depth[t:b,l:r])


def field(H,W,seed,ch=1):
    """A seamless wet microtexture built from independent octave bands."""
    img=torch.zeros(H,W,ch)
    for j,d in enumerate([8,16,32,64,128,256,512]):
        f=rnd((d,d,ch),seed+31*j)-.5
        periodic=F.pad(f.permute(2,0,1)[None],(1,1,1,1),mode='circular')
        x=(torch.arange(W)+.5)/W
        y=(torch.arange(H)+.5)/H
        g=torch.stack(torch.meshgrid(y,x,indexing='ij')[::-1],-1)
        img+=(F.grid_sample(periodic,(2*g-1)[None]*(d/(d+2)),mode='bicubic',
            align_corners=False)[0].permute(1,2,0))*(.89**j)
    return img

def tile(im,x,y):
    return sample(im,x.remainder(1.),y.remainder(1.))

def drops(t,seeds):
    """Analytic capillary ripples in a periodic patch of actual water.
    Time is evaluated independently for each family. The third channel is foam.
    """
    n=704
    dest=torch.zeros((n*n,3))
    lifetime=.58
    posx,posz,phase,speed,strength=seeds.T
    f=(phase+t/lifetime).remainder(1.)
    age=f*lifetime
    r=.009+age*(.255+.091*speed)
    amp= (.28+.72*strength)*sat((1.-f)*1.33)**1.62*sat(age*79)
    posx=posx*n; posz=posz*n
    for a,b in [(0.,.057),(.057,.117),(.117,.216)]:
        sel=(r>a)&(r<=b)
        length=math.ceil((b+.022)*n/5.71)
        d=torch.arange(-length,length+1)
        x=posx[sel,None,None]; z=posz[sel,None,None]
        u=x.long()+d[None,None,:]; v=z.long()+d[None,:,None]
        sx=(u+.5-x)*(5.71/n)
        sz=(v+.5-z)*(5.71/n)
        dist=torch.sqrt(sx*sx+sz*sz+.000006)
        rad=r[sel,None,None]
        pulse=dist-rad
        width=.011+rad*.153
        shape=torch.exp(-((pulse+.008)/width)**2)
        disp=(pulse*157.).sin()*shape*amp[sel,None,None]
        g=disp/dist
        splat=torch.stack([g*sx,g*sz,disp.square()],-1)
        dest.index_add_(0,((v%n)*n+(u%n)).reshape(-1),splat.reshape(-1,3))
    return dest.view(n,n,3)

def roadway(ln,rl):
    w,h=ln.w,ln.h
    sy=math.floor(ln.cy)
    xx=(torch.arange(w)+.5)[None].expand(h-sy,-1)
    yy=(torch.arange(sy,h)+.5)[:,None].expand_as(xx)
    u=(xx-ln.cx)/ln.f
    v=((yy-ln.cy)/ln.f).clamp(min=.002)
    Z=(EYE/v).clamp(max=140)
    X=Z*u
    roughmap=field(704,704,2712,4)
    seed=rnd((1188,5),8327)
    broad=tile(roughmap,.233*X+.036*Z,.157*Z-.041*X)
    fine=tile(roughmap,1.770*X+.63*Z,.733*Z-.69*X)
    pebbles=tile(roughmap,7.45*X,4.43*Z)
    n0,n1,pool,stain=broad.unbind(-1)
    n2,n3,rock,gravel=fine.unbind(-1)
    asphalt=sat((pool+.25*rock+.19*stain+.116*gravel+.088*pebbles[:,:,2]-.185)*4.3)
    # A lower centre course traps water. The closest surface breaks into black islands.
    deep=sat(1.-((X+.51)/2.13)**2-((Z-4.93)/2.33)**2)
    asphalt*=1.-deep*.888
    wet=sat(.791+.211*stain-.59*asphalt)
    dropu=(X*.997+Z*.077)/5.71
    dropv=(Z*.997-X*.077)/5.71
    coarseu=(X-.224*Z)*.524; coarsev=(Z+.224*X)*.471
    edges=sat((Z-18.)*.055)
    pebbleness=.154+asphalt*.92
    light=arr((1.,.59,.237))
    fresnel=(.215+.648*(1.-v).clamp(min=0.)**3.2)
    def water(img,dep,ref,t,lamp):
        # Three scales of moving displacement, sampled in world space.
        waves=drops(t,seed)
        r=tile(waves,dropu,dropv)
        r1=tile(waves,coarseu+.153,coarsev+.757)
        swell=tile(roughmap,.209*X+t*.052,.276*Z-t*.041)
        rx,rz,foam=r.unbind(-1)
        sx,sz,bub=r1.unbind(-1)
        ax,az,d,g=swell.unbind(-1)
        foam+=.56*bub
        brake=(.067+.844*sat((v-.036)*4.18).sqrt())
        nx=(rx*.055+sx*.008+n2*.0043+ax*.006+n0*.006+pebbles[:,:,0]*pebbleness*.015)*brake
        nz=(rz*.051+sz*.009+n3*.007+az*.006+n1*.005+pebbles[:,:,1]*pebbleness*.016)*brake
        nx+=.0026*brake*torch.cos(18.7*Z-3.1*t+n0*1.27)
        nz+=.0041*brake*torch.sin(14.9*Z+4.36*t+n1*1.52+.54*X)
        carx,carz,yaw=auto_pos(t)
        foam2=torch.zeros_like(X)
        if t>4.:
            # Dispersive rings at first contact and Kelvin-like wakes from all three tyres.
            dt=t-4.
            ax0,az0,_=auto_pos(4.)
            dx=X-ax0; dz=Z-az0
            dist=(dx**2+dz**2+.008).sqrt()
            ph=dist-dt*2.64
            ring=torch.exp(-((ph+.23)/(.189+dt*.43))**2)*math.exp(-dt*.719)*sat(dt*22.+ph*0.)
            h0=.081*ring*torch.cos(ph*19.4+stain*.91+ph**2*1.43)
            nx+=dx/dist*h0; nz+=dz/dist*h0
            foam2+=ring*sat(.34+gravel*.83+rx*.66)
            path=-.606+.156*(Z-5.74)
            for off,delay,mag in [(0.,0.,1.),(.622,.399,.75),(-.622,.427,.75)]:
                age=dt+(Z-5.74)/4.76-delay
                turn=X-path-off
                axis=turn.abs()
                step=axis-2.42*age
                env=sat(age*15.)*sat((6.15-Z)*3.39)*torch.exp(-age.clamp(min=0.)*1.43)
                wake=torch.exp(-((step+.31)/(.33+.39*age.abs()))**2)*env
                crest=.115*mag*torch.cos(step*17.15+rock*1.63)*wake
                nx+=turn.sign()*crest
                nz-=crest*.53
                foam2+=mag*(wake+.37*env*torch.exp(-axis**2*3.48))*sat(.59+gravel*.74+rz*1.37)
                nx+=foam2*n3*.015; nz+=foam2*n2*.024
        # Reflect the incident ray across the capillary normal. A shallow-angle
        # horizon guard keeps grazing samples in the reflected frustum.
        delta=(v-u*nx-nz)*2.
        ratio=(1.+delta*nz).clamp(.55,1.36).reciprocal()
        du=(u+delta*nx)*ratio
        dv=(-v+delta)*ratio
        px=(ln.cx+ln.f*du-rl.left)/rl.w
        py=(ln.cy+ln.f*dv-rl.top)/rl.h
        # A small conical footprint and anisotropic microfacet blur preserve the
        # long reflections of the lamps, without copying a sharp upside-down city.
        blur=(.0041+.009*asphalt+.009*edges+.004*foam)
        micro=tile(roughmap,1.81*X+.013*t,2.4*Z-.087*t)
        blur+=.005*micro[:,:,0].abs()
        soft=resize(ref,rl.h//3,rl.w//2,True)
        blurrier=resize(soft,rl.h//9,rl.w//5,True)
        rgb=sample(soft,px,py)*.29
        for offset,gain in [(.61,.209),(-.61,.209),(1.76,.131),(-1.76,.131)]:
            rgb+=sample(soft,px+offset*.065*blur,py+offset*blur)*gain
        rgb=torch.lerp(rgb,sample(blurrier,px,py),(.18+.64*sat((.125-v)*10.))[:,:,None])
        # Attenuation at grazing angles and under the vehicle.
        under=Z-carz
        side=X-carx-under*math.tan(yaw)
        shadow=torch.exp(-(side/.89)**4-((under-.907)/1.591)**4)
        touch=torch.exp(-((X-carx)/.392)**2-((Z-carz)/.451)**2)
        final=(rgb*fresnel[...,None])*wet[...,None]
        final+=arr((.018,.036,.051))*sat(.49+gravel[...,None]*.31+pebbles[:,:,3:4]*.31)
        final+=arr((.154,.183,.208))*(foam*.258)[:,:,None]
        final*=((1.-.493*shadow)*(1.-.78*touch))[...,None]
        # A broad specular return from the lamp stretches well past its virtual image.
        lx,ly,lz=lamp.tolist()
        if lz>.33:
            spread=.0126+.082*v+.020*asphalt
            lateral=(u-lx/lz)+.31*nx+.221*nz+.011*gravel
            vert=dv-(EYE+ly)/lz
            spec=torch.exp(-(lateral/spread)**2)/(1.+72.*vert.square())
            beam=torch.exp(-((X-lx+(lz-Z)*.079)/(.461+.16*(lz-Z).abs()))**2)
            front=sat((lz-Z+.32)*3.9)
            irregular=sat(.43+rock*.36+rx*.76+rz*.68+pebbles[:,:,1]*.20+foam*.83)
            spec=spec*front*(.043+irregular*1.245)*wet
            final+=light*(spec*3.25+.061*beam*front*torch.exp(-(lz-Z).abs()*.63))[:,:,None]
        final+=arr((.211,.429,.589))*(.402*foam2)[:,:,None]
        final+=arr((.54,.61,.66))*(.329*foam2**2)[:,:,None]
        mask=Z<dep[sy:]
        # Close-up surface saturation and a blue skylight break between waves.
        final+=arr((.017,.047,.085))*sat(.38-.56*n1+.71*rz)[:,:,None]
        img[sy:]=torch.where(mask[...,None],final,img[sy:])
        dep[sy:]=torch.where(mask,Z,dep[sy:])
    return water

def patina(img,depth,ln):
    """World-anchored grime, rain streaks, cool skylight, and crevice shading."""
    noise=field(512,512,9711,4)
    H,W=depth.shape
    inv=depth.clamp(.7,100).reciprocal()
    occl=torch.zeros_like(inv)
    for d in [.002,.005,.011,.02]:
        k=max(1,int(d*W))
        for axis,sign in [(0,1),(1,-1),(0,-1),(1,1)]:
            delta=torch.roll(inv,shifts=sign*k,dims=axis)-inv
            occl+=sat(delta*356.)*sat(1.-delta*15.)
    for j in range(0,H,144):
        row=img[j:j+144]
        z=depth[j:j+144]
        x=(torch.arange(W)+.5-ln.cx)[None,:]*z/ln.f
        y=ln.eye+ln.sign*(torch.arange(j,j+len(z))+.5-ln.cy)[:,None]*z/ln.f
        # Rain stains and chipped enamel are in world space; scrollwork remains bright.
        stone=tile(noise,(x-.81*z)*.324,(y+.12*z)*.451)
        small=tile(noise,(x-.75*z)*1.87,(y+.18*z)*1.22)
        drip=tile(noise,(x-.83*z)*1.49,(y+.07*z)*.086)
        a,b,c,d=stone.unbind(-1)
        r,s,f,g=small.unbind(-1)
        k=(.126*a+.113*r-.085*b-.076*s+.096*d+.171*drip[:,:,0])
        k-=.311*sat((c-.64)*2.9)*sat(.72+f)
        metallic=sat(row.amax(2)*.763)
        wet=sat(1.02-(y-.113)*3.03)
        damp=.83+(.154*sat(y*.62))-.14*wet
        shadow=(1.-.054*occl[j:j+144]).clamp(.57,1.)
        shade=(1.+k).clamp(.43,1.39)*damp*shadow
        # Shadows beneath cloth at the market. A pool of tungsten at each bare bulb.
        stall=sat((-x-2.26)*4.)*sat(2.75-y)*sat((23.-z)*.47)
        bulbs=(.6+.4*torch.cos((z-5.04)*4.14))**2
        shade*=1.-.37*stall*(1.24-.56*bulbs)
        shade=torch.lerp(shade,torch.ones_like(y),.68*metallic+.16)
        shade=torch.lerp(shade,torch.ones_like(y),sat((z-14.)*.047))
        row*=shade[:,:,None]
        row+=arr((.113,.043,.009))*(stall*bulbs*sat(.483+.59*y)*sat(2.12-y))[:,:,None]
        # Wet paving below the bright canopy and glints on the metalwork.
        theater=sat((x-3.83)*4.)*sat(11.-x)*sat(22.6-z)*sat((z-9.)*.85)
        row+=arr((1.21,.529,.139))*(theater*wet*sat(.41+g*.66)*(.59+.37*torch.cos(z*5.33)))[:,:,None]
        glint=sat((drip[:,:,1]+f-1.10)*3.18)*sat(.26+d)*sat((25.-z)*.133)
        row+=arr((.17,.282,.318))*(glint*(1.-metallic))[:,:,None]

def tracks(img,depth,x,y,z,vx,vy,col):
    """Expose a moving point for part of a frame, with subpixel coverage and depth."""
    H,W=depth.shape
    valid=(z>.07)&(x>-vx.abs()-2)&(x<W+vx.abs()+2)&(y>-vy.abs()-2)&(y<H+vy.abs()+2)
    if not valid.any():return
    x=x[valid]; y=y[valid]; z=z[valid]; vx=vx[valid]; vy=vy[valid]; col=col[valid]
    count=torch.maximum(vx.abs(),vy.abs()).ceil().long().clamp(1,160)
    cum=count.cumsum(0)
    seg=torch.searchsorted(cum,torch.arange(0,int(cum[-1])+180000,180000),right=True).tolist()
    for j,k in zip(seg,seg[1:]):
        if j==k:continue
        ix=torch.repeat_interleave(torch.arange(j,k),count[j:k])
        time=(torch.arange(len(ix))+.5-cum[ix]+(int(cum[j-1]) if j else 0))/count[ix]+.5
        xx=x[ix]+vx[ix]*time-.5; yy=y[ix]+vy[ix]*time-.5
        X=xx.floor().long(); Y=yy.floor().long()
        dx=xx-X; dy=yy-Y
        alpha=1.-time*time*3.2
        ok=(X>=0)&(X<W-1)&(Y>=0)&(Y<H-1)
        loc=(Y*W+X).clamp(0,H*W-1)
        ok&=depth.view(-1)[loc]+.035>=z[ix]
        c=col[ix[ok]]*alpha[ok,None]
        loc=loc[ok]; dx=dx[ok]; dy=dy[ok]
        buf=img.view(-1,3)
        for off,f in [(0,(1.-dx)*(1.-dy)),(1,dx*(1.-dy)),(W,(1.-dx)*dy),(W+1,dx*dy)]:
            buf.index_add_(0,loc+off,c*f[:,None])

def rainfield(ln):
    w,h=ln.w,ln.h
    spray=rnd((17355,8),73141)
    splash=rnd((1861,7),17472)
    runoff=rnd((2523,6),6219)
    u,v,band,density,s,d,flow,p=spray.T
    Z=(.72+band*21.1)
    speed=6.35+2.98*s
    wind=-(.58+flow*.77)
    glint=.172+2.04*density**4
    def rain(img,depth,t,lamp):
        gust=.13*torch.sin(t*4.8+Z*.71)
        x=(((u+(wind*t+gust)/Z*.69)%1.)-.5)*1.48*Z
        y=EYE+(.062+.91*((v-speed*t/(Z*.91)).remainder(1.)-.5))*Z
        screenx=ln.cx+ln.f*x/Z; screeny=ln.cy-ln.f*(y-EYE)/Z
        shutter=.0128*(.55+.84*p)
        vx=ln.f*(wind+.18*torch.cos(t*4.8+Z*.71))/Z*shutter
        vy=ln.f*speed/Z*shutter
        lx,ly,lz=lamp
        bulb=torch.exp(-.63*((x+1.64)**2+(Z-11.16)**2+(.71*y-2.73)**2))
        warmth=sat((x-1.79)*.61)*sat((Z-8.)*.238)*sat((21.-Z)*.299)*sat(1.36-(y-2.91).abs()*.37)
        street=torch.exp(-1.29*((x+2.28)**2+(.6*y-1.)**2))*sat((Z-3.87)*1.3)
        flash=torch.exp(-((x-lx+.09*(lz-Z))**2+(y-ly)**2)*2.9)*sat((lz-Z)*2.)*sat((Z-lz+6.)*.55)
        col=arr((.121,.207,.292))+arr((1.34,.79,.316))*(2.63*bulb+.47*warmth+.38*street+1.13*flash)[:,None]
        power=glint*(.58+1.05*d)*(ln.W/1920)*(.386+3.49/(2.+Z))
        power*=sat((y+.044)*17.)
        col*=power[:,None]
        foreground=(Z<3.2)
        for isnear in [True,False]:
            mask=foreground if isnear else ~foreground
            layer=torch.zeros_like(img) if isnear else img
            tracks(layer,depth,screenx[mask],screeny[mask],Z[mask],vx[mask],vy[mask],col[mask])
            if isnear:
                k=3 if w<1392 else 5
                val=F.avg_pool2d(layer.permute(2,0,1)[None],k,1,k//2)[0].permute(1,2,0)
                img.add_(val,alpha=.589)
        # Water gathered at the awning seams falls in ragged vertical skeins.
        a,b,c,d0,e0,f0=runoff.T
        k=(a*24).long()
        close=k<13
        zn=torch.where(close,4.718+k*.351,10.752+(k-13)*.585)
        xn=torch.where(close,-2.35+.027*torch.cos(k*3.75),torch.full_like(a,4.094))
        tip=torch.where(close,2.072+.044*torch.cos(k*4.53),torch.full_like(a,3.08))
        tau=(b+t*.971+.032*torch.sin(f0*TAU))%1.
        ht=tip-.32*tau-4.905*tau**2
        xp=xn+.025*(d0-.5)-tau*(.084+c*.264)
        zp=zn+.022*(e0-.5)+tau*.141*(d0-.5)
        power=sat((ht-.104)*3.251)*(.013+.203*f0**3)*(.51+.43*torch.sin(10.3*t+k*1.772))
        drift=.012*ln.f/zp
        color=torch.lerp(arr((.319,.568,.683)),arr((.894,.477,.208)),(~close).float()[:,None])
        tracks(img,depth,ln.cx+ln.f*xp/zp,ln.cy+ln.f*(EYE-ht)/zp,zp,
               -drift*(.084+c*.264),drift*(9.81*tau+.32),color*power[:,None]*(w/1425))
        # Miniature crowns on the water. A distinct repeat period per splash.
        u0,v0,age,radius,phase,ds,ss=splash.T
        f=(age+t*(4.41+ds*3.42)).remainder(1.)
        z=1.81+6.79*u0**1.38
        x=(v0-.478)*5.51
        y=(.008+.121*radius**2)*f*(1.-f)
        glow=(1.-f)*(.19+.68*ss)*sat(radius*2.91)
        light=torch.lerp(arr((.25,.491,.624)),arr((1.25,.701,.252)),sat((x-.59))[:,None])
        for side in [-1,1]:
            q=x+side*(.005+.055*f*phase)
            q+=.014*ss*f*torch.sin(ds*TAU)
            vx=side*ln.f/z*(.001+.0035*ds)
            vy=ln.f/z*(f-.46)*.013
            tracks(img,depth,ln.cx+ln.f*q/z,ln.cy+ln.f*(EYE-y)/z,z,vx,vy,
                   light*glow[:,None]*(w/1280)*sat(1.+side*torch.sin(phase*TAU))[:,None])
    return rain

def diffusion(img,depth,ln):
    """Focus on the near road. The most distant lights go a little out of focus."""
    w,h=ln.w,ln.h
    cam=resize(img,h//2,w//2,True)
    soft=resize(F.avg_pool2d(cam.permute(2,0,1)[None],3,1,1,count_include_pad=False)[0].permute(1,2,0),h,w)
    amount=(sat((depth-11.)*.044)*.65+sat((depth-6.)*.058)*.19)
    return torch.lerp(img,soft,amount[:,:,None]).contiguous()

def atmosphere(img,depth,ln,t,lamp):
    lx,ly,lz=lamp.tolist()
    x=torch.arange(ln.w)+.5
    for row in range(0,ln.h,128):
        end=min(row+128,ln.h)
        z=depth[row:end]; c=img[row:end]
        y=torch.arange(row,end)+.5
        u=(x[None,:]-ln.cx)/ln.f; v=(ln.cy-y[:,None])/ln.f
        mist=torch.exp(-((v+.013)*13.)**2)*sat((z-3.5)*.057)
        drift=.91+.091*torch.sin(24.*u+2.1*t+v*29.)
        c+=arr((.043,.092,.16))*(drift*mist)[:,:,None]
        # Cast light spreads through the downpour under the street lantern.
        a=u+.148
        b=v-.287
        beam=torch.exp(-(a/(.047+.35*b.abs()))**2)*sat(-b*8.)*sat((b+.35)*5.)
        c+=arr((.093,.064,.036))*(beam*drift)[:,:,None]
        if lz>.31:
            du=u-lx/lz; dv=v-(ly-EYE)/lz
            r2=du**2+dv**2
            size=.009+.137/lz
            veil=.164/(1.+r2/(size*1.91)**2)**1.46
            streak=torch.exp(-dv.abs()/(.0014+.015/lz)-du.abs()/(3.7*size))
            c+=arr((1.42,1.01,.423))*(veil+.18*streak)[:,:,None]

def impact(ln):
    """A moving tyre emits a fan of water. Each material column is addressed
    by its launch time and its position across the tread. Corrugation of the
    initial jet gives the advancing edge its fingers and curling holes.
    """
    w,h=ln.w,ln.h
    seeds=rnd((193000,9),41062)
    low=rnd((10800,8),11009)
    def airborne(t):
        dt=t-4.
        i,j,k,l,m,n,q,b,side=seeds.T
        rear=side>.655
        s=torch.where(b<.49,-1.,1.)
        off=rear.float()*.596*s
        delay=rear.float()*(.413+.017*s)
        # A fast initial sheet followed by a decaying wake and the rear wheels.
        launch=i.pow(1.414)*.607
        age=dt-delay-launch+.006
        valid=(age>=0.)&(age<1.57)
        if not valid.any():return None
        lobe=launch*8.41
        r=j*TAU+.173*s
        f=1.+.096*torch.sin(5*r-1.9*lobe)+.069*torch.sin(12*r+3.4*lobe)
        f+=.047*torch.sin(23*r-7.26*lobe)+.024*torch.sin(47*r-13.36*lobe)
        # The finest droplets break away from the sheet into a cloud.
        spray=sat((k-.666)*3.19)
        burst=(.89+.156*torch.cos(lobe*2.32-1.25)+.057*torch.cos(lobe*5.97+1.12))
        amp=sat(1.131-launch*1.671)*burst*(1.-.32*rear.float())
        vx=(1.29+4.91*j**.72)*(1.+.068*s)*s*amp*(1.+.064*torch.cos(r*3.-lobe*2.86))
        vy=(1.36+3.57*torch.sin(.093+j*2.967)**.778)*amp*f*(1.+.111*s)
        vz=(-.411-1.96*j-1.28*torch.sin(r*1.39+lobe*.927))*amp-1.38
        # Larger globs fall below the lip. Foam has a much shorter flight.
        vx*=1.+(.051+spray*.93)*(m-.5)
        vy*=1.+(.071+spray*.984)*(l-.561)
        vz+=(n-.51)*(.20+spray*2.74)+.83*s
        vx-=.647
        ax0,az0,_=auto_pos(4.)
        x=ax0-.79*launch+off+s*(.052+.035*m)+vx*age
        y=.015+.045*n+vy*age-4.905*age.square()
        z=az0-4.76*launch-.036-.22*q+vz*age
        valid&=(y>.002)&(z>.29)&(x>-z*.66)&(x<z*.742)
        # The rim is continuous, the stretched inner film breaks into lace.
        hole=torch.sin(31.*r+6.3*lobe)+torch.sin(11.*r-2.02*lobe)+.59*torch.cos(9.52*lobe)
        visible=sat(1.2+hole*1.351+spray*3.91+1.01*torch.exp(-lobe*6.))
        # Optical weight and colour character travel with each drop.
        mass=(.71+1.137*n)*(1.-spray*.784)*visible
        mass*=sat(1.37-age*.87)
        bright=(.101+q**6)*(.361+.79*spray)*visible
        if not valid.any():return None
        return torch.stack([x,y,z,vx,vy-9.81*age,vz,mass,bright,age],1)[valid]
    def wheelmist(t):
        x0,z0,yaw=auto_pos(t)
        a,b,c,d,e,f,g,h=low.T
        s=torch.where(a>.5,-1.,1.)
        rear=(b>.57).float()
        age=.151*e
        speed=(2.35+1.77*d)*s
        vx=speed-.47; vy=.169+1.31*c;vz=-1.09*f
        x=x0+rear*(.594*s+1.982*math.sin(yaw))+.057*s+vx*age+.76*age
        y=.011+vy*age-4.905*age**2
        z=z0+1.97*rear+(4.76+vz)*age-.093
        keep=(y>0.)&(z>.3)&(x>-.68*z)&(x<.8*z)
        return torch.stack([x,y,z,vx,vy-9.81*age,vz,g*.72,(h**6)*.51,age],1)[keep]
    def spray(img,dep,t,lamp):
        if t>5.91:return
        a=wheelmist(t)
        if t>=4.:
            large=airborne(t)
            if large is not None:a=torch.cat([a,large])
        if not len(a):return
        X,Y,Z,VX,VY,VZ,mass,bright,age=a.T
        x=ln.cx+ln.f*X/Z; y=ln.cy+ln.f*(EYE-Y)/Z
        keep=(x>=1)&(x<w-2)&(y>=1)&(y<h-2)
        loc=y.long().clamp(0,h-1)*w+x.long().clamp(0,w-1)
        keep&=Z<dep.flatten()[loc]+.093
        if not keep.any():return
        X,Y,Z,VX,VY,VZ,mass,bright,age=a[keep].T
        x=x[keep]; y=y[keep]
        ix=x.long(); iy=y.long()
        pos=iy*w+ix
        dx=x-ix; dy=y-iy
        # Splatted optical thickness. A second projection catches the displaced
        # reflection underneath the translucent fan.
        density=torch.zeros(h*w)
        reflected=torch.zeros(h*w)
        energy=(ln.f/(Z*279.))**2
        m=(mass*.879)*energy.clamp(max=5.64)
        for off,weight in [(0,(1.-dx)*(1.-dy)),(1,dx*(1.-dy)),(w,(1.-dx)*dy),(w+1,dx*dy)]:
            density.index_add_(0,pos+off,m*weight)
        ry=(ln.cy+ln.f*(EYE+Y)/Z+ln.w*.007*torch.sin(Z*139.+X*54.)).long()
        valid=(ry>=0)&(ry<h)
        reflected.index_add_(0,(ry*w+ix)[valid],m[valid])
        def blurred(x,k):
            return F.avg_pool2d(x.view(1,1,h,w),k,1,k//2)[0,0]
        fine=blurred(density,3)
        medium=blurred(density,5 if w<1192 else 7)
        rough=resize(blurred(density,5)[:,:,None],max(1,h//7),max(1,w//7),True)
        rough=resize(rough,h,w)[:,:,0]
        if 4.<t<5.21: curtain(img,dep,ln,t-4.,rough)
        mirror=blurred(reflected,7)
        mirror=resize(resize(mirror[:,:,None],h//6,w//6,True),h,w)[:,:,0]
        img.lerp_(arr((.196,.344,.401)).expand_as(img),(.294*(1.-torch.exp(-mirror)))[:,:,None])
        u=torch.arange(w)[None,:]; v=torch.arange(h)[:,None]
        lit=sat((u/w-.275)*2.16)
        depth=density.view(h,w)
        grey=(.269*fine+.30*medium+.111*depth+.32*rough)
        alpha=1.-torch.exp(-grey*1.72)
        # Surface slopes refract the street. A warm thin-film rim sits over a
        # cooler, multiply scattered body of water. Small, sharp specular sparks.
        normal=torch.log1p(.351*fine+.649*medium)
        gx=(torch.roll(normal,1,1)-torch.roll(normal,-1,1))
        gy=(torch.roll(normal,1,0)-torch.roll(normal,-1,0))
        bend=sample(img,(u+.5)/w+.034*gx,(v+.5)/h+.061*gy)
        soft=torch.lerp(arr((.099,.246,.367)),arr((.287,.422,.483)),lit[:,:,None])
        reflection=torch.lerp(arr((.521,.798,.94)),arr((1.06,.824,.464)),lit[:,:,None])
        spec=sat(-gy*3.21+gx*2.43)
        splash=soft*.71+reflection*(.21+spec*.78)[:,:,None]+bend*.342
        splash+=arr((.659,.854,.928))*(sat(depth-.17)*.114)[:,:,None]
        img.lerp_(splash,(alpha*.881)[:,:,None])
        # Individual suspended globs and jets have resolved parabolic motion blur.
        f=bright>.063
        speed=.00213*ln.f/Z
        vx=(VX-X*VZ/Z)*speed
        vy=(-VY+(Y-EYE)*VZ/Z)*speed
        col=torch.lerp(arr((.388,.744,1.04)),arr((1.27,.977,.506)),sat((x/w-.314)*2.29)[:,None])
        col*=((.77+Y*.511)*bright*(w/1120.))[:,None]
        tracks(img,dep,x[f],y[f],Z[f],vx[f],vy[f],col[f])
    return spray

def curtain(img,dep,ln,time,density):
    """A translucent membrane between the two most strongly ejected droplets.
    The material coordinates follow each release from the moving contact patch.
    Thin patches tear open as the sheet is pulled away from the tyre.
    """
    ax,az,_=auto_pos(4.)
    y,x=torch.meshgrid(torch.linspace(0.,1.,70),torch.linspace(0.,1.,126),indexing='ij')
    launch=y*min(time,.544)
    age=time-launch
    mesh=[]
    for side in (-1.,1.):
        phi=x*TAU+side*.61
        a=launch*8.42
        top=(.86+.088*torch.cos(a*2.17-.86*side)+.04*torch.cos(a*6.73-1.1))
        top*=sat(1.12-launch*1.63)
        tooth=.083*torch.sin(phi*5.24-a*1.61)
        tooth+=.091*torch.sin(phi*1.83+3.3*a)+.053*torch.sin(phi*13.12+2.93*a)
        tooth+=.031*torch.sin(phi*24.-a*4.7)+.022*torch.sin(phi*38.+a*11.6)
        vx=side*(.79+4.71*x**.82)*top*(1.+.032*torch.cos(phi*2.13-a*2.03))-.41
        vy=(.62+3.87*torch.sin(.122+x*2.95)**.766)*top*(1.+tooth)*(.971+.104*side)
        vz=-2.39-.59*torch.sin(phi*1.47+a*.782)-.316*x+.603*side
        X=ax-.79*launch+side*.046+vx*age
        Y=.016+vy*age-4.905*age**2
        Z=az-4.76*launch-.054+vz*age
        verts=torch.stack([X,Y,Z],2)
        # Finite differences give a film normal, independent of triangle winding.
        dy,dx=torch.gradient(verts,dim=(0,1))
        normal=norm(torch.cross(dx,dy,dim=-1))
        normal=torch.where(normal[:,:,2:]<0.,normal,-normal)
        lens=norm(verts-arr((0.,EYE,0.)))
        rim=(1.-(normal*lens).sum(-1).abs())**2
        lit=sat((normal*arr((.482,.69,-.517))).sum(-1))
        highlights=rim+.437*lit**6
        fragility=(torch.cos(phi*5.94+a*3.61)+torch.sin(phi*8.41-a*4.81)
                    +.868*torch.cos(17.29*phi+a*14.29)+.661*torch.sin(a*11.91-phi*29.81))
        alpha=sat(1.97+fragility-age*5.43)*sat(1.51-age*1.97)
        alpha*=sat((1.-x)*7.8)*sat(x*11.1)*sat(Y*23.)*sat(Z-1.1)
        alpha*=sat(1.43-launch*2.76)
        # Flecks of open water perforate the thinnest part of the stretching lip.
        lace=torch.sin(phi*29.873+a*19.43)+torch.cos(32.171*phi-a*21.16)
        alpha*=sat(1.451-.77*age+.519*lace)
        v=torch.cat([verts,highlights[:,:,None],alpha[:,:,None],normal[:,:,0:1]],2)
        mesh.append(torch.stack([v[:-1,:-1],v[1:,:-1],v[1:,1:]],-2))
        mesh.append(torch.stack([v[:-1,:-1],v[1:,1:],v[:-1,1:]],-2))
    tri=torch.cat(mesh).reshape(-1,3,6)
    tri=tri[(tri[:,:,4].amax(1)>.002)&(tri[:,:,2].amin(1)>.1)]
    if not len(tri):return
    x,y,_=ln.proj(tri)
    l=max(0,int(x.min())-1);r=min(ln.w,int(x.max())+2)
    t=max(0,int(y.min())-1);b=min(ln.h,int(y.max())+2)
    if l>=r or t>=b:return
    values,d=raster(tri,ln.rect(l,t,r,b),None)
    rim,alpha,normal=values.unbind(2)
    valid=sat((dep[t:b,l:r]-d)*28.)
    X=torch.arange(l,r)[None,:]/ln.w; Y=torch.arange(t,b)[:,None]/ln.h
    env=sample(img,X+.021*normal,Y+.078*(rim-.5))
    hue=torch.lerp(arr((.24,.535,.742)),arr((.641,.803,.976)),sat(X*1.86)[:,:,None])
    gold=sat((X-.44)*3.64)[:,:,None]*arr((.473,.122,.011))
    water=env*.375+hue*(.314+rim[:,:,None]*.84)+gold*rim[:,:,None]
    part=img[t:b,l:r]
    # The rarefied edges blend into spray. Suppress unsupported fragments
    # where the continuous film has completely broken up.
    support=sat(torch.sqrt(density[t:b,l:r]*6.1))
    alpha=alpha*valid*(.11+.89*support)
    diameter=max(3,2*round(ln.w/860)+1)
    cov=F.avg_pool2d(alpha[None,None],diameter,1,diameter//2)[0,0]
    part.lerp_(water,(.68*cov+.085*alpha)[:,:,None])

def finishing(m,lights):
    """Small-scale market ironmongery, leaves and hanging hands of bananas."""
    R=random.Random(391)
    brass=(.35,.143,.039)
    box=m.box
    # Pairs of fanlight doors with burnished, stepped Deco spandrels.
    for j in range(8):
        z0=11.07+j*1.43
        x=6.261
        for s in [-1.,1.]:
            def line(y,d):return (x,y,z0+s*d)
            for d,y in [(.451,1.62),(.514,1.69),(.577,1.76)]:
                m.rope([line(.524,d),line(y,d),line(2.23,d-.187)],.012,brass,5)
            m.rod(line(1.076,.026),line(1.246,.026),.019,GOLD,5)
            m.rod(line(.45,.676),line(2.96,.676),.031,brass,5)
        root=(x,2.366,z0)
        for i in range(-5,6):
            edge=(x,2.824,z0+.115*i)
            m.rod(root,edge,.008,brass,4)
        for i in range(3):
            y=.536+i*.12
            box(6.237,y,z0,.064,.072,1.285,brass)
        box(6.22,.696,z0,.097,.277,.147,(.151,.031,.011))
    # Two rows of decorative edging on the closest steps.
    for i in range(36):
        z=10.024+i*.266
        box(4.327,.302,z,.232,.01,.033,(.633,.299,.059))
        box(4.09,.224,z,.158,.01,.021,(.37,.181,.05))
    # Canvas ropes, vertical nylon ties and asymmetric shutters.
    for j,z in enumerate([5.05,6.38,7.83,9.41,10.41,13.4]):
        x=-3.174+R.random()*.194
        h=1.383+R.uniform(-.142,.213)
        anchor=(x,2.42,z)
        m.rod(anchor,(x,h+.34,z),.011,INK,5)
        m.rod((x,h+.44,z),(x,h+.09,z),.02,(.133,.184,.031),5,.034)
        if j in [1,4]:
            # Green stems with bunches of short, curved yellow fruit.
            for row in range(3):
                for k in range(6):
                    a=TAU*(k+.3*row)/6.
                    rad=.117+R.uniform(-.014,.019)
                    color=mul((.64,.337,.021),R.uniform(.61,1.28))
                    def p(u):
                        r=.024+rad*math.sin(u*1.984)
                        return (x+r*cos(a),h+.262-.085*row-.189*u+.026*math.sin(3.*u),z+r*sin(a))
                    for i in range(4):
                        m.rod(p(i/4.),p((i+1)/4.),[.013,.029,.031,.024][i],color,5,[.029,.031,.024,.009][i])
        else:
            # A tied bunch of long lanceolate leaves.
            for k in range(18):
                a=2.4*k; r=R.uniform(.069,.146)
                length=R.uniform(.171,.36)
                c=mul((.064,.178,.045),R.uniform(.68,1.23))
                def p(f,d):
                    q=r*math.sin(1.911*f)
                    return (x+q*cos(a)-d*sin(a),h+.254-f*length,z+q*sin(a)+d*cos(a))
                m.quad(p(0.,0.),p(.39,.041),p(1.,0.),p(.57,-.042),c)
        m.rod((x,2.12,z),(x,2.156,z),.028,brass,6)
    # Slatted baskets and handles. Thin strip of wet wicker catches the light.
    for j in range(7):
        z=4.92+j*1.102
        for a in [-.393,.393]:
            x=-2.628-.015*j
            m.rod((x,.186,z+a),(x,.631,z+a),.018,brass,5)
            for y in [.191,.48,.612]:
                m.ball((x+.006,y,z+a),.016,STEEL,5,3)
        box(-2.61,.462,z,.023,.039,.266,DARK)
    # Narrow wet rubble strip and a few windblown, fallen leaves.
    for i in range(233):
        side=R.choice([-1.,1.])
        x=side*((2.54 if side<0 else 3.61)-.22*R.random()**3)
        z=R.uniform(4.17,15.24)
        r=R.uniform(.009,.046)
        col=R.choice([INK,IRON,(.036,.051,.068),(.287,.125,.021),(.237,.071,.008)])
        m.tri((x-r,.012,z+.031),(x+r,.017,z-.053),(x+r*.4,.011,z+.038),col)
def build(width,height,final):
    tri,lights=background()
    ln=Lens(width,height)
    rl=Lens(width,height,True)
    ss=1.5 if final else 2.
    street,depth=staticpass(tri,lights,Lens(width,height,False,ss))
    mir,md=staticpass(tri,lights,Lens(width,height,True,ss))
    rain=rainfield(ln)
    splash=impact(ln)
    street=diffusion(street,depth,ln)
    parts=(*auto_body(),tire())
    water=roadway(ln,rl)
    def draw(t):
        color=street.clone(); dep=depth.clone()
        refl=mir.clone()
        spots(color,depth,ln,lights,t,'bulbs')
        spots(refl,md,rl,lights,t,'bulbs')
        lamp=arr((0.,0.,-1.))
        if t<5.56:
            car,glass,lamp=car_mesh(t,*parts)
            draw_auto(color,dep,ln,car,glass,final,t)
            draw_auto(refl,md.clone(),rl,car,glass,final,t)
        water(color,dep,refl,t,lamp)
        splash(color,dep,t,lamp)
        atmosphere(color,dep,ln,t,lamp)
        rain(color,dep,t,lamp)
        return print_curve(bloom(color))
    return draw
