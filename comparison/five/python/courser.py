"""Courser. Anatomical streamlines in copper wire over a nocturnal salt flat."""
from math import sin,cos,pi,tau,sqrt,hypot,exp,atan2,acos
from random import Random
import numpy as np
from PIL import Image, ImageFilter, ImageChops
from ink import Canvas

def mix(x,y,f):
    return x+f*(y-x)

def lerp(a,b,f):
    return mix(a[0],b[0],f),mix(a[1],b[1],f)

def smooth(t):
    t = max(0,min(1,t))
    return t*t*(3-2*t)

def advance(p):
    """Integral of the changing stride length, in image-plane units."""
    k = p-5.22
    a = min(1,max(0,k))
    return 1840*p + 310*(a**3-.5*a**4 + max(0,k-1))

def interpolate(q,keys):
    # Piecewise Hermite with limited slopes around the apex of a hoof's path.
    for i in range(len(keys)-1):
        if q<=keys[i+1][0]: break
    a,b = keys[i:i+2]
    prev = keys[max(0,i-1)]
    post = keys[min(len(keys)-1,i+2)]
    h=b[0]-a[0]
    u=(q-a[0])/h
    values=[]
    for k in range(1,len(a)):
        da=(b[k]-prev[k])/(b[0]-prev[0])
        db=(post[k]-a[k])/(post[0]-a[0])
        if (a[k]-prev[k])*(b[k]-a[k]) <= 0: da = 0
        if (b[k]-a[k])*(post[k]-b[k]) <= 0: db = 0
        values.append(mix(a[k],b[k],smooth(u))+h*u*(1-u)*((1-u)*da-u*db))
    return values

def rot(a,x,y):
    c,s = cos(a),sin(a)
    return c*x-s*y,s*x+c*y

def offset(p,x,y):
    return p[0]+x,p[1]+y

def radial(p,angle,d):
    return offset(p,sin(angle)*d,cos(angle)*d)

def knee(a,b,L1,L2,sign):
    x,y=b[0]-a[0],b[1]-a[1]
    d=hypot(x,y)
    u=(d*d+L1*L1-L2*L2)/(2*d*d)
    v=sqrt(max(0,L1*L1-(d*u)**2))/d*sign
    return a[0]+x*u+y*v, a[1]+y*u-x*v

legs = ((False,False,0.,142.),(False,True,.127,215.),
        (True,False,.334,116.),(True,True,.463,183.))

