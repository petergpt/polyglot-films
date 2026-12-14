"""Two fungal colonies laid down as time-dependent tubes on a bed of loam."""
from optics import *

def loam(f):
    h,w=f.h,f.w
    q=rs(8225)
    # Graded aggregate with a scattering of fragments of weathered material.
    bed=1.1*noise(w,h,17,10,14)+.64*noise(w,h,44,27,94)+.41*noise(w,h,97,55,37)
    speckles=noise(w,h,375,216,58)
    detail=noise(w,h,977,548,357)
    bed+=.21*speckles+.11*detail
    for x,y,r,ang,wide in q.uniform((-.936,-.536,.006,-pi,.49),(.936,.536,.072,pi,1.14),(276,5)).tolist():
        b=f.box(x,y,r*1.29)
        if not b:continue
        u,v=turn(*f.xy(b,x,y),ang)
        rho=hypot(u/r,v/(wide*r))
        rho+=.13*speckles[b]+.18*np.sin(5*np.arctan2(v,u))
        bed[b]+=.637*np.sqrt(sat(1-rho**2))
    dy,dx=np.gradient(bed*h*.017)
    lambert=sat((.65*dx+.53*dy+.51)/np.sqrt(1+dy*dy+dx*dx))
    clay=sat(.91*(bed-.69))*(.39+.81*lambert)
    moisture=gauss((dx-.48)*2.87)*gauss((dy-.41)*2.71)
    c=ink((9,10,15),(73,35,22),clay)
    c=add(c,tint((56,51,37),moisture*(.15+.85*detail)))
    shadow=gauss(hypot(f.x-.67,f.y+.074)/.17)+gauss(hypot(f.x+.67,f.y-.074)/.17)
    c=tint(c,1-.68*shadow)
    # Older, fine filaments are buried in the out-of-focus substrate.
    old=Image.new('L',(w,h));d=ImageDraw.Draw(old)
    for j in range(128):
        a,b=q.uniform(-1,1),q.uniform(-.65,.65)
        phi=q.uniform(0,tau)
        path=[]
        for k in range(q.integers(9,41)):
            a+=.017*cos(phi);b+=.017*sin(phi)
            phi+=q.normal(0,.29)
            path.append((a*h+w*.5,b*h+h*.5))
        d.line(path,fill=int(q.uniform(30,135)),width=max(1,int(.0022*h)),joint='curve')
    root=np.asarray(old.filter(ImageFilter.GaussianBlur(.003*h)),dtype=F)/255
    c=add(c,tint((69,127,133),root))
    return c

def lattice(f):
    rng=rs(339)
    # The t of the growth cone is deposited alongside depth and fluorescence.
    H=f.h; W=f.w
    T=np.full((H,W),10,F)
    A=np.zeros((H,W),F)
    Z=np.zeros((H,W),F)
    P=np.zeros((H,W),F)
    def tube(x0,y0,x1,y1,r,start,end,phase):
        dx=x1-x0;dy=y1-y0
        b=f.box((x0+x1)*.5,(y0+y1)*.5,abs(dx)*.5+r+.002,abs(dy)*.5+r+.002)
        if b is None:return
        u,v=f.xy(b,x0,y0)
        t=sat((dx*u+dy*v)/(dx*dx+dy*dy+1e-8))
        rad=r*(.97+.093*np.sin(t*2.2+phase))
        R=hypot(u-t*dx,v-t*dy)
        D=R/(rad+.00001)
        z=np.sqrt(np.maximum(0,rad*rad-R*R))
        keep=z>Z[b]
        Z[b][keep]=z[keep]
        val=mix(start,end,t)
        P[b][keep]=val[keep]
        np.minimum(T[b],np.where(D<1+.56*f.pix/r,val+.007*D,10),out=T[b])
        al=ss(.69*f.pix,-.69*f.pix,R-rad)
        np.maximum(A[b],al,out=A[b])
    def offshoot(x,y,a,L,r,begin,rank):
        segs=max(7,int(L/.0105))
        dL=L/segs
        phase=rng.uniform(0,6)
        omega=rng.uniform(-.062,.062)
        for j in range(segs):
            k=j/segs
            if abs(x)>.92 or abs(y)>.54 or begin>1.04:break
            a+=omega+.119*sin(j*.55+phase)+rng.normal(0,.063)
            x1=x+dL*cos(a);y1=y+dL*sin(a)
            R=r*(1-.69*k)
            end=begin+dL*1.71
            tube(x,y,x1,y1,R,begin,end,j+phase)
            if rank and j%7==3:
                sign=1 if rng.random()>.5 else -1
                offshoot(x1,y1,a+sign*rng.uniform(.41,1.46),L*rng.uniform(.227,.61),R*.62,end,rank-1)
            x=x1;y=y1;begin=end
    for side in (-1,1):
        sign=1 if side<0 else -1
        startx=.681*side
        starty=-.078*side
        for j in range(18):
            a=tau*j/18+.18*side
            L=rng.uniform(.24,.72)
            offshoot(startx,starty,a,L,rng.uniform(.0027,.0063),-.362+.05*sin(6*j),3)
        for j in range(5):
            # Long conductive trunks walk towards a common meeting point.
            phase=rng.uniform(0,6)
            x,y=startx,starty
            for i in range(1,61):
                u=i/60
                x1=startx*(1-u)+.012*sin(u*27+phase)*sin(pi*u)
                y1=starty*(1-u)
                y1+=(.066*sin(10*u+side)+.020*sin(22*u+phase)+.054*(j-2))*sin(pi*u)
                y1+=.004*sin(47*u)*sin(pi*u)
                start=-.221+(.858+.08*abs(j-2))*(i-1)/60
                end=start+(.858+.08*abs(j-2))/60
                R=(.0068 if j==2 else .0032)*(.92+.22*sin(i*.73+phase))
                tube(x,y,x1,y1,R,start,end,phase+.76*i)
                if i%6==3 and i<55:
                    offshoot(x1,y1,m.atan2(y1-y,x1-x)+rng.choice([-1,1])*rng.uniform(.72,1.3),rng.uniform(.106,.232),.0034,end,2)
                x,y=x1,y1
    # A thickened fusion node forms after both tips have arrived.
    for j in range(17):
        a=tau*j/17
        offshoot(0,0,a,rng.uniform(.164,.329),rng.uniform(.0025,.0058),.638+rng.uniform(-.007,.08),2)
    return T,Z,A,P

