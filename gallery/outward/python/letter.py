"""Wet silver print, cotton stock, flexible folding flap and ruby lacquer."""
from light import *

W=.883
H=.496
HINGE=-.488
L=.656

def paper(f,x,y,grain):
    # Reflected safelight from the left, followed by the enlarger's cone.
    warm=1-.082*x-.087*y+.17*bell((x+.65)*2.5)
    hot=bell((x-.64*y-1.18+2.52*ease(60,88,f.t))/.22)
    spot=bell((x-.17)*1.4)*bell((y+.13)*2.3)
    a=(218*warm+20*spot,138*warm+42*spot+14*x,84*warm+41*spot+18*x)
    b=(62+68*spot-32*x,103+85*spot+20*x,156+78*spot+47*x)
    col=ink(a,b,f.blue)
    flash=hot*ease(57,69,f.t)*(1-ease(80,91,f.t))
    return add(tint(col,1+.035*grain),tint((43,66,103),flash))

def stripes(f,d,k,c):
    length=.119
    z=k/length
    i=np.floor(z)
    band=gate(np.abs(z-i-.5)-.303,f.pix/length)
    red=ink((150,18,10),(204,59,52),f.blue)
    blue=ink((23,36,63),(4,36,106),f.blue)
    dye=ink(red,blue,i-2*np.floor(i*.5))
    return ink(c,dye,band*gate(d+.004,f.pix)*gate(-.043-d,f.pix)*.90)

def back(f):
    p=f.patch(.026,.043,1.02,.659)
    if not p:return
    x,y=p.xy()
    d=box(x-.021,y-.037,W,H,.019)
    p.shade(1-.69*gate(d,.078)-.15*gate(d,.013))
    x,y=p.xy(.007)
    d=box(x,y,W,H,.005)
    value=(.89+.073*texture(x,y))*(1-.48*bell((y+.432)/.044))
    c=tint(ink((162,83,49),(54,73,112),f.blue),value)
    p.over(c,gate(d,f.pix))

def wet(f):
    p=f.patch(f.px,f.py,.793,.486,ZPRINT)
    if not p:return
    x,y=p.xy(ZPRINT)
    x-=f.px;y-=f.py
    d=box(x,y,.751,.442,.006)
    edge=gate(d,p.aa)
    p.shade(1-.76*gate(d-.006,.026))
    grain=texture(x,y)
    slide=1.55*ease(3,42,f.t)-.74
    strip=x+.43*y-slide
    value=1+.024*grain+.17*bell(strip/.16)-.26*rim(d,0,.006)
    c=tint((229,171,114),value)
    p.over(c,edge)
    # Keep the clear aperture strictly inside the supplier's tracked frame.
    opening=np.maximum(np.abs(x)-HALF,np.abs(y)-PICTURE*.5)
    p.cut(fade(-.0002,-.0002-1.4*f.pix,opening))
    show=ease(0,18,f.t)
    front=y+.523-.959*ease(5,39,f.t)+.013*np.sin(9*x+.093*f.t)+.006*np.sin(30*x-.8*f.t)
    wetness=fade(-.008,.008,front)
    p.over((149,24,5),edge*show*(.077+.096*wetness+.063*bell((x+.66)*5)))
    streak=.45*bell(strip/.048)+.28*bell((strip+.093)/.022)+.32*bell((strip+.01)/.205)
    glint=streak*(.36+.64*wetness)*(.76+.24*np.sin(61*front+grain))
    glint+=rim(front,.004,.004+f.pix)*.51+rim(front,.015,.011)*.12
    p.over((255,239,204),edge*show*clip(.57*glint))
    # Beads run down the still-wet emulsion and leave a tapering trace.
    for xx,yy,big,k,phase in beads():
        run=ease(3+phase*6,34+k*9,f.t)
        a=f.px+xx+.004*sin(.33*f.t+k*8)
        b=f.py+yy+big*4.3*run
        if b>-.352 or b-f.py>.36:continue
        fadeout=1-ease(-.073,.14,-.5+.98*ease(4,42,f.t)-(b-f.py))
        r=big*(.58+.42*fadeout)
        if fadeout<.01 or r<.24*f.pix:continue
        s=f.patch(a,b-r*.9,1.52*r,2.76*r,ZPRINT)
        if not s:continue
        u,v=s.xy(ZPRINT)
        u=(u-a)/r;v=(v-b)/(r*(1+.26*run))
        h=hypot(u,v)
        aa=f.pix/r
        opacity=show*fadeout
        trace=bell(u*3.6)*bell((v+1.2)/1.35)*run
        s.over((65,11,4),opacity*(.50*gate(h-1,aa)+.13*trace))
        glow=1.04*bell(hypot((u+.34)*4,(v+.47)*7))
        glow+=.63*rim(h,.79,.13+aa*.4)*fade(.14,.66,v-.18*u)
        glow+=.36*rim(h,1,.095+aa*.3)
        s.over((255,249,229),opacity*clip(glow))

