"""Safelight, developing bath, perforated film, enlarger lens and wet worktop."""
from light import *

def desk(f):
    worktop(f)
    strip(f,False)
    strip(f,True)

def worktop(f):
    p=f.full
    x,y=p.xy()
    a,b=turn(x,y,-.09)
    grain=texture(a,b,522)
    brushed=texture(a*.077,b,1050)
    seam=rim(np.sin(11.2*b+.73),0,.029)
    warm=1.66*bell(hypot((x+1.13)*1.5,(y+.41)*1.28))
    pale=.81*bell(hypot((x-.93)*2.8,(y+.16)*1.8))
    streak=bell((y+.31*x+.17)*6.4)
    value=1+.097*grain+.091*brushed-.52*seam
    c=add((11,7,12),tint((83,14,2),(.32+warm+streak*.46)*(1-.87*f.blue)))
    c=add(c,tint((17,33,64),(.21+.51*f.blue+pale)*(.32+f.blue)))
    c=add(c,tint((47,21,5),pale*(1-f.blue)))
    for dst,col in zip(p.c,c):dst[:]=col*value

def strip(f,bottom):
    t=f.t
    sx,sy=(.19,.828) if bottom else (.515,-.758)
    p=f.patch(sx,sy,1.29,.331,.01)
    if not p:return
    X,Y=p.xy(.01)
    x,y=turn(X-sx,Y-sy,.071 if bottom else -.113)
    bend=3.82*x-.023*t+1.87 if bottom else 3.92*x+.026*t
    y-=(.092 if bottom else .071)*np.sin(bend)
    lens=(x+.193)/.391
    i=np.floor(lens)
    u=lens-i-.5
    v=y/.231
    d=box(x,y,1.017,.145,.008)
    p.shade(1-.69*gate(d-.022,.036))
    q=x/.0489
    hole=box((q-np.floor(q)-.5)*.0489,np.abs(y)-.12,.012,.008,.003)
    edge=gate(np.maximum(d,-hole),p.aa)
    wind=np.sin(bend)
    del X,Y,q
    c=tint(ink((128,53,19),(39,60,90),f.blue),.74+.33*wind+.085*texture(x,y))
    image=box(u,v,.477,.429,.025)
    # Miniature negative exposures of a horizon and the crescent moon.
    h=v-.073+.009*np.cos(9*u+.7*i)+.006*np.cos(64*u+i)
    ripple=np.sin(148*v+3.96*np.cos(12*u+i)+1.2*np.sin(51*u+7*i))
    grain=texture(x,y,528)
    values=.16+.29*(v+.54)+.071*grain
    mx=.16 if bottom else -.13
    xmo=u-mx+.084*i
    radius=hypot(1.67*xmo,v+.127-.016*i)
    phase=hypot(1.67*(xmo+.13+.059*i),v+.093-.012*i)
    values+=.18*fade(.005,-.008,h)+.11*bell(h/.015)
    values+=gate(radius-.167,.011)*(.13+.59*fade(.14,.18,phase))
    values+=.17*bell(radius/.261)
    values+=fade(-.003,.01,h)*(.092+.123*ripple+(.21+.16*ripple)*bell(xmo/.081))
    del lens,i,u,v,h,ripple,grain,xmo,radius,phase
    view=add((9,6,9),tint(ink((148,63,31),(71,91,128),f.blue),values))
    c=ink(c,view,gate(image,.007))
    del image,values,view
    spec=.53*bell((x+.13*wind+.34*y-.23)*13)+.26*bell((x-.43*y+.82)*20)
    spec+=rim(d,-.002,.002+p.aa)*.46+.28*rim(hole,.001,.002+p.aa)
    spec+=.35*bell((np.cos(bend)-.44)*6.2)+.06*bell((wind+.48)*13.)
    c=add(c,tint(ink((167,88,41),(85,168,239),f.blue),spec))
    p.over(c,edge)

