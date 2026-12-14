"""The earlier shot is a live, wet photographic print on a horizontal plane."""
import math

F = 2.15
ZPRINT = .022
PICTURE = .799
HALF = PICTURE * 8 / 9

def ease(a,b,t):
    t=min(1.,max(0.,(t-a)/(b-a)))
    return t*t*(3.-2.*t)

class Path:
    def __init__(self,t):
        self.t=t
        self.h=(PICTURE+ZPRINT/F+.68*(1-math.exp(-(t/36)**1.52))
                +.31*(1-math.exp(-(t/93)**1.9))+.22*ease(69,160,t))
        self.x=.062*ease(0,23,t)-.123*ease(23,67,t)+.113*ease(63,120,t)
        self.y=-.952+.80*ease(8,47,t)+.15*ease(38,84,t)-.033*ease(95,147,t)
        self.px=.013*math.sin(.151*t)*ease(0,15,t)*(1-ease(30,45,t))
        self.py=-.952+.984*ease(13,48,t)
        self.roll=-.148*ease(0,42,t)+.274*ease(39,125,t)-.055*ease(120,170,t)
        self.tilt=.287*ease(48,102,t)+.119*ease(105,143,t)
        self.ca,self.sa=math.cos(self.roll),math.sin(self.roll)
        self.ct,self.st=math.cos(self.tilt),math.sin(self.tilt)
    def project(self,x,y,z=0):
        d=F*self.h-(y-self.y)*self.st-z*self.ct
        u,v=(x-self.x)*F/d,((y-self.y)*self.ct-z*self.st)*F/d
        return u*self.ca-v*self.sa,v*self.ca+u*self.sa
    def track(self):
        if self.t==0:return .5,.5,1,0
        x,y=self.project(self.px,self.py,ZPRINT)
        return .5+x*9/16,.5+y,PICTURE/(self.h-ZPRINT/F),math.degrees(self.roll)

if __name__=='__main__':
    for n in range(48):print(*Path(n).track())
