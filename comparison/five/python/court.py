"""Striped arcades, glazed tiles and water for The Rose Court."""
from math import sin,cos,pi,tau,sqrt
from random import Random
import numpy as np
from PIL import Image,ImageFilter
from ink import Canvas
from stage import Stage,v

H=Stage.horizon
ORIGIN=Stage.floor
BACK=540

def mix(a,b,t):
    return tuple(x+(y-x)*t for x,y in zip(a,b))

def column(d,x,y,foot,k,lit=True):
    r=31*k
    # Painted marble, paired mouldings and water-gilt capitals.
    light=(249,218,155) if lit else (177,142,106)
    shade=(100,68,53) if lit else (53,57,62)
    dark=(34,61,63)
    def relief(y0,h,w,a,b):
        d.grad((x-w,0,x+w,0),(0,b),(.17,mix(a,b,.32)),(.31,a),(.61,mix(a,b,.24)),(.9,b),(1,mix(a,b,.36)))
        d.box(x-w,y0,2*w,h)
    relief(y,foot-y,r,light,shade)
    d.line([(x-r*.73,y),(x-r*.73,foot)],(*light,.73),2.5*k)
    for i in range(5):
        X=x+r*(-.93+.41*i)
        d.line([(X,y+43*k),(X,foot-47*k)],(67,51,32,.21),1.36*k)
    for i,(z,h,w) in enumerate([(0,10,1.87),(10,9,1.69),(18,25,1.46),(43,9,1.27),(52,4,1.05)]):
        relief(y+z*k,h*k,w*r,light if i!=2 else (64,119,111),shade if i!=2 else dark)
    for j in range(-3,4):
        a=x+j*11*k
        d.poly([(a,y+39*k),(a-5*k,y+31*k),(a,y+21*k),(a+5*k,y+31*k)],(228,172,82))
    for i,(z,h,w) in enumerate([(7,7,1.78),(17,10,1.63),(38,21,1.46),(47,10,1.33),(53,5,1.17)]):
        relief(foot-z*k,h*k,w*r,light if i!=2 else (68,139,127),shade if i!=2 else dark)
    for j in range(-3,4):
        a=x+j*11*k
        d.line([(a-4*k,foot-31*k),(a,foot-23*k),(a+4*k,foot-31*k)],(212,181,114),k*2.43)
    d.box(x-r*1.82,foot-2*k,r*3.64,3*k,(31,52,51))

def arch(d,centre,spring,radius,ry,trim,m,light):
    def point(q,distance):
        return centre+(radius+distance)*cos(q),spring-(ry+distance)*sin(q)
    def arc(a,b,c=0,n=18):
        return [point(a+(b-a)*j/n,c) for j in range(n+1)]
    warm=(255,225,170)
    rust=(187,80,53)
    shadow=(79,55,55)
    dark=(33,58,67)
    d.poly(arc(0,pi,-.24*trim,64)+arc(pi,0,trim*1.29,64),dark)
    for j in range(m):
        a,b=pi*j/m,pi*(j+1)/m
        amt=.19+.36*light+.21*sin(a+1.1)
        c=mix(shadow,warm if j%2==0 else rust,amt+.18)
        d.poly(arc(a,b,-trim*.13,4)+arc(b,a,trim*.015,4),mix(dark,c,.48))
        d.poly(arc(a,b,0,4)+arc(b,a,trim,4),c)
        d.line([point(a,.03*trim),point(a,.97*trim)],(50,49,48,.52),max(.54,trim*.033))
    for a,q,c in [(-.24,.07,(198,163,100)),(-.02,.068,(241,187,101)),(.998,.066,(226,185,115)),(1.115,.061,(194,115,55)),(1.245,.046,(248,222,157))]:
        d.line(arc(0,pi,trim*a,95),c,trim*q)
    for j in range(m*2):
        u=pi*(j+.5)/(m*2)
        x,y=point(u,trim*1.121)
        d.circle(x,y,trim*.054,(241,202,112))

def cypress(d,x,y,h,col,r):
    d.line([(x,y),(x,y-h*.69)],(59,53,35),h*.034)
    for i in range(103):
        q=r.uniform(.22,.98)
        w=(1-q)**.53*h
        xx=x+r.uniform(-.103,.103)*w
        yy=y-q*h
        d.oval(xx,yy,r.uniform(.018,.051)*w,.083*h,mix(col,(217,214,98),r.uniform(.04,.46) if xx<x else r.uniform(.01,.24)),r.uniform(-.26,.26))

