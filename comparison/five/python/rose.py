"""The Rose Court. A dancer, illuminated ruffles, rose petals and shallow water."""
from math import sin,cos,pi,tau,sqrt,exp,atan2
from random import Random
import numpy as np
from PIL import Image,ImageFilter,ImageChops
from stage import axis, ring, Stage, norm, unit, v, xyz, yaw, pitch, roll
from ink import Canvas

skin=v(222,136,98)
flush=v(196,93,69)
gold=v(242,161,48)
honey=v(255,205,83)
satin=v(160,13,31)
garnet=v(93,6,22)
wine=v(118,5,23)
hair=v(29,16,24)
rouge=v(189,19,37)

def mix(a,b,q): return a+(b-a)*q
def ease(t):
    t=max(0,min(1,t))
    return t*t*(3-2*t)
def cap(t): return np.clip(t,0,1)
def interp(x,A,B): return np.interp(x,A,B).astype('f')
def pose_at(t,poses):
    for p,q in zip(poses,poses[1:]):
        if t<=q[0]: break
    f=ease((t-p[0])/(q[0]-p[0]))
    return [mix(a,b,f) for a,b in zip(p[1:],q[1:])]

def turns(t):
    """Two revolutions in three seconds with a held entry and exit."""
    a=max(0,min(3,t-1.5))
    ramp=.337
    k=2*tau/(3-ramp)
    if a<ramp: return k*.5*a*a/ramp
    if a>3-ramp: return 2*tau-.5*k*(3-a)**2/ramp
    return k*(a-.5*ramp)

def bloom(d,origin,size,rotation):
    # Several concentric rings of cupped petals make a fresh rose.
    d.bulb(origin,v(.68,.71,.65)*size,garnet,.1,n=11,m=7)
    for layer in range(3):
        count=7-layer
        for j in range(count):
            angle=tau*(j+.36*layer)/count
            radial=.63-.186*layer
            a=axis(6)[None,:]*2-1
            b=axis(4)[:,None]
            w=.45-.097*layer
            p=xyz(a*w,b*.61+radial*.65+.086*a,layer*.18+.18*b+.182*a*a+.22*sin(angle))
            p[...,1]*=(1-.31*a*a)
            p=roll(p,angle+layer*.86)
            p=yaw(p,rotation)*size+origin
            col=wine+v(100,18,18)*b[...,None]
            d.add(p,col,.19,closed=False,solid=False)

