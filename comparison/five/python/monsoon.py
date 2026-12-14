"""Monsoon Matinee. A rain-soaked Art Deco cinema and a Mumbai auto."""
from math import sin,cos,atan,exp,pi,tau,sqrt,hypot
from random import Random
import numpy as np
from PIL import Image,ImageFilter,ImageChops
from ink import Canvas

F=1310.
H=573.
V=765.
CAM=.54

def blend(a,b,u): return a+(b-a)*u
def rgb(a,b,u): return tuple(blend(x,y,u) for x,y in zip(a,b))
def pt(a,b,u): return blend(a[0],b[0],u),blend(a[1],b[1],u)
def sat(t): return max(0,min(1,t))
def smooth(t):
    t=sat(t)
    return t*t*(3-2*t)

def lamp(d,x,y,r,c,alpha):
    d.grad((x,y,0,x,y,r),(0,(*c,alpha)),(.16,(*c,alpha*.59)),(.47,(*c,alpha*.19)),(1,(*c,0)))
    d.circle(x,y,r)

def facade(d,x1,x2,y1,y2,z1,z2,c):
    d.poly([(x1,y1),(x2,y2),(x2,z2),(x1,z1)],c)

def palm(d,x,y,k,phase,col):
    r=Random(phase)
    d.push()
    d.translate(x,y)
    d.scale(k)
    d.line([(0,0),(15,-95,83,-214,35,-365)],col,13)
    d.line([(4,-3),(7,-92,75,-221,35,-365)],(8,33,45,.65),6)
    d.translate(35,-365)
    for i in range(13):
        theta=i*tau/13+r.uniform(-.15,.15)
        L=r.uniform(127,188)
        sx,sy=L*cos(theta),L*.81*sin(theta)
        trail=r.uniform(60,141)
        def branch(t):
            return sx*t + 24*t*t,sy*t + trail*t**2
        d.line([(0,0),(sx/3,sy/3,2*sx/3+8,2*sy/3+trail/3,*branch(1))],col,3.4)
        for j in range(25):
            u=(j+.35)/25
            a,b=branch(u)
            for side in (-1,1):
                L=r.uniform(.33,.89)*sin(pi*u)**.71
                e=(a+L*(sx*.31+side*sy*.23)+7,b+L*(37+abs(sy)*.12+side*sx*.14))
                d.poly([(a,b),(a+3+sx*.06,b+sy*.06),e],col)
    d.pop()

def downtown(w,h):
    d=Canvas(w,h)
    d.grad((0,0,0,702),(0,(15,35,71)),(.52,(70,115,151)),(.85,(174,191,187)),(1,(111,159,170)))
    d.paint()
    r=Random(271)
    # The skyline dissolves into successive screens of rain.
    for j in range(3):
        x=-80
        while x<1960:
            dx=r.uniform(72,187)
            y=r.uniform(305,503)+j*44 - (.23+.09*j)*abs(x-V)
            if j==2 and -80<x<430: y-=182
            col=rgb((79,126,152),(21,53,85),.17+j*.3+r.uniform(-.09,.15))
            d.box(x,y,dx+4,620-y,col)
            d.box(x-4,y+3,dx+7,6,rgb(col,(5,22,38),.41))
            d.box(x+12,y-22,dx*.4,27,col)
            if r.random()<.65:
                d.box(x+dx*.64,y-47,dx*.23,47,col)
                d.line([(x+dx*.75,y),(x+dx*.75,y-72)],col,2)
            for floor in range(12):
                ly=y+20+floor*34
                if ly>595: break
                for k in range(4):
                    start=x+dx*(.075+.218*k)
                    lit=r.random()
                    c=rgb(col,(255,179,97),r.uniform(.34,.89)) if lit<.21 else rgb(col,(4,29,55),.24+r.random()*.48)
                    d.box(start,ly,dx*.104,18,c)
                    d.box(start+dx*.047,ly,1.7,18,col)
                if floor%2==0 and j:
                    d.box(x-3,ly+20,dx+6,4,rgb(col,(4,20,42),.5))
                    d.box(x-3,ly+23,dx+6,3,rgb(col,(143,190,209),.18))
            x+=dx
        d.grad((0,218,0,628),(0,(105,151,185,0)),(1,(154,187,194,.54)))
        d.box(0,180,1920,465)
    palm(d,973,586,.82,553,(29,69,86,.9))
    palm(d,494,579,.89,82,(30,70,84,.92))
    palm(d,402,584,1.16,281,(17,47,63))
    # Utility poles, street lamps and bowing cable runs.
    for i,x in enumerate((618,496,275)):
        top=355-177*i
        d.line([(x,604),(x-18,top)],(19,37,49),8+i*4)
        for j in range(3):
            d.box(x-55,top+18+j*25,86,6,(21,41,57))
            for h1 in range(3): d.box(x-48+h1*33,top+10+j*25,7,13,(21,41,57))
        for a in (-39,-12,13):
            d.line([(x+a,top+15),(x+39,top+185,620,356,734,518)],(14,37,54,.8),1.9+i*.59)
    for i in range(6):
        y=72+i*16
        d.line([(-5,y-96),(440,y+107,678,y+176,1240,y-104)],(15,36,54,.77),2.4 if i!=1 else 5.2)
    for x,y in [(686,437),(547,309),(994,312)]:
        d.line([(x-18,589),(x-18,y+38),(x-18,y+8,x-11,y,x+25,y)],(33,52,60),4)
        d.oval(x+20,y+2,14,5,(255,222,127))
        lamp(d,x+20,y,81,(255,201,99),.52)
    for i in range(25):
        x=r.uniform(582,975)
        y=r.uniform(542,602)
        c=r.choice([(252,95,44),(245,205,138),(221,242,238)])
        lamp(d,x,y,28,c,.63)
        d.circle(x,y,r.uniform(2,7),c)
    d.poly([(0,651),(648,592),(912,590),(1920,691),(1920,1080),(0,1080)],(20,44,63))
    return d.image().filter(ImageFilter.GaussianBlur(max(.43,2.8*w/1920)))