def foliage(d,x,y,radius,seed,roses=False):
    r=Random(seed)
    for i in range(310):
        q=r.random()**.6
        a=r.random()*tau
        xx=x+radius*q*cos(a)
        yy=y+radius*q*.75*sin(a)
        c=mix((21,69,56),(201,191,77),r.uniform(.07,.58)*(.85-.55*sin(a)))
        d.oval(xx,yy,r.uniform(.03,.098)*radius,r.uniform(.025,.043)*radius,c,r.uniform(-pi,pi))
        if i%12==0 and roses:
            d.circle(xx,yy,radius*.041,(151,34,51))
            d.circle(xx-radius*.012,yy-radius*.021,radius*.031,(238,94,82))

def pot(d,x,y,k,seed):
    d.push()
    d.translate(x,y)
    d.scale(k)
    d.oval(0,-3,37,7,(16,45,47))
    d.grad((-40,0,40,0),(0,(92,60,39)),(.23,(240,142,79)),(.77,(156,61,40)),(1,(95,49,37)))
    d.poly([(-35,-66),(-46,-31,-30,-9,-15,0),(15,0),(34,-9,45,-44,35,-66)])
    for i,c in enumerate(((208,156,81),(89,55,35),(201,158,83))):
        d.box(-41,-73+6*i,82,6,c)
    for i in range(23):
        a=tau*i/23
        x1=cos(a)*62
        y1=-131+49*sin(a)
        d.poly([(0,-71),(x1*.49,-120,x1*.64,y1-34,x1,y1),
                (x1*.77,y1-11,x1*.42,-97,0,-71)],(17+26*i%54,66+i*6%63,61))
    d.pop()
    foliage(d,x,y-126*k,61*k,seed,True)

def lantern(d,x,y,k):
    d.push()
    d.translate(x,y)
    d.scale(k)
    d.line([(0,-220),(0,-58)],(77,52,30),3)
    d.poly([(0,-67),(-26,-36),(-19,27),(0,42),(20,27),(27,-36)],(61,46,33))
    d.poly([(-22,-34),(-17,21),(15,21),(20,-34)],(255,194,79))
    for i in (-15,-5,5,15):
        d.line([(i,-35),(.71*i,22)],(111,65,28),3)
    d.box(-28,-39,56,6,(173,101,38))
    d.circle(0,44,5,(180,125,52))
    d.pop()

def rear(d):
    r=Random(802)
    d.grad((0,0,0,548),(0,(95,164,183)),(.65,(181,218,208)),(1,(250,226,159)))
    d.paint()
    for i in range(168):
        x=r.uniform(-40,1930)
        h=r.uniform(296,487)
        d.box(x,h,86,564-h,mix((224,178,120),(255,232,168),r.random()))
        d.box(x,h-3,94,9,(236,203,153))
    for i in range(25):
        x=82*i
        y=327+39*sin(i*.76)+16*cos(i*3.1)
        d.box(x-32,y,91,545-y,mix((232,163,98),(254,227,167),.81+.13*cos(i)))
        d.box(x-36,y,99,7,(213,164,103))
        d.box(x-36,y-3,99,5,(253,230,158))
        for j in range(2):
            x0=x+31*j-12
            d.box(x0,y+43,20,47,(174,136,91))
            d.oval(x0+10,y+44,10,12,(174,136,91))
            d.line([(x0+10,y+33),(x0+10,y+97)],(234,179,110),3)
        d.box(x-20,y+89,72,7,(205,147,80))
    for x in (110,359,539,715,802,1126,1170,1390,1451,1701):
        cypress(d,x,541,r.uniform(124,286),(40,91,66),r)
    for i in range(24):
        x=80*i
        foliage(d,x,524,r.uniform(46,112),69*i)
    # Sunlit garden haze, leaving a soft field behind the dancer.
    d.grad((960,372,0,960,372,499),(0,(252,232,176,.55)),(1,(255,234,196,0)))
    d.circle(960,372,499)
    d.box(0,518,1920,26,(170,154,123))
    d.box(0,516,1920,7,(249,216,150))
    for i in range(-3,4):
        x=960+402*i
        q=344
        r1=164
        # Geometric spandrels above the arcade.
        arc=[(x+r1*cos(pi*i/66),q-205*sin(pi*i/66)) for i in range(67)]
        d.poly(arc+[(x-202,q),(x-202,-10),(x+202,-10),(x+202,q)],(59,97,99))
        for u in range(15):
            for j in range(5):
                a=x-188+u*27
                b=j*25+8
                d.line([(a-11,b),(a,b-11),(a+11,b),(a,b+11),(a-11,b)],(204,184,118,.38),1.7)
        arch(d,x,q,r1,205,32,21,.71)
        for s in (-1,1):
            d.box(x+s*194-11,q-3,22,203,(43,63,62))
            column(d,x+s*174,q,541,.518,True)
    for j in (0,1):
        d.box(0,45+j*43,1920,8,(204,160,77))
        d.box(0,58+j*43,1920,4,(42,75,74))
    for x in (694,1230,1778,143):
        pot(d,x,538,.53,x)

