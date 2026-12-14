"""Growth of a plate crystal from an ice nucleus, on a frosted pane."""
from optics import *

def facets(f):
    h,w=f.h,f.w
    deposit=np.zeros((h,w),F)
    arrival=np.full((h,w),4.,F)
    irid=np.zeros((h,w),F)
    def leaf(x,y,theta,L,r,begin,end,rank,variant):
        # A long tapered hexagonal prism. The base of a side branch is embedded
        # in its parent. Its growth clock starts when the parent reaches it.
        ux,uy=cos(theta),sin(theta)
        b=f.box(x+.5*ux*L,y+.5*uy*L,.5*abs(ux)*L+r*1.24,.5*abs(uy)*L+r*1.24)
        if b is None:return
        s,q=turn(*f.xy(b,x,y),theta)
        u=s/L
        t=q/r
        a=np.abs(t)
        mod=1.+.11*np.cos(u*11.+variant)-.57*sq(u-.42)-.25*sq(u)+.11*np.cos(19*u+variant)
        if rank==0:
            mod*=.87+.15*np.sin(19*u)+.095*np.sin(57*u+variant)
        shape=np.minimum(mod-a,np.minimum((s*.92)/r+.25-.55*a, (L-s)*.87/r-.6*a))
        mask=sat(shape*6)
        depth=np.maximum(0,np.minimum(shape, .36+.49*shape))
        # Flat facets separated by embossed ridges and repeated deposition terraces.
        d=depth*.78+.31*mask+.18*pulse(a,.54,.082)*mask+.12*pulse(a,.07,.07)*mask
        d+=.016*np.sin((s+.68*np.abs(q))*865+1.3*np.sin(s*154+variant))*mask
        t0=mix(begin,end,sat(u))+.031*a
        e=d*(r*.79+.001)
        local=e>deposit[b]
        deposit[b][local]=e[local]
        arr=arrival[b]
        np.minimum(arr,np.where(depth>0,t0,4),out=arr)
        irid[b][local]=(.5+.5*np.sin(s*393+variant+a*4))[local]
    def cluster(x,y,R,phi,start,duration):
        for i in range(6):
            a=phi+i*pi/3
            L=R*(1+.017*sin(i*1.91))
            leaf(x,y,a,L,.046*R,start,start+duration,0,.11*i)
            for j in range(10):
                u=.128+.086*j
                launch=start+u*duration
                for k in (-1,1):
                    a1=a+pi*k/3
                    x1=x+u*L*cos(a); y1=y+u*L*sin(a)
                    side=.095+.267*sq(sin(u*6.60-.27))+.044*cos(4.9*j)
                    subL=R*min(side,.82*(1-u)+.015,1.06*u)*(1+.06*sin(i*7+k*j))
                    finish=launch+subL/R*.88*duration
                    leaf(x1,y1,a1,subL,R*(.014+.011*sq(sin(j*2))),launch,finish,1,i-.1*j)
                    if subL<R*.092:continue
                    for n in range(1,5):
                        s=n*.184
                        xa=x1+subL*s*cos(a1)
                        ya=y1+subL*s*sin(a1)
                        sub2=min((1-s)*.65,.33)*subL
                        st=mix(launch,finish,s)
                        leaf(xa,ya,a1-k*pi/3,sub2,R*(.008+.003*sin(n)),st,st+sub2/R*duration,2,j+n)
                        if j%2==0:
                            leaf(xa,ya,a1+k*pi/3,sub2*.68,R*.007,st,st+sub2/R*duration,2,j+n)
        # Six-sided plate with successive concentric growth fronts.
        b=f.box(x,y,R*.278)
        if b is None:return
        u,v=turn(*f.xy(b,x,y),phi+pi/6)
        u/=R; v/=R
        hx=np.maximum(np.abs(u),np.abs(u)*.5+np.abs(v)*.8660254)
        thick=(.041+.014*np.cos(hx*113)+.008*np.sin(hx*213))*R*ss(.213,.196,hx)
        deposit[b][:]=np.maximum(deposit[b],thick)
        arrival[b][:]=np.minimum(arrival[b],np.where(hx<.213,start+hx*duration,4))
    cluster(.905,.471,.424,-.15,.04,.95)
    cluster(-.855,-.439,.395,.705,-.20,1.10)
    cluster(-.733,.58,.32,-.42,.17,1.01)
    cluster(.564,-.613,.368,.29,.27,.895)
    cluster(-.052,-.014,.508,.039,-.47,1.30)
    return deposit,arrival,irid

