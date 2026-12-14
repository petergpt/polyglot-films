"""A water bear on a cushion of moss. All dimensions are in sensor heights."""
from optics import *

def floor(x):
    return .280+.016*np.sin(7*x+1.20)+.009*np.cos(22*x-.34)

def colony(f,front):
    # An extended static bed lives in world space, seen through a moving camera.
    w,h=f.w+int(.60*f.h)+4,f.h
    y0=int(h*(.714 if front else .538))
    yy=(np.arange(y0,h,dtype=F)[:,None]+.5)/h-.5
    xx=(np.arange(w,dtype=F)[None,:]+.5-f.w*.5)/h
    rng=rs(7512 if front else 816)
    mat=np.zeros((h-y0,w),F)
    depth=yy-floor(xx)
    if not front:
        mat=ss(-.008,.021,depth)
    c=list(tint((31,53,16),mat))
    # Each shoot has curved, lance-shaped leaves with a central rib.
    n=179 if front else 325
    for a,b,k,d,v,ang in rng.random((n,6)).tolist():
        x=(a-.5)*2.63+.24
        y=float(floor(x))+.15*b
        if front:y+=.133+.07*k
        L=.097+.104*d
        if front:L=.092+.065*d
        width=.014+.023*k
        theta=(ang-.5)*1.39
        dx,dy=sin(theta),-cos(theta)
        x0=max(0,int((x+min(L*dx,0)-width*1.51)*h+f.w*.5))
        x1=min(w,int((x+max(L*dx,0)+width*1.51)*h+f.w*.5+2))
        ya=max(y0,int((y+L*dy+.5-width*1.4)*h))
        yb=min(h,int((y+.5+width*1.4)*h))
        if x1<=x0 or yb<=ya:continue
        U=xx[:,x0:x1]-x;V=yy[ya-y0:yb-y0]-y
        s=(U*dx+V*dy)/L
        u=(U*dy-V*dx)/width+.24*np.sin(5*s+ang*3)
        W=np.maximum(.015,np.sin(sat(s)*pi))**.71*(.94+.064*np.sin(32*s+3*k))
        radial=np.abs(u)/W
        m=ss(1+.6/(h*width),1-.6/(h*width),radial)*ss(.0,.06,s)*ss(1.,.956,s)
        # Epidermal cells, an edge light and a buried stem.
        edge=pulse(radial,.94,.079)
        rib=gauss(u*7)*ss(.95,.32,s)
        grid=sq(np.cos(13*u+2*np.sin(13*s)))*sq(np.sin(49*s+4*u))
        lit=(.19+.38*v+.55*s)*(.74+.21*u+.36*edge+.31*rib-.212*grid)
        if front:lit*=.57
        color=ink((35,83,39),(128,166,49),k*.76+.24*s)
        q=np.s_[ya-y0:yb-y0,x0:x1]
        for layer,shade in zip(c,color):
            layer[q]+=m*(shade*lit-layer[q])
        mat[q]+=m*(1-mat[q])
    if not front:
        # Damp cushion directly beneath the walking surface.
        micro=noise(w,h-y0,312,63,145)-.5
        fine=noise(w,h-y0,914,216,315)-.5
        band=ss(-.006,.017,depth+.022*micro)*ss(.165,.048,depth)
        velvet=.56+micro*.42+.33*fine+.41*gauss((depth-.005)*18)
        for layer,shade in zip(c,(81,125,47)):
            layer+=band*(shade*velvet-layer)
        mat+=band*(1-mat)
    for i in range(93 if not front else 36):
        # Refracting beads of moisture suspended on the moss.
        x=rng.uniform(-.93,1.48); y=float(floor(x))+.026+rng.uniform(.00,.095)+.11*front
        r=rng.uniform(.003,.019)
        cx=int(x*h+f.w*.5)
        cy=int((y+.5)*h)
        near=max(0,cx-int(r*h*1.14+2));far=min(w,cx+int(r*h*1.14+2))
        hi=max(y0,cy-int(r*h*1.14+2));lo=min(h,cy+int(r*h*1.14+2))
        if near>=far or hi>=lo:continue
        u=(xx[:,near:far]-x)/r
        v=(yy[hi-y0:lo-y0]-y)/r
        rho=hypot(u,v)
        edge=ss(1.,.89,rho)
        light=gauss(hypot(u+.37,v+.43)*5)+.44*pulse(rho,.832,.1)
        q=np.s_[hi-y0:lo-y0,near:far]
        for layer,shade in zip(c,(192,240,182)):
            layer[q]+=edge*(-.54*layer[q]+light*shade)
    if not front:
        # The narrow walking surface is sharper than the leaves behind it.
        focus=ss(.303,.11,yy)
        mat=mix(mat,softblur(mat,h*.0043),focus)
        c=ink(c,blur(c,h*.0043),focus)
    if front:
        blur0=max(.5,h*.0064)
        mat=softblur(mat,blur0)
        c=blur(c,blur0)
    return y0,c,mat