@lru_cache(maxsize=1)
def beads():
    items=[(-.354,-.115,.035,.3,.72),(.461,.047,.022,.55,.14),(.182,-.195,.013,.12,.6)]
    items.extend((x*1.35-.675,y*.676-.331,.0028+.012*r**5,k,p)
                 for x,y,r,k,p in rand(721).random((92,5)).tolist())
    return items

def face(f):
    p=f.patch(0,0,.90,.51,.032)
    if not p:return
    x,y=p.xy(.032)
    grain=texture(x,y)
    edge=box(x,y,W,H,.009)
    # The throat of the envelope curls up slightly on each side.
    slot=-.464+.045*(1-sq(x/W))+.0021*np.sin(11*x+.06*f.t)
    gap=y-slot
    p.over((26,8,9),gate(edge+.025,p.aa)*.86*rim(gap,-.001,.013))
    c=paper(f,x,y,grain)
    k=np.where(np.abs(x)-W>np.abs(y)-H,y+.55*x,x-.55*y)
    c=stripes(f,edge,k,c)
    seam=y+.124-.699*hypot(x,.012)
    fold=fade(-f.pix,f.pix,seam)
    grainshade=1+.038*grain
    shade=.956+.071*fold-.047*x*(1-fold)
    shade-=.32*rim(seam,-.005,.010)*(1-fold)+.092*rim(seam,-.009,.04)*(1-fold)
    shade+=.077*rim(seam,.002,.004)
    shade-=.144*rim(edge,0,.0038)
    shade+=.068*rim(edge,-.005,.0033)
    shade*=1-.071*rim(gap,.023,.016)+.155*rim(gap,.003,.004)
    c=tint(c,shade)
    p.over(c,gate(np.maximum(edge,-gap),p.aa))

def stamp(f,p,x,y,clipper,level):
    p,roi=p.crop((np.abs(x)<.161)&(np.abs(y-.518)<.165)&(clipper>.001))
    if p is None:return
    x,y,clipper=x[roi],y[roi],clipper[roi]
    # Uneven outside meniscus, a pressed torus, trapped air and a polished lens.
    u=x/.116
    v=(y-.518)/.116
    r=hypot(u,v)
    theta=np.arctan2(v,u)
    irregular=(.043*np.sin(4*theta+1.12)+.018*np.sin(8*theta)+.017*np.cos(13*theta))
    irregular+=.008*np.sin(21*theta+.41*np.sin(6*theta))
    texture0=texture(x,y,635)
    r0=r+irregular*fade(.73,.99,r)
    aa=f.pix/.116
    p.shade(1-.55*clipper*clip(level*2)*gate(hypot(u-.07,v-.11)-1.01,.147))
    q=.38-.21*bell((r-.69)/.07)+.16*bell((r0-.90)/.10)
    q+=.041*texture0+.13*rim(r0,.825,.023)-.21*rim(r,.616,.028)
    q+=.33*(.70-.45*u-.59*v)+.059*np.cos(2*theta)*gate(.68-r,.05)
    body=rim(r,.64,.042)*.21+rim(r,.72,.021)*.29
    ring=rim(r0,.87,.071)*fade(-.23,.65,-v-.55*u)
    arc=rim(r0,.975,.019+aa*.45)*(.67+.4*v)
    lens=rim(r,.535,.075)*fade(.05,.52,v+.34*u)
    a=ease(58,69,f.t)
    spot=bell(hypot((u+.337)*4.8,(v+.35+.22*u+.053*texture0-.24*(1-a))*12))
    spot+=.74*bell(hypot((u+.51)*15,(v+.228)*16))
    spot+=.43*rim(r,.619,.017)*fade(-.01,.68,-v+.42*u)
    spot+=rim(r0,.821,.028)*.68*fade(-.1,.5,v+.54*u)
    spot+=.26*rim(r0,.927,.018)*fade(.0,.51,-u+.041*texture0)
    color=tint((255,24,27),q)
    color=add(color,tint((112,45,9),body+.76*ring+.82*lens))
    color=add(color,tint((236,183,144),.61*ring+arc+spot))
    color=add(color,tint((45,106,188),f.blue*(.45*lens+rim(r0,.952,.031)*fade(.25,.90,u-v))))
    p.over(color,gate(r0-1,aa)*clipper*level)

