"""A mirror-black ferrofluid surface under a travelling double pole."""
from optics import *

def surface(f,zaxis,angle,t):
    h,w=f.h,f.w
    x=f.x
    z=zaxis
    # Capillary waves are carried across the oil independently of the field.
    y=.0031*np.sin(x*19+16*t+z*13)*np.cos(z*16+4*t)
    y+=.0016*np.sin(x*34+7*t+z*7)*np.cos(z*37+9*t)
    y+=.0013*np.cos(z*71-t*14)
    zstep=float(z[1,0]-z[0,0])
    centres=f.memo('centres',lambda:rs(713).random((19,17,4)).tolist())
    for j in range(-7,9):
        for i in range(-6,7):
            a,b,c,d=centres[j+8][i+7]
            u=(i+.50*(j%2))*.313+.019*(a-.5)
            v=j*.266+.027*(b-.5)
            qx,qz=turn(u,v,angle)
            qx+=.023*sin(8*t)
            qz+=.023*sin(4*t)+.095
            # Pursuit, approach, gathering and release along two magnetic paths.
            p=-.627+1.34*t
            k1=m.exp(-((u-p)/.547)**2-((v-.09*sin(7*t))/.479)**2)
            k2=m.exp(-((u+.34*cos(6*t))/.282)**2-((v+.62-.80*t)/.336)**2)
            strength=.83*k1+.32*k2
            # A brief concentrated pulse pulls the central spire clear.
            if i==0 and j==0:
                strength+=.66*m.exp(-((t-.54)/.122)**2)
            if j==0 and i==0: strength+=.312*ss(.247,.50,t)*(1-ss(.622,.834,t))
            strength=float(strength)
            peak=.034+.019*sin(t*9+i*.63-j*.86)+strength*.334+.027*c
            if qz>.87:peak*=.24+.76*float(ss(1.21,.87,qz))
            radius=.169+.046*strength
            # A fluid ridge leans slightly toward its neighbours.
            extent=radius*1.43
            x0=max(0,int((qx-extent)*h+w*.5))
            x1=min(w,int((qx+extent)*h+w*.5+1))
            y0=max(0,int((qz-extent-z[0,0])/zstep))
            y1=min(z.shape[0],int((qz+extent-z[0,0])/zstep+1))
            if x0>=x1 or y0>=y1:continue
            X=(x[:,x0:x1]-qx)/radius
            Z=(z[y0:y1]-qz)/radius
            rr=X*X+Z*Z
            lean=(.062+.07*strength)*np.maximum(0,1-rr)**2
            rr=(X+lean*sin(7*t+3*a))**2+(Z+lean*cos(8*t+3*c))**2
            # Rounded cone tip and a meniscus that meets the neighbouring base.
            R=np.sqrt(rr+.0047+.006*b)
            profile=np.maximum(0,1.0-R*.857)
            y[y0:y1,x0:x1]+=peak*profile*profile*(.92+.37*R)
    return y

def frame(f):
    t=f.t
    pitch=.368+.085*sin(3.64*t+.22)
    ct,st=cos(pitch),sin(pitch)
    # z grows towards the camera. Perspective is deliberately subdued,
    # as in a telecentric macro lens focused just inside the central ridge.
    h,w=f.h,f.w
    z=np.linspace(-2.23,1.73,int(h*1.96),dtype=F)[:,None]
    Zstep=z[1,0]-z[0,0]
    y=surface(f,z,.076+.44*(t-.5),t)
    sensor=(z*st-y*ct+.095+.5)*h-.5
    # For each camera ray, choose the closest crossing of the height field.
    # A cumulative maximum resolves self-occlusion, including the needle tips.
    row=np.clip(np.ceil(sensor),0,h).astype(np.int32)
    top=np.zeros((h+1,w),np.int32)
    xi=np.arange(w,dtype=np.int32)
    np.maximum.at(top,(row,xi),np.arange(len(z),dtype=np.int32)[:,None])
    iz=np.maximum.accumulate(top[:-1],axis=0)
    iz=np.minimum(iz,z.shape[0]-2)
    # Reconstruct location and normal between the two samples that straddle a ray.
    lower=sensor[iz,xi]
    upper=sensor[iz+1,xi]
    mixf=sat((np.arange(h,dtype=F)[:,None]-lower)/np.maximum(.0001,upper-lower))
    zx,xx=np.gradient(y,float(Zstep),1/h)
    nx=-mix(xx[iz,xi],xx[iz+1,xi],mixf)
    nz=-mix(zx[iz,xi],zx[iz+1,xi],mixf)
    d=z[0,0]+(iz.astype(F)+mixf)*Zstep
    ny=1/np.sqrt(1+nx*nx+nz*nz)
    nx*=ny;nz*=ny
    ndv=st*ny+ct*nz
    rx=2*ndv*nx
    ry=2*ndv*ny-st
    rz=2*ndv*nz-ct
    # Three long studio reflectors and a narrow blue return. Angular width
    # controls the sharpened bands on the liquid. Below-horizon rays go dark.
    a=np.arctan2(rx,rz)
    hot=gauss((ry-.47-.14*rx)*4.96)
    key=gauss((a+.82-.51*sin(t*6)+.20*d)*4.17)*ss(-.23,.31,ry)
    accent=gauss((a+.65-.51*sin(t*6)+.20*d)*14.9)*ss(-.17,.21,ry)
    arc=gauss((ry-.15+.26*rx)*12.9)*ss(.44,-.64,rz)
    returnLight=gauss((rx-.67+.18*ry+.097*cos(t*8))*7.52)*ss(-.37,.13,ry)
    counter=gauss((ry-.84+.1*rx)*11.2)*ss(.61,-.74,rz)
    bloom=gauss((a+2.42-.39*t)*2.66)*ss(.08,.836,ry)
    fs=ss(-.2,.25,ry)
    grazing=sq(1-sat(ndv))*.72
    body=(.28+.73*fs)*(.57+.52*grazing)
    steel=(4+14*body,5+14*body,8+21*body)
    c=add(steel,tint((107,156,166),hot*fs*.46+grazing*.34))
    c=add(c,tint((46,166,221),returnLight+.36*counter))
    c=add(c,tint((252,79,39),key*1.12+bloom*.75))
    c=add(c,tint((251,188,128),accent+arc+.52*counter))
    c=add(c,tint((44,44,77),ss(.28,.04,ny)))
    # Focus follows the poles toward the front edge of the slide.
    dist=np.abs(d-.081-.21*(t-.39))
    dof=ss(.124,.701,dist)
    f.data=ink(blur(c,.51),blur(c,f.h*.0112),dof)
    return f.print(.205,1.03,.91,192,.014)
