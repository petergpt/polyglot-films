"""False-colour fluorescence, reconstructed by counting moving emitters."""
from optics import *

class Detector:
    def __init__(self,film):
        self.f=film
        self.p=[]
        self.angle=-.205+.097*sin(film.t*5)
        self.origin=(.036*sin(film.t*4),.013*cos(6*film.t))
    def expose(self,x,y,z,e):
        # A shallow optical section. Nearby planes contribute as faint light.
        h=self.f.h
        a,b=turn(x,y,self.angle)
        a,b,c,v=np.broadcast_arrays(a+self.origin[0],b+self.origin[1],z,e)
        x=(a*h+self.f.w*.5).astype(np.int32)
        y=(b*h+h*.5).astype(np.int32)
        i=np.clip(x,0,self.f.w-1)+np.clip(y,0,h-1)*self.f.w
        eno=v*(.185+.815*gauss((c+.014)*7.7))
        eno[(x<0)|(y<0)|(x>=self.f.w)|(y>=h)]=0
        self.p.append((i.ravel(),eno.ravel()))
    def count(self,exposure,chem,r=.00125,spec=.42):
        h,w=self.f.h,self.f.w
        i=np.concatenate([p[0] for p in self.p])
        v=np.concatenate([p[1] for p in self.p])
        self.p.clear()
        light=np.bincount(i,v,minlength=w*h).astype(F).reshape(h,w)
        # Integrated photon yield in two optical scattering modes.
        x=light*(h/1080)**1.86*exposure
        sig=im8(255*(1-exp(-x)))
        peak=np.asarray(sig.filter(ImageFilter.GaussianBlur(max(.5,r*h))),dtype=F)/255
        wider=np.asarray(sig.filter(ImageFilter.GaussianBlur(h*.0082)),dtype=F)/255
        halo=np.asarray(sig.filter(ImageFilter.GaussianBlur(h*.033)),dtype=F)/255
        frag=(1-exp(-4.17*(peak+.26*wider+.108*halo)))
        self.f.light(np.s_[:,:],chem,frag)
        self.f.light(np.s_[:,:],(56,53,64),sq(frag)*peak*spec)

def seeds(f,tag,n,d=3):
    return f.memo(('uniform',tag),lambda:rs(tag).random((d,n),dtype=F))