def window(f):
    # Bokeh in the world beyond the slide.
    w,h=f.w,f.h
    g=rs(589)
    bokeh=np.zeros((h,w),F)
    for x,y,r,lum in g.uniform((-1,-.7,.012,.05),(1,.65,.16,.76),(47,4)).tolist():
        b=f.box(x,y,r*1.26)
        if b is None:continue
        u,v=f.xy(b,x,y)
        z=hypot(u,v)/r
        bokeh[b]+=lum*(.55+.18*pulse(z,.92,.044))*ss(1.15,.78,z)
    bokeh*=.54+.4*(noise(w,h,6,4,134))
    mottle=noise(w,h,14,8,335)*.44+noise(w,h,46,27,333)*.18+noise(w,h,111,67,3)*.13
    mist=noise(w,h,w,h,552)
    return bokeh,mottle,mist

def frame(f):
    t=f.t
    dep,when,iri=f.memo('facet',lambda:facets(f))
    bokeh,mottle,grain=f.memo('window',lambda:window(f))
    # Sunrise light slipping across the window as the crystal opens.
    flare=gauss(hypot(f.x-.43+.45*t,f.y+.39)*1.86)
    w=.49+.26*flare+.26*f.y+.058*sin(7*t)
    cold=ink((8,40,73),(161,196,194),mottle*.8+w*.53-.32)
    background=ink(add(cold,tint((51,69,79),bokeh)),(246,207,157),flare*.92)
    background=add(background,tint((14,16,20),grain-.5))
    t=.80*t+.2*ss(.05,.92,t)
    # Local geometry gradually thickens after the branch tip passes.
    d=t-when
    surface=dep*ss(-.022,.093,d)
    surface*=1+.017*(grain-.5)+.075*(mottle-.4)
    alpha=ss(.0,f.pix*2.9,surface)
    nx,ny=np.gradient(surface*f.h*.74)
    inv=1/np.sqrt(1+nx*nx+ny*ny)
    nx*=inv;ny*=inv
    curve=sat(.5+.5*(nx+ny)*.71)
    Fres=1-inv
    incident=sin(4.4*t-.68)*.68
    glint=gauss((nx-incident+ny*.62)*7.14)*ss(.01,.41,Fres)
    # Refracted and reflected images of the sky. Cast a crisp contact
    # shadow and a wider one from the denser, raised parts of the prism.
    def cast(z):
        return np.roll(z,(round(.006*f.h),round(.012*f.h)),(0,1))
    shadow=softblur(cast(alpha),f.h*.007)
    sun=1+.42*np.sin(f.x*13+f.y*7+t*5)
    etched=(68*Fres+122*glint+17*iri)*sun
    # Strip lighting from the lower sky, a warmer key through the upper facets.
    glass=ink((4,30,46),(200,251,255),curve**1.5)
    i=np.clip((f.x+ny*.107)*f.h+f.w*.5,0,f.w-1).astype(np.int32)
    j=np.clip((f.y+nx*.107)*f.h+f.h*.5,0,f.h-1).astype(np.int32)
    cold=tuple(v[j,i] for v in cold)
    glass=ink(glass,add(cold,tint((44,61,64),flare)),.33+.29*inv)
    glass=add(glass,(etched*.94,etched,etched*1.13))
    glass=add(glass,tint((118,133,135),ss(.003,.012,dep)*gauss((d-.05)*13)))
    base=tint(background,1-.37*shadow)
    belt=gauss((f.x-f.y*.38-5.8*(t-.953))/.198)*ss(.78,.91,t)
    glass=add(glass,tint((87,117,112),belt*(.61+1.69*Fres)))
    f.data=ink(base,glass,alpha)
    # Thin sparkles at temporary junctions of glancing facets.
    for i in range(6):
        phi=.039+i*pi/3
        for k in (.18,.48,.72,.805):
            a=-.052+.503*k*cos(phi); b=-.014+.503*k*sin(phi)
            powr=m.exp(-((t-.22-.64*k-.19*sin(i*13+k*9))/.042)**2)
            if powr<.02:continue
            bnd=f.box(a,b,.116)
            dx,dy=turn(*f.xy(bnd,a,b),.22)
            flash=gauss(dx/.009)*gauss(dy/.009)
            flash+=.46*(gauss(dx/.044)*gauss(dy/.0014)+gauss(dx/.0014)*gauss(dy/.035))
            flash+=.23*gauss(dx/.036)*gauss(dy/.036)
            f.light(bnd,(230,232,175),powr*flash)
    # The crystal grows into a narrow focal plane.
    focus=ss(.55,.85,hypot(f.x+.13*f.y,f.y*.87))*.81
    f.data=ink(f.data,blur(f.data,f.h*.004),focus)
    return f.print(.24,1.42,.73,196,.006)
