"""A camera in a vessel. The cells are analytic biconcave solids."""
from optics import *

def corpuscle(f,x,y,r,angle,theta,seed,fog,defocus,back,fade):
    b=f.box(x,y,r*1.072+3*defocus)
    if b is None:return
    # Orthographic figure in a perspective field of centres. The local cross
    # section of a cell is z² = (1 - p²) H(p²)² with p² = u² + v².
    u,v=turn(*f.xy(b,x,y),angle)
    u=u/r
    v=v/r
    u*=1+.035*sin(seed)
    v+=.052*u*u*sin(f.t*9+seed)
    ct=cos(theta); st=sin(theta)
    b2=1-u*u
    sb=np.sqrt(np.maximum(.00001,b2))
    aa=f.pix/r
    # The silhouette is the maximum of the rotated section. A few iterations
    # refine the location and invert the forward half of that section.
    def H(p):return .143+p*(.704-.201*p)
    p0=1-.59*b2
    shift=np.arctan2(st*H(p0),ct)
    for j in range(2):
        c=np.sin(shift);s=np.cos(shift)
        p=1-b2*c*c
        shift=np.arctan2(st*(H(p)-2*b2*c*c*(.704-.402*p)),ct)
    c=np.sin(shift);s=np.cos(shift)
    bound=ct*s+st*c*H(1-b2*c*c)
    al=ss(aa,-aa,np.abs(v)-bound*sb)*ss(1+aa,1-aa,np.abs(u))*fade
    if not np.any(al):return
    inside=al>0
    u,v,b2,sb,shift,bound=[a[inside] for a in (u,v,b2,sb,shift,bound)]
    w=v/sb
    arc=np.arcsin(np.clip(w/(bound+.00001),-.9999,.9999))-shift
    for j in range(3):
        s,c=np.sin(arc),np.cos(arc)
        p=1-b2*c*c
        thick=H(p)
        val=ct*s+st*c*thick
        slope=ct*c-st*s*(thick-2*b2*c*c*(.704-.402*p))
        arc+=np.clip((w-val)/np.maximum(.03,slope),-.42,.42)
        arc=np.clip(arc,-pi*.5-shift,pi*.5-shift)
    s,c=np.sin(arc),np.cos(arc)
    p=1-b2*c*c
    thick=H(p)
    n=thick-2*b2*c*c*(.704-.402*p)
    ox,oy,oz=u*n,sb*s*n,sb*c
    inv=1/np.sqrt(ox*ox+oy*oy+oz*oz+.00000001)
    nx,ny=turn(ox*inv,(oy*ct+oz*st)*inv,-angle)
    nz=sat((oz*ct-oy*st)*inv)
    # Cellular texture adheres to the material.
    bump=.062*np.sin(17*u+seed)*np.cos(18*s*sb+2*seed)
    bump+=.023*np.sin(89*u+sin(seed)*6)*np.cos(109*s*sb)
    bump+=.016*np.sin(178*s*sb+34*u)*np.cos(131*u-45*s*sb)
    # Light from the lumen and a broad softbox reflected by the wet membrane.
    h=s*sb+.63*oz*thick
    bump+=.051*np.sin(145*u+4*np.cos(h*77+u*53))*np.cos(118*h+3*np.sin(87*u))
    bump+=.029*np.sin(192*oz+4*np.cos(h*76+u*173))*np.cos(131*h+122*u)
    L=nx*(-.69-.25*x)+ny*(-.64-.25*y)+nz*.28+bump
    diffusion=sat((L+.52)*.65)
    subsurface=.58*gauss((p-.63)*2.5)+.42*ss(.43,.97,p)
    spot=gauss((nx+.575+.084*x)*2.87)*gauss((ny+.52+.071*y)*4.56)
    spot+=.37*gauss((nx-.375)*6)*gauss((ny+.6)*25)
    spot+=.48*gauss((nx-.24)*1.64)*gauss((ny-.25+nx*.44+bump*.36)*7.6)*ss(.26,.95,p)
    spot+=.21*gauss((ny+.075+.29*nx+bump*.37)*15)*ss(.59,.98,nx)
    spot*=.97+2.15*bump
    rim=(1-nz)**2.25*(.44+.86*diffusion)
    warm=(.20+.80*diffusion)*(.48+.59*subsurface)+.04*bump
    glow=ss(.70,1,p)*(.26+.74*diffusion)
    red=43+207*warm+65*glow+43*rim
    green=2+23*warm+48*warm*warm+43*glow
    blue=7+20*warm+27*glow
    # The indentation is deepest where the optical path is short.
    dark=1-.32*gauss(p*3.6)
    c=tint((red,green,blue),dark*(.88+.11*back))
    c=add(c,tint((141,128,119),spot*(.42+.32*subsurface)+rim*.39))
    c=add(c,tint((87,22,10),gauss((p-.86)*6)*(.25+.54*diffusion)))
    c=ink(c,(212,69,31),fog)
    if defocus*f.h<.25:
        for p,col in zip(f.data,c):
            p[b][inside]+=al[inside]*(col-p[b][inside])
    else:
        a=softblur(al,defocus*f.h)
        tmp=np.zeros_like(al)
        for p,col in zip(f.data,c):
            tmp[inside]=col*al[inside]
            mblur=np.asarray(im8(tmp).filter(ImageFilter.GaussianBlur(defocus*f.h)),dtype=F)
            p[b]=p[b]*(1-a)+mblur

