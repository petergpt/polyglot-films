"""Offshore Wind. A travelling break under a low amber sun."""
from math import sin,cos,sqrt,pi,tau,exp
from random import Random
import numpy as np
from PIL import Image,ImageFilter,ImageChops
from ink import Canvas

def clamp(q):
    return np.clip(q,0,1)
def smooth(q):
    f=clamp(q)
    return f*f*(3-2*f)
def ease(q):
    f=max(0,min(1,q))
    return f*f*(3-2*f)
def color(r,g,b):
    return np.array([r,g,b],'f')
def rgb(r,g,b):
    return np.stack(np.broadcast_arrays(r,g,b),-1)
def mix(a,b,t):
    return a+(b-a)*t
def blend(a,b,t):
    return a+(b-a)*t[...,None]
def picture(a):
    return Image.fromarray(np.uint8(np.clip(a,0,255)))

# A repeatable smooth noise lattice, sampled in the moving medium.
tile=np.random.default_rng(780).uniform(-1,1,(256,256)).astype('f')
def noise(x,y):
    x=x+1024
    y=y+1024
    ix,iy=x.astype('i'),y.astype('i')
    fx,fy=x-ix.astype('f'),y-iy.astype('f')
    i,j=ix%256,iy%256
    I,J=(i+1)%256,(j+1)%256
    u=fx*fx*(3-2*fx)
    v=fy*fy*(3-2*fy)
    return mix(mix(tile[i,j],tile[I,j],u),mix(tile[i,J],tile[I,J],u),v)

def sky(X,Y):
    glow=np.exp(-((X-1572)/566)**2-((Y-455)/314)**2)
    horizon=smooth(Y/652)
    air=rgb(49+156*horizon+107*glow,82+72*horizon+95*glow,109+16*horizon+37*glow)
    a=noise(X*.003,Y*.014)
    b=noise(X*.006+.25*a,Y*.037+.65*a)
    c=noise(X*.026,Y*.11+1.31*b)
    f=a+.44*b+.22*c
    cloud=clamp(.43+1.64*(f-.145))*.71*(1-.46*horizon)
    tint=rgb(119+75*horizon+91*glow+41*b,114+36*horizon+57*glow+24*b,129+16*horizon+27*glow+8*b)
    air=blend(air,tint,cloud)
    d=np.sqrt((X-1572)**2+(Y-451)**2)
    air+=np.exp(-d/171)[...,None]*color(114,95,43)
    air+=smooth((66-d)*.38)[...,None]*color(55,88,154)
    streaks=noise(X*.006,Y*.1+4)
    air=blend(air,color(255,178,119),.44*smooth((Y-425)/141)*smooth((streaks+.25)*1.91))
    return air

class Break:
    def __init__(self,t):
        self.t=t
        self.bob=12*sin(2.6*t+1.2)+4.2*sin(t*5.9)
        self.rise=ease(t/2.52)
        self.after=max(0,t-3.75)
        self.fade=ease(self.after/2.45)
        self.cx=322+92*t+.5*t*t+(342*self.after+48*self.after**2)*ease(self.after/.51)
        self.cy=571-48*self.rise+self.bob+11*self.after
        self.rx=304+92*self.rise+18*sin(.72*t)-62*self.fade
        self.ry=151+175*self.rise+12*sin(t)-91*self.fade
        self.open=ease((t-.37)/1.58)*(1-.77*ease((t-4.02)/1.41))
        self.front=ease((t-.37)/1.58)
        self.angle=1.11+.467*min(t,3.75)+.071*min(t,3.75)**2
        self.angle+=.49*min(.28,self.after)
        self.sea=582+self.bob
    def curve(self,u,r=1):
        # The pressure face rolls over the crown, then accelerates down into the sea.
        if u<pi: return self.cx-self.rx*r*cos(u),self.cy-self.ry*r*sin(u)
        return self.cx+self.rx*(r+.197*(u-pi)),self.cy+self.ry*(u-pi)
    def outside(self,u):
        return 1.276+.71*max(0,cos(u))**2-.183*ease((u-1.71)/1.47)