def person(d,x,y,k,col,umbrella=None,flipped=False):
    d.push()
    d.translate(x,y)
    d.scale(-k if flipped else k,k)
    d.oval(0,-128,10,13,col)
    if flipped:
        d.oval(-5,-128,10.8,15,col)
        d.oval(-14,-126,5.4,6,col)
        d.poly([(-15,-98),(-25,-6),(18,-6),(14,-101)],col)
        d.line([(2,-111),(-8,-94),(-18,-77),(-21,-23)],(111,65,41),2)
    else:
        d.line([(-8,-50),(-12,-33),(-14,-8)],col,12)
    d.line([(2,-120),(-2,-88)],col,11)
    d.poly([(-14,-109),(-7,-117,8,-118,13,-108),(18,-55),(-19,-55)],col)
    d.line([(-10,-59),(-13,-33),(-16,-4),(-10,-4)],col,9)
    d.line([(9,-59),(10,-31),(19,-3),(24,-3)],col,9)
    d.line([(10,-105),(19,-90),(22,-107)],col,8)
    d.line([(-12,-106),(-20,-73)],col,7)
    if umbrella:
        d.line([(22,-97),(19,-174)],(12,31,41),2)
        d.poly([(-42,-136),(-31,-178,59,-187,78,-145),
                (61,-149,49,-148,41,-142),(22,-147,10,-146,-1,-140),(-20,-144,-31,-141,-42,-136)],umbrella)
        d.line([(-42,-136),(-31,-178,59,-187,78,-145)],(230,195,155,.62),1.7)
        d.line([(18,-169),(27,-171,39,-160,41,-142)],(18,35,42,.52),1.4)
    d.pop()

def market(d):
    r=Random(4127)
    # Receding fruit merchants with low scalloped cloth awnings.
    for idx,(x,X,K,col) in enumerate([(504,682,.344,(34,92,109)),(290,538,.56,(174,58,49)),(-81,353,.97,(26,91,104))]):
        def roof(v): return 540 - (770-v)*.373
        def floor(v): return 575 + (754-v)*.199
        def y(v,z): return blend(roof(v),floor(v),z)
        facade(d,x,X,roof(x),roof(X),floor(x),floor(X),(13,27,40))
        for i in range(16):
            a=blend(x,X,i/16)
            b=blend(x,X,(i+1)/16)
            facade(d,a,b,roof(a),roof(b),floor(a),floor(b),r.choice([(12,22,33),(16,28,34),(26,36,42)]))
            if i%3==1:
                d.box(a,y(a,.27),23*K,130*K,(88,53,35))
                d.box(a+4*K,y(a,.29),12*K,71*K,(241,136,49,.78))
        for j in range(4):
            xx=blend(x,X,.11+j*.26)
            yy=roof(xx)+65*K
            d.line([(xx,roof(xx)),(xx,yy)],(7,20,23),2.8*K)
            d.oval(xx,yy+8*K,9*K,14*K,(255,222,133))
            lamp(d,xx,yy,122*K,(254,141,35),.89)
            d.poly([(xx-28*K,yy),(xx+28*K,yy),(xx+9*K,yy-18*K),(xx-9*K,yy-18*K)],(34,39,33))
        for j in range(7):
            xx=blend(x,X,.073+j*.144)
            yy=roof(xx)+35*K
            for s in range(13):
                d.circle(xx+r.uniform(-4,4)*K,yy+s*5.3*K,r.uniform(3,6)*K,r.choice([(250,146,33),(193,42,35),(209,91,29)]))
        sl=K*145
        for j in range(15):
            a=blend(x,X,j/15)
            b=blend(x,X,(j+1)/15)
            c=col if j%2 else rgb(col,(220,195,137),.43)
            d.poly([(a-sl,roof(a)-139*K),(b-sl,roof(b)-139*K),(b,roof(b)),(a,roof(a))],c)
            d.line([(a-sl,roof(a)-139*K),(a,roof(a))],(142,199,202,.37),1.5)
            d.poly([(a,roof(a)),(b+.4,roof(b)),(b,roof(b)+38*K),
                    ((a+b)*.5,roof(a)+54*K,a,roof(a)+45*K,a,roof(a)+32*K)],rgb(c,(17,20,35),.31))
            d.line([(a,roof(a)+3),(b,roof(b)+3)],(129,193,193,.72),3)
        for i in (0,.69,.994):
            a=blend(x,X,i)
            d.line([(a,roof(a)+12*K),(a-5*K,floor(a))],(11,24,33),10*K)
            d.line([(a+4*K,roof(a)+12*K),(a,floor(a))],(135,100,72),1.9*K)
        if idx==2:
            person(d,207,691,1.36,(18,28,29))
            d.line([(206,526),(216,523,221,534,221,541)],(244,145,50),2.2)
        for j in range(5):
            a=blend(x,X,.016+.195*j)
            b=blend(x,X,.198+.195*j)
            facade(d,a,b,floor(a)-98*K,floor(b)-91*K,floor(a)-12*K,floor(b)-8*K,(46,38,29))
            for k in range(5):
                yy=floor(a)-(90-k*16)*K
                d.line([(a,yy),(b,yy-9*K)],(103,67,40),4*K)
            c=r.choice([(222,88,24),(163,52,54),(236,160,47),(96,129,52)])
            for k in range(57):
                u=r.random()
                xx=blend(a,b,u)
                yy=floor(xx)-K*(87+r.random()*39*sin(u*pi))
                rr=K*r.uniform(4,10)
                d.circle(xx,yy,rr,rgb(c,(41,24,12),r.random()*.66))
                d.circle(xx-rr*.28,yy-rr*.32,rr*.34,rgb(c,(255,207,104),.38))
            d.line([(a,floor(a)-78*K),(b,floor(b)-78*K)],(152,116,70),6*K)
    person(d,427,647,.82,(11,27,34),(135,39,42),True)
    person(d,583,618,.48,(16,29,47),(26,53,81))
    palm(d,18,718,1.77,21,(11,27,37))

