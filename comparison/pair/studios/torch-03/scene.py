"""Rain on a Butterfly. Distances are measured in image heights.
The wing is a relief of individually ribbed, overlapping chitin scales.
A moving analytic liquid surface maps camera rays into this relief.
"""
import math
import random

import torch
from torch import sin, cos, exp, sqrt
import torch.nn.functional as F

PI = math.pi
LX, RX, TY, BY = -.15, 2.18, -.15, 1.27
R0, S1, S2 = .171, .083, .106
R1 = (R0**3 + S1**3)**(1/3)
R2 = (R1**3 + S2**3)**(1/3)
FLAT = .935


def sat(v):
    return v.clamp(0.,1.)


def smooth(a,b,v):
    x=sat((v-a)/(b-a))
    return x*x*(3.-2.*x)


def ease(v):
    x=min(1.,max(v,0.))
    return x*x*(3.-2.*x)


def wing_relief(height, final):
    # Work at chitin scale, then band-limit when making a reduced proof.
    den=1640 if final else min(1320,max(960,height))
    w,h=math.ceil((RX-LX)*den)+1,math.ceil((BY-TY)*den)+1
    xx=torch.linspace(LX,RX,w)
    yy=torch.linspace(TY,BY,h)
    rng=random.Random(2709)
    rand=rng.uniform
    gen=torch.Generator().manual_seed(2711)
    relief=torch.zeros(8,h,w)
    relief[0].fill_(.014)
    relief[3].fill_(.25)
    relief[7].fill_(-.03)
    tilt=.48
    ca,sa=math.cos(tilt),math.sin(tilt)
    # Staggered rows. Each scale has a shaft, a convex face, and a loose
    # toothed margin curled towards camera. Distal rows are occluded first.
    scales=[]
    for j in range(14,-15,-1):
        back=[]
        for i in range(-18,19):
            u=.106*(i+.5*(j%2)+rand(-.135,.135))
            v=.129*(j+rand(-.196,.196))+.021*math.sin(u*8+j*.8)
            x=1.+u*ca-v*sa
            y=.54+u*sa+v*ca
            x+=.035*math.sin(4.3*y+1.)+.019*math.sin(3.5*x-5*y)
            y+=.027*math.sin(3.6*x-1)
            if LX-.22<x<RX+.15 and TY-.12<y<BY+.34:
                back.append((x,y))
        if j%4==1:back.reverse()
        scales.extend(back)

    for x,y in scales:
        angle=tilt+.142*math.sin(4*y+1.3*x)+.075*math.cos(7*x)+rand(-.117,.117)
        co,si=math.cos(angle),math.sin(angle)
        a=rand(.064,.081)
        b=rand(.222,.27)
        l=max(0,int((x-a-.049-LX)*den))
        r=min(w,int((x+a+b*si+.039-LX)*den))
        t=max(0,int((y-b*co-.084-TY)*den))
        e=min(h,int((y+a*si+.060-TY)*den))
        if e<=t or r<=l:continue
        dx=xx[None,l:r]-x
        dy=yy[t:e,None]-y
        f=1.+(dy*co-dx*si)/b
        k=rand(-.36,.36)
        u=(dx*co+dy*si)/a+k*(1-f)**2
        # Cross-section of the lamina. A handful of larger teeth split
        # into individual microscopic ridge ends.
        width=1.-.47*(f-.74).square()
        n=rng.randint(4,7)
        ph=rand(0,6.28)
        wavy=PI*n*(u+rand(-.09,.09)*u*u)+ph
        tooth=(.5+.5*cos(wavy))**3
        tip=1.+rand(-.061,.061)*u-.057*u**2-.086*u**8
        tip+=rand(.011,.029)*sin(wavy*.5+ph)+rand(.008,.016)*sin(7*u-ph)
        tip-=rand(.022,.058)*tooth
        tip-=.022*exp(-430.*(u-.79*math.sin(ph))**2)
        u_curve=u*(1.+.157*(1-f)**2)+.0066*sin(4*PI*f+2*u+ph)+.0025*cos(34*f+u*4)
        u_curve+=.0018*sin(54*f+8*u+ph)+.00095*sin(109*f+33*u)
        rate=rng.randint(23,32)
        ribs=PI*rate*(u_curve+rand(-.095,.095)*u_curve.square())
        ribs+=.31*sin(51*u+11*f)+.43*sin(17*u+5*f+ph)+.062*sin(71*f+ph+u*81)
        crest=(.5+.5*cos(ribs))
        ribside=sin(ribs)
        noise=torch.rand(f.shape,generator=gen)-.5
        zz=sin(486*f+12*u+1.55*sin(ribs*.5)+1.2*sin(57*u+24*f))
        tip+=.0097*crest+.0032*sin(21*PI*u+ph)+.0047*noise
        # Signed distances to the flanks and free edge in wing units.
        dside=a*(u.abs()-width+.004*cos(f*40+ph))
        dtip=b*(f-tip)/(1.+1.6*u.abs()**6)
        dist=torch.maximum(dside,torch.maximum(dtip,-b*f))
        old=relief[:,t:e,l:r]
        # Warm key casts a directional occlusion under the lifted portion.
        cast=torch.maximum(dside-.003*u,dtip-.0037*(1.3+sin(ph+u*4)))
        gap=dist.clamp_min(0)
        shadow=(.09+.91*smooth(-.002,.015,cast))*(1.-.56*exp(-gap*59.))
        old[0].mul_(shadow)
        old[4:7].mul_(shadow)
        # Longitudinal ribs over a perforated bed of transverse struts.
        pin=.5+.5*zz
        trab=.168+.44*pin + crest*(.34-.28*pin)
        ribs_bright=.69*crest+.17*ribside+.34*crest**4
        slub=1.+.10*cos(ribs*.17+ph)+.065*sin(ribs*.53+3*f)+.052*sin(21*f+17*u+ph)
        stain=.52+.48*math.cos(13*x+5*y+2.*math.sin(7*y))
        pigment=.72+.28*math.cos(7.5*x-3.4*y+math.sin(x*4))**2
        body=rand(.63,1.18)*slub*(.81+.21*f)*pigment*(1.-.56*stain**8)
        body*=1.+.31*noise+.069*sin(44*f+ph+9*u)
        body*=1.-.67*exp(-90.*(cos(ribs*.143+ph)-.98)**2)*smooth(.72,1.,f)
        body*=.91+.14*cos(2.5*u+ph)+.067*sin(29.*u+ph+4*f)
        darkline=1.-.69*exp(-(dist+.0034).abs()*995)
        body*=darkline
        lip=exp(-dist.abs()*770)
        rim=exp(-dist.abs()*246)
        wav=sin(4*u+ph+f*3)*.05
        # Local surface tilt from cross arch, tip roll and corrugation.
        nu=rand(-.105,.105)+.27*u+.171*u**3+wav+.047*sin(9*u+ph+f)
        nv=rand(-.085,.085)-.29*f**2+.073*sin(6*f+u+ph)
        nv+=.25*rim*sin(wavy*.5+ph)
        nx=co*nu-si*nv
        ny=si*nu+co*nv
        # Slow variations of the photonic lattice over the wing.
        field=.66*math.sin(x*4.8-y*3.7+.6)+.44*math.cos(y*7.6-1.25*x+.8)
        hue=.68+field+rand(-.21,.21)+.17*u+.19*(f-.5)
        hue+=.037*sin(ribs*.27+ph)
        orient=rand(.91,1.12)
        gloss=body*(crest**4*.83+.14*trab+.10*pin)*orient+lip*.32
        neutral=lip*(.53+.3*crest)+rim*(.029+.055*pin)
        scatter=.16*crest**4*pin**6 + noise.clamp_min(0)**8*8.
        # Tiny facets at occasional ridge tips catch the moving light.
        if math.sin(ph*9.)>.2:
            uc=.73*math.sin(ph*91.)
            fc=.767+.15*math.cos(ph*41.)
            scatter+=3.6*exp(-2100.*(u-uc)**2-16800.*(f-fc)**2)
        z=.025*f*f+.005*(1.-u*u)+rand(-.003,.003)+.001*crest
        new=torch.stack((body*(trab+ribs_bright),nx,ny,hue,gloss,neutral,scatter,z))
        old.lerp_(new,sat(.5-dist*den*.79)[None])

    if den>height*1.7:
        relief=F.avg_pool2d(relief,2,2)
    return relief[None]


