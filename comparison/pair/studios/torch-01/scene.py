"""Copper Meridian.  All lengths in metres. Right handed; +z toward the rail camera."""
import math
from math import sin, cos, atan2, acos, pi, exp, hypot, floor
import torch
import torch.nn.functional as F

tau = pi * 2
def clamp(x,l=0.,r=1.): return min(r,max(l,x))
def sat(x): return x.clamp(0.,1.)
def smooth(x):
    x=clamp(x)
    return x*x*(3-2*x)
def ease(x):
    x=sat(x)
    return x*x*(3-2*x)
def mix(a,b,u): return a+(b-a)*u
def along(a,b,u): return (mix(a[0],b[0],u),mix(a[1],b[1],u))
def off(a,dx,dy): return (a[0]+dx,a[1]+dy)
def span(a,b): return (b[0]-a[0],b[1]-a[1])
def step(a,d,angle): return off(a,d*sin(angle),-d*cos(angle))
def plane(p,ang):
    x,y=cos(ang),sin(ang)
    return lambda a,b:(p[0]+a*x-b*y,p[1]+a*y+b*x)
def hue(r,g,b): return torch.tensor([r,g,b],dtype=torch.float32)
def v3(x): return x[...,None]

def hermite(t,a,b,ma,mb):
    return a+t*(ma+t*(3*(b-a)-2*ma-mb+t*(ma+mb+2*(a-b))))
def keyed(t,keys):
    for k in range(1,len(keys)):
        x,b,*m=keys[k]
        if t<=x:
            x0,a,*m0=keys[k-1]
            if not m0:
                xprev,prev=keys[max(0,k-2)][:2]
                m0=[(b-prev)/(x-xprev)]
            if not m:
                xnext,nxt=keys[min(len(keys)-1,k+1)][:2]
                m=[(nxt-a)/(xnext-x0)]
            dt=x-x0
            return hermite(clamp((t-x0)/dt),a,b,m0[0]*dt,m[0]*dt)
    return keys[-1][1]

# Independent fore and rear girdles and ground-locked toe events. The speed ramp
# has an exact primitive, so the runner can ask for any frame in any order.
def ramp(t): return smooth((t-2.40)/1.15)
def delta(t):
    u=clamp((t-2.4)/1.15)
    return 1.15*(u**3-.5*u**4)+max(0.,t-3.55)
def beat(t): return .411+1.24*t+.206*delta(t)
def distance(t): return 6.37*t+2.77*delta(t)
def when(p):
    t=(p-.411)/1.24
    for i in range(3):
        t-=(beat(t)-p)/(1.24+.206*ramp(t))
    return t
def body(t):
    ph=tau*beat(t)
    f=ramp(t)
    hy=1.211-.092*cos(ph-.63)-.024*cos(2*ph-1.8)
    sy=1.144-.068*cos(ph-3.22)-.046*cos(2*ph-.24)
    xh=-.626+.032*sin(ph+1.51)-.012*f
    xs=.57+.036*sin(ph-1.2)+.024*f
    return (xh,hy),(xs,sy)

class Leg:
    def __init__(self,t,idx):
        self.fore=fore=idx>1
        self.near=near=bool(idx%2)
        self.z=(.155 if fore else .176)*(1 if near else -1)
        phase=(0.,.137,.327,.463)[idx]
        self.id=idx
        self.contact=c=floor(beat(t)-phase)+phase
        self.u=u=beat(t)-c
        self.base=.57 if fore else -.626
        self.reach=(.403,.734,.553,.85)[idx]
        self.extra=(.04,.084,.068,.106)[idx]
        self.dur=d=.208-.022*ramp(when(c))
        start=self.base+self.reach+self.extra*ramp(when(c))
        self.anchor=world=start+distance(when(c))
        end=world-distance(when(c+d))
        nxt=self.base+self.reach+self.extra*ramp(when(c+1))
        rate=lambda p: -(6.37+2.77*ramp(when(p)))/(1.24+.206*ramp(when(p)))
        self.down=u<=d
        self.load=sin(pi*min(u/d,1))**1.2
        if self.down:
            x=world-distance(t)
            yy=0
            angle=2*(1-smooth(u/.035))-48*smooth((u/d-.69)/.4)
        else:
            f=ramp(t)
            if fore:
                x=keyed(u,[(d,end,rate(c+d)),(.315,self.base-.794+.126*near-.095*f,0),
                   (.5,self.base-.495+.039*near),(.697,self.base+.008),
                   (.804,self.base+.344+.082*near),(.937,nxt+.174,0),(1.,nxt,rate(c+1))])
                yy=keyed(u,[(d,0.,.5),(.30,.186),(.464,.45),(.637,.531),
                   (.755,.526),(.845,.426),(.94,.182),(1.,0.,-1.33)])
                angle=keyed(u,[(d,-42,-500),(.33,-105),(.53,-144),(.687,-122),
                               (.775,-79),(.90,-13),(.963,10,0),(1.,2,-80)])
            else:
                x=keyed(u,[(d,end,rate(c+d)),(.34,self.base-1.048+.117*near-.119*f,0),
                    (.508,self.base-.742+.138*near),(.696,self.base-.034+.152*near),
                    (.854,nxt-.094),(.93,nxt+.162,0),(1.,nxt,rate(c+1))])
                yy=keyed(u,[(d,0,.7),(.316,.192),(.454,.322,0),(.66,.225),
                     (.792,.173),(.935,.078),(1.,0.,-1.21)])
                angle=keyed(u,[(d,-42,-528),(.348,-104,0),(.516,-67),(.675,-26),
                        (.833,-6),(.975,3,0),(1.,2,-65)])
        self.ang=angle*pi/180
        yy+=.108*max(0.,sin(self.ang))
        self.toe=(x,yy)
        self.local=plane(self.toe,self.ang)
        self.fetlock=fet=self.local(-.125-.037*self.load,.185-.052*self.load)
        hip,shoulder=body(t)
        self.root=root=off(shoulder if fore else hip,
               (.066 if fore else .03)*cos(tau*(u+.075)),.012*cos(tau*u))
        dx,dy=span(root,fet)
        r=hypot(dx,dy)
        theta=atan2(dx,-dy)
        # The humerus closes against the radius while the carpus swings forward.
        # At the back, solve the cannon first, then the femur and tibia.
        if fore:
            la,lb,lc=.407,.443,.345
            beta=acos(clamp((r*r+la*la-(lb+lc-.0005)**2)/(2*r*la),-1,1))
            target=keyed(u,[(0,-25),(.22,-63),(.395,-60),(.611,-28),
                      (.765,-4),(.882,3),(.967,-11),(1.,-25)])
            swing=smooth((u-d+.018)/.112)*smooth((1-u)/.104)
            alpha=mix(theta-beta,clamp(target*pi/180,theta-beta,theta+beta),swing)
            self.first=j=step(root,la,alpha)
            dx,dy=span(j,fet)
            dist=hypot(dx,dy)
            angle=acos(clamp((dist*dist+lb*lb-lc*lc)/(2*lb*dist),-1,1))
            self.second=off(along(j,fet,lb*cos(angle)/dist),-dy*lb*sin(angle)/dist,dx*lb*sin(angle)/dist)
        else:
            la,lb,lc=.434,.472,.378
            beta=acos(clamp((r*r+lc*lc-(la+lb-.001)**2)/(2*r*lc),-1,1))
            target=keyed(u,[(0,14+10*near),(.092,3+10*near),(.218,-33+11*near),
                        (.35,-54),(.474,-37),(.608,-3),(.732,32),(.83,37+4*near),(.926,24+8*near),(1,14+10*near)])
            alpha=clamp(target*pi/180,theta-beta,theta+beta)
            self.second=j=step(fet,-lc,alpha)
            dx,dy=span(root,j)
            dist=hypot(dx,dy)
            angle=acos(clamp((dist*dist+la*la-lb*lb)/(2*la*dist),-1,1))
            self.first=off(along(root,j,la*cos(angle)/dist),-dy*la*sin(angle)/dist,dx*la*sin(angle)/dist)