def sea(state,X,Y):
    # Camera-height ray grid over the foreground, with directional wave trains.
    t=state.t
    z=np.maximum(1,(Y-state.sea))
    s=z/432
    U=(X-960)/(z+26)*148
    V=246000/(z+28)
    # Irregular swells disperse the faster capillary ripples.
    U=U+16*np.sin(U*.012+t+V*.006)+4*np.sin(U*.085+t*1.4)
    V=V+21*np.sin(U*.018+t*2.3+V*.006)+5*np.sin(U*.031+t*.7+V*.029)
    h,nx,nz=0,0,0
    trains=[(.009,.008,1.8,19),(.013,-.018,2.44,12),
            (.024,.032,3.7,7.9),(.034,-.041,4.45,5.9),
            (.067,.077,5.63,3.3),(.109,-.082,6.8,2.14),
            (.165,.198,8.53,1.52),(.239,.261,10.42,.79),(-.347,.384,12.25,.39),(.694,.647,15.6,.23)]
    for k,j,speed,amp in trains:
        phase=k*U+j*V+speed*t+amp
        amp=amp*clamp((z+32)/sqrt(145600*abs(j))-.13)
        a=np.sin(phase)
        deriv=np.cos(phase)*(1+.53*a)
        h+=amp*(a+.263*a*a)
        nx+=k*amp*deriv
        nz+=j*amp*deriv
    yy=Y-s*h*1.28
    # Strip hidden wave faces by projecting from the near edge first.
    d=np.minimum.accumulate(yy[::-1],axis=0)[::-1]
    target=Y[:,0]
    i=np.arange(len(target),dtype='f')
    # Interpolate the nearest visible point on each camera ray.
    coords=np.stack([np.interp(target,column,i) for column in d.T],1).astype('f')
    ix=coords.astype('i').clip(0,len(target)-2)
    f=coords-ix
    def sample(a):
        u=np.take_along_axis(a,ix,axis=0)
        v=np.take_along_axis(a,ix+1,axis=0)
        return mix(u,v,f.astype('f'))
    nx,nz,h=sample(nx),sample(nz),sample(h)
    skyward=clamp(.4+nz*.67)
    sun=np.exp(-((X-1572+136*nx+15*nz)/(38+104*s))**2)
    white=sun**3*clamp(.8+.87*nz)**4
    reflected=(.48+.38*skyward)*np.exp(-((X-state.cx)/816)**2)
    tint=rgb(5+47*skyward+11*h/36,31+51*skyward+22*h/46+24*reflected,51+48*skyward+23*h/45)
    glitter=clamp((nx-.52)*1.47)*clamp((nz-.24)*2.21)
    tint+=glitter[...,None]*color(35,64,65)
    tint+=sun[...,None]*(.49+.49*skyward[...,None])*color(176,88,19)
    tint+=white[...,None]*color(205,167,82)
    tint+=np.maximum(0,nz-.97)[...,None]*color(74,107,104)
    tint*=1-.18*s[...,None]
    return tint