def tilt(t):
    return .78*math.sin(2.95*t-.61)+.22*math.sin(6.9*t+.7)


def world(x,y,t,scalar=False):
    # Project the pitched wing and two travelling flexural modes. The
    # focal plane follows the bead without locking it to the frame.
    s,c=(math.sin,math.cos) if scalar else (sin,cos)
    a=5.*x-3.*y-2.8*t+.3
    b=2.2*x+4.4*y-3.6*t
    d=8*y+2.7*x-5.1*t
    k=tilt(t)
    return (x+.041*t+.018*s(a)+.009*c(b)+.003*s(d)+k*(.017*(x-.86)-.016*(y-.5)),
            y+.017*t-.019*s(b)+.006*c(a)+.003*c(d)+k*(.017*(x-.86)+.041*(y-.5)))


def leader(t):
    x=.263+.172*t+.003*t*t+.007*math.sin(t*5.3)+.004*math.sin(8*t+.5)
    x+=.023*ease((t-2.)/.28)+.029*ease((t-3.5)/.31)
    y=.225+.422*(x-.263)+.017*math.sin(t*3.1)+.008*math.sin(t*5.4)
    return x,y


def drops(t):
    x,y=leader(t)
    r=R0
    e=.013*math.sin(t*6.35)
    f=.017*math.sin(4.4*t+1.)
    others=[]
    neck=0.
    for when,rad,angle,host in [(2.,S1,.63,R0),(3.5,S2,.205,R1)]:
        dt=t-when
        rx=math.cos(angle)
        ry=math.sin(angle)
        # Contact distance along the projected ellipsoid.
        ox=.013*math.sin(when*6.35)
        oy=.017*math.sin(4.4*when+1.)
        rho=host/math.sqrt(((1.-ox)*rx-oy*ry)**2+((1.+ox)*ry-oy*rx)**2)
        p,q=leader(when)
        p+=rx*(rad+rho)
        q+=FLAT*ry*(rad+rho)
        if dt<0:
            # A pinned drop rides the world-space wing until contact.
            wx,wy=world(p,q,when,True)
            for _ in range(4):
                ax,ay=world(p,q,t,True)
                p+=wx-ax
                q+=wy-ay
            others.append((p,q,rad,0.,0.))
        else:
            a=ease(dt/.36)
            b=ease(dt/.34)
            r=(r**3+rad**3*a)**(1/3)
            if dt<.36:
                # Volume transfers into the main lobe while the two
                # curvature fields join across the saddle of the neck.
                p=x+(p-x)*(1-b)
                q=y+(q-y)*(1-b)
                others.append((p,q,rad*(max(0.,1.-a))**(1/3),0.,0.))
                neck=.00022+.017*ease(dt/.161)
            if dt>.104:
                w=dt-.104
                deform=.173*math.exp(-3.36*w)*math.sin(22.2*w)
                e+=deform*math.cos(2*angle)
                f+=deform*math.sin(2*angle)
    return [(x,y,r,e,f)]+others,neck


