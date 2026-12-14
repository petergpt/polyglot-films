"""Small, single-threaded photomicrography compositor.
Coordinates are sensor heights about the image centre, with y directed down.
All colour tuples use channel planes with headroom above diffuse white.
"""
import numpy as np
import math as m
from math import pi, tau, cos, sin, sqrt
from PIL import Image, ImageDraw, ImageFilter
import functools

F = np.float32
sq = np.square
exp = np.exp
hypot = lambda x,y: np.sqrt(x*x+y*y)
rs = np.random.default_rng
def sat(x): return np.clip(x,0,1)
def smooth(x):
    x = sat(x)
    return (3-2*x)*x*x
def ss(a,b,x): return smooth((x-a)/(b-a))
def pulse(x,c,w): return exp(-sq((x-c)/w))
def gauss(x): return exp(-x*x)
def frac(x): return x-np.floor(x)
def bell(x,c,w): return smooth(1-np.abs((x-c)/w))
def mix(x,y,t): return x+(y-x)*t
def ink(a,b,t): return tuple(mix(c,d,t) for c,d in zip(a,b))
def tint(a,t): return tuple(c*t for c in a)
def add(a,b): return tuple(c+d for c,d in zip(a,b))
def over(a,b,t): return tuple(c*(1-t)+d for c,d in zip(a,b))
def turn(x,y,ang):
    c,s=cos(ang),sin(ang)
    return x*c+y*s,y*c-x*s
def rgb8(planes):
    h,w=planes[0].shape
    a=np.empty((h,w,3),np.uint8)
    for i,p in enumerate(planes): a[:,:,i]=np.clip(p+0.5,0,255)
    return a
def im8(a):
    return Image.fromarray(np.clip(a+0.5,0,255).astype(np.uint8))
def split(im):
    return tuple(np.asarray(p,dtype=F) for p in im.split())
def blur(planes,r):
    if r<.25: return planes
    return tuple(np.asarray(im8(c).filter(ImageFilter.GaussianBlur(r)),dtype=F) for c in planes)
def softblur(p,r):
    if r<.25: return p
    return np.asarray(im8(p*255).filter(ImageFilter.GaussianBlur(r)),dtype=F)*(1/255)
def noise(w,h,nx,ny,seed,mode=Image.Resampling.BICUBIC):
    data=rs(seed).random((ny,nx),dtype=F)
    return np.asarray(Image.fromarray(data).resize((w,h),mode))
def resize(a,w,h,mode=Image.Resampling.BICUBIC):
    return np.asarray(Image.fromarray(a).resize((w,h),mode))
def plane(w,h):
    return ((np.arange(w,dtype=F)[None,:]+.5-w*.5)/h,
            (np.arange(h,dtype=F)[:,None]+.5-h*.5)/h)
def warp(p,xx,yy):
    """Bilinear gather, in pixel coordinates."""
    h,w=p.shape
    x=np.clip(xx,0,w-1.001)
    y=np.clip(yy,0,h-1.001)
    i,j=x.astype(np.int32),y.astype(np.int32)
    x=x-i.astype(F)
    y=y-j.astype(F)
    return mix(mix(p[j,i],p[j,i+1],x),mix(p[j+1,i],p[j+1,i+1],x),y)
def scatter(im,p,cl,r):
    x,y=p
    im.ellipse((x-r,y-r,x+r,y+r),fill=cl)
def U8(c): return tuple(int(max(0,min(255,x))) for x in c)