# Shape-preserving splines for the changing contour, depth and offset of each section.
# A small radial table is built only for the current draw.
def circular(profile):
    result=[]
    for row in profile:
        s,up,lo,depth,*shift=row
        result.append((s,(up+lo)*.5,((up-lo)*.5)**2,depth**2,*[shift[0] if shift else 0.]))
    return result

def tabulate(profile,n=192):
    p=circular(profile)
    rows=[]
    for k in range(len(p)-1):
        a,b=p[k:k+2]
        prev=p[max(0,k-1)]; nxt=p[min(len(p)-1,k+2)]
        i0=round(n*a[0]); i1=round(n*b[0])
        width=b[0]-a[0]
        slopes=[]
        for j in range(1,5):
            m=(b[j]-a[j])/width
            d=(a[j]-prev[j])/(a[0]-prev[0]) if k>0 else m
            e=(nxt[j]-b[j])/(nxt[0]-b[0]) if k+2<len(p) else m
            ma=2*m*d/(m+d) if m*d>0 else 0.
            mb=2*m*e/(m+e) if m*e>0 else 0.
            slopes.append((a[j],b[j],ma*width,mb*width))
        for i in range(i0,i1):
            rows.append([hermite((i-i0)/(i1-i0),*args) for args in slopes])
    rows+=[p[-1][1:],p[-1][1:]]
    return torch.tensor(rows,dtype=torch.float32)

def scallop(half,deep,curve=0):
    return [(0,0,0,0),(.17,.75*half,-.75*half,.77*deep),
            (.4,half+curve,-half+curve,deep),(.72,.81*half+curve,-.77*half+curve,.71*deep),(1,0,0,0)]