def cinema(d):
    # Curving tower, stone bands and illuminated ribs above the canopy.
    bg=(77,68,74)
    facade(d,984,1920,329,-230,620,737,bg)
    facade(d,985,1920,323,-255,348,-188,(32,54,67))
    facade(d,986,1920,316,-283,324,-249,(135,153,153))
    for k in range(13):
        x=984+((k+1)/13)**1.51*934
        dx=25+.057*(x-984)
        y=350-(x-984)*.594
        d.box(x,y,dx,620-y,(50,48,54))
        for i in range(3):
            d.box(x+dx*(.06+.33*i),y+6,dx*.214,607-y,(33,63,80))
            d.box(x+dx*(.26+.33*i),y+5,dx*.038,607-y,(245,171,90))
        d.line([(x-8,y),(x-8,618)],(186,172,139,.94),6)
    for i in range(4):
        y=382+i*43
        facade(d,975,1920,y,y-498,y+7,y-479,(171,149,120))
    d.grad((1266,0,1661,0),(0,(55,59,71)),(.22,(121,103,87)),(.8,(191,162,124)),(1,(87,74,74)))
    d.box(1287,-25,416,448)
    for x in (1297,1325,1662,1691):
        d.box(x,-1,9,373,(39,63,69))
        d.box(x+8,-1,8,373,(192,156,100))
    d.box(1356,-1,289,401,(27,60,78))
    for i in range(11):
        x=1362+26*i
        d.box(x,0,11,338,(5,37,57))
        d.box(x+4,0,5,334,(232,150,67))
        d.box(x+6,0,2,329,(255,223,141))
    for x in (1468,1497,1526):
        d.box(x,0,17,323,(179,67,42))
        d.box(x+4,0,7,322,(248,165,79))
    # Recessed box office and warm brass-and-glass doors under the canopy.
    def sill(x): return 594+(x-903)*.123
    facade(d,962,1920,485,351,sill(962),sill(1920),(34,32,41))
    a=966.
    idx=0
    while a<1920:
        b=a+33+(a-962)*.102
        y1,y2=sill(a),sill(b)
        t1,t2=491-.143*(a-960),491-.143*(b-960)
        if idx%4==0:
            facade(d,a,b,t1,t2,y1,y2,(45,35,35))
            facade(d,a,a+.28*(b-a),t1,t2,y1,y1+2,(107,59,37))
            d.line([(a,t1),(a,y1-2)],(236,165,78),2.5)
            d.line([(b-4,t2),(b-4,y2-2)],(185,89,34),3)
            lamp(d,(a+b)*.5,blend(t1,y1,.54),(b-a)*1.15,(241,111,22),.37)
        else:
            d.grad((0,t1,0,y1),(0,(154,62,24)),(.5,(255,194,96)),(1,(161,70,28)))
            facade(d,a,b,t1,t2,y1-7,y2-7,None)
            d.line([(a,t1),(a,y1)],(22,31,34),5)
            d.line([(b,t2),(b,y2)],(65,38,27),3)
            d.line([(a,blend(t1,y1,.42)),(b,blend(t2,y2,.42))],(98,53,24),6)
            for u in (.19,.76):
                x=blend(a,b,u)
                d.line([(x,blend(t1,y1,.47)),(x,blend(t1,y1,.88))],(119,66,25),2.6)
                d.line([(x-3,blend(t1,y1,.64)),(x-3,blend(t1,y1,.78))],(255,225,134),3)
            for k in range(8):
                x=blend(a,b,k/7)
                d.line([((a+b)*.5,blend(t1,y1,.43)),(x,blend(t1,y1,.19))],(110,60,27),2)
        idx+=1
        a=b
    for i in range(3):
        facade(d,945-9*i,1920,599+i*4,717+9*i,602+i*4,726+9*i,(102,66,42) if i%2 else (25,39,46))
    for x,k,c in ((1159,.69,0),(1340,.81,0),(1578,1.14,0),(1630,1.21,1),(1835,1.39,0),(1881,1.47,1)):
        person(d,x,sill(x),k*(.754 if c else .867),(26+14*c,23,31),None,c==1)
    for x in (1286,1730):
        k=(x-680)/925
        d.box(x-28*k,sill(x)-47*k,56*k,48*k,(43,34,30))
        for i in range(25):
            a=i*.27
            dx=cos(a)*65*k
            dy=sin(a)*39*k
            y=sill(x)-35*k
            d.poly([(x,y),(x+.39*dx,y-76*k+dy,x+dx,y-84*k+dy,x+dx,y-66*k+dy),
                    (x+.27*dx,y-50*k+dy,x+7*k,y-39*k,x,y)],(12,42+18*sin(i),36))