def flap(f):
    # The flap is a flexible sheet, with the tip trailing the hinge.
    # Project a sampled family of rulings. Each monotonic branch has
    # an inverse and the nearest branch covers the far one during the fold.
    t=f.t
    k=ease(45,69,t)
    l=np.linspace(0,L,257)
    theta=pi*k+1.29*sin(pi*k)*(.5-l/L)
    ds=L/256
    y=HINGE-np.r_[0,np.cumsum(np.cos(.5*(theta[1:]+theta[:-1])))*ds]
    z=.008+.034*ease(44,54,t)+np.r_[0,np.cumsum(np.sin(.5*(theta[1:]+theta[:-1])))*ds]
    if t>=47:
        p=f.patch(.01,-.154,.92,.444,.032)
        if p:
            xx,yy=p.xy(.032)
            lift=z.max()-.032
            reach=(y[-1]-HINGE)+.64*lift
            if reach>.012:
                depth=(yy-HINGE)/reach
                side=xx-lift*.35*depth
                d=np.maximum(np.abs(side)+W*depth-W,-depth*reach)
                p.shade(1-(.58-.46*lift)*gate(d-.013,.014+.15*lift))
    d=F*f.h-(y-f.y)*f.st-z*f.ct
    v=((y-f.y)*f.ct-z*f.st)*F/d
    extrema=np.where(np.diff(np.sign(np.diff(v)))!=0)[0]+1
    ends=[0,*extrema,len(l)-1]
    for i,j in zip(ends,ends[1:]):
        if abs(v[i]-v[j])*f.H<.4:continue
        q=v[i:j+1]
        e=l[i:j+1]
        back=q[0]>q[-1]
        if back:q,e=q[::-1],e[::-1]
        width=(W+.018)*(1-l[i]/L)
        us=np.array((-width-f.x,width-f.x))[:,None]*F/d[i:j+1].min()
        sx=(us*f.ca-q[None,:]*f.sa)*f.H+f.W*.5
        sy=(us*f.sa+q[None,:]*f.ca+.5)*f.H
        p=f.roi(sx.min(),sy.min(),sx.max(),sy.max())
        if not p:continue
        m=np.interp(p.v,q,e).astype(fp)
        zloc=np.interp(m,l,z).astype(fp)
        x=f.x+p.u*(f.h*f.ct-zloc/F)/(f.ct+p.v*f.st/F)
        aa=f.pix*1.09
        edge=hypot(x,.031)+(m/L)*W-W-.017
        clipper=gate(edge,aa)*gate(np.maximum(q[0]-p.v,p.v-q[-1]),.71/f.H)
        grain=texture(x,m)
        norm=pi*k+1.29*sin(pi*k)*(.5-m/L)
        if back:
            c=tint(ink((147,75,47),(78,101,145),f.blue),1+.047*grain+.12*x)
            gum=gate(-edge-.047,.002)*.55
            c=ink(c,(241,143,51),gum*(.62+.34*bell((x-.22*m+.025*t-.74)*10)))
            shade=(.62+.32*np.cos(norm))*(1-.43*bell(m/.041))
        else:
            c=paper(f,x,HINGE+m,grain)
            c=stripes(f,-m,x+.55*m-.15,c)
            shade=.61-.39*np.cos(norm)+.092*gate(edge+.009,.005)
        gleam=.47*rim(edge,-.005,.004)+.06*rim(edge,-.018,.006)
        shade+=gleam+.073*bell(m/.014)
        p.over(tint(c,shade),clipper)
        if not back and k>.48:
            stamp(f,p,x,m,clipper,ease(.50,.69,k))
