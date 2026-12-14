"""Headwind. A miniature coast and a bird on a roadster, built entirely at render time."""
import bpy, math, random
import numpy as np
from math import pi,sin,cos,sqrt,atan2,asin
from mathutils import Vector, Matrix, Euler
from functools import lru_cache

TAU=pi*2
D=pi/180
rng=random.Random(5376123)
rand=rng.uniform
AX=(1,0,0)
AY=(0,1,0)
AZ=(0,0,1)
OR=(0,0,0)
ary=np.asarray
def vec(x,y,z):
    return np.stack(np.broadcast_arrays(x,y,z),axis=-1)
def unit(x):
    return x/np.maximum(1e-9,np.linalg.norm(x,axis=-1,keepdims=True))
def norm(x):
    return np.linalg.norm(x,axis=-1)
def sat(u):
    return np.clip(u,0,1)
def smooth(x):
    a=sat(x)
    return a*a*(3-2*a)
def S(x,a,b):
    return smooth((x-a)/(b-a))
def mix(a,b,u):
    a,b=ary(a),ary(b)
    return a+(b-a)*u
@lru_cache(None)
def c(h):
    t=ary([int(h[i:i+2],16) for i in (0,2,4)])/255.
    return np.where(t<=0.04045,t/12.92,((t+.055)/1.055)**2.4)
def rgb(v):
    return c(v) if isinstance(v,str) else ary(v)
def ramp(a,b,u):
    return mix(rgb(a),rgb(b),ary(u)[...,None])
def rot(v,axis,ang):
    return np.matmul(v,ary(Matrix.Rotation(float(ang),3,axis)).T)
def rail(p,t):
    # Interpolating cardinal spline with replicated end tangents.
    p=ary(p)
    q=np.concatenate(([p[0]*2-p[1]],p,[p[-1]*2-p[-2]]))
    h=sat(t)*(len(p)-1)
    k=np.minimum(np.int32(h),len(p)-2)
    h=(h-k)[...,None]
    a,b,g,d=q[k],q[k+1],q[k+2],q[k+3]
    return b+.5*h*((g-a)+h*((2*a-5*b+4*g-d)+h*(-a+3*b-3*g+d)))
def curve(p,n):
    return rail(p,np.linspace(0,1,n))
def grid(a,b,cycle=False):
    return np.linspace(0,1,a)[:,None],np.linspace(0,1,b,endpoint=not cycle)[None,:]
def source_material(name,rough=.5,metal=0,emit=0,sheen=0,plain=False):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    n=m.node_tree.nodes
    wire=m.node_tree.links.new
    n.clear()
    out=n.new("ShaderNodeOutputMaterial")
    ink=n.new("ShaderNodeVertexColor")
    ink.layer_name='dye'
    if plain:
        p=n.new("ShaderNodeEmission")
        wire(ink.outputs[0],p.inputs[0])
        p.inputs[1].default_value=emit
    else:
        p=n.new("ShaderNodeBsdfPrincipled")
        wire(ink.outputs[0],p.inputs["Base Color"])
        p.inputs['Roughness'].default_value=rough
        p.inputs['Metallic'].default_value=metal
        if sheen:
            p.inputs['Sheen Weight'].default_value=sheen
        if emit:
            wire(ink.outputs[0],p.inputs["Emission Color"])
            p.inputs["Emission Strength"].default_value=emit
    wire(p.outputs[0],out.inputs[0])
    return m
def empty(name,parent=None,loc=OR):
    o=bpy.data.objects.new(name,None)
    bpy.context.scene.collection.objects.link(o)
    o.parent=parent
    o.location=loc
    return o
@lru_cache(None)
def faces(n,m,closed=False,flip=False,ring=False):
    f=np.arange(n*m,dtype='i').reshape(n,m)
    a=f[:(n if ring else n-1),:(m if closed else m-1)]
    b=(a+m)%(n*m)
    j=np.where((a+1)%m==0,1-m,1)
    return np.stack([a,a+j,b+j,b] if flip else [a,b,b+j,a+j],axis=-1).reshape(-1,4).astype('i')
def mesh(name,v,quads,color,mats,mi,parent=None,smooth=True):
    v=ary(v,dtype='f').reshape(-1,3)
    q=ary(quads,dtype='i').reshape(-1,4)
    me=bpy.data.meshes.new(name)
    for m in mats:me.materials.append(m)
    me.vertices.add(len(v))
    me.vertices.foreach_set('co',v.ravel())
    me.loops.add(q.size)
    me.loops.foreach_set('vertex_index',q.ravel())
    me.polygons.add(len(q))
    me.polygons.foreach_set('loop_start',np.arange(len(q),dtype='i')*4)
    if len(mats)>1: me.polygons.foreach_set("material_index",ary(mi,dtype='i').ravel())
    if smooth:me.polygons.foreach_set("use_smooth",np.ones(len(q),dtype='?'))
    me.update(calc_edges=True)
    col=me.color_attributes.new(name='dye',type='FLOAT_COLOR',domain='POINT')
    dye=np.ones((len(v),4),dtype='f')
    dye[:,:3]=rgb(color).reshape(-1,3)
    col.data.foreach_set('color',dye.ravel())
    ob=bpy.data.objects.new(name,me)
    bpy.context.scene.collection.objects.link(ob)
    ob.parent=parent
    return ob
def deform(ob,v,col=None):
    me=ob.data
    me.vertices.foreach_set('co',np.asarray(v,dtype='f').ravel())
    if col is not None:
        dye=np.ones((len(me.vertices),4),dtype='f')
        dye[:,:3]=ary(col).reshape(-1,3)
        me.color_attributes['dye'].data.foreach_set('color',dye.ravel())
    me.update()
class Batch:
    def __init__(self):
        self.v=[];self.m=[];self.c=[];self.f=[];self.mi=[];self.N=0
    def add(self,v,q,col,mat=None):
        if mat is None: mat=satin
        a=ary(v,dtype='f').reshape(-1,3)
        self.v.append(a)
        self.c.append(np.broadcast_to(rgb(col),v.shape).reshape(-1,3))
        self.f.append(q+self.N)
        self.N+=len(a)
        if mat not in self.m:self.m.append(mat)
        self.mi.append(np.full(len(q),self.m.index(mat),dtype='i'))
    def surface(self,v,col,mat=None,closed=False,flip=False,ring=False):
        n,m=v.shape[-3:-1]
        f=faces(n,m,closed,flip,ring)
        if v.ndim>3:
            k=v.size//(3*n*m)
            f=(f+np.arange(k,dtype='i')[:,None,None]*m*n).reshape(-1,4)
        self.add(v,f,col,mat)
    def finish(self,name,parent=None,flat=False):
        return mesh(name,np.concatenate(self.v),np.concatenate(self.f),
                    np.concatenate(self.c),self.m,np.concatenate(self.mi),parent,not flat)
    def ball(self,pos,r,col,mat=None,n=24,m=14,angle=None):
        x=sphere(n,m)*r
        if angle is not None:x=x@ary(Euler(angle).to_matrix()).T
        self.surface(x+pos,col,mat,True)
    def line(self,p,r,col,mat=None,m=10,n=None,axis=None):
        if n is not None:p=curve(p,n)
        self.surface(tube(p,r,m,axis),col,mat,True)
    def ring(self,pos,R,r,col,mat=None,n=72,m=12,axis=AY,arc=(0,TAU),profile=None):
        u,v=grid(n,m,True)
        a=mix(*arc,u)
        p,q=plane(axis)
        radial=p*np.cos(a)[...,None]+q*np.sin(a)[...,None]
        if profile is None: profile=vec(r*np.cos(v*TAU),r*np.sin(v*TAU),0)
        else: profile=ary(profile)[None]
        x=pos+radial*(R+profile[...,0:1])+ary(axis)*profile[...,1:2]
        self.surface(x,col,mat,True)
    def block(self,p,size,col,mat=None,a=None,bevel=.012):
        h=ary(size)*.5
        r=min(bevel,min(h)*.85)
        corners=block_v*(h-r)+block_n*r
        if a is not None:corners=corners@ary(Euler(a).to_matrix()).T
        self.add(corners+p,block_q,col,mat)
@lru_cache(None)
def sphere(n,m):
    a,b=grid(m,n,True)
    a=(a-.5)*(pi-.0001);b=b*TAU
    return vec(np.cos(b)*np.cos(a),-np.sin(b)*np.cos(a),np.sin(a))
def plane(axis):
    p=ary(AX) if abs(axis[0])<.98 else ary(AY)
    d=unit(np.cross(axis,p))
    b=np.cross(d,axis)
    return b,d
def tube(p,r,m,axis=None):
    p=ary(p)
    u=unit(np.gradient(p,axis=0))
    if axis is None: axis=np.eye(3)[np.max(abs(u),axis=0).argmin()]
    x=unit(np.cross(u,axis))
    y=np.cross(x,u)
    if callable(r):r=r(np.linspace(0,1,len(p)))
    a=np.arange(m)*(TAU/m)
    return p[:,None]+ary(r).reshape(-1,1,1)*(x[:,None]*np.cos(a)[None,:,None]+y[:,None]*np.sin(a)[None,:,None])
def make_block():
    v=[];f=[];ni=[]
    for k in range(3):
        for s in (-1,1):
            u,t=np.meshgrid(np.linspace(-1,1,4),np.linspace(-1,1,4),indexing='ij')
            p=np.roll(vec(s,u,t*s),k,axis=2).reshape(-1,3)
            f.extend(faces(4,4)+len(v))
            v.extend(np.sign(p))
            ni.extend(unit(np.sign(p)*np.maximum(0,abs(p)-.5)))
    return ary(v),ary(f),ary(ni)
block_v,block_q,block_n=make_block()
def lathe(B,p,profile,col,mat=None,m=28):
    p=ary(p)
    t,r=ary(profile).T
    u=unit(p[1]-p[0])
    v,w=plane(u)
    a=np.arange(m)[None,:]*TAU/m
    x=mix(p[0],p[1],t[:,None,None])+r[:,None,None]*(v*np.cos(a)[...,None]-w*np.sin(a)[...,None])
    B.surface(x,col,mat,True)
def pin(B,a,b,r,col,mat=None,m=14):
    lathe(B,[a,b],[(0,.001),(0,r*.88),(.08,r),(.92,r),(1,r*.88),(1,.001)],col,mat,m)