def arcade(d):
    # Oblique side arcades and concentric transverse arches.
    for j,R in enumerate((248,383,556,783)):
        spring=H-R*.273
        foot=H+R*.552
        k=R/472
        trim=R*.113


        for side in (-1,1):
            x=960+side*R
            if j:
                prev=(248,383,556)[j-1]
                a=960+side*prev
                y1=H-prev*.273
                # Recessed vault over each bay, with a small pendant lantern.
                ctr=(a+x)/2
                rad=abs(R-prev)*.448
                ht=97+j*38
                archway=[(ctr+rad*cos(pi*i/42),spring-ht*sin(pi*i/42)) for i in range(43)]
                d.poly(archway+[(min(a,x),spring),(min(a,x),-6),(max(a,x),-6),(max(a,x),spring)],(45+8*j,72,72))
                d.grad((0,spring-ht,0,spring+48),(0,(15,51,54,.86)),(.65,(39,86,79,.47)),(1,(77,99,70,0)))
                d.poly(archway+[(ctr-rad,spring+50),(ctr+rad,spring+50)])
                arch(d,ctr,spring,rad,ht,trim*.341,13,.76)
                lantern(d,ctr,spring-42,k*.48)
            column(d,x,spring-1,foot,k,side==-1)
            if j in (1,3): pot(d,x+side*61*k,foot+4*k,k*.74,int(x))
        # Weight and carved highlights on the vault itself.
        arch(d,960,spring,R,R*.871,trim,31,.89 if j%2==0 else .58)
    for side in (-1,1):
        x=960+side*795
        # Slender climbing vines turn around the marble, disappearing at the back.
        rng=Random(629+side*91)
        for k in range(3):
            def vine(y):
                return x+side*(52*sin(y*.016+k*.57)+k*5-7)
            for i in range(90):
                y=710-i*7.7
                xx=vine(y)
                if cos(y*.016+k*.57)<-.31: continue
                d.line([(xx,y),(vine(y-7.9),y-7.9)],(46,69,38),4.7-k*1.1)
                for j in (-1,1):
                    size=rng.uniform(8,19)
                    d.oval(xx+j*size*.6,y+7,size,.37*size,(54+rng.random()*45,95+rng.random()*55,37),j*.79)
                if i%13==5:
                    for m in range(6):
                        a=tau*m/6
                        d.oval(xx+6*cos(a),y+6*sin(a),10,6,(160+8*m,32,57),a)
                    d.circle(xx,y,6,(98,27,39))
        for i in range(10):
            y=48*i-48
            foliage(d,x+side*(51*sin(i*.84)+18),y,94-i*4,280+i+side*19,True)

def stone(X,Y):
    # Intersect the camera rays with the tile bed beneath the sheet of water.
    rel=np.maximum(Y-H,1)
    wx=(X-960)*Stage.h/rel
    wz=Stage.D-Stage.f*Stage.h/rel
    u=wx/.562
    z=wz/.562
    a=np.abs(u-np.rint(u))
    b=np.abs(z-np.rint(z))
    light=.67+.27*np.sin(.21*wx+1.32*wz)+.08*np.cos(wx*4.27)
    color=v(122,165,151)+light[...,None]*v(75,50,31)
    edge=np.minimum(a,b)
    joint=1-np.clip(edge*71,0,1)
    color*=1-.34*joint[...,None]
    tile=np.maximum(a,b)<.18
    star=((a+b)<.211)|tile
    inset=((a+b)<.159)|((a<.135)&(b<.135))
    color=np.where(star[...,None],v(197,146,82),color)
    color=np.where(inset[...,None],v(41,102,107),color)
    center=(a+b)<.092
    color=np.where(center[...,None],v(228,206,145),color)
    for offset in (.11,.119):
        color*=1-.103*np.exp(-((edge-offset)/.005)**2)[...,None]
    # Dappled cast shadows from left arcade, crossing diagonally.
    shadow=np.clip((abs(wx-.54*wz-1.08)-1.62)*3.46,0,1)
    arcade_shade=0
    for x in (-1.98,1.98):
        for z in (-.46,-3.49,-7.50,-13.3):
            q=wx-x
            line=(wz-z+.59*q+.085*np.sin(q*3))/.29
            arcade_shade+=np.exp(-line**2)*np.exp(-((q-.89)/1.67)**2)*np.clip(7*q+.5,0,1)
    shade=.28*shadow+.21*np.clip((.35-wz)*.26,0,1)+.42*arcade_shade
    color*=1-shade[...,None]
    color+=(.6+.4*light)[...,None]*v(10,12,6)
    return color,wx,wz

