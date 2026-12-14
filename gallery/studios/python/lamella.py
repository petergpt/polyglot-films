"""Thin-film spectroscopy on moving bubble caps, with a retracting rim."""
from optics import *

def spectral():
    # Optical path in nanometres, projected onto three broad, overlapping
    # detector channels. Shorter coherent paths preserve higher contrast.
    wavelengths=np.linspace(380,750,83,dtype=F)
    opt=np.arange(6800,dtype=F)[:,None]
    signal=.5-.5*np.cos(tau*opt/wavelengths)
    colors=[]
    for center,width in ((630,34),(542,27),(459,22)):
        illum=gauss((wavelengths-center)/width)
        colors.append((signal*illum).sum(axis=1)/illum.sum())
    x=np.stack(colors)
    x=(x-x.mean(axis=0))*1.051+x.mean(axis=0)
    return np.maximum(0,x)**.78

def swirl(u,v,a,b,depth,width):
    x=u-a;y=v-b
    phase=depth*gauss(hypot(x,y)/width)
    ca=np.cos(phase);sa=np.sin(phase)
    return a+x*ca-y*sa,b+y*ca+x*sa

def cap(f,cx,cy,r,phase,film,expansion=0.,dof=0.):
    if r<.5*f.pix:return
    t=f.t
    box=f.box(cx,cy,r*1.035+3*dof)
    if not box:return
    x,y=f.xy(box,cx,cy)
    u=x/r;v=y/r
    rho=hypot(u,v)
    z=np.sqrt(np.maximum(0,1-rho*rho))
    aa=.84*f.pix/r
    alpha=ss(1.+aa,1.-aa,rho)
    phase0=phase+t*.37
    # Artificial, non-uniform gas flow advects the thin film in a few evolving
    # vortices. The displacement is evaluated in the curved surface coordinates.
    p=u+.005*np.sin(8*v+12*t)
    q=v+.113*z*sin(phase0)
    if phase==1.06:
        # Several counter-rotating cells share the principal membrane.
        p,q=swirl(p,q,-.29,-.036,3.01+t*6.2,.391)
        p,q=swirl(p,q,.413,.192,-2.21-t*4.57,.396)
        p,q=swirl(p,q,.096,-.368,2.71+t*3.66,.233)
        p,q=swirl(p,q,-.171,.517,2.28+t*1.1,.29)
        p,q=swirl(p,q,-.44,.316,-1.64-t*2.14,.19)
        p,q=swirl(p,q,.67,-.227,2.31-t*2.37,.19)
    else:
        p,q=swirl(p,q,.46*sin(2.64*phase),.51*cos(phase),(.75+t*1.53)*sin(phase*3),.61)
        p,q=swirl(p,q,.51*cos(phase*3),.32*sin(phase),1.2*sin(phase*3)-1.6*t,.36)
    p+=.027*np.sin(q*23+phase0)+.0044*np.cos(q*75)
    q+=.033*np.sin(p*16+phase0)+.0059*np.cos(p*73)
    # Interference between the air/soap and soap/air boundaries.
    bands=.16*np.sin(11*p+3*q+phase)+.24*np.cos(6*q+phase)
    bands+=.023*np.sin(p*43+q*13+.53*phase)
    bands+=.091*np.sin(10*q+3*np.cos(p*7-4*q)+phase0)
    bands+=.01*np.cos(73*q+59*p)
    if phase==1.06:
        h=film*(1.08-.44*t+.48*q+.223*v+.63*bands)
    else:
        h=film*(.88+.21*cos(phase)-.26*t+.32*q+.39*v+.079*bands)
    optical=np.clip(2.662*h*np.sqrt(1-.564*np.minimum(1,rho*rho)),0,6798)
    path=optical.astype(np.int32)
    colors=f.memo('table',spectral)
    # Reflections of luminous strips in the hemisphere above the stage.
    edge=1-z
    fres=.25+.66*edge**2
    s=v+.67+u*.28+.39*u*u
    soft=gauss(s*3.1)*gauss((u+.24)*1.22)
    key=ss(.22,.04,np.abs(v-.08+.24*u+u*u*.73))*gauss((u+.54)*2.7)
    edgeLight=gauss((v-.76+.12*u+.32*u*u)*8.5)
    glow=.25+1.1*soft+.61*key+.38*edgeLight+.41*edge
    white=gauss((s+.065)*23)*gauss((u+.36)*3.06)
    white+=gauss((s+.148)*44)*gauss((u+.38)*4.78)
    white+=.35*ss(-.53,-.69,v)*gauss((u+.29)*2.71)*ss(.89,.71,rho)
    white+=.18*gauss((v+.16-.34*u)*4.13)*gauss((u-.78)*20)
    white+=gauss((v-.8+.34*u*u+.25*u)*63)*gauss((u-.46)*5.1)
    white+=.24*pulse(rho,.978,.006+aa)
    white+=.47*gauss((v-.46+.21*u)*9.8)*gauss((u+.75)*12)
    rim=pulse(rho,.991,.006+aa)
    sheen=.46+.54*np.minimum(1,optical*.005)
    lum=glow*(.87+.44*fres)*sheen
    c=tuple(214*k[path]*lum for k in colors)
    c=add(c,tint((151,188,198),white+.42*rim))
    if expansion>0:
        hole=hypot(u+.22,v+.29)
        hole+=ss(.07,.68,expansion)*(.0043*np.sin(116*v+5*t)*np.sin(101*u+6*t)+.0071*np.cos(38*v-33*u))
        lip=pulse(hole,expansion,.012+aa)
        alpha*=ss(expansion-aa,expansion+aa,hole)
        c=add(c,tint((311,371,366),lip))
    opacity=.996 if phase==1.06 else .63+.22*abs(sin(phase*3))
    f.blend(box,c,alpha*(opacity+(1-opacity)*edge),dof)