def canopy(d,t):
    # Sweeping cantilever with chaser strings following the curved fascia.
    def rim(u,h):
        x=931+1300*u
        y=431-498*u+286*u*u
        return x,y+h*(62+104*u)
    def band(a,b,col):
        A=[rim(j/64,a) for j in range(65)]
        B=[rim(j/64,b) for j in range(64,-1,-1)]
        d.poly(A+B,col)
    d.poly([rim(j/64,1) for j in range(65)]+[(2210,444),(1920,494),(980,542)],(54,31,25))
    for i in range(5):
        v=(i+.31)/5
        for j in range(29):
            u=.011+j/34
            x,y=rim(u,1)
            x+=v*109
            y+=v*(39+65*u)
            r=1.2+4.5*u
            d.oval(x,y,r*1.31,r*.61,(248,177,86))
            if (i+j)%3==0: lamp(d,x,y,8*r,(255,134,49),.5)
    band(-.091,1.11,(30,25,30))
    band(-.06,1.06,(114,40,28))
    for a,b,c in [(-.075,-.032,(255,160,77)),(.02,.17,(54,31,27)),(.18,.23,(242,149,63)),(.24,.764,(128,32,30)),(.75,.8,(249,174,77)),(.83,1.02,(44,24,25)),(1.035,1.068,(230,146,66))]:
        band(a,b,c)
    for i in range(43):
        u=.011+i*.019
        w=.0071+.006*u
        d.poly([rim(u-w,.46),rim(u,.31),rim(u+w,.46),rim(u,.63)],(215,101,38))
        d.poly([rim(u-w*.68,.46),rim(u,.35),rim(u+w*.68,.46),rim(u,.57)],(121,34,27))
    # Central winged sun emblem with no type.
    px,py=rim(.49,.491)
    d.push()
    d.translate(px,py)
    d.rotate(-.171)
    for j in range(3):
        ext=248-28*j
        d.box(-ext,-26+20*j,ext*2,9,(239,142,61))
        d.box(-ext,-26+20*j,ext*2,2.4,(255,220,146))
    d.circle(0,0,99,(67,30,18))
    d.circle(0,0,94,(238,157,64))
    d.circle(0,0,87,(88,18,22))
    for i in range(22):
        u=i*tau/22
        d.poly([(0,0),(80*cos(u),80*sin(u)),(66*cos(u+.14),66*sin(u+.14))],(255,188,82))
    d.circle(0,0,45,(109,36,17))
    d.circle(0,0,39,(255,185,87))
    d.circle(0,0,32,(246,93,35))
    lamp(d,0,0,102,(255,157,56),.6)
    d.pop()
    for i in range(64):
        u=(exp(i*.018)-1)*.424
        if u>.85: continue
        if .414<u<.563: continue
        for row in (0,1):
            x,y=rim(u,.106+.818*row)
            r=2.27+5.4*u
            f=(.5+.5*cos(i*1.18 - 12*t + row*.23))**2.2
            d.circle(x,y,r*1.42,(43,21,20))
            lamp(d,x,y,r*(5.2+5*f),(255,126,30),.46+.53*f)
            d.circle(x,y,r,rgb((187,96,38),(255,255,211),min(1,.16+1.02*f)))
            d.circle(x-1,y-r*.22,r*.52,(255,238,186,.25+.75*f))
    for i in range(28):
        a=i*tau/28
        x,y=px+91*cos(a),py+91*sin(a)
        c=.5+.5*cos(5*a-10*t)
        d.circle(x,y,3.9,(255,134+115*c,70+105*c))
        if c>.58: lamp(d,x,y,20,(255,194,86),c*.66)