class Exposure:
    def __init__(self,w,h,t,assets,final):
        self.w,self.h,self.t,self.assets=w,h,t,assets
        self.ph=ph=tau*beat(t)
        self.roll=ramp(t)
        self.hip,self.shoulder=body(t)
        self.X=distance(t)
        self.xmid=w*(.548+.01*sin(1.8*t-.3)+.004*sin(ph))
        self.rail=h*(.797+.005*cos(ph-1.2)-.003*sin(2.18*t))
        self.scale=h*(.383-.006*self.roll+.0025*cos(1.4*t+.5))
        self.Xgrid=(torch.arange(w,dtype=torch.float32)-self.xmid)/self.scale
        self.Ygrid=(self.rail-torch.arange(h,dtype=torch.float32))/self.scale
        self.legs=[Leg(t,k) for k in range(4)]
        self.field=torch.zeros(3,h,w)
        self.cache={}
        self.drift=.14+.033*cos(t*1.3)
        self.elev=.118+.016*sin(t*1.6)
        self.crossing=1.16-(t-3.04)*3.64

    def sculpt(self,a,b,profile,z,seed,power=1.,groom=1.,relief=0.,flame=0.):
        # A swept solid. Cross-sections are ellipses allowed to decentre
        # independently in the two transverse directions.
        if isinstance(z,tuple): z0,z1=z
        else: z0=z1=z
        a=off(a,-z0*self.drift,-z0*self.elev)
        b=off(b,-z1*self.drift,-z1*self.elev)
        ax,ay=span(a,b)
        length=hypot(ax,ay)
        if length<.003: return
        ax/=length; ay/=length
        radius=max(max(abs(p[1]),abs(p[2])) for p in profile)
        extent=max((p[1]-p[2])*.5 for p in profile)
        padx=radius*abs(ay)+.004
        pady=radius*abs(ax)+.004
        x0=max(0,int(self.xmid+(min(a[0],b[0])-padx)*self.scale))
        x1=min(self.w,2+int(self.xmid+(max(a[0],b[0])+padx)*self.scale))
        y0=max(0,int(self.rail-(max(a[1],b[1])+pady)*self.scale))
        y1=min(self.h,2+int(self.rail-(min(a[1],b[1])-pady)*self.scale))
        if x0>=x1 or y0>=y1: return
        dx=self.Xgrid[None,x0:x1]-a[0]
        dy=self.Ygrid[y0:y1,None]-a[1]
        s=(dx*ax+dy*ay)/length
        v=dy*ax-dx*ay
        key=tuple(profile)
        if key not in self.cache: self.cache[key]=tabulate(profile)
        raw=s.clamp(0.,1.)*192.
        k=raw.long()
        lut=self.cache[key]
        mid,ry2,rz2,bias=torch.lerp(lut[k],lut[k+1],v3(raw-k)).unbind(-1)
        ry=ry2.clamp_min(1.e-9).sqrt()
        side=v-mid
        opacity=sat(.52+self.scale*torch.minimum(ry-side.abs(),length*torch.minimum(s,1.-s)))
        opacity*=((s>0)&(s<1)).float()
        rho=(side/ry).clamp(-1,1)
        c=(1.-rho.square()).clamp_min(0).sqrt()
        front=z0+(z1-z0)*s+bias+rz2.clamp_min(0).sqrt()*c
        # The two helical wire families follow longitudinal directions in
        # object space. Estimate the width of a pixel in the cross-thread
        # direction, integrating the brightest core as the turns converge.
        phi=rho.asin()
        count=extent*95.
        skein=phi*count
        bend=seed*.87+phi*3.68
        flow=skein+(groom*count)*(.116*torch.sin(s*5.6+bend*.47)
                                  +.058*torch.sin(s*8.5+phi*2.68+seed))
        coil=flow+.29*torch.sin(s*11.+skein*.31+seed)+seed*3.
        # Avoid flicker on tightly curved sections and at limb extremities.
        freq=(count/self.scale)/(ry*c+.0004)
        freq=freq.clamp(max=1.3)
        width=(.004+freq.square()*.193).sqrt()
        def thread(q,w):
            core=(q-q.round())/w
            return torch.exp(-core.square())*(.087/w)+.155*ease((w-.24)/.25)
        line=thread(coil,width)
        slant=skein*.702+groom*count*.109*torch.cos(s*9.1+phi*1.3+seed)+seed*1.92
        weave=thread(slant,width*.79+.013)
        # Bundling and occasional hot, polished threads.
        group=.5+.5*torch.cos(.94*flow+seed*3.2+1.4*torch.sin(5.*s+phi))
        gold=.5+.5*torch.sin(coil*2.40+seed+.7*torch.cos(s*4.2+phi))
        if relief:
            front=front+c*relief*(.6*group+.4*torch.sin(phi*9.+s*3.48+seed))
        shine=(.034+.066*group+line*(.61+1.36*gold+4.2*gold**8)+weave*(.45+.4*group))
        # Suppress the unresolved azimuthal modes near the silhouette.
        local=ease((freq-.34)*1.65)
        shine=torch.lerp(shine,.411+.066*group,local)
        shine*=power*(.52+.841*group)
        shine+=flame
        weight=torch.exp((front*75.).clamp(-52.,52.))*opacity
        self.field[0,y0:y1,x0:x1]+=weight
        self.field[1,y0:y1,x0:x1]+=weight*shine
        self.field[2,y0:y1,x0:x1]=torch.maximum(self.field[2,y0:y1,x0:x1],opacity)

    def model_leg(self,leg):
        fore,near=leg.fore,leg.near
        z=leg.z
        s,e,k,f=leg.root,leg.first,leg.second,leg.fetlock
        side=1 if near else -1
        ankle=z-.022*side
        cut=leg.id*13.09
        lit=1 if near else .415
        def part(a,b,profile,z,seed,power=1.,groom=.83,relief=.0,flame=.0):
            self.sculpt(a,b,profile,z,cut+seed,power*lit,groom,relief,flame)
        def pull(a,b,l,r): return along(a,b,-l),along(a,b,1+r)
        if not fore:
            # Gluteals, biceps femoris and the taper into the patella.
            crown=off(self.hip,-.084,.263)
            part(crown,along(s,e,1.16),[(0,0,0,0),(.12,.148,-.169,.122),(.344,.233,-.201,.185),
                (.524,.214,-.206,.177),(.73,.151,-.142,.108),(.89,.086,-.078,.076),(1,0,0,0)],
                (.134*side,z+.014*side),.91,1.11,1.25,.006)
            part(off(self.hip,-.236,.161),along(s,e,.975),[(0,0,0,0),
                (.206,.113,-.106,.111),(.43,.134,-.11,.143),(.66,.094,-.094,.072),
                (.888,.054,-.05,.035),(1,0,0,0)],(.178*side,.189*side),1.01,.85,.71,.004)
            # Caudal edge of the thigh, independent of stifle flexion.
            part(off(self.hip,-.188,.106),along(e,k,.419),
                [(0,0,0,0),(.26,.124,-.104,.085),(.56,.11,-.09,.084),
                (.82,.081,-.041,.054),(1,0,0,0)],(.153*side,z),.149,.881,.66,.002)
            part(*pull(e,k,.19,.089),[(0,0,0,0),(.196,.103,-.091,.097),(.396,.093,-.078,.073),
                (.617,.061,-.041,.052),(.834,.045,-.042,.046),(.928,.04,-.032,.034),(1,0,0,0)],
                z,1.01,1.03,.84,.001)
            # Raised Achilles against the flatter surface of the gaskin
            part(along(s,e,.626),off(k,-.018,.031),scallop(.029,.027,-.007),z,1.79,.83,.57)
            # The point of hock follows the angle between tibia and cannon.
            # With the leg extended this section is nearly flush to the shank.
            line=along(along(e,k,.794),along(k,f,.246),.5)
            bent=smooth((hypot(*span(line,k))-.006)/.054)
            part(off(along(e,k,.84),-.017*bent,.024*bent),along(k,f,.209),
                scallop(.037+.011*bent,.039+.006*bent,-.012*bent),
                z,1.93,1.04,.54)
        else:
            # Scapular muscles rotate with each shoulder, cartilage just under the withers.
            crest=off(self.shoulder,-.321-.035*cos(tau*leg.u),.334)
            part(crest,along(crest,s,1.27),[(0,0,0,0),(.142,.101,-.12,.087),(.322,.159,-.181,.137),
                (.53,.165,-.178,.158),(.745,.134,-.158,.122),(.905,.089,-.09,.076),(1,0,0,0)],
                (.077*side,z+.013*side),1.63,1.1,.76,.005)
            part(off(crest,-.053,-.126),along(s,e,1.065),[(0,0,0,0),(.27,.126,-.107,.112),
                (.52,.159,-.135,.132),(.717,.14,-.096,.12),(.906,.081,-.067,.059),(1,0,0,0)],
                (.16*side,.173*side),1.91,1.05,.85,.004)
            part(*pull(s,e,.233,.23),[(0,0,0,0),(.159,.098,-.117,.101),(.394,.099,-.118,.115),
                (.688,.082,-.071,.088),(.85,.064,-.07,.061),(1,0,0,0)],
                (z,.177*side),2.24,1.04,1.11,.002)
            part(*pull(e,k,.186,.115),[(0,0,0,0),(.2,.068,-.082,.077),(.343,.082,-.081,.078),
                  (.572,.063,-.051,.058),(.77,.042,-.036,.043),(.911,.042,-.043,.041),(1,0,0,0)],
                 (z,ankle),2.98,1.,.68,.002)
            part(along(e,k,.813),along(k,f,.192),scallop(.046,.042),ankle,3.5,.95,.72)
        # Cannon, flexor tendon, fetlock, pastern and coronet
        part(*pull(k,f,.125,.094),[(0,0,0,0),(.095,.039,-.036,.037),(.267,.027,-.032,.029),
            (.513,.024,-.029,.026),(.76,.026,-.032,.028),(.91,.038,-.041,.042),
            (1,0,0,0)],(z if not fore else ankle,ankle),4.,1.26,.45)
        dx,dy=span(k,f)
        dlen=hypot(dx,dy)
        tendon=(dy*.019/dlen,-dx*.019/dlen)
        part(off(k,*tendon),off(f,*tendon),scallop(.016,.017),ankle,5.,.95,.27)
        part(along(k,f,.857),along(f,leg.local(-.061,.055),.353),scallop(.041,.043),
             ankle,4.25,1.06,.56)
        part(along(f,leg.local(-.061,.045),-.18),leg.local(-.06,.023),
             [(0,0,0,0),(.16,.038,-.039,.036),(.49,.03,-.031,.031),(.747,.043,-.046,.044),
               (.881,.042,-.045,.04),(1,0,0,0)],ankle,4.75,1.21,.62)
        # Sloping wall and a lip of polished horn
        part(leg.local(-.128,.0),leg.local(.002,.0),[(0,.041,.025,0),(.08,.062,.003,.033),
          (.343,.081,.004,.051),(.665,.07,.001,.049),(.938,.014,0,.022),(1,0,0,0)],
          ankle,2.1,.53,.32)
        part(leg.local(-.123,.004),leg.local(.002,.001),scallop(.006,.024),ankle+.019,
             3.2,1.,.2,0.,.96)

    def horse(self):
        h,s=self.hip,self.shoulder
        for leg in self.legs: self.model_leg(leg)
        # Main ribcage, lower flank hollowing behind the ribs.
        self.sculpt(off(h,-.312,.011),off(s,.156,.023),
            [(0.,.005,.005,.0),(.037,.171,-.167,.16),(.085,.25,-.237,.234),
             (.16,.304,-.286,.29),(.247,.292,-.274,.287),(.368,.249,-.265,.257),
             (.52,.242,-.332,.308),(.626,.276,-.357,.319),(.756,.354,-.336,.29),
             (.877,.32,-.293,.251),(.962,.223,-.169,.153),(1,0,0,0)],
             0.,.53,1.,.85,.005)
        self.sculpt(off(h,.13,.17),off(s,-.098,-.155),
              [(0,0,0,0),(.22,.103,-.105,.056),(.49,.103,-.114,.079),
              (.788,.082,-.075,.061),(1,0,0,0)],(.166,.209),2.,.83,.73,.003)
        # The head balances the gallop with a lower, longer final carriage.
        ty=self.t
        pitch=sin(self.ph-.33)
        self.poll=poll=off(s,.47+.086*self.roll+.018*pitch,
             .521-.098*self.roll+.048*sin(self.ph-1.21)+.013*cos(ty*3.8))
        start=off(s,-.329,.034)
        end=off(poll,.086,-.005)
        self.neck=(start,end)
        self.sculpt(start,end,[(0,.11,-.126,.072),(.135,.258,-.236,.174),
             (.321,.294,-.271,.226),(.502,.265,-.238,.187),(.72,.205,-.16,.124),
             (.863,.151,-.121,.102),(.94,.12,-.122,.085),(1,0,0,0)],0.,6.14,1.,.92,.004)
        self.sculpt(off(s,-.123,.192),off(poll,-.02,.007),
              [(0,0,0,0),(.26,.107,-.119,.094),(.57,.08,-.071,.061),
                (.856,.046,-.042,.035),(1,0,0,0)],(.147,.066),1.86,.91,.87,.002)
        self.sculpt(off(s,.062,.001),off(poll,.029,-.12),scallop(.064,.061,-.026),
               (.124,.056),2.64,.94,.64,.002)
        self.face(poll)

    def face(self,pole):
        self.ahead=a=-.943+.077*sin(self.ph+.44)+.082*self.roll
        self.head=q=plane(pole,a)
        # Ears face the direction of travel, with the far ear turning at the surge.
        for j in (0,1):
            x=(-.069,.002)[j]
            z=(-.059,.064)[j]
            flick=.47*exp(-((self.t-2.63)/.214)**2)+.22*exp(-((self.t-4.842)/.142)**2)
            ang=(1.595+flick if not j else .986+.32*flick)+.084*sin(self.ph+.8*j)+.034*cos(self.t*6.1)
            length=(.165,.162)[j]+.003*sin(self.ph)
            base=off(pole,x,.044-.023*j)
            tip=off(base,length*cos(ang),length*sin(ang))
            self.sculpt(base,tip,[(0,0,0,0),(.232,.026,-.028,.021),(.546,.028,-.025,.022),
                         (.82,.013,-.011,.01),(1,0,0,0)],z,3.+j,.94,.42)
            self.sculpt(along(base,tip,.315),along(base,tip,.917),
                         scallop(.014,.005,.003),z+.02,3.1+j,.065,.12)
        self.sculpt(q(-.072,0),q(.552,0),
          [(0,0,0,0),(.075,.082,-.089,.084),(.171,.108,-.153,.112),(.307,.123,-.195,.124),
           (.424,.121,-.178,.128),(.524,.11,-.158,.108),(.636,.094,-.098,.088),
           (.764,.076,-.081,.083),(.864,.083,-.082,.09),(.927,.08,-.069,.074),
           (.98,.043,-.044,.046),(1,.016,.016,.0)],.003,2.417,1.,.81,.003)
        # Rounded masseter and the lower jaw.
        self.sculpt(q(.038,-.08),q(.286,-.092),
             [(0,0,0,0),(.19,.078,-.091,.061),(.428,.096,-.103,.082),(.747,.067,-.076,.061),
              (1,0,0,0)],.063,2.4,1.,.98,.002)
        self.sculpt(q(.168,-.127),q(.529,-.044),
             [(0,0,0,0),(.19,.047,-.052,.059),(.47,.039,-.026,.044),(.729,.034,-.033,.045),
               (.9,.029,-.03,.044),(1,0,0,0)],.012,2.1,.64,.41)
        self.sculpt(q(.361,-.063),q(.504,-.045),scallop(.006,.009,-.012),.087,3.44,.007,.31)
        self.sculpt(q(.391,-.074),q(.507,-.051),scallop(.003,.011,-.011),.083,4.21,.64,.28,.0,.39)
        self.sculpt(q(.372,.022),q(.528,.011),scallop(.047,.041,.005),.059,2.17,1.,.5)
        self.sculpt(q(.062,.071),q(.24,.046),scallop(.032,.046,.012),.083,2.8,1.2,.65)
        self.sculpt(q(.154,-.009),q(.405,.021),scallop(.027,.031,.008),(.116,.062),.484,.81,.38)

    def light(self):
        # Recover surface normals from the differentiable union. Small sections
        # retain the contrast of a wire while large joins have a longer falloff.
        weight,lux,op=self.field.unbind(0)
        z=weight.clamp_min(1.e-27).log()/75.
        def grad(z,k):
            return (z.roll(-1,k)-z.roll(1,k))*(.5*self.scale)
        dx=-grad(z,1)
        dy=grad(z,0)
        nz=(1.+dx.square()+dy.square()).rsqrt()
        nx=dx*nz;ny=dy*nz
        key=sat(.38*nx+.76*ny+.52*nz)
        edge=(1.-nz).clamp(0,1)
        spec=sat(-.55*nx+.42*ny+.721*nz)**17+.77*sat(.723*nx+.67*nz-.168*ny)**24
        film=sat(.66*ny-.51*nx+.38*nz)**23
        halo=sat(.38-nz+.7*ny-.466*nx)
        light=.119+.424*key+.824*spec+.64*film+.72*edge.square()+.78*halo
        bright=lux/weight.clamp_min(1.e-27)*light
        x=self.Xgrid[None,:];y=self.Ygrid[:,None]
        # A wave leaves the heart, crests at the poll and races along the topline.
        top=ease((y-.89)/.58)
        wave=torch.exp(-((x-self.crossing-.1*torch.cos(8*y))/.293)**2)*top
        wave+=torch.exp(-((x-.532-(self.t-2.837)*3.5)/.359)**2)*top*ease((x+.06)/.518)
        bright*=1.+1.36*wave+.73*exp(-((self.t-2.896)/.143)**2)
        warm=(.51*key+.5*spec+.45*halo+.66*wave).clamp_(0.,1.)
        red=bright*1.72
        green=bright*(.24+.357*warm)
        blue=bright*(.034+.118*warm+.14*wave)
        cold=(.068+.25*sat(.648*ny-.64*nx+.31*nz)**13)*(.6*edge+film*.56+.2)
        red+=.25*cold;green+=.68*cold;blue+=cold
        rgb=torch.stack((red,green,blue),-1)*v3(op)
        self.detail(rgb)
        return rgb,z,op

    def detail(self,img):
        q=self.head
        # Almond-shaped cornea, limbus, an elongated pupil, paired reflections
        # from the filaments and a slanting tear duct. Also flare the nostril.
        for eye in (True,False):
            cx,cy=q(.158,.037) if eye else q(.458,.031)
            d=.126 if eye else .089
            cx-=d*self.drift;cy-=d*self.elev
            a=self.ahead+(.294 if eye else -.351)
            radius=.069
            i0=max(0,int(self.xmid+(cx-radius)*self.scale))
            i1=min(self.w,2+int(self.xmid+(cx+radius)*self.scale))
            j0=max(0,int(self.rail-(cy+radius)*self.scale))
            j1=min(self.h,2+int(self.rail-(cy-radius)*self.scale))
            x=self.Xgrid[None,i0:i1]-cx
            y=self.Ygrid[j0:j1,None]-cy
            px=x*cos(a)+y*sin(a)
            py=y*cos(a)-x*sin(a)
            if eye:
                blink=1.-.78*exp(-((self.t-2.473)/.047)**2)
                u=px/.034; v=py/(.0194*blink)
                form=(u**2+v**2+.73*(u*v).abs()+.198*v+.42*u*v).clamp_min(0.).sqrt()
            else:
                u=px/.037; v=py/(.021+.0028*cos(self.ph))
                form=(u**2+(v+.58*(u**2)-.103)**2).sqrt()
            mask=ease((2.124-form)*1.284)
            f=sat((form-.723)*4.2)
            rim=torch.exp(-((form-1.154)*5.45)**2)*(.218+.21*torch.cos(v*2.41-.811))
            light=.001+.048*f+rim*1.62
            c=v3(light)*hue(1.64,.537,.096)
            if eye:
                iris=((px/.018)**2+(py/.014)**2).sqrt()
                lit=torch.exp(-((iris-.81)*5.3)**2)*sat(1.-v*1.58)*sat((.88-form)*10.)
                c+=v3(lit)*hue(1.023,.279,.027)
                gleam=torch.exp(-(((u-.049)**2)*5.+(v-.374)**2*33.))
                c+=v3(gleam)*hue(.16,.21,.28)
                xx,yy=-.007,.006*blink
                dash=torch.exp(-((x-xx)**2+(y-yy)**2)/(.0036**2))
                dash+=.5*torch.exp(-((x-.004)**2+(y-.003)**2)/(.0023**2))
                c+=v3(dash)*hue(4.8,3.6,2.4)
            block=img[j0:j1,i0:i1]
            block.lerp_(c,v3(mask))

    def deposit(self,buffer,x,y,z,radiance,surface=None,scale=1.):
        # Integrated linear-light splats. The point weights measure arc length,
        # so a section remains equally bright at arbitrary sampling density.
        w,h=self.w,self.h
        px=(x-z*self.drift)*self.scale+self.xmid
        py=self.rail-(y-z*self.elev)*self.scale
        px,py,rad=torch.broadcast_tensors(px,py,radiance)
        if scale:
            dl=(torch.diff(px,dim=-1).square()+torch.diff(py,dim=-1).square()).sqrt()
            dl=torch.cat([dl,dl[...,-1:]],-1)
            rad=rad*dl*scale
        ix=px.floor().long();iy=py.floor().long()
        rx=px-ix;ry=py-iy
        inside=(ix>=0)&(ix<w-1)&(iy>=0)&(iy<h-1)
        ix=ix.clamp(0,w-2);iy=iy.clamp(0,h-2)
        if surface is not None:
            front=surface[(py+.5).long().clamp(0,h-1),(px+.5).long().clamp(0,w-1)]
            rad=rad*ease((z+.011-front)*69.)
        rad=rad*inside
        idx=(iy*w+ix).view(-1)
        buf=buffer.view(-1)
        for delta,v in [(0,(1-rx)*(1-ry)),(1,rx*(1-ry)),(w,(1-rx)*ry),(w+1,rx*ry)]:
            buf.scatter_add_(0,idx+delta,(v*rad).reshape(-1))

    def crook(self,mat,zbuf):
        strand=torch.zeros_like(zbuf)
        n=self.assets['hair']
        s=torch.linspace(.0,1.,max(200,round(self.scale*1.78)))[None,:]
        sn=torch.sin; cs=torch.cos
        def lag(turn):
            return tau*(beat(self.t)-turn*(1.24+.206*self.roll))
        f=self.roll
        # Long tail. Its groups of coarse hairs move with delayed pelvic motion.
        b,a,c,d,e,m,q,g,l=n[:468].T[:,:,None]
        length=(.616+.692*(1.-b*b))*(1.-.043*f)
        u=s*length
        curl=lag(.41*u)
        top=self.hip[1]+.177
        rootx=self.hip[0]-.228
        buoy=.061*sn(curl+.512)+.038*sn(curl*1.68+1.4*u)
        band=torch.floor(a*11.)
        phase=band*.619
        skein=sn(curl+phase+u*4.2)
        flutter=sn(curl*.95+phase*2.75-u*2.86)
        wisps=(.09+g*.135)*sn(-u*7.7+1.95*self.t+phase)
        x=rootx-u*(1.+.04*sn(phase+u*3.27))
        y=top+.074*(1.-torch.exp(-8.8*u))-.34*u**1.64+.11*f*u
        y+=.48*u*(buoy+.18*skein)+u*.081*flutter
        y-=.114*s*(1.-m)*a+.058*s*sn(phase-u*3.6+self.ph*.68)+u*.31*wisps
        y+=u*(.123*(d-.47)+.028*sn(l*12.+u*8.-self.ph))
        y+=(.074+u*.018)*(a-.5)
        z=(.109+u*.16)*(c-.5)+.058*u*cs(phase+curl)
        pr=torch.exp(-((x-self.crossing)/.357)**2)
        rad=(.073+.98*m**5)*(.41+.59*cs(phase+.13)**4)
        rad=rad*(1.-s**3)**.49*ease((u+.013)/.162)*(.72+.83*s+2.95*pr)
        self.deposit(strand,x,y,z,rad,zbuf)
        # Mane. Distributed roots on the nuchal crest, an embedded travelling
        # wave and a progressively less constrained set of locks near the tips.
        start,end=self.neck
        dx,dy=span(start,end)
        L=hypot(dx,dy)
        b,a,c,d,e,m,q,g,l=n[468:1014].T[:,:,None]
        root=.284+.64*a
        crown=.294-.206*(root-.316).clamp_min(0.)-.066*(root-.326)**2
        rootx=start[0]+dx*root-dy/L*(crown-.019)
        rooty=start[1]+dy*root+dx/L*(crown-.019)
        length=(.216+.609*(.36+.64*root)*(.47+.69*b))*(1.+.11*f)
        u=s*length
        band=torch.floor(a*17.)
        phase=band*2.39
        curl=lag(.51*u)
        plume=.083+.047*sn(curl+.23)+.074*sn(phase+curl-.83*u)
        x=rootx-u+.037*sn(phase+curl*.46)*s
        y=rooty+(.047+.033*q)*(1.-torch.exp(-20.*u))
        y+=u*(.51*plume-.059-.326*u)+.09*s*sn(phase+.644*curl-u*6.1)
        y+=u*(.162*(d-.5)+.041*sn(g*12.+u*8.2-self.ph*1.6))
        y-=.131*s**1.6*e**3
        z=(.041+.147*s)*(2.*c-1.)+.056+.077*s*sn(phase-u*2.+curl)
        pr=torch.exp(-((x-self.crossing)/.35)**2)
        rad=(.079+1.22*m**4)*(.52+.57*cs(phase+.34)**2)
        rad=rad*(1.-s**3)**.61*ease((u+.029)/.151)*(1.+3.68*pr)
        self.deposit(strand,x,y,z,rad,zbuf)
        # Smaller forelock, moving separately from the ears.
        b,a,c,d,e,m,q,g,l=n[1014:].T[:,:,None]
        u=s*(.087+.19*a)
        x=self.poll[0]+.038+.05*c-u+.025*sn(u*12.+self.ph)
        y=self.poll[1]+.046+.073*sn(u*11.)+.029*d+.258*u*(q-.5)+.039*s*sn(self.ph-6.*u+4*a)
        z=.077*(2*c-1.)+.062
        rad=(.047+.56*m**5)*(1.-s**1.6)*(.837+2.4*torch.exp(-((x-self.crossing)/.35)**2))
        self.deposit(strand,x,y,z,rad,zbuf)
        factor=self.scale/414.
        amount=strand*factor
        exposed=amount/(1.+.157*amount)
        hot=torch.exp(-((self.Xgrid[None,:]-self.crossing)/.319)**2)
        mat+=v3(exposed)*hue(2.25,.522,.081)+v3(exposed*hot)*hue(2.39,1.34,.743)
        return amount


    def glints(self,fg,z):
        # Draw select continuous flywires across the seams of the different
        # muscle volumes. Their centres follow cubic paths in the skeleton's
        # moving frames. Reproject the paths onto the visible shell.
        guides=[]
        def lock(a,b,c,d,thickness,zbase,energy=1.):
            guides.append((*a,*b,*c,*d,thickness,zbase,energy))
        rear,fore,q=self.hip,self.shoulder,self.head
        r=lambda x,y: off(rear,x,y)
        f=lambda x,y: off(fore,x,y)
        # From hip to shoulder, underneath the ribs, and over the crest.
        lock(r(-.21,.216),r(.222,.416),f(-.514,-.008),f(.047,.28),.019,.14,1.05)
        lock(r(-.041,.22),r(.39,.224),f(-.502,-.232),f(-.087,.184),.024,.25,.75)
        lock(r(.11,.149),r(.37,.136),f(-.524,-.394),f(-.04,-.059),.014,.267,.64)
        lock(r(.063,-.037),r(.477,-.181),f(-.364,-.451),f(-.025,-.173),.013,.236,.93)
        lock(r(.056,-.194),r(.426,-.214),f(-.324,-.523),f(-.029,-.256),.008,.14,1.2)
        lock(r(-.112,.246),f(-.688,.058),f(-.133,.572),q(.158,.053),.015,.097,.95)
        lock(f(-.134,-.124),f(-.216,.243),f(.23,.34),q(.073,.051),.019,.188,.79)
        lock(f(-.143,-.224),f(.153,.014),f(-.012,.213),q(.182,-.094),.021,.156,.83)
        lock(f(.112,.085),f(.15,.179),q(.01,-.164),q(.102,-.137),.012,.067,1.16)
        # Facial brush strokes, orbital ridge and cheek.
        lock(q(.006,.065),q(.133,.125),q(.192,.098),q(.401,.051),.008,.083,.89)
        lock(q(.098,.037),q(.113,.077),q(.167,.095),q(.244,.042),.004,.121,1.5)
        lock(q(.097,.008),q(.129,-.031),q(.248,-.035),q(.384,.003),.006,.121,.9)
        lock(q(.033,-.089),q(.143,-.244),q(.227,-.144),q(.334,-.093),.01,.097,.82)
        lock(q(.276,.046),q(.369,.036),q(.361,.081),q(.492,.062),.004,.068,1.02)
        # The highlight goes round the patella rather than stopping there.
        hind=self.legs[1];leg=self.legs[3]
        e,k=hind.first,hind.second
        lock(r(-.088,.259),r(-.308,.044),off(e,-.173,-.022),off(e,.023,-.012),.017,.275,1.28)
        lock(r(-.223,.129),r(-.281,-.202),off(e,.034,.039),off(k,-.013,.025),.012,.203,.94)
        lock(r(.052,.237),r(.123,.024),off(e,.092,.047),off(k,.094,.01),.017,.224,.91)
        lock(r(-.092,.209),r(.235,-.039),off(e,-.114,-.02),off(k,-.02,.091),.012,.31,.81)
        s,e,k=leg.root,leg.first,leg.second
        lock(f(-.29,.307),f(-.334,.086),off(s,-.019,.136),off(e,-.015,-.043),.021,.275,1.11)
        lock(f(-.227,.234),off(s,.132,.022),off(e,.049,-.068),along(e,k,.758),.014,.231,1.01)
        lock(f(-.426,.211),f(-.438,-.149),off(e,-.081,.078),along(e,k,.625),.011,.26,.89)
        for leg in (hind,self.legs[3]):
            e,k,j=leg.first,leg.second,leg.fetlock
            lock(off(e,-.031,.025),off(k,-.013,.084),off(k,.01,-.042),off(j,.011,.005),.005,.193,.91)
            lock(off(k,-.011,.043),along(k,j,.38),off(j,-.071,-.057),leg.local(-.036,.049),.005,.156,1.16)
        # Orient the bundle relative to its tangent and vary thread density.
        a,b,c,d,e,f,g,h,radius,base,lit=torch.tensor(guides).T[:,:,None,None]
        u,w0,k,m=self.assets['stray'][:len(guides)].permute(2,0,1)[...,None]
        s=torch.linspace(0.,1.,max(164,round(self.scale*1.73)))[None,None,:]
        q=1.-s
        ax=a*q**3+3.*c*q*q*s+3.*e*s*s*q+g*s**3
        ay=b*q**3+3.*d*q*q*s+3.*f*s*s*q+h*s**3
        dx=q*q*(c-a)+2.*s*q*(e-c)+s*s*(g-e)
        dy=q*q*(d-b)+2.*s*q*(f-d)+s*s*(h-f)
        inv=torch.rsqrt(.0001+dx*dx+dy*dy)
        twist=(.82*torch.sin(s*5.9+w0*6.)+.5*torch.sin(3.*s+u*4.78))*radius
        x=ax+dy*inv*twist
        y=ay-dx*inv*twist
        px=x-self.drift*base; py=y-self.elev*base
        iz=((self.rail-py*self.scale).round().long()).clamp(0,self.h-1)
        ix=((self.xmid+px*self.scale).round().long()).clamp(0,self.w-1)
        front=z[iz,ix]
        alpha=ease((front-base+.121)/.099)*ease((base+.141-front)/.138)
        flare=(.247+.88*torch.cos(4.7*s+3.67*u-.098*self.ph)**4)
        flux=(.19+1.47*k**4)*lit*alpha*flare*(4.*s*q)**.86
        flux*=.82+1.41*torch.exp(-((x-self.crossing)/.27)**2)
        out=torch.zeros_like(z)
        self.deposit(out,px,py,0.,flux,None)
        out*=self.scale/413.
        fg+=v3(out/(1.+.196*out))*hue(1.59,.446,.083)

    def spraylight(self,fg,z):
        # Cooling embers stream off the loose hairs. Each point has its own
        # age, throw, depth and colour falloff in the wake.
        points=self.assets['embers']
        out=torch.zeros_like(z)
        for kind in range(2):
            a,b,c,d,e,f,g,m=points[kind].T[:,:,None]
            u=(self.t*(.856+.626*b)+a)%1.
            phase=tau*(beat(self.t)-.39*u)
            if kind:
                x=self.hip[0]-.35-1.89*u
                y=self.hip[1]+.191-.475*u+.089*torch.sin(phase-4.14*u)
                y+=u*(.553*(g-.518)-.46*c)
            else:
                x=self.poll[0]-.067-1.7*u-.27*g
                y=self.poll[1]+.046-.54*u+.093*torch.sin(phase-5.14*u)
                y+=u*(.32*(g-.46)+.17*c)
            lateral=(m-.432)*.64
            bell=torch.sin(pi*u)**1.64
            surge=torch.exp(-((x-self.crossing+.213)/.672)**2)
            dt=torch.linspace(0.,1.,13)[None,:]
            trail=x-dt*(.008+.033*e**2+.005*surge)
            ys=y+.004*dt*torch.sin(phase)
            heat=bell*(.059+.86*f**5)*(1.-dt**1.12)*(.72+4.19*surge)
            self.deposit(out,trail,ys,lateral,heat,z)
        fg+=v3(out)*hue(2.25,.674,.152)

    def noise(self,x,y,seed=0):
        x,y=torch.broadcast_tensors(x*.00390625+seed*.149, y*.00390625+seed*.294)
        uv=torch.stack([x-x.floor(),y-y.floor()],-1)
        return F.grid_sample(self.assets['noise'],(uv*2.-1.)[None],align_corners=True)[0,0]

    @staticmethod
    def resize(rgb,w,h):
        return F.interpolate(rgb.permute(2,0,1)[None],size=(h,w),mode='bilinear',
                       align_corners=False)[0].permute(1,2,0).contiguous()

    def atmosphere(self):
        w,h=self.w//2,self.h//2
        u=(torch.arange(w)[None,:]+.5)/w
        v=(torch.arange(h)[:,None]+.5)/h
        # A luminous slip of sky across ridges behind the rail.
        x=u-.5+self.X*.00117
        y=v+.007*sin(self.t*.972)
        light=torch.exp(-((x-.157)**2*5.2+(y-.507)**2*7.5))
        cirrus=self.noise(x*4.,y*9.,1)*.47+self.noise(x*8.,y*19.,2)*.28
        cirrus+=self.noise(x*20.,y*41.,3)*.14+self.noise(x*47.,y*95.,4)*.053
        blue=light*(1.+cirrus*.512)
        lit=ease((y+.05)/.712)
        rgb=hue(.0014,.0034,.011)+v3(blue)*hue(.011,.047,.082)
        rgb+=v3(lit**2)*hue(.026,.103,.174)
        # Remote ice haze and sparse, defocused starlight.
        haze=torch.exp(-((y-.519+cirrus*.037)/.13)**2)*(.52+light*.48)
        rgb+=v3(haze)*hue(.015,.027,.033)
        speck=self.assets['stars']
        sky=torch.zeros(h,w)
        xa=(speck[:,0]-self.X*.00014)%1.
        ya=speck[:,1]*.525
        for dx,dy,energy in ((0,0,1.),(1,0,.21),(-1,0,.21),(0,1,.19),(0,-1,.19)):
            coords=(ya*h+dy).long().clamp(0,h-1)*w+(xa*w+dx).long()%w
            sky.view(-1).scatter_add_(0,coords,energy*speck[:,2]**5)
        rgb+=v3(sky*(.47+cirrus*.151))*hue(.055,.082,.11)
        for n,(bottom,travel,mod,color) in enumerate((
            (.423,.00214,.107,(.023,.058,.109)),(.471,.00383,.093,(.012,.033,.061)),
            (.548,.00677,.087,(.005,.017,.034)),(.614,.00915,.038,(.0017,.0052,.014)))) :
            a=u+self.X*travel
            s=a*4.901+1.547*n
            ridge=.38*torch.sin(s*2.3+n)+.325*torch.cos(s*3.815+.663*n)
            for k,amp in enumerate((.38,.235,.154,.078,.044,.029)):
                ridge+=self.noise(s*1.82*2**k,s*.001,11*n+3*k)*amp
            height=bottom-ridge*mod
            fade=ease((v-height)*h*.44+.44)
            mist=ease((v-height)/.131)*(.54+light*.46)
            base=hue(*color)+v3(mist)*hue(.019,.038,.057)
            rgb=torch.lerp(rgb,base,v3(fade))
        # Small distant pinlights. They share the parallax of the foot of the hills.
        a=self.assets['lights']
        px=(a[:,0]-self.X*.0087)%1.
        py=.626+.013*(a[:,1]-.4)-.01*torch.cos(12.*(px+self.X*.0087))
        dots=torch.zeros(h,w)
        for ox in (-2,-1,0,1,2):
            for oy in (-2,-1,0,1,2):
                xx=px*w; yy=py*h
                px0=xx.round()+ox;py0=yy.round()+oy
                glow=torch.exp(-((px0-xx)**2+(py0-yy)**2)/(w/720.)**2)
                coords=py0.long().clamp(0,h-1)*w+px0.long()%w
                dots.view(-1).scatter_add_(0,coords,glow*(.026+.63*a[:,2]**4))
        rgb+=v3(dots)*hue(.394,.599,.778)
        fog=self.noise((u+self.X*.012)*7.,v*41.,62)*.041
        rgb+=v3(torch.exp(-((v-.637+fog*.21)/.062)**2)*(.61+light+.61*cirrus))*hue(.008,.023,.039)
        return self.resize(rgb,self.w,self.h)

    def sparks(self,fg,depth):
        # Two sprays per touchdown, a hot fan on contact and a lower kick
        # at breakover. Gravitational flight terminates at the moving waterline.
        spray=torch.zeros_like(depth)
        pin=torch.zeros_like(depth)
        for leg in self.legs:
            for mode in (0,1):
                contact=leg.contact+(leg.dur*.884 if mode else 0.)
                if contact>beat(self.t): contact-=1.
                age=self.t-when(contact)
                xfoot=leg.anchor-self.X-.042
                if not (0<=age<.444 and -2.58<xfoot<2.4): continue
                delay=mode*.016
                d,e,f,g,k,m,p,j,r=self.assets['dust'][int(4*floor(contact)+leg.id+9*mode)%19].T[:,:,None]
                ttl=.115+.37*(m**.6)
                dt=age-(.041 if not mode else .055)*e**3-delay
                t=dt-.013*(torch.linspace(0,1,15)[None,:])*(.29+.76*r)
                vy=.24+(2.68-.24*mode)*f**2
                vx=1.18-4.51*g-.43*mode
                vz=(p-.5)*(3.67+mode)
                y=vy*t-4.903*t*t
                x=xfoot+vx*t+.079*(j-.5)
                z=leg.z+vz*t+.063*(k-.5)
                live=ease((ttl-t)/.089)*ease((y+.002)/.013)*ease((t+.001)/.004)
                flux=(.29+5.73*d**5)*(.91-.36*mode)*live*(.58+.62*r)
                self.deposit(spray,x,y,z,flux,depth)
                self.deposit(pin,x,-y,z,flux*.51,None)
                if age<.136:
                    bloom=math.exp(-((age-.024)/(.062+.005*mode))**2)*(.56 if mode else 1.)
                    sx=xfoot-self.drift*leg.z
                    sy=-self.elev*leg.z
                    i0=max(0,int(self.xmid+(sx-.39)*self.scale))
                    i1=min(self.w,1+int(self.xmid+(sx+.39)*self.scale))
                    j0=max(0,int(self.rail-(sy+.189)*self.scale))
                    j1=min(self.h,1+int(self.rail-(sy-.189)*self.scale))
                    if i1>i0 and j1>j0:
                        qx=self.Xgrid[None,i0:i1]-sx
                        qy=self.Ygrid[j0:j1,None]-sy
                        fall=(qx/.091)**2+(qy/.031)**2
                        flare=torch.exp(-fall*.56)*.71+torch.exp(-fall*4.1)*5.93
                        spray[j0:j1,i0:i1]+=bloom*flare
        fg+=v3(spray)*hue(2.37,.765,.178)
        return pin

    def wet(self,stage,fg,z,mirror):
        w,h=self.w,self.h
        start=int(h*.639)
        row=torch.arange(start,h,dtype=torch.float32)[:,None]
        # Perspective map from the lit asphalt into world coordinates. The
        # projected waterline of each hoof is offset by its lateral position.
        d=((row-.645*h)/(self.rail-.645*h)).clamp(min=.09)
        x=self.Xgrid[None,:]/d+self.X
        world=3.24*(1.-1./d)+.24
        broad=self.noise(x*1.64,world*3.15,83)
        lake=self.noise(x*3.44,world*8.37,67)
        wake=self.noise(x*5.7,world*28.13,55)
        ridges=self.noise(x*12.,world*73.1,51)
        grit=self.noise(x*38.,world*167.3,44)
        ripples=.51*lake+.31*wake+.23*ridges+.14*grit
        pool=ease(.91+.75*broad+.29*lake)
        metallic=.58+.39*torch.sin(1.43*x-self.X*.61)
        light=ease(1.47-d*.65)*(.58+.28*broad+.37*lake+.42*ridges)
        floor=hue(.0013,.003,.007)+v3(light)*hue(.0061,.015,.023)
        floor+=v3((.42+.63*pool)*sat(.39+.66*ripples+.13*grit))*hue(.0038,.009,.017)
        # Long, cool glints of distant light on the wind ruffles.
        glint=sat((wake*.41+ridges*.36+grit*.33+lake*.22-.17)*1.31)**2
        floor+=v3(glint*(1.46-.37*d)*(.55+metallic))*hue(.056,.126,.178)
        floor+=v3(torch.exp(-d*3.27)*(.8+.38*lake))*hue(.042,.092,.114)
        # A wind-sheared sheet of mist just above the asphalt and a faint
        # grazing blue reflection at the horizon keep the two planes separate.
        air=self.Xgrid[None,:]+self.X*.286
        mist=self.noise(air*.936,row/h*25.41,52)
        mist+=.42*self.noise(air*2.81,row/h*55.42,53)
        volume=torch.exp(-((row/h-.703+.006*mist)/.045)**2)*sat(.54+.447*mist)
        floor+=v3(volume)*hue(.008,.019,.029)
        # Loose rings where the latest hooves cut the water.
        for leg in self.legs:
            dt=self.t-when(leg.contact)
            impact=leg.anchor-.061
            if dt<.459:
                radius=((x-impact)**2+(world-.24-leg.z*.994)**2).sqrt()
                wave=radius-.018-.96*dt
                ring=torch.exp(-(wave/.081)**2)*torch.cos(wave*99.)*(1.-dt/.459)
                ripples+=ring*.24
                floor+=v3(sat(ring)**2)*hue(.07,.054,.033)
                # Briefly lit water in suspension downwind of a landing.
                sx=leg.anchor-self.X-dt*1.28
                width=.108+dt*.818
                height=.018+dt*.186
                airwater=torch.exp(-((self.Xgrid[None,:]-sx)/width)**2-
                                    ((row-self.rail+height*self.scale*.71-self.scale*self.elev*leg.z)/(self.scale*height))**2)
                diffuse=airwater*sat(.552+.381*mist+.097*wake)*math.exp(-dt*4.8)
                floor+=v3(diffuse)*hue(.181,.059,.021)
        # Ray offsets grow with distance from the caster and on rough patches.
        away=((row-self.rail)/h).clamp_min(0.)
        rough=(.241+.76*(1.-pool))*(.007+away*.67)
        rx=self.Xgrid[None,:]*self.scale+self.xmid+w*(wake+.28*ridges)*rough*.082
        bend=h*(rough*ripples+.0019*ridges)
        def lookup(tex,rx,ry):
            uv=torch.stack((rx*(2./(w-1))-1.,ry*(2./(h-1))-1.),-1)
            return F.grid_sample(tex.permute(2,0,1)[None],uv[None],align_corners=True)[0].permute(1,2,0)
        reflected=torch.zeros_like(floor)
        for near in (0,1):
            cz=(.148 if near else -.148)
            base=self.rail+self.scale*self.elev*cz
            ray=base*2.-row+bend
            img=lookup(fg*v3((z>0.) if near else (z<=0.)),rx,ray)
            reflected+=img*v3(ease(1.+(row-base)*.57))
        # A broad secondary lobe catches the higher filaments in tilted facets.
        worn=soften(fg,6,5)
        ray=self.rail-away*h*2.91+bend*3.34
        bounce=lookup(worn,rx+w*rough*.154*broad,ray)
        reflected+=(bounce*.43)*v3(ease(away*18.))
        shine=(.064+.66*pool)*(.781+.32*lake+.33*ridges)*torch.exp(-away*3.95)
        floor+=reflected*v3(shine)
        floor+=v3(mirror[start:]*(.43+.53*wake))*hue(1.04,.236,.059)
        floor+=v3(torch.exp(-((row/h-.81)/.129)**2-(self.Xgrid[None,:]/1.374)**2)
                   *(.43+.27*pool+.17*ripples))*hue(.029,.0052,.0012)
        cutoff=ease((row/h-.662)/.038)
        stage[start:]=torch.lerp(stage[start:],floor,v3(cutoff))

    def grade(self,x):
        w,h=self.w,self.h
        # Optical diffusion, restrained in deep shadow. Channel response is
        # continuous above display white so bright filaments retain their hue.
        exc=(x-hue(.11,.083,.061)).clamp_min(0.)
        for size,radius,gain in ((2,2,.21),(5,5,.197),(13,6,.116),(31,6,.056)):
            x+=soften(exc,size,radius)*gain
        vignette=(self.Xgrid[None,:]/2.77)**2+((self.Ygrid[:,None]-.848)/1.765)**2
        x*=v3((1.058-.237*vignette).clamp(.56,1.))
        screen=(1.-torch.exp(-x.clamp_min(0.)))**.52
        screen+=v3(self.assets['grain']*.005)
        return (screen*255.+.5).clamp(0,255).byte()

    def run(self):
        self.horse()
        fg,z,alpha=self.light()
        self.crook(fg,z)
        self.glints(fg,z)
        self.spraylight(fg,z)
        mirror=self.sparks(fg,z)
        stage=self.atmosphere()
        self.wet(stage,fg,z,mirror)
        stage*=1.-v3(alpha)
        stage+=fg
        return self.grade(stage)