def frame(f):
    t=f.t
    f.sky((0,2,11),(5,17,22),-.25,.06,.54,rough=.27)
    f.dust(127,869,(33,109,123),power=.48,scale=.69)
    # Adjacent cells lie a little deeper in the section.
    for i,(xx,yy,rr) in enumerate(((-.896,-.459,.30),(-1.036,.35,.29),(.88,.611,.356),(.971,-.467,.242))):
        x=xx+.028*sin(t*6+i)
        b=f.box(x,yy,rr*1.21)
        if not b:continue
        u,v=f.xy(b,x,yy)
        m=hypot(u,v)/rr+.026*np.sin(29*u+18*v+t*4)
        a=pulse(m,.94,.074)+.33*gauss(m)
        f.light(b,(2,41,48),a)
    D=Detector(f)
    sep=ss(.10,.715,t)
    pinch=ss(.33,.91,t)
    finishing=ss(.68,.947,t)
    g=.085*ss(.823,.995,t)
    W=.471+.164*sep+.013*sin(t*6)
    R=.413-.079*pinch+.011*sin(t*9)
    # The two halves use a shared neck until scission. Cross-sectional
    # area vanishes continuously at its narrowest point.
    def envelope(u):
        p=1-ss(.3,.846,t)
        z=np.sqrt(np.maximum(0,(1-u)*(p+u)))
        return R*z/(.5+.5*p)
    a,b,c,d=seeds(f,701,264000,4)
    u=np.abs(2*a-1)
    x=np.sign(2*a-1)*(g+u*W)
    theta=tau*b+.47*t+.24*np.sin(11*u+8*t)
    r=envelope(u)*(1-.13*c**4-.014*d+.009*np.cos(24*theta+29*x+8*t))
    r*=1+.018*np.cos(8*theta+21*x+t*5)+.009*np.sin(43*x+6*theta-t*4)
    D.expose(x,r*np.cos(theta),r*np.sin(theta),.61+.85*d)
    # Travelling vesicles in the two daughter volumes.
    a,b,c,d=seeds(f,370,36560,4)
    u=np.abs(2*a-1)
    x=np.sign(2*a-1)*(g+u*W)
    theta=tau*b+.816*t+.625*np.sin(u*8+5*t)
    r=envelope(u)*np.sqrt(c)
    D.expose(x,r*np.cos(theta),r*np.sin(theta),.23+2.39*d**5)
    # Small looped organelles turning in the peripheral cytoplasm.
    a,b,c,d=seeds(f,1077,131,4)
    u=np.abs(2*a-1)
    q=tau*d+t*2
    xx=np.sign(2*a-1)*(g+u*W)
    rr=envelope(u)*(.74+.13*b)
    yy,zz=rr*np.cos(q),rr*np.sin(q)
    arc=np.linspace(0,tau,67,dtype=F)[None,:]
    eq=arc+q[:,None]
    D.expose(xx[:,None]+.011*np.cos(eq),yy[:,None]+.006*np.sin(eq),zz[:,None]+.012*np.sin(eq),1.2)
    D.count(.625,(4,161,134),.00104)
    # Chromatids separate along spindle fibres. Projected overlap changes
    # naturally as the two-fan bundle turns through the focal plane.
    q=rs(195)
    positions=[]
    for side in (-1,1):
        pole=side*(.303+.224*sep-.044*finishing+g)
        for j in range(27):
            ph=j*2.39996
            th=ph+.43*t+side*.32*sep
            r=.238*sqrt((j+.35)/27)*(1-.36*sep)
            x=side*(.025+.312*sep+g+.034*sin(ph+6*t)+.097*sin(ph*6+.24)*finishing)
            y=r*cos(th)
            z=r*sin(th)
            positions.append((side,j,ph,x,y,z))
            # Bundles are slightly distinct paths even when their ends coincide.
            s=np.linspace(0,1,352,dtype=F)[None,:]
            m=np.asarray(q.uniform(-1,1,(3,9,1)),dtype=F)
            bow=np.sin(pi*s)
            tx=mix(pole,x,s)+m[0]*.015*bow
            ty=y*s+bow*(.052*cos(th)+.017*m[1])+.003*np.sin(s*19+m[2]*8+t*13)
            tz=z*s+bow*(.071*sin(th)+.047*m[2])
            D.expose(tx,ty,tz,(.88-.88*finishing)*(.77+.48*np.cos(18*s-15*t+ph)**4))
        # Radial, star-like asters at the poles, flickering from tip to root.
        phase=q.random((138,1),dtype=F)*tau
        length=.05+.103*q.random((138,1),dtype=F)
        s=np.linspace(0,1,124,dtype=F)[None,:]
        sx=pole+length*s*np.cos(phase+.14*sin(8*t))
        sy=length*s*np.sin(phase+.14*sin(8*t))+.006*np.sin(s*9+phase*3+t*11)*s
        sz=s*length*q.uniform(-1,1,(138,1)).astype(F)
        D.expose(sx,sy,sz,ss(.99,.16,s)*(.8-.80*finishing))
    D.count(.55,(42,88,208),.00104,.9)
    # A thin equatorial ring travels inward with the constriction.
    a,b,c=seeds(f,877,11260)
    radius=envelope(0.)*(.96+.06*c)
    D.expose((a-.5)*.025,np.sin(tau*b)*radius,np.cos(tau*b)*radius,.72*pinch*(1-ss(.788,.853,t)))
    # Rebuild two nuclear envelopes, softly mottled and offset from the poles.
    a,b,c=seeds(f,214,68109)
    for side in (-1,1):
        rad=.151+.042*finishing-.017*c**3
        z=1-2*a
        xy=rad*np.sqrt(1-z*z)
        D.expose(side*(g+.346)+xy*np.cos(tau*b+t*.47),xy*np.sin(tau*b+t*.47),rad*z,.92*finishing)
    D.count(.49,(177,105,6),.00116)
    # Granules of condensed chromatin move on short, curved rods.
    for side,j,ph,x,y,z in positions:
        n=2316
        a,b,c=q.normal(size=(3,n)).astype(F)*.0038
        p=q.uniform(-1,1,n).astype(F)
        angle=ph+t*.53+side*(.36+finishing*.94)
        length=.040+.017*sin(ph*3)
        u=p*length
        bend=.045*(p*p-.34)*(.40+sep)
        curl=.006*np.cos(p*14+ph+2*t)
        k=cos(angle)*u+curl
        # Pack the two new nuclei inside their reformed envelopes.
        centre=side*(g+.346)
        left=x-side*bend+a+finishing*k*.65-centre
        up=y+u*sin(angle)+b
        away=z+k+c
        rad=np.sqrt(left*left+up*up+away*away)
        pack=1-finishing*np.maximum(0,1-.162/(.000001+rad))
        D.expose(centre+left*pack,up*pack,away*pack,.94)
    D.count(.42,(243,17,82),.00117,.87)
    f.dust(562,172,(156,21,83),.32,(-.33,.13),.75)
    return f.print(.34,1.22,.54,193,.012)