class Auto:
    """Body coordinates are lateral, vertical, longitudinal metres from the front wheel."""
    def __init__(self,t):
        a=max(0,t-3)
        self.t=t
        self.z=3.72+3.34*(4-t)
        self.x=.54-.055*t-.41*a*a-.052*a**3
        self.yaw=atan((.055+.82*a+.156*a*a)/3.34)
        self.c,self.s=cos(self.yaw),sin(self.yaw)
        dt=max(t-4,0)
        self.bump=.009*sin(19*t)+.006*sin(37*t) - .076*sin(dt*24)*exp(-dt*6.6)
        self.size=F/max(.15,self.z)
        self.active=t<5.35
    def P(self,u,y,v):
        f=F/max(.13,self.z+v*self.c-u*self.s)
        return V+f*(self.x+u*self.c+v*self.s),H+f*(CAM-y)
    def B(self,u,y,v):
        return self.P(u,y+self.bump+.012*u*sin(self.t*14),v)
    def wheel(self,d,u,v,rad):
        p=self.P
        x,y=p(u,0,v)
        f=(y-H)/CAM
        if x<-1.3*f or x>1920+1.3*f: return
        d.oval(x,y,rad*f*.94,rad*f*.18,(3,9,14,.72))
        def arc(u,a,r=rad):
            return p(u,rad+r*sin(a),v+r*cos(a))
        far = [arc(u-.083,j*tau/54) for j in range(54)]
        near = [arc(u+.083,j*tau/54) for j in range(54)]
        d.poly(far,(10,17,21))
        for j in range(54):
            a=j/54*tau
            col=rgb((4,9,12),(61,64,58),max(0,(sin(a)+.11))*.69)
            d.poly([far[j-1],far[j],near[j],near[j-1]],col)
            d.line([far[j-1],near[j-1]],col,max(1,f*.005))
        for j in range(44):
            a=j*tau/44-self.z/rad
            if cos(a)>0: continue
            d.line([arc(u-.077,a),arc(u,a+.095),arc(u+.076,a)],(48,57,59,.91),max(.5,.005*f))
        d.poly(near,(13,18,20))
        def disk(r,c):
            d.poly([arc(u+.087,j*tau/40,r*rad) for j in range(40)],c)
        disk(.81,(34,39,41))
        disk(.72,(7,11,14))
        disk(.56,(162,149,112))
        disk(.49,(45,51,48))
        for j in range(8):
            a=j*tau/8-self.z/rad
            d.line([arc(u+.089,a,.11*rad),arc(u+.089,a,.49*rad)],(126,123,106),max(.8,f*.018))
        disk(.22,(228,170,66))
        disk(.14,(8,12,17))
    def shell(self,d):
        if not self.active: return
        P=self.B
        f=min(self.size,1550.)
        amber=(249,168,24)
        deep=(8,15,21)
        wet=(53,70,71)
        def poly(a,c): d.poly([P(*p) for p in a],c)
        def line(a,c,k): d.line([P(*p) for p in a],c,max(.46,f*k))
        def wall(a,c,u=.667): poly([(u,y,v) for y,v in a],c)
        def wallline(a,c,k,u=.671): line([(u,y,v) for y,v in a],c,k)
        self.wheel(d,-.59,1.87,.253)
        # Floor, back panel, open passenger bay and step.
        poly([(-.65,.28,.34),(.66,.28,.34),(.66,.28,2.29),(-.65,.28,2.29)],(9,17,24))
        wall([(.27,.48),(1.53,.4),(1.43,2.37),(.37,2.37)],(10,22,27),-.655)
        poly([(-.64,.38,2.33),(.67,.38,2.33),(.67,1.61,2.26),(-.66,1.61,2.26)],(23,28,31))
        wall([(.55,.59),(.53,2.32),(1.54,2.3),(1.59,.45)],(11,19,25),.48)
        wall([(.44,.59),(.67,.66),(.68,1.91),(.38,1.91)],(39,30,27),.5)
        wall([(.78,.36),(1.47,.36),(1.67,.47),(1.57,2.29),(.85,2.32)],(11,20,25),.076)
        # Seated passenger, saffron shawl and dark hair.
        wall([(.62,1.89),(.95,1.88),(1.15,1.76),(1.2,1.58),(.91,1.48),
              (.68,1.18),(.53,1.2),(.54,1.66)],(144,42,30),.544)
        wallline([(.65,1.65),(.9,1.71),(1.15,1.63),(.87,1.5),(.66,1.32)],(231,137,59),.02,.55)
        wall([(.65,.46),(.82,.9),(1.17,.84),(1.27,.6),(1.18,.54),(.91,.48)],(158,118,61),.45)
        wallline([(.91,.83),(.94,.64),(.83,.49)],(108,65,31),.036,.456)
        wall([(.3,.23),(.32,2.39),(.71,2.39),(.8,1.77),(.7,1.31),(.29,1.17)],deep)
        wall([(.87,1.73),(1.42,1.94),(1.68,1.76),(1.59,2.32),(1.34,2.39),(.65,2.39),(.66,1.72)],(17,26,28))
        wall([(.3,.22),(.28,1.64),(.35,1.67),(.41,1.46),(.42,.3)],(38,47,43))
        wallline([(.33,.23),(.33,1.52)],(202,163,98),.013)
        wallline([(.82,.54),(.74,.97),(.78,1.72),(.8,2.41)],(255,159,32),.031)
        wallline([(.88,1.71),(.91,2.32),(1.5,2.29)],(110,99,69),.013)
        wallline([(.32,1.09),(1.54,1.08)],(45,52,47),.052)
        wallline([(.31,1.06),(1.5,1.05)],(183,142,75),.012)
        wallline([(.7,2.34),(1.24,2.34),(1.54,2.22)],(225,154,70),.016)
        for k in range(4):
            wallline([(.71,.58+k*.48),(1.39,.55+k*.48)],(95,105,94,.66),.009)
        self.wheel(d,.62,1.87,.253)
        mural=[(.72,.3+.322*sin(pi*i/26),1.87-.362*cos(pi*i/26)) for i in range(27)]
        line(mural,(12,19,22),.095)
        line(mural,(141,114,78),.016)
        # Sloping black rain hood, yellow visor and sewn ribs.
        wall([(1.38,.35),(1.68,.38),(1.756,.64),(1.76,2.18),(1.7,2.35),(1.48,2.4),
              (1.31,2.4),(1.32,1.84),(1.52,1.68),(1.52,.66),(1.31,.54)],(16,25,30))
        wallline([(1.47,.45),(1.62,.62),(1.63,2.17),(1.54,2.33)],(71,81,70),.017)
        wallline([(1.42,.43),(1.57,.63),(1.57,2.18),(1.52,2.34)],(204,144,50),.018)
        wallline([(1.69,.62),(1.71,2.18)],(224,181,93),.009)
        wall([(1.41,.3),(1.71,.46),(1.62,.94),(1.5,.99),(1.47,.61)],(210,132,22))
        wallline([(.38,.42),(.45,.48),(1.47,.49)],(19,26,24),.077)
        wallline([(.4,.41),(.5,.455),(1.47,.456)],(255,188,60),.012)
        wall([(.37,2.39),(.46,2.39),(.47,2.21),(.37,2.21)],(251,56,18))
        # Shallow windscreen and wraparound front body. Depth increases at shoulders.
        def front(u,y,off=0):
            return P(u,y,.018+max(0,y-.78)*.39+.61*u*u+off)
        def slab(a,c): d.poly([front(*p) for p in a],c)
        def trim(a,c,k): d.line([front(*p) for p in a],c,max(.37,k*f))
        def band(at1,at2,left,right,c,dx=0):
            d.poly([front(blend(-left,left,j/24),at1,dx) for j in range(25)]+
                   [front(blend(right,-right,j/24),at2,dx) for j in range(25)],c)
        def rim(y,left,c,k,off=0): trim([(blend(-left,left,j/24),y,off) for j in range(25)],c,k)
        band(.25,.73,.51,.666,(6,14,18))
        band(.44,.82,.63,.685,(16,24,25))
        poly([(.609,.36,.23),(.675,.37,.47),(.68,1.51,.62),(.594,1.59,.37)],(16,29,32))
        band(.74,1.48,.68,.611,amber)
        band(.831,1.493,.64,.574,(14,37,43),-.008)
        # Driver in the cabin, seen through rain-streaked safety glass.
        slab([(-.45,.85),(-.37,1.074),(-.16,1.165),(.13,1.16),(.35,1.073),(.44,.851)],(142,100,51))
        slab([(-.12,1.158),(-.085,1.087),(0,1.035),(.087,1.089),(.124,1.169)],(62,45,34))
        slab([(-.135,1.181),(-.084,1.073),(-.235,1.025),(-.176,1.132)],(236,170,92))
        slab([(.135,1.181),(.062,1.071),(.205,1.029),(.166,1.133)],(227,157,81))
        a,b=front(-.016,1.265)
        k=f*.884
        d.oval(a,b,.111*k,.146*k,(93,62,41))
        d.oval(a-.019*k,b-.081*k,.124*k,.092*k,(12,24,26))
        d.oval(a+.101*k,b-.036*k,.027*k,.071*k,(21,27,26))
        d.oval(a+.005*k,b+.059*k,.064*k,.017*k,(38,28,23))
        d.oval(a+.011*k,b+.08*k,.039*k,.008*k,(159,95,56))
        d.oval(a+.022*k,b+.123*k,.054*k,.013*k,(47,26,24))
        d.oval(a-.108*k,b+.015*k,.022*k,.033*k,(122,79,46))
        d.line([(a-.035*k,b-.019*k),(a-.086*k,b-.026*k)],(23,28,24),.009*k)
        d.line([(a+.019*k,b-.018*k),(a+.073*k,b-.027*k)],(23,28,24),.008*k)
        d.line([(a+.07*k,b-.035*k),(a+.055*k,b+.028*k),(a+.077*k,b+.08*k)],(207,147,76),.011*k)
        for s in (-1,1):
            d.oval(a+.046*s*k,b+.005*k,.028*k,.009*k,(29,29,22))
            d.oval(a+.017*k+.046*s*k,b+.006*k,.004*k,.003*k,(216,179,119))
        trim([(-.43,.9),(-.31,.935),(-.12,.885),(.13,.885),(.32,.935),(.45,.904)],(12,22,24),.038)
        for s in (-1,1):
            trim([(.287*s,.926),(.324*s,.932)],(119,78,46),.066)
        trim([(-.25,1.044),(-.35,.997),(-.325,.961)],(105,64,35),.061)
        trim([(.25,1.041),(.321,.982),(.327,.936)],(118,74,35),.071)
        for x in (-.31,.311):
            trim([(x-.023,.946),(x+.027,.941)],(128,85,43),.051)
        # Reflect the bright cinema ribs in the windscreen.
        for j in range(7):
            x= -.62+.167*j+.025*sin(self.t*3+j)
            slab([(x,.838),(x+.045,.838),(x+.175,1.492),(x+.092,1.492)],(151,181,177,.145 if j<5 else .29))
        slab([(-.631,.833),(-.573,1.485),(.573,1.485),(.632,.836)],(33,108,132,.29))
        for s in (-1,1):
            trim([(.644*s,.822),(.621*s,1.36),(.558*s,1.493)],deep,.032)
            trim([(.664*s,.814),(.645*s,1.364),(.574*s,1.501)],(255,192,54),.021)
            # Stalk and convex side mirror.
            A=front(s*.638,1.057)
            X,Y=P(s*.799,1.165,.16)
            d.line([A,(X,Y+.02*f)],deep,.015*f)
            d.oval(X,Y,.051*f,.069*f,(16,23,24))
            d.oval(X,Y,.046*f,.063*f,(95,113,111))
            d.oval(X-.006*f,Y+.008*f,.042*f,.054*f,(20,39,46))
        rim(.823,.665,(32,30,24),.032)
        rim(1.473,.593,deep,.028)
        # A wiper sweeps a short arc, hinged at the lower edge.
        theta=1.04*sin(8.2*self.t)
        trim([(-.21,.839),(-.21+.33*sin(theta),.84+.33*cos(theta))],(5,12,16),.017)
        trim([(-.21+.175*sin(theta),.85+.175*cos(theta)),(-.21+.507*sin(theta),.85+.507*cos(theta))],(4,11,16),.025)
        r=Random(324)
        for j in range(138):
            u=r.uniform(-.58,.58)
            y=.86+((r.random()-.038*self.t*(1+.16*j%1))%.581)
            if (u+.21)**2+(y-.84)**2<.46**2 and j%3: continue
            trim([(u,y),(u-.002,y-.016)],(189,221,220,.44),r.uniform(.001,.004))
        band(1.483,1.625,.67,.693,(240,161,17))
        band(1.621,1.694,.705,.65,(206,118,17))
        band(1.681,1.73,.658,.535,(20,29,31))
        band(1.73,1.765,.55,.38,(28,43,51))
        rim(1.695,.66,(53,41,21),.025)
        rim(1.619,.698,(255,211,84),.015)
        rim(1.532,.674,(255,224,119),.011)
        rim(1.484,.658,deep,.039)
        rim(.728,.679,(251,160,26),.032)
        rim(.67,.663,(173,135,72),.011)
        rim(.312,.55,(70,100,104),.014)
        for j in range(5):
            rim(.5-j*.03,.272,(66,84,80),.011)
        for s in (-1,1):
            slab([(.543*s,.277),(.62*s,.301),(.668*s,.655),(.59*s,.603)],(42,61,62))
            trim([(.55*s,.29),(.60*s,.437),(.632*s,.622)],(201,158,83),.015)
            x,y=front(s*.497,.609)
            d.oval(x,y,.083*f,.054*f,(7,15,17))
            d.oval(x,y,.073*f,.041*f,(204,110,31))
            d.oval(x,y,.059*f,.03*f,(255,193,75))
            lamp(d,x,y,.15*f,(252,106,33),.72)
        # The visibly single front wheel and sprung mudguard sit below the nose.
        self.wheel(d,0,0,.246)
        poly([(-.158,.351,-.29),(-.17,.384,-.177),(-.132,.511,.037),(.16,.512,.068),(.185,.367,-.154),(.153,.332,-.29)],(13,24,28))
        line([(-.161,.365,-.281),(-.114,.392,-.298),(0,.406,-.302),(.095,.393,-.295),(.168,.345,-.27)],(137,170,165),.012)
        line([(-.182,.365,-.273),(-.069,.352,-.287),(.071,.354,-.287),(.167,.339,-.27)],amber,.017)
        for s in (-1,1):
            line([(.097*s,.217,-.095),(.1*s,.346,-.096)],(123,153,150),.017)
        x,y=self.light()
        for rad,col in ((.129,(5,14,21)),(.114,(190,155,93)),(.104,(76,78,67)),(.091,(255,205,112)),(.078,(255,246,200))):
            d.circle(x,y,f*rad,col)
        lamp(d,x,y,f*.68+17,(255,164,56),.66)
        lamp(d,x,y,f*.28+12,(255,230,160),.88)
        d.circle(x,y,f*.057,(255,255,231))
    def light(self):
        return self.B(0,.603,-.159)

