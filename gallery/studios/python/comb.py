"""Juvenile comb jelly. Eight scintillating comb rows surround a clear body."""
from optics import *

def frill(f,cx,cy,theta,A,B,arm,stretch):
    # Sweep out the two feeding tentacles in the wake of each swimming stroke.
    t=f.t
    s=np.linspace(0,1,237,dtype=F)
    unwind=ss(.31,.671,t)-.27*ss(.73,1,t)
    if arm<0:unwind=.34*ss(.03,.363,t)+.52*ss(.535,.899,t)
    L=.91+.12*arm-.223*unwind
    ph=4.3*t+.986*arm
    # The arclength is integrated from an angle, letting curling tips slow
    # naturally instead of shrinking or stretching the line.
    ang=theta+.25+.46*arm+.77*np.sin(ph-5*s)+.26*np.sin(11*s+ph)
    ang+=s*.19+ss(.51,1.,s)*(3.47+3.2*unwind)
    x0,y0=turn(arm*A*.48,.28*B,-theta)
    ux,uy=-np.sin(ang),np.cos(ang)
    x=cx+x0+np.cumsum(ux)*(L/len(s))
    y=cy+y0+np.cumsum(uy)*(L/len(s))
    # Main canal and fine, refracting side filaments.
    res=2 if f.h<=720 else 1
    H=f.h*res; W=f.w*res
    lum=Image.new('L',(W,H));d=ImageDraw.Draw(lum)
    P=np.stack((x*H+W*.5,y*H+H*.5),axis=1)
    points=[tuple(i)for i in P.tolist()]
    d.line(points,fill=71,width=max(2,int(.0068*H)),joint='curve')
    d.line(points,fill=218,width=max(1,int(.00231*H)),joint='curve')
    for j in range(13,228,3):
        pitch=ang[j]+.55*sin(j*.07+ph)
        L0=(.041+.083*abs(cos(j*.227+arm)))*(1-.003*j)
        for side in (-1,1):
            start=points[j];pt=[start]
            for i in range(1,17):
                u=i/16
                qa=pitch+side*(1.18-.58*u)+.31*sin(4*u+ph-j*.047)
                pt.append((start[0]-L0*u*sin(qa)*H,start[1]+L0*u*cos(qa)*H))
            d.line(pt,fill=int(34+46*sq(sin(j*.09+ph))),width=max(1,int(H*.00116)))
            scatter(d,pt[-1],int(72+91*abs(sin(6*t-j*.21))),max(.48,H*.00126))
    # A string of tiny luminous nodes contracts with the tip.
    for i in range(6,len(points),4):
        level=sq(cos(27*t-i*.037))
        scatter(d,points[i],int(130+125*level),H*(.0023+.0021*level))
    if res>1:lum=lum.resize((f.w,f.h),Image.Resampling.LANCZOS)
    a=np.asarray(lum.filter(ImageFilter.GaussianBlur(max(.38,.00061*f.h))),dtype=F)/255
    glow=np.asarray(lum.filter(ImageFilter.GaussianBlur(.0048*f.h)),dtype=F)/255
    f.light(np.s_[:,:],(99,129,186),a)
    f.light(np.s_[:,:],(97,87,131),glow)