# The roadster. Coordinates in half-metres throughout.
R=.853
rear=-1.335
front=1.335
red="cf1717"; cherry="841117"; bright="f42117"; rim="e6e2ce"; steel="747e80"
brass="f8b34d"; dark="262530"; india="141b24"; leather="7c331a"
Cx=-.16
Cz=.843
crank=.455
gear=36/20
link_count=76
def chain_pitch():
    # Match the two external tangents and both wrapped arcs to 76 pitches.
    centre_distance=math.hypot(Cx-rear,Cz-R)
    pitch=.05
    for _ in range(7):
        delta=(36-20)*pitch/TAU
        pitch=(2*sqrt(centre_distance**2-delta**2)+2*delta*asin(delta/centre_distance))/(link_count-28)
    return pitch
G=36*chain_pitch()/TAU
H=G/gear
def wheel(bike,x,start):
    core=empty("Axle",bike,(x,0,R))
    b=Batch()
    # Squash only the contact patch. The whitewall and rim rotate on the hub.
    u,v=grid(144,24,True)
    d=R-.061+.061*np.cos(TAU*v)
    tyre=vec(d*np.cos(u*TAU),.058*np.sin(TAU*v),-d*np.sin(u*TAU))
    tyre[...,2]=np.maximum(tyre[...,2],-.841)
    b.surface(tyre,"202731",rubber,True)
    for side in (-1,1):
        for rad in (.812,.793,.770):
            b.ring((0,.054*side,0),rad,.0042,"111620",rubber,144,6)
        b.ring((0,.0535*side,0),.785,.0065,'bd9667',satin,128,8)
        b.ring((0,.046*side,0),.76,.007,'dbb780',rubber,128,8)
        b.ring((0,.043*side,0),.744,.007,"141724",satin,128,8)
    b.finish("Vulcanised tyre",core)
    turn=empty("Turning wheel",core)
    b=Batch()
    b.ring(OR,.724,.027,rim,chrome,144,14)
    for side in (-1,1):
        b.ring((0,.022*side,0),.724,.008,"817769",chrome,128,8)
        b.ring((0,.026*side,0),.730,.004,"ffc980",metal,128,8)
    lathe(b,[(0,-.172,0),(0,.172,0)],[(0,.001),(0,.058),(.07,.056),
             (.10,.092),(.15,.092),(.18,.065),(.25,.049),(.75,.049),(.82,.065),
             (.85,.092),(.9,.092),(.93,.056),(1,.058),(1,.001)],steel,chrome)
    for i in range(24):
        a=i*TAU/24+start
        s=-1 if i%2==0 else 1
        cross=1 if i%4<2 else -1
        hub=ary((.072*cos(a+cross*.92),s*.124,.072*sin(a+cross*.92)))
        end=ary((.709*cos(a),0,.709*sin(a)))
        b.line([hub,end],.005,"c5ccd0",spoke,6)
        b.line([end,mix(end,hub,.062)],.010,"8e8076",metal,8)
        b.ball(hub,.01,brass,chrome,8,6)
        if i in (2,14):
            b.ball(mix(hub,end,.79),(.023,.012,.061),"ff9b25",lamp,14,7,(0,-a,0))
    b.line([(0,0,-.712),(0,0,-.655)],.010,india,satin)
    b.line([(0,0,-.657),(0,0,-.635)],.011,brass,metal)
    b.finish("Cross-laced spokes and reflectors",turn)
    return turn
def mudguard(b,x,rear_wheel):
    arc=(-.31,pi+.21) if rear_wheel else (-.32,pi+.42)
    if rear_wheel:arc=(.78,pi+.26)
    else:arc=(.63,pi+.48)
    u,v=grid(96,22)
    a=mix(*arc,u)
    angle=(v-.5)*2.86
    def shell(h):
        rr=.898+h*np.cos(angle)
        return vec(x+rr*np.cos(a),h*np.sin(angle),R+rr*np.sin(a))
    b.surface(shell(.089),red,enamel)
    b.surface(shell(.077),cherry,metal,False,True)
    for s in (-1,1):
        b.line(shell(.085)[:,0 if s<0 else -1],.009,rim,chrome)
        b.line(shell(.0896)[:,4 if s<0 else -5],.004,brass,metal)
        q=2.99 if rear_wheel else 2.93
        e=(x+.917*cos(q),s*.094,R+.917*sin(q))
        b.line([(x,s*.175,R),e],.012,steel,chrome,8)
        b.ball(e,.022,rim,chrome,12,7)
    if rear_wheel:
        b.ball((x-.977,0,R+.11),(.043,.077,.072),dark,metal)
        b.ball((x-1.01,0,R+.112),(.021,.061,.058),"fc241d",lamp)
def chain_drive(bike):
    z=Cz
    y=-.221
    a=ary((Cx,y,z))
    d=ary((rear,y,R))
    def gearbody(p,r,t):
        root=empty("Sprocket",bike,p)
        b=Batch()
        b.ring(OR,r-.027,.022,"877e68",metal,100,10)
        b.ring((0,-.012,0),r-.038,.008,"f8d991",chrome,100,8)
        b.ring(OR,.061,.017,steel,metal)
        for i in range(5):
            u=i*TAU/5
            b.line([(.051*cos(u),0,.051*sin(u)),((r-.028)*cos(u+.24),0,(r-.028)*sin(u+.24))],
                   [.025,.019],steel,chrome)
            b.ball((.084*cos(u),-.021,.084*sin(u)),.013,rim,chrome,8,6)
        for i in range(t):
            u=i*TAU/t
            b.block(((r-.007)*cos(u),0,(r-.007)*sin(u)),(.025,.013,.021),"a8a196",metal,(0,-u,0),.003)
        b.finish("Polished spider",root)
        return root
    frontc=gearbody(a,G,36)
    backc=gearbody(d,H,20)
    ex=unit(a-d)
    ez=np.cross(ex,AY)
    angle=asin((G-H)/norm(a-d))
    tang=sqrt(norm(a-d)**2-(G-H)**2)
    sf=(pi+2*angle)*G
    sr=(pi-2*angle)*H
    loop=2*tang+sf+sr
    def point(p,r,q):
        return p+r*(np.sin(q)[...,None]*ex+np.cos(q)[...,None]*ez)
    def locate(v):
        s=np.mod(v,loop)
        p=point(d,H,ary(-angle))
        f=point(a,G,ary(-angle))
        low=point(a,G,ary(pi+angle))
        far=point(d,H,ary(pi+angle))
        return np.where((s<tang)[...,None],mix(p,f,(s/tang)[...,None]),
               np.where((s<tang+sf)[...,None],point(a,G,-angle+(s-tang)/G),
               np.where((s<2*tang+sf)[...,None],mix(low,far,((s-tang-sf)/tang)[...,None]),
               point(d,H,pi+angle+(s-2*tang-sf)/H))))
    b=Batch()
    count=link_count
    step=loop/count
    b.line(locate(np.linspace(0,loop,180)),.011,"292428",metal,7,axis=AY)
    b.finish("Rollers",bike)
    spacing=np.arange(count)*step
    link=Batch()
    link.ball(OR,(step*.65,.012,.015),"5b5353",metal,9,6)
    link.ball((step*.47,-.011,0),(.009,.006,.009),brass,metal,8,5)
    coord=np.concatenate(link.v)
    def links(theta):
        delta=spacing+theta*G
        mid=locate(delta)
        u=unit(locate(delta+.008)-locate(delta-.008))
        return mid[:,None]+u[:,None]*coord[:,0,None]+np.cross(u,AY)[:,None]*coord[:,2,None]+coord[:,1,None]*ary(AY)
    b=Batch()
    xyz=links(0.)
    col=np.broadcast_to(np.concatenate(link.c),xyz.shape).copy()
    col[::2]*=2.9
    q=np.concatenate(link.f)
    ids=(q[None]+np.arange(count)[:,None,None]*len(coord))
    b.add(xyz,ids.reshape(-1,4),col,metal)
    obj=b.finish("Bicycle chain • individual links",bike)
    b=Batch()
    pin(b,(0,.298-y,0),(0,-.298-y,0),.035,steel,chrome)
    for side in (-1,1):
        Y=side*.306
        b.line([(0,Y-y,0),(-side*crank,Y-y,0)],[.048,.033],rim,chrome,16)
        b.ball((0,Y-y,0),(.065,.038,.065),steel,chrome)
        b.ball((0,Y-y+.037*side,0),.029,brass,chrome,12,7)
        b.ball((-side*crank,Y-y,0),.04,steel,chrome,12,7)
        pin(b,(-side*crank,Y-y,0),(-side*crank,Y-y+.153*side,0),.026,steel,chrome)
    b.finish("Opposed crank arms",frontc)
    def turn(theta):
        frontc.rotation_euler.y=theta
        backc.rotation_euler.y=theta*gear
        deform(obj,links(theta))
    return turn
