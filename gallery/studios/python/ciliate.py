"""Transmitted light and differential relief in a pond-water preparation."""
from optics import *

def vesicle(f,x,y,r,c,p=1.,dr=0.,seed=0.,spot=False):
    b=f.box(x,y,r*1.23+dr*3)
    if not b or r<.0002:return
    u,v=f.xy(b,x,y)
    u=u/r;v=v/r
    rho=hypot(u,v)+1e-5
    aa=.83*f.pix/r
    edge=ss(1+aa,1-aa,rho)
    D=(u*.72+v*.66)/rho
    shell=pulse(rho,.887,.074+.44*aa)
    spec=pulse(rho,.63,.116)*ss(-.35,-.85,D)
    light=1-.36*D*shell+.13*D+.51*spec
    if spot:
        light*=1+.19*np.cos(17*u+3*np.cos(v*6+seed))+.14*np.sin(18*v+3*np.sin(17*u))
        light*=1-.61*pulse(hypot(u-.18,v+.09),0,.29)
    alpha=p*edge*(.62+.32*shell+.13*spec)
    f.blend(b,tint(c,light),alpha,dr)

def sample(f):
    W,H=f.w,f.h
    factors=(1.,.36,.21,.12)
    def field():
        g=noise(W,H,7,4,384)-.5
        g+=.29*(noise(W,H,29,17,586)-.5)
        g+=.17*(noise(W,H,116,61,163)-.5)
        return g
    g=f.memo('water',field)
    base=add((231,224,199),tint((57,62,66),g))
    f.data=tuple(c.copy() for c in base)
    # Chains of algae and discrete grains drift over the slide.
    for j,(a,b,k,d,e) in enumerate(f.memo('colony',lambda:rs(984).random((107,5)).tolist())):
        x=1.99*(a-.5)-.239*f.t+.13
        y=1.41*(b-.5)-.082*f.t
        if abs(x)>.96 or abs(y)>.59: continue
        n=1+int(10*d**9)
        for i in range(n):
            l=(i-n*.5)*(.042*k+.005)
            q=4.5*d+.41*f.t+.19*(i-n*.5)
            vesicle(f,x+l*cos(q),y+l*sin(q),.005+.021*k,
                    (116+52*e,156+24*e,81+32*e),.53+.35*e,.0015+.0061*e,i,True)

def union(a,b,k):
    """Signed distance to the smoothly joined water pocket and its channel."""
    return np.minimum(a,b)-.25*k*sq(np.maximum(0,1-np.abs(a-b)/k))

def colony(t,fold,radius):
    """A loose asymmetric cluster tumbles, compresses and rearranges."""
    points=[]
    for i,(u,v,size) in enumerate(((-.008,.003,.96),(-.049,-.013,1.08),
             (-.011,-.045,.85),(.032,-.038,1.06),(.046,.004,.88),
             (.023,.046,1.13),(-.025,.038,.91))):
        phase=i*2.32+t*(9+i*1.7)
        u+=.008*sin(phase)+.004*sin(18*t+i)
        v+=.009*cos(phase*1.29)
        u,v=turn(u,v,-4.73*t-.86*fold-.16*sin(14*t+i))
        x=u*(1-.52*fold)*(.95+.107*cos(26*t))
        y=v*(1-.42*fold)*(1+.122*sin(24*t))
        r=.0213*size*(1-.375*fold)*(1+.053*sin(phase))
        points.append([x,y,r])
    # Relax the grains against one another and the spherical boundary.
    for _ in range(7):
        for i,a in enumerate(points):
            for b in points[i+1:]:
                x,y=b[0]-a[0],b[1]-a[1]
                d=max(1e-6,m.hypot(x,y))
                k=.5*max(0,.92*(a[2]+b[2])/d-1)
                a[0]-=k*x;a[1]-=k*y
                b[0]+=k*x;b[1]+=k*y
        for a in points:
            k=min(1,(radius-a[2]-.007)/max(1e-6,m.hypot(a[0],a[1])))
            a[0]*=k;a[1]*=k
    return points

