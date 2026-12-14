"""Small NumPy triangle renderer for the articulated dancer and dress."""
from math import sin,cos,pi,tau
from functools import lru_cache
import numpy as np
from PIL import Image

def xyz(x,y,z): return np.stack(np.broadcast_arrays(x,y,z),-1).astype('f')
def v(x,y,z): return np.array([x,y,z],dtype='f')
def norm(a): return np.sqrt(np.maximum(np.sum(a*a,axis=-1),1.e-14))
def unit(a): return a/norm(a)[...,None]
def yaw(q,a):
    c,s=cos(a),sin(a)
    return xyz(c*q[...,0]+s*q[...,2],q[...,1],c*q[...,2]-s*q[...,0])
def pitch(q,a):
    c,s=cos(a),sin(a)
    return xyz(q[...,0],c*q[...,1]-s*q[...,2],c*q[...,2]+s*q[...,1])
def roll(q,a):
    c,s=cos(a),sin(a)
    return xyz(c*q[...,0]-s*q[...,1],c*q[...,1]+s*q[...,0],q[...,2])
def axis(q): return np.linspace(0,1,q,dtype='f')
def ring(n): return np.arange(n,dtype='f')*(tau/n)

@lru_cache(None)
def triangles(a,b,closed):
    j=np.arange(a*b,dtype=np.int32).reshape(a,b)
    i=j[:-1]
    r=np.roll(i,-1,axis=1)
    if not closed: i,r=i[:,:-1],r[:,:-1]
    A=np.stack([i,r,r+b],-1)
    B=np.stack([i,r+b,i+b],-1)
    return np.concatenate([A,B],axis=0).reshape(-1,3)

def shade(p,n,color,shine):
    # Broad warm sun, cool reflected light and a narrow rim from the arcades.
    direct=np.clip(.34-.48*n[...,0]+.59*n[...,1]+.345*n[...,2],0,1)
    highlight=np.clip(-.391*n[...,0]+.416*n[...,1]+.82*n[...,2],0,1)
    rim=np.clip(.71*n[...,0]+.43*n[...,1]-.48*n[...,2],0,1)
    c=np.broadcast_to(np.asarray(color,'f'),p.shape)
    diffuse=.47+.56*direct+.1*rim
    out=c*diffuse[...,None]
    out+=((1-direct)*.92)[...,None]*v(5,4,12)
    out+=(np.power(highlight,29)*shine+rim**6*.49)[...,None]*v(136,108,68)
    out+=(np.power(highlight,8)*shine*.27)[...,None]*v(90,85,84)
    return out

