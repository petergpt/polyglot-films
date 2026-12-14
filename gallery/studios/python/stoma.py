"""A colourised leaf cuticle, modelled as a continuous relief surface."""
from optics import *

def cuticle(f):
    # Irregular interlocking pavement cells. Offset a nearest-site diagram
    # along a smooth, wandering field before comparing the two closest sites.
    h,w=f.h,f.w
    x,y=f.x,f.y
    U=x+.017*np.sin(29*y+3*np.sin(8*x))+.009*np.cos(86*y+7*x+3*np.sin(14*y+9*x))
    V=y+.024*np.sin(27*x+2*np.cos(9*y))+.007*np.cos(74*x+7*y)
    U=U/.235+7; V=V/.195+5
    ia=U.astype(np.int32);ib=V.astype(np.int32)
    dx=U-ia.astype(F);dy=V-ib.astype(F)
    seed=rs(289).uniform(.14,.86,size=(20,20,3)).astype(F)
    d1=np.full((h,w),9,F)
    d2=d1.copy()
    idx=np.zeros_like(d1)
    for i in (-1,0,1):
        for j in (-1,0,1):
            vx=seed[ia+i,ib+j,0]+i-dx
            vy=seed[ia+i,ib+j,1]+j-dy
            d=vx*vx+vy*vy
            nearer=d<d1
            d2=np.where(nearer,d1,np.minimum(d2,d))
            idx=np.where(nearer,seed[ia+i,ib+j,2],idx)
            d1=np.minimum(d1,d)
    edge=np.sqrt(d2)-np.sqrt(d1)
    texture=noise(w,h,73,41,224)-.5
    texture+=.42*(noise(w,h,231,135,337)-.5)
    texture+=.19*(noise(w,h,774,449,222)-.5)
    hgt=(.008+.033*ss(0,.48,edge)+.0041*texture+.006*idx*ss(.03,.37,edge))
    hgt+=.0056*gauss((edge-.085)/.039)
    return hgt,idx,edge,texture