def frame(f):
    t=f.t
    bg=f.memo('loam',lambda:loam(f))
    t0,z,al,clock=f.memo('lattice',lambda:lattice(f))
    # Time controls the growth of the actual tube thickness as well as its reach.
    grown=ss(-.005,.047,t-t0)
    height=z*(.09+.91*grown)
    dy,dx=np.gradient(height*f.h)
    ndl=sat((.63*dx+.60*dy+.56)/np.sqrt(1+dx*dx+dy*dy))
    diffuse=.083+.715*ndl+.19*ss(.0002,.004,height)
    base=ink((52,45,34),(243,217,158),diffuse)
    translucency=gauss((dx-.46)*3.34)*gauss((dy-.49)*3.64)
    base=add(base,tint((62,65,45),translucency))
    tip=gauss((t0-t+.009)*30)
    # A wave of colour returns along the fused network after contact.
    impulse=ss(.626,.671,t)
    pulse1=gauss((clock-.63+(t-.641)*2.77)*8.73)*impulse
    pulse1+=.55*gauss((clock-.63+(t-.731)*2.77)*9.1)*ss(.726,.773,t)
    warm=tip+.91*pulse1
    layer=ink(base,(255,135,26),sat(warm)*.78)
    layer=add(layer,tint((138,71,8),warm))
    alpha=al*grown
    shade=np.roll(softblur(alpha,.0035*f.h),(int(.005*f.h),int(.005*f.h)),(0,1))
    habitat=tint(bg,1-.82*shade)
    f.data=ink(habitat,layer,alpha)
    halo=softblur(alpha*warm,.011*f.h)
    f.light(np.s_[:,:],(211,107,12),halo)
    pearl=gauss(hypot(f.x,f.y)/.054)*gauss((t-.674)*16)
    f.light(np.s_[:,:],(246,175,101),pearl)
    # Spherical spore coats with a glancing yellow rim.
    for i,(a,b,k,ang) in enumerate(f.memo('souls',lambda:rs(723).random((66,4)).tolist())):
        x=(1 if i%2 else -1)*(.68+.199*cos(tau*a)*b)
        y=(-1 if i%2 else 1)*.077+.18*sin(tau*a)*b
        radius=.008+.051*k**2.78
        q=f.box(x,y,radius*1.21)
        if q is None:continue
        u,v=f.xy(q,x,y)
        nx=u/radius;ny=v/radius
        phi=np.arctan2(ny,nx)
        rho=hypot(nx,ny)*(1+.033*np.sin(6*phi+13*ang))
        nz=np.sqrt(sat(1-rho*rho))
        aa=f.pix/radius
        lam=sat(-nx*.54-ny*.71+nz*.43)
        pattern=.5+.5*np.cos(nx*39+ang*4+2*np.sin(ny*23))*np.sin(ny*37+5*nz+2*np.sin(nx*31))
        stip=.5+.5*np.sin(nx*91+3*np.sin(ny*49))*np.cos(ny*67+2*np.sin(nx*22))
        pores=ss(.67,.98,pattern)
        spore=ink((37,22,13),(228,108,26),.88*lam+.11*pattern+.12*stip-.29*pores)
        spore=add(spore,tint((107,89,55),pulse(rho,.937,.059)*(.76+.35*pattern)))
        spore=add(spore,tint((74,98,58),gauss(hypot(nx+.445,ny+.43)*4.3)))
        spore=add(spore,tint((130,97,31),gauss((t-.896+.08*b)*13)))
        f.blend(q,spore,ss(1+aa,1-aa,rho))
    # A narrow plane of sharp focus reaches across the earth.
    f.dust(144,207,(235,176,89),.47,(.15,-.17),1.24)
    dof=ss(.249,.51,np.abs(f.y+.125*f.x+.047*sin(5*t)))
    f.data=ink(f.data,blur(f.data,f.h*.0058),dof)
    return f.print(.24,1.52,.83,187,.014)