def water(S,X,Y,back):
    t=S.t
    # A thin green shoulder extends away down the line behind the hollow.
    xt=(X-S.cx)/S.rx
    yt=(Y-S.cy)/S.ry
    ripple=noise(X*.011+t*.4,Y*.021-t*.77)
    fine=noise(X*.042+t*1.46,Y*.062-t*1.12)
    jitter=np.sin(X*.26+Y*.13+4*t)+np.sin(Y*.211-X*.145+4*t)
    height=S.sea+20-((157+287*S.rise)*(1-.37*S.fade))*np.exp(-((xt+.26)*.583)**2)
    height=height+ripple*12+fine*5+jitter*1.39
    base=(Y-height)/np.maximum(54,768-height)
    transmission=np.exp(-((base-.163)/.32)**2)
    ridge=smooth((base-.41)*2.6)
    illum=clamp(.73+.31*ripple+.11*fine+.23*np.sin(xt*9+yt*5.3-t*2))
    face=rgb(4+transmission*(48+109*illum),34+transmission*(112+72*illum),
             48+transmission*(55+37*illum))
    face+=ridge[...,None]*color(5,43,40)
    face+=np.maximum(0,1-abs(base)*23)[...,None]*color(129,124,66)
    # A receding, underlit tunnel. Depth follows the direction of the wave,
    # with refracted streaks picked up from the far end of the opening.
    u0=xt-.21
    v0=yt-.12
    core=np.exp(-((u0*.94)**2+((v0+.18)*1.11)**2))
    rr=np.sqrt((u0-.34)**2*.82+(v0+.058*ripple)**2)
    angle=np.arctan2(v0,.35-u0)
    track=rr+.08*np.sin(angle*2+rr*5-3.2*t)*smooth(rr*2.74)+.019*ripple+.012*fine
    ghost=(.31*np.sin(19*track+4*t)+.18*np.sin(48*track+4.52*t)+.16*np.sin(114*track-6.71*t))*smooth(rr*1.58)
    abyss=rgb(1+2*ghost,13+20*rr+7*ghost,20+24*rr+11*ghost)
    through=np.exp(-((u0-.58)*1.64)**2-((v0+.09)*2.2)**2)
    abyss+=through[...,None]*color(9,63,54)*(.93+.22*ghost)[...,None]
    abyss+=clamp(ghost-.47)[...,None]*color(6,22,19)
    face=blend(face,abyss,clamp(1.48*core*S.open))
    facets=.37*np.sin(yt*39-xt*9+4*t+7*ripple)+.19*np.sin(yt*128+xt*18+3*t+4*fine)
    face+=((.08+.27*ridge)*facets+fine*.155)[...,None]*color(31,67,48)
    face+=np.maximum(0,facets-.241)[...,None]*color(24,27,17)
    behind=smooth((Y-height)*.39)*smooth((784+17*ripple+S.bob-Y)/64)*smooth((3.2-xt)*.89)
    ocean=blend(back,face,behind)
    # The crest and plunging tongue are one continuous surface in polar coordinates.
    xu=xt+.008*fine+.019*ripple+.003*jitter
    yu=yt+.007*fine+.015*ripple+.002*jitter
    fall=(xu>0)&(yu>0)
    theta=np.where(fall,pi+yu,np.arctan2(-yu,-xu))
    radius=np.where(fall,xu-.197*yu,np.sqrt(xu*xu+yu*yu))
    tail=smooth((theta-1.71)/1.47)
    outer=1.276+.71*clamp(np.cos(theta))**2-.183*tail+2.06*S.fade*clamp(np.cos(theta))**7
    inner=.76+.145*tail-.142*clamp(np.cos(theta))-.19*(1-S.front)
    # Flow lines follow the orbital path and fan out towards the trough.
    u=theta+.08*radius-1.08*t
    v=radius-.09*np.sin(.8*theta+1.7*radius-2*t)
    warp=noise(u*3.41,v*21.5)
    threads=noise(u*12.6+warp*.36,v*58.6+warp*1.43)
    fibres=.44*np.sin(v*482+u*26+warp*3.4)+.56*np.sin(v*323-u*8+warp*4)
    waterline=outer-radius+.021*threads+.019*warp+.007*fine
    underside=radius-inner+.04*warp+.016*threads
    cap=S.angle-theta+.036*threads+.026*warp+.016*fine
    cap-=.081*((radius-1)/.146)**2*tail
    boundary=np.minimum(np.minimum(waterline,cap),underside)
    coverage=smooth(boundary*91)*smooth((theta+.96)*2.4)
    coverage*=smooth((theta+.15)*.96+.51*S.front)
    coverage*=smooth((S.angle-theta+.156+.6*S.front)*2.61)
    coverage*=smooth((radius-.88+.6*S.front)*3.2)
    coverage*=smooth((S.angle-theta+.13)*6.3)
    coverage*=smooth((827+S.bob+20*warp-Y)/75)
    light=clamp((radius-inner)*1.66+.188)
    sun=clamp(.78+.451*warp+.15*threads+.035*fibres+.097*fine)
    passage=clamp(1.37-abs(theta-1.73)*.53)
    transmission=passage*light*(.63+.54*sun)
    jade=rgb(4+transmission**2*89+34*sun*passage,41+transmission*146+48*sun,
             55+transmission*54+38*sun)
    shade=clamp(.81+.44*light + .079*warp+.072*threads+.029*fibres)
    jade*=shade[...,None]
    skyshine=clamp(.47+.34*np.sin(theta*6.2-v*11+t*3)+.21*warp)
    jade+=skyshine[...,None]*color(6,15,17)
    tendril=clamp((threads+.41*warp+.21*fibres-.69)*3.72)
    jade+=tendril[...,None]*color(42,47,47)
    glaze=np.sin(712*v+14*theta+5*threads+1.7*fibres)
    specks=clamp((glaze+.57*fine+.57*threads-1.1)*3.4)
    jade+=specks[...,None]*color(43,66,67)
    jade=blend(jade,abyss,clamp(.51-.64*underside)*S.open)
    # Shade cap crest and lower shadow separately, preserving the dark aperture.
    edge=smooth((.127-waterline+.094*threads+.048*warp)*10)*smooth((theta-.25)*1.2)
    edge=clamp(edge+smooth((.154-cap+.072*threads+.047*warp)*12)*S.front)
    froth=clamp(.43+.31*threads+.18*fibres+.27*fine+.14*warp)
    jade=blend(jade,rgb(184+90*froth,224+43*froth,218+28*froth),clamp(edge*(.74+.64*froth)))
    gleam=clamp(1-abs(waterline)*43)*passage
    jade+=gleam[...,None]*color(69,60,43)
    jade=blend(jade,abyss,smooth((.24-underside)*4.15)*(1-.5*edge)*S.open)
    ocean=blend(ocean,jade,coverage)
    # Front chop moving across the bottom of the curl.
    crest=755+S.bob+15*np.sin(X*.013+t*2.4)+14*ripple+5*fine
    return blend(ocean,back,smooth((Y-crest+22)/39))