def body(f,cx,cy,theta,A,B,phase,power,dof=0.):
    t=f.t
    b=f.box(cx,cy,max(A,B)*1.17+dof*3)
    if b is None:return
    X,Y=turn(*f.xy(b,cx,cy),theta)
    v=Y/B
    width=A*(1+.042*np.sin(7*v+15*t+phase))*(1+.17*v-.105*v*v)
    bend=.033*np.sin(3*v+5*t+phase)
    u=X/np.maximum(.32*A,width)+bend
    rr=hypot(u,v)
    ring=np.sqrt(np.maximum(.0002,1-v*v))
    w=u/ring
    z=np.sqrt(np.maximum(0,1-rr*rr))
    aa=f.pix/A
    alpha=ss(1+aa,1-aa,rr)
    inside=alpha>0
    rr,w,z,u,v=[p[inside] for p in (rr,w,z,u,v)]
    # A faint translucent inner volume with refracting cortical folds.
    shimmer=.54+.21*np.sin(15*v+5*w+.49*phase)+.21*np.cos(13*u+2*v+2*t)
    core=gauss(u*5.2)*ss(.84,.173,np.abs(v))
    mouth=gauss(v*9+7.7)*gauss(u*11)
    tube=gauss((np.abs(u)-.102-.047*np.cos(7*v+12*t+phase))*49)
    tube*=ss(.896,.37,np.abs(v))
    crescent=pulse(rr,.956,.017+aa*.44)
    rim=pulse(rr,.989,.0049+aa*.49)
    thin=.042+(.35+.165*shimmer)*sq(1-z)
    spec=gauss((u+.32)*4)*gauss((v+.64)*12.21)
    c=tint((53,144,215),thin+.35*crescent+.69*rim+.44*spec)
    c=add(c,tint((211,92,134),.39*tube+.73*mouth+.33*core*shimmer))
    # Finely striated paired lobes and a rosette of canals, visible only
    # through the clear intervening tissue.
    sacs=hypot((np.abs(u)-.273-.056*np.sin(6*v+t*8))/.101,(v-.234)/.44)
    cells=.51+.33*np.sin(v*113+4*np.ceil(u*75)+18*t)+.11*np.cos(47*u+1.5*v)
    c=add(c,tint((129,66,114),.206*ss(1.18,.67,sacs)*cells+.33*pulse(sacs,.943,.082)))
    n=gauss((v+.296)*7.47)*gauss(u*6.12)
    flecks=ss(.914,.994,.5+.5*np.cos(147*u+.87*np.sin(v*19+7*t))*np.sin(119*v+3*np.cos(u*43+3*t)))
    c=add(c,tint((111,117,161),.52*n+.31*flecks))
    chamber=gauss((v-.357)*5.35)*gauss((np.abs(u)-.462)*13.87)
    c=add(c,tint((201,109,155),.52*chamber))
    # Pulses of displaced cilia carry a travelling band of spectral colour.
    # The back four rows are seen through the gelatinous mesoglea.
    rot=phase+.877*t+.159*np.sin(2.9*v+5*t)
    Q=np.arcsin(np.clip(w,-1,1))
    for side in (-1,1):
        ang=Q if side>0 else pi-Q
        a=(ang-rot)*8/tau
        shift=frac(a+.5)-.5
        stripes=pulse(np.abs(shift),.112,.025+aa)
        ridge=gauss(shift*5.6)
        att=(.33 if side<0 else 1)*ss(.98,.77,np.abs(v))*(.34+.66*ss(1,.73,np.abs(w)))
        q=(v+.018*np.sin(u*11+phase))*.5
        s=q*46.0+.028*np.sin(24*q-27*t+phase)
        cp=s-np.floor(s+.5)
        bright=gauss((cp-.048-.292*shift)*4.26)+.25*gauss((cp+.303)*8.74)
        wave=.5+.5*np.cos(13*q-20*t+phase+.37*a)
        carrier=.13+.87*wave**2
        fringe=.61+.39*np.cos(shift*81+.4*v)
        # The spectral shift runs faster than the mechanical wave.
        hue=21*q-31*t+phase+2.18*a+6*shift
        col=tuple(14+217*(.5+.5*np.cos(hue+offset))**2.12 for offset in (0,-2.094,2.094))
        mask=bright*ss(.121,.065,np.abs(shift))*att*carrier*(.64+.36*fringe)
        c=add(c,tint(col,mask*1.62))
        c=add(c,tint((127,164,173),att*(.29*stripes+.14*ridge+.14*bright*ridge)))
        c=add(c,tint((46,93,147),.39*carrier*att*ridge))
    # Vertical rows of fluid-filled pouches below the visible membrane.
    clear=pulse(rr,.703,.016)*ss(-.16,.66,v)
    c=add(c,tint((56,168,219),clear*.51))
    tilt=gauss((u-.48)*2.86)*pulse(rr,.929,.06)
    c=add(c,tint((128,235,239),.52*tilt))
    if dof==0:
        for layer,k in zip(f.data,c):
            buf=layer[b]
            buf[inside]+=alpha[inside]*(k*power-.37*buf[inside])
    else:
        tmp=[]
        for layer,k in zip(f.data,c):
            v=layer[b]*.63
            v[inside]+=k*power
            tmp.append(v)
        f.blend(b,tmp,alpha,dof)

def frame(f):
    t=f.t
    f.sky((2,4,11),(10,42,59),.46,-.44,.66,rough=.185)
    f.dust(132,1003,(95,139,171),.57,(-.41,.29),1.26)
    body(f,-.561-.16*t,-.21-.11*t,.56,.123,.17,4.3,.63,.0094)
    body(f,.67-.08*t,.19+.12*t,-.26,.067,.106,1.9,.54,.0047)
    drift=.52*t+.48*ss(.11,.82,t)
    phase=t*13.75
    cx=-.096+.491*drift+.013*sin(phase)
    cy=.019-.131*drift+.031*sin(t*5)
    theta=.84+.177*sin(t*6+.38)
    A=.237-.021*sin(phase)
    B=.346+.023*sin(phase-.49)
    frill(f,cx,cy,theta,A,B,-1,phase)
    frill(f,cx,cy,theta,A,B,1,phase)
    body(f,cx,cy,theta,A,B,.17,1.)
    f.dust(302,102,(85,142,177),.41,(-.61,.24),1.77)
    return f.print(.32,1.25,.72,197,.011)