class Dancer:
    def __init__(self,d,t):
        self.d=d
        self.t=t
        self.turn=turns(t)
        self.spin=ease((t-1.35)/.58)*ease((4.91-t)/.72)
        self.gather=ease((t-1.08)/.53)*ease((5.07-t)/.64)
        self.lift=.071*self.gather+.008*sin(t*4.8)
        self.forward=self.turn-.102*sin(t*pi*2/3)*(1-self.spin)
        self.twist=self.forward+.127*sin(t*3.26-.3)+.194*self.spin
        self.lean=.071*sin(t*3.13+.24)+.029*(1-self.spin)
        self.base=v(.079-.059*self.gather,.892+self.lift,-.084+.037*self.spin)
        self.waist=self.base[1]+.144
        dt=max(0,t-4.48)
        self.flare=ease((t-1.49)/.838)*(1-ease((t-4.33)/1.397))
        self.flare+=.064*self.flare*sin(self.turn*2-.4)+.047*exp(-2.67*dt)*sin(dt*12)
        self.flare=max(.0,self.flare)
        spot=.69*sin(self.turn)*self.spin
        self.faceangle=self.turn+spot+(.31*cos(t*2.4+.34)+.056)*(1-self.spin)*ease((5.9-t)/1.17)
        self.nod=.1*(1-self.gather)*cos(t*3.31)-.045*self.spin
        self.centre=self.B(0,1.57,-.007)
    def B(self,x,y,z):
        # Positions in a local standing pose. A mild side bend starts at the waist.
        q=xyz(x,y-.892,z)
        q=roll(q,self.lean)
        return yaw(q,self.twist)+yaw(self.base,self.forward)
    def H(self,p):
        q=roll(p,self.lean-.039*sin(self.t*3))
        return yaw(pitch(q,self.nod),self.faceangle)+self.centre
    def head(self):
        d=self.d
        a=ring(184)[None,:]
        y=axis(104)[:,None]*.238-.113
        keys=[-.113,-.101,-.086,-.064,-.023,.003,.046,.081,.108,.125]
        w=interp(y,keys,[.007,.031,.049,.059,.073,.074,.074,.066,.048,.008])
        z1=interp(y,keys,[.058,.078,.085,.086,.092,.093,.09,.077,.048,.003])
        z2=interp(y,keys,[.039,.009,-.021,-.063,-.094,-.104,-.106,-.088,-.054,-.007])
        x=w*np.sin(a)
        az=np.cos(a)
        z=(z1+z2)*.5+(z1-z2)*.5*np.sign(az)*abs(az)**.79
        # Nose bridge, cheek planes, eye sockets and philtrum.
        def hill(h,k,sx,sy):
            return np.exp(-((abs(x)-h)/sx)**2-((y-k)/sy)**2)*cap(az*2.2)
        z+=.019*hill(0,-.029,.011,.04)+.012*hill(0,-.04,.015,.011)
        z+=.0057*hill(.041,-.036,.025,.021)-.005*hill(.032,-.004,.019,.009)
        z+=.006*hill(0,-.069,.017,.009)
        tone=skin+hill(.041,-.048,.021,.019)[...,None]*v(5,-31,-14)
        def paint(c,k):
            nonlocal tone
            tone=mix(tone,c,k[...,None])
        # Almond eyes and painted lips sit on the moving mesh.
        f=cap(az*3)
        u=(abs(x)-.031)/.0189
        eyelid=1-.96*(exp(-((self.t-1.29)/.079)**2)+exp(-((self.t-4.74)/.102)**2))
        line=-.008+.0036*u
        lid=line+.0063*eyelid*cap(1-u*u)
        lower=line-.0049*eyelid*cap(1-u*u)
        eye=(abs(u)<1)*(y<lid)*(y>lower)*f
        paint(v(252,227,192),eye)
        iris=((abs(x)-.031)*1.06)**2+(y+.0076)**2
        paint(v(68,36,23),eye*(iris<.006**2))
        paint(v(17,14,23),eye*(iris<.0042**2))
        paint(v(255,244,214),eye*(abs(y+.0054)<.0015)*(abs(abs(x)-.0284)<.0017))
        paint(hair,cap((.0026-abs(y-lid+.0004))/.0016)*f*(u>-.94)*(u<1.28))
        brow=.012+.006*cap(1-(u-.09)**2)+.0003*u
        paint(v(49,22,21),f*cap((.004-abs(y-brow))/.0023)*(u>-.99)*(u<1.09))
        paint(v(110,48,40),hill(.0089,-.044,.004,.0023))
        lip=abs(x)/.023
        top=-.067+.0052*cap(1-lip*lip)+.003*sin(.8)*np.sin(pi*lip)+.0038*lip**2
        bottom=-.066-.006*cap(1-lip*lip)+.0031*lip**2
        paint(v(158,23,38),f*(lip<1)*(y<top)*(y>bottom))
        paint(v(67,22,31),f*(lip<1)*(abs(y+.0663-.004*lip**2)<.00125))
        # A smooth, swept hairline with a side part.
        edge=.052-.094*(1-az)**1.6+.008*np.sin(a*4.5)+.004*np.sin(a*7)
        dark=(y>edge)
        lock=hair+(.42+.42*np.sin(49*a+6*y))[...,None]*v(13,5,1)
        paint(lock,dark.astype('f'))
        z+=.007*az*dark
        x+=.004*np.sin(a)*dark
        d.add(self.H(xyz(x,y,z)),tone,.035)
        # Chignon, rose comb, gold earrings and fine dangling pearls.
        bun=self.H(v(0,.038,-.11))
        d.bulb(bun,v(.077,.069,.071),hair,.16,self.faceangle,n=29,m=19)
        for i in range(7):
            a=ring(31)
            q=xyz(.073*np.sin(a),.034+.061*np.cos(a),-.111-.016*sin(i)+.026*np.sin(2*a+i))
            q[...,0]*=.76+.27*cos(i)
            d.rope(self.H(q),.006,hair+v(i*1.4,.4*i,0),.14,n=6)
        for side in (-1,1):
            ear=self.H(v(.071*side,-.023,.002))
            d.bulb(ear,v(.012,.022,.017),skin,.07,self.faceangle,n=13,m=11)
            theta=ring(22)
            swing=side*(.033*self.spin+.011*sin(self.t*8+side))
            q=xyz(.022*np.sin(theta),.03*np.cos(theta)-.031,0)
            centre=ear+yaw(v(side*.01,-.012,0),self.faceangle)
            q=centre+yaw(roll(q,swing*12),self.faceangle)
            d.rope(np.vstack([q,q[:1]]),.0028,gold,.76,n=6)
            d.bulb(centre,v(.007,.007,.007),honey,.77,n=9,m=7)
            d.bulb(q[11],v(.005,.009,.006),honey,.62,n=9,m=6)
        bloom(d,self.H(v(.071,.072,-.01)),.046,self.faceangle+.81)
        bloom(d,self.H(v(.056,.094,-.044)),.034,self.faceangle+1.29)
    def torso(self):
        d=self.d
        a=ring(90)[None,:]
        levels=[.94,1.,1.042,1.11,1.19,1.251,1.296,1.335,1.376,1.414,1.437,1.466,1.51,1.548]
        widths=[.146,.132,.109,.116,.14,.162,.169,.178,.192,.179,.119,.054,.049,.048]
        depths=[.127,.118,.081,.089,.109,.121,.132,.112,.094,.081,.073,.052,.047,.047]
        def surface(y,a,gap):
            w=interp(y,levels,widths)+gap
            h=interp(y,levels,depths)+gap
            front=cap(np.cos(a))
            x=w*np.sin(a)
            z=h*np.cos(a)
            z+=.027*front*np.exp(-((y-1.286)/.069)**2)
            z+=.014*front*np.exp(-((abs(x)-.073)/.047)**2-((y-1.284)/.043)**2)
            return self.B(x,y,z)
        y=1.183+axis(28)[:,None]*.36
        d.add(surface(y,a,0),skin,.059)
        top=1.281+.047*np.sin(a)**2+.042*np.sin(2*a)**2-.088*cap(-np.cos(a))
        y=.981+axis(28)[:,None]*(top-.981)
        pos=surface(y,a,.005)
        c=satin+(np.sin(a*26+.7*y)**2)[...,None]*v(23,3,2)
        d.add(pos,c,.24)
        d.hoop(pos[-1],.0058,honey)
        d.hoop(pos[-3],.0025,gold)
        for i in range(6,87,9):
            d.rope(pos[:,i],.00151,gold if i in (15,78) else wine,.24,n=5)
        # Lace collar follows the clavicle before dipping at the front.
        a=ring(60)
        y=1.45-.059*cap(np.cos(a))**3
        necklace=surface(y,a,.0055)
        d.hoop(necklace,.0029,gold)
        d.bulb(necklace[0]+yaw(v(0,-.014,.007),self.twist),v(.011,.018,.009),honey,.72,n=14,m=9)
        for i in range(0,60,3):
            d.bulb(necklace[i],v(.0043,.0043,.0043),honey,.71,n=7,m=5)
    def arm(self,side):
        d=self.d
        t=self.t
        # Joint angles are relative to down. The arm moves out, lifts and unfurls.
        poses=[(0.,.57,.156,.18,.43),(.42,.94,.52,.18,.23),
               (1.11,1.78,2.42,.02,.16),(1.5,2.51,3.41,.08,.29),
               (2.17,2.82,3.58,.09,.24),(2.93,1.87,2.32,.04,.17),
               (3.6,1.62,1.11,.02,.18),(4.33,1.98,2.47,.02,.24),
               (4.83,1.37,1.26,.04,.34),(5.46,1.09,.74,.11,.37),
               (6.,1.02,.83,.08,.37)]
        a,b,fa,fb=pose_at(t+.083*side,poses)
        a+=side*(.24*sin(t*2.29+.22)+.059)*ease((5.73-t)/.61)
        b+=side*.32*sin(2.51*t-.14)*ease((5.73-t)/.61)
        def direction(a,f): return yaw(v(side*sin(a)*cos(f),-cos(a)*cos(f),sin(f)),self.twist)
        shoulder=self.B(side*.169,1.393,0)
        d.bulb(shoulder,v(.049,.052,.049),skin,.053,n=18,m=12)
        upper=direction(a,fa)
        lower=direction(b,fb)
        elbow=shoulder+.297*upper
        wrist=elbow+.252*lower
        q=np.array([shoulder-.039*upper,shoulder,shoulder+.057*upper,shoulder+.149*upper,
                   elbow-.049*upper,elbow,elbow+.038*lower,elbow+.101*lower,elbow+.205*lower,wrist])
        radius=np.array([.026,.048,.046,.041,.031,.032,.035,.032,.021,.018])
        d.rope(q,radius,skin,.067,n=24,ref=yaw(v(0,0,1),self.twist))
        # Two pleated sleeve flounces.
        ref=yaw(v(0,0,1),self.twist)
        right=unit(np.cross(upper,ref))
        front=unit(np.cross(right,upper))
        u=ring(70)
        v0=axis(5)[:,None]
        for j in range(2):
            c=shoulder+upper*(.007+j*.039)
            edge=.049+v0*(.027+.013*np.sin(10*u+j))
            pts=c+((v0*(.049+.013*np.sin(7*u+.79*j)))[...,None]*upper)
            pts+=edge[...,None]*(np.sin(u)[...,None]*right+np.cos(u)[...,None]*front)
            d.add(pts,satin+v(18*j,0,0),.22,solid=False)
            d.hoop(pts[-1],.003,gold,n=6)
        for i in range(3):
            x=wrist-lower*(.015+.009*i)
            u=ring(19)
            w=unit(np.cross(lower,ref))
            q=x+.0235*(np.cos(u)[:,None]*w+np.sin(u)[:,None]*unit(np.cross(w,lower)))
            d.rope(np.vstack([q,q[:1]]),.0037,honey if i%2 else gold,.75,n=6,ref=lower)
        self.hand(wrist,side,b,fb)
    def hand(self,wrist,side,b,fb):
        t=self.t
        d=self.d
        opening=ease((t-5.14)/.73)
        angle=b+.26*sin(t*4.8+side)+.39*opening
        extension=yaw(v(side*sin(angle)*cos(fb),-cos(angle)*cos(fb),sin(fb)),self.twist)
        cross=yaw(v(side*cos(angle),sin(angle),0),self.twist)
        normal=unit(np.cross(extension,cross))*side
        rot=.49*sin(t*3.3+side)*(1-opening)
        cross=cross*cos(rot)+normal*sin(rot)
        normal=unit(np.cross(extension,cross))*side
        q=axis(7)[:,None]
        u=ring(16)
        width=interp(q,[0,.48,.77,1],[.018,.031,.033,.027])
        thick=interp(q,[0,.48,.77,1],[.014,.016,.015,.011])
        palm=wrist+extension*(q*.074)[...,None]+cross*(np.sin(u)*width)[...,None]+normal*(np.cos(u)*thick)[...,None]
        d.add(palm,skin,.063,solid=False)
        for j in range(4):
            x=(j-1.5)*.0153
            knuckle=wrist+extension*(.069-.004*abs(j-1.3))+cross*x
            length=[.069,.08,.076,.058][j]
            spread=(j-1.42)*(.097+.249*opening)
            bend=.36+.44*sin(t*3.86+j*.23)*.43-.31*opening
            finger=unit(extension+spread*cross+.06*normal)
            p1=knuckle+finger*length*.51
            p2=p1+unit(finger+normal*bend)*length*.31
            tip=p2+unit(finger+normal*bend*1.47)*length*.18
            d.rope([knuckle,p1,p2,tip],[.0085,.0074,.0064,.0031],skin,.049,n=8)
        thumb=wrist+cross*.026+extension*.026
        d.rope([thumb,thumb+.026*cross+.015*extension,thumb+(.03+.015*opening)*cross+.042*extension],
               [.012,.0094,.0048],skin,.056,n=9)
    def legs(self):
        d=self.d
        for side in (-1,1):
            angle=self.forward
            hip=yaw(self.base+v(side*.083,0,0),angle)
            # The ball of the supporting shoe remains fixed at the origin.
            if side<0:
                toe=v(0,.012,0)
                foot_yaw=angle-.23
                arch=.13+.57*self.gather
            else:
                g=self.gather
                x=.323-.245*g+.026*self.spin*sin(self.t*5.69)
                toe=yaw(v(x,.012+g*(.161+.031*sin(self.t*4)),.024-.25*g),angle)
                foot_yaw=angle+.56+.12*g
                arch=.134+1.04*g
            def shoe(x,y,z):
                return toe+yaw(pitch(xyz(x,y,z),arch),foot_yaw)
            ankle=shoe(0,.059,-.135)
            direction=unit(ankle-hip)
            span=norm(ankle-hip)
            aim=yaw(v(0,0,1),angle+side*(.21+.51*self.spin if side>0 else .19))
            ahead=unit(aim-direction*np.dot(aim,direction))
            L1,L2=.443,.411
            a=(L1*L1-L2*L2+span*span)/(2*span)
            knee=hip+a*direction+sqrt(max(.00008,L1*L1-a*a))*ahead
            q=[hip,mix(hip,knee,.31),mix(hip,knee,.53),mix(hip,knee,.82),knee,
               mix(knee,ankle,.17),mix(knee,ankle,.315),mix(knee,ankle,.55),mix(knee,ankle,.85),ankle]
            radii=[.082,.081,.069,.052,.050,.052,.056,.042,.024,.027]
            d.rope(q,radii,skin,.062,n=20,ref=yaw(v(1,0,0),angle))
            # Tapered red dance shoes and gilt ankle straps.
            u=ring(26)
            depth=axis(23)[:,None]
            w=interp(depth,[0,.06,.19,.43,.68,.84,.93,1],[.005,.036,.05,.051,.034,.036,.033,.004])
            lift=interp(depth,[0,.27,.55,.89,1],[.008,.005,.016,.029,.028])
            top=interp(depth,[0,.14,.37,.62,.85,1],[.012,.023,.029,.046,.051,.024])
            shape=shoe(w*np.sin(u),lift+(.7+.68*np.cos(u))*top,.063-.25*depth)
            shape[...,1]=np.maximum(shape[...,1],.002)
            d.add(shape,v(111,7,22),.36,solid=False)
            for a in (.33,.41):
                band=shoe(.049*np.sin(u),.037+.013*np.cos(u),.063-.25*a+.008*np.cos(u))
                d.rope(np.vstack([band,band[:1]]),.0026,gold,.71,n=5)

            d.rope(shoe(0,axis(5)*.044-.009,-.158),[.018,.019,.021,.022,.023],wine,.28,n=14)
            for r,h in ((.026,.03),(.027,.042)):
                q=ankle+yaw(xyz(r*np.sin(u),h+.004*np.cos(u),r*np.cos(u)),angle)
                d.hoop(q,.0045,gold,n=5)
    def skirt(self):
        d=self.d
        t=self.t
        F=self.flare
        phi=ring(278)[None,:]
        # A lag increasing toward the hem conveys inertia through the folds.
        def cloth(u,ruffle,layer):
            wheel=np.array([turns(float(t-.256*q)) for q in u[:,0]],"f")[:,None]+.08*np.sin(t*3.2-u*4.2)
            follow=.14*np.sin(t*4.2-u*2.7)*np.maximum(0,1-F)
            angle=phi+wheel+follow
            pleat=23*phi+1.19*np.sin(5*phi-u*2.46)+2.94*u
            row=np.sin(pleat)+.39*np.sin(37*phi+7*u)+.46*np.sin(7*phi-1.7*u)
            fan=np.sin(20*phi-.6*layer+u*11.62)
            undulation=np.sin(3*phi+3*u+.72*t)+.37*np.sin(7*phi-5.9*u)
            swirl=.019*np.sin(2*phi+t*4)+.016*np.sin(5*phi-u*9+t*2)
            # As the skirt lifts, pleats turn gradually from radial to vertical.
            radius=.116+(.299+.674*F)*u**1.016
            radius=radius+u*(.032-.012*F)*row
            flounce=ruffle*(.059+.009*fan+.007*row)
            radius+=flounce*(.98-.58*F)
            radius+=.024*u*np.sin(4*angle-2.3*t)
            base=self.waist-u*(.835-.353*F)
            y=base+u*(.103*F*undulation+swirl)
            y-=.024*np.sin(u*pi)
            y+=ruffle*(.008*fan+.005*row)
            y+=.011*u*row+.017*u*F*row+flounce*(.19+.74*F)
            x=radius*np.sin(angle)
            z=radius*np.cos(angle)
            origin=yaw(self.base,self.forward)
            # A subtle centre of mass offset follows the tangential motion.
            x=x+origin[0]+.054*u*F*np.sin(wheel-.41)
            z=z+origin[2]-.056*u*F*np.cos(wheel-.41)
            return xyz(x,y,z),row
        base=np.linspace(.014,.835,22,dtype='f')[:,None]
        support,_=cloth(base,-.54,0)
        d.add(support,wine,.107,solid=False)
        for j in range(5):
            q=axis(11)[:,None]
            u0=[.001,.162,.335,.528,.738][j]
            u1=[.206,.39,.588,.797,1.021][j]
            u=mix(u0,u1,q)
            pos,row=cloth(u,q**1.46,j+1)
            illumination=.37+.56*q-.13*np.cos(2*phi+t)+.056*row
            fabric=garnet+illumination[...,None]*v(101,7,11)
            normals=unit(np.cross(np.gradient(pos,axis=0),np.roll(pos,-1,axis=1)-np.roll(pos,1,axis=1)))
            d.add(pos,fabric,.29,solid=False,n=normals,flip=False)
            # Double gold piping and a narrower woven shadow band.
            d.hoop(pos[-1],.0055,honey,.84,n=6)
            d.hoop(pos[-2],.00245,gold,.55,n=5)
        # Cinched velvet sash.
        a=ring(82)
        y=axis(7)[:,None]
        r=.139-.015*y
        pos=yaw(xyz(r*np.sin(a),.098+.053*y,(r*.87)*np.cos(a))+self.base,self.forward)
        d.add(pos,wine,.19)
        for k in (0,5,6):
            d.hoop(pos[k],.0036,gold,.71,n=5)
        centre=yaw(v(.083,.115,.109)+self.base,self.forward)
        bloom(d,centre,.063,self.forward+.37)
    def draw(self):
        self.legs()
        self.skirt()
        self.torso()
        self.head()
        self.arm(-1)
        self.arm(1)