class Stage:
    D=7.35
    f=2980.
    h=1.13
    horizon=421.
    floor=horizon+f*h/D

    def __init__(self,w,h):
        self.meshes=[]
        self.w=w
        self.height=h
    def add(self,p,c,shine=.1,closed=True,n=None,solid=True,flip=True):
        p=np.asarray(p,'f')
        if n is None:
            a=np.gradient(p,axis=0)
            b=np.roll(p,-1,1)-np.roll(p,1,1) if closed else np.gradient(p,axis=1)
            n=unit(np.cross(b,a))
        n=np.asarray(n,'f')
        if not solid and flip:
            n=np.where((n[...,2]<0)[...,None],-n,n)
        col=shade(p,n,c,shine)
        self.meshes.append((p.reshape(-1,3),col.reshape(-1,3),triangles(*p.shape[:2],closed),solid))
    def bulb(self,origin,radii,c,shine=.1,angle=0,tilt=0,n=20,m=11):
        u=ring(n)
        a=(axis(m)[:,None]-.5)*3.137
        p=xyz(np.cos(a)*np.sin(u),np.sin(a),np.cos(a)*np.cos(u))*radii
        if tilt: p=roll(p,tilt)
        if angle: p=yaw(p,angle)
        self.add(p+origin,c,shine)
    def rope(self,centres,radii,c,shine=.15,n=10,ref=None):
        """Sweep an elliptical cross section through a continuous spatial curve."""
        q=np.asarray(centres,'f')
        tangent=unit(np.gradient(q,axis=0))
        if ref is None:
            ref=v(0,0,1) if abs(tangent[len(q)//2][2])<.89 else v(0,1,0)
        right=unit(np.cross(tangent,ref))
        front=unit(np.cross(right,tangent))
        radius=np.broadcast_to(np.asarray(radii,'f'),(len(q),))[:,None,None]
        a=ring(n)[:,None]
        p=q[:,None]+radius*(np.sin(a)*right[:,None]+np.cos(a)*front[:,None])
        self.add(p,c,shine)
    def hoop(self,centres,r,c,shine=.82,n=6):
        q=np.asarray(centres,'f')
        q=np.vstack([q,q[0:1]])
        self.rope(q,r,c,shine,n,ref=v(0,1,0))
    def render(self):
        """Depth-test covered samples, then interpolate their vertex colours."""
        scale=min(2.6,max(1.35,1180/self.w))
        w,h=int(self.w*scale),int(self.height*scale)
        pos=[]; colors=[]; ix=[]
        offset=0
        for points,shading,index,solid in self.meshes:
            pos.append(points)
            colors.append(shading)
            ix.append((index+offset,solid))
            offset+=len(points)
        p=np.concatenate(pos)
        c=np.concatenate(colors)
        f=self.f/(self.D-p[:,2])
        x=(960+p[:,0]*f)*(w/1920)-.5
        y=(self.horizon+(self.h-p[:,1])*f)*(h/1080)-.5
        # Only front-facing facets on closed surfaces can be visible.
        idx=[]
        for batch,solid in ix:
            if solid:
                a,b,d=batch.T
                ok=(x[b]-x[a])*(y[d]-y[a])<(y[b]-y[a])*(x[d]-x[a])
                batch=batch[ok]
            idx.append(batch)
        I=np.concatenate(idx)
        A,B,C=I.T
        left=np.maximum(0,np.ceil(np.minimum(np.minimum(x[A],x[B]),x[C])).astype('i'))
        right=np.minimum(w-1,np.floor(np.maximum(np.maximum(x[A],x[B]),x[C])).astype('i'))
        top=np.maximum(0,np.ceil(np.minimum(np.minimum(y[A],y[B]),y[C])).astype('i'))
        bottom=np.minimum(h-1,np.floor(np.maximum(np.maximum(y[A],y[B]),y[C])).astype('i'))
        active=(right>=left)&(bottom>=top)
        u1=left[active]; tu=right[active]-u1+1
        v1=top[active]; tv=bottom[active]-v1+1
        A,B,C=I[active].T
        ax,ay=x[A],y[A]
        bx,by=x[B]-ax,y[B]-ay
        cx,cy=x[C]-ax,y[C]-ay
        den=bx*cy-by*cx
        inv=np.where(abs(den)>1e-7,1/np.where(abs(den)>1e-7,den,1),0.)
        z=p[:,2]
        n=tu*tv
        last=np.cumsum(n,dtype=np.int32)
        zbuf=np.full(w*h,-100.,dtype='f')
        rgba=np.zeros((w*h,4),np.uint8)
        # Keep work arrays bounded even in full flight.
        lo=0
        while lo<len(n):
            hi=np.searchsorted(last,last[lo]+249000,side='left')+1
            hi=min(hi,len(n))
            bi=np.repeat(np.arange(lo,hi,dtype='i'),n[lo:hi])
            delta=np.arange(len(bi),dtype=np.int32)+(last[lo-1] if lo else 0)
            r=delta-(last[bi]-n[bi])
            i=u1[bi]+r%tu[bi]
            j=v1[bi]+r//tu[bi]
            dx=i.astype('f')-ax[bi]
            dy=j.astype('f')-ay[bi]
            u=(dx*cy[bi]-dy*cx[bi])*inv[bi]
            v0=(dy*bx[bi]-dx*by[bi])*inv[bi]
            ok=(u>=-.000003)&(v0>=-.000003)&(u+v0<=1.000003)&(inv[bi]!=0)
            b=bi[ok]
            s,t=u[ok],v0[ok]
            a1,a2,a3=A[b],B[b],C[b]
            loc=j[ok]*w+i[ok]
            zz=z[a1]+s*(z[a2]-z[a1])+t*(z[a3]-z[a1])
            np.maximum.at(zbuf,loc,zz)
            visible=zbuf[loc]==zz
            loc=loc[visible]
            p1,p2,p3=a1[visible],a2[visible],a3[visible]
            C0=c[p1]
            lit=C0+s[visible,None]*(c[p2]-C0)+t[visible,None]*(c[p3]-C0)
            rgba[loc,:3]=np.uint8(np.clip(lit,0,255))
            rgba[loc,3]=255
            lo=hi
        img=Image.fromarray(rgba.reshape(h,w,4))
        return img.resize((self.w,self.height),Image.Resampling.LANCZOS)