def tray(f):
    t=f.t
    x0,y0=-1.349,.373
    p=f.patch(x0,y0,.514,.623,.043)
    if not p:return
    X,Y=p.xy(.043)
    x,y=turn(X-x0,Y-y0,-.123)
    d=box(x,y,.361,.514,.071)
    p.shade(1-.76*gate(d-.022,.049))
    grain=texture(x,y)
    edge=gate(d,p.aa)
    bright=ink((244,128,83),(113,185,244),f.blue)
    metal=ink((73,28,22),(32,52,73),f.blue)
    k=.33+1.52*rim(d,-.011,.006)+.64*rim(d,-.029,.0035)+.16*rim(d,-.045,.0042)
    k*=.66+.44*np.sin(9*x+16*y)+.061*grain
    steel=add(tint(metal,.61+.21*grain),tint(bright,k))
    # A broad reflected safelight is broken by moving capillary ripples.
    a=25*x-17*y+t*.116
    b=44*x+27*y-t*.156
    n=.035*np.sin(a)+.021*np.cos(b)
    m=.027*np.cos(a)+.027*np.sin(b)
    for ex,ey,phase in ((.157,-.20,14),(.224,.18,41),(.019,.064,73),(.239,-.13,110)):
        elapsed=t-phase
        if elapsed<0 or elapsed>58:continue
        dx,dy=x-ex,y-ey
        r=hypot(dx,dy)+1e-5
        wave=r-elapsed*.012
        pulse=.112*np.cos(wave*139)*bell(wave/.076)*np.exp(-r*4)*ease(0,3,elapsed)
        n+=dx/r*pulse
        m+=dy/r*pulse
    te=x+n+.095
    tf=y+m+.464
    r=hypot(te,tf)
    device=bell((te-.019)/.154)*bell(tf/.317)
    sheen=bell((x-m-y*.29-.126)/.075)
    gloss=1.65*device+.29*sheen+.44*rim(r,.28,.013)
    gloss+=.17*rim(r,.253,.008)+.12*rim(r,.33,.015)
    gloss+=.49*bell((x+.27*y-m*.8-n-.074)/.019)
    gloss+=.41*bell((x+.27*y-m*.8-n-.112)/.008)
    meniscus=rim(d,-.068,.007)*(1+.5*np.sin(49*x+23*y))
    c=add(ink((36,6,7),(7,22,49),f.blue),tint(ink((157,33,5),(44,88,158),f.blue),gloss))
    c=add(c,tint(bright,.39*meniscus+.17*device*np.sin(124*tf)))
    shade=.63+.37*fade(-.052,-.10,d)
    p.over(ink(steel,tint(c,shade),gate(d+.054,p.aa)),edge)
    # Steel print tongs laid on the rim, with rubber tips.
    X,Y=p.xy(.075)
    u,v=turn(X-x0-.085,Y-y0-.169,-.29)
    for sign in (-1,1):
        a=u+sign*(.044+.053*v)
        dist=box(a,v,.017,.275,.012)
        p.shade(1-.55*gate(dist-.008,.017))
        shine=.51+.37*np.sin(20*v+.3)+.47*rim(a,sign*.012,.0021)
        shine+=.16*np.cos(v*409)*fade(.064,.27,v)
        c=add((14,8,13),tint(bright,shine))
        p.over(ink(c,(19,12,14),fade(-.197,-.201,v)),gate(dist,f.pix))
        p.light(bright,.19*rim(a,-.009,.0025)*gate(dist,f.pix))
    d=box(u,v-.248,.072,.025,.011)
    p.over(tint(bright,.32+.64*rim(v,.234,.005)),gate(d,f.pix))