class Gait:
    def __init__(self,t):
        self.t = t
        self.p = .37+1.78*t+.05*max(0,t-3)**2
        self.s = smooth(self.p-5.22)
        self.road = advance(self.p)
        a=tau*self.p
        self.hips = 27*cos(a-.76)+11*sin(a-.6)-8*cos(2*a+.7)-18
        self.chest = 28*cos(a-3.24)+10*sin(a-.6)-7*cos(2*a+.7)-16
        self.head = 25*cos(a-3.9)+7*sin(2*a+.6)+12*self.s+1
        self.reach = 42*self.s+19*cos(a-2.1)
        self.nod = .075*sin(a-2.7)+.02*cos(2*a+.3)
    def body(self,x,y):
        y+=mix(self.hips,self.chest,smooth((x-695)/480))
        return x,y
    def face(self,x,y):
        return offset((1390+self.reach,154+self.head), *rot(self.nod,x-1390,y-154))
    def neck(self,x,y):
        return lerp(self.body(x,y),self.face(x,y),smooth((x-1090)/300))
    def leg(self,fore,near,phase,step):
        q=(self.p-phase)%1
        ax = 1180 if fore else 695
        ground=844 if near else 830
        start = self.p-q
        dur = .205 - .019*self.s
        drag = advance(start+dur)-advance(start)
        high=step-drag
        anchor = self.body(ax,401 if fore else 361)
        reach = self.s
        if fore:
            # q, distal contact x, height above track, pastern pitch, upper arm
            keys=[(0,step,0,.43,-.29),(.085,step-165,0,.46,-.88),
                  (dur,high,0,.2,-1.11),(.283,high-101,65,-.53,-1.21),
                  (.381,-309,179,-1.22,-1.13),(.486,-220,228,-1.47,-1.03),
                  (.593,-78,256,-1.29,-.77),(.678,71,252,-1.03,-.44),
                  (.778,268,228,-.16,.05),(.866,345+41*reach,178+12*reach,.88,.31),
                  (.945,step+96,85,.83,.15),(1.,step,0,.43,-.29)]
        else:
            keys=[(0,step,0,.54,.64),(.085,step-165,0,.59,.35),
                  (dur,high,0,.21,-.12),(.275,high-129,93,-.48,-.39),
                  (.383,-429-49*reach,210+22*reach,-1.23,-.39-.21*reach),
                  (.462,-394-35*reach,236+19*reach,-1.59,-.18-.18*reach),
                  (.566,-233,210,-1.32,.41),(.686,14,183,-.66,.83),
                  (.79,195,169,.09,.97),(.875,272,135,.66,.88),
                  (.95,step+88,67,.87,.77),(1.,step,0,.54,.64)]
        x,y,pitch,angle=interpolate(q,keys)
        if q<=dur: x=step-(self.road-advance(start))
        hoof = (ax+x,ground-y)
        fetlock = radial(hoof,pitch,-64)
        upper=radial(anchor,angle,131 if fore else 174)
        if fore:
            # Three-link inverse kinematics. Choose carpal flexion then solve
            # the upper arm against the desired elbow-to-fetlock distance.
            length,=interpolate(q,[(0,310),(.285,310),(.39,277),(.49,204),
                                  (.587,126),(.68,173),(.77,238),(.877,310),(1,310)])
            dx,dy=fetlock[0]-anchor[0],fetlock[1]-anchor[1]
            D=hypot(dx,dy)
            if D>446.5:
                anchor=lerp(anchor,fetlock,(D-446.5)/D)
                D=446.5
            humerus = 137
            angle = atan2(dx,dy)-acos(min(1,max(-1,(D*D+humerus**2-length**2)/(2*D*humerus))))
            upper = radial(anchor,angle,humerus)
            middle=knee(upper,fetlock,169,141,1)
        else:
            span=hypot(upper[0]-fetlock[0],upper[1]-fetlock[1])
            if span>318.5:
                # Allow the pelvis to slide under the croup as the leg trails.
                delta=lerp(upper,fetlock,(span-318.5)/span)
                anchor=offset(anchor,delta[0]-upper[0],delta[1]-upper[1])
                upper=delta
            middle=knee(upper,fetlock,177,142,-1)
        foot_angle = mix(.49,pitch,smooth(y/48))
        return anchor, upper, middle, fetlock, hoof, foot_angle

def path_curve(points):
    """Pack a chain of cubic curves for the drawing layer."""
    return [points[0]]+[(*points[i],*points[i+1],*points[i+2]) for i in range(1,len(points),3)]

def edge(f):
    return .56+.44*abs(2*f-1)**2