def wall(f,t):
    # A twisted plasma tunnel. Distant passage is masked by haze along the axis.
    u=f.x+.30-.069*sin(4*t)
    v=f.y+.09+.044*cos(7*t)
    rho=hypot(u,v)
    q=np.arctan2(v,u)
    scale=.74+rho
    z=.94/(.29+rho)+.61*t
    warp=z+.038*np.sin(4*q+z*4)+.023*np.cos(7*q-3*z)
    dist=.5+.5*np.sin(warp*19+2.6*np.cos(q*3+warp*3))
    fibres=.5+.5*np.sin(45*q+warp*14+4*np.sin(5*q+warp*7))
    mottle=.44+.27*dist+.23*fibres+.105*np.cos(warp*85+19*q)
    lit=gauss(1.07*rho)
    wall=lit*(.61+.53*mottle)
    flame=gauss(3.37*rho)
    core=gauss(6*rho)
    f.data=add((25,2,9),tint((174,27,19),wall))
    f.data=add(f.data,tint((77,83,23),flame))
    f.data=add(f.data,tint((42,100,33),core))
    f.data=blur(f.data,f.h*.014)
    f.dust(34,665,(255,135,87),.41,(.46,.1),1.25)

def frame(f):
    t=f.t
    travel=2.71*t-.070*sin(5*pi*t)
    wall(f,travel)
    cells=[]
    def stream(zt,a,offset,sz,phase,tumble,spin):
        z=zt-travel
        if z<.022 or z>4.5:return
        q=a+.142*sin(.92*travel+2*phase)
        X=-.29+.04*sin(travel*4)+offset*cos(q)/z
        Y=-.081-.045*cos(travel*7)+offset*sin(q)/z
        r=sz/z
        if abs(X)>.91+r*1.3 or abs(Y)>.51+r*1.3:return
        angle=spin+.706*travel+.42*sin(travel*1.86+phase)
        theta=1.045*sin(phase+travel*tumble)
        fog=sat((z-.48)*.198)
        defocus=min(.021,abs(z-.58)**1.73*.0049+max(0,.31-z)*.073)
        cells.append((z,(f,X,Y,r,angle,theta,phase,fog,defocus,.5+.5*sin(a),ss(4.5,3.81,z))))
    for j,(zt,a,off,r,ph,tum,rot) in enumerate(f.memo('stream',lambda:rs(744).uniform((.14,-pi,.27,.070,-pi,.87,-pi),(7.05,pi,.70,.124,pi,2.29,pi),(82,7)).tolist())):
        stream(zt,a,off,r,ph,tum,rot)
    # Three near passes alternate with the smaller swarms.
    stream(.597,-.10,.221,.149,-1.28,1.65,-.33)
    stream(1.62,.49,.221,.15,.395,1.75,-.28)
    stream(2.54,-.34,.224,.149,3.141,2.3,.77)
    stream(3.25,.11,.233,.161,-1.9,1.03,1.63)
    for z,p in sorted(cells,reverse=True):
        corpuscle(*p)
    f.dust(749,190,(255,144,88),.45,(1.49,.38),1.49)
    return f.print(.274,1.1,.85,196,.012)