def make_court(w,h):
    d=Canvas(w,h)
    rear(d)
    art=d.image()
    a=Canvas(w,h)
    arcade(a)
    cover=a.image(True)
    art.paste(cover,(0,0),cover)
    shafts=Canvas(w,h)
    shafts.grad((-62,25,0,-62,25,1170),(0,(255,229,162,.43)),(.51,(255,209,138,.15)),(1,(254,231,184,0)))
    shafts.paint()
    for x in (14,54,327,516):
        shafts.poly([(x,-10),(x+62,-10),(x+683,680),(x+429,680)],(255,239,199,.066))
    streak=shafts.image(True)
    art.paste(streak,(0,0),streak)
    art=art.filter(ImageFilter.GaussianBlur(max(.35,w/1920*1.49)))
    start=int(BACK*h/1080)
    X=((np.arange(w,dtype='f')+.5)*1920/w)[None,:]
    Y=((np.arange(start,h,dtype='f')+.5)*1080/h)[:,None]
    tiles,wx,wz=stone(X,Y)
    source=np.asarray(art)
    shade=np.asarray(cover.getchannel(3))[start:].astype('f')/255.
    # Baseline for the reflections of the four rows of stonework.
    b=BACK+.55*np.maximum(0,abs(X-960)-198)
    def shot(t,actor,flare):
        # Capillary waves radiate from the fixed pivot and the landing shoe.
        ring=np.zeros_like(wx)
        distance=np.sqrt(wx**2+wz**2)
        for hit in (.04,1.11,1.49,1.88,2.63,3.23,3.98,4.53,4.91):
            age=t-hit
            if not 0<=age<2.16: continue
            d=distance if hit<4.9 else np.sqrt((wx-.314)**2+(wz-.025)**2)
            x=d-age*1.156
            ring+=np.exp(-((x+.047)/.119)**2)*np.cos(72*x)*min(age/.097,1)*(1-age/2.16)
        small=np.sin(wx*19.3+wz*32+4.2*t)+np.sin(wx*12.1-wz*41+3.5*t)
        swell=np.sin(wx*8.7+wz*15.6+2.9*t)+.45*np.sin(wx*29+wz*46+4.2*t)
        qx=(X+2.44*small+3.12*swell+6*ring)
        qy=(3.2*small+5.8*swell+17*ring)
        ix=np.int32(qx*w/1920).clip(0,w-1)
        iy=np.int32((2*b-Y+qy)*h/1080).clip(0,h-1)
        reflected=source[iy,ix].astype('f')
        ref=np.clip(.58-.00069*(Y-BACK),.235,.65)
        target=tiles+(reflected-tiles)*ref[...,None]
        # Warm shadow cast behind the dress.
        width=.54+.51*flare
        shadow=np.exp(-((wx-.16)/width)**2-((wz+.24)/(.52+flare*.45))**2)
        shadow+=1.13*np.exp(-(wx/.123)**2-(wz/.19)**2)
        shadow+=.84*np.exp(-((wx-.32)/.136)**2-(wz/.224)**2)*(1-np.clip(flare*2,0,1))
        target*=1-.27*shadow[...,None]
        # The reflected figure is compressed by the shallow rippling water.
        c=np.asarray(actor)
        iy=np.int32((ORIGIN-(Y-ORIGIN)*1.68+qy*.76)*h/1080).clip(0,h-1)
        mirror=c[iy,ix]
        alpha=(mirror[...,3]/255.*.635*np.clip((Y-ORIGIN+4)*.25,0,1)).astype('f')
        target+=(mirror[...,:3]-target)*alpha[...,None]
        flicker=np.clip(small-.91,0,1)**3
        target+=flicker[...,None]*v(24,30,17)
        target+=ring[...,None]*v(87,89,76)
        target+=np.clip(-ring,0,1)[...,None]*v(33,33,29)
        bg=source.copy()
        bg[start:]=np.uint8(np.clip(target+(source[start:]-target)*shade[...,None],0,255))
        out=Image.fromarray(bg)
        out.paste(actor,(0,0),actor)
        return out
    return shot