class Filaments:
    def __init__(self,canvas,gait):
        self.d = canvas
        self.g = gait
        self.rng = Random(411)
        self.gain = 1
        self.pulse = exp(-((gait.t-3.04)/.195)**2)
    def copper(self,value,heat=0):
        a = value*self.gain
        return (min(255,259*a), min(255,94*a+36*a*a+88*heat),
                min(255,26*a+22*a*a+111*heat))
    def ribbon(self,top,bottom,n=27,weight=1,base=.083,twist=5,outline=1.5):
        # A ruled bundle between two cubic contours. Randomness is stable along time.
        d,r=self.d,self.rng
        if base:
            d.path(path_curve(top))
            d.to(*bottom[-1])
            b=bottom[::-1]
            for k in range(1,len(b),3): d.cubic(*b[k:k+3])
            d.fill((10+93*base,4+33*base,8+4*base))
        for i in range(n):
            f=(i+r.random())/n
            amp=r.uniform(.4,1.1)
            p=[]
            for j,(u,v) in enumerate(zip(top,bottom)):
                off = sin(f*pi)
                a=lerp(u,v,f)
                if j>0 and j<len(top)-1:
                    a=offset(a,twist*off*r.uniform(-1,1),twist*off*r.uniform(-1,1))
                p.append(a)
            value=weight*amp*(edge(f)+.14+.26*sin(5*pi*f)**6)
            if i%11==1: value*=1.43
            d.line(path_curve(p), self.copper(value*(1+self.pulse*.35)), r.uniform(.64,1.76))
        if outline:
            d.line(path_curve(top), self.copper(weight*1.22),outline)
            d.line(path_curve(bottom), self.copper(weight*.88),outline*.86)
    def tube(self,a,b,r1,r2,bow,weight,n):
        x,y=b[0]-a[0],b[1]-a[1]
        m=hypot(x,y)
        def side(sign):
            pts=[]
            for t,w in [(0,r1*.74),(.23,r1*1.39),(.62,r2*.76),(1,r2*.78)]:
                z=sign*w + (bow if t>0 and t<1 else 0)
                pts.append(offset(lerp(a,b,t),y*z/m,-x*z/m))
            return pts
        self.ribbon(side(1),side(-1),n,weight,.055,4,1.8)
    def limb(self,leg):
        fore,near,_,_=leg
        self.gain = 1.04 if near else .68
        a,b,c,d,e,theta=self.g.leg(*leg)
        # Muscle, tendon and cannon narrow in succession towards the fetlock.
        if fore:
            self.tube(a,b,72,47,-12,.76,42)
            self.tube(b,c,47,22,3,.97,29)
        else:
            self.tube(a,b,94,66,-15,.81,49)
            self.tube(b,c,55,23,-5,.94,34)
        self.tube(c,d,20,15,-4,.95,17)
        self.tube(d,lerp(e,d,.26),18,21,3,.87,14)
        for prev,p,nxt,size in ((a,b,c,43 if fore else 51),(b,c,d,23),(c,d,e,18)):
            # Curving fibres bridge both sides of each joint.
            z = .34 if p==b else .28
            bend = size*1.13
            angle = atan2(nxt[1]-prev[1],nxt[0]-prev[0])
            dx,dy = -sin(angle)*bend,cos(angle)*bend
            self.d.oval(*p,size*1.12,size*.81,self.copper(.24),angle)
            for m in range(13):
                f = -.99+1.98*m/12
                vx,vy=dx*f,dy*f
                pts=[offset(lerp(p,prev,z),vx*.72,vy*.72),offset(p,vx,vy),
                     offset(p,vx,vy), offset(lerp(p,nxt,z),vx*.63,vy*.63)]
                self.d.line(path_curve(pts),self.copper(.54+.48*abs(f)),1.44)
        # Point of the hoof, sloping wall and flat bearing edge.
        ang=.49-theta
        def hoof(x,y):
            return offset(e,*rot(ang,x,y))
        top=[hoof(x,y) for x,y in [(-24,-1),(-28,-19),(-18,-27),(-5,-31)]]
        bottom=[hoof(x,y) for x,y in [(29,-1),(24,-12),(17,-26),(10,-31)]]
        self.ribbon(top,bottom,15,1.13,.16,1)
        self.d.line([top[0],bottom[0]], self.copper(1.58),3.5)
        self.gain=1
    def coat(self):
        g=self.g
        def bun(A,B,n,z,v=g.body,**kw):
            self.ribbon([v(*a) for a in A],[v(*b) for b in B],n,z,**kw)
        # Barrel and saddled contour.
        bun([(600,339),(682,185),(812,323),(943,288),(1018,282),(1068,234),(1156,289)],
            [(600,339),(611,426),(765,534),(944,538),(1053,540),(1206,525),(1210,405)],96,.81,twist=24)
        bun([(683,311),(806,228),(999,369),(1115,274)],
            [(651,339),(786,289),(979,455),(1127,319)],25,.91,twist=12,base=0)
        # Long oblique muscles along abdomen and ribs.
        bun([(686,409),(798,402),(900,513),(1087,411)],
            [(686,409),(853,495),(981,589),(1103,470)],33,.92,twist=14,base=0)
        bun([(818,304),(929,348),(999,340),(1036,372)],
            [(820,337),(908,368),(930,455),(1064,424)],28,.70,twist=9,base=0)
        # Flank, gluteal muscles and fold across the upper thigh.
        bun([(586,355),(574,285),(659,258),(696,260),(780,260),(819,314),(798,354)],
            [(586,355),(562,444),(644,507),(702,479),(739,461),(785,416),(798,354)],61,.86,twist=17)
        bun([(589,362),(587,285),(687,254),(762,304)],
            [(589,362),(593,429),(677,297),(762,304)],27,1.05,twist=11,base=0)
        bun([(603,395),(614,473),(727,438),(757,363)],
            [(603,395),(612,501),(730,535),(757,363)],27,.80,twist=8,base=0)
        # Splenius and jugular groove.
        bun([(1023,275),(1140,221),(1230,99),(1400,139)],
            [(1203,443),(1268,397),(1304,290),(1416,251)],87,.96,v=g.neck,twist=19)
        bun([(1114,260),(1231,219),(1307,132),(1354,172)],
            [(1100,330),(1219,387),(1307,213),(1381,195)],41,.81,v=g.neck,base=.035,twist=11)
        bun([(1121,366),(1200,384),(1301,241),(1356,229)],
            [(1191,465),(1251,437),(1297,297),(1404,259)],38,.87,v=g.neck,base=.044,twist=9)
        # Chest and shoulder.
        bun([(1062,267),(1110,228),(1270,331),(1227,419)],
            [(1062,267),(1042,396),(1170,539),(1227,419)],40,.96,twist=9)
        bun([(1052,288),(1095,296),(1174,398),(1147,469)],
            [(1052,288),(1030,379),(1018,442),(1147,469)],34,.84,twist=8)
    def overlay(self):
        # These bundles are skin over the rotating upper leg joints.
        g=self.g
        for leg in (legs[1],legs[3]):
            a,b,c,d,e,p=g.leg(*leg)
            fore=leg[0]
            if fore:
                self.ribbon([g.body(1072,268),g.body(1168,311),offset(a,98,14),offset(b,33,7)],
                            [g.body(1052,302),g.body(1020,420),offset(a,-124,13),offset(b,-35,13)],
                            52,.91,.058,14,2.3)
                self.ribbon([g.body(1088,305),offset(a,42,-61),offset(a,50,26),b],
                            [g.body(1088,305),offset(a,-95,-21),offset(a,-76,94),b],
                            34,.86,0,12)
            else:
                self.ribbon([g.body(596,324),offset(a,-178,62),offset(b,-91,38),b],
                            [g.body(770,285),offset(a,155,-5),offset(b,42,-92),b],
                            62,.92,.055,18,2.3)
                self.ribbon([g.body(590,351),offset(a,-71,-102),offset(b,72,-140),b],
                            [g.body(590,351),offset(a,-91,50),offset(b,67,-124),b],
                            31,1.04,0,9)
                self.ribbon([g.body(665,283),offset(a,-108,-47),offset(b,-136,-48),b],
                            [g.body(665,283),offset(a,-85,-39),offset(b,-16,-54),b],
                            28,.84,0,11)
    def skull(self):
        g,d=self.g,self.d
        def head(A,B,n,z=1,**kw):
            self.ribbon([g.face(*a) for a in A],[g.face(*b) for b in B],n,z,**kw)
        def stroke(A,z,w):
            d.line(path_curve([g.face(*a) for a in A]),self.copper(z),w)
        # Far ear and head silhouette.
        head([(1408,158),(1415,106),(1453,86),(1458,82)],
             [(1444,162),(1467,132),(1453,118),(1458,82)],17,.76)
        head([(1332,180),(1355,114),(1438,112),(1482,157),(1515,210),(1595,227),(1621,264)],
             [(1332,180),(1312,282),(1411,315),(1474,295),(1536,302),(1578,361),(1618,322)],59,.96,twist=8)
        # Cheek and the long flat nasal bone.
        head([(1343,177),(1362,148),(1426,151),(1447,202)],
             [(1343,177),(1314,314),(1484,335),(1447,202)],43,.84)
        head([(1441,208),(1509,205),(1531,240),(1590,256)],
             [(1441,208),(1479,264),(1545,258),(1580,297)],22,1.13,base=0)
        head([(1470,255),(1519,289),(1557,292),(1594,310)],
             [(1470,255),(1515,295),(1556,327),(1594,310)],14,.78)
        # Muzzle, nostril, lower lip.
        head([(1566,257),(1629,238),(1650,283),(1627,311)],
             [(1566,257),(1552,333),(1618,356),(1627,311)],29,.99)
        head([(1573,316),(1592,328),(1617,334),(1631,314)],
             [(1573,316),(1584,346),(1616,359),(1631,314)],11,.98)
        stroke([(1562,303),(1581,326),(1619,334),(1631,317)],.19,6)
        stroke([(1562,305),(1581,328),(1619,336),(1631,319)],1.34,1.7)
        def mark(x,y,rx,ry,color,a=0):
            d.oval(*g.face(x,y),rx,ry,color,a+g.nod)
        mark(1608,279,19,11,(28,8,7),.82)
        mark(1609,280,15,7,(4,3,9),.82)
        stroke([(1593,279),(1593,254),(1621,269),(1624,294)],1.48,2.8)
        # Dark eye under a bright dusting of strands.
        mark(1449,181,26,16,(26,10,12),.29)
        mark(1450,182,13,8,(240,106,38))
        mark(1451,181,11,6.5,(14,5,5))
        mark(1456,179,3.7,3.1,(255,244,177))
        stroke([(1421,181),(1437,159),(1459,162),(1473,185)],1.66,3.2)
        stroke([(1425,184),(1436,199),(1452,200),(1473,185)],1.22,2)
        stroke([(1468,183),(1501,203),(1521,229),(1591,242)],1.58,2.3)
        stroke([(1374,274),(1428,313),(1510,244),(1508,258)],.9,1.5)
        stroke([(1460,214),(1513,238),(1558,281),(1583,278)],1.04,1.5)
        # A short forelock streaming back into the mane.
        for i in range(23):
            f=i/22
            stroke([(1479,158+8*f),(1422,97+18*f),(1395,124+35*f),(1352-43*f,111+31*f+11*sin(tau*g.p-3*f))],.81+.4*sin(f*15),1.3)
        # Near ear, with inner fold.
        ear=7*sin(tau*self.g.p-.3)
        head([(1366,152),(1334,137),(1321+ear,90),(1318+ear,56)],
             [(1406,149),(1391,115),(1338+ear,74),(1318+ear,56)],16,1.03)
        head([(1373,143),(1351,138),(1330+ear,82),(1329+ear,79)],
             [(1391,149),(1382,109),(1336+ear,90),(1329+ear,79)],9,.62)
        stroke([(1320+ear,60),(1335+ear,72),(1374,89),(1397,139)],1.54,2.4)
    def hair(self,tail):
        d,g=self.d,self.g
        r=Random(898 if tail else 2144)
        # Ribbons of related strands, with a phase lag down each lock.
        for clump in range(18 if tail else 26):
            f=(clump+r.random())/(18 if tail else 26)
            P=clump*.92
            amp=20+r.random()*21
            wiggle=r.uniform(8,22)
            if tail:
                root=g.body(627,297+48*f)
                length=388+114*sin(f*pi)+r.uniform(-48,24)
                sweep=46+188*f
            else:
                u=.07+.94*f
                root=g.neck(1071+u*320,275-143*sin(u*1.65))
                length=156+153*sin(pi*f)+r.uniform(-29,57)
                sweep=68+58*sin(f*8)
            for strand in range(11 if tail else 7):
                phase=P+r.uniform(-.38,.38)
                L=length+r.uniform(-43,35)
                A=amp*r.uniform(.69,1.12)
                fan=sweep+r.uniform(-24,24)
                knots=[]
                for k in range(13):
                    u=k/12
                    phi=5*u-7*g.t+phase
                    x=root[0]-u*L
                    y=root[1]+r.uniform(-2.5,2.5)
                    if tail:
                        y+= -52*sin(pi*u)+fan*u**1.76
                        y+=u*(A*sin(phi)+46*sin(6.95*u-tau*g.p)+wiggle*cos(14*u+phase-10*g.t))
                        y+= 23*sin(2*pi*u+.86*f-tau*g.p)*sin(pi*u)
                    else:
                        y+= -45*sin(pi*u)+fan*u
                        y+= u*(A*sin(6*u-6*g.t+phase)+25*sin(3*u-tau*g.p))
                        y+= 17*sin(9*u+2*pi*f-10*g.t)*sin(pi*u)
                    knots.append((x,y))
                for i in (3,6,9):
                    knots[i]=lerp(knots[i-1],knots[i+1],.5)
                weight=.48+r.random()*.62
                width=r.uniform(.72,2.15)
                for m in range(4):
                    pulse=exp(-((g.t-3.105-(m+.4)*.145-.044*f)/.208)**2)
                    value = (1.04-.172*m)*weight*(1+1.37*pulse)
                    if strand==0: value*=1.47
                    d.line(path_curve(knots[3*m:3*m+4]),self.copper(value,pulse*.72),width*(1-.14*m))
                if strand==1 or strand==2:
                    for j in range(4):
                        x,y=knots[-1]
                        d.circle(x-r.random()*113,y+r.uniform(-23,23),r.uniform(.8,2.5),self.copper(r.uniform(.4,1.22)))
    def sparks(self):
        g,d=self.g,self.d
        for i,leg in enumerate(legs):
            fore,near,start,step=leg
            q=(g.p-start)%1
            at=g.p-q
            x=(1180 if fore else 695)+step-g.road+advance(at)
            y=844 if near else 830
            rng=Random(192+i+int(at)*852)
            if q>.61: continue
            for j in range(76):
                a=q-rng.random()*.088
                speed=rng.uniform(-364,309)
                vy=rng.uniform(120,812)
                ttl=vy/1720
                if not 0<=a<ttl: continue
                hot=(1-a/ttl)
                z=vy*a-1720*a*a
                xx=x+speed*a
                yy=y-z+rng.uniform(-6,4)
                d.line([(xx,yy),(xx+(575-speed)*.013,yy+(vy-3440*a)*.016)],
                       self.copper(.28+hot*1.41,hot*.4),rng.uniform(.81,3.6))
            if q<.39:
                for j in range(3):
                    rr=16+q*(199+j*178)
                    d.oval(x,y,rr,rr*.057,self.copper((1-q/.39)*(.53+j*.18)),0,2)
    def draw(self):
        self.sparks()
        self.limb(legs[0])
        self.limb(legs[2])
        self.hair(True)
        self.coat()
        self.limb(legs[1])
        self.limb(legs[3])
        self.overlay()
        self.hair(False)
        self.skull()

