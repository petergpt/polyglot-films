# The Rose Court / six seconds in the arcade
# All dimensions in metres. Local front is -Y.
import bpy
from math import sin, cos, atan2, exp, radians, pi, sqrt, acos, floor, tanh
from random import Random
from mathutils import Matrix, Vector, Euler
import numpy as np

TAU=2*pi
V=Vector
def mix(a,b,s): return a+(b-a)*s
def sat(x): return min(1,max(0,x))
def ease(a,b,t):
    x=sat((t-a)/(b-a))
    return x*x*(3-2*x)
def keys(t,*points):
    for (a,x),(b,y) in zip(points,points[1:]):
        if t<b:return mix(x,y,ease(a,b,t))
    return points[-1][1]
def hsvhex(code):
    return tuple(((int(code[i:i+2],16)/255+0.055)/1.055)**2.4 for i in [0,2,4])+(1,)
def mat(name,code,rough=.52,metal=0.0,*,silk=0.,emit=0.,bump=0.,scale=1.):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    n=m.node_tree.nodes
    l=m.node_tree.links.new
    p=n.get('Principled BSDF')
    c=hsvhex(code)
    p.inputs['Base Color'].default_value=c
    p.inputs['Roughness'].default_value=rough
    p.inputs['Metallic'].default_value=metal
    p.inputs['Specular IOR Level'].default_value=.32
    if silk:
        p.inputs['Specular IOR Level'].default_value=.17
        p.inputs['Sheen Weight'].default_value=silk
        p.inputs['Sheen Tint'].default_value=(1,.34,.15,1)
    if emit:
        p.inputs['Emission Color'].default_value=c
        p.inputs['Emission Strength'].default_value=emit
    if bump:
        no=n.new('ShaderNodeTexNoise')
        tc=n.new('ShaderNodeTexCoord')
        no.inputs['Scale'].default_value=scale
        no.inputs['Detail'].default_value=3.
        l(tc.outputs['Object'],no.inputs['Vector'])
        bu=n.new('ShaderNodeBump')
        bu.inputs['Distance'].default_value=bump
        bu.inputs['Strength'].default_value=.56
        l(no.outputs['Fac'],bu.inputs['Height'])
        l(bu.outputs['Normal'],p.inputs['Normal'])
        ramp=n.new('ShaderNodeValToRGB')
        ramp.color_ramp.elements[0].color=tuple(.47*x for x in c[:3])+(1,)
        ramp.color_ramp.elements[1].color=tuple(1.19*x for x in c[:3])+(1,)
        l(no.outputs['Fac'],ramp.inputs[0])
        l(ramp.outputs[0],p.inputs['Base Color'])
    return m

def rot(a,axis='Z'):return Matrix.Rotation(a,3,axis)
def pose(o,p,r=(0,0,0)):
    o.location=p
    o.rotation_euler=r.to_euler() if isinstance(r,Matrix) else r
    return o
def add(name,data,parent=None):
    o=bpy.data.objects.new(name,data)
    bpy.context.scene.collection.objects.link(o)
    o.parent=parent
    return o
def pivot(name,parent=None):return add(name,None,parent)
def mesh(name,vs,fs,m,parent=None,smooth=True,idx=None):
    data=bpy.data.meshes.new(name)
    data.from_pydata(vs,[],fs)
    if not isinstance(m,(list,tuple)):m=[m]
    for ma in m:data.materials.append(ma)
    if smooth:data.polygons.foreach_set('use_smooth',np.ones(len(fs),dtype=np.bool_))
    if idx is not None:data.polygons.foreach_set('material_index',np.asarray(idx,dtype=np.int32))
    data.update()
    return add(name,data,parent)
def update(o,verts):
    o.data.vertices.foreach_set("co",np.asarray(verts,dtype=np.float32).ravel())
    o.data.update()
def grid(nx,ny,loop=True,offset=0,reverse=False):
    fs=[]
    for j in range(ny-1):
        i=offset+j*nx
        for a in range(nx if loop else nx-1):
            b=(a+1)%nx
            f=(i+a,i+b,i+b+nx,i+a+nx)
            fs.append(f[::-1] if reverse else f)
    return fs
def dynamic(name,n,m,ma,parent=None,loop=True,reverse=False,idx=None):
    return mesh(name,[(0,0,0)]*(n*m),grid(n,m,loop,0,reverse),ma,parent,True,idx)
def subdiv(o,level=1):
    sub=o.modifiers.new('Silhouette','SUBSURF')
    sub.render_levels=sub.levels=level
    return o
def spline(ctrl,steps=4,loop=False):
    v=list(map(V,ctrl))
    y=[]
    for i in range(len(v) if loop else len(v)-1):
        a=v[i-1] if loop or i else v[0]
        b=v[i]
        c=v[(i+1)%len(v)]
        d=v[(i+2)%len(v)] if loop or i+2<len(v) else v[-1]
        for k in range(steps):
            s=k/steps
            y.append(b+0.5*s*(c-a+s*(2*a-5*b+4*c-d+s*(3*(b-c)+d-a))))
    if not loop:y.append(v[-1])
    return y
def swept(path,r,n=10,closed=False,normal=(0,0,1)):
    v=[]
    p=list(map(V,path))
    tangent=None
    for i,c in enumerate(p):
        ahead=p[(i+1)%len(p)] if closed or i+1<len(p) else c
        behind=p[i-1] if closed or i else c
        t=(ahead-behind).normalized()
        if tangent is None:
            x=t.cross(V(normal))
            if x.length<.0002:x=t.cross(V((1,0,0)))
            x.normalize()
        else:
            x=tangent.rotation_difference(t)@x
        y=t.cross(x)
        tangent=t
        s=r(i/(len(p) if closed else len(p)-1)) if callable(r) else r
        a,b=s if isinstance(s,(tuple,list,Vector)) else (s,s)
        for j in range(n):
            q=TAU*j/n
            v.append(c+x*(a*cos(q))+y*(b*sin(q)))
    if closed:v+=v[:n]
    return v