def roadster(bike):
    wheels=[wheel(bike,x,alpha) for x,alpha in ((front,.09),(rear,.78))]
    chain=chain_drive(bike)
    b=Batch()
    mudguard(b,front,False);mudguard(b,rear,True)
    joint=(Cx,0,Cz)
    stem=(-.501,0,1.971)
    top=(.958,0,1.940)
    base=(1.058,0,1.672)
    def pipe(p,q,r=.06):
        b.line([p,q],r,red,enamel,20)
        for f in (.07,.93):
            b.line([mix(p,q,f-.005),mix(p,q,f+.005)],r+.0025,brass,metal,20)
    pipe(joint,stem)
    pipe(joint,base,.065)
    b.line([stem,(-.02,0,1.921),(.44,0,1.942),top],.052,red,enamel,20,28,AY)
    b.line([(-.435,-.05,1.967),(-.03,-.05,1.926),(.43,-.05,1.946),(.91,-.05,1.944)],.0062,"ffc258",metal,6,24,AY)
    b.line([base,top],.086,red,enamel,24)
    for z in (0,.10,.89,1):
        b.line([mix(base,top,z-.035),mix(base,top,z+.035)],.092,rim if z in (0,1) else brass,chrome,22)
    b.ball(joint,(.111,.169,.11),cherry,metal)
    for side in (-1,1):
        Y=side*.159
        a=(rear,Y,R);f=(front,Y,R)
        b.line([a,(-.88,Y,1.45),(-.65,Y*.79,1.78),stem],[.031,.034,.039,.042],red,enamel)
        b.line([a,(-.78,Y,.818),(-.43,Y*.74,.845),joint],[.041,.038,.037,.044],red,enamel)
        b.line([f,(1.234,Y,.989),(1.148,Y,1.315),(1.075,Y*.89,1.593),base],
               lambda v:.036+.026*v,red,enamel,14,24,AY)
        b.line([(1.16,Y,1.276),(1.075,Y*.89,1.593)],.03,red,enamel)
        for x in (rear,front):
            b.ball((x,Y,R),(.066,.035,.069),red,enamel)
            pin(b,(x,Y,R),(x,Y+side*.066,R),.034,"d0d0c0",chrome,6)
    pin(b,stem,(-.55,0,2.158),.044,rim,chrome)
    b.ball(stem,(.087,.086,.061),red,enamel)
    # Stitched leather sprung saddle.
    for side in (-1,1):
        u=np.linspace(0,TAU*3.8,54)
        b.line(vec(-.705+.043*np.cos(u),side*.123+.043*np.sin(u),2.10+.128*u/u[-1]),.008,rim,chrome,7)
        b.line([(-.71,side*.135,2.098),(-.52,side*.045,2.108),(-.249,side*.039,2.19)],.012,steel,chrome)
    b.ball((-.537,0,2.22),(.358,.226,.084),leather,satin,32,14)
    b.ball((-.315,0,2.234),(.227,.11,.066),"9c4b29",satin,28,12)
    for i in range(12):
        b.ball((-.804+.04*i,-.222*sqrt(max(.01,1-((-.267+i*.04)/.358)**2)),2.21),.009,brass,metal,7,5)
    neck=(.857,0,2.239)
    pin(b,top,neck,.044,"c6c3b6",chrome)
    b.line([neck,(1.115,0,2.29)],.042,rim,chrome,16)
    for side in (-1,1):
        p=[(1.115,0,2.29),(1.106,.27*side,2.305),(1.088,.439*side,2.419),(.91,.561*side,2.47),(.712,.643*side,2.462)]
        b.line(p,.034,rim,chrome,14,30,AZ)
        e=ary((.646,.661*side,2.458))
        pin(b,p[-2],e,.056,"7f351f",satin)
        for tt in np.linspace(.02,.985,11):
            b.line([mix(p[-2],e,tt-.009),mix(p[-2],e,tt+.009)],.057,
                   brass if tt<.09 or tt>.93 else "4e271b",metal if tt<.09 or tt>.93 else satin)
        b.ball(e,(.027,.052,.053),brass,chrome)
        b.line([(.943,.542*side,2.435),(.901,.558*side,2.357),(.714,.638*side,2.348)],.012,rim,chrome)
        b.line([(.98,.52*side,2.41),(1.25,.24*side,2.336),(1.32,.074*side,2.065),
                (.933,.092*side,1.97),(1.11,.128*side,1.48)],.008,india,rubber,8,44,AY)
    b.ball((1.111,0,2.293),(.071,.077,.064),red,enamel)
    b.ball((.952,-.482,2.51),(.084,.087,.067),brass,chrome)
    b.ring((.952,-.482,2.495),.083,.009,steel,chrome,24,8,AZ)
    b.line([(1.04,0,1.731),(1.27,0,1.82),(1.292,0,1.99)],.023,steel,metal)
    lathe(b,[(1.12,0,2.01),(1.402,0,2.016)],[(0,.007),(.09,.065),(.31,.104),(.56,.132),(.75,.135),(.819,.136),(.87,.141),(.97,.134),(1,.012)],"7d1317",enamel)
    b.ring((1.376,0,2.016),.134,.018,rim,chrome,48,10,AX)
    b.ball((1.396,0,2.016),(.047,.126,.126),"ffd17c",lamp)
    b.finish("Scarlet roadster",bike)
    def roll(theta):
        chain(theta)
        for w in wheels:w.rotation_euler.y=theta*gear
    return roll


def light(name,kind,pos,target,color,watts,size):
    l=bpy.data.lights.new(name,kind)
    l.energy=watts
    l.color=rgb(color)
    if kind=="SUN":l.angle=size
    else:l.shape='DISK';l.size=size
    o=bpy.data.objects.new(name,l)
    bpy.context.scene.collection.objects.link(o)
    o.location=pos
    o.rotation_euler=Vector(ary(target)-pos).to_track_quat('-Z','Y').to_euler()
    return o