def mountains(w,h,g):
    d=Canvas(w,h)
    d.grad((0,0,0,737),(0,(4,9,21)),(.48,(17,34,56)),(.87,(47,78,101)),(1,(67,92,110)))
    d.paint()
    d.grad((1242,553,0,1242,553,930),(0,(101,137,152,.55)),(1,(36,71,90,0)))
    d.paint()
    r=Random(876)
    for i in range(220):
        x=(r.uniform(-10,1930)-g.road*.0025+10)%1940-10
        y=r.uniform(12,491)
        d.circle(x,y,r.uniform(.52,1.8),(137,190,211,r.uniform(.08,.68)))
    for j,col in enumerate([(30,54,76),(19,38,57),(11,23,38),(6,14,27)]):
        base=489+j*65
        a=1-j*.155
        pts=[]
        for k in range(250):
            x=k*8
            v=x+g.road*(.023+.014*j*j)
            q=v*.005+j*6.91
            y=base+a*(62*sin(q*1.05)+28*sin(q*2.52)+12*cos(8.54*q)+4*sin(q*13.7)+3*sin(q*45))
            pts.append((x,y))
        d.poly(pts+[(1984,831),(0,831)],col)
        if j<3:
            d.grad((0,base,0,base+116),(0,(36,63,85,0)),(1,(64,92,106,.43)))
            d.box(0,base,1920,137)
    d.grad((0,687,0,831),(0,(7,16,29,0)),(1,(7,13,22)))
    d.box(0,687,1920,145)
    for i in range(67):
        x=(r.random()*2030-.165*g.road+55)%2030-55
        y=r.uniform(706,770)
        d.oval(x,y,r.uniform(1.2,4.2),1.4,(248,189,108,r.uniform(.06,.58)))
    d.grad((0,778,0,1080),(0,(8,19,31)),(.24,(23,35,48)),(1,(6,14,31)))
    d.box(0,778,1920,320)
    return d.image().filter(ImageFilter.GaussianBlur(max(.47,2.05*w/1920)))

