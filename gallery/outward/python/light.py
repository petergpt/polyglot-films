"""Perspective surfaces, diffuse and specular exposure, wet-print matte."""
import numpy as np
from math import sin,cos,sqrt,pi,tau
from functools import lru_cache
from PIL import Image,ImageDraw,ImageFilter
from path import *

fp=np.float32
rand=np.random.default_rng

def clip(v):return np.clip(v,0,1)
def sq(v):return v*v
def hypot(x,y):return np.sqrt(x*x+y*y)
def fade(a,b,v):
    u=clip((v-a)/(b-a))
    return u*u*(3-2*u)
def bell(x):return np.exp(-x*x)
def rim(x,v,w):return bell((x-v)/w)
def mix(a,b,k):return a+(b-a)*k
def ink(a,b,t):return tuple(mix(i,j,t) for i,j in zip(a,b))
def tint(c,x):return tuple(k*x for k in c)
def add(a,b):return tuple(i+j for i,j in zip(a,b))
def turn(x,y,angle):
    ca,sa=cos(angle),sin(angle)
    return x*ca+y*sa,y*ca-x*sa
def box(x,y,w,h,r=0.):
    a,b=np.abs(x)-w+r,np.abs(y)-h+r
    m=np.maximum(a,b)
    if r==0:return m
    return hypot(np.maximum(a,0),np.maximum(b,0))+np.minimum(m,0)-r
def gate(d,aa):return fade(aa,-aa,d)
def np8(x):return np.clip(x+.5,0,255).astype(np.uint8)
def blur(x,rad):
    return np.asarray(Image.fromarray(np8(x)).filter(ImageFilter.GaussianBlur(rad)),dtype=fp)

@lru_cache(maxsize=1)
def stock():
    def texture(n,seed):
        a=rand(seed).normal(0,1,(n,n)).astype(fp)
        return np.asarray(Image.fromarray(a).resize((1024,1024),Image.Resampling.BICUBIC))
    return texture(1024,71)*.48+texture(411,17)*.51+texture(94,72)*.52+texture(12,73)*.63

def texture(x,y,n=750):
    return stock()[((y+6)*n).astype(np.int32)&1023,((x+6)*n).astype(np.int32)&1023]

class Patch:
    def __init__(self,f,b):
        self.f,self.b=f,b
        self.u,self.v=f.u[b],f.v[b]
        self.c=tuple(g[b] for g in f.data)
        self.aa=f.pix
    def xy(self,z=0):
        f=self.f
        if not f.st:
            s=(f.h-z/F)
            return f.x+self.u*s,f.y+self.v*s
        k=(f.h*f.ct-z/F)/(f.ct+self.v*(f.st/F))
        return f.x+self.u*k,f.y+(self.v*k+z*f.st)/f.ct
    def crop(self,keep):
        iy=np.flatnonzero(np.any(keep,axis=1))
        ix=np.flatnonzero(np.any(keep,axis=0))
        if not len(ix) or not len(iy):return None,None
        y0,x0=self.b[0].start or 0,self.b[1].start or 0
        b=np.s_[iy[0]:iy[-1]+1,ix[0]:ix[-1]+1]
        q=Patch(self.f,np.s_[y0+iy[0]:y0+iy[-1]+1,x0+ix[0]:x0+ix[-1]+1])
        return q,b
    def over(self,c,m):
        for p,col in zip(self.c,c):
            p+=(col-p)*m
        if self.f.hole:self.f.clear[self.b]*=1-m
    def light(self,c,m):
        for p,col in zip(self.c,c):p+=col*m
    def shade(self,m):
        for p in self.c:p*=m
    def cut(self,m):
        self.shade(1-m)
        self.f.hole=True
        self.f.clear[self.b]=m

class Camera(Path):
    def __init__(self,t,W,H,top,bottom):
        super().__init__(t)
        self.W,self.H=W,H
        self.top,self.bottom=top,bottom
        self.pix=.82*self.h/H
        self.blue=ease(64,92,t)
        self.flash=math.exp(-((t-79)/5.8)**2)
        self.cool=ease(70,108,t)
        self.hole=False
        x=(np.arange(W,dtype=fp)[None,:]+.5-W*.5)/H
        y=(np.arange(top,bottom,dtype=fp)[:,None]+.5-H*.5)/H
        self.u,self.v=x*self.ca+y*self.sa,y*self.ca-x*self.sa
        self.shape=(bottom-top,W)
        self.data=tuple(np.zeros(self.shape,fp) for _ in range(3))
        self.clear=np.zeros(self.shape,fp)
    @property
    def full(self):
        # Keep only temporary views. A retained full-frame view would also
        # hold the camera and its pixel buffers after each output frame.
        return Patch(self,np.s_[:,:])
    def patch(self,x,y,w,h=None,z=0.):
        if h is None:h=w
        vx=[];vy=[]
        for a in (x-w,x+w):
            for b in (y-h,y+h):
                u,v=self.project(a,b,z)
                vx.append(u*self.H+self.W*.5)
                vy.append((v+.5)*self.H)
        return self.roi(min(vx),min(vy),max(vx),max(vy))
    def roi(self,x0,y0,x1,y1):
        x0=max(0,int(x0)-2);x1=min(self.W,int(x1)+3)
        y0=max(self.top,int(y0)-2);y1=min(self.bottom,int(y1)+3)
        if x0>=x1 or y0>=y1:return None
        return Patch(self,np.s_[y0-self.top:y1-self.top,x0:x1])
    def expose(self):
        # Unpremultiply only once. Halation is applied to covered pixels.
        alpha=1-self.clear
        inv=1/np.maximum(alpha,.001) if self.hole else 1.
        shade=1-.22*sq(.88*sq(self.u)+1.32*sq(self.v))
        rgba=np.empty((*self.shape,4),np.uint8)
        for i,c in enumerate(self.data):
            x=c*inv*shade
            rgba[:,:,i]=np8(np.minimum(x,206)+49*(1-np.exp(-np.maximum(0,x-206)/49)))
        rgba[:,:,3]=np8(alpha*255)
        im=Image.fromarray(rgba[:,:,:3])
        n=max(1,self.H//240)
        small=im.resize((max(1,self.W//n),max(1,self.shape[0]//n)),Image.Resampling.BILINEAR)
        hot=small.point([min(255,max(0,(x-145)*2)) for x in range(256)]*3)
        halo=hot.filter(ImageFilter.GaussianBlur(self.H*.012/n)).resize(im.size,Image.Resampling.BILINEAR)
        if self.t>26:
            # The film plane stays sharp. The raised lens cells at the
            # edge of the bench lie above it, outside the depth of field.
            radius=self.H*.00178
            soft=im.filter(ImageFilter.GaussianBlur(radius))
            amt=fade(.331,.796,sq(self.u)+.49*sq(self.v))
            coc=Image.fromarray(np8(amt*ease(26,48,self.t)*186))
            im=Image.composite(soft,im,coc)
        rgba[:,:,:3]=np8(np.asarray(im)+.227*np.asarray(halo,dtype=fp))
        return rgba