class Film:
    def __init__(self,w,h):
        self.w=w;self.h=h;self.ratio=w/h
        self.x,self.y=plane(w,h)
        self.pix=1/h
        self.data=None
        self.t=self.f=0
        self.cache={}
        self.vignette=1-.37*sq(sq(self.x*.86)+sq(self.y*1.37))
        self.grain=rs(42471).normal(0,1,(h,w)).astype(F)
    def memo(self,tag,fn):
        if tag not in self.cache: self.cache[tag]=fn()
        return self.cache[tag]
    def box(self,cx,cy,rx,ry=None):
        if ry is None: ry=rx
        x0=max(0,int((cx-rx)*self.h+self.w*.5))
        x1=min(self.w,int((cx+rx)*self.h+self.w*.5+1.5))
        y0=max(0,int((cy-ry+.5)*self.h))
        y1=min(self.h,int((cy+ry+.5)*self.h+1.5))
        if x0>=x1 or y0>=y1: return None
        return slice(y0,y1),slice(x0,x1)
    def xy(self,b,x,y):
        return self.x[:,b[1]]-x, self.y[b[0],:]-y
    def blend(self,b,c,a=1,blur_radius=0):
        if blur_radius*self.h>.24:
            c=blur(tint(c,a),blur_radius*self.h)
            a=softblur(a,blur_radius*self.h)
            for g,p in zip(self.data,c): g[b]=g[b]*(1-a)+p
        else:
            for g,p in zip(self.data,c): g[b]+=(p-g[b])*a
    def light(self,b,c,mask=1):
        for g,p in zip(self.data,c):
            g[b]+=p*mask
    def sky(self,lo,hi,px=-.33,py=-.29,r=.7,seed=5463,rough=.15,drift=.15):
        """Defocused transmitted light with a slowly drifting out-of-plane veil."""
        def mist():
            w,h=self.w,self.h
            a=noise(w+int(.5*h),h,8,5,seed)-.5
            a+=.44*(noise(w+int(.5*h),h,20,12,seed+1)-.5)
            a+=.14*(noise(w+int(.5*h),h,58,39,seed+2)-.5)
            return a*rough
        cloud=self.memo(('sky',seed),mist)
        z=drift*self.t*self.h
        k=int(z)
        g=exp(-(sq((self.x-px-self.t*.09)/r)+sq((self.y-py)/r)))
        g+=mix(cloud[:,k:k+self.w],cloud[:,k+1:k+1+self.w],z-k)
        self.data=ink(lo,hi,np.maximum(0,g))
    def dust(self,seed,n,hue=(172,232,240),power=.5,drift=(.25,-.06),scale=1):
        """Floating particulate distributed in lens depth. Motion in hull coordinates."""
        # Three defocus strata and a small amount of aperture cat's-eye shading.
        h=self.h;w=self.w;t=self.t
        P=self.memo(('dust',seed,n),lambda: rs(seed).random((n,8)).tolist())
        for lev,br in enumerate((.008,.0022,.00053)):
            base=Image.new('L',(w,h))
            d=ImageDraw.Draw(base)
            for u,v,mass,vel,wob,sz,g,ph in P[lev::3]:
                a=.46+vel
                x=(((u-.5)*2.2+t*drift[0]*a+.016*sin(t*6+ph*50)+1.1)%2.2-1.1)*h+w*.5
                y=(((v-.5)*1.4+t*drift[1]*a+.014*cos(t*7+wob*40)+.7)%1.4-.2)*h
                radius=h*scale*((.011,.0031,.00081)[lev])*(.65+sz**4*4)
                if x<-radius or y<-radius or x>=w+radius or y>=h+radius: continue
                lv=((.22,.44,.85)[lev])*255*(.14+mass**2)*(.73+.27*cos(t*8+g*27))
                if radius>1.9:
                    d.ellipse((x-radius,y-radius,x+radius,y+radius),fill=int(lv*.55),outline=int(lv),width=max(1,int(radius*.25)))
                else: scatter(d,(x,y),int(lv),radius)
            q=np.asarray(base.filter(ImageFilter.GaussianBlur(max(.43,br*h*scale))),dtype=F)*(power/255)
            self.light(np.s_[:,:],hue,q)
    def print(self,bloom=.21,grain=1.32,vig=.65,white=205,halation=.008):
        # Optical flare only from bright details. Slight roll-off retains bright silhouettes.
        if bloom:
            r,g,b=self.data
            l=.27*r+.55*g+.18*b
            a=ss(83,208,l)
            w,h=max(1,self.w//4),max(1,self.h//4)
            for p in self.data:
                halo=im8(p*a).resize((w,h),Image.Resampling.BILINEAR)
                halo=halo.filter(ImageFilter.GaussianBlur(h*halation))
                p+=np.asarray(halo.resize((self.w,self.h),Image.Resampling.BILINEAR),dtype=F)*bloom
        v=(self.vignette-1)*vig+1
        q=grain*np.roll(self.grain,(self.f*127,self.f*349),(0,1))
        out=np.empty((self.h,self.w,3),np.uint8)
        for c,p in enumerate(self.data):
            y=p*v
            bright=np.maximum(y-white,0)
            y-=bright*bright/(bright+(260-white))
            out[:,:,c]=np.clip(y+.5+q,0,255)
        return out
