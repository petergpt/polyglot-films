"""False-colour pollen contact, with a thorny relief map reconstructed per pose."""
from optics import *

def spines(n):
    # Equal-area spiral sampling with small fixed perturbations.
    i=np.arange(n,dtype=F)
    rng=rs(373)
    theta=i*2.399963+np.asarray(rng.random(n)*.033,F)
    y=(1-(i+.5)*2/n)
    rr=np.sqrt(1-y*y)
    return np.stack((rr*np.cos(theta),y,rr*np.sin(theta),.78+.39*rng.random(n),.72+.47*rng.random(n)),axis=1).astype(F)

def thorn(zb,xs,ys,nx,ny,nz,height,width,detail):
    # A line of spheres with linearly changing radius. The largest forward
    # intersection of a camera ray with those spheres is found analytically.
    # The second section joins a fine tapered stem to the flared base.
    for start,end,r0,r1 in ((.987,1+height*.24,width,width*.442),(1+height*.24,1+height,width*.442,width*.155)):
        s0=max(0,int((min(start*nx,end*nx)-r0-xs[0,0])*detail))
        t0=max(0,int((min(start*ny,end*ny)-r0-ys[0,0])*detail))
        s1=min(xs.shape[1],int((max(start*nx,end*nx)+r0-xs[0,0])*detail+2))
        t1=min(ys.shape[0],int((max(start*ny,end*ny)+r0-ys[0,0])*detail+2))
        if s0>=s1 or t0>=t1:continue
        x=xs[:,s0:s1]-nx*start
        y=ys[t0:t1,:]-ny*start
        L=end-start
        k=(r1-r0)/L
        C=nx*nx+ny*ny-k*k
        A=(r0*r0-x*x-y*y)
        B=(x*nx+y*ny+r0*k)
        if C>1e-4:
            t=np.clip(B/C+nz*np.sqrt(np.maximum(0,(A+B*B/C)/(C*(nz*nz+C)))),0,L)
            v=A+(2*B-C*t)*t
            z=np.where(v>0,nz*(start+t)+np.sqrt(np.maximum(v,0)),-1.)
        else:
            # Sight along the axis sees only one or both round endcaps.
            e=A+(2*B-C*L)*L
            z=np.maximum(np.where(A>0,nz*start+np.sqrt(np.maximum(A,0)),-1.),
                         np.where(e>0,nz*end+np.sqrt(np.maximum(e,0)),-1.))
        dst=zb[t0:t1,s0:s1]
        np.maximum(dst,z,out=dst)

def pollen(f,cx,cy,r,spin,wob,defocus,n=182):
    b=f.box(cx,cy,1.36*r+defocus*3)
    if b is None:return
    u,v=f.xy(b,cx,cy)
    u=u/r;v=v/r
    rr=1-u*u-v*v
    z=np.where(rr>=0,np.sqrt(np.maximum(0,rr)),F(-1))
    params=f.memo(('spines',n),lambda:spines(n))
    a,b0,c,h,k=params.T
    x,z0=turn(a,c,wob)
    x,y=turn(x,b0,spin)
    for p,q,l,hs,ks in np.stack((x,y,z0,h,k),axis=1).tolist():
        if l>-.47:
            thorn(z,u,v,p,q,l,.219*hs,.092*ks,r*f.h)
    mask=(z>-.95)
    alpha=softblur(mask.astype(F),.57)
    z[~mask]=-.62
    # Material coordinates stay put as the grain tumbles.
    ax,ay=turn(u,v,-spin)
    ax,az=turn(ax,z,-wob)
    pore=(np.sin(ax*108+2*np.cos(ay*27))+np.cos(ay*113+2*np.cos(az*35))+np.cos(az*137+3*np.sin(ax*32)))
    pits=ss(1.17,2.42,pore)
    grain=(np.sin(ax*282+6*np.cos(az*75))*np.cos(273*ay+6*np.sin(117*ax))+.37*np.cos(az*352+ay*311))
    ridge=(1-.53*pits+.083*grain)
    dep=z-.0065*pits+.0011*grain
    ny,nx=np.gradient(dep*(f.h*r))
    inv=1/np.sqrt(1+ny*ny+nx*nx)
    # Normal points toward the nearest visible part of the envelope.
    dot=sat((.62*nx+.72*ny+.32)*inv)
    # A surrounding raised collar casts a short, soft shadow to the lower right.
    shadow=ss(.006,.109,np.roll(z,(round(.037*r*f.h),round(.052*r*f.h)),(0,1))-z)
    side=sat(.51-.31*u-.33*v+.21*z)
    light=(.16+.68*dot+.26*side)*(1-.58*shadow)
    rim=sq(1-inv)*side
    shine=gauss((nx*inv-.43)*4.5)*gauss((ny*inv-.48)*5.2)
    back=gauss((hypot(u,v)-.996)*5.6)*ss(.16,-.86,v)
    warm=light*ridge
    c=(53+219*warm+61*back,22+140*warm**1.4+63*back,12+29*warm+16*back)
    c=add(c,tint((142,167,120),rim*.34+shine*.37))
    f.blend(b,c,alpha,defocus)

