"""Overlapping chitin scales and a travelling bead on a water-repellent wing."""
from optics import *

def scales(f):
    t=f.t
    # Each row of roots is attached to the same bent membrane.
    phi=-.55+.083*sin(t*4)
    ca,sa=cos(phi),sin(phi)
    cx=.145-.26*t
    cy=-.033+.06*t
    f.data=tuple(np.zeros((f.h,f.w),F) for _ in range(3))
    opacity=np.ones((f.h,f.w),F)
    params=f.memo('scales',lambda:rs(134).uniform(-1,1,(19,23,9)).tolist())
    for j in range(-7,8):
        for i in reversed(range(-9,10)):
            r1,r2,r3,r4,r5,r6,r7,r8,r9=params[j+7][i+9]
            ux=.184*(i+(j%2)*.44)+.014*r1
            uy=.137*j+.013*r2
            p=ux*2.9+uy*3.7
            w0=sin(5.6*t-p)
            w1=sin(10.5*t+uy*4-ux*6)
            wind=sin(14*t-uy*7-ux*6+.22*r3)
            x=cx+ux*ca-uy*sa+.016*w1+.011*w0
            y=cy+ux*sa+uy*ca+.024*w0+.015*wind
            angle=phi+r3*.124+.076*w1+.057*wind
            w=.101+.009*r4+.007*w0
            h=.284+.023*r5+.011*w1-.008*wind
            b=f.box(x,y,.166+.05*abs(sin(angle)),h*.68)
            if b is not None and not np.any(opacity[b]):continue
            if not b:continue
            u,v=turn(*f.xy(b,x,y),angle)
            v=v/h+.5
            u=u/w+(1-v)*r6*.26+.035*np.sin(v*7+r8)
            fwidth=.68+.34*ss(-.03,.74,v)
            a=u/fwidth
            # Scallops at the distal edge, and fine grooves running their full length.
            splines=a*(7.5+r7*1.1)+.071*np.sin(13*v+r1*2)
            teeth=3.46*a+r2*.35+v*.17
            tip=.992-.104*a*a-.063*sq(np.cos(teeth*pi))-.016*sq(np.sin(splines*4.6))
            edge=np.minimum(np.minimum((1-np.abs(a))*w,(tip-v)*h),v*h)
            aa=f.pix*.82
            mask=ss(-aa,aa,edge)
            # Soft occlusion following the toothed shape of the overlapping shingle.
            shadow=ss(-.052,.007,edge+.015)*.62
            msk=mask*opacity[b]
            opacity[b]*=(1-shadow)*(1-mask)
            keep=msk>0
            if not keep.any():continue
            a,v,splines,edge,weight=a[keep],v[keep],splines[keep],edge[keep],msk[keep]
            # Colour from two broad spectral lobes split by the tilted lamellae.
            slope=.32*a+.097*np.sin(15*a+.6*v)+.145*r4
            L=1.25*w0+.53*w1+.42*wind+.68*ux+.29*uy
            reflected=L+slope-.68*(v-.55)+.16*r7
            ridges=np.sin(tau*splines)
            ribs=.5+.5*np.cos(155*v+3*np.sin(5*a)+1.3*ridges)
            ramp=.72+.33*ridges+.1*ribs+.3*ss(.86,1,ridges)
            ramp*=.47+.53*ss(.22,.79,v)
            ramp*=.71+.31*ss(1,.12,np.abs(a))
            base=.072+.67*gauss(reflected*.93)+.26*gauss((reflected-.26)*2.55)
            c=base*ramp
            gold=ss(.62,.87,sin(2.4*ux-3.1*uy+1.58+.47*sin(4.2*uy))+.07*r9)
            hot=gauss(3.3*(reflected-.26))
            blue=gauss(1.15*(reflected+.46))
            green=gauss(1.06*(reflected-.52))
            ruby=gauss(1.45*(reflected+1.17))
            rr=7+c*(29+133*ruby+53*hot)
            gg=13+c*(74+201*green)
            bb=29+c*(109+173*blue+46*hot)
            gr=c*133+48*ramp
            colors=ink((rr,gg,bb),(25+1.56*gr,11+.83*gr,10+.24*gr),gold)
            foil=(pulse(edge,.0015,.0012+aa*.53)*.74+ss(.93,1,ridges)*.2)*(.34+.86*hot+.14*r5)
            for dst,col,mult in zip(f.data,colors,(111,145,157)):
                dst[b][keep]+=weight*(col+foil*mult)
    for dst,col in zip(f.data,(8,19,31)):dst+=opacity*col
    # The focal plane slices diagonally through the corrugated membrane.
    z=f.y*.72-f.x*.36+.068*sin(t*6)
    depth=ss(.035,.50,np.abs(z))
    f.data=ink(f.data,blur(f.data,f.h*.0044),depth)