def bed(f,camera,front):
    y,c,a=f.memo(('moss',front),lambda:colony(f,front))
    x=(camera*(1.35 if front else 1))*f.h
    k=int(x);q=x-k
    def sample(v):return mix(v[:,k:k+f.w],v[:,k+1:k+1+f.w],q)
    alpha=sample(a)
    for layer,p in zip(f.data,c):
        layer[y:]=layer[y:]*(1-alpha)+sample(p)

class Model:
    # A colour-coded depth surface. The envelope joins neighbouring soft
    # volumes, but preserves distinct surfaces at self-occlusion boundaries.
    def __init__(self,f,cx,cy):
        self.f=f
        self.cx=cx;self.cy=cy
        self.Z=np.full((f.h,f.w),-1,F)
        self.skin=np.zeros((f.h,f.w),np.uint8)
        self.UV=np.zeros((f.h,f.w,2),F)
    def oval(self,x,y,z,rx,ry,rz,angle=0,shear=0,soft=.014,mat=0,transport=None):
        ca,sa=abs(cos(angle)),abs(sin(angle))
        q=self.f.box(x+self.cx,y+self.cy,rx*ca+ry*sa+.002,ry*ca+rx*sa+.002)
        if not q:return
        u,v=turn(*self.f.xy(q,self.cx+x,self.cy+y),angle)
        p=1-sq(u/rx)-sq(v/ry)
        depth=z+rz*np.sqrt(sat(p))+shear*u
        dep=self.Z[q]
        vis=(p>0)&(depth>=dep)
        self.skin[q][vis]=mat
        if transport:
            m0=ss(-.007,.007,depth-dep)*(p>0)
            for layer,du in zip((self.UV[:,:,0],self.UV[:,:,1]),transport):
                layer[q]+=m0*(du-layer[q])
        if soft>0:
            depth=np.maximum(dep,depth)+sq(np.maximum(0,soft-np.abs(depth-dep)))*(.25/soft)
        np.maximum(dep,np.where(p>0,depth,-1),out=dep)
    def arm(self,base,middle,foot,r1,r2):
        ax,ay,az=base;bx,by,bz=middle;cx,cy,cz=foot
        for j in range(17):
            u=j/16;s=1-u
            x=ax*s*s+bx*2*s*u+cx*u*u
            y=ay*s*s+by*2*s*u+cy*u*u
            z=az*s*s+bz*2*s*u+cz*u*u
            R=mix(r1,r2,u)*(.963+.057*cos(6*pi*u))
            rest=-.095 if ax<-.30 else .062
            uv=(x-ax-rest*u, y-ay-.184*u)
            self.oval(x,y,z,.92*R,1.06*R,R,soft=.008,transport=uv)
    def claw(self,x,y,z,w,theta,front):
        # Paired, hooked terminal claws.
        for j in range(25):
            s=j/24
            t=theta+.31*(1-s)
            u=x+w*(.039*sin(s*1.72)+.002*s)*cos(t)
            v=y+.010+.027*(s**1.77)
            r=.0085-.00735*s
            self.oval(u,v,z+.018*s*sin(t)+.016*s,r,r*1.17,r,soft=.0014,mat=2)
    def mouth(self,x,y,z,p):
        # Tubular snout terminating in a soft annular lip.
        phi=.273-.367*p
        ca,sa=cos(phi),sin(phi)
        for j in range(5):
            u=j/4
            d=.089*u
            r=(.088-.034*u)*(.975+.012*sin(u*17))
            self.oval(x+d*ca,y+d*sa,z+.073*u,r*.742,r,r*.59,phi,-.43,soft=.005,transport=(0,-.061*p))
        x+=.101*ca;y+=.101*sa;z+=.125
        r=.037+.0051*p
        self.oval(x,y,z,r*.61,r,.008,phi,-1.02,soft=0,mat=3)
        for i in range(37):
            a=i*tau/37
            X=r*.712*cos(a)
            Y=r*sin(a)
            self.oval(x+ca*X-sa*Y,y+sa*X+ca*Y,z-r*.711*cos(a)+.002,.012,.012,.011,soft=.005,mat=1)
        for i in range(19):
            a=i*tau/19
            X=r*.433*cos(a);Y=r*.624*sin(a)
            self.oval(x+ca*X-sa*Y,y+sa*X+ca*Y,z-r*.441*cos(a)+.006,.0024,.0042,.004,angle=phi+a,soft=0,mat=5)
    def shade(self):
        f=self.f
        Z=self.Z
        mask=Z>-.75
        X=f.x-self.cx;Y=f.y-self.cy
        y,x=np.nonzero(mask)
        xx=X[0,x];yy=Y[y,0];zz=Z[mask]
        # Texture lives on the body, so its pores and wrinkles travel as the
        # animal walks. Combine two independent irregular projections.
        cuticle=f.memo('cuticle',lambda:(
            noise(1550,980,357,241,347),
            noise(1210,801,710,444,241),
            noise(929,641,82,56,624)))
        tx=xx-self.UV[:,:,0][mask]
        ty=yy-self.UV[:,:,1][mask]
        U=.5+.698*tx+.113*zz
        V=.5+.928*ty-.144*zz
        grain=warp(cuticle[0],1549*U,979*V)-.5
        micro=warp(cuticle[1],1209*U,800*V)-.5
        tissue=warp(cuticle[2],928*U,640*V)-.5
        fold=np.abs(frac((xx-.044*zz+.04*yy-.036*sq(yy)+.009*tissue+.082)/.164+.5)-.5)
        wrinkles=pulse(fold,.046,.038)+.55*pulse(fold,.116,.039)
        wrinkles*=ss(.11,-.002,yy)
        papilla=ss(.16,.44,grain)
        bump=.00125*papilla+.00077*grain+.00057*micro+.0016*tissue-.00394*wrinkles
        # Shorter, softer annular creases where the cuticle flexes.
        elbow=ss(.027,.153,ty)
        legfold=gauss(np.sin(112*ty+4*zz+.16*tissue)*3.1)*elbow
        bump-=.0016*legfold
        bump*=self.skin[mask]==0
        zz+=bump
        Z[mask]=zz
        # Surface normals and short occlusion probes under the legs, mouth
        # and tucked seams between flexible body segments.
        def offset(q,w):
            return Z[np.clip(y+round(q*f.h),0,f.h-1),np.clip(x+round(w*f.h),0,f.w-1)]-zz
        def grad(axis):
            a,b=(offset(f.pix,0),-offset(-f.pix,0)) if axis==1 else (offset(0,f.pix),-offset(0,-f.pix))
            return -f.h*np.where(np.abs(a-b)<.0026,.5*(a+b),np.where(np.abs(a)<np.abs(b),a,b))
        nx,ny=grad(0),grad(1)
        ao=0.
        for u,v in ((-.009,-.006),(.004,-.009),(-.017,.007),(.006,.017),(-.036,-.026),(-.029,.031)):
            dz=offset(u,v)
            ao+=ss(.004,.039,dz)
        # Wrinkles wrap over the relief, with a pebbled cuticle on top.
        fall=.152*zz+.009*np.sin(11*yy)
        ridges=.5+.5*np.cos(179*(xx+fall)+3*np.cos(18*yy+41*zz))
        o=np.sin(xx*166+1.7*np.cos(95*zz))*np.cos(163*yy+2*np.sin(97*xx))
        m=np.cos(514*xx+4*np.cos(107*yy+32*zz))*np.sin(404*yy+4*np.cos(113*xx+102*zz))
        q=np.cos(393*zz+3*np.sin(206*xx+135*yy))*np.sin(485*xx+257*yy)
        nx+=.128*o+.096*m+.087*q+.071*ridges
        ny+=.109*o-.089*q+.073*m
        nz=1/np.sqrt(1+nx*nx+ny*ny)
        nx*=nz;ny*=nz
        diff=sat((-.48*nx-.79*ny+.34*nz)*.67+.31)
        fill=ss(-.32,.18,zz)
        occ=1-.113*ao
        rim=(1-nz)**1.48*(.53+.53*diff)
        gloss=gauss((nx+.32)*4.06)*gauss((ny+.556)*4.97)
        light=(.27+.72*diff+.21*fill)*occ
        light*=.883+.048*micro+.104*tissue+.044*grain-.223*wrinkles-.079*legfold
        color=ink((115,58,38),(242,190,133),sat(.13+.79*diff+.22*o))
        surface=tint(color,light)
        surface=add(surface,tint((157,142,112),rim*.71+gloss*.43))
        layer=self.skin[mask]
        for shade,ch,ivory in zip(surface,(181,117,83),(237,196,129)):
            lip=layer==1
            shade[lip]=light[lip]*ch+rim[lip]*85
            claw=layer==2
            shade[claw]=(.41+.65*light[claw])*ivory
            teeth=layer==5
            shade[teeth]=(.26+.35*light[teeth])*ivory
            mouth=layer==3
            shade[mouth]=ch*.086
            eye=layer==4
            shade[eye]=18+diff[eye]*11+gloss[eye]*184
        a=softblur(mask.astype(F),.57)
        for p,t in zip(f.data,surface):
            tmp=np.zeros_like(Z)
            tmp[mask]=t
            p*=1-a
            p+=blur((tmp,),.57)[0]