def pose_camera(cam,t):
    wide=float(S(t,2.42,3.62)*(1-S(t,4.24,5.48)))
    yaw=(5+21*(1-S(t,-.55,3.94)))*D
    distance=11.54+3.4*S(t,-.5,4.4)
    span=10.47+.97*wide+.07*sin(t*.91)
    focus=ary((.12-.24*wide,0,2.574+.18*wide))
    cam.location=focus+ary((distance*sin(yaw),-distance*cos(yaw),.48-.54*S(t,0,3.7)))
    cam.rotation_euler=(Vector(focus)-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.lens=36*distance/span
    cam.data.dof.use_dof=True
    cam.data.dof.focus_distance=distance
    cam.data.dof.aperture_fstop=1.97
def build(width,height,final):
    global satin,chrome,metal,spoke,rubber,enamel,lamp,silk,ink
    rng.seed(5376123)
    s=bpy.context.scene
    s.render.engine='BLENDER_EEVEE'
    s.eevee.taa_render_samples=12 if final else 4
    s.view_settings.view_transform='AgX'
    try:s.view_settings.look='AgX - Medium High Contrast'
    except TypeError: pass
    s.world=bpy.data.worlds.new("Seaside light")
    s.world.use_nodes=True
    sky=s.world.node_tree.nodes.get('Background')
    sky.inputs[0].default_value=(.58,.726,.98,1)
    sky.inputs[1].default_value=.417
    cam=bpy.data.objects.new("Tracking",bpy.data.cameras.new("Panchromatic"))
    s.collection.objects.link(cam)
    cam.data.clip_end=600
    cam.data.sensor_width=36.
    s.camera=cam
    satin=source_material('Polished and worn',.47,0,.043)
    silk=source_material('Barbs',.54,.015,.062,.08)
    chrome=source_material('Nickel',.22,.77,.09)
    metal=source_material('Metal',.39,.61,.058)
    spoke=source_material("Drawn steel",.28,.45,.19)
    rubber=source_material('Vulcanised',.7)
    enamel=source_material('Enamel lacquer',.21,.19,.08)
    lamp=source_material('Amber',.19,.08,.77)
    ink=source_material("Painted light",emit=1,plain=True)
    light("Day's end",'SUN',(-4,10,2.39),OR,'ffbf75',5.01,.061)
    light("Reflecting wall",'AREA',(5.8,-4.3,7),(0,0,2.4),'ffdab2',638,5.1)
    light('Salt rim','AREA',(-3.4,3.93,4.9),(0,0,3.11),'ffb45b',1220,3.92)
    light("Sea bounce",'AREA',(-4.6,-3.6,6),(0,0,2.8),'acd6fe',228,5.3)
    bicycle=empty("Frame and rider",None,(0,0,-.009))
    roll=roadster(bicycle)
    rider=bird(bicycle)
    track=empty('Across the bay')
    atmosphere()
    paving(track)
    water=ocean(track,cam)
    wave=breaker(track)
    coast(track)
    sea_life=sailing(track)
    def draw(t):
        pose_camera(cam,t)
        theta=4.45*t+.61+.041*sin(t*4.45+.61)-.041*sin(.61)-.197*S(t,3.01,3.672)+.197*S(t,4.137,5.053)
        bicycle.rotation_euler.x=.011*sin(theta)+.044*sin((t-3.07)*7.61)*S(t,2.937,3.304)*(1-S(t,3.729,4.978))
        roll(theta)
        rider(t,theta)
        where=(theta-.61)*gear*.841
        track.location.x=-where
        water(t,where)
        wave(t)
        sea_life(t)
    return draw


def pedal_and_leg(parent,side):
    s=side
    foot=empty('Foot, pedal and spindle',parent)
    b=Batch()
    b.block(OR,(.28,.277,.058),steel,metal,bevel=.014)
    for k in [-1,1]:
        b.block((.104*k,0,.01),(.051,.264,.07),dark,rubber)
        b.block((.131*k,0,.001),(.008,.218,.038),"ff973c",lamp)
        pin(b,(0,k*.13,0),(0,k*.156,0),.025,rim,chrome,9)
    # Three ribbon dip profiles between four raised toe bones.
    u,t=grid(24,64)
    l=t*3
    valleys=np.sin(pi*l)**2
    edge=1-(2*t-1)**2
    length=.435+.146*edge-.117*valleys
    xx=-.208+u*length
    yy=(t-.5)*(.12+.371*u**.75)
    zz=.088+.067*(1-u)**2-.019*np.sin(pi*u)+u**3*(.049*edge+.009)-.022*valleys*u
    zz=zz-.154*s*yy*S(u,.33,.91)
    membrane=vec(xx,yy,zz)
    b.surface(membrane,ramp("f59626","ed5715",.65*valleys+.33*u),satin)
    b.surface(membrane-ary((0,0,.022)),ramp("e45012","da3b0c",u),satin,flip=True)
    b.surface(ary([membrane[-1],membrane[-1]-ary((0,0,.022))]),"f46d16",satin)
    for i in (0,21,42,63):
        a=membrane[:,i]
        rr=.033*(1-u[:,0]*.35)+.006*np.cos(u[:,0]*TAU*2)
        b.line(a,rr,"ff8c22",satin,11,axis=AZ)
        b.ball(a[-1],(.027,.025,.024),"ff811c",satin,12,8)
        tip=a[-1]+(.036,0,-.005)
        b.line([a[-1],tip],[.018,.002],"ffcea0",satin,8)
    b.ball((-.177,0,.151),(.112,.088,.071),"fda12a",satin)
    b.line([(-.197,s*.016,.133),(-.278,s*.064,.109),(-.328,s*.086,.138)],
            [.042,.024,.004],"ef641e",satin,9)
    b.finish("Web and scalloped toes",foot)
    b=Batch()
    u,v=grid(40,20,True)
    radius=.056+.024*np.exp(-u*10)+.029*np.exp((u-1)*8)+.0026*np.sin(TAU*(13*u+.06*np.cos(v*TAU)))
    b.surface(vec(radius*np.cos(v*TAU),-radius*np.sin(v*TAU),u),
              ramp("da4c16","ffab2c",.7*u+.19*(1+np.sin(TAU*13*u))*.5),satin,True)
    b.ball(OR,(.093,.079,.077),"e86a18",satin)
    b.ball(AZ,(.077,.077,.075),"f28c20",satin)
    shin=b.finish("Scaled tarsus",parent)
    b=Batch()
    lathe(b,[OR,AZ],[(0,.065),(.08,.062),(.39,.081),(.56,.096),(.93,.11),(1,.07)],"e48225",satin)
    lathe(b,[OR,AZ],[(.24,.073),(.3,.113),(.47,.154),(.71,.232),(.966,.172),(1,.11)],"dddad0",silk)
    for i in range(18):
        a=i*TAU/18
        b.ball((.095*cos(a),.095*sin(a),rand(.41,.52)),(.06,.059,rand(.19,.28)),
               ramp("d8d4ca","fff7eb",rand(.06,.81)),silk,12,8,(.23*sin(a),-.23*cos(a),0))
    upper=b.finish("Feathered tibia",parent)
    def align(o,a,d):
        p=Vector(d-a)
        o.location=a
        o.scale.z=p.length
        o.rotation_euler=p.to_track_quat('Z','Y').to_euler()
    def pedal(theta,bob,sway):
        a=theta+(.0 if s<0 else pi)
        centre=ary((Cx+crank*cos(a),s*.476,Cz-crank*sin(a)))
        pitch=.118*cos(a-.6)-.064
        foot.location=centre
        foot.rotation_euler.y=pitch
        ankle=centre+rot(ary((-.202,0,.165)),'Y',pitch)
        hip=ary((-.015,s*.449+sway,2.48+bob))
        # The back-bending hock is the intersection of the two leg lengths.
        delta=hip-ankle
        m=norm(delta)
        along=unit(delta)
        run=(m*m+.986**2-1.022**2)/(2*m)
        knee=ankle+along*run+unit(np.cross(along,AY))*sqrt(max(.001,.986**2-run**2))
        knee[1]+=s*.062
        align(shin,knee,ankle)
        align(upper,knee,hip)
    return pedal

def tuft(b,p,a,d,r,col,yaw=0,mat=None,curl=.014):
    # Loft a curved, tapered, puffy margin feather.
    p=ary(p)
    d=ary(d)
    n=unit(ary(a))
    h=d-p
    w=unit(np.cross(n,h))
    n=unit(np.cross(h,w))
    u,t=grid(17,13,True)
    profile=(np.sin(pi*(u*.913+.084))**.71)*(1-.51*u)
    v=p+h*u[...,None]+(r*.27*np.sin(pi*u)[...,None]+curl*u[...,None]**3)*n
    v=v+r*profile[...,None]*(w*np.cos(t*TAU)[...,None]-n*np.sin(t*TAU)[...,None]*.45)
    b.surface(v,rgb(col)*(.89+.125*u[...,None]),mat or silk,True)
def mantle(body):
    b=Batch()
    # Tapered belly and stern. Cross-sections run from tail to breast.
    sections=[(-1.976,3.151,.035,.043),(-1.623,3.115,.463,.414),
              (-1.184,3.066,.693,.672),(-.659,3.043,.819,.799),
              (-.116,3.039,.829,.824),(.393,3.081,.68,.745),(.736,3.163,.461,.501),
              (.848,3.187,.235,.262),(.898,3.206,.002,.003)]
    u,t=grid(63,80,True)
    x,z,w,r=np.moveaxis(rail(sections,u),-1,0)
    q=t*TAU
    y=w*np.cos(q);zz=z-r*np.sin(q)
    tint=ramp('b7b0b0','fff9ec',S(zz,2.14,3.24))
    b.surface(vec(x,y,zz),tint,silk,True)
    for k in range(9):
        a=(k-4)/4
        tuft(b,(-1.48,.42*a,3.12),AZ,(-2.367+.245*a*a,.697*a,3.284+.137*(1-a*a)),.164,ramp("b0b9bd","fef9e8",.83-.36*a*a))
    for s in (-1,1):
        for j in range(2):
            for k in range(15):
                a=.198+(k+rand(-.24,.516))*.037+j*.023
                x,z,w,r=rail(sections,ary(a))
                v=rand(.844,1.051)+j*.221
                p=ary((x+.061,w*cos(v)*s*.96,z-r*sin(v)+.091))
                d=ary((x-rand(.137,.235),w*cos(v)*s*.986,z-r*sin(v)-rand(.008,.036)))
                tuft(b,p,(.12,s,-1.),d,.061,ramp("ada6a4","f5ebd8",.418+.144*k/17-.109*j+rand(-.107,.117)))
    b.finish("Cream down and tail fan",body)
def throat_curve(body):
    b=Batch()
    sections=[(.07,2.866,.568,.669),(.266,3.248,.571,.567),(.236,3.511,.492,.519),
              (.108,3.76,.467,.469),(.109,3.998,.455,.451),(.212,4.249,.451,.408),
              (.4,4.432,.363,.395),(.56,4.506,.12,.182)]
    u,t=grid(56,64,True)
    x,z,w,r=np.moveaxis(rail(sections,u),-1,0)
    q=t*TAU
    xx=x+r*np.cos(q)
    yy=-w*np.sin(q)
    b.surface(vec(xx,yy,z),ramp("e4daca","fff8eb",S(z,3.22,4.3)),silk,True)
    for s in (-1,1):
        for j in range(3):
            for k in range(10):
                delta=rand(-.028,.028)
                a=.365+j*.132+.065*cos(k*.28)+delta
                x,z,w,r=rail(sections,ary(a))
                q=.72+.212*k+rand(-.094,.094)
                outward=ary((cos(q),s*sin(q),0))
                p=ary((x,0,z+.171))+outward*(w-.071)
                d=ary((x-.099,0,z-rand(.123,.247)))+outward*(w+.046)
                if k<2:d[0]+=.054
                tuft(b,p,outward,d,.075,ramp("e3d8c6","fff8f0",rand(.45,.987)))
    b.finish("S neck with ruff",body)


def living_eye(head,s):
    # A spherical eye, two sliding lids, a copper limbal ring and layered reflections.
    origin=ary((.378,s*.393,.332))
    n=unit(ary((.254,s,.049)))
    ex=unit(np.cross(n,AZ))*s
    ez=np.cross(ex,n)*s
    socket=empty("Orbit",head,origin)
    socket.rotation_euler=Matrix((ex,n*s,ez)).transposed().to_euler()
    b=Batch()
    b.ball((0,-s*.014,0),(.241,.098,.245),"eb7c20",satin,42,32)
    b.ball((-.027,-s*.009,-.029),(.238,.103,.209),"e4ad40",satin,42,28)
    b.ball((.007,.012*s,-.014),(.202,.092,.195),"528987",satin,42,28)
    b.ball(OR,(.186,.137,.182),"192434",satin,48,32)
    b.ball((0,s*.031,0),.160,"ffefd1",satin,48,32)
    b.finish("Pearl, ochre, teal",socket)
    gaze=empty("Gaze",socket,(0,s*.031,0))
    b=Batch()
    rings=[(.00001,"050918"),(.015,"050918"),(.03,"050918"),(.045,"050918"),(.059,"050918"),(.069,"050813"),(.083,"040812"),(.086,'233847'),(.087,'f5c458'),
           (.089,"1d6d70"),(.095,"66c4bf"),(.101,"318288"),(.107,"1a413d"),(.112,"0b1927"),(.117,"071522")]
    r=ary([i[0] for i in rings])[:,None]
    a=np.linspace(0,TAU,72,endpoint=False)[None]
    ca=np.stack([c(i[1]) for i in rings])[:,None]
    shade=1+.32*np.cos(a*21)*np.sin(a*8)*S(r,.074,.086)-.245*np.sin(a)*S(r,.078,.084)
    y=np.sqrt(.163**2-r*r)*s
    b.surface(vec(r*np.cos(a),y,r*np.sin(a)),ca*shade[...,None],satin,True,s>0)
    b.ball((-.034,s*.159,.043),(.022,.014,.022),c("fffdf5")*2.5,ink,24,14)
    b.ball((.049,s*.151,.025),(.008,.009,.009),"effeff",ink,12,8)
    b.ball((.021,s*.155,-.045),(.012,.009,.007),"7ebfc7",lamp,12,8)
    b.finish("Watchful eye",gaze)
    movers=[]
    for sign in (-1,1):
        u,v=grid(34,15)
        a=(u-.5)*3.06
        def lid(level,sign=sign):
            e=((.994-level)*(.987 if sign==1 else 1.14)+sign*.043*np.cos(a))
            p=mix(e,1.568,v)
            return vec(.169*np.sin(a),s*.169*np.cos(a)*np.cos(p),sign*.169*np.cos(a)*np.sin(p))
        def geometry(level,lid=lid):
            p=lid(level)
            trace=tube(p[:,0],.0075*np.sin(np.linspace(.06,pi-.06,len(p)))**.47,8,AZ)
            return p,trace
        x,y=geometry(0)
        b=Batch()
        b.surface(x,ramp("c27235","f4bd70",S(v,0,.35)),satin,False,sign*s>0)
        b.surface(y,"221b26",satin,True)
        li=b.finish("Upper lid" if sign>0 else "Lower lid",socket)
        movers.append((li,geometry))
    b=Batch()
    tuft(b,(-.313,-s*.016,.032),(0,s,0),(.009,s*.046,.220),.097,"fff7df")
    tuft(b,(-.153,s*.031,.135),(0,s,0),(.188,s*.023,.151),.084,"fffbef")
    brow=b.finish("Arch",socket)
    def look(t,blink,surprise,peek):
        gaze.rotation_euler.z=-s*(.267-.643*peek+.095*sin(5*t)+.159*surprise)
        gaze.rotation_euler.x=s*(-.058-.098*cos(2*t)+.068*surprise)
        brow.location.z=.042*surprise+.019*peek-.012*blink
        brow.rotation_euler.y=.082*peek-.25*surprise
        for ob,func in movers:
            x,y=func(blink)
            deform(ob,np.vstack((x.reshape(-1,3),y.reshape(-1,3))))
    return look
def lower_mandible(head):
    # Volume of the pouch changes independently from the lower jaw hinge.
    jaw=empty("Hinge",head,(.305,0,.065))
    u,t=grid(86,50,True)
    a=t*TAU
    um=u[:,0]
    columns=[(-.097,-.018,.131,.142),(.056,-.047,.298,.393),(.339,-.066,.286,.542),
             (.686,-.083,.230,.534),(1.086,-.088,.165,.417),(1.466,-.091,.121,.296),
             (1.773,-.103,.081,.157),(1.977,-.121,.049,.067),(2.066,-.126,.008,.006)]
    x,lip,w,h=np.moveaxis(rail(columns,u),-1,0)
    q=(1-np.cos(a))*.5
    val=.673*np.cos(73*u+4*np.sin(a)*q)+.28*np.cos(157*u-2*q)+.139*np.cos(186*u+3*q)
    gain=1+.013*val*q**.78+.004*np.sin(251*u)
    def volume(t,gape,wind):
        sway=1+.153*gape+.033*sin(8*t)+.063*wind
        f=np.sin(pi*u)
        ribbon=np.sin(6*t+u*14)*.017+np.sin(21*t-9*u)*wind*.049
        return vec(x-.041*q*f*gape,
                   w*np.sin(a)*gain*(1+.07*np.sin(a)**2)*sway+q*f*ribbon,
                   lip-h*q*gain*(sway+ribbon*.93))
    v=volume(0,0,0)
    tone=ramp("ffb933","fb6516",.18+.79*q+.04*val)
    tone=mix(tone,c("e44e17"),(.32*S(u,.39,.006))[...,None])
    tone*=1+.022*val[...,None]
    b=Batch()
    b.surface(v,tone,satin,True,True)
    bag=b.finish("Elastic gular sac",jaw)
    b=Batch()
    for s in (-1,1):
        edge=vec(x,w*s*.83,lip-.017)[:,0]
        b.line(edge,.046-.028*um,"ff9b1b",satin,12,axis=AZ)
        edge2=edge+ary([0,.014*s,.024])
        b.line(edge2,.009*(1-.4*um),"e6500d",satin,8,axis=AZ)
    b.ball((.459,0,-.066),(.602,.164,.035),"641128",satin)
    b.ball((.506,0,-.046),(.429,.143,.029),"c35345",satin)
    b.finish("Lower bill edge",jaw)
    def breathe(t,gape,wind):
        jaw.rotation_euler.y=.009+gape*.205+.021*sin(t*6.4)+wind*.022*sin(19*t)
        deform(bag,volume(t,gape,wind))
    return breathe
def upper_mandible(head):
    b=Batch()
    u,t=grid(101,44,True)
    a=t*TAU
    columns=[(.334,.074,.185,.119),(.524,.058,.304,.217),(.785,.042,.282,.205),
        (1.12,.031,.226,.172),(1.477,.014,.186,.148),(1.789,-.009,.159,.13),
        (2.041,-.028,.135,.115),(2.242,-.04,.109,.105),(2.344,-.047,.087,.087),(2.401,-.063,.042,.04)]
    x,z,w,r=np.moveaxis(rail(columns,u),-1,0)
    y=w*np.sin(a)
    h=(1+np.cos(a))*.5
    v=vec(x,y,z+r*h**2.08-.012)
    col=ramp("e75f0e","ffb92d",S(h,.05,.827))
    col=mix(col,c("fb621a"),(.82*S(u,.64,.96))[...,None])
    col=mix(col,c("ffdb73"),(.59*S(h,.76,1))[...,None])
    col*=1+.016*np.sin(161*u+12*a)[...,None]*(h[...,None]**.73)
    b.surface(v,col,satin,True)
    for s in (-1,1):
        pts=vec(x,w*s,z+.034*r-.017)[:,0]
        t=np.linspace(0,1,len(pts))
        b.line(pts,.019-.011*t,"82251a",satin,10,axis=AZ)
        b.line(pts+vec(0,.005*s,.023),.014-.009*t,"ff9714",satin,10,axis=AZ)
        pts=vec(x,w*s*.857,z+.58*r)[:,0]
        b.line(pts[17:93],np.sin(pi*np.linspace(.014,.996,76))*.006,"ffc956",satin,9,axis=AZ)
        b.ball((.749,.281*s,.118),(.098,.02,.022),"cc4f13",satin,22,10,(0,.17,0))
        b.ball((.76,.296*s,.119),(.059,.009,.009),"56221a",satin,18,8,(0,.17,0))
        b.ball((.539,.336*s,.064),(.175,.047,.044),"f59317",satin,28,13,(0,.218,-s*.425))
        b.line([(.411,.403*s,.111),(.443,.409*s,.082),(.486,.397*s,.069),(.551,.369*s,.057),(.671,.341*s,.039),(.795,.277*s,.032)],lambda u:.006+.011*np.sin(pi*u),"88281c",satin,9,26,AY)
        b.ball((.559,s*.304,.019),(.156,.069,.097),"ec7720",satin,26,13,(0,.44,-s*.422))
    b.line(vec(x,0,z+r-.011)[:,0],.017-.008*u[:,0],"ffcd68",satin,10,axis=AY)
    b.line([(2.245,0,.01),(2.328,0,.026),(2.401,0,-.024),(2.425,0,-.121),(2.398,0,-.177)],
           lambda u:.012+.049*np.sin(.412+u*2.78),"dd3912",satin,16,26,AY)
    b.ball((2.398,0,-.176),.015,"a62a15",satin)
    b.finish("Coral unguis and long upper bill",head)
def portrait(body):
    head=empty("Chin",body,(.379,0,4.175))
    b=Batch()
    b.ball((.166,0,.223),(.606,.5,.563),"fff8e9",silk,80,50)
    b.ball((.383,0,.029),(.421,.414,.281),"f9ebd7",silk,44,26)
    for s in (-1,1):
        for i in range(5):
            k=i/4
            p=(.261,s*.415,.324-.066*i)
            d=(-.236+rand(-.081,.026),s*(.32-.043*k),.265-.093*i)
            tuft(b,p,(0,s,0),d,.083,ramp("fdf7e3","fffcf3",.33+rand(0,.67)))
        b.ball((.524,s*.329,.169),(.22,.058,.147),"f78a18",satin,28,17,(0,.38,-.33*s))
    b.finish("Crown",head)
    crest=[]
    for i in range(9):
        u=i/8
        b=Batch()
        top=.68-.07*abs(2*u-1)
        root=(.041,(u-.50)*.51,top-.034)
        tuft(b,OR,AZ,(-rand(.388,.697),.224*(u-.5),.198-abs(.5-u)*.535+rand(-.086,.056)),
             .097,ramp("fff6de","fffef8",rand(.16,.91)),curl=-.081)
        f=b.finish("Windswept crest",head)
        f.location=root
        crest.append(f)
    eyes=[living_eye(head,s) for s in (-1,1)]
    upper_mandible(head)
    pouch=lower_mandible(head)
    def perform(t,theta,wind,surprise):
        peek=float(S(t,.26,.49)*(1-S(t,1.01,1.25))+.72*S(t,2.44,2.718)*(1-S(t,2.84,3.14)))
        proud=float(S(t,4.52,5.34))
        chin=.058+.023*cos(2*theta-.62)+.038*sin(theta+.42)
        pitch=chin+.066*peek-.168*surprise-.19*proud+.124*wind*sin(8.55*t+.5)
        head.rotation_euler=(.046*peek+.052*wind*cos(9*t),pitch,-.058-.284*peek+.06*sin(theta+.72))
        head.location=(.379-.065*peek-.119*surprise+.022*cos(theta),0,4.175+.083*proud+.061*surprise+.028*sin(2*theta))
        blink=max(float(S(t,f-.077,f)*S(t,f+.094,f+.01)) for f in (.273,1.378,2.645,3.176,4.491,5.198))
        for eye in eyes:eye(t,blink,surprise,peek)
        gape=.075+.71*surprise+.25*wind*(.5+.5*sin(t*15))+.042*sin(4.47*t)
        pouch(t,gape,wind)
        for i,o in enumerate(crest):
            o.rotation_euler.y=.047*sin(theta*2+i*.54)+.063*sin(3*t+i*.18)+.29*surprise+.173*wind*sin(29*t+i*.76)
            o.rotation_euler.z=wind*.172*cos(7*t+i*.25)
    return perform


def bird(bike):
    body=empty("Pelican",bike)
    mantle(body)
    throat_curve(body)
    act=portrait(body)
    wings=[wing(body,s) for s in (-1,1)]
    legs=[pedal_and_leg(bike,s) for s in (-1,1)]
    def animate(t,theta):
        wind=float(S(t,2.88,3.19)*(1-S(t,3.49,4.80)))
        shock=float(S(t,2.986,3.286)*(1-S(t,3.525,4.352)))
        bob=.027+.026*sin(2*theta-.97)+.048*shock
        sway=.069*sin(theta-1.31)
        body.rotation_euler=(.033*cos(theta)+.059*wind*sin(8.8*t),-.032*cos(theta-.5)-.055*shock,.019*cos(theta))
        body.location=Vector((-.48,sway,2.25+bob))-body.rotation_euler.to_matrix()@Vector((-.48,0,2.25))
        act(t,theta,wind,shock)
        for flap in wings: flap(t,theta,wind)
        for fn in legs:fn(theta,bob,sway)
    return animate


def wing(body,s):
    # A folding wing is two networks of curves. Each vane stays attached to its
    # patch of skin, but the distalmost hand feathers trail the fold and fan out.
    fold0=[(.51,.382,3.347),(.411,.548,3.574),(.148,.588,3.720),(-.172,.601,3.73),
      (-.492,.63,3.677),(-.763,.654,3.614),(-1.052,.64,3.552),(-1.302,.544,3.47),(-1.433,.462,3.384)]
    fold1=[(.31,.62,3.047),(.115,.674,2.768),(-.251,.705,2.57),(-.686,.66,2.534),
      (-1.1,.56,2.565),(-1.458,.49,2.622),(-1.736,.451,2.69),(-2.011,.369,2.79),(-2.318,.32,2.976)]
    open0=[(.476,.424,3.416),(.482,.971,3.91),(.279,1.595,4.29),(.114,2.049,4.408),
           (.091,2.45,4.489),(-.169,2.803,4.443),(-.332,3.076,4.452),(-.544,3.269,4.522),(-.774,3.44,4.563)]
    open1=[(-.17,.684,2.861),(-.832,.936,2.686),(-1.35,1.154,2.8),(-1.904,1.52,2.914),
           (-2.346,2.022,3.041),(-2.713,2.741,3.138),(-2.939,3.502,3.493),(-2.49,4.171,4.252),(-1.513,4.63,4.916)]
    def shell(u,v,openwing):
        f=rail(open0 if openwing else fold0,u)
        d=rail(open1 if openwing else fold1,u)
        h=np.sin(pi*v)
        bulge=vec(.131*h*(1-u),(.182+.066*(1-u))*h,.1*h) if openwing else vec(.057*h*(1-u),.214*h+.076*(1-u),.025*h)
        return mix(f,d,v[...,None])+bulge
    b=Batch()
    closed=[];opened=[];delay=[];flutter=[];noise=[];flow=[]
    feather=plumage()
    def add(p,q,u,v,col,thickness=1.):
        b.surface(p,col,feather,flip=s<0)
        closed.append(p.reshape(-1,3))
        opened.append(q.reshape(-1,3))
        dt=np.broadcast_to((.087*u+.084*v),(p.shape[:-1]))
        delay.append(dt.ravel())
        flutter.append(np.broadcast_to((v**1.6)*(.3+.75*u)*thickness,p.shape[:-1]).ravel())
        noise.append(np.broadcast_to(u*57.723+v*2.3,p.shape[:-1]).ravel())
    u,v=grid(32,62)
    # Turn the leading edge under to close the root when banked.
    u=(u**1.15)*.73
    v=.974*v
    p=shell(v,u,False)
    q=shell(v,u,True)
    add(p,q,v,u,ramp("fbf4df","969fa3",u),.2)
    flow.append(vec(v,u*.19,.814).reshape(-1,3))
    for layer,(count,end,width) in enumerate([(22,1,.138),(20,.721,.123),(19,.514,.117),(19,.331,.105),(18,.198,.088)]):
        n=35 if layer==0 else 23
        m=15
        v,t=grid(n,m)
        v=v[None];t=t[None]*2.-1.
        l=np.linspace(.015,.987,count)[:,None,None]
        l+=ary([rand(-.005,.005) for i in range(count)])[:,None,None]
        mar=ary([rand(.976,1.028) for i in range(count)])[:,None,None]
        dark=S(l,.468,.519) if layer==0 else 0*l
        long=S(l,.424,.84)
        tip=end*mar*(1-.042*(1-l))
        near=np.maximum(0.,.035-layer*.008)
        ux=l+.016*(1-v)*np.sin(l*pi)
        vv=near+(tip-near)*(v*.99+.01)
        shank=np.where(t<0,1.03,.94)
        curve1=np.sin(pi*(.096+.899*v))**.523
        taper=1-.265*long*(v**2)
        softness=np.where(v>.81,np.maximum(.02,1-((v-.81)/.19)**2)**.5,1)
        radius=(.35+.65*curve1)*softness*shank*taper
        radius*=1+.056*np.sin(62.4*v+51*l)*np.abs(t)**7*S(v,.25,.764)
        def shape(extended):
            core=shell(ux,vv,extended)
            d=unit(shell(ux,vv+.004,extended)-shell(ux,vv-.004,extended))
            chord=shell(ux+.006,vv,extended)-shell(ux-.006,vv,extended)
            normal=unit(vec(.073*(1.-ux),1.,-.67-.06*ux)) if extended else unit(vec(.074*(1.-ux),1.,-.346*vv))
            guide=unit(chord)
            spacing=norm(chord)/(.012*count)
            rad=(np.maximum(spacing*.983,width*1.14) if extended else np.maximum(spacing*.81,width*.83))
            shift=(.043+.018*layer)+.031*(1-t*t)+.009*(1-t)-.014*v
            shift+=.006*np.cos((v*(n*.79)+np.abs(t)*.49)*pi)*np.abs(t)**5
            shift+=.0045*np.exp(-t*t*91)
            out=core+guide*(radius*rad*t)[...,None]+normal*(shift[...,None]*(-1 if extended and s==1 else 1))
            return out
        shade=.857+.149*v-.09*t**2+.052*t+.033*np.cos(7*t)
        shade=shade*ary([rand(.939,1.049) for i in range(count)])[:,None,None]
        shaft=.163*np.exp(-t*t*146)*np.sin(pi*(v*.77+.15))
        barbs=.023*np.cos((v*(n*.79)+np.abs(t)*.49)*pi)
        pearl=ramp("b1bfca","fff9ea",S(v,.08,.765)*.79+.21*S(l,.988,.425))
        coal=ramp("182233","354156",.35+.36*np.cos(4*t)+.27*v)
        col=mix(pearl,coal,(dark*S(v,.354,.583))[...,None])*(shade+barbs)[...,None]+(shaft[...,None]*ramp("f8e7cf","adad9b",dark))
        add(shape(False),shape(True),ux,v,col,1-.164*layer)
        flow.append(vec((v-.126*np.abs(t)**1.322)*(1-.146*layer),t*.053,l*5.109).reshape(-1,3))
    obj=b.finish("Right primaries and coverts" if s>0 else "Left primaries and coverts",body)
    flow_attribute=obj.data.attributes.new(name='filament',type='FLOAT_VECTOR',domain='POINT')
    flow_attribute.data.foreach_set('vector',np.concatenate(flow).astype('f').ravel())
    a,b=np.concatenate(closed),np.concatenate(opened)
    delay=np.concatenate(delay);flutter=np.concatenate(flutter);noise=np.concatenate(noise)
    def move(t,theta,wind):
        lift=S(t-delay,2.957+(0 if s==1 else .051),3.543)
        settle=1-S(t+delay*.32,4.312,5.227)
        extent=lift*settle
        tx=t-delay
        bank=(.246+.056*np.sin((tx-3.18)*5.6)) if s>0 else (-.245+.133*np.sin((tx-3.784)*7.62))
        p=mix(a,b,extent[...,None])
        p[:,2]+=bank*extent*(b[:,1]-.629)
        gust=wind*(.057*np.sin(t*26+noise)+.034*np.sin(t*37.5+noise*1.431))
        p[:,1]+=flutter*(.027*np.sin(2.95*t+noise*.4)+gust)
        p[:,2]+=flutter*(.039*sin(theta*2-.88)+gust*.65)
        p[:,1]*=s
        deform(obj,p)
    return move


# Painted light lives on distant geometry. In the water the same palette is
# broken up by a view-dependent band of glints over a moving wave field.
SUNX=-.337
SUNZ=.072
def mottled(m,scale=5.,strength=.19,contrast=.33):
    n=m.node_tree.nodes;wire=m.node_tree.links.new
    p=next(a for a in n if a.type=='BSDF_PRINCIPLED')
    ink=next(a for a in n if a.type=='VERTEX_COLOR')
    uv=n.new("ShaderNodeTexCoord")
    noise=n.new("ShaderNodeTexNoise")
    wire(uv.outputs['Object'],noise.inputs[0])
    noise.inputs['Scale'].default_value=scale
    noise.inputs['Detail'].default_value=5.45
    noise.inputs['Roughness'].default_value=.647
    color=n.new("ShaderNodeValToRGB")
    ramp=color.color_ramp
    ramp.elements[0].position=.192
    ramp.elements[0].color=(1-contrast,1-contrast,1-contrast,1)
    ramp.elements[1].position=.788
    ramp.elements[1].color=(1+contrast,1+contrast,1+contrast,1)
    wire(noise.outputs[0],color.inputs[0])
    normal=n.new("ShaderNodeBump")
    normal.inputs['Strength'].default_value=strength
    normal.inputs['Distance'].default_value=.045
    wire(noise.outputs[0],normal.inputs['Height'])
    wire(normal.outputs[0],p.inputs['Normal'])
    colorblend=n.new("ShaderNodeMixRGB")
    colorblend.blend_type='MULTIPLY'
    colorblend.inputs[0].default_value=1.
    wire(ink.outputs[0],colorblend.inputs[1])
    wire(color.outputs[0],colorblend.inputs[2])
    wire(colorblend.outputs[0],p.inputs['Base Color'])
    return m
def paving(root):
    stone=mottled(source_material("Porous limestone",.69,0,.028),4.52,.289,.323)
    top=mottled(source_material("Worn edge",.42,0,.021),3.42,.177,.27)
    b=Batch()
    b.block((20,-1.,-.139),(74,11,.208),"675649",stone)
    b.block((20,2.913,.355),(74,.488,.70),"514846",stone)
    for j in range(11):
        y=2.48-j*.787
        x=-12+rand(-1.327,0.)
        while x<56:
            a=rand(1.508,2.641)
            col=ramp('947968','cfb798',rand(.21,.95))
            b.block((x+a*.5,y,-.057),(a-.015,.777,.122+rand(-.006,.007)),col,stone,bevel=.009)
            x+=a
    for j in range(3):
        h=[.335,.292,.192][j]
        z=[.146,.469,.715][j]
        x=-12+rand(-1.327,0.)
        while x<56:
            a=rand(1.371,2.525) if j==2 else rand(.77,1.416)
            color=ramp('bb9977','f0d8b9',rand(.15,.95)) if j==2 else ramp('756355','b7a28a',rand(.11,.91))
            b.block((x+a*.5,2.923,z+rand(-.006,.006)),(a-.013,(.771 if j==2 else .562)+rand(-.023,.021),h-.005),color,
                    top if j==2 else stone,bevel=.028)
            x+=a
    for j in range(580):
        x=rand(-8,54)
        b.ball((x,rand(2.178,2.654),rand(.002,.017)),(rand(.014,.049),rand(.017,.039),rand(.011,.029)),
               ramp("554036","b89871",rand(.12,.72)),stone,7,5)
    b.finish("Salt-worn promenade",root)
    # Recessed iron tie rings and sunlit brass bolts on the seaward face.
    b=Batch()
    for k in range(-2,10):
        x=6.8*k+1.06
        b.block((x,2.602,.418),(.222,.052,.244),"4b4543",metal,bevel=.023)
        b.ball((x,2.562,.442),.053,"6a5244",metal)
        b.ring((x,2.516,.33),.108,.021,"443f39",metal,24,9)
        for a in (-1,1):
            b.ball((x+.076*a,2.570,.485),.017,"797056",metal,7,7)
    b.finish("Mooring rings",root)
def hash2(x,y):
    v=np.sin(17.12*x+43.135*y)*27474.948
    return v-np.floor(v)
def value_noise(x,y):
    i=np.floor(x);j=np.floor(y)
    u=smooth(x-i);v=smooth(y-j)
    return mix(mix(hash2(i,j),hash2(i+1,j),u),mix(hash2(i,j+1),hash2(i+1,j+1),u),v)
def atmosphere():
    b=Batch()
    x=np.linspace(-1.305,.781,1016)[:,None]
    z=np.linspace(-.095,.379,206)[None]
    ex=x-SUNX
    d=np.sqrt((ex*.885)**2+(z-SUNZ)**2)
    amber=S(z,.192,.002)
    tone=ramp('ffa661','3378ab',S(z,.037,.257)**.85)
    tone=np.broadcast_to(tone,(x.size,z.size,3)).copy()
    px=x*5+3.3
    py=z*22.7
    f=np.zeros_like(d)
    for j in range(5):
        f+=value_noise(2**j*px+31*j,2**j*py+13*j)*.49/(1.855**j)
    cloud=S(f-.208*S(z,.17,.032),.52,.733)
    cloud_hue=ramp("fff4d3","c9908a",S(f,.407,.743))+.344*S(z,.14,.056)[...,None]
    tone=mix(tone,cloud_hue,cloud[...,None]*.822)
    tone+=np.exp(-d[...,None]*4.37)*c("ff7828")*1.08
    tone+=np.exp(-d[...,None]*18.32)*c("ffb94c")*3.54
    tone+=np.exp(-d[...,None]*46.6)*c("ffe498")*5.37
    tone+=np.exp(-((z-.016)/.03)**2)[...,None]*c("ffda9f")*.471
    b.surface(vec(x*227,227,z*227+2.6),tone,ink)
    b.ball((SUNX*225,225,SUNZ*225+2.6),(5.587,5.45,5.228),c("fff2ad")*12.7,ink,80,42)
    b.finish("Apricot cirrus and the sun").visible_shadow=False
def water_material():
    m=source_material("Reflected sky and sun track",emit=1,plain=True)
    n=m.node_tree.nodes;link=m.node_tree.links.new
    ink=next(a for a in n if a.type=='VERTEX_COLOR')
    em=next(a for a in n if a.type=='EMISSION')
    uv=n.new("ShaderNodeTexCoord")
    multiply=n.new("ShaderNodeVectorMath")
    multiply.operation='MULTIPLY'
    multiply.inputs[1].default_value=(1.404,5.32,3.58)
    link(uv.outputs['Object'],multiply.inputs[0])
    noise=n.new("ShaderNodeTexNoise")
    link(multiply.outputs[0],noise.inputs[0])
    noise.inputs['Scale'].default_value=1.14
    noise.inputs['Detail'].default_value=2.33
    noise.inputs['Roughness'].default_value=.543
    # Disjoint islands of specular light reflected into the lens.
    msk=n.new("ShaderNodeValToRGB")
    msk.color_ramp.elements[0].position=.543
    msk.color_ramp.elements[1].position=.713
    msk.color_ramp.elements[1].color=(1,.693,.318,1)
    link(noise.outputs[0],msk.inputs[0])
    fac=n.new("ShaderNodeAttribute")
    fac.attribute_name='fresnel'
    gain=n.new("ShaderNodeVectorMath")
    gain.operation="SCALE"
    link(msk.outputs[0],gain.inputs[0])
    link(fac.outputs["Fac"],gain.inputs["Scale"])
    blend=n.new("ShaderNodeVectorMath")
    blend.operation="ADD"
    link(gain.outputs[0],blend.inputs[0])
    link(ink.outputs[0],blend.inputs[1])
    link(blend.outputs[0],em.inputs[0])
    return m
sea=-.674
def ocean(root,cam):
    b=Batch()
    y=np.geomspace(3.19,185,208)[None]
    x=np.linspace(-1.,1.,622)[:,None]*(43+y*.992)+13.-y*.247
    b.surface(vec(x,y,sea),"49929a",water_material())
    ob=b.finish("Undulating sea",root)
    man=ob.data.attributes.new(name="fresnel",type="FLOAT",domain="POINT")
    def water(t,where):
        ax=.584*x+.864*y+1.59*t
        ay=-.31*x+1.224*y+1.841*t
        w=.5*np.sin(ax+.434*np.cos(.62*x+.33*y+1.21*t))+.278*np.cos(ay)+.157*np.sin(2.479*y+1.115*x+2.783*t)
        v=.073*np.sin(3.755*y+1.223*x+2.85*t)+.06*np.sin(3.82*y-2.11*x+4.4*t)
        wh=w+v
        h=sea+.235*wh
        lit=S(w-.099*np.cos(ax)+v*2.25,-.83,.646)
        color=ramp("154460","429aaa",lit)
        color=mix(color,c("cee7dd"),S(wh,.766,.939)[...,None])
        color=mix(color,c("96b8b7"),S(y,18,130)[...,None]*.69)
        bearing=(x-cam.location.x-where)/(y-cam.location.y)
        dist=np.abs(bearing-SUNX)
        spec=np.exp(-(dist*13)**2)
        color=mix(color,c("ffbf75")*(.744+.27*lit[...,None]),.86*np.exp(-dist[...,None]*12))
        glitter=(.223+.712*np.exp(-dist*5)+(3.42*spec))*(.08+lit*.98)
        deform(ob,vec(x,y,h),color)
        man.data.foreach_set('value',glitter.astype('f').ravel())
    return water


def breaker(root):
    # A diagonal wave runs along the wall. Each section stands, curls and
    # drains on its own clock. The spray is ballistic in fixed coast space.
    foam=source_material('Breaking white water',.34,0,.563)
    crest=source_material('Sun through salt water',.166,.062,1.07)
    seafoam=source_material('Wave face',.28,.082,.387)
    axis=18.32
    def front(u,v,t):
        offset=u-.5
        ph=t-3.087-.142*offset
        local=np.exp(-((offset+.068)*3.88)**2)*.84+.33*np.exp(-((offset-.19)*6.11)**2)
        over=S(ph,-.29,.016)*(1-S(ph,.074,.723))
        pattern=(.164*np.sin(u*69.3+.953)+.147*np.sin(u*35.5+1.344)+.076*np.sin(129*u-.883)+.047*np.sin(311*u))
        fold=(.291+local*(1.02+pattern))*(.115+over*3.519)
        width=7.56+v**4*1.38
        x=axis+3.71*(t-3.0)+offset*width
        x+=.174*v**2*np.sin(40.8*u+2.73*t+v*2.64)
        y=3.697+5.36*(1.-v)**2-.725*v**7*over+.145*np.sin(35*u+3*v+t*4.5)
        z=sea-.31+v**1.65*fold+.19*np.sin(v*8+u*14+t*3)*(1-v)**2
        return vec(x,y,z)
    u,v=grid(261,46)
    base=front(u,v,3.)
    tint=ramp("195675","62cabb",S(v+.04*np.sin(22*u+v*3.1),.32,.94))
    light=1+.146*np.sin(130*u+v*4.56)+.058*np.sin(36.5*v+49*u)+.064*np.cos(292*u-4.2*v)
    white=S(v+.064*np.sin(91*u+5*v)+.044*np.cos(167*u),.721,.973)
    b=Batch()
    b.surface(base,mix(tint*light[...,None],c("d6fcf3"),white[...,None]),seafoam)
    wall=b.finish("Sheet of rising water",root)
    rg=np.random.default_rng(26382864)
    def cluster(count):
        spans=rg.uniform(.06,.95,(count,1,1))
        height=rg.uniform(.012,1,(count,1,1))**1.63
        vv=.973-height*.213+rg.uniform(-.013,.044,(count,1,1))
        p=rg.normal(size=(count,1,1,3))*[.045,.098,.052]
        large=rg.uniform(.016,.058,(count,1,1))*(1-.745*height)
        forms=sphere(9,7)[None]*large[...,None]*[1.38,.82,1.092]
        tone=ramp("99d5ce","fffeec",np.maximum(.0,.823-.641*height)+rg.uniform(-.19,.205,(count,1,1)))
        tone=tone*(1+.481*forms[...,2,None]/large[...,None])
        def cloud(t):
            x=front(spans,vv,t)
            x+=p
            gain=S(t,2.667,2.953)*(1-S(t,3.401,3.93))
            return x+forms*gain*(1+.18*np.sin(vv*47+t*22+spans*31))[...,None]
        b=Batch()
        b.surface(cloud(3.),tone,foam,True)
        o=b.finish('Bubbling crest',root)
        return lambda t: deform(o,cloud(t))
    crown=cluster(1472)
    def ballistic(count,kind):
        groups=113
        g=rg.integers(0,groups,size=count)
        def bundled(mid,sigma,jitter):
            return rg.normal(mid,sigma,size=groups)[g]+rg.normal(0,jitter,size=count)
        dx=bundled(0.,1.31,.109)
        time=np.clip(bundled(2.969,.079,.041),2.788,3.293)+.047*dx
        x0=axis+dx+3.28*(time-3.)
        y0=bundled(3.442,.19,.12)
        z0=rg.uniform(.44,1.117,count)
        vx=3.05+1.235*dx+bundled(0,.937,.698)
        vy=np.maximum(-3.22,bundled(-.74,1.013,.686))
        vz=bundled(9.232,1.332,.868)*np.exp(-dx*dx/14.)
        vz=np.clip(vz,3.514,13.49)
        if kind==0:
            radius=rg.uniform(.009,.043,count)
            geo=sphere(7,6)
            vz*=.833
        elif kind==1:
            radius=rg.uniform(.004,.021,count)
            geo=sphere(7,5)
        else:
            radius=rg.uniform(.0029,.0108,count)
            geo=sphere(5,4)
        gravity=19.9
        tone=ramp("8fcdda","ffebbe",rg.uniform(.184,1.,count))
        tone*=rg.uniform(.6,1.66 if kind!=0 else .89,(count,1))
        tone=tone[:,None,None,:]*(1.+geo[None,:,:,2:]*.451)
        tone+=S(geo[None,:,:,1,None],-.73,-.261)**2*1.77*c('fff7e7')
        def arc(t):
            dt=np.clip(t-time,0.,1.6)
            center=vec(x0+vx*dt,y0+vy*dt,z0+vz*dt-.5*gravity*dt*dt)
            live=S(dt,0.,.088)*(1-S(dt,.43+vz*.022,.624+vz*.041))
            center[:,2]-=1.92*(1-S(dt,0,.061))
            distance=radius*live
            vel=vec(vx,vy,vz-gravity*dt)
            stretch=.099 if kind==0 else .175
            elongation=np.clip(vel*stretch,-2.2,2.2)
            elongation[:,2]=np.abs(elongation[:,2])
            return center[:,None,None]+distance[:,None,None,None]*(geo[None]+elongation[:,None,None]*geo[None,:,:,2:])
        b=Batch()
        b.surface(arc(3.213),tone,foam if kind==0 else crest,True)
        obj=b.finish("Suspended spray",root)
        return obj,arc
    spray=[ballistic(1400,0),ballistic(1802,1),ballistic(3461,2)]
    def burst(t):
        off=t<2.687 or t>4.417
        for o,arc in spray:
            o.hide_render=off
            if not off:deform(o,arc(t))
        for o in (wall,):o.hide_render=off
        if not off:deform(wall,front(u,v,t))
        crown(t)
    return burst


def coast(root):
    # Basalt shelves to port and a low lighthouse on a separate spur.
    hazy=source_material("Sea haze",.82,0,.383)
    b=Batch()
    for j in range(3):
        x=np.linspace(-168,115,581)[:,None]
        y=139.-j*22
        h=np.maximum(-1.,3.4-j*1.66+2.613*np.sin(x*.067+j*2.7)-1.34*np.cos(x*.137-j)+
          3.28*(value_noise(x*.117,1.7+j)-.4)+.734*(value_noise(x*.43,3.7+j)-.5)+
          .127*np.sin(x*1.741))
        h-=3.5*np.exp(-((x+19.)*.037)**2)
        v=np.linspace(0,1,6)[None,:]
        col=mix(c("b5a2a2"),c("756a80"),j*.227)
        hue=ramp("c9b4a1",col,v)
        b.surface(vec(x,y+v*4.51,sea-1.13+(h+1.8)*v*.878),hue,ink)
    b.finish("Hills across the strait",root)
    b=Batch()
    def point(x,y,w,r,h):
        a,v=grid(9,72,True)
        phase=v*TAU
        n=1.+.068*np.sin(6*phase+.31)+.071*np.cos(9*phase+1.71)+.081*np.sin(4*phase)
        n=n+.041*np.sin(22*phase-a*2.073)
        u=n*(1.19-.245*a-.13*S(a,.765,1.))
        idx=rand(0,1)
        h0=sea-.71+(h+1.437)*a
        z=h0+.172*a*np.sin(11*phase+idx*3.7)+.231*a*np.sin(5*phase)
        stone=ramp("494858","ac8263",.183+.275*a+.24*np.sin(13*phase+.27)+.112*np.cos(6*phase))
        stone=mix(stone,c("a98e7c"),.183)
        tint=mix(stone,c("556c63"),S(a,.755,.982)[...,None])
        b.surface(vec(x+w*u*np.cos(phase),y-r*u*np.sin(phase),z),tint,hazy,True)
        b.ball((x,y,h-.132),(w*.927,r*.941,.394),"6b7b5f",hazy,32,9)
    def pine(x,y,z,r):
        pin(b,(x,y,z),(x,y,z+1.408*r),.073*r,"725245",hazy,7)
        b.ball((x,y,z+r*1.454),(r*.455,r*.469,r*.883),"405e53",hazy,9,7)
    def cottage(x,y,z,a,scale):
        center=ary((x,y,z))
        w=scale*rand(.87,1.61)
        h=scale*rand(.718,1.377)
        length=.946*scale
        clr=ramp("eba064","f5dbaf",rand(.07,.936))
        b.block(center+(0,0,h*.441),(w,length,h*1.15),clr,hazy,(0,0,a),.034)
        for sign in [-1,1]:
            pos=rot(ary((0,.272*length*sign,h+length*.137)),'Z',a)
            b.block(center+pos,(w+.145*scale,.621*length,.114*scale),"a8513e",hazy,(-sign*.477,0,a),.015)
        for j in (-.25,.25):
            pos=rot(ary((j*w,-length*.51,.574*h)),'Z',a)
            b.block(center+pos,(.162*w,.068,.316*h),"466469",hazy,(0,0,a),.008)
    point(-51,48,14.83,8.361,3.228)
    point(-40.23,44.23,6.71,4.262,1.578)
    point(-59.23,39.2,9.71,3.742,2.767)
    for j in range(5):
        for i in range(9):
            x=-60.58+2.031*i+rand(-.18,.27)
            h=3.211+j*.63
            y=42.84+2.426*j
            b.block((x,y,h*.5),(2.233,2.566,h),"9c8670",hazy)
            if rand(0,1)<.804:
                cottage(x,y,h,rand(-.428,.593),rand(.856,1.397))
            else:pine(x,y,h,rand(1.02,1.47))
    for i in range(8):
        pine(-44+rand(.02,6.042),44.723+rand(-1.26,.944),1.687,rand(.669,1.393))
    point(59.28,50.1,12.49,5.938,2.058)
    point(51.742,46.2,5.46,3.71,.91)
    for base in (-53,56.44):
        for j in range(36):
            a=rand(0,TAU)
            p=(base+(16 if base<0 else 13)*cos(a),47.3-rand(6.53,9.53)*abs(sin(a)),sea+rand(-.282,.308))
            b.ball(p,(rand(.55,2.22),rand(.48,1.68),rand(.317,1.433)),ramp("596174","a38a7d",rand(0.,.6)),hazy,9,6,(rand(-.46,.31),rand(.023,.673),a))
    for i in range(9):
        pine(58.916+rand(-1.697,8.251),49.27+rand(-.53,2.983),2.039,rand(.646,1.61))
    cottage(56.1,49.02,2.161,-.48,1.523)
    cottage(58.07,48.115,2.107,-.49,1.261)
    a=ary((53.69,49.021,2.02))
    def beacon(k):return a+ary((0,0,k))
    for za,zb,col in [(0.,1.416,"faf1c8"),(1.404,2.316,"b14230"),(2.304,3.271,"f6edcd"),(3.259,4.133,"b3422e"),(4.119,4.961,"fff2cf")]:
        lathe(b,[beacon(za),beacon(zb)],[(0,.867-.071*za),(1,.867-.071*zb)],col,hazy,32)
    pin(b,beacon(4.822),beacon(5.113),.752,"f5d8af",hazy)
    pin(b,beacon(5.105),beacon(5.174),.836,"34434e",hazy)
    pin(b,beacon(5.167),beacon(5.717),.383,"fff2b4",lamp)
    b.ring(beacon(5.503),.74,.031,"354554",hazy,38,7,AZ)
    for j in range(10):
        dx=ary((cos(j*TAU*.1),sin(j*TAU*.1),0))
        b.line([beacon(5.146)+dx*.74,beacon(5.521)+dx*.74],.027,"384551",hazy,6)
        b.line([beacon(5.192)+dx*.391,beacon(5.763)+dx*.391],.032,"474658",hazy,6)
    lathe(b,[beacon(5.708),beacon(6.164)],[(0,.549),(.24,.55),(.92,.113),(1,.024)],"882c27",hazy)
    b.line([beacon(6.11),beacon(6.845)],.032,"443c4e",hazy)
    for h in (.721,2.734,4.536):
        b.block(beacon(h)+(0.,-.86+.071*h,0.),(.207,.095,.325),"364556",hazy)
    b.finish("The two capes",root)
def sailing(root):
    boats=[]
    for k,(x,y,w,hue) in enumerate([(-16.,31.,.82,"f6efd5"),(-2.35,39.3,.836,"a54d32"),(13.67,33.2,.66,"ffe4b0"),
                                     (31.06,41.2,.851,"f6ecdc"),(40.72,34.343,.658,"ffca91")]):
        b=Batch()
        b.ball((0,0,.112*w),(1.342*w,.442*w,.218*w),"494652",satin,23,11)
        b.ball((0,0,.247*w),(1.194*w,.37*w,.12*w),"e3c99f",satin,23,9)
        pin(b,(0,0,.083),(0,0,3.725*w),.027*w,"8e6351",metal,7)
        a,t=grid(16,8)
        for s in (-1,1):
            v=vec((.057+(1.-a)*t*(1.447 if s==-1 else .904))*w*s,
                  -.214*w*np.sin(pi*t)*(1-a),
                  w*(.541+.156*t*(1.-a)+(3.05 if s==-1 else 2.612)*a))
            b.surface(v,ramp(hue,"fff5d7",.653*t) if s==-1 else "fae7cb",lamp,flip=s<0)
        boats.append((b.finish("Lateen sails",root),x,y,k))
    flock=[]
    for k in range(9):
        center=empty("Tern",root)
        b=Batch()
        b.ball(OR,(.16,.053,.046),"493743",satin,11,6)
        b.finish("Tern",center)
        twins=[]
        for s in (-1,1):
            b=Batch()
            u,t=grid(14,6)
            b.surface(vec(.427*u*s,(t-.5)*(.195-.151*u)+.18*u**2,.158*np.sin(3.78*u)-.139*t*(1-t)-.059*u**3),
                      "69555a",satin)
            twins.append(b.finish('Tern wing',center))
        a=rand(-8.1,3.06) if k<5 else rand(25,32.7)
        center.scale=(1.331,1.331,1.331)
        flock.append((center,twins,a,rand(30,47),rand(6.083,10.67),rand(0,TAU)))
    def action(t):
        for boat,x,y,k in boats:
            boat.location=(x-.41*t,y,sea+.12*cos(t*2.1+k*1.471))
            boat.rotation_euler=(.082*sin(1.719*t+k),.071*cos(3.131*t+k),-.32)
        for q,twins,x,y,z,p in flock:
            q.location=(x+1.349*t,y+1.713*t,z+.435*sin(1.66*t+p))
            q.rotation_euler=(.115,.148*sin(2*t+p),.18+.142*cos(t+p))
            for j,w in enumerate(twins):
                w.rotation_euler.y=(j*2-1)*(.514*sin(9.341*t+p)-.044)
    return action


def plumage():
    # A flow field on the vanes keeps the fine barb texture attached while
    # bones fold. The two halves slope back from their central rachis.
    m=source_material("Feather filament",.587,0,.038,.087)
    n=m.node_tree.nodes;wire=m.node_tree.links.new
    bsdf=next(a for a in n if a.type=='BSDF_PRINCIPLED')
    dye=next(a for a in n if a.type=='VERTEX_COLOR')
    uv=n.new("ShaderNodeAttribute")
    uv.attribute_name="filament"
    noise=n.new("ShaderNodeTexNoise")
    wire(uv.outputs["Vector"],noise.inputs["Vector"])
    noise.inputs["Scale"].default_value=44.637
    noise.inputs["Detail"].default_value=1.63
    shades=n.new("ShaderNodeValToRGB")
    shades.color_ramp.elements[0].position=.203
    shades.color_ramp.elements[0].color=(.703,.742,.762,1)
    shades.color_ramp.elements[1].position=.73
    shades.color_ramp.elements[1].color=(1.171,1.165,1.142,1)
    wire(noise.outputs[0],shades.inputs[0])
    tint=n.new("ShaderNodeMixRGB")
    tint.blend_type='MULTIPLY'
    tint.inputs[0].default_value=1.
    wire(dye.outputs[0],tint.inputs[1])
    wire(shades.outputs[0],tint.inputs[2])
    wire(tint.outputs[0],bsdf.inputs["Base Color"])
    bump=n.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value=.14
    bump.inputs["Distance"].default_value=.0041
    wire(noise.outputs[0],bump.inputs["Height"])
    wire(bump.outputs[0],bsdf.inputs["Normal"])
    return m