def wing(relief,x,y,t,mip=None,h=None):
    wx,wy=world(x,y,t)
    uv=torch.stack((wx*(2./(RX-LX))-(RX+LX)/(RX-LX),
                    wy*(2./(BY-TY))-(BY+TY)/(BY-TY)),dim=-1)
    vals=F.grid_sample(relief,uv[None],align_corners=True,padding_mode='border')
    if mip is not None:
        # The neck can squeeze a dozen ridges into a single pixel.
        # Select a filtered footprint from the inverse map Jacobian.
        gx=(torch.diff(wx,dim=1)**2+torch.diff(wy,dim=1)**2)
        gy=(torch.diff(wx,dim=0)**2+torch.diff(wy,dim=0)**2)
        area=(F.pad(gx,(0,1))+F.pad(gy,(0,0,0,1)))*h**2
        weight=smooth(2.3,10.7,area)
        soft=F.grid_sample(mip,uv[None],align_corners=True,padding_mode='border')
        vals.lerp_(soft,weight)
    diffuse,nx,ny,tone,gloss,lip,dust,z=vals[0].unbind(0)
    # Time-varying normal field and a pair of broad directional sources.
    a=cos(5.*x-3.*y-2.8*t+.3)
    b=cos(2.2*x+4.4*y-3.6*t)
    c=sin(8*y+2.7*x-5.1*t)
    nx=nx+.24*a+.105*b+.041*c-.048*tilt(t)
    ny=ny-.142*a+.29*b+.088*c+.182*tilt(t)
    phase=tone+1.07*nx+1.48*ny+.28
    # Three overlapping reflection bands of the cuticle.
    deep=exp(-((phase+.54)**2)*2.35)
    blue=exp(-((phase-.16)**2)*2.3)
    cyan=exp(-((phase-.70)**2)*4.3)
    green=exp(-((phase-1.19)**2)*5.1)
    gold=smooth(1.31,1.98,phase)
    red=smooth(1.95,2.7,phase)
    r=.006+.009*deep+.002*cyan+.014*green+gold*.89
    g=.015+.024*deep+.16*blue+.39*cyan+.392*green+gold*(.44-.28*red)
    b=.055+.37*deep+.61*blue+.35*cyan+.077*green-.047*gold
    # Matte substrate and grazing glints; either can take over at a fold.
    lambert=.62-.24*nx-.31*ny
    spec=exp(-7.8*(nx+.22)**2-9.1*(ny+.21)**2)
    bounce=exp(-11.*(nx-.42)**2-13.*(ny-.11)**2)
    cross=exp(-76.*(nx+.15*ny+.25)**2)
    shade=diffuse*(.72*lambert+.61*spec+.53*bounce)
    shade+=gloss*(.23+.43*cross+1.23*spec+.81*bounce)
    frost=lip*(.19+.43*spec+.36*bounce)
    star=(spec**7+1.3*bounce**9)
    flash=exp(-75.*(nx+.295)**2-24.*(ny+.33)**2)
    white=star*(.132*gloss+2.1*dust)+.044*gloss*cross+(.13*gloss+3.2*dust)*flash
    warm=.39*gloss*bounce**3
    r=r*shade+frost*.80+white*.91+warm
    g=g*shade+frost*.96+white*.99+warm*.46
    b=b*shade+frost+white+warm*.08
    return torch.stack((r,g,b),0),z