def frame(f):
    t=f.t
    h,w=f.h,f.w
    dep,site,crack,bump=f.memo('leaf',lambda:cuticle(f))
    def plane():
        X,Y=turn(f.x+.022,f.y-.016,-.343)
        X+=.024*np.sin(6.2*Y)+.005*np.cos(18*Y)
        Y+=.009*np.sin(5.91*X)+.004*np.sin(13*X)+.004*bump
        return X,Y
    X,Y=f.memo('plane',plane)
    # The light draws open the pore. The two curved bodies gain height
    # while their margins curl away from the inner chamber.
    open=ss(.05,.69,t)-.44*ss(.795,1.11,t)
    A=.516+.025*open
    u=X/A
    w2=sat(1-u*u)
    a=np.sqrt(w2)
    pore=(.0083+.094*open)*ss(.82,.05,np.abs(u))**.625
    pore+=.046*ss(.63,1,np.abs(u))
    width=(.221+.021*open)*a
    v=(np.abs(Y)-pore)/(width+.00003)
    inner=np.abs(Y)-pore
    margin=pore+width
    edge=margin-np.abs(Y)
    r=hypot(X/A,Y/(.249+.105*open))
    # Raked parallel cuticular ridges run over the stretched guard cells.
    heave=ss(-.009,.023,edge)*ss(-.009,.021,inner)
    contour=2*v-1
    bulge=np.sqrt(sat(1-contour*contour))
    ridges=.49+.51*np.sin(113*u+6*np.sin(6*u+3*v)+5*v+1.3*np.sin(v*5+11*u)+1.1*bump)
    ridges*=ss(1,.63,np.abs(u))
    fold=gauss((v-.084)*20)*a
    hgt=(.035+.012*open+.08*bulge)*a
    hgt+=.023*fold+.003*ridges*bulge+.004*bump
    hgt*=heave
    ring=ss(1.21,1.008,r)
    z=dep*(1-.77*ring)*(1-.73*ss(.012,-.022,inner)*ss(1,.94,np.abs(u)))
    z=np.maximum(z,hgt)
    # A raised rim and shallow embossing around the aperture.
    z+=.017*gauss((r-1.14)*17)
    # Tiny discs of green suspended beneath the translucent surface,
    # travelling around each side as the aperture swells.
    dots=np.zeros_like(dep)
    for i,(ph,off,rad,mass) in enumerate(f.memo('grains',lambda:rs(2073).random((162,4)).tolist())):
        side=1 if i%2 else -1
        phi=tau*ph+side*.68*t
        x=.847*cos(phi)+.035*sin(44*off+t*4)
        y=.55+.239*sin(phi)+.232*(off-.5)
        rr=1-x*x
        xx=x*A
        yy=side*((.0083+.094*open)*ss(.82,.05,abs(x))**.625+.046*ss(.63,1,abs(x))+y*(.221+.021*open)*sqrt(rr))
        yy-=.009*sin(5.91*xx)+.004*sin(13*xx)
        xx-=.024*sin(6.2*yy)+.005*cos(18*yy)
        xx,yy=turn(xx,yy,.343)
        cx=xx-.022;cy=yy+.016
        r0=.005+.013*rad
        q=f.box(cx,cy,r0*2)
        if q is None:continue
        dx,dy=f.xy(q,cx,cy)
        rx,ry=turn(dx,dy,-.343+.4*off)
        dr=hypot(rx*.76,ry*1.18)/r0
        bump0=ss(1.11,.64,dr)
        dots[q]+=bump0*(.37+.59*mass)
        z[q]+=.0028*bump0
    dots=sat(dots)
    # Clay-like darks in the leaf and a soft wax sheen at high incidence.
    dy,dx=np.gradient(z*h)
    inv=1/np.sqrt(1+dx*dx+dy*dy)
    dx*=inv;dy*=inv
    sun=.35+.65*ss(.025,.526,t)
    diffuse=sat(.61*dx+.54*dy+.68*inv)
    spec=gauss((dx-.437+.136*t)*6.2)*gauss((dy-.337)*8)
    angled=gauss((dx-.26)*3.95)*gauss((dy-.34)*3.26)
    focus=ss(1.35,.94,r)
    base=ink((13,65,41),(65,133,24),site*.86+.21*bump)
    palette=ink((76,164,57),(177,219,61),.21+.32*ridges+.36*fold+.19*bump)
    palette=ink(palette,(9,98,31),dots*.79)
    c=ink(base,palette,ss(.014,.047,hgt))
    lum=(.36+.72*diffuse)*(.7+.3*sun)*(1-.57*gauss(crack/.058)*(1-ring))
    c=tint(c,lum)
    key=(.38+.51*sun)*(.65+.35*focus)
    c=add(c,tint((93,104,74),spec*key))
    c=add(c,tint((31,59,46),angled*key+.38*fold))
    void=ss(.010,-.014,inner)*ss(.78,.645,np.abs(u))
    rim=.65*pulse(r,1.083,.053)+.33*pulse(edge,-.004,.024)
    c=ink(c,(7,37,24),.62*rim)
    middle=ss(.012,.084,-inner)*ss(.78,.19,np.abs(u))
    floor=ink((6,35,15),(1,5,3),middle)
    c=ink(c,floor,void)
    shaft=gauss((f.x+.586-1.11*t+.59*f.y)*4.75)
    c=add(c,tint((53,63,19),shaft*sun*(.6+.4*inv)*(1-void)))
    defocus=ss(.76,1.72,r)*.89
    f.data=ink(c,blur(c,h*.0053),defocus)
    # Outgoing moisture catches the oblique transmitted light.
    mist=Image.new("L",(w,h))
    d=ImageDraw.Draw(mist)
    for a,b,c,r0,ph in f.memo('mist',lambda:rs(914).random((268,5)).tolist()):
        age=t-.231-.68*a
        if age<0 or age>.66:continue
        x=(b-.5)*.572
        y=.047-.015*sin(5*x)
        x,y=turn(x,y,.343)
        x+=age*(.74*c-.25)+.028*sin(21*age+ph*6)
        y-=age*(.51+1.04*r0)
        lum=ss(.0,.091,age)*ss(.49,.11,age)*(.29+.71*ph)
        scatter(d,(x*h+w*.5,y*h+h*.5),int(lum*255),max(.61,(.001+.0021*ph+age*.013)*h))
    sm=np.asarray(mist.filter(ImageFilter.GaussianBlur(.0017*h)),dtype=F)*(1/255)
    f.light(np.s_[:,:],(174,227,123),sm)
    return f.print(.121,1.25,.91,197)