def drop(f,x,y,r,angle,squash,t,defocus=0,refract=None):
    b=f.box(x,y,r*1.58+defocus*4)
    if not b:return
    X,Y=f.xy(b,x,y)
    u,v=turn(X/r,Y/r,angle)
    u*=squash;v/=squash
    # Fresnel reflection with an inverted image of the grooves in each cap.
    rr=hypot(u,v)
    zz=np.sqrt(np.maximum(0,1-rr*rr))
    ex,ey=turn(u,v,-angle)
    aa=f.pix/r*.9
    alpha=ss(1+aa,1-aa,rr)
    lens(f,b,x,y,r,ex,ey,rr,zz,aa,alpha,t,defocus,refract)

def join(f,x,y,r,x1,y1,r1,angle,squash,q,glass):
    """Fuse two caps, with a single refracting surface across the growing neck."""
    # Surface tension pulls the lobes together. Their volume-weighted centre
    # stays near the moving track as the two axes become parallel.
    fraction=r1**3/(r**3+r1**3)
    pull=ss(.05,1,q)
    dx,dy=x1-x,y1-y
    x+=dx*fraction*pull*(1-pull)
    y+=dy*fraction*pull*(1-pull)
    dx*=1-pull
    dy*=1-pull
    s1=mix(1.,squash,pull)
    k=r1*r1*(.29+2.32*ss(-.10,.67,q))
    def surface(X,Y):
        # Smooth union of the squared heights. The same weights give the
        # slopes across the saddle, so neither original rim crosses it.
        u,v=turn(X,Y,angle)
        p,h=turn(X-dx,Y-dy,angle)
        u*=squash;v/=squash
        p*=s1;h/=s1
        a=r*r-u*u-v*v
        b=r1*r1-p*p-h*h
        w=.5+.5*np.tanh(2*(a-b)/k)
        d=np.maximum(a,b)+(.25*k)*np.log1p(np.exp(-4*np.abs(a-b)/k))
        return d,w,mix(p,u,w),mix(h,v,w),a-b
    # Integrate the fused volume and dilate about its centre to preserve
    # the sum of the two original volumes throughout the collapse.
    extent=max(1.4*r,abs(dx)*.5+1.23*r)
    grid=(np.arange(192,dtype=F)-95.5)*(extent/96)
    d=surface(grid[None,:]+dx*.5,grid[:,None]+dy*.5)[0]
    volume=np.sqrt(np.maximum(0,d)).sum(dtype=np.float64)*(extent/96)**2
    scale=(2*pi*(r**3+r1**3)/(3*volume))**(1/3)
    x+=dx*fraction*(1-scale)
    y+=dy*fraction*(1-scale)
    b=f.box(x+.5*dx*scale,y+.5*dy*scale,(r*1.64+abs(dx)*.5)*scale,
            (r*1.64+abs(dy)*.5)*scale)
    X,Y=f.xy(b,x,y)
    d,w,u,v,delta=surface(X/scale,Y/scale)
    # Convert the slope and height to one unit normal. A single warp
    # samples the unoccluded wing for every point inside the new outline.
    radius=np.sqrt(np.maximum(1e-10,d+u*u+v*v))
    ex,ey=turn(u/radius,v/radius,-angle)
    zz=np.sqrt(np.maximum(0,d))/radius
    rr=hypot(ex,ey)
    aa=f.pix*.9/(radius*scale)
    edge=2*f.pix*.9/scale*np.maximum(.012,hypot(u,v))
    alpha=ss(-edge,edge,d)
    # The cone of transmitted rays straddles both shoulders as the bridge
    # opens, while the reflected highlight stays on the actual surface.
    focus=.24+.49*ss(.14,.44,q)
    spread=(w-(.5+.5*np.tanh(delta*focus/k)))*ss(-.02,.135,q)*scale
    lens(f,b,x+dx*scale*(1-w),y+dy*scale*(1-w),radius*scale,ex,ey,rr,zz,
         aa,alpha,f.t,0,glass,(dx*spread,dy*spread))