def make(w,h):
    sx=w/1920
    X=((np.arange(w,dtype='f')+.5)/sx)[None,:]
    Y=((np.arange(h,dtype='f')+.5)*(1080/h))[:,None]
    cloud=sky(X,Y)
    k=int(h*525/1080)
    j=int(h*838/1080)
    ext=((np.arange(k,int(1.23*h)+3,dtype="f")+.5)*(1080/h))[:,None]
    def frame(t):
        S=Break(t)
        layer=cloud.copy()
        layer[k:]=blend(layer[k:],sea(S,X,ext)[:h-k],smooth((Y[k:]-S.sea-10)*.069))
        top=max(0,int((S.cy-1.46*S.ry-47)*h/1080))
        right=min(w,max(2,int((S.cx+3.22*S.rx)*w/1920)+3))
        for y0 in range(top,j,160):
            q=slice(y0,min(j,y0+160))
            layer[q,:right]=water(S,X[:,:right],Y[q],layer[q,:right])
        view=picture(layer)
        mist,foam=drift(S,w,h)
        view.paste(mist,(0,0),mist)
        view.paste(foam,(0,0),foam)
        impact=billows(S,w,h)
        if impact:
            for patch in impact: view.paste(patch,(0,0),patch)
        return view
    return frame

def drift(S,w,h):
    """Offshore gusts lift a fine veil off each advancing patch of the crown."""
    mist=Canvas(w,h)
    lacing=Canvas(w,h)
    rng=Random(568)
    history=[Break(S.t-.0125*j) for j in range(73)]
    for i in range(39):
        phi=rng.uniform(0,tau)
        p=rng.uniform(.1,1.01)
        speed=rng.uniform(245,596)
        altitude=rng.uniform(126,396)
        for j in range(84):
            age=(S.t*rng.uniform(.83,1.29)+rng.random())%.86
            point=history[int(age*80)]
            limit=min(point.angle,2.54)
            u=.29+p*(limit-.29)+rng.uniform(-.078,.078)
            r=point.outside(u)+rng.uniform(-.081,.046)
            x,y=point.curve(u,r)
            x+=age*(-speed+rng.uniform(-141,64))+sin(phi+age*5)*age*32
            y+=age*(-altitude+rng.uniform(-93,95)+342*age)
            y+=sin(phi+age*9)*age*26
            f=sin(pi*age/.86)**.67
            size=rng.uniform(.53,2.51)
            if j<7:
                mist.oval(x,y,12+age*38,8+age*20,(236,247,230,f*.146),-.3)
            else:
                lacing.line([(x,y),(x+size*2.81,y+size*.54)],(255,251,222,f*rng.uniform(.14,.69)),size*.84)
    # White fragments race up from the shoulder and over the crest.
    rng=Random(981)
    for j in range(272):
        angle=(rng.random()*3.9+1.19*S.t)%4.25-.39
        radius=rng.uniform(-.068,.112)
        for k in range(9):
            age=(rng.random()+S.t*1.4)%1
            u=angle+age*.127
            R=S.outside(u)-radius+age*rng.uniform(-.057,.069)
            x,y=S.curve(u,R)
            rad=rng.uniform(.8,3.67)
            if u>S.angle+.196: continue
            f=ease((u-.17)/.73)*ease((S.angle+.196-u)/.2)*sin(pi*age)
            lacing.oval(x,y,rad*2.56,rad,(236,249,227,.79*f),u-pi*.5)
            if k==0:
                mist.circle(x,y,rad*7,(225,254,238,.25*f))
    # A sheet drawn down at the tip by gravity, with narrow strings at its edge.
    rng=Random(808)
    for j in range(161):
        a=rng.uniform(-.25,.038)
        r=rng.uniform(.937,1.103)
        height=rng.uniform(35,133)
        speed=rng.uniform(.51,1.44)
        phase=rng.random()
        U=S.angle
        amp=ease((S.t-.56)/1.49)
        x,y=S.curve(U+a,r)
        for k in range(9):
            age=(S.t*speed+phase+.052*k)%1.
            dx=age*(25+96*sin(min(pi,U+a)))+age*rng.uniform(-24,25)
            dy=height*(age**1.52)*amp-64*age*cos(U+a)
            size=(1-age*.85)*rng.uniform(.62,3.61)
            if y+dy>769+S.bob: continue
            alpha=(1-age)*.65*amp
            lacing.line([(x+dx,y+dy),(x+dx+2,y+dy+4+age*13)],(232,250,238,alpha),size)
    fog=mist.image(True)
    a=fog.getchannel(3).filter(ImageFilter.GaussianBlur(max(.58,14*w/1920)))
    veil=Image.new('RGBA',(w,h),(227,239,223,0))
    veil.putalpha(a)
    fine=lacing.image(True)
    return veil,fine