def wet(ground,horse,g,w,h):
    # Track the same road coordinate as the planted feet. Viewing angle stretches highlights.
    start=int(h*841/1080)
    sx=w/1920
    y=(np.arange(start,h,dtype='f')[:,None]/(h/1080))-841
    x=np.arange(w,dtype='f')[None,:]/sx
    u=x+g.road*.535
    ridges= np.sin(y*.532 +.022*u +1.3*np.sin(y*.72-.031*u))*.72
    ridges+= np.sin(y*.82-.009*u+np.sin(y*1.33+.013*u))*.62
    ridges+= np.sin(.23*y+np.sin(.0045*u))*.52
    noise = np.sin(y*1.937+.032*u) * np.cos(.83*y-.044*u)
    amount = np.clip(.69+ridges*.24+.12*noise,0,1)
    xx = np.int32(sx*(x+(6+y*.096)*(ridges+.84*noise))).clip(0,w-1)
    yy = np.int32(h/1080*(844-2.89*y+(4+.23*y)*ridges+10*noise)).clip(0,h-1)
    ref=np.asarray(horse.filter(ImageFilter.GaussianBlur(max(.39,3.6*sx))))[yy,xx]
    b=np.asarray(ground).copy()
    add=ref * (amount*(1.04-y*.00196))[...,None] * np.array([1,.74,.51],'f')
    b[start:]=np.uint8(np.clip(b[start:]+add+(6.9*ridges+3*noise)[...,None],0,255))
    return Image.fromarray(b)

def make(w,h):
    def frame(t):
        g=Gait(t)
        base=mountains(w,h,g)
        subject=Canvas(w,h)
        subject.paint((0,0,0))
        Filaments(subject,g).draw()
        horse=subject.image()
        # Darken the sky behind denser wire without erasing negative space.
        core = horse.getchannel(0).point(lambda q: max(0,255-q*3))
        base = Image.composite(base,Image.new('RGB',(w,h),(0,0,0)),core)
        wide=horse.resize((max(1,w//4),max(1,h//4)),Image.Resampling.BOX)
        wide=wide.filter(ImageFilter.GaussianBlur(11.1*w/1920))
        wide=wide.resize((w,h),Image.Resampling.BILINEAR)
        halo=horse.filter(ImageFilter.GaussianBlur(max(.55,5.6*w/1920)))
        cast=ImageChops.add(halo,wide,1.78)
        cast=Image.merge('RGB',[cast.getchannel(i).point(lambda q:q*k) for i,k in enumerate([1.06,.86,.64])])
        ground=wet(base,ImageChops.add(horse,cast),g,w,h)
        return ImageChops.add(ImageChops.add(ground,horse),cast)
    return frame