def filaments(f,idx,n,base,depth,gust):
    h,w=f.h,f.w
    # Draw fine, curved and tapered filaments with a cylindrical edge light.
    r=f.memo(('fibres',idx),lambda:rs(405+idx).random((n,8)).tolist())
    fac=2 if h<=540 else 1
    W=w*fac; H=h*fac
    start=int(.50*H)
    layer=Image.new("RGBA",(W,H-start))
    d=ImageDraw.Draw(layer)
    t=f.t
    for a,ph,ra,su,co,q,ga,g in r:
        root=(a-.5)*2.18
        bottom=base+.046*sin(root*5-.6)
        L=.171+.269*su
        dx=root+.125
        deflect=gust*m.exp(-(dx/.40)**2)
        slope=-.2+.71*ph+.254*sin(t*8-4*root+ra)
        radi=.0027+.006*ra*ra
        points=[]
        for j in range(10):
            s=j/9
            xx=root+s*L*slope+s*s*(.056*sin(3*root+5*q)+.121*deflect)
            yy=bottom-L*s+(s**2)*(.016*cos(t*10+8*ph)+deflect*.188)
            points.append((xx*H+W*.5,(yy+.5)*H-start))
        v=(.53+ga*.36+q*.18)*(1-.41*idx)
        c=U8((189*v+39,78*v+11,118*v+16))
        d.line(points,fill=U8((119*v+23,34*v+9,82*v+4)),width=max(1,round(radi*2.3*H)),joint="curve")
        d.line([(x-radi*.44*H,y)for x,y in points],fill=c,width=max(1,round(radi*1.37*H)),joint="curve")
        x,y=points[-1]
        scatter(d,(x,y),c,max(1,radi*H*(1.16+.75*co)))
        scatter(d,(x-.53*radi*H,y-.37*radi*H),U8((235*v+54,123*v+22,149*v+29)),max(1,radi*H*.765))
        if g>.28:d.line([(x-radi*.74*H,y)for x,y in points[4:]],fill=U8((221*v+48,112*v+28,145*v+24)),width=max(1,round(radi*.36*H)))
    if fac==2:layer=layer.resize((w,h-start//fac),Image.Resampling.BILINEAR)
    layer=layer.convert("RGBa").filter(ImageFilter.GaussianBlur(max(depth*h,.39)))
    r,g,b,a=split(layer)
    for plasma,component in zip(f.data,(r,g,b)):
        plasma[start//fac:]=plasma[start//fac:]*(1-a*(1/255))+component

def stamens(f,n,gust):
    # A curving tube, with darker core and refractive highlights at the tip.
    # Build the nearer, raised filaments in sensor space.
    samples=f.memo('tubes',lambda:rs(587).random((n,7)).tolist())
    for i,(px,ph,rho,tip,shift,l,shine) in enumerate(samples):
        x=(px-.5)*2.18
        root=.572+.026*sin(x*6)
        dx=x+.142
        bend=gust*m.exp(-(dx/.36)**2)
        L=.162+.215*l
        length=L-.103*bend
        a=.044*sin(3*x+8*ph+f.t*8)+.065*(shift-.5)+.067*bend
        b2=.048*cos(2*x+5*ph+f.t*4)+.031*bend
        cx=x+a+b2
        cy=root-length
        rad=.0034+.0081*rho
        cap=rad*(1.15+.81*tip)
        b=f.box(x+(a+b2)*.5,root-length*.5,abs(a+b2)*.5+.28*abs(b2)+cap+.004,length*.5+cap+.005)
        if b is None:continue
        xx,yy=f.xy(b,x,root)
        t=np.clip(-yy/length,0,1)
        k0=xx-a*t-b2*t*t
        k1=xx-a-b2
        w=rad*(1+.22*np.cos(15*t+ph))
        d=np.minimum(np.maximum(np.abs(k0)-w, -(yy+length)),hypot(k1,yy+length)-cap)
        msk=ss(.83*f.pix,-.83*f.pix,d)
        body=ss(cap*1.15,cap*.86,hypot(k1,yy+length))
        u=mix(k0/w,k1/cap,body)
        v=body*(yy+length)/cap
        lum=(.55+.26*shine+.22*t)*(.72+.31*gauss((u+.39)*1.66)+.24*u)
        lum+=.38*pulse(u,-.61,.16)*(.62+.27*np.sin(18*t+ph*13))+.21*body
        spec=gauss((u+.31)*3.6)*gauss((v+.54)*5.74)*body
        shade=1-.46*ss(.44,.52,yy+root)
        c=add(tint((179,64,101),lum*shade),tint((176,169,115),spec))
        f.blend(b,c,msk,.00074 if i<n*.4 else 0)


def frame(f):
    t=f.t
    f.sky((43,6,32),(231,135,86),.57,-.36,.84,rough=.30)
    f.dust(921,349,(243,163,82),.73,(.40,.26),2.97)
    # Smaller grains moving on different trajectories in the distance.
    pollen(f,-.654+.21*t,-.33+.16*t,.102,.8*t,2*t,.015,68)
    pollen(f,.81-.08*t,-.18+.23*t,.073,1.9*t,-t,.005,59)
    filaments(f,1,215,.537,.0075,0.)
    # Ballistic arrival, two rebounds and settling into compliant hairs.
    u=t-.49
    x=.294-.328*t-.191*ss(.0,.64,t)
    if u<0:y=-.171+.212*(t/.49)**2
    else:y=.041-.109*sin(u*23)*m.exp(-u*6.8)+.029*ss(.08,.31,u)
    gust=ss(-.062,.015,u)*(.46+.47*cos(u*27)*m.exp(-u*7.8))
    r=.242+.031*ss(.0,.49,t)
    f.dust(305,286,(255,203,115),.55,(-.30,.40),1.31)
    pollen(f,x,y,r,-.06-1.14*t+.18*sin(6*t),-.58+1.38*t+.1*sin(9*t),0)
    stamens(f,94,gust)
    # Dust knocked loose by the impact.
    for wx,wy,ph in f.memo('loose',lambda:rs(42).random((48,3)).tolist()):
        age=u+.015-.047*ph
        if age<0:continue
        px=-.062+(wx-.5)*(.19+.47*age*3)
        py=.318-.177*wx*wx-age*(.44+1.2*wy)+2.2*age*age
        size=.001+.0033*ph
        b=f.box(px,py,size*3.8)
        if b is None:continue
        dx,dy=f.xy(b,px,py)
        cloud=gauss(hypot(dx,dy)/size)*ss(.43,.16,age)*ss(.0,.048,age)
        f.light(b,(162,123,37),cloud)
    filaments(f,2,94,.731,.008,gust*.36)
    return f.print(.219,1.49,.89,197,.011)