def frame(f):
    t=f.t
    cycle=3.54*t
    stride=.163
    camera=.342*t
    walk=cycle*stride
    cx=-.157+walk-camera
    cy=-.014+.011*cos(cycle*tau)+.014*sin(5*t+.6)
    f.sky((4,20,23),(117,155,62),-.33,-.428,.85,rough=.263,drift=.29)
    f.dust(1382,456,(154,191,88),.43,(-.39,-.18),2.59)
    bed(f,camera,False)
    # Contact shadows below the body and each foot.
    shadow=gauss((f.x-cx)/.462)*gauss((f.y-.286)/.123)
    f.data=tint(f.data,1-.51*shadow)
    M=Model(f,cx,cy)
    rock=.009*sin(cycle*tau)
    look=ss(.38,.696,t)-.8*ss(.726,.963,t)
    # Plump, segmented body. The flexible skin creases at each junction.
    for i,(x,y,z,rx,ry,rz) in enumerate((
            (-.322,.017,-.036,.174,.160,.149),
            (-.168,-.008,-.012,.193,.191,.176),
            (.001,-.023,.014,.191,.197,.184),
            (.157,-.024,.035,.184,.182,.176),
            (.291,-.014,.042,.176,.168,.151))):
        xx=x+.008*sin(6*t+i)
        yy=y+rock*sin(i)
        if i==4:yy-=.031*look
        M.oval(xx,yy,z,rx,ry,rz,angle=.14*cos(i+cycle*3.1),shear=.091,soft=.019,transport=(xx-x,yy-y))
    for i,(x,phi) in enumerate(((-.324,.66),(-.146,.19),(.053,.748),(.223,.28))):
        for side in (-1,1):
            ahead=(.062 if i>0 else -.095)
            phase=phi+.5*(side<0)
            u=cycle+phase
            frac=u-m.floor(u)
            k=ss(.563,1,frac)
            lift=sin(pi*k)
            footWorld=-.157+x+(m.floor(u)-phase+.285+k)*stride+ahead+.034*(side<0)
            fx=footWorld-walk+.157
            fy=float(floor(footWorld))-cy-.039-.067*lift
            fz=side*.156+x*.115
            anchor=(x,.057+rock,side*.10+x*.115)
            mid=(x+.023+.034*lift,.143-.027*lift,side*.184+x*.115)
            M.arm(anchor,mid,(fx,fy,fz),.089,.037)
            M.oval(fx,fy+.012,fz,.033,.025,.035,soft=.006,transport=(fx-x-ahead,fy-.241))
            for j in (-1,0,1):
                M.claw(fx+j*.012,fy+.001,fz+.019,(1 if i>0 else -1),.56*j,side>0)
            b=f.box(fx+cx,fy+cy+.036,.105,.055)
            if b:
                dx,dy=f.xy(b,fx+cx,fy+cy+.036)
                shade=gauss(dx/.058)*gauss(dy/.017)*(.73-.58*lift)
                for p in f.data:p[b]*=1-shade
    M.mouth(.372,.009-.061*look,.115,look)
    M.oval(.349,-.071-.033*look,.185,.013,.010,.013,angle=-.2,soft=0,mat=4)
    M.shade()
    # Fine sheen from a light moving through the canopy above.
    ray=gauss((f.x+.613-.96*t+.39*f.y+.026*np.sin(f.y*11+t*4))*5.33)
    f.light(np.s_[:,:],(29,21,12),ray*ss(.294,-.11,f.y))
    bed(f,camera,True)
    f.dust(614,116,(159,211,129),.31,(-.477,.188),1.81)
    return f.print(.124,1.57,.73,206,.011)