def sky(nx,ny,nz,t):
    # Directions reflected in the water. A blue canopy is broken by
    # irregular hanging leaves around a much brighter patch of sun.
    x=2.*nx*nz
    y=2.*ny*nz
    z=2.*nz*nz-1.
    pa=.124*math.sin(3.31*t)+.072*math.sin(4*t+.9)
    pb=.127*math.cos(2.41*t)+.116*math.sin(3.7*t+.31)
    x,z=x*math.cos(pa)+z*math.sin(pa),z*math.cos(pa)-x*math.sin(pa)
    y,z=y*math.cos(pb)+z*math.sin(pb),z*math.cos(pb)-y*math.sin(pb)
    w=sin(x*8.+y*3.+z*7.+.27*t)+.44*sin(x*17.+y*13.-z*18.)
    w+=.21*cos(28.*x-24.*y+36.*z)+.074*sin(45*x+68*y-41*z)
    w+=.045*cos(105*x+68*y+83*z)
    skywin=smooth(.13,.43,-y+.37*z+.17*w)
    broad=1.12*exp(-1.7*(x+.2)**2-2.1*(y+1.)**2)
    tree=smooth(-.35,.24,w+.43*sin(10*x+4*z))
    radiance=skywin*(.24+broad)*(.47+.84*tree)
    sun=exp(-42.*(x+.55)**2-52.*(y+.70)**2-51.*(z-.49)**2)
    slit=exp(-65.*(x+.12)**2-56.*(y+.87)**2-52.*(z-.47)**2)
    streak=exp(-18.*(x+.52)**2-10.*(y+.70)**2-82.*(z-.50)**2)
    rim=exp(-93.*(z+.67)**2)*smooth(.01,.71,x+.39*y+.19*w)
    breaks=smooth(-.31,.23,w+.53*cos(9*x+6*z))
    hot=410.*sun**18+(55.*sun+32.*streak+39.*slit)*(.21+.79*breaks)
    hot+=14.*exp(-27.*(x+.81)**2-29.*(y+.57)**2-56.*(z-.21)**2)*tree
    hot+=14.*exp(-9.*(x+.1)**2-29.*(y+.88)**2-46.*(z+.43)**2)*tree
    gold=13.*rim*exp(-7.*(x-.68)**2-12.*(y-.42)**2)*(.18+.83*tree)
    return torch.stack((.018+.45*radiance+hot+gold,
                        .035+.83*radiance+hot*.997+gold*.62,
                        .046+1.27*radiance+hot*.96+gold*.27))


