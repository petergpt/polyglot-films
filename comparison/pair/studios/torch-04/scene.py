"""SWELL · six seconds in the lee of a late afternoon breaker.

A camera-ray fan of breaking wave profiles. Distances and displacements are
in metres. All procedural optics, geometry and particle work run on the CPU.
"""
import math
import torch
from torch import sin,cos,exp,stack,cat
from torch.nn import functional as F

PI=math.pi

def sat(q):
    return q.clamp(0,1)

def ease(l,r,x):
    f=sat((x-l)/(r-l))
    return f*f*(3-2*f)

def mix(a,b,f):
    return a+(b-a)*f

def grad(f,d=1):
    return torch.roll(f,-1,d)-torch.roll(f,1,d)

def unit(x,y,z):
    k=(x*x+y*y+z*z+1.e-18).rsqrt()
    return x*k,y*k,z*k

def rgb(x,y,z):
    return torch.tensor((x,y,z),dtype=torch.float32)

def c(q):
    return q.unsqueeze(-1)

def build(width,height,final):
    W,H=width,height
    A=W/H
    f=1.145
    k=A/f
    SX,SY=.853,.407
    rng=torch.Generator().manual_seed(472319)
    atlas=torch.randn(1,1,512,512,generator=rng)
    def n(x,y,smooth=False):
        # Independent, spatially continuous mirrored noise. One station
        # separation in either texture direction is one lattice period.
        x,y=torch.broadcast_tensors(x,y)
        uv=stack((x,y),-1).reshape(1,-1,1,2)
        return F.grid_sample(atlas,uv*(2/511.),mode='bicubic' if smooth else 'bilinear',
                 padding_mode='reflection',align_corners=True).view(x.shape)
    def make_film():
        # Soap-like membranes left behind as the smaller waves overturn.
        # Two nearest air cells define the skein of thin films between them.
        N=960
        axis=torch.arange(N,dtype=torch.float32)/9.5
        u=axis[:,None]+.10*n(axis[:,None]*1.9,axis[None,:]*1.77)
        v=axis[None,:]+.10*n(axis[:,None]*2.36,axis[None,:]*2.19)
        ix=u.floor().long()+2
        iy=v.floor().long()+2
        seeds=torch.rand((2,106,106),generator=rng)
        nearest=torch.full_like(u,10.)
        second=nearest
        for a in (-1,0,1):
            for b in (-1,0,1):
                tx=(ix+a-2)+seeds[0,ix+a,iy+b]-u
                ty=(iy+b-2)+seeds[1,ix+a,iy+b]-v
                r=tx*tx+ty*ty
                second=torch.minimum(second,torch.maximum(nearest,r))
                nearest=torch.minimum(nearest,r)
        return ease(.30,.012,second-nearest).view(1,1,N,N)
    foamnet=make_film()
    def cells(u,v):
        grid=stack((u,v),-1)
        return F.grid_sample(foamnet,grid[None]*.27,padding_mode='reflection',align_corners=True)[0,0]
    def range01(count):
        return torch.linspace(0.,1.,count).view(1,-1)
    nsea=max(476,int(W*.68))
    nwall=max(360,int(W*.56))
    nlip=max(250,int(W*.35))
    s0=range01(nsea)[:,:-1]
    s1=range01(nwall)
    s2=range01(nlip)
    s3=range01(224)[:,1:]
    rows=(torch.arange(H).float()[None,:]+.5)/H
    xs=(torch.arange(W).float()[:,None]+.5)/W
    def draw(t):
        # A buoyant eye, pitching over a small foreground wave.
        eye=.57+.061*math.sin(t*2.82+.52)+.032*math.sin(t*4.21)+.10*math.sin(t*1.28)
        roll=.009*math.sin(t*2.22+.75)+.004*math.sin(t*3.0)
        horizon=.631+.015*math.cos(t*1.57+.3)+.007*math.sin(t*3.17)
        swing=.012*math.sin(.8*t)+.003*math.sin(2.6*t)
        sx=SX+swing
        sy=SY+horizon-.631+roll*(sx-.5)
        sun=unit(torch.tensor((sx-.5)*k),torch.tensor((.631-SY)/f),torch.tensor(1.))
        # The first section to overturn is inside the picture. Its broad
        # right shoulder unzips much farther than the short left return.
        foot=.177
        def travel(q):
            offset=q-foot
            r=((offset*offset+.00044).sqrt()-.020976)
            delay=2.43*r+1.83*r*r+.31*(1.-exp(-14.*r))
            return mix(.24*ease(.00,.145,-offset),delay,ease(-.001,.035,offset))
        def pointphase(q,clock):
            return .026*sin(27*q+clock*1.2)+.009*sin(68*q-clock*2)
        def stations(x,clock,reflected=False):
            # Offshore undulations propagate down the crest; each cross
            # section steepens, pitches and collapses at its own time.
            q=x-swing
            run=travel(q)
            if reflected:
                run=mix((1.97*q+2.47*q*q)*.81,run,min(1.,max(0.,(clock-.08)/2.9)))
            else:
                run=mix((1.97*q+2.47*q*q)*.81,run,ease(.0,2.92,clock+q*0.))
            p=clock-run+pointphase(q,clock)
            B=9.95-.385*clock+3.8*q/(1.34-q)+4.34*ease(.60,1.14,q)
            pitch=ease(-1.35,1.62,p)
            lift=ease(-2.84,.16,p)
            E=lift*(.98+.03*sin(12*q+1.6*clock)+.018*sin(q*23-clock*1.85))
            h=.09+E*(3.08+1.16*ease(-.44,2.31,p))*(1-.91*ease(3.29,4.56,clock-1.83*q-1.95*q*q))
            z0=B*(.48+.03*sin(q*9-.42*clock))
            y0=-.39*lift*(1-.9*ease(3.91,5.18,p))
            zb=B+.56*pitch
            zc=zb+(1-pitch)*1.18-2.35*pitch
            progress=sat((p-.42)/3.30)
            beak=exp(-((q-foot)/.083)**2)
            # The first arc pitches rapidly. The keel then dives into
            # the trough, leaving the shoulder still cantilevered aloft.
            throw=(.056*beak+.188*ease(.264,.10,q)-.078)*ease(.58,1.91,p)*ease(3.44,2.25,p)
            drop=sat(progress**1.19+throw-.068*ease(2.1,3.02,p)*ease(3.71,3.26,p))
            tip=ease(.40,2.92,p)
            zn=zc-(1.56*tip+.10)*(1-.72*ease(3.15,4.52,p))
            yn=mix(h,y0+.03,drop)
            return p,lift,pitch,z0,y0,zb,h,zc,yn,zn
        # Oblique axis of the bore. The interior from floor to ceiling
        # bends around it as the wave pitches forward.
        age=max(0.,t-1.88)
        boreX=.256+swing+.038*age+.0237*age*age
        boreY=.531+.018*age+horizon-.631
        rolltime=min(1.,max(0.,(t-.66)/1.27))
        rolltime=rolltime*rolltime*(3.-2.*rolltime)
        def bore(x,yr):
            xx=(x-boreX)*A*.774
            yy=(yr-(horizon+roll*(x-.5)-boreY))*1.08-.171*xx+.29*xx*xx
            r=(xx**2+yy**2+.0005).sqrt()
            return xx/r,yy/r,r
        def chop(X,Z):
            # A crossing sea. Sharpen high crests and add the shorter waves
            # on the windward faces, each at a different phase velocity.
            u=Z+.08*sin(4.8*X+2.1*Z+1.01*t)+.045*sin(5.1*Z-2.4*X-3*t)
            a=.053*sin(3.1*u+1.48*X+4.95*t)+.035*sin(4.46*u-3.5*X+5.40*t+.9)
            a=a+.024*sin(6.5*u+1.6*X+6.8*t+.9)+.014*sin(10.4*u-2.92*X+8.76*t)
            a=a+.021*n(X*.96+31.1,Z*2.3+t*1.9,True)
            b=n(3.25*X-1.64*Z+2.,7.25*u+1.8*X+t*3.60,True)
            b=b+.48*n(6.1*X+4.24*Z-.87*t,15.7*u+t*5.1,True)
            return a+a.square()*2.8+b*(.011+a*.04)
        def sky(x,y):
            d=((sx-x)*A)**2+(sy-y)**2
            alt=(horizon+roll*(x-.5)-y).clamp(0.,.9)
            zenith=rgb(.019,.106,.318)
            rim=rgb(1.03,.493,.227)
            light=mix(rim,zenith,c(ease(.0,.63,alt)**.62))
            glow=exp(-4.0*d)
            light=light*(1-.13*c(glow))+rgb(1.,.476,.113)*c(.66*glow+.91*exp(-31*d))
            # Layered high cirrus behind a sun at low elevation
            U=(x-.58)*4.8/(.84+alt)+.024*t
            V=3.3/(.82+alt)-.033*t
            a=n(U+11,V+24,True)
            b=n(2.3*U-.7*V,6.6*V+1.04*U,True)
            h=n(6.7*U-3*V,17*V+3*U)
            q=n(13*U+7*V,46*V-4*U)
            tail=n(29*U-11*V,127*V+5*U)
            density=ease(-.26,1.44,a+.58*b+.31*h+.16*q+.089*tail)
            cloudbase=rgb(.956,.641,.474)+c(glow)*rgb(.81,.42,.127)
            # Multiple layers of filamentary high cloud, lit from below.
            shadow=ease(.48,1.77,a+.52*b-.15*h+.06*q)*ease(.16,.61,alt)
            cloudbase=cloudbase*(1-.46*c(shadow))
            density=density*ease(.02,.24,alt)
            light=mix(light,cloudbase,c(density*.72))
            bank=ease(.71,1.69,n(5*U+2.4*V,27*V+5.8*U)+.41*q+.26*tail)
            light=mix(light,rgb(1.16,.829,.52),c(bank*ease(.12,.41,alt)*.058))
            light=light+rgb(1.,.419,.107)*c(.00247/(d+.00084)+.76*exp(-110*d))
            light=light+rgb(1.,.87,.53)*c(14*ease(.0265,.024,d.sqrt()))
            return light
        def mesh(x,yr,Z,Y,U):
            # Restrict each pixel to its first encounter with this sheet.
            # Cummax builds the visible horizon of a nonmonotonic profile.
            ang=f*(Y-eye)/Z
            env=torch.cummax(ang,1).values
            j=torch.searchsorted(env,yr).clamp(1,Z.size(1)-1)
            def sample(M):
                a=torch.gather(M,1,j-1)
                b=torch.gather(M,1,j)
                return a,b
            a,b=sample(ang)
            v=sat((yr-a)/(b-a).clamp(min=1.e-8))
            def at(M):
                a,b=sample(M)
                return mix(a,b,v)
            Zpix=at(Z)
            Upix=at(U.expand_as(Z))
            # Geometric tangent plane from adjacent angular stations.
            dy,dz=grad(Y),grad(Z)
            dx=2*k/W*Z
            nx=(dy*grad(Z,0)-dz*grad(Y,0))
            ny=dz*dx
            nz=-nx*(x-.5)*k-dy*dx
            a,b,d=unit(nx,ny,nz)
            return Zpix,Upix,at(a),at(b),at(d),yr<=env[:,-1:],env[:,-1:]
        def surface(x,yr):
            p,lift,pitch,z0,y0,zb,top,zc,yn,zn=stations(x,t)
            ax=(x-.5)*k
            # Shoaling sea in front; trough, vertical wall, overhang.
            Z=.81+(z0-.81)*s0
            Y=y0*ease(.0,1.,s0)+chop(ax*Z,Z)
            e1=PI*.5*torch.minimum(2*s1,torch.ones_like(s1))
            e2=PI*.5*(2*s1-1).clamp(min=0)
            Zb=z0+(zb-z0)*sin(e1)+(zc-zb)*(1-cos(e2))
            Yb=mix(y0,top,.5-.5*cos(e1)+.5*sin(e2))
            # A second train of smaller gravity waves and wind corrugation
            # remains on the moving wall as the larger wave steepens.
            xb=Zb*ax
            bx=(x-swing)*15.+.52*sin(5*s1-t*.8)+.66*t
            by=s1*8.25-1.22*t
            cross=n(bx*1.16,by*.87,True)*.069+n(bx*4.1,by*2.7,True)*.022
            cross=cross+.008*n(9.4*bx,7.67*by)
            tr=ease(0,.23,s1)*lift
            Yb=Yb+chop(xb,Zb)*(1-tr*.92)+cross*tr*(.50+.5*cos(2*PI*s1))
            Zb=Zb-cross*tr*sin(PI*s1)
            # The pitched side runs into a deep vault behind the falling
            # edge. Cross sections converge at the far end of the barrel.
            if rolltime>0.:
                direction=f*(Yb-eye)/Zb
                ux,uy,r=bore(x,direction)
                bend=rolltime*ease(.09,.34,s1)*ease(.96,.70,s1)*ease(.62,.29,r)*(.62+.22*ux+.17*uy)
                axis=(2.24/(r*r+.016).sqrt()).clamp(5.,18.)
                axis=axis+.015*n(r*38.2+1.11*t,uy*2.4+ux*1.36,True)
                Zb=mix(Zb,torch.maximum(axis,zn+.11+1.06*s1),bend)
                Yb=eye+Zb*direction/f
            # Receding swell after the far shoulder.
            Zf=zc+64*s3*(1+1.4*s3)
            Yf=top*exp(-(Zf-zc)*.22)+.13*sin(Zf*1.34+ax*Zf*1.08+3*t)+.083*n(ax*Zf*.96,Zf+t)
            Z=cat((Z,Zb,Zf),1)
            Y=cat((Y,Yb,Yf),1)
            U=cat((s0-1,s1,-s3),1)
            z,u,a,b,d,sea,crest=mesh(x,yr,Z,Y,U)
            # The returning sheet, rolling from below the nose to the ridge.
            s=s2
            cut=ease(.40,1.40,p)
            lipx=(x-swing)*16.+.6*t
            v=s*3.7+.84*t
            fray=.030*n(lipx*2.8,v,True)+.016*n(lipx*9.1,v*2)+.009*n(lipx*27,v*5)
            fray=(fray+.052*n(lipx*.8,v*.8,True))*cut
            Zn=zn+(zc-zn)*s**2.8-(.15+.72*cut)*sin(PI*s)+fray
            # Start the overturn exactly on the existing silhouette; fade
            # in its corrugations continuously as the two sheets separate.
            apex=mix(crest/f,(top-eye+.098)/zc,cut)
            low=(yn-eye)/zn
            a0=apex-(apex-low).clamp(min=.008)*cut
            Yn=eye+Zn*(a0+(apex-a0)*(.5-.5*cos(PI*s)))+fray*(1.0+.48*cos(PI*s))
            zl,ul,al,bl,dl,visible,ct=mesh(x,yr,Zn,Yn,s)
            lip=(yr>=f*(Yn[:,:1]-eye)/Zn[:,:1]) & (cut>0) & visible & ((zl<z)|~sea)
            def choose(q,r):
                return torch.where(lip,r,q)
            return (choose(z,zl),choose(u,ul),choose(a,al),choose(b,bl),choose(d,dl),
                    lip,sea|lip,torch.maximum(crest,torch.where(cut>0,ct,crest)))
        def shade(x,yr,surf):
            z,u,nx,ny,nz,lip,sea,crest=surf
            p,wet,steep,z0,y0,zb,top,zc,yn,zn=stations(x,t)
            X=z*(x-.5)*k
            Y=z*yr/f+eye
            dx,dy,dz=unit((x-.5)*k,yr/f,torch.ones_like(z))
            depth=ease(0.,.34,u)*wet
            face=u.clamp(0.,1.)*wet
            height=sat((Y-y0)/(top-y0).clamp(min=.1))
            # Smaller capillaries are normal perturbations. Advect the two
            # coordinates separately on the rising and falling sheets.
            # Lagrangian texture coordinates on the turning front. Water
            # moves up the face, crosses the ridge, then runs down the veil.
            ua=torch.where(lip,1+.48*(1-u),u)
            a=(x-swing)*15.3+.48*sin(4*ua-.55*t)+.29*t
            b=ua*7.6-1.64*t
            a=torch.where(u>=0,a, X+1.7)
            b=torch.where(u>=0,b, z+t*.33)
            a=a+.092*n(a,b,True)+.036*n(a*3.22,b*1.86,True)
            b=b+.154*n(1.6*a,b*1.4,True)+.033*n(3.8*a,b*4.0)
            v=n(a*2.84,b*1.25,True)
            g=n(a*10.3,b*2.4,True)
            ripple=n(a*21.3+b*2.7,b*11.9)
            cap=n(72*a,41*b+16*a)
            wavelet=n(a*10.+3*b,35*b+6.*a)
            ox=.067*n(17.2*a-2.6*b,31.4*b)+.047*n(48*a+26*b,60*b)
            oy=.063*wavelet+.031*cap
            # Laminar folds wrap the upper lip and continue around the
            # bright shoulder to the right. Angular advection carries the
            # entrained bubbles across the arch and down the free edge.
            ux,uy,r=bore(x,yr)
            bank=ease(-.14,.52,ux+.56*uy)*ease(-.79,-.08,uy)
            vaulted=ease(.64,.38,r)*rolltime*ease(.014,.29,u+.34*lip)
            curve=ease(.046,.19,r)*vaulted*torch.where(lip,.837,.04+.532*bank)
            phase=1.13*t
            cu=ux*math.cos(phase)+uy*math.sin(phase)
            cv=uy*math.cos(phase)-ux*math.sin(phase)
            radius=r+.012*n(2.16*cu+3*r,3.7*cv+.75*t,True)+.005*n(8.79*cu,6.63*cv+2.21*r)+.0027*n(21.3*cu+7*r,18.3*cv)
            ray=radius*10.6+.32*sin(3*ux-1.38*t)
            fold=.72*n(ray*2.2+.44*cu,5.21*cv+2*cu,True)+.46*n(ray*3.1+cv,5.79*cu,True)
            line=.78*n(ray*6.+2.32*cv,3.89*cu+1.4*cv)+.59*n(ray*8.46+3*cu,6.23*cv+2.89*cu)
            hair=n(ray*19.2+3*cv,11*cu+4*cv)
            vein=n(ray*37.1+2.36*cu,8.61*cv-9.8*cu)
            v=mix(v,fold,curve*.95)
            g=mix(g,line,curve*.89)
            ripple=mix(ripple,hair,curve*.88)
            wavelet=mix(wavelet,vein,curve*.83)
            # Very short wavelets dimple the near, smoother facets.
            wind=n(83.2*X+34.7*z-1.1*t,96.53*z-17*X+t*12.1)*ease(7.,2.,z)*(~lip)
            ox=ox+.086*g*depth+.015*wind
            oy=oy+.072*ripple*depth+.022*wind
            nx,ny,nz=unit(nx+ox,ny+oy*depth,nz+oy*(1-depth))
            ndv=sat(-(nx*dx+ny*dy+nz*dz))
            rx,ry,rz=dx+2*ndv*nx,dy+2*ndv*ny,dz+2*ndv*nz
            # Shade both the hollow and its mirrored image on the trough.
            s=ease(.09,1.51,p)*ease(4.83,3.92,p)
            inner=depth*(~lip)
            inside=s*inner*ease(.08,.45,u)*ease(1.07,.68,u)
            contrast=(.94+.172*v+.134*g+.085*ripple+.06*cap).clamp(.24,1.80)
            light=ease(-.16,1.01,(x-swing)+.26*height+.028*v+.021*g)
            jade=height**1.68*depth*(.36+1.18*light)*contrast
            # Long raking, reflected corrugations as the underside turns
            # into shadow. Their curvature follows the rolled normal field.
            ruffle=.61*wavelet+.37*n(a*5.,b*16.+.27*v)+.22*cap
            gleam=ease(.46,1.65,ruffle+.39*v+.18*g)
            thin=sat(.7*ndv+.25*nx-.5*ny+.31+.075*g)
            base=rgb(.003,.014,.032)+c(light*.48)*rgb(.003,.083,.128)
            base=base+c(jade*(.41+.72*thin))*rgb(.034,.678,.312)
            base=base*c((1-.956*inside)*(.76+.27*contrast))
            # Internal reflection turns the underside of the arch deep blue.
            base=base+rgb(.0,.008,.025)*c(inside)
            base=base+rgb(.013,.145,.152)*c(gleam*height*(.18+.72*thin))
            # Single scattering through the thinner projecting lip.
            glow=.24+light
            scatter=(.72+.21*v+.128*g+.071*ripple+.066*cap).clamp(.12,1.62)
            curtain=rgb(.002,.041,.057)+c(glow*scatter*(.62+.46*height)*(.46+.64*thin))*rgb(.046,.60,.312)
            base=torch.where(c(lip),curtain,base)
            # Internal reflection creates a dark concave underside between
            # the sunlit back of the wave and the aerated leading edge.
            return_arc=vaulted*lip*ease(.551,.085,u)
            base=base*c(1-return_arc*.91)+rgb(.001,.019,.032)*c(return_arc)
            # Environment illumination, occluded by the shoulder of the wave.
            R=(.5+rx/(rz.clamp(min=.12)*k))
            pp,lw,pw,zg,yg,bg,hg,cg,_,_=stations(R.clamp(-.24,1.1),t,True)
            receiver=(cg-z)/rz.clamp(min=.05)
            shy=ease(-.33,.48,ry*receiver+Y-hg)
            vis=1.-(1.-shy)*ease(.03,.27,rz)*ease(.02,1.36,cg-z)
            vis=vis*ease(-.096,.135,ry)
            vis=vis*(1.-inside*.95)*(.97-.65*inner*ease(.72,.18,u)*steep)*(1-.98*vaulted*(~lip))
            gold=exp(-3.35*((rx-sun[0])**2+(ry-sun[1])**2+(rz-sun[2])**2))
            mirror=mix(rgb(1.21,.87,.59),rgb(.073,.25,.50),c(ease(0,.69,ry)**.67))
            mirror=mirror+rgb(1.,.54,.15)*c(gold)
            mirror=mix(rgb(.003,.038,.053)+c(light)*rgb(.018,.185,.152),mirror,c(vis))
            Fw=.031+.969*(1-ndv)**4.4
            out=mix(base,mirror,c(Fw))
            # Solar glitter path. Finite angular sun and a hierarchy of
            # subpixel slopes, gentle glints on the less resolved swell.
            hdot=(rx-sun[0])**2+(ry-sun[1])**2+(rz-sun[2])**2
            spec=79*exp(-710*hdot)+6.5*exp(-81*hdot)+.35*exp(-12*hdot)
            out=out+rgb(1.,.72,.39)*c(vis*spec*(Fw+.028)*(1-.39*lip))
            # Directional transmission deeper into the tunnel. Short
            # highlights reveal a curling interface in front of the hollow.
            floor=vaulted*(~lip)
            occlusion=ease(.35,.088,radius)
            out=out*c(1-.84*floor*occlusion)
            out=out+c(floor*occlusion*(.46+.13*v+.16*g))*rgb(.003,.030,.054)
            edge=ease(.116,.335,radius)*ease(.57,.316,radius)*bank
            barrellight=(.38+.43*ux+.16*uy).clamp(.15,1.)
            rippled=(.65+.16*fold+.17*line+.15*hair+.11*g+.092*vein).clamp(.07,1.55)
            out=out+c(floor*edge*barrellight*rippled)*rgb(.012,.161,.127)
            streak=ease(.42,1.34,vein*.50+hair*.74+.34*line)
            out=out+c(edge*curve*streak*(.49+.37*ux))*rgb(.074,.128,.115)
            out=out*c(1-.36*return_arc)+c(return_arc)*rgb(.002,.007,.012)
            # White cap, tiny air entrainment streaks and filaments.
            crestfoam=ease(.76,1.04,face+.057*v+.052*g+.035*ripple+.025*cap)
            foam=sat((crestfoam*.56+ease(.26,-.016,u+.07*v+.06*g+.035*cap)*lip)*(.33+.62*steep))
            foam=foam*sat(.71+.21*v+.21*g+.19*ripple+.21*cap)
            out=mix(out,rgb(.49,.71,.85)+c(light)*rgb(.93,.46,.18),c(foam))
            # Drifting lace and strings of air bubbles are pulled up the
            # wave and unspool on the other side with the falling sheet.
            au=a+.095*v+.047*g
            av=b+.083*v+.046*wavelet
            af=n(1.78*au+.92*av,2.87*av-.48*au,True)
            bf=n(4.8*au-.8*av,7.32*av+1.6*au)
            cf=n(24.*au+av,19.5*av)
            wetface=ease(.04,.45,u)
            membrane=cells(au,av*.94)
            micro=cells(au*2.62+av*.6,av*2.63-au*.74)
            web=sat(.67*membrane+.43*micro+.14*ripple)
            clump=ease(.57,1.38,.64*af+.38*bf+.31*cf+.089*cap)
            spraymask=clump*(.69*web+.16+.15*sat(bf+.36*cf))
            tide=sat((spraymask+.035*web*sat(af+.45))*(.28+.41*wetface+.19*lip+.25*light))
            out=mix(out,rgb(.31,.48,.58)+c(light)*rgb(.46,.32,.21),c(tide*(1-.90*inside)*(.32+.30*depth+.29*lip)))
            glaze=(1.-ndv)**2*gleam*.31
            out=out+c(glaze*(1-inside))*rgb(.31,.431,.47)
            haze=1-exp(-.004*(z-4).clamp(min=0))
            out=mix(out,rgb(.32,.49,.72)+c(gold)*rgb(.64,.17,.01),c(haze*.59))
            # Forward scattering where the sun passes the wave.
            dsq=((x-sx)*A)**2+(yr-horizon+sy)**2
            out=out+rgb(1.,.427,.112)*c(.37*exp(-26*dsq)+.038*exp(-5.3*dsq))
            return out
        frame=torch.zeros((W,H,3),dtype=torch.float32)
        buffer=torch.empty((W,H),dtype=torch.float32)
        for a in range(0,W,256):
            b=min(a+256,W)
            x=(torch.arange(a-1,b+1).float()[:,None]+.5)/W
            hr=horizon+roll*(x-.5)
            yr=(hr-rows).contiguous()
            surf=surface(x,yr)
            buffer[a:b]=torch.where(surf[6],surf[0],512.)[1:-1]
            # Shade just the overlapping vertical extents in this tile.
            low=int(surf[6].any(dim=0).long().argmax())
            high=H-int((~surf[6]).any(dim=0).flip(0).long().argmax())
            facing=tuple(m[:,low:] for m in surf[:7])+(surf[7],)
            ocean=shade(x,yr[:,low:],facing)
            frame[a:b,low:]=ocean[1:-1]
            if high:
                skybg=sky(x,rows[:,:high])[1:-1]
                frame[a:b,:high]=torch.where(c(surf[6][1:-1,:high]),frame[a:b,:high],skybg)
        def blur1(img,size,passes=1):
            if size<=1:return img
            u=img.view(1,1,*img.shape)
            for _ in range(passes):
                u=F.avg_pool2d(u,(size,1),1,(size//2,0),count_include_pad=False)
                u=F.avg_pool2d(u,(1,size),1,(0,size//2),count_include_pad=False)
            return u[0,0]
        def splat(x,y,z,mass):
            # Sub-pixel cloud-in-cell integration of the droplet optical mass.
            px=(x*W-.5).flatten().clamp(0,W-1.01)
            py=(y*H-.5).flatten().clamp(0,H-1.01)
            i=px.long()
            j=py.long()
            index=i*H+j
            fx=px-i
            fy=py-j
            depth=buffer.flatten().gather(0,index)
            mass=mass.flatten()*ease(-.12,.085,depth-z.flatten()+.093)
            mass=mass*((px>0)&(py>0)&(px<W-1.02)&(py<H-1.02))
            dst=torch.zeros(W*H)
            for off,wm in ((0,(1-fx)*(1-fy)),(1,(1-fx)*fy),(H,fx*(1-fy)),(H+1,fx*fy)):
                dst.scatter_add_(0,index+off,mass*wm)
            return dst.view(W,H)
        rr=torch.Generator().manual_seed(81209)
        def spray(lip):
            # Each packet leaves a short, ragged trail. The source follows
            # the wave at its own emission time, independently of the camera.
            count=2550 if lip else 4800
            count=int(count*min(1.,.44+W/3400))
            np=max(44,int(.057*W))
            def norm():
                return torch.randn((count,1),generator=rr)
            def rnd():
                return torch.rand((count,1),generator=rr)
            def scatter():
                return torch.randn((count,np),generator=rr)
            lifetime=.43 if lip else 1.24
            q=rnd()*1.22-.10
            timespan=.025 if lip else .085
            age=(t+lifetime*rnd()+timespan*scatter())%lifetime
            born=t-age
            q=q+.00044*scatter()+.003*norm()*age
            q=q+swing
            phase,lift,pitch,_,_,_,h,zc,yn,zn=stations(q,born)
            vigor=n((q-swing)*21.3+born*1.45,born*2.4+3.3,True)
            gust=n((q-swing)*8.24+born*.58,born*1.6+10.,True)
            strength=(.69+.34*vigor+.18*gust).clamp(.01,1.65)
            if not lip:
                # Offshore wind pulls fine, slow droplets up and over the back.
                vy=3.04+.37*vigor+.29*gust+.33*norm()+.11*scatter()
                z=zc+.0+age*(1.18+.72*norm()+.48*scatter())+.071*scatter()
                vx=-3.77-.52*gust+.41*norm()+.091*scatter()
                x=q+age*(vx-.94*age)/(k*z)
                y=h+.018*scatter()+age*(vy-4.61*age)+.032*pitch
                alpha=lift*(.38+.62*pitch)*ease(4.48,3.29,phase)*strength
                alpha=alpha*ease(.94,.08,age)*ease(.0,.036,age)
            else:
                # Gravity-driven drip strings shed from the edge. Small
                # differences in release velocity open up into a fine rain.
                v0=.84*born
                u0=(q-swing)*16.+.6*born
                rough=.03*n(u0*2.8,v0,True)+.016*n(u0*9.1,2*v0)+.009*n(u0*27,v0*5)+.052*n(u0*.8,v0*.8,True)
                z=zn+rough-.063+age*(-1.2+.57*norm()+.18*scatter())+.056*scatter()
                vx=-.27+.42*norm()+.077*scatter()
                x=q+age*(vx-.77*age)/(k*z)
                y=yn+rough*1.48+.015*scatter()+age*(-1.05-.15*phase-4.81*age+.38*norm()+.085*scatter())
                alpha=ease(1.08,1.91,phase)*ease(3.91,3.60,phase)*strength
                alpha=alpha*ease(.34,.036,age)*ease(.0,.008,age)*ease(-.49,-.27,y)
            v=horizon+roll*(x-.5)-f*(y-eye)/z
            # Short shutter exposure. Integrate the streak through three
            # positions along the actual local trajectory at native size.
            density=splat(x,v,z,alpha)
            if W>=1000:
                if lip:
                    velY=-1.05-.15*phase-9.61*age
                    velX=vx-1.54*age
                else:
                    velY=vy-9.22*age
                    velX=vx-1.88*age
                deltaX=.0033*velX/(k*z)
                deltaY=-.0033*f*velY/z
                density=density*.46+.27*(splat(x+deltaX,v+deltaY,z,alpha)+splat(x-deltaX,v-deltaY,z,alpha))
            density=density*(W*H/(count*np))
            thin=blur1(density,3,1)
            fog=blur1(thin,2*max(1,int(W/322))+1,2)
            stray=(density*.27+thin*.29+fog*.44)*(.036 if lip else .167)
            opacity=1-exp(-stray)
            bright=exp(-4.4*((xs-sx)*A)**2-7.3*(rows-sy)**2)
            scatter_light=rgb(.238,.48,.57) if lip else rgb(.99,1.22,1.43)
            scatter_light=scatter_light+c(bright)*rgb(2.40,1.22,.28)
            spark=rgb(1.,.90,.63)*c((density-.21).clamp(min=0,max=2.1)**1.5*(.0036 if lip else .011))
            frame[:]=mix(frame,scatter_light,c(opacity))+spark
        spray(False)
        if t>.91:
            spray(True)
        def whitewater():
            # A hierarchy of correlated spray packets. Each packet has
            # shared momentum with its mother plume. Some leave the crest in
            # ballistic fans, the rest tumble with the plunging roller.
            r=torch.Generator().manual_seed(922903)
            count=1070
            nb=29
            ns=max(19,int(W/35))
            def uniform(): return torch.rand(count,1,1,generator=r)
            def rnd(): return torch.randn(count,1,1,generator=r)
            def branch(): return torch.randn(count,nb,1,generator=r)
            q=uniform()*1.06-.15
            rough=branch()
            angle=uniform()*2*PI+.33*branch()
            kind=uniform()
            # An initial fan driven laterally out of the exact point
            # of contact, followed by the moving, aerated roller.
            splash=kind<.062
            toss=kind<.45
            q=torch.where(splash,foot+.007*rnd(),q)
            q=q+torch.where(splash,.002,.007)*branch()
            hit=3.655+travel(q)
            hit=hit-pointphase(q,hit)
            if hit.min().item()>t+.03:
                return
            hit=torch.where(splash,3.654+.008*branch(),hit)
            a=t-hit
            a0=a.clamp(min=0.)
            zhit=stations(q+swing,hit)[-1]-.24
            vy=(4.37+1.14*uniform()+.65*rnd()+.20*branch()+.4*sin(36*q+1.7)).clamp(2.24,6.96)
            launch=.64*uniform()**2+.023*branch()
            launch=torch.where(splash,.010+.043*uniform()+.006*branch(),launch)
            b=(a-launch).clamp(min=0.)
            dv=(1.26+.56*rnd()+.26*branch()).clamp(.32,2.4)
            vx=.25+.72*torch.tanh((q-foot)/.094)+.74*rnd()+.23*branch()
            fan=1.435*(uniform()-.5)*2+.044*branch()
            thrust=(5.36+2.72*uniform()+.42*rnd()+.16*branch())
            vx=torch.where(splash,1.37*thrust*sin(fan),vx)
            vy=torch.where(splash,thrust*cos(fan),vy)
            dv=torch.where(splash,2.42+.65*rnd()+.23*branch(),dv)
            # The jet. Streaks break into larger clumps at the turnover.
            yjet=-.305+b*(vy-4.905*b)+.047*rough
            zjet=zhit-.88*launch-b*dv+.06*branch()
            xjet=(vx-.52*b)*b
            mjet=ease(.0,.064,b)*ease(-.34,.02,yjet)*(.24+.42*uniform())
            mjet=mjet*torch.where(splash,.009*ease(.68,.24,b),1.)
            # The aerated cylinder beneath it surges towards the camera.
            size=ease(-.17,.71,a0)*(1-.21*ease(1.35,2.34,a0))*(1+.121*sin(q*34+1.42*a0)+.083*sin(q*68-2.8*a0))
            radius=(.39+.58*uniform()+.089*branch())*size
            theta=angle+(3.26+.33*rnd())*a0
            yrad=-.27+(.89+.18*sin(18*q+1.17*a0)+.053*rough)*size+radius*sin(theta)
            zrad=zhit-1.17*a0+radius*cos(theta)
            xrad=size*(.055*branch()+.175*sin(theta*1.78+q*24.))
            mrad=ease(-.02,.20,a)*ease(-.33,.012,yrad)
            yc=torch.where(toss,yjet,yrad)
            zc=torch.where(toss,zjet,zrad)
            cx=torch.where(toss,xjet,xrad)
            size=torch.where(toss,.021+.046*b,.037+.066*size)
            masses=torch.where(toss,mjet,mrad)
            # Deterministic packet distribution. Cull unopened packets
            # before evaluating directional illumination.
            sh=(count,nb,ns)
            ok=masses>1.e-4
            if not ok.any():return
            scale=size[ok].view(-1,1)
            m=masses[ok].view(-1,1)
            def fragment(C,spread):
                return (C[ok].view(-1,1)+spread*scale*torch.randn(sh,generator=r)[ok[...,0]]).flatten()
            y=fragment(yc,.89)
            z=fragment(zc,1.06).clamp(min=1.2)
            u=q.expand_as(masses)[ok].view(-1,1).expand(-1,ns).flatten()+swing
            x=u+fragment(cx,.91)/(k*z)
            X=(x-.5)*k*z
            yf=horizon+roll*(x-.5)-f*(y-eye)/z
            mass=m.expand(-1,ns).flatten()*(60./ns)*ease(-.38,-.03,y)
            # Two light-space opacity volumes. Cumulative optical thickness
            # integrated from the sun and from open sky, both sampled back
            # into each particle before the camera pass.
            def incident(A,B,D,space,steps,high,wide,atten):
                p=((A/space+wide*.5)).clamp(.01,wide-1.1)
                v=(B/space+high*.5).clamp(.01,high-1.1)
                l=D.clamp(.1,steps-1.1)
                index=(l.long()*high+v.long())*wide+p.long()
                grid=torch.zeros(steps*high*wide)
                grid.scatter_add_(0,index,mass)
                grid=grid.view(steps,1,high,wide)
                grid=F.avg_pool2d(grid,3,1,1)
                trans=torch.cumsum(grid,0)-grid*.5
                uv=stack(((p+.0)*(2/wide)-1.,v*(2/high)-1.,l*(2/steps)-1.),-1)
                optical=F.grid_sample(trans.view(1,1,steps,high,wide),uv.view(1,1,1,-1,3),
                                      align_corners=False,padding_mode='border').flatten()
                return exp(-atten*optical)
            direct=incident(X-z*((sx-.5)*k)+5.7,y-z*((.631-SY)/f)-.27,(9.65-z)*4.6,.060,46,128,264,.024)
            dome=incident(X+2.3,z-5.5,(4.37-y)*8.0,.081,42,120,170,.0108)
            # Camera-space front to back integration. Keep the full
            # interference of the opaque wave face with the suspended debris.
            px=(x*W).clamp(0,W-1).long()
            py=(yf*H).clamp(0,H-1).long()
            depth=buffer.flatten().gather(0,px*H+py)
            mask=(x>0)&(x<1)&(yf>0)&(yf<1)&(mass>0)&(depth+.31>z)
            px=px[mask]
            py=py[mask]
            z=z[mask]
            mass=mass[mask]*ease(-.31,.04,depth[mask]-z)
            dome=dome[mask]
            direct=direct[mask]
            if z.numel()==0:return
            resolution=max(1,W//820)
            A2=(W+resolution-1)//resolution
            B2=(H+resolution-1)//resolution
            slabs=16
            zi=((z-1.02)*2.1).clamp(0.,slabs-1.01)
            flat=((px//resolution)*B2+(py//resolution))
            where=zi.long()*A2*B2+flat
            weight=mass*.00011*(.50*H*f/z).clamp(max=.115*H)**2
            def layer(attr):
                data=torch.zeros(slabs*A2*B2)
                front=weight*attr*(2./resolution)**2
                fz=zi-zi.long()
                data.scatter_add_(0,where,front*(1-fz))
                data.scatter_add_(0,where+A2*B2,front*fz)
                data=data.view(slabs,1,A2,B2)
                for _ in range(3):
                    data=F.avg_pool2d(data,3,1,1,count_include_pad=False)
                return data[:,0]
            op=layer(1.)
            ds=layer(direct)
            sky=layer(dome)
            amb=torch.zeros(A2,B2)
            beam=torch.zeros_like(amb)
            T=torch.ones_like(amb)
            for j in range(slabs):
                tau=op[j]
                extinction=tau*ease(.108,.445,tau)
                visibility=T*(1-exp(-extinction))/(tau+.00001)
                amb+=visibility*sky[j]
                beam+=visibility*ds[j]
                transmission=T*exp(-extinction)
                op[j]=T
                T=transmission
            def expand(D):
                return F.interpolate(D.view(1,1,A2,B2),(W,H),mode='bilinear',align_corners=False)[0,0]
            beam=expand(beam)
            amb=expand(amb)
            alpha=1.-expand(T)
            bright=rgb(1.06,.747,.455)
            diffuse=rgb(.648,.791,.97)
            shade=rgb(.065,.111,.162)
            fog=c(beam)*bright+c(amb)*diffuse+c(alpha)*shade
            frame[:]=frame*c(1-alpha)+fog
            # Individual glints and sharply defined spray beyond the dense core.
            glow=op.reshape(-1).gather(0,where)
            dust=torch.zeros(W*H)
            grains=weight*(.073+.38*direct+.205*dome)*glow
            dust.scatter_add_(0,px*H+py,grains)
            dust=dust.view(W,H)
            spot=1-exp(-(.73*dust+.094*blur1(dust,3,2)+.61*blur1(dust,9,2)))
            frame[:]=mix(frame,rgb(.98,1.09,1.14),c(spot*.71))
            # Impact spray far brighter in the aperture of the sun.
            stream=weight*glow*direct
            loose=torch.zeros(W*H)
            loose.scatter_add_(0,px*H+py,stream)
            loose=1.-exp(-loose.view(W,H))
            frame[:]=frame+c(loose)*rgb(.16,.135,.103)
        def splashjet():
            # Water trapped between the keel and trough escapes sideways
            # before the larger plume has time to roll up.
            jet=torch.Generator().manual_seed(84316)
            groups,particles=375,max(41,int(W*.078))
            def emit(u=1):return torch.rand(groups,u,generator=jet)
            def vary(u=1):return torch.randn(groups,u,generator=jet)
            sign=2.*(emit()>.49)-1.
            launch=3.66+.127*emit()**1.48+.016*vary(particles)
            age=t-launch
            origin=foot+.012*vary()+.0017*vary(particles)
            speed=5.4+3.7*emit()+.27*vary(particles)
            angle=.212+.53*emit()+.031*vary(particles)
            z=stations(origin+swing,launch)[-1]-.27-age*(3.4+1.47*vary()+.36*vary(particles))
            x=origin+swing+sign*(age*speed*cos(angle))/(k*z)
            y=-.262+age*(speed*sin(angle)-4.905*age)+.024*vary(particles)
            opacity=ease(0.,.036,age)*ease(.301,.04,age)*ease(-.32,-.18,y)
            screen=horizon+roll*(x-.5)-f*(y-eye)/z
            foam=splat(x,screen,z,opacity)*(W*H/(groups*particles))
            f1=blur1(foam,3,1)
            fog=blur1(f1,2*max(1,W//450)+1,2)
            weight=1.-exp(-.022*(.4*foam+.3*f1+.30*fog))
            frame[:]=mix(frame,rgb(.77,1.06,1.19),c(weight))
        if t>3.43:
            whitewater()
        if 3.63<t<4.23:
            splashjet()
        # Soft optical diffusion before the film response.
        def blur(im,scale,kern):
            small=F.avg_pool2d(im.permute(2,0,1)[None],scale,scale,ceil_mode=True)
            for q in range(2):
                small=F.avg_pool2d(small,kern,1,kern//2,count_include_pad=False)
            return F.interpolate(small,(W,H),mode='bilinear',align_corners=False)[0].permute(1,2,0)
        frame=frame+.068*blur(frame.clamp(0.,6.),max(1,W//410),7)
        # Halation across the edges of bright patches on the water.
        frame=frame+.048*blur((frame-.71).clamp(0.,4.1),max(1,W//970),5)
        im=frame.permute(2,0,1)[None]
        frame=.78*frame+.22*F.avg_pool2d(im,3,1,1,count_include_pad=False)[0].permute(1,2,0)
        frame=frame*(1.-c(.33*(xs-.50)**2+.24*(rows-.5)**2))
        frame=(frame-.003).clamp(min=.0)
        frame=frame*(1.82*frame+.144)/(frame*(1.79*frame+.63)+.123)
        frame=sat(frame)**.487
        return ((frame*255.+.5).clamp(0,255).to(torch.uint8)).transpose(0,1).contiguous()
    return draw