def barrel(f,lamp):
    t=f.t
    x0,y0,r=(-1.184,-.486,.289) if lamp else (1.188,.033,.278)
    slide=ease(46,81,t)
    if not lamp:y0+=.12*(1-slide)
    height=.189 if lamp else .111+.066*slide
    p=f.patch(x0,y0,r+.146,r+.222)
    if not p:return
    X,Y=p.xy()
    d=hypot(X-x0-.013,Y-y0-.038)
    p.shade(1-.77*gate(d-r-.029,.103))
    rgb=ink((211,117,67),(89,164,238),f.blue)
    metal=ink((55,20,10),(13,24,53),f.blue)
    for i in (0,1,2):
        X,Y=p.xy(height*(.12+.44*i))
        x=(X-x0)/r;y=(Y-y0)/r
        a=np.arctan2(y,x)
        rad=hypot(x,y)
        ref=.44+.28*np.sin(5*a+2.32)+.19*np.cos(9*a-.17)
        ref+=.49*bell((a+1.88)*4)+.69*bell((a-.343)*8)
        aa=f.pix/r
        step=1.052-i*.026
        grooves=.42+.43*np.cos(181*a+.018*t)
        p.over(tint(rgb,ref*(.084+.36*grooves+.29*rim(rad,step-.012,.008))),gate(rad-step,aa))
    tilt=.087*sin(.056*t)
    glint=ref*(.97*rim(rad,.91,.011)+.37*rim(rad,.838,.009)+.99*rim(rad,.752,.019))
    glint+=.14*rim(rad,.80,.034)*np.cos(232*a+tilt)
    p.over(add(tint(metal,.86*ref),tint(rgb,glint)),gate(rad-.956,aa))
    if lamp:
        # Curved ribs over the circular ruby safelight.
        u,v=turn(x,y,.49)
        ribs=.54+.26*np.sin(84*v+6*rad)+.11*np.sin(51*u)
        shade=1-.885*gate(np.abs(np.sin((v+.018*u*u)*8.72))-.183,.048)
        centre=1.44*bell((v-.091)*5.3)*bell((u+.13)*2.6)
        hot=(1.1+.34*ribs+centre)*(.94-.65*rad**2)
        live=1-.727*ease(57,83,t)
        c=((116+149*hot)*live,(8+38*hot**2)*live,(11+14*hot**2)*live)
        c=tint(c,shade)
        c=add(c,tint((83,142,192),.24*f.blue*rim(rad,.683,.008)))
        c=add(c,tint((185,65,22),live*.71*rim(v,-.413-.26*u,.056)))
        c=add(c,tint((225,31,9),.75*live*rim(rad,.633,.032)))
        p.over(c,gate(rad-.707,aa))
        p.light((224,39,11),live*(.58*rim(rad,.764,.015)+.23*bell(rad*1.28)))
    else:
        # The blades of an iris retract to expose a cool light source.
        k=ease(57,84,t)
        blade=(a+.64*k+.47*rad)*8/tau
        slot=blade-np.floor(blade)-.5
        iris=rad*np.cos(slot*pi*.25)-(.106+.298*k)
        leaf=.38+.26*slot+.55*rim(slot,-.484,.046)
        metal=add((5,9,16),tint(ink((116,57,43),(74,129,164),k),leaf))
        pupil=add((6,10,21),tint((133,234,334),k*(.58+.52*clip(1-rad*3))))
        lens=ink(metal,pupil,gate(iris,aa))
        spec=.29*rim(rad,.599,.016)+.31*rim(rad,.49,.013)
        spec+=.46*bell(hypot((x+.29)*3.4,(y+.43+.31*x)*15))
        spec+=.30*bell(hypot((x-.23)*4.3,(y-.421-.19*x)*29))
        lens=add(lens,tint((112,222,253),spec))
        lens=add(lens,tint((9,42,121),.23+k*bell(rad*1.49)))
        p.over(lens,gate(rad-.713,aa))
        p.light((54,153,246),bell(rad*2.34)*f.flash)
    for j in range(5):
        a=.48+tau*j/5
        u,v=turn(x-.867*cos(a),y-.867*sin(a),j*3.725)
        m=hypot(u,v)
        c=tint(rgb,(.25+.45*rim(m,.038,.008)-v*2.6)*fade(.002,.012,np.abs(v)))
        p.over(c,gate(m-.051,aa))