def soften(rgb,scale,radius):
    h,w=rgb.shape[:2]
    n=max(1,round(scale*w/1920))
    tex=rgb.permute(2,0,1)[None]
    if n>1: tex=F.avg_pool2d(tex,n,stride=n)
    for r in (radius,max(1,round(radius*.67))):
        tex=F.avg_pool2d(tex,(1,2*r+1),stride=1,padding=(0,r),count_include_pad=False)
        tex=F.avg_pool2d(tex,(2*r+1,1),stride=1,padding=(r,0),count_include_pad=False)
    if n>1: tex=F.interpolate(tex,size=(h,w),mode='bilinear',align_corners=False)
    return tex[0].permute(1,2,0)

def build(width,height,final):
    gen=torch.Generator().manual_seed(28109)
    def random(*dims): return torch.rand(*dims,generator=gen)
    tile=F.pad(random(1,1,256,256)*2.-1.,(0,1,0,1),mode='circular')
    assets={'hair':random(1104,9),'noise':tile,'stars':random(584,3),
            'lights':random(50,3),'dust':random(19,148,9),
            'grain':random(height,width)*2.-1.,'stray':random(42,8,4),
            'embers':random(2,197,8)}
    def draw(t):
        return Exposure(width,height,float(t),assets,final).run()
    return draw