def mist(f,t):
    # Satellite droplets are thrown off tangentially from a shrinking film.
    layer=Image.new('L',(f.w,f.h))
    d=ImageDraw.Draw(layer)
    for q,u,k,v,s in f.memo('burst',lambda:rs(5923).random((586,5)).tolist()):
        h=t-.491-.202*k
        if h<=0:continue
        theta=tau*q-.041
        r=k*.56+(.81+1.15*u)*h
        x=-.238+cos(theta)*r+.26*h*v
        y=-.124+sin(theta)*r+.73*h*h
        intensity=ss(.48,.21,h)*(.39+.48*u)
        if abs(x)>.92 or abs(y)>.54:continue
        cx=x*f.h+f.w*.5;cy=y*f.h+f.h*.5
        radius=(.00055+.0062*s**6)*f.h
        scatter(d,(cx,cy),int(239*intensity),radius)
        if radius>1.3:
            scatter(d,(cx,cy),int(23*intensity),radius*.74)
            scatter(d,(cx-.48*radius,cy-.56*radius),int(255*intensity),radius*.31)
    f.light(np.s_[:,:],(149,222,255),np.asarray(layer.filter(ImageFilter.GaussianBlur(.61)),dtype=F)/255)

def frame(f):
    t=f.t
    f.sky((2,3,9),(21,24,49),.44,-.26,.87,rough=.26)
    f.dust(4773,228,(129,132,213),.33,(-.116,-.07),3.26)
    for i,(x,y,r,a,n,bl) in enumerate((
            (-.71,.21,.176,2.5,411,.022),(.184,-.405,.143,.6,507,.019),
            (.605,.015,.359,5.52,498,.011),(.62,.418,.187,6.17,324,.008),
            (-.835,.50,.229,1.7,686,.0037),(-.83,-.286,.237,-.4,574,.002),
            (-.05,.04,.221,4.,383,.00065),(.327,.337,.237,7.4,346,.00083))):
        shift=.085*sin(3*t+1.9*i)
        reaction=ss(.584,.89,t)*(.147+.072*sin(12*t+i))
        cap(f,x+shift+(x+.15)*reaction,y-.10*t+.033*cos(i*7.2+4*t)+y*reaction,r*(1+.043*sin(5*t+i)),a,n,0,bl)
    r=.412+.021*sin(5*t)
    growth=(t-.488)*6.11
    if growth<1.42:
        cap(f,-.187+.086*t,.057-.116*t,r,1.06,512,max(0,growth))
    if t>.49:mist(f,t)
    uncoil=ss(.595,.91,t)
    cap(f,.71+.017*sin(t*7)+.082*uncoil,-.294+.162*t,.251,.42,284,0,.0015)
    if t>.699:cap(f,-.271-.39*uncoil,.045-.275*uncoil,.066*ss(.699,.824,t),4.11,199,0,.0021)
    cap(f,-.612+.034*cos(7*t)-.126*uncoil,.314-.098*t+.019*uncoil,.224,3.42,483)
    return f.print(.22,1.24,.77,194,.010)