def petals(d,t):
    rng=Random(9951)
    count=103
    centre=Stage.floor
    q=axis(7)[:,None]
    u=axis(6)[None,:]*2-1
    for j in range(count):
        start=rng.uniform(1.32,2.48)
        end=rng.uniform(4.51,5.94)
        phase=rng.uniform(0,tau)
        h=rng.uniform(.51,1.96)
        dist=rng.uniform(.44,1.47)
        speed=rng.uniform(1.1,2.12)
        size=rng.uniform(.019,.048)
        a=rng.uniform(-pi,pi)
        fresh=rng.random()
        f=max(0,min(1,(t-start)/(end-start)))
        # Initial burst from the water, a lofted orbit then a feathered descent.
        rise=sin(pi*f)**1.18
        r=dist+.62*f+.23*rise*sin(phase+f*4)
        angle=phase+speed*tau*ease(f)
        x=r*sin(angle)
        y=.014+h*rise+.034*rise*sin(27*f+phase)
        z=r*cos(angle)
        if j<13:
            # A few petals are already lying in the foreground.
            x,z=dist*2.01*sin(phase),1.67*cos(phase)+.28
            y=.011
            rise=0
        width=(cap(np.sin(pi*q))**.55)*(.35+.43*q)
        p=xyz(u*width,.123*u*u+q*.047+.135*np.sin(4*u)*np.sin(pi*q),q-.47+.04*np.sin(u*2.82))*size*1.74
        p=yaw(roll(p,(a+13*f)*rise),angle)
        p=pitch(p,.14*sin(a)+1.24*sin(29*f+a)*rise)
        p+=v(x,y,z)
        p[...,1]=np.maximum(.002,p[...,1])
        col=mix(v(159,6,28),v(245,38,69),fresh)+v(34,11,16)*q[...,None]
        d.add(p,col,.14,closed=False,solid=False)

def figure(w,h,t):
    d=Stage(w,h)
    Dancer(d,t).draw()
    petals(d,t)
    return d.render()

def make(w,h):
    from court import make_court
    shot=make_court(w,h)
    def frame(t):
        d=Stage(w,h)
        actor=Dancer(d,t)
        actor.draw()
        petals(d,t)
        return shot(t,d.render(),actor.flare)
    return frame