def billows(S,w,h):
    """Colliding water throws a sheet upwards, followed by the rolling bore."""
    dt=S.t-3.75
    if dt<-.17: return None
    body=Canvas(w,h)
    cloud=Canvas(w,h)
    points=Canvas(w,h)
    def clump(x,y,r,k,a,phase):
        if r<1 or a<.012 or x<-r or x>1920+r: return
        # Abrupt lighting on the windward rim, cooler turning under the foam.
        c=13*sin(phase)
        body.oval(x,y,r*1.08,r*k,(92+c,142+c,148+c,a*.69))
        body.oval(x+.04*r,y-.127*r,r*.94,r*k*.89,(184+c,213+c,205+c,a*.86))
        body.oval(x+.186*r,y-.35*r,r*.69,r*k*.58,(242+c,240+c,220+c,.72*a))
    # Immediately at collision, a bright triangular burst centred on the lip.
    if dt>=0:
        rng=Random(587)
        for i in range(24):
            angle=rng.uniform(-1.24,1.09)
            vel=rng.uniform(472,1070)
            ux=vel*sin(angle)+127
            uy=vel*cos(angle)
            x=1127+dt*ux
            y=749+S.bob-dt*(uy-672*dt)
            for j in range(17):
                v=rng.uniform(.31,1.1)
                x1=1127+dt*ux*v
                y1=749+S.bob-dt*(uy*v-672*dt)
                a=ease(dt/.111)*ease((1.06-dt)/.68)
                R=rng.uniform(17,103)*ease(dt/.39)
                clump(x1,y1,R,.83,a,j*.771)
                for k in range(3):
                    px=x1+rng.uniform(-R,R)
                    py=y1+rng.uniform(-R,R)
                    size=rng.uniform(.93,4.53)
                    if py<781:
                        points.line([(px,py),(px+.009*ux,py-.007*(uy-1344*dt))],(251,255,235,a*.77),size)
    # New foam is born continuously as the lip tears across the advancing line.
    rng=Random(7375)
    for i in range(16):
        born=i*.073
        age=dt-born
        if not 0<age<1.34: continue
        pressure=ease(age/.156)*ease((1.35-age)/.55)
        surf=Break(3.75+born)
        x0=surf.cx+surf.rx*1.097
        rng=Random(878+i)
        for k in range(21):
            speed=rng.uniform(.51,1.32)
            vx=rng.uniform(-735,480)
            z=age*speed
            x=x0+vx*z
            y=778+S.bob-z*(670-443*z)
            r=rng.uniform(28,93)*ease(age/.24)
            if y<838:
                clump(x,y,r,1.14,pressure*.74,k+i)
                cloud.circle(x,y,r*1.46,(226,239,227,pressure*.19))
            for n in range(8):
                xx=x+r*rng.uniform(-1.4,1.4)
                yy=y+r*rng.uniform(-1.13,1.13)
                radius=rng.uniform(.56,3.93)
                if yy<821:
                    points.line([(xx,yy),(xx+vx*.007,yy-.009*(621-881*z))],(250,255,237,pressure*.49),radius)
    for lane in range(3):
        rng=Random(820+lane)
        for i in range(35):
            origin=-311+i*71+rng.uniform(-29,29)
            onset=(origin+194)*.001013-.182+lane*.105+rng.uniform(-.088,.087)
            life=dt-onset
            phase=rng.uniform(-pi,pi)
            top=(rng.uniform(432,614)-lane*116)*(1-.77*ease((origin-814)/845))
            base=782+lane*54+S.bob+life*28
            if life<0: continue
            lift=ease(life/.45)
            # Overturning mass shears in the wind and settles in a frothing bore.
            rgen=Random(9670+i*173+lane)
            for j in range(11):
                u=j/10
                a=rgen.uniform(-.138,.20)
                angle=phase+u*3.6+life*3.33
                r=rgen.uniform(59,146)*lift*(1.24-.56*u)
                x=origin+life*88 + (31+54*u)*sin(angle)+u*life*54
                y=base-lift*top*(u+a)*(.76+.15*cos(life*3.72+phase))
                y+=lift*56*cos(angle)*u
                clump(x,y,r,.92,lift*.82,j+phase)
                if lane==0:
                    cloud.oval(x-30,y-28,r*1.6,r*1.58,(211,238,219,.23*lift))
                for sub in range(5):
                    phi=rgen.random()*tau
                    delta=life*rgen.uniform(1,4)
                    fraction=rgen.uniform(.51,1.11)
                    x1=x+r*cos(phi+delta)*fraction
                    y1=y+r*sin(phi+delta)*fraction
                    rr=r*rgen.uniform(.12,.53)
                    clump(x1,y1,rr,1.04,lift*.86,phase+sub)
                for p in range(4):
                    a=rgen.random()*tau+life*rgen.uniform(1.5,3)
                    f=rgen.uniform(.7,1.9)
                    x1=x+r*f*sin(a)
                    y1=y+r*f*cos(a)
                    points.circle(x1,y1,rgen.uniform(.82,4.8),(238,250,235,.73*lift))
    # Break the smooth density contours using a dynamic field of rolling eddies.
    surf=np.asarray(body.image(True))
    X=((np.arange(w,dtype='f')+.5)*1920/w)[None,:]
    Y=((np.arange(h,dtype='f')+.5)*1080/h)[:,None]
    u=(X-dt*316)*.019
    v=(Y+dt*104)*.019
    roll=np.sin(.79*v+u+.48*np.sin(.55*u-4*dt))
    large=noise(u+.39*roll,v+.41*np.sin(dt*3+u*.48))
    mid=noise(3.8*u+.6*large,3.24*v+.84*roll)
    small=noise(u*15+mid*2,v*12+large*2)
    scale=large*24+mid*13+small*6
    xi=np.int32((X+scale)*w/1920).clip(0,w-1)
    yi=np.int32((Y-17*large+14*mid+4*small)*h/1080).clip(0,h-1)
    values=surf[yi,xi].astype('f')
    light=(11*large+26*mid+35*small)
    floor=934+40*roll-55*large+13*mid
    values[:,:,:3]+=light[...,None]
    values[:,:,:3]*=1-.38*smooth((Y+36*large-647)/404)[...,None]
    alpha=values[:,:,3]
    values[:,:,3]=alpha*clamp(1+(mid+.38)*.31)*smooth((floor-Y+93)/132)
    layer=Image.fromarray(np.uint8(values.clip(0,255))).filter(ImageFilter.GaussianBlur(.68*w/1920))
    fog=cloud.image(True).getchannel(3).filter(ImageFilter.GaussianBlur(24*w/1920))
    mist=Image.new('RGBA',(w,h),(213,227,208,0))
    mist.putalpha(fog)
    return mist,layer,points.image(True)