def flood(art,overlay,car,t,w,h):
    # Specular reflection, disturbed by capillary wind waves and the wheel's wake.
    sx=w/1920
    sy=h/1080
    start=int(sy*565)
    X=(np.arange(w,dtype='f')+.5)[None,:]/sx
    Y=(np.arange(start,h,dtype='f')+.5)[:,None]/sy
    curb=np.maximum(np.maximum(0,.20*(648-X)),.127*(X-874))+607
    z=np.clip(Y-curb,0,None)
    a=np.clip((Y-573)/425,.085,1.5)
    u=(X-641)*.017
    v=465*np.log(1+.005*(Y-548))
    sw=np.sin(v*.24 + u*2 - 3*t)
    jitter=np.sin(v*.77 + 1.15*np.sin(u*1.45+t*5.4) + .33*u - t*6.2)
    jitter+=np.sin(v*1.42-1.7*u+4*t+sw)*.58
    jitter+=np.cos(v*2.3+.6*u-7.6*t+1.86*np.sin(v*.31+u*2))*.64
    jitter+= .54*np.sin(v*3.12-u*3+.34*sw+6*t)
    wake=0
    if t>4:
        dt=t-4
        r=np.sqrt((X-715)**2+((Y-763)*4.57)**2)
        trail=(r-594*dt)
        wake=np.exp(-((trail+155)/231)**2)*np.sin(.09*trail+1.1*sw)*(1.96-.28*dt)
        wake+=np.exp(-((r-756*dt)/45)**2)*.96
        wake+=np.exp(-((r-331*dt)/317)**2)*np.sin(.066*r-23*dt+sw)*1.47*smooth(dt/.23)
        jitter+=wake
    chop=np.sin(v*.22+2*t+sw)*.56+np.sin(v*.134-1.62*u-2*t)*.4
    dx=(3+11*a)*jitter+14*a*chop
    dy=(5+33*a)*(jitter+chop)
    xi=np.int32((X+dx)*sx).clip(0,w-1)
    yi=np.int32((curb-z*1.16+dy)*sy).clip(0,h-1)
    reflected=art.filter(ImageFilter.GaussianBlur(max(.31,1.82*sx)))
    r=np.asarray(reflected)[yi,xi].astype('f')
    r *= (.76+.1*chop)[...,None]
    r += (np.array([4,19,29],'f') + a[...,None]*np.array([0,3,10],'f'))
    r += (16*np.clip(jitter-1.5,0,.9)**2)[...,None]
    # A darker, deeper patch of water lies in the wheel's path.
    puddle=np.sqrt(((X-715)/334)**2+((Y-763)/51)**2)+.041*jitter
    depth=(1-smooth((t-4)/.71))
    r*=1-.24*depth*np.clip(3.4*(1-puddle),0,1)[...,None]
    r+=np.exp(-((puddle-1.)/.04)**2)[...,None]*np.array([18,26,29],'f')*depth
    if car.active:
        cx,cy=car.P(0,0,.12)
        bx,by=car.P(.61,0,1.86)
        span=max(abs(bx-cx),car.size*.75)
        along=np.clip((X-cx)/span,0,1)
        foot=(1-along)*cy+along*by
        yt=np.int32((2*foot-Y+dy*.65)*sy).clip(0,h-1)
        carref=np.asarray(overlay)[yt,xi]
        empty=np.clip((Y-foot+12)/17,0,1)
        m=(carref[:,:,3]/255*.68*empty)[...,None].astype('f')
        r+=m*(carref[:,:,:3]-r)
        # Tight ambient occlusion below the chassis.
        xm,ym=car.P(0,0,1.02)
        rx,ry=car.P(.81,0,.65)
        half=min(951,max(65,abs(rx-xm)))
        shadow=np.exp(-((X-xm)/(half*1.15))**2-((Y-ym)/(half*.31))**2)
        r *= 1-.81*shadow[...,None]
        if t>4.51:
            bx,by=car.P(.61,0,1.86)
            width=min(675,(by-H)*.84)
            s2=np.exp(-((X-bx)/(1.49*width))**2-((Y-by)/(.26*width))**2)
            r *= 1-.62*s2[...,None]*smooth((t-4.51)/.47)
        lx,ly=car.light()
        if lx> -710:
            q=(X-lx+11*a*jitter+dx*.49)/(10+.112*car.size+61*a)
            m=np.clip((Y-cy+26)/37,0,1)
            strength=(.22+.53*a+.33*car.size/220)*m
            beam=(np.exp(-q*q*1.6)*(.72+.27*jitter)+.35*np.exp(-.18*q*q))
            beam*=strength*(.43+.47*np.clip((1180-Y)/380,0,1))
            r+=np.maximum(beam,0)[...,None]*np.array([218,141,63],'f')
    r+=np.clip(jitter-.66,0,1.1)[...,None]*np.array([9,13,19],'f')
    r*=1-.22*a[...,None]
    under=np.asarray(art).copy()
    fade=np.clip((Y-curb-.52*jitter)*.36,0,1)
    under[start:]=np.uint8(np.clip(under[start:]*(1-fade[...,None])+r*fade[...,None],0,255))
    return Image.fromarray(under)