def lens(f,b,x,y,r,ex,ey,rr,zz,aa,alpha,t,defocus,refract,cone=None):
    shadow=gauss(hypot((ex-.215)*.94,(ey-.37)*1.05)*1.31)*ss(1.5,1.13,rr)*.98
    caustic=gauss(hypot((ex-.12)*1.3,(ey-.9)*2.7)*3.6)
    # Refraction varies sharply at the critical angle.
    s=.68+1.02*sq(1-zz)
    xx=(x-ex*r*s)*f.h+f.w*.5-.5
    yy=(y-ey*r*s)*f.h+f.h*.5-.5
    if cone is not None:
        xx+=cone[0]*f.h*(1+s)
        yy+=cone[1]*f.h*(1+s)
    refracted=tuple(warp(c,xx,yy) for c in (f.data if refract is None else refract))
    if cone is not None:
        # Filter narrow bands in the neck where a single camera pixel
        # covers many wing grooves.
        ya,xa=np.gradient(xx)
        yb,xb=np.gradient(yy)
        slope=hypot(hypot(xa,xb),hypot(ya,yb))
        select=(slope>2.2)&(alpha>0)
        th=ss(2.2,7,slope[select])
        br=np.where((xa*xa+xb*xb)>(ya*ya+yb*yb),1.,0.)[select]
        du=mix(ya[select],xa[select],br)
        dv=mix(yb[select],xb[select],br)
        for dest,src in zip(refracted,refract):
            pix=dest[select]
            filt=pix.copy()
            for i in (-.49,-.34,-.17,.17,.34,.49):
                filt+=warp(src,xx[select]+i*du,yy[select]+i*dv)
            dest[select]=mix(pix,filt/7,th)
    for p,k in zip(f.data,(90,202,219)):
        p[b]=p[b]*(1-shadow)+caustic*k
    fres=.066+.85*(1-zz)**2.3
    arc=pulse(rr,.92,.053+aa*.34)*ss(.15,.88,-ey+.55*ex)
    spec=gauss(hypot((ex+.342+.072*sin(t*7))/.226,(ey+.56+.15*ex)/.067))
    spec+=gauss(hypot((ex+.55)/.069,(ey+.39)/.08))*.82
    spec+=gauss(hypot((ex-.38)/.2,(ey-.70+.33*ex)/.12))*.45
    env=.10+.35*ss(.2,-.73,ey)+.45*arc+.68*gauss((ey-.65)*3)
    halo=pulse(rr,.969,.014+aa*.22)
    ref=tint((159,231,255),env)
    tr=ink(tint(refracted,.88+.31*ey),ref,fres)
    layer=add(tr,tint((301,336,349),spec+.16*halo+.53*arc))
    f.blend(b,layer,alpha,defocus)

def frame(f):
    t=f.t
    scales(f)
    # Tilt, release and capture. Track the resting bead in the projected membrane.
    ang=-.28+.27*t
    u=.3*t+.7*ss(.06,.96,t)
    x=-.69+1.40*u
    y=-.256+.559*u+.058*sin(t*10-1.3)
    for sx,sy,sr in f.memo('beads',lambda:[(a,b,c)for a,b,c in rs(376).uniform((-1,-.56,.002),(1,.52,.031),(79,3))]):
        xx=sx+.145-.26*t+.013*sin(8*t-4*sy+sx)
        yy=sy-.033+.06*t+.026*sin(5.6*t-4*sx-3*sy)
        if abs(sy-.48*sx)<.16: continue
        drop(f,float(xx),float(yy),float(sr*.87),-.37,1,t,float(.002*abs(sy-.5*sx)))
    radius=.106
    pulse=0.
    glass=tuple(p.copy() for p in f.data)
    bridge=None
    for xx,yy,sz,mid,touch,duration in ((-.229,-.082,.064,.34,.290,.074),
                                        (.31,.107,.087,.68,.561,.085)):
        xx+=.14*(mid-t)+.017*sin(7*t+1)
        yy+=.014*sin(7*t+4)
        q=(t-touch)/duration
        if q<=0:
            drop(f,np.float64(xx),np.float64(yy),np.float64(sz),-.48,1,t)
        elif q<1:
            bridge=xx,yy,sz,q
        radius=(radius**3+np.float64(q>=1)*sz**3)**(1/3)
        # First recoil as the neck closes, then the original rolling wobble.
        pulse+=.073*sin(2*pi*(q-.35))*bell(q,.72,.52)
        distance=max(0,x-xx)
        pulse+=sin(75*distance)*m.exp(-distance*10)*.107
    squash=1+.06*sin(26*t)+pulse
    if bridge:
        xx,yy,sz,q=bridge
        join(f,x,y,radius,xx,yy,sz,ang-.93,squash,q,glass)
    else:
        drop(f,x,y,radius,ang-.93,squash,t,refract=glass)
    return f.print(.16,1.18,.72,200)