def water(relief,mip,rgb,coc,xx,yy,t,group,neck,h):
    # Curvature and clipping use an implicit ellipsoid. Derivatives of
    # the smooth maximum give the slope of the joined liquid surface.
    x0=max(0,int(min(x-r*1.56 for x,y,r,e,f in group)*h))
    x1=min(len(xx),int(max(x+r*1.75 for x,y,r,e,f in group)*h)+1)
    y0=max(0,int(min(y-r*1.47 for x,y,r,e,f in group)*h))
    y1=min(len(yy),int(max(y+r*1.74 for x,y,r,e,f in group)*h)+1)
    x=xx[None,x0:x1].expand(y1-y0,-1)
    y=yy[y0:y1,None].expand(-1,x1-x0)
    field=None
    for px,py,r,e,f in group:
        dx=x-px
        dy=(y-py)/FLAT
        a=(1.-e)*dx-f*dy
        b=(1.+e)*dy-f*dx
        new=r*r-a*a-b*b
        side=.087*dx-.186*dy
        sx=a*(1.-e)-b*f
        sy=(b*(1.+e)-a*f)/FLAT
        if field is None:
            field,nx,ny,rad,tilted=new,sx,sy,r,side
        else:
            alpha=sat(.5+.5*(new-field)/neck)
            field=field+alpha*(new-field)+neck*alpha*(1.-alpha)
            nx=nx+(sx-nx)*alpha
            ny=ny+(sy-ny)*alpha
            rad=rad+(r-rad)*alpha
            tilted=tilted+(side-tilted)*alpha
    dz=sqrt(field.clamp_min(1e-9))
    inv=torch.rsqrt(nx*nx+ny*ny+dz*dz+1e-9)
    nx,ny,nz=nx*inv,ny*inv,dz*inv
    eta=1./1.333
    k=sqrt(1.-eta*eta*(1.-nz*nz))-eta*nz
    height=dz+(.775+.063*math.sin(t*4.3))*rad+tilted
    step=height*k/(eta+k*nz)
    # Tilted optical axis and Snell deflection. The second sample reads
    # the same relief as the unobstructed ray at its new intersection.
    ax=.038+.022*math.sin(3.4*t)
    ay=.111+.036*math.cos(2.74*t+.15)
    wx=x-step*nx+ax*height
    wy=y-step*ny+ay*height
    trans,z=wing(relief,wx,wy,t,mip,h)
    env=sky(nx,ny,nz,t)
    fres=.024+.968*(1.-nz)**5
    right=nx*.50+ny*.866
    roll=1.-smooth(.15,.52,nz)
    foc=exp(-117.*(nz-.493+right*.084)**2)*smooth(.12,.95,right)
    body=.42+.76*smooth(.25,.78,nz)-.239*roll
    body*=1.+.11*right
    body*=1.-.46*exp(-254.*(nz-.327)**2)
    color=trans*((1.-fres)*body)
    color+=env*fres
    sun=exp(-180.*(nz-.28)**2-37.*(right+.94)**2)
    color[0]+=.006+.127*foc+.27*sun
    color[1]+=.013+.231*foc+.34*sun
    color[2]+=.019+.317*foc+.41*sun
    # The light is deflected away from the near margin of contact, and
    # compressed into a thin, leaky caustic at the far footprint.
    v=rgb[:,y0:y1,x0:x1]
    blur=coc[y0:y1,x0:x1]
    sd=-field/(2.*rad)
    g=sd/rad
    off=g-.11*right-.058
    edge=exp(-g.clamp_min(0)*29.)
    dark=1.-.78*(1.-smooth(.02,.44,off))
    dark*=1.-.59*edge
    caustic=exp(-172.*(g-.014-.089*right)**2)*smooth(.61,.98,right)
    v.mul_(dark+caustic*.93)
    v[0].add_(.116*caustic)
    v[1].add_(.062*caustic)
    v[2].add_(.015*caustic)
    cover=sat(.5-h*sd)
    blur.mul_(1.-smooth(.034,0.,sd))
    return v,color,cover,blur,cover*(.22+1.2*roll)