def spray(d,t):
    # Families of ballistic fans launched from the moving contact patch.
    if not 4<=t<5.6: return
    for side in (1,-1):
        for group in range(7):
            origin=4+group*.047
            dt=t-origin
            if dt<0 or dt>1.09: continue
            rng=Random(447+side*36+group)
            x0,y0=Auto(origin).P(0,0,0)
            n=62
            A=rng.uniform(730,1500)*(1-group*.056)
            B=rng.uniform(972,1780)*(1-group*.082)*(1 if side>0 else .78)
            phase=rng.random()*tau
            def position(u,v=1.,age=dt):
                # v travels through the thickness of a coherent sheet.
                vx=side*(215+u*A) - 155
                vy=B*(.46+.58*sin(pi*u*.815+.34)+.077*sin(27*u+phase))
                vy*=.87+.13*sin(19*u+phase)
                vx*=v
                vy*=v
                return (x0+age*vx+side*u*50,y0+age*(130-vy+age*1756)+34*u)
            hue=(186,227,236) if side<0 or group%3 else (255,207,127)
            prev=None
            rise=smooth(dt/.096)
            life=smooth((1.12-dt)/.48)*rise
            for j in range(n+1):
                u=j/n
                scale=1+rng.uniform(-.05,.05)+.117*sin(17*u+phase)
                x,y=position(u,scale)
                width=rng.uniform(.61,2.56)
                if y<y0+12:
                    if prev and abs(x-prev[0])<265:
                        xx,yy=prev
                        d.poly([(xx,yy),(x,y),(x*.86+x0*.14,y0+12),(xx*.86+x0*.14,y0+12)],(*hue,.15*life))
                        d.line([(xx,yy),(x,y)],(*hue,.52*life),width)
                    prev=x,y
                    d.line([(x,y),position(u,scale*.82,dt*.91)],(*hue,.215*life),width)
                else: prev=None
                for k in range(5):
                    s=scale*rng.uniform(.75,1.21)
                    a=dt*rng.uniform(.81,1.14)
                    xx,yy=position(u,s,a)
                    X,Y=position(u,s,a+.010)
                    bright=rng.uniform(.21,.82)
                    wide=rng.uniform(.76,3.51)
                    if yy>y0+16: continue
                    d.line([(xx,yy),(X,Y)],(*hue,bright*life),wide)
    dt=t-4
    for i in range(4):
        rad=dt*(481+i*137)+8
        d.oval(715,763,rad,rad*.203,(169,219,227,.38*max(0,1-dt*.75)),width=2.6)