def frame(f):
    t=f.t
    sample(f)
    cx=-.31+.56*t+.051*sin(6*t)
    cy=.043*sin(9*t+.1)
    angle=-.27+.32*sin(5.65*t-1.11)
    A=.535+.012*sin(9*t)
    B=.241-.008*sin(9*t)
    opening=ss(.28,.51,t)*(1-ss(.54,.72,t))
    # The same moving wall defines the oral pocket, the ciliary roots,
    # the refracting pellicle and the final detached food vacuole.
    approach=ss(.14,.56,t)
    ingest=ss(.468,.789,t)
    fold=ss(.355,.635,t)
    gather=ss(.37,.566,t)*(1-ss(.599,.696,t))
    seal=ss(.566,.636,t)
    digest=ss(.598,.707,t)
    constrict=ss(.453,.575,t)
    fillet=.029+.024*gather*(1-seal)
    fx=.533-.378*approach-.192*ingest+.04*cos(t*7)
    fy=.337-.188*approach-.047*ingest+.033*sin(t*8.6)*(1-approach)-.011*gather
    radius=.095-.033*fold
    def cavity(x,y):
        dx,dy=x-fx,y-fy
        stretch=.052*gather*sin(18*t+1)
        sac=hypot(dx*(1-stretch),dy*(1+stretch))-radius
        sac+=.0015*gather*np.sin(66*dx+t*19)*np.sin(81*dy+7*t)
        offset=.165*dy-.005*ss(.01,.11,dy)*sin(16*t)
        throat=hypot(dx-offset,np.minimum(0,dy))-.081+.038*constrict+.107*seal
        throat-=.023*(1-seal)*ss(.038,.125,dy)
        return union(sac,throat,.029)
    def form(x,side):
        return (.088*np.sin(x*3.4+t*6.1)+.056*x*x
                +side*(1-.11*x+.037*np.sin(6*x+t*9))
                +(.066*gather/B*gauss((x*A-fx-.032)/.176)
                  -(.235+.139*opening)*gauss((x-.284)*3.9))*sat((side+.43)*1.27))
    def toscreen(x,y):
        x,y=turn(x,y,-angle)
        return cx+x,cy+y
    # Near-synchronous ciliary strokes travel along the pellicle.
    layer=Image.new('L',(f.w,f.h));dr=ImageDraw.Draw(layer)
    q=np.linspace(0,tau,570,endpoint=False,dtype=F)[:,None]
    s=np.linspace(0,1,16,dtype=F)[None,:]
    x,y=np.cos(q),np.sin(q)
    a=np.sin(t*52.7-q*24.0+.4*np.sin(9*q)+s*2.2+1.1*np.cos(172*q))
    b=np.sin(t*34.7-q*23.0+s*3.)
    k=s*(.030+.019*np.sin(q*43)**2)
    nx,ny=x*B,y*A
    dn=hypot(nx,ny)
    u,v=toscreen(x*A+(nx-.85*ny*a-.16*ny*b)*k/dn,
                 form(x,y)*B+(ny+.85*nx*a+.16*nx*b)*k/dn)
    xy=np.stack((u*f.h+f.w*.5,v*f.h+f.h*.5),axis=2)
    rooted=ss(.004,.030,cavity(x*A,form(x,y)*B))[:,0]
    for i,pts in enumerate(xy.tolist()):
        if rooted[i]>.01:
            dr.line([tuple(p) for p in pts],fill=int((176+67*sin(i*7.28))*rooted[i]),width=max(1,round(f.h*.00133)))
    # Small membranelles sweep into the folded opening. Root them on
    # the same curved surface and withdraw them as the sac is sealed.
    if .335<t<.636:
        aq=np.linspace(.85*pi,2.15*pi,77,dtype=F)[:,None]
        dx,dy=np.cos(aq),np.sin(aq)
        rad=radius
        for _ in range(3):
            rad=rad-cavity(fx+rad*dx,fy+rad*dy)
        rx,ry=fx+rad*dx,fy+rad*dy
        edge=form(rx/A,np.sqrt(np.maximum(0,1-sq(rx/A))))*B
        vis=ss(.0,.029,edge-ry)*ss(.023,.003,np.abs(rad-radius))*(1-seal)
        l=s*(.011+.007*sq(np.sin(41*aq)))
        beat=.83*np.sin(68*t-17*aq+1.7*s)
        u,v=toscreen(rx-l*(dx-beat*dy),ry-l*(dy+beat*dx))
        roots=np.stack((u*f.h+f.w*.5,v*f.h+f.h*.5),axis=2)
        for i,pts in enumerate(roots.tolist()):
            if vis[i,0]>.05:
                dr.line([tuple(p) for p in pts],fill=int(168*vis[i,0]),width=max(1,round(f.h*.0014)))
    hair=np.asarray(layer.filter(ImageFilter.GaussianBlur(max(.52,f.h*.00084))),dtype=F)*(1/255)
    f.data=ink(f.data,(55,82,49),hair*.77)
    # Invert the asymmetric cell profile, then shade its refracting boundary.
    width=abs(cos(angle))*A+abs(sin(angle))*B+.035
    height=abs(sin(angle))*A+abs(cos(angle))*B+.045
    bb=f.box(cx,cy,width,height)
    X,Y=turn(*f.xy(bb,cx,cy),angle)
    u=X/A
    axial=np.sqrt(np.maximum(0,1-u*u))
    ymin=form(u,-axial)
    ymax=form(u,axial)
    centre=(ymin+ymax)*.5
    frac=(ymax-ymin)*.5
    v=(Y/B-centre)*((axial+.011)/(frac+.011))
    dose=hypot(u,v)+.0021*np.sin(52*v+12*u+t*7)
    # Smooth subtraction folds the double rim continuously into the wall
    # of a real open cup. Closing the channel pinches off a separate loop.
    body=(1-dose)*B
    lumen=cavity(X,Y)
    wall=union(body,lumen,fillet)
    pocket=ss(-fillet,fillet,body-lumen)
    inner=wall/(B*(1-.36*pocket))
    dose=1-inner
    mask=mix(ss(-.0035,.004,inner),ss(-.0035,.004,body/B),digest)
    contrast=1-digest*pocket
    # Cortical ciliary rows and a speckled cytoplasmic stream.
    q=np.arctan2(v,u)
    grid=ss(.63,.97,dose)
    cortex=.5+.5*np.sin(217*q+97*inner+4*np.sin(u*13))
    intervals=.5+.5*np.cos(201*inner+2*np.sin(19*q))
    p=gauss((dose-.982)/.017)
    dy,dx=np.gradient(wall)
    nx,ny=turn(-dx,-dy,angle)
    D=mix(.43*u+v,(.43*nx+ny)/np.maximum(1e-6,hypot(nx,ny)),pocket)
    dark=.61*p+.53*pulse(dose,.953,.007)+.23*pulse(dose,.909,.018)
    texture=.32*grid*(.72*cortex+.28*intervals)
    i=u+.063*np.sin(9*v+t*5)+.12*np.cos(t*3)
    j=v+.137*np.sin(5*u+t*3)
    grit=(np.cos(176*i+5*np.cos(47*j))*np.sin(99*j+3*np.cos(163*i))
          +.68*np.sin(231*i+132*j)+.57*np.sin(341*j-311*i))
    tex=f.memo('vacuoles',lambda:noise(f.w,f.h,375,231,266))
    field=warp(tex,(i*.451+.5)*f.w,(j*.413+.5)*f.h)
    grit+=.71*np.sin(23*i+4*np.cos(16*j))+2.5*(field-.5)
    lens=1-(dark*(.81+.39*D)+texture)*contrast+.057*grit
    lens+=.129*np.sin(15*i+5*j)*np.sin(9*j+2*i)+.103*D
    light=pulse(dose,.931,.011)*.21*ss(.7,-.6,D)+.16*gauss((dose-.8)*9)
    c=tint((171,182,134),lens)
    col=add(c,tint((244,240,197),light*contrast))
    # Transmitted light enters the fold with a soft penumbra and a
    # displaced bright fringe on the water side of the same dark rim.
    if .33<t<.707:
        water=pocket*ss(-.061,.019,body)*ss(.002,-.004,wall)*ss(.33,.442,t)
        density=.961+.046*D+.014*grit-.136*pulse(wall,-.015,.012)
        fringe=pulse(wall,-.008,.004)*(.34+.66*ss(-.75,.7,D))
        fluid=add(tint((214,218,176),density),tint((87,71,57),fringe))
        f.blend(bb,fluid,water*(.53+.31*seal)*(1-digest))
    f.blend(bb,col,mask*.929)
    f.light(bb,(53,47,39),pulse(dose,1.006,.023)*contrast)
    f.light(bb,(47,51,55),pulse(dose,.914,.014)*contrast)
    # Subcellular bodies are suspended at different depths in the stream.
    for j,(a,b,r,ph,temp) in enumerate(f.memo('body',lambda:rs(157).random((512,5)).tolist())):
        d=.84*sqrt(b)
        angle0=a*tau+.541*t+.18*sin(5*t+ph*6.2)
        px=d*cos(angle0)
        py=form(px,d*sin(angle0))
        if abs(px+.068)<.284 and abs(py)<.38:continue
        tx,ty=toscreen(px*A,py*B)
        rad=.0016+.013*r**3
        clear=1.
        if abs(px*A-fx)<.159 and py*B-fy>-.13:
            clear=ss(.002,.018,cavity(px*A,py*B)-rad)
        if clear>0:
            vesicle(f,tx,ty,rad,(86+22*temp,117+36*temp,53+31*temp),.71*clear)
    # A mottled, kidney-shaped macronucleus.
    uv=(X+.046)/.164
    vv=(Y+.009-.026*np.cos(uv*3+t*3.5))/.07
    nuc=hypot(uv,vv)
    nm=ss(1.018,.973,nuc)
    nk=gauss((nuc-.93)*10)
    nub=.82+.23*vv+.071*grit-.46*nk+.18*np.cos(15*uv+2*vv)*np.sin(9*vv+4*uv)
    f.blend(bb,tint((157,112,66),nub),nm*.83)
    # Radial, repeatedly filling and discharging vacuoles.
    for n,tx in enumerate((-.68,.671)):
        px,py=toscreen(A*tx,B*form(tx,-.206))
        k=(t*2.13+.46*n+.1)%1
        r=.031+.026*ss(.00,.79,k)*(1-ss(.79,1,k))
        rr=f.box(px,py,.106)
        dx,dy=f.xy(rr,px,py)
        nq=np.arctan2(dy,dx)-angle-.13*t
        dd=hypot(dx,dy)
        veins=pulse(np.sin(5*nq+.29*np.cos(13*nq)),0,.26)*ss(.092,r*.82,dd)
        f.blend(rr,(239,229,195),veins*.81)
        for j in range(10):
            theta=(j+.16*sin(j))*tau/10+angle+t*.13
            rr=r+.008+.006*cos(5*j)
            vesicle(f,px+rr*cos(theta),py+rr*sin(theta),.008+.004*abs(sin(8*j)),(236,236,193),1)
        vesicle(f,px,py,r,(232,232,198),.95)
    # The same contour turns amber only after the mouth has closed.
    tx,ty=toscreen(fx,fy)
    if digest>0:
        vesicle(f,tx,ty,radius,(230,207,127),.95*digest)
    for i,(x,y,r) in enumerate(colony(t,fold,radius)):
        tx,ty=toscreen(fx+x,fy+y)
        depth=.5+.5*cos(3*i+11*t+.36*fold)
        c=(81+10*cos(5*i),137+14*sin(3*i),22+9*sin(i))
        vesicle(f,tx,ty,r,c,1-.185*depth,.0012*depth,i,True)
    # Slight split in the transmitted spectrum, most visible around the rim.
    f.data=(np.roll(f.data[0],1,axis=1),f.data[1],np.roll(f.data[2],-1,axis=1)) if f.w>=880 else f.data
    return f.print(.007,1.75,.39,233)