def blur_post(rgb,coc,h):
    # Multi-scale lens footprint. In-focus detail is left unobstructed.
    image=rgb
    low=rgb
    glow=None
    for i in range(4):
        low=F.avg_pool2d(low,2,2,ceil_mode=True)
        up=F.interpolate(low[None],size=rgb.shape[-2:],mode='bilinear',align_corners=False)[0]
        image=image.lerp(up[0:3],sat((coc/2**i-.32)/.76))
        if i==2:glow=up
    # Luminous glints bloom over a small number of neighbouring scales.
    bright=(glow-.47).clamp_min(0.)
    halo=F.avg_pool2d(bright,12,12,ceil_mode=True)
    halo=F.avg_pool2d(halo,3,1,1)
    halo=F.interpolate(halo[None],size=image.shape[-2:],mode='bilinear',align_corners=False)[0]
    image+=.041*glow+.13*bright+.175*halo
    # Film response: lifted shoulder for specular flashes and a dense toe.
    a=(image*(2.51*image+.03))/(image*(2.43*image+.59)+.14)
    return (sat(a)**.469*255.+.5).to(torch.uint8).permute(1,2,0).contiguous()


def build(width,height,final):
    relief=wing_relief(height,final)
    mip=F.avg_pool2d(relief,6,6)
    xx=(torch.arange(width)+.5)/height
    yy=(torch.arange(height)+.5)/height
    def sample(t):
        droplets,neck=drops(t)
        px,py,_,_,_=droplets[0]
        rgb=torch.empty(3,height,width)
        coc=torch.empty(height,width)
        for row in range(0,height,192):
            y=yy[row:row+192,None]
            x=xx[None,:]
            wing_color,z=wing(relief,x,y,t)
            dx=x-px
            dy=y-py
            fall=exp(-.63*((x-.87)**2+1.4*(y-.475)**2))
            shaft=exp(-1.67*dx*dx-2.05*dy*dy)
            sunlit=.81+.19*cos(6*x+4*y+1.49*t+1.3*sin(5*y-t))
            wing_color*=(.28*fall+.61*shaft+.056)*sunlit
            rgb[:,row:row+192]=wing_color
            focus=(.45+11.*(dy*.96-.34*dx+.174*dx**2+z)**2+1.42*dx**2+1.2*dy**2)
            coc[row:row+192]=focus*(height/1080)
        # Lay down all contact shadows before compositing the water.
        layers=[]
        if neck:
            layers.append(water(relief,mip,rgb,coc,xx,yy,t,droplets[:2],neck,height))
            droplets=droplets[2:]
        for drop in droplets:
            layers.append(water(relief,mip,rgb,coc,xx,yy,t,[drop],0.,height))
        for dst,col,a,focus,defocus in layers:
            dst.lerp_(col,a)
            focus.add_(defocus)
        return rgb,coc

    def draw(t):
        rgb,coc=sample(t)
        if final:
            # A short shutter keeps the fine ribs legible in motion.
            rgb.mul_(.42)
            for offset in [-.113,.113]:
                radiance,_=sample(max(0.,min(5.99999,t+offset/24.)))
                rgb.add_(radiance,alpha=.29)
        return blur_post(rgb,coc,height)
    return draw