def atmosphere(d,t,car):
    rng=Random(137)
    if car.active:
        for u,v in ((0,0),(.62,1.87),(-.6,1.87)):
            rng=Random(137+int(u*30))
            x,y=car.P(u,0,v)
            if not -260<x<2160 or y>1210: continue
            s=min(2.7,(y-H)/200)
            for i in range(45):
                a=(rng.random()+t*rng.uniform(3.42,5.14))%1
                xx=x+rng.uniform(-1,1)*s*(21+74*a)
                yy=y-s*16*a*(1-a)*6
                d.line([(xx,yy),(xx+8*s,yy+7*s)],(160,214,221,.45*(1-a)),rng.uniform(1,3.6)*s)
    spray(d,t)
    # Runoff from the shop edge and cinema canopy.
    rng=Random(835)
    for a,b in [(323,407),(355,430),(522,477),(677,541),(948,502),(194,364),(1134,442)]:
        for j in range(8):
            x=a+rng.uniform(-7,8)
            off=blend(0,618+(abs(x-721)*.19)-b,(rng.random()+t*rng.uniform(1.18,2.9))%1)
            y=b+off
            d.line([(x,y),(x-2,y+13)],(174,216,225,.32),rng.uniform(.8,2.6))
    # Hundreds of impacts on the foreground sheet, rings growing in perspective.
    rng=Random(743)
    for i in range(655):
        x=rng.uniform(-25,1945)
        y=603+478*rng.random()**1.51
        if y<max(611,.20*(648-x)+607,.127*(x-874)+607): continue
        a=(t*rng.uniform(1.32,2.91)+rng.random())%1
        if car.active:
            cx,cy=car.P(0,0,.4)
            if abs(x-cx)<car.size*.55 and y<cy: continue
        k=.31+(y-584)*.0028
        radius=k*(3+34*a)
        col=(143,202,220,.29*(1-a))
        d.oval(x,y,radius,radius*.17,col,width=.42+1.06*k)
        if a<.21:
            d.line([(x-6*k,y-3*k),(x,y),(x+5*k,y-6*k)],(193,223,223,.42),1.7*k)
    # Far and near rain strata, each streak with deterministic travel and slant.
    rng=Random(2975)
    for i in range(4325):
        depth=rng.random()**2.2
        velocity=410+1342*depth
        x0=rng.random()*2160
        y0=rng.random()*1380
        y=(y0+velocity*t)%1380-172
        x=(x0-.157*velocity*t)%2160-94
        length=(17+67*depth)*rng.uniform(.49,1.29)
        col=(189,221,233,rng.uniform(.049,.235)*(.54+.46*depth))
        d.line([(x,y),(x-length*.157,y+length)],col,.65+1.82*depth)

def illuminate(im,w):
    # Optical scatter around the lamp and hot bulbs.
    source=im.point(lambda a:max(0,min(255,(a-111)*1.9)))
    W,H1=source.size
    tiny=source.resize((max(1,W//4),max(1,H1//4)),Image.Resampling.BOX)
    soft=tiny.filter(ImageFilter.GaussianBlur(7.73*w/1920)).resize(im.size,Image.Resampling.BILINEAR)
    glow=ImageChops.add(soft,source.filter(ImageFilter.GaussianBlur(5.22*w/1920)),3.05)
    return ImageChops.screen(im,glow)

def make(w,h):
    base=downtown(w,h)
    d=Canvas(w,h)
    market(d)
    cinema(d)
    a=d.image(True)
    base.paste(a,(0,0),a)
    def frame(t):
        d=Canvas(w,h)
        # A pedestrian crosses at the far end of the street. Opposite feet
        # hold still in road coordinates for the duration of their stance.
        x=669+t*45
        d.push()
        d.translate(x,598)
        d.scale(.33)
        c=(35,55,61)
        for n in range(2):
            u=(t*1.44+n*.5)%1
            e=23.674-94.696*u if u<=.5 else -23.674+47.348*smooth((u-.5)*2)
            lift=0 if u<=.5 else 12*sin((u-.5)*tau)
            d.line([(0,-58),(e*.5+6+lift,-31-lift*.4),(e,-3-lift),(e+7,-3-lift)],c,10)
        d.translate(0,sin(t*18)*2)
        d.oval(0,-128,11,14,c)
        d.poly([(-11,-115),(13,-115),(15,-50),(-17,-50)],c)
        d.line([(5,-105),(13,-88),(19,-95)],c,8)
        d.line([(17,-95),(14,-171)],c,2)
        d.poly([(-48,-139),(-34,-180,61,-182,72,-141),(12,-144)],(146,57,42))
        d.pop()
        lamp(d,788,536,460,(158,192,214),.17)
        canopy(d,t)
        canopy_layer=d.image(True)
        art=base.copy()
        art.paste(canopy_layer,(0,0),canopy_layer)
        car=Auto(t)
        v=Canvas(w,h)
        car.shell(v)
        overlay=v.image(True)
        im=flood(art,overlay,car,t,w,h)
        im.paste(overlay,(0,0),overlay)
        rain=Canvas(w,h)
        atmosphere(rain,t,car)
        r=rain.image(True)
        im.paste(r,(0,0),r)
        return illuminate(im,w)
    return frame