class Parts:
    def __init__(self):
        self.v=[];self.f=[];self.m=[];self.ids=[]
    def put(self,v,f,m):
        i=len(self.v)
        self.v.extend(v)
        self.f.extend(tuple(a+i for a in q) for q in f)
        if m not in self.m:self.m.append(m)
        self.ids.extend([self.m.index(m)]*len(f))
    def surface(self,rows,m,wrap=True,reverse=False):
        self.put([x for row in rows for x in row],grid(len(rows[0]),len(rows),wrap,0,reverse),m)
    def ball(self,p,s,m,r=None,n=16):
        if isinstance(s,(float,int)):s=(s,s,s)
        if r is not None and not isinstance(r,Matrix):r=Euler(r).to_matrix()
        rows=[]
        for j in range(n//2+1):
            h=pi*(j/(n//2)-.5)
            pts=[]
            for k in range(n):
                a=TAU*k/n
                x=V((cos(a)*cos(h)*s[0],sin(a)*cos(h)*s[1],sin(h)*s[2]))
                pts.append(V(p)+(r@x if r is not None else x))
            rows.append(pts)
        self.surface(rows,m)
    def tube(self,path,r,m,n=8,closed=False,steps=1):
        if steps>1:path=spline(path,steps,closed)
        self.put(swept(path,r,n,closed),grid(n,len(path)+int(closed)),m)
    def lathe(self,p,profile,m,n=32):
        x,y,z=p
        self.surface([[(x+r*cos(TAU*k/n),y+r*sin(TAU*k/n),z+h) for k in range(n)] for h,r in profile],m)
    def block(self,lo,hi,m):
        x,y,z=lo;X,Y,Z=hi
        self.put([(x,y,z),(X,y,z),(X,Y,z),(x,Y,z),(x,y,Z),(X,y,Z),(X,Y,Z),(x,Y,Z)],[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],m)
    def make(self,name,parent=None,smooth=True):
        return mesh(name,self.v,self.f,self.m,parent,smooth,self.ids)
def build(width,height,final):
    sc=bpy.context.scene
    sc.render.engine='CYCLES'
    prefs=bpy.context.preferences.addons['cycles'].preferences
    try:
        prefs.compute_device_type='METAL'
        prefs.get_devices()
        for device in prefs.devices:device.use=(device.type=='METAL')
        if any(d.use for d in prefs.devices):sc.cycles.device='GPU'
    except (TypeError, RuntimeError, AttributeError):
        sc.cycles.device='CPU'
    sc.cycles.samples=21 if final else 4
    sc.cycles.max_bounces=4
    sc.cycles.diffuse_bounces=2
    sc.cycles.glossy_bounces=2
    sc.cycles.transmission_bounces=2
    sc.cycles.use_denoising=True
    sc.cycles.use_adaptive_sampling=False
    sc.cycles.sample_clamp_indirect=3.
    sc.cycles.blur_glossy=.5
    sc.render.use_persistent_data=True
    sc.render.film_transparent=False
    sc.view_settings.view_transform='AgX'
    try:sc.view_settings.look='AgX - Medium High Contrast'
    except TypeError:pass
    sc.view_settings.exposure=-.24
    sc.world=bpy.data.worlds.new('Mediterranean blue')
    sc.world.use_nodes=True
    bg=sc.world.node_tree.nodes.get("Background")
    bg.inputs['Color'].default_value=hsvhex('BCDDFD')
    bg.inputs['Strength'].default_value=.47
    camera=bpy.data.cameras.new('35mm')
    cam=add('Winding dolly',camera)
    sc.camera=cam
    camera.sensor_width=36
    camera.clip_start=.025
    camera.dof.use_dof=True
    camera.dof.aperture_fstop=1.28
    camera.dof.aperture_blades=8
    def light(name,loc,col,power,span,target=(0,0,1.1),kind='AREA'):
        d=bpy.data.lights.new(name,kind)
        d.color=hsvhex(col)[:3]
        d.energy=power
        if kind=='AREA':d.shape='DISK';d.size=span
        else:d.angle=span
        return pose(add(name,d),loc,(V(target)-V(loc)).to_track_quat('-Z','Y').to_matrix())
    light('Long afternoon',(-7,2.2,6),'FFDFAC',7.1,.038,kind='SUN')
    light('Sky bounce',(-1.72,-2.35,3.1),'FFE6DC',159,2.3)
    light('Sunlit arcade',(2.35,1.8,3.35),'FFCB92',310,2.5)
    light('Glaze bounce',(.1,-1.64,.29),'FFE7D7',43,1.55,(0,0,.35))

    light('Over the water',(-1.34,-.82,.86),'A0DAFE',15,1.15,(0,0,.05))
    # Palette
    gold=mat('Beaten gold','FFC05A',.26,.76)
    glint=mat('Gold thread','FFCE68',.31,.53,emit=.095)
    pearl=mat('Seed pearls','FFE7B1',.24,.19)
    bronze=mat('Aged brass','98602D',.41,.68)
    gem=mat('Emerald','067875',.16,.35)
    skin=mat('Apricot terracotta','C77A50',.49)
    cheek=mat('Soft cheek','D58761',.49)
    ear=mat('Rose tint','AC4B38',.54)
    hair=mat('Espresso','1E0D16',.33,.12)
    lock=mat('Chestnut','3D1920',.31,.07)
    liner=mat('Kohl','1A0A12',.46)
    eye=mat('Ivory','FFE9D4',.26)
    iris=mat('Hazel','553124',.29,.22)
    lip=mat('Rouge','9C1025',.36)
    liplight=mat('Coral','D62A33',.4)
    ruby=mat('Velvet','750618',.47,silk=.06)
    reds=[mat('Carmine','98021B',.47,silk=.06),mat('Cinnabar','BB0116',.44,silk=.05),mat('Ruby damask','AA0318',.46,silk=.06)]
    shadow=mat('Garnet','550718',.47,silk=.05)
    shoe=mat('Satin shoes','780C1E',.25,.16)
    petals=[mat('Rose','DE072A',.42,silk=.075),mat('Petal','FE2940',.48,silk=.073),mat('Rose leaf','A90424',.45,silk=.09)]
    ivory=mat('Sun-baked ivory','F9DCAC',.71,bump=.003,scale=14)
    redstone=mat('Sienna','B25437',.71,bump=.003,scale=13)
    rust=mat('Dark sienna','8B3826',.7,bump=.004,scale=15)
    ochre=mat('Ochre','C78A54',.57,bump=.003,scale=10)
    marble=mat('Alabaster','FFE5BD',.36,bump=.001,scale=6)
    dark=mat('Midnight enamel','103544',.36)
    teal=mat('Iznik green','156D73',.33)
    turquoise=mat('Malachite','239398',.39)
    slate=mat('Salt stone','42767B',.45,bump=.0018,scale=15)
    cream=mat('Chalk','F6D3A8',.42)
    leaf=[mat('Myrtle','173C37',.64),mat('Lime','587938',.6),mat('Oil green','2B5A35',.57)]
    blossom=[mat('Vines','B32248',.57),mat('Flower','F24367',.58),mat('Calice','73173C',.52)]
    rng=Random(9047)

    # Every arch is a set of individually cut wedge-shaped voussoirs.
    stone=Parts();trim=Parts();plants=Parts()
    def arch(x,y,turn=False):
        def p(u,v,z):return (x+v,y+u,z) if turn else (x+u,y+v,z)
        spring=1.56
        def arc(a,r,v):return p(r*cos(a),v,spring+r*sin(a))
        def wedge(a,b,r,R,z0,z1,m,flat=False):
            points=[arc(A,D,H) if not flat or D==r else p(D*cos(A),H,spring+2.03) for H in (z0,z1) for D,A in [(r,a),(R,a),(R,b),(r,b)]]
            stone.put(points,[(0,1,2,3),(7,6,5,4),(4,5,1,0),(1,5,6,2),(2,6,7,3),(3,7,4,0)],m)
        for k in range(27):
            a=pi*k/27;b=pi*(k+1)/27
            m=redstone if k%2 else ivory
            wedge(a,b,1.49,1.789,-.18,.18,m)
            wedge(a,b,1.79,1.79+.0001,-.14,.14,ochre,True)
            wedge(a,b,1.46,1.49,-.182,.182,cream)
            wedge(a,b,1.789,1.839,-.186,.186,rust)
            wedge(a,b,1.84,1.879,-.176,.176,ivory)
            if k%2==0:
                trim.ball(arc((a+b)/2,1.643,-.186),(.022,.018,.022),glint,n=8)
        for h,r,v,ma in [(1.442,.016,-.178,gold),(1.805,.012,-.183,bronze),(1.902,.024,-.147,cream)]:
            trim.tube([arc(pi*k/48,h,v) for k in range(49)],r,ma,6)
        for h,H,w,ma in [(3.57,3.64,.2,rust),(3.64,3.82,.166,teal),(3.82,3.867,.218,cream),(3.867,3.95,.26,ochre)]:
            stone.block(p(-1.7,-w,h),p(1.7,w,H),ma)
        for k in range(-9,10):
            u=k*.18
            stone.put([p(u+.053*cos(i*pi/2),-.168,3.73+.068*sin(i*pi/2)) for i in range(4)],[(0,1,2,3)],cream)
    def column(x,y):
        stone.block((x-.22,y-.22,-.12),(x+.22,y+.22,.08),ivory)
        stone.block((x-.186,y-.186,.075),(x+.186,y+.186,.38),dark)
        stone.block((x-.21,y-.21,.38),(x+.21,y+.21,.405),glint)
        stone.block((x-.213,y-.213,.404),(x+.213,y+.213,.46),ivory)
        for s in [-1,1]:
            for k in range(-1,2):
                for c in [0,1]:
                    for j in [0,1]:
                        points=[]
                        for i in range(4):
                            a=.117*k+cos(i*pi/2)*.053
                            b=s*.187
                            z=.153+.145*j+.063*sin(i*pi/2)
                            points.append((x+(a if c else b),y+(b if c else a),z))
                        stone.put(points,[(0,1,2,3)],turquoise if (k+j)%2 else cream)
        trim.lathe((x,y,0),[(.447,.167),(.47,.176),(.49,.172),(.5,.145),(.54,.117),(.6,.125),(1.26,.115),(1.325,.12),(1.38,.16),(1.4,.175),(1.44,.172),(1.49,.219)],marble,32)
        for z,r in [(.516,.151),(.57,.135),(1.276,.127),(1.36,.154),(1.435,.186)]:
            trim.lathe((x,y,z),[(-.014,r-.012),(-.008,r),(.008,r),(.014,r-.012)],bronze,24)
        for k in range(14):
            a=k*TAU/14
            trim.ball((x+.155*cos(a),y+.155*sin(a),1.406),(.024,.024,.041),ochre,n=8)
        stone.block((x-.21,y-.21,1.456),(x+.21,y+.21,1.523),ochre)
        stone.block((x-.227,y-.227,1.523),(x+.227,y+.227,1.56),ivory)
    for j in range(5):
        y=1.58+3.4*j
        for x in [-1.7,1.7,-5.1,5.1]:column(x,y)
        for x in (-3.4,0,3.4):arch(x,y)
        for x in [-1.7,1.7]:
            if j<4:arch(x,y+1.7,True)
    # An orange grove in the side cloisters. Each bough splits into
    # leaf-bearing twigs and small fruit. Keep clear openings to the shade.
    fruit=mat('Oranges','FF9D2D',.47)
    bark=mat('Bark','553325',.71)
    def twig(c,d,sz,flowers=False):
        p=c+d
        trim.tube([c,c+d*.59+V((0,0,.03)),p],lambda a:.008*(1-.84*a)*sz,bark,5)
        for j in range(10):
            q=j*2.399+rng.random()
            a=p-d*.72*(1-j/10)
            w=rng.uniform(.065,.176)*sz
            f=V((cos(q),sin(q),rng.uniform(-.56,.62)))*w
            b=V((-sin(q)*.32,cos(q)*.32,rng.uniform(-.18,.17)))*w
            plants.put([a,a+.39*f-b,a+.48*f+V((0,0,.018)),a+.47*f+b,a+.83*f+b*.61,a+f,a+.81*f-b*.55],[(0,1,2),(0,2,3),(2,6,5),(2,1,6),(2,5,4),(2,4,3)],rng.choice(leaf))
        if flowers:
            for i in range(4):
                q=i*pi*.5
                plants.ball(p+V((.031*cos(q),.031*sin(q),.017*sin(q))),(.035,.031,.034),rng.choice(blossom),n=6)
        elif sz>1 and rng.random()<.106:
            plants.ball(p-V((0,0,.067)),rng.uniform(.046,.07),fruit,n=10)
    for s in [-1,1]:
        stone.block((s*2.21,-.73,-.12),(s*7.7,16,.04),ochre)
        stone.block((s*2.24,-.73,.039),(s*7.61,16,.063),marble)
        stone.block((s*5.42,.62,.027),(s*5.54,16,3.72),dark)
        for j in range(3):
            y=2.63+3.4*j
            x=s*(2.85+.61*j)
            trim.lathe((x,y,0),[(.06,.258),(.12,.26),(.21,.24),(.27,.341),(.405,.425),(.53,.4),(.58,.338),(.63,.31),(.656,.383),(.702,.383),(.705,.28),(.62,.3),(.61,.001)],teal,48)
            for z,r in [(.135,.262),(.61,.334),(.69,.391)]:
                trim.lathe((x,y,z),[(-.013,r-.01),(0,r),(.009,r-.002)],glint,36)
            trim.tube([(x,y,.58),(x+.12,y+.044,1.16),(x-.02,y,1.68)],lambda a:.075-.041*a,bark,8,steps=5)
            for k in range(16):
                q=k*2.399
                h=rng.uniform(1.41,2.5)
                rad=rng.uniform(.35,.78)
                base=V((x+.07,y,1.24))
                top=V((x+rad*cos(q),y+rad*sin(q),h))
                trim.tube([base,base.lerp(top,.57)+V((0,0,.115)),top],lambda a:.027-.021*a,bark,6,steps=2)
                for l in range(15 if j==0 else 7):
                    b=top.lerp(base,rng.random()*.58)
                    twig(b,V((rng.gauss(0,.166),rng.gauss(0,.173),rng.uniform(-.061,.265))),1.18)
        for j in range(15):
            y=rng.uniform(1.84,6.61)
            x=s*(2.15+.35*rng.random())
            base=V((x,y,.057))
            h=rng.uniform(.4,1.02)
            for k in range(5):
                top=base+V((rng.uniform(-.32,.32),rng.uniform(-.35,.35),h*rng.uniform(.53,1.02)))
                trim.tube([base,top],.008,bark,5)
                for l in range(6):
                    b=base.lerp(top,rng.uniform(.45,1))
                    twig(b,V((rng.gauss(0,.08),rng.gauss(0,.085),rng.uniform(-.022,.163))),.7,l==0)
    # Dappled light beyond fretwork screens. Insets give the distant
    # garden a second value below the stripes of the front arcade.
    lightwell=mat('Garden beyond','C99454',.62,emit=.58)
    well=mat('Deep water','176376',.49,emit=.24)
    grille=mat('Screen','325B52',.56,emit=.115)
    for s in [-1,1]:
        for j in range(4):
            y=2.91+3.4*j
            x=5.29*s
            stone.block((x-.02,y-1.70,.071),(x+.02,y+1.7,3.63),well)
            for h,w,m in [(.06,.09,ochre),(.42,.033,bronze),(.48,.05,turquoise),(.56,.036,cream),(2.99,.072,bronze)]:
                stone.block((x-.06,y-1.7,h),(x+.06,y+1.7,h+w),m)
            for k in [-1,0,1]:
                yc=y+k*.955
                def cp(u,v,d):return (x-s*d,yc+u,v)
                rim=[(-.405,.739),(-.405,1.93)]+[(.405*cos(pi*a/18),1.93+.616*sin(pi*a/18)) for a in range(18,-1,-1)]+[(.405,.739)]
                stone.put([cp(u,v,.04) for u,v in rim],[tuple(range(len(rim)))],lightwell)
                trim.tube([cp(u,v,.072) for u,v in rim],.055,ochre,n=8,closed=True)
                for i in range(-4,5):
                    for l in range(15):
                        u=i*.09+(.04 if l%2 else 0)
                        v=.82+l*.114
                        if v>1.918+.621*sqrt(max(0,1-(u/.404)**2)):continue
                        stone.put([cp(u+.049*cos(a*pi/2),v+.074*sin(a*pi/2),.061) for a in range(4)],[(0,1,2,3)],grille)
        # Low tiled troughs contain the climbers at the water's edge
        stone.block((s*1.92,1.79,.015),(s*2.74,6.96,.237),dark)
        stone.block((s*1.89,1.75,.236),(s*2.76,6.99,.273),ochre)
        stone.block((s*1.93,1.81,.27),(s*2.73,6.93,.28),bark)
        for h in [.089,.193]:
            stone.block((s*1.895,1.79,h),(s*1.922,6.96,h+.013),turquoise)
    stone.block((-12,17,-.21),(12,17.2,12),well)
    for k in range(-25,26):
        x=.30*k
        stone.block((x-.013,16.96,.12),(x+.013,17.01,4),teal)
    stone.make('Striped garden arcades',smooth=False)
    trim.make('Alabaster and chased mouldings')
    plants.make('Roses and cypresses')
    # Star-and-cross paving under a continuous, very shallow layer of water
    pave=Parts()
    pave.block((-20,-12,-.12),(20,17.2,-.032),slate)
    step=.48
    for i in range(-9,10):
        for j in range(-8,13):
            x=i*step;y=j*step
            def motif(a,b,r,z=.0):return (x+r*cos(a)+b,y+r*sin(a),-.03+z)
            def star(r,z):
                return [motif(a*pi/8,0,r*(.762 if a%2 else 1.),z) for a in range(16)]
            pave.put(star(.208,.000),[tuple(range(16))],cream)
            pave.put(star(.194,.001),[tuple(range(16))],teal if (i+j)%2 else dark)
            pave.put(star(.078,.002),[tuple(range(16))],slate)
            for a in range(4):
                q=a*pi/2
                pave.put([motif(q+.135,0,.232),motif(q+.52,0,.253),motif(q+.7854,0,.333),motif(q+1.051,0,.253),motif(q+1.436,0,.232),motif(q+.785,0,.223)],[(0,1,2,3,4,5)],turquoise)
    pave.make('Hand cut zellige',smooth=False)
    water=mat('Reflecting court','EEFAFF',.027,1.)
    nw=water.node_tree.nodes;lw=water.node_tree.links.new
    fres=nw.new('ShaderNodeFresnel')
    fres.inputs['IOR'].default_value=1.34
    amt=nw.new('ShaderNodeMath');amt.operation='MULTIPLY_ADD'
    amt.inputs[1].default_value=.85;amt.inputs[2].default_value=.185
    lw(fres.outputs[0],amt.inputs[0])
    tr=nw.new('ShaderNodeBsdfTransparent')
    tr.inputs['Color'].default_value=hsvhex('CCECF0')
    mixw=nw.new('ShaderNodeMixShader')
    lw(amt.outputs[0],mixw.inputs[0])
    lw(tr.outputs[0],mixw.inputs[1])
    lw(nw.get('Principled BSDF').outputs[0],mixw.inputs[2])
    lw(mixw.outputs[0],nw.get('Material Output').inputs[0])
    nr=406 if final else 270
    nq=176 if final else 124
    rq=np.linspace(0.,TAU,nq,endpoint=False)[None,:]
    rr=np.concatenate((np.linspace(.0001,3.65,nr-5),np.array([4.2,5.2,6.3,9.,16.])))[:,None]
    xx=rr*np.cos(rq)
    yy=rr*np.sin(rq)
    surface=dynamic('Concentric wavefronts',nq,nr,water,reverse=True)
    def disturb(t):
        h=.00017*np.sin(7*xx+3*yy+t)*np.cos(11*yy-1.6*t)
        h+=.00008*np.cos(21*xx+12*yy-2*t)
        for onset,x,y,amp in [(-.95,0.,0.,.003),(-.28,.32,-.03,.002),(.46,0.,0.,.004),(1.38,0.,0.,.010),(1.62,.15,0,.003),(2.55,0.,0.,.0075),(3.43,0.,0.,.0054),(4.09,0.,0.,.0048),(4.45,0.,0.,.008),(4.73,.28,-.08,.005),(5.27,.0,.0,.004)]:
            u=t-onset
            if u<=0 or u>4:continue
            r=rr if x==0 else np.sqrt((xx-x)**2+(yy-y)**2)
            dr=r-u*.88
            h=h+amp*ease(0,.12,u)*np.exp(-.75*r-(dr/(.18+.06*u))**2)*np.cos(dr*52)
        update(surface,np.stack((xx,yy,h),axis=-1))

    # The figure. One turn origin under the ball of the supporting foot.
    footwork=pivot('Supporting toe')
    carriage=pivot('Port de bras',footwork)
    torso=pivot('Rib cage',carriage)
    head=pivot('Spot',torso)
    # Sectioned face with orbital hollows, cheekbones and a continuous nose.
    profile=spline([(-.012,.003,.009,-.058),(-.007,.027,.037,-.044),(.005,.044,.061,-.022),(.024,.061,.076,-.006),(.054,.074,.084,.005),(.075,.081,.088,.007),(.092,.081,.09,.008),(.12,.083,.096,.009),(.144,.081,.094,.011),(.17,.073,.087,.014),(.194,.056,.071,.018),(.214,.015,.021,.018),(.216,.001,.001,.018)],5)
    def sculpture(x,z):
        nose=exp(-((z-.071)/.032)**2)*exp(-(x/.010)**2)*.011
        nose+=exp(-((z-.05)/.009)**2)*exp(-(x/.014)**2)*.012
        nose+=exp(-((z-.045)/.005)**2)*exp(-((abs(x)-.010)/.006)**2)*.004
        return nose+.004*exp(-((abs(x)-.046)/.026)**2-((z-.065)/.015)**2)-.004*exp(-((abs(x)-.035)/.023)**2-((z-.089)/.012)**2)
    def facey(x,z):
        j=next((k for k,a in enumerate(profile) if a[0]>=z),len(profile)-1)
        a=profile[max(0,j-1)];b=profile[j]
        f=a.lerp(b,sat((z-a[0])/max(.00001,b[0]-a[0])))
        return f[3]-f[2]*sqrt(max(0,1-(x/f[1])**2))-sculpture(x,z)
    rows=[]
    for z,rx,ry,cy in profile:
        row=[]
        for j in range(112):
            a=TAU*j/112
            x=rx*sin(a);row.append((x,cy-ry*cos(a)-sculpture(x,z)*max(cos(a),0),z))
        rows.append(row)
    Q=Parts()
    Q.surface(rows,skin)
    Q.make('Cheekbones',head)
    Q=Parts()
    eyes=pivot('Eyelids',head);eyes.location.z=.087
    E=Parts()
    jewels=[]
    for s in [-1,1]:
        Q.ball((s*.0105,facey(.0105,.044)-.0008,.044),(.003,.0018,.00115),ear,n=10)
        Q.ball((s*.079,.004,.062),(.011,.014,.022),skin,n=14)
        Q.ball((s*.086,-.006,.062),(.006,.007,.012),ear,n=14)
        Q.ball((s*.087,-.012,.046),.0076,glint)
        Q.ball((s*.087,-.016,.046),.005,gem)
        def eyelid(i,j):
            x=s*(.0123+.046*i)
            z=.084+.006*i+sin(pi*i)**.8*mix(-.005,.009,j)
            y=facey(x,z)-.0017-.0034*sin(pi*i)*sin(pi*j)
            return (x,y,z-.087)
        E.surface([[eyelid(i/24,k/8) for i in range(25)] for k in range(9)],eye,False,s<0)
        x=s*.0351;y=facey(x,.088)-.0049
        E.ball((x,y,.001),(.0083,.0026,.0081),iris,(0,0,s*.36),n=20)
        E.ball((x,y-.0012,.001),(.0058,.002,.0061),liner,(0,0,s*.36))
        E.ball((x-.002,y-.0034,.0041),.0019,pearl,n=10)
        lash=[eyelid(i/24,1) for i in range(25)]
        lash.extend([(s*.061,facey(.061,.094)-.003,.006),(s*.0645,facey(.0645,.095)-.005,.009)])
        E.tube(lash,lambda a:.0002+.00195*sin(pi*a*.99)**.6,liner)
        E.tube([eyelid(i/24,0) for i in range(25)],lambda a:.00072*sin(pi*a)**.5,ear)
        for k in range(4):
            a=V(eyelid(.71+k*.066,1))
            E.tube([a,a+V((s*.003,-.003,.0025)),a+V((s*.006,-.003,.004))],lambda v:.00087*(1-v),liner,n=5)
        brow=[]
        for j in range(22):
            f=j/21
            x=s*(.012+.051*f)
            z=.104+.0075*sin(f*pi*.94)-.002*f
            brow.append((x,facey(x,z)-.001,z))
        Q.tube(brow,lambda a:(.0003+.0025*(1-a**1.8)*ease(0,.15,a)),hair,n=10)
        # Mobile drop earrings
        J=Parts()
        J.tube([(.016*sin(k*TAU/28),0,-.022+.021*cos(k*TAU/28)) for k in range(28)],.00185,glint,closed=True)
        J.ball((0,0,-.032),(.007,.005,.012),gold)
        J.ball((0,-.003,-.032),(.0055,.005,.009),gem)
        J.ball((0,0,-.047),.0054,pearl)
        jwl=J.make('Filigree',head)
        jwl.location=(s*.088,-.014,.045)
        jewels.append((s,jwl))
    E.make('Lashes',eyes)
    for sign,ma in [(1,lip),(-1,liplight)]:
        def lipline(i,j):
            x=.0235*i
            z=.0245+.0041*i*i+sign*j*(1-i*i)*(.0048+.0024*sign*exp(-((abs(i)-.32)/.2)**2))
            return (x,facey(x,z)-.001-(1.-i*i)*(.002+.002*sin(pi*j)),z)
        Q.surface([[lipline(i/16,k/6) for i in range(-16,17)] for k in range(7)],ma,False,sign<0)
    Q.tube([lipline(i/16,0) for i in range(-16,17)],lambda a:.00065*sin(pi*a),shadow,n=6)
    Q.make('Jewellery, brows and smile',head)
    # Glossy swept hair, rolled chignon, individual curls and roses
    H=Parts()
    def hairline(a,u):
        b=.305+.192*cos(a)-.245*(1-cos(a))-.2*abs(sin(a))**2-.089*exp(-((a%TAU-pi)/.7)**2)
        w=mix(b,pi*.5,u)
        return (.097*sin(a)*cos(w),.012-.115*cos(a)*cos(w),.101+.128*sin(w))
    H.surface([[hairline(k*TAU/72,j/24) for k in range(72)] for j in range(25)],hair)
    H.ball((0,.11,.141),(.076,.063,.067),hair,n=24)
    for s in [-1,1]:
        for k in range(13):
            a=k/12
            p=[(-.015+.033*a,-.089+.082*a,.157+.072*a),(.049*s,-.084+.084*a,.153+.063*a),(.081*s,-.042+.062*a,.119+.064*a),(.093*s,.017+.044*a,.106+.047*a),(.072*s,.079,.12+.02*a),(.022*s,.138,.14)]
            H.tube(p,lambda v:.002+.008*sin(pi*v)**.5,lock if k%5==1 else hair,n=8,steps=4)
        H.tube([(s*.082,-.025,.133),(s*.082,-.037,.092),(s*.072,-.05,.069),(s*.078,-.041,.052)],lambda v:.0065*(1-v)**.55,hair,n=10,steps=6)
    for j in range(4):
        H.tube([(.067*cos(q),.11+.046*sin(j*.92+.08)+.006*sin(q*6+j),.141+.054*sin(q)) for q in [i*TAU/54 for i in range(54)]],.013,lock if j==2 else hair,closed=True)
    H.make('Escargot chignon',head)
    def rose(p,s,axis):
        flower=Parts()
        r=V(axis).normalized().to_track_quat('Z','Y').to_matrix()
        for j in range(19):
            a=j*2.3999
            size=.33+.69*(j/18)**.74
            b=1.74-size*.65
            def petal(i,h):
                q=a+i*b+.5*h
                radius=size*(.27+.62*h*h+.18*i*i+.1*sin(h*pi))
                z=.24*h+.52*sin(h*1.87)-.26*i*i+.29*(1-size)-.16*size*h*h+.042*cos(i*pi*2)
                return V(p)+s*(r@V((radius*cos(q),radius*sin(q),z)))
            flower.surface([[petal(i/5,h/5) for i in range(-5,6)] for h in range(6)],petals[1 if j%5==2 else 0 if j>4 else 2],False,True)
        flower.make('Rose',head)
    rose((-.069,-.008,.157),.059,(-.58,-.86,.52))
    rose((-.06,.058,.172),.045,(-.85,-.16,.61))
    rose((-.074,.067,.115),.036,(-1,.12,.26))
    comb=Parts()
    for i in range(-4,5):
        a=i*.184
        comb.tube([(0,.084,.145),(.107*sin(a),.103,.15+.093*cos(a))],.002,gold)
        comb.ball((.107*sin(a),.103,.15+.093*cos(a)),.0056,pearl)
    comb.make('Peineta',head)

    # Sculpted bodice, lacing, jewellery. The rib-cage rotates around the waist.
    wa=1.123
    def section(z,rx,ry,y=0):
        return (z-wa,rx,ry,y)
    def bustpoint(a,z,rx,ry,cy):
        x=sin(a)*rx
        return V((x,cy-cos(a)*ry-.022*exp(-((abs(x)-.072)/.061)**2-((z+wa-1.348)/.06)**2)*max(0,cos(a)),z))
    def bustrows(profile):
        return [[bustpoint(TAU*k/80,*v) for k in range(80)] for v in spline(profile,4)]
    B=Parts()
    B.surface(bustrows([section(1.27,.132,.098),section(1.333,.161,.104),section(1.379,.172,.101),section(1.439,.188,.088),section(1.46,.188,.083),section(1.478,.161,.074),section(1.494,.087,.061),section(1.514,.057,.053),section(1.558,.05,.049),section(1.625,.05,.049),section(1.637,.052,.051)]),skin)
    B.make('Neck and shoulders',torso)
    cst=[section(1.091,.152,.116),section(1.121,.141,.109),section(1.168,.14,.112),section(1.245,.155,.119),section(1.291,.17,.126),section(1.339,.18,.128),section(1.379,.183,.118),section(1.409,.186,.109)]
    prof=spline(cst,4)
    def dresspoint(a,v,offset=0):
        z,x,y,c=prof[v]
        z+=(-.037*exp(-(sin(a)/.24)**2)-.035*max(0,-cos(a))+.008*sin(18*a)**2)*(v/(len(prof)-1))**6
        return bustpoint(a,z,x+offset,y+offset,c)
    C=Parts()
    C.surface([[dresspoint(k*TAU/120,v) for k in range(120)] for v in range(len(prof))],reds[0])
    for j in [0,1,len(prof)-2,len(prof)-1]:
        C.tube([dresspoint(k*TAU/140,j,.002) for k in range(140)],.004 if j in [0,len(prof)-1] else .00165,glint,n=7,closed=True)
    for k in range(14):
        a=k*TAU/14
        C.tube([dresspoint(a*(1 if k>7 else 1),j,.001) for j in range(len(prof))],.0016,glint if k%2==0 else ruby,n=6)
    for s in [-1,1]:
        for j in range(4,26,4):
            C.tube([dresspoint(a*s,v,.003) for a,v in [(.0001,j),(.133,j+2),(.245,j+3),(.328,j+2),(.35,j)]],.0014,glint,n=6,steps=3)
            C.ball(dresspoint(s*.31,j+1,.005),.0038,gold,n=8)
    # Necklace follows the collarbones.
    C.tube([(0,-.106,1.422-wa),(-.045,-.092,1.451-wa),(-.068,-.059,1.483-wa),(-.063,.04,1.51-wa),(0,.062,1.514-wa),(.063,.04,1.51-wa),(.068,-.059,1.483-wa),(.045,-.092,1.451-wa)],.0025,glint,n=8,closed=True,steps=5)
    for z in [1.412,1.147]:
        y=-.124 if z<1.2 else -.108
        C.ball((0,y,z-wa),(.015,.008,.02),glint)
        C.ball((0,y-.006,z-wa),(.010,.006,.016),gem)
    C.make('Gold and pomegranate',torso)

    # Soft limbs lofted along curved centre lines at each exposure.
    def limb(name,parent,radii):
        n=16
        vals=spline([(a,r) for a,r in radii],3)
        obj=dynamic(name,n,len(vals),skin,parent)
        def place(a,b,c):
            path=[]
            for u,r in vals:
                if u<.86:v=a+(b-a)*u
                elif u>1.14:v=b+(c-b)*(u-1)
                else:
                    s=(u-.86)/.28
                    v=b+(a-b)*(.14*(1-s)**2)+(c-b)*(.14*s*s)
                path.append(v)
            update(obj,swept(path,lambda i:vals[round(i*(len(vals)-1))][1],n,normal=(0,1,0)))
        return place
    sleeves=Parts()
    def cuff(a,u):
        r=.072+.023*sin(pi*u)+.007*cos(a*12)*u
        z=.043-.145*u+.005*cos(12*a)*u
        return (r*cos(a),r*sin(a),z)
    sleeves.ball((0,0,.019),(.076,.076,.068),ruby,n=24)
    sleeves.surface([[cuff(j*TAU/72,i/12) for j in range(72)] for i in range(13)],reds[0],True,True)
    sleeves.tube([cuff(j*TAU/84,1) for j in range(84)],.004,glint,n=7,closed=True)
    for k in range(12):
        sleeves.tube([cuff(TAU*k/12,i/10) for i in range(11)],.0018,glint,n=5)
    bracelet=Parts()
    for d,r in [(-.018,.034),(-.006,.032),(.006,.032)]:
        bracelet.lathe((0,0,d),[(-.004,r-.003),(0,r),(.005,r-.002)],glint)
    for i in range(12):
        a=i*TAU/12
        bracelet.ball((.031*cos(a),.031*sin(a),-.007),.0044,gem if i%2 else glint,n=8)
    def arm(s):
        upper=limb('Arm',torso,[(0,.063),(.22,.065),(.53,.054),(.78,.043),(.94,.037),(1,.039),(1.113,.04),(1.27,.043),(1.51,.039),(1.75,.03),(1.93,.025),(2.04,.024)])
        sleeve=sleeves.make('Gathered cap',torso)
        bangle=bracelet.make('Bracelets',torso)
        palm=pivot('Wrist',torso)
        hand=Parts()
        hand.ball((.043,0,0),(.057,.038,.020),skin,n=20)
        hand.ball((.048,s*.019,-.004),(.04,.024,.019),skin,(0,0,s*.36))
        hand.make('Palm',palm)
        fingers=[]
        for i in range(5):
            F=Parts()
            length=[.071,.081,.088,.079,.066][i]
            radii=[.012,.0108,.0107,.0101,.009][i]
            F.tube([(0,0,.0),(.42*length,0,.002),(.74*length,0,.008),(.97*length,0,.016),(length,0,.017)],lambda u:radii*(1-.36*u)*(.18+.82*(1-ease(.91,1,u))),skin,n=10,steps=3)
            F.ball((length*.892,0,.007),(.009,.0055,.0031),lip,(0,-.35,0),10)
            f=F.make('Finger',palm)
            f.location=([.034,.077,.083,.079,.073][i],s*[.028,.027,.008,-.011,-.028][i],.0)
            fingers.append(f)
        def gesture(t,spin):
            u=t+s*.065
            lift=keys(u,(0,-58 if s<0 else -39),(.59,-10 if s<0 else 7),(1.43,54+s*6),(2.52,53-s*9),(3.06,48-s*3),(3.9,17+s*22),(4.44,-12+s*12),(5.012,-47+s*3),(5.79,-20+s*6),(6.19,-22+s*6))
            bend=keys(u,(0,-149 if s<0 else -27),(.33,-84 if s<0 else -17),(.78,41+s*12),(1.45,117+s*4),(2.46,127-s*7),(3.05,108+s*9),(3.88,40+s*24),(4.41,-7+s*11),(4.99,98+s*4),(5.84,14+s*9),(6.28,8+s*7))
            wrist=keys(u,(0,-166 if s<0 else -52),(.37,-118 if s<0 else -46),(.83,4+s*17),(1.46,146-s*9),(2.49,145+s*8),(3.08,130+s*6),(3.81,15+s*21),(4.43,-26+s*13),(5.06,137+s*2),(5.82,27+s*9),(6.2,14+s*8))
            reach=keys(u,(0,.3),(.66,.15),(1.6,.38),(3.19,.38),(4.2,.18),(5.02,.755),(5.6,.48),(6.2,.41))
            def direct(a,d):
                a=radians(a)
                return V((s*cos(a)*cos(d),-sin(d),sin(a)*cos(d)))
            a=V((s*.187,-.000,1.445-wa))
            w=direct(lift,.10-.21*spin)
            b=a+.30*w
            v=direct(bend,reach)
            c=b+.266*v
            upper(a,b,c)
            pose(sleeve,a,w.to_track_quat('-Z','Y').to_matrix())
            pose(bangle,c-v*.016,v.to_track_quat('Z','Y').to_matrix())
            d=direct(wrist,.154+.15*sin(5*t+s))
            openhand=keys(t,(0,.13),(.82,.55),(1.53,.2),(2.88,.28),(3.99,.75),(5.05,.01),(5.71,1),(6.1,.95))
            normal=V((0,-1,.1))
            across=normal.cross(d).normalized()
            norm=d.cross(across)
            roll=s*keys(t,(0,-.66),(.74,-1.8),(1.51,-.37),(3.5,.07),(4.63,-1.35),(5.09,-.48),(5.55,-.24),(6.17,-.53))
            pose(palm,c,Matrix((d,across,norm)).transposed()@rot(roll,'X'))
            for i,f in enumerate(fingers):
                f.rotation_euler=(0,-(.075+.42*(1-openhand)+(.11 if i==0 else 0)),s*([.54,.065,.019,-.019,-.13][i]+openhand*[.32,.2,.052,-.095,-.237][i]))
        return gesture
    arms=[arm(-1),arm(1)]
    def leg(s):
        L=limb('Leg',footwork,[(0,.089),(.19,.093),(.48,.081),(.77,.056),(.929,.051),(1,.054),(1.09,.05),(1.26,.058),(1.46,.055),(1.74,.036),(1.9,.031),(2.035,.029)])
        # Heel and instep measured from the toe. Rotate the whole shoe
        # around the ball when the dancer rises onto demi-pointe.
        f=Parts()
        def shoeform(y,w,h,z,ma):
            rows=[]
            for a,b,c,d in spline(list(zip(y,w,h,z)),4):
                rows.append([(b*cos(TAU*i/24),a,d+c*sin(TAU*i/24)) for i in range(24)])
            f.surface(rows,ma,True,True)
        shoeform([-.036,-.025,.018,.066,.132,.18,.21,.219],[.001,.031,.045,.038,.032,.035,.031,.001],[.003,.021,.028,.026,.028,.038,.028,.002],[.027,.026,.029,.039,.055,.053,.05,.047],shoe)
        shoeform([.034,.066,.126,.157,.189,.205],[.001,.031,.035,.032,.033,.004],[.012,.022,.032,.035,.03,.008],[.045,.056,.082,.09,.082,.067],skin)
        f.lathe((0,.18,0),[(0,.021),(.005,.023),(.031,.027)],shoe,20)
        f.tube([(-.036,.073,.035),(-.033,.085,.074),(.002,.115,.103),(.034,.139,.084),(.028,.149,.051)],.004,gold,8,steps=4)
        f.ball((0,.042,.059),(.014,.011,.006),glint,n=12)
        foot=f.make('Crimson slippers',footwork)
        ank=Parts()
        ank.lathe((0,0,0),[(0,.035),(.005,.036),(.012,.035)],gold)
        anklet=ank.make('Ankle bells',footwork)
        def step(t,body,spin):
            rise=ease(.64,1.5,t)*(1-ease(4.45,4.97,t))
            hip=body+V((s*.096,.00,.973))
            if s<0:
                toe=V((0,0,.001))
                angle=-.29
                pitch=.14+.432*rise+.054*sin(4.1*t)*spin
            else:
                sweep=ease(.27,1.77,t)*(1-ease(4.02,4.82,t))
                toe=V((.374-.252*sweep+.046*sin(t*5.2)*spin,-.131+.235*sweep,.002+.142*sweep+.052*sin(t*4.7)*spin))
                angle=.59+.28*spin
                pitch=.48+.74*sweep
            R=rot(angle)@rot(pitch,'X')
            toe.z+=.025*sin(pitch)-.0056*cos(pitch)-.0028
            pose(foot,toe,R)
            ankle=toe+R@V((0,.157,.092))
            knee=(hip+ankle)*.5+V((s*.018,-.068,.001))
            if s>0:knee+=V((.102*spin,-.135*spin,.007))
            else:knee.x+=.02*spin
            L(hip,knee,ankle)
            pose(anklet,ankle+(knee-ankle).normalized()*.042,(knee-ankle).to_track_quat('Z','Y').to_matrix())
        return step
    legs=[leg(-1),leg(1)]

    # A low-contrast woven pattern. Barycentric interpolation on the
    # surface locks the little red lozenges to moving cloth.
    for cloth in reds:
        nt=cloth.node_tree
        p=nt.nodes.get('Principled BSDF')
        tint=nt.nodes.new('ShaderNodeMixRGB')
        col=p.inputs['Base Color'].default_value[:]
        tint.inputs[1].default_value=col
        tint.inputs[2].default_value=(col[0]*.58,col[1],col[2]*1.45,1.)
        weave=nt.nodes.new('ShaderNodeAttribute')
        weave.attribute_name='Brocade'
        nt.links.new(weave.outputs['Fac'],tint.inputs[0])
        nt.links.new(tint.outputs[0],p.inputs['Base Color'])
    # The skirt is cut by distance down a curved meridian. Raising the
    # meridian redistributes the same cloth from bell to disc. Tier rims
    # and their gold bands share vertices, so the embroidery cannot slip.
    underslip=Parts()
    underslip.surface([[(rx*cos(k*TAU/88),ry*sin(k*TAU/88),z) for k in range(88)] for z,rx,ry in spline([(.812,.245,.2),(.939,.209,.179),(.995,.197,.164),(1.067,.173,.134),(1.116,.151,.119),(1.144,.147,.112)],3)],ruby)
    underslip.lathe((0,0,0),[(1.101,.153),(1.112,.155),(1.123,.152)],gold,72)
    for j in range(24):
        a=j*TAU/24
        def sash(q,f):
            r=.156+.042*f+.004*sin(f*pi)
            return (r*cos(q),(r-.029)*sin(q),1.102-.113*f)
        underslip.tube([sash(a+.125*sin(pi*k/2/8),k/8) for k in range(9)],.0018,glint,n=6)
        underslip.tube([sash(a-.125*sin(pi*k/2/8),k/8) for k in range(9)],.0018,glint,n=6)
        underslip.ball(sash(a,.38),.0048,pearl,n=8)
        underslip.ball(sash(a+.127,.914),.0043,gold,n=8)
    underslip.make('Sash',carriage)
    layers=[]
    for tier,(u0,u1,cloth) in enumerate([(-.03,.948,shadow),(-.025,.372,reds[0]),(.251,.574,reds[1]),(.451,.775,reds[0]),(.642,1.014,reds[2])]):
        n=512 if final else 240
        if tier==0:
            f=np.linspace(0,1,23)
            ids=[0]*(len(f)-1)
        else:
            f=np.array([0,.079,.164,.25,.339,.416,.502,.577,.648,.71,.778,.823,.849,.86,.876,.91,.948,.953,.980,.993,1.])
            ids=[0]*(len(f)-1)
            for i,c in [(12,1),(13,2),(15,3),(16,1),(17,2),(18,1),(19,2)]:ids[i]=c
        item=dynamic('Flounce '+str(tier),n,len(f),[cloth,gold,glint,ruby],carriage,reverse=True,idx=np.repeat(ids,n))
        a=np.linspace(0,TAU,n,endpoint=False)[None,:]
        v=f[:,None]
        if tier:
            a1=16*a+pi*tier/4
            line=.75*np.exp(-((np.abs(np.cos(a1))-.21-.51*np.sin(pi*(v-.19)/.68))/.193)**2)
            motif=(line+.16*np.cos(8*a1)**6)*np.sin(np.pi*np.clip((v-.17)/.67,0,1))**.6
            dye=item.data.attributes.new(name='Brocade',type='FLOAT',domain='POINT')
            dye.data.foreach_set('value',motif.astype(np.float32).ravel())
        layers.append((item,a,v,tier,u0,u1))
    def skirt(t,flare):
        for item,a,v,i,u0,u1 in layers:
            u=u0+(u1-u0)*v
            # Transport each ring by the past rotation of the waist. The
            # rim keeps turning as the torso brakes, then recoils.
            lag=turn(t)-np.array([turn(t-.025-.216*b) for b in u[:,0]])[:,None]
            lag+=.113*sin(5.09*t-1.61)*u-.193*exp(-((t-4.814)/.241)**2)*u
            q=a-lag
            wave=4*a-3.2*t+1.93*u
            h=12*a+1.6*u+1.13*np.sin(4*a-.7*t)+.6*np.cos(3*a+t)
            ridges=np.sin(h)+.27*np.sin(2*h+.5)+.23*np.cos(7*a+3*u+.5*t)
            roll=.68*np.cos(3*a-3.55*t+u)+.19*np.sin(6*a-3.2*t-1.7*u)+.14*np.sin(9*a+t)
            pitch=.117+flare*1.168
            delta=.73-.53*flare
            angle=pitch+delta*u
            R=.211+(.878+.18*flare)*(np.cos(pitch)-np.cos(angle))/delta
            Z=.982-(.862+.16*flare)*(np.sin(angle)-np.sin(pitch))/delta
            fold=(.012+.048*u)*ridges+(.014+.018*flare)*np.cos(wave)*u
            opening=0.
            if i:
                curl=32*a+np.sin(h)*1.23+1.5*v+1.22*i-.85*t
                opening=.009+.052*v**1.56+(.015+.015*u)*np.sin(curl)*v**1.79
                opening+=.007*np.sin(2*curl+.75)*v**2
                if i==1:opening*=np.minimum(1,v*4)
                scallop=.017*np.cos(curl)*v**2
                R=R+np.sin(angle)*scallop
                Z=Z-np.cos(angle)*scallop
            R=R+np.cos(angle)*(fold+opening)+flare*(.044*roll+.014*ridges)*u
            Z=Z+np.sin(angle)*(fold+opening)+(.019+.084*flare)*u*roll
            Z=Z+.066*(1-flare)*u**3*np.maximum(0,-np.sin(a))**3+.058*flare*u*np.cos(a-.3*t)+.017*np.sin(h)*u
            X=R*np.cos(q)
            Y=(R-.035*(1-u)**2)*np.sin(q)
            update(item,np.stack((X,Y,Z),axis=-1))
    # Fallen rose leaves are gathered into two interleaved helical updraughts.
    # Each petal is a small cupped surface with a heart-shaped undulating tip.
    litter=[]
    rng=Random(4299)
    for k in range(149):
        flying=k<100
        side=k%2
        slot=k/100
        q=pi*side+.28+slot*2.93+rng.uniform(-.53,.53) if flying else rng.random()*TAU
        r0=rng.uniform(.724,1.76) if flying else rng.uniform(.48,2.08)
        size=rng.uniform(.019,.038) if flying else rng.uniform(.017,.032)
        phase=rng.random()*TAU
        c=rng.choice([0,0,1,1,2])
        F=Parts()
        def curled(j,k):
            x=j*(.066+.81*sin(k*2.56)**.69)
            y=-1+2*k-(.19*exp(-j*j*27)+.056*cos(7*j+phase))*k**4
            z=.24*x*x+.29*k*k+.149*sin(2*j+phase)*k-.19*sin(3*k)
            return (size*x,size*y,size*z)
        F.surface([[curled(j/5,h/7) for j in range(-5,6)] for h in range(8)],petals[c],False)
        o=F.make('Damask petal')
        start=1.461+2.42*slot+rng.uniform(-.093,.104)
        top=start+rng.uniform(.97,1.89)*(1-.32*slot)
        end=max(top+.75,rng.uniform(4.32,5.47)+.61*slot)
        alt=rng.uniform(.87,2.31)
        speed=rng.uniform(1.28,2.02)
        offset=rng.uniform(-.31,.41)
        litter.append((o,flying,q,r0,phase,start,top,end,alt,speed,offset,size))
    def bloom(t):
        for o,flying,q,r0,phase,start,top,end,alt,speed,offset,size in litter:
            fly=t-start
            free=ease(0,.21,fly)*(1-ease(end-.166,end,t)) if flying else 0
            r=r0
            a=q
            z=.271*size
            if flying and t>start:
                u=min(end-start,fly)
                rise=sat(u/(top-start))
                fall=sat((t-top)/(end-top))
                progress=sin(pi*.5*rise)**1.49*(1-fall**1.58)
                r=mix(r0,1.32+offset,ease(0,.53,u))+.143*sin(3.77*u+phase)*progress
                a+=speed*(u-.77*max(0,u-1.6))+.67*ease(0,.53,u)
                z+=alt*progress+.067*sin(7.36*u+phase)*progress
                # Place the front of the petal cloud to either side of the face.
                if sin(a)<0:
                    z-=.76*ease(.58,.16,abs(r*cos(a)))*ease(1.32,1.6,z)
            x=r*cos(a)+.022*sin(t*1.7+phase)
            y=r*sin(a)+.026*cos(t*1.12+q)
            z+=.002*sin(t*6.2+q)
            twist=phase+2.37*min(end-start,max(0,fly)) if flying else phase+.14*t
            pose(o,(x,y,z),(free*(.71+1.32*sin(8.16*t+phase)),free*(.67+1.31*cos(6.11*t+q)),twist))
    # Tiny coronets of kicked-up water break the point of contact.
    drops=[]
    droplets=mat('Beads of water','C9F5FF',.092,.78,emit=.175)
    B=Parts();B.ball((0,0,0),1.,droplets,n=8)
    for i in range(44):
        d=B.make('Spray')
        drops.append((d,rng.uniform(-.095,.091),rng.uniform(.136,.343),rng.uniform(.034,.176),rng.random()*TAU,rng.uniform(.0028,.0061)))
    def spray(t):
        for d,delay,duration,r,a,sz in drops:
            u=min((t-delay-ts for ts in (0.,.51,1.4,2.59,3.43,4.08,4.5,5.29) if t-delay-ts>0),default=2.)
            f=sat(u/duration)
            rad=.033+r*f
            d.location=(rad*cos(a),rad*sin(a)-.021,4.903*u*(duration-u) if f<1 else -.18)
            d.scale=(sz,sz,sz*(1.18+.45*cos(2*a)))
    def turn(t):
        # Integrate a trapezoidal speed profile to hit both front views.
        v=sat((t-1.5)/3.)
        d=.128
        dist=v*v/(2*d) if v<d else 1-d-(1-v)**2/(2*d) if v>1-d else v-.5*d
        return 2*TAU*dist/(1-d)
    def draw(t):
        spin=ease(1.5,1.89,t)*(1-ease(4.12,4.5,t))
        flare=keys(t,(-.5,.004),(.61,.026),(1.28,.061),(1.57,.056),(2.32,.97),(2.67,.91),(3.24,1.026),(3.74,.946),(4.23,1.),(4.46,.94),(4.91,.41),(5.39,.006),(5.64,.072),(6.22,.005))
        ang=turn(t)+radians(keys(t,(-.15,-12),(.64,9),(1.2,-15),(1.5,0),(4.5,0),(4.85,8),(5.55,-3),(6.21,1)))
        rotbody=keys(t,(-.12,8),(.67,-8),(1.35,6),(1.85,7),(2.99,-1),(4.16,-7),(4.5,0),(5.29,6),(6.16,-1))
        rise=ease(.63,1.58,t)*(1-ease(4.39,5.04,t))
        body=V((.079-.081*rise+.012*cos(t*3.2),.04+.013*sin(2.2*t),.047*rise+.011*sin(4.6*t-.41)-.029*exp(-((t-4.9)/.26)**2)))
        pose(footwork,(0,0,0),(0,0,ang))
        pose(carriage,body)
        pose(torso,(0,0,wa),(.018*cos(t*4.1),.045*sin(t*3.8+.43),radians(rotbody)))
        spot=-.91*sin(ang)*spin
        glance=radians(keys(t,(-.1,-19),(.74,18),(1.34,-7),(1.65,.3),(4.45,0),(4.91,-14),(5.64,3),(6.2,-1)))
        pitch=radians(keys(t,(-.1,-9),(.63,4),(1.35,9),(2.42,1),(3.68,5),(4.53,1),(5.,-11),(5.74,3),(6.19,1)))
        pose(head,(0,-.01,1.589-wa),(pitch,.066*cos(t*3.71),spot+glance-radians(rotbody)*.62))
        eyes.scale.z=1-.96*sum(exp(-((t-a)/.061)**2) for a in [.31,1.51,3.41,5.032])
        for s,j in jewels:j.rotation_euler=(.193*sin(8*t+s),-.45*spin*s+.15*sin(9.5*t+s),.27*s+spin*.36)
        for motion in arms:motion(t,spin)
        for motion in legs:motion(t,body,spin)
        skirt(t,flare)
        disturb(t)
        bloom(t)
        spray(t)
        high=ease(-.51,3.23,t)*(1-ease(3.28,6.43,t))
        z=.783+.685*high
        distance=4.56+.17*rise-.094*ease(4.03,6.27,t)
        camera.lens=37.1-1.01*rise
        pos=V((-.094+.177*ease(-.16,5.89,t),-distance,z))
        follow=ease(.395,1.09,t)*(1-ease(4.36,5.15,t))
        target=V((.045*(1-rise),.014,.79+.163*follow+.025*high+.049*exp(-((t-1.153)/.354)**2)))
        pose(cam,pos,(target-pos).to_track_quat('-Z','Y').to_matrix())
        camera.dof.focus_distance=(target-pos).length
    return draw

