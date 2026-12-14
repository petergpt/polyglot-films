"""Monsoon Matinee. A street, an interval, the last auto home."""
import bpy
import math
import random
from math import sin, cos, sqrt, exp, log, pi, atan, atan2, asin, radians, floor
from mathutils import Vector, Euler
import numpy as np

TAU = 2*pi
def clamp(x,a=0,b=1): return min(max(a,x),b)
def smooth(x):
    x=clamp(x)
    return x*x*(3-2*x)
def mix(a,b,x): return a+(b-a)*x
def col(h):
    if isinstance(h,str):
        h=h.strip('#')
        return tuple((((int(h[i:i+2],16)/255+.055)/1.055)**2.4) for i in [0,2,4])
    return tuple(h)

def mesh_obj(name,parent=None):
    me=bpy.data.meshes.new(name)
    ob=bpy.data.objects.new(name,me)
    bpy.context.scene.collection.objects.link(ob)
    if parent: ob.parent=parent
    return ob

def null(name,loc=(0,0,0),parent=None):
    ob=bpy.data.objects.new(name,None)
    bpy.context.scene.collection.objects.link(ob)
    ob.parent=parent
    ob.location=loc
    return ob

class Model:
    """Collect many small surfaces into a single moving part."""
    def __init__(self,name,parent=None):
        self.name,self.parent=name,parent
        self.v=[]; self.f=[]; self.mat=[]; self.s=[]; self.lookup={}
    def emit(self,material,points,faces,rounded=False):
        offset=len(self.v)
        self.v.extend(points)
        self.f.extend(tuple(i+offset for i in f) for f in faces)
        self.mat.extend([self.lookup.setdefault(material,len(self.lookup))]*len(faces))
        self.s.extend([rounded]*len(faces))
    def sheet(self,m,points):
        self.emit(m,points,[tuple(range(len(points)))])
    def box(self,m,c,d,rz=0):
        x,y,z=c; u,v,w=[i/2 for i in d]
        ca,sa=cos(rz),sin(rz)
        self.emit(m,[(x+i*ca-j*sa,y+j*ca+i*sa,z+k) for k in [-w,w] for i,j in [(-u,-v),(u,-v),(u,v),(-u,v)]],
                  [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)])
    def loft(self,m,rows,loop=True,caps=False,soft=True,holes=None):
        w=len(rows[0]); h=len(rows)
        faces=[]
        for j in range(h-1):
            for i in range(w if loop else w-1):
                if holes and holes(i,j):continue
                a=j*w+i; b=j*w+(i+1)%w
                faces.append((a,b,b+w,a+w))
        if caps:
            faces+=[tuple(reversed(range(w))),tuple(range((h-1)*w,h*w))]
        self.emit(m,[p for row in rows for p in row],faces,soft)
    def ball(self,m,c,r,n=12,h=8):
        x,y,z=c; u,v,w=(r,r,r) if isinstance(r,(int,float)) else r
        self.loft(m,[[(x+u*sin(b)*cos(a),y+v*sin(b)*sin(a),z-w*cos(b)) for a in (TAU*i/n for i in range(n))]
                        for b in (pi*(.001+.998*j/h) for j in range(h+1))],caps=True)
    def tube(self,m,a,b,r,n=8,r2=None,caps=True):
        a,b=Vector(a),Vector(b); t=(b-a).normalized()
        u=t.orthogonal().normalized(); v=t.cross(u)
        ds=[cos(i*TAU/n)*u+sin(i*TAU/n)*v for i in range(n)]
        self.loft(m,[[tuple(c+rad*d) for d in ds] for c,rad in [(a,r),(b,r if r2 is None else r2)]],caps=caps)
    def wire(self,m,pts,r,n=6,closed=False):
        pts=list(map(Vector,pts))
        if closed:pts=pts+[pts[0]]
        u=(pts[1]-pts[0]).orthogonal().normalized()
        rows=[]
        for i,p in enumerate(pts):
            a=pts[i-1] if i else (pts[-2] if closed else p)
            b=pts[i+1] if i<len(pts)-1 else (pts[1] if closed else p)
            t=(b-a).normalized()
            v=t.cross(u).normalized();u=v.cross(t)
            rows.append([tuple(p+r*(u*cos(k*TAU/n)+v*sin(k*TAU/n))) for k in range(n)])
        self.loft(m,rows)
    def finish(self,cast=True,visible=True):
        ob=mesh_obj(self.name,self.parent)
        me=ob.data
        me.from_pydata(self.v,[],self.f)
        for m in self.lookup: me.materials.append(m)
        me.polygons.foreach_set('material_index',self.mat)
        me.polygons.foreach_set('use_smooth',self.s)
        me.update()
        ob.visible_shadow=cast; ob.visible_camera=visible
        self.v.clear();self.f.clear();self.s.clear();self.mat.clear()
        return ob

def rounded(cx,cy,rx,ry,r,n=8):
    return [(cx+u*(rx-r)+r*cos(a),cy+v*(ry-r)+r*sin(a))
            for k,(u,v) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)])
            for a in ((k+i/n)*pi/2 for i in range(n+1))]

def light(name,loc,target,power,c,size=1,parent=None,kind='AREA',length=None):
    data=bpy.data.lights.new(name,kind)
    data.energy=power;data.color=col(c)
    if kind=='AREA':
        data.shape='DISK';data.size=size
        if length:
            data.shape='RECTANGLE'; data.size_y=length
    if kind=='SPOT':
        data.spot_size=radians(65);data.spot_blend=.85
        data.shadow_soft_size=size
    if kind=='POINT': data.shadow_soft_size=size
    ob=bpy.data.objects.new(name,data); bpy.context.scene.collection.objects.link(ob)
    ob.parent=parent;ob.location=loc
    if target: ob.rotation_euler=(Vector(target)-Vector(loc)).to_track_quat('-Z','Y').to_euler()
    return ob

def make_nodes(tree):
    def node(name,**options):
        n=tree.nodes.new(name)
        for key,value in options.items():setattr(n,key,value)
        return n
    def link(out,inp):tree.links.new(out,inp)
    def op(mode,x,y=0):
        n=node('ShaderNodeMath',operation=mode)
        for i,a in enumerate([x,y]):
            if isinstance(a,(int,float)):n.inputs[i].default_value=a
            else:link(a,n.inputs[i])
        return n.outputs[0]
    return node,link,op

def material(name,color,rough=.4,metal=0,lit=None,energy=0,grain=0,bump=0,scale=3,coat=0,fog=True):
    m=bpy.data.materials.new(name);m.use_nodes=True
    tree=m.node_tree; tree.nodes.clear()
    node,link,op=make_nodes(tree)
    out=node('ShaderNodeOutputMaterial')
    emitonly=color is None
    if emitonly:
        bs=node('ShaderNodeEmission')
        bs.inputs['Color'].default_value=col(lit)+(1,)
        bs.inputs['Strength'].default_value=energy
    else:
        bs=node('ShaderNodeBsdfPrincipled')
        bs.inputs['Base Color'].default_value=col(color)+(1,)
        bs.inputs['Metallic'].default_value=metal
        bs.inputs['Roughness'].default_value=rough
        bs.inputs['Coat Weight'].default_value=coat
        bs.inputs['Coat Roughness'].default_value=.115
        if energy:
            bs.inputs['Emission Color'].default_value=col(lit or color)+(1,)
            bs.inputs['Emission Strength'].default_value=energy
        if grain or bump:
            noise=node('ShaderNodeTexNoise')
            link(node('ShaderNodeNewGeometry').outputs['Position'],noise.inputs['Vector'])
            noise.inputs['Scale'].default_value=scale
            noise.inputs['Detail'].default_value=4
            if grain:
                ramp=node('ShaderNodeValToRGB')
                for i,k in enumerate([1-grain,1+grain*.3]):
                    e=ramp.color_ramp.elements[i]; e.position=[.28,.71][i]
                    e.color=tuple(f*k for f in col(color))+(1,)
                link(noise.outputs[0],ramp.inputs[0]);link(ramp.outputs[0],bs.inputs['Base Color'])
            if bump:
                h=node('ShaderNodeBump')
                h.inputs['Strength'].default_value=.45;h.inputs['Distance'].default_value=bump
                link(noise.outputs[0],h.inputs['Height']);link(h.outputs[0],bs.inputs['Normal'])
    if fog:
        split=node('ShaderNodeSeparateXYZ')
        link(node('ShaderNodeNewGeometry').outputs['Position'],split.inputs[0])
        distance=op('MAXIMUM',op('SUBTRACT',split.outputs['Y'],6),0)
        pct=op('SUBTRACT',1,op('POWER',math.e,op('MULTIPLY',distance,-.028)))
        air=node('ShaderNodeEmission')
        air.inputs[0].default_value=(.105,.215,.378,1)
        blend=node('ShaderNodeMixShader')
        link(pct,blend.inputs[0]);link(bs.outputs[0],blend.inputs[1]);link(air.outputs[0],blend.inputs[2])
        bs=blend
    link(bs.outputs[0],out.inputs[0])
    if hasattr(m.cycles,'emission_sampling_method'):m.cycles.emission_sampling_method='NONE'
    return m

def glow(name,c,power,fog=True):
    return material(name,None,lit=c,energy=power,fog=fog)

def configure(s,final):
    s.render.engine='CYCLES'
    cycles=s.cycles
    prefs=bpy.context.preferences.addons['cycles'].preferences
    try:
        prefs.compute_device_type='METAL'
        prefs.get_devices()
        for dev in prefs.devices:dev.use=dev.type=='METAL'
        if any(dev.use for dev in prefs.devices):cycles.device='GPU'
    except Exception as err:print('Cycles CPU fallback',err)
    cycles.samples=16 if final else 4
    cycles.use_denoising=True
    cycles.use_adaptive_sampling=False
    cycles.max_bounces=3
    cycles.diffuse_bounces=1
    cycles.glossy_bounces=2
    cycles.transmission_bounces=2
    cycles.transparent_max_bounces=4
    cycles.sample_clamp_indirect=16
    cycles.blur_glossy=.25
    cycles.seed=125
    s.render.use_persistent_data=True
    s.view_settings.view_transform='AgX'
    s.view_settings.look='AgX - Medium High Contrast'
    s.view_settings.exposure=.35
    s.render.film_transparent=False
    w=bpy.data.worlds.new("Rain over the bay"); s.world=w; w.use_nodes=True
    tree=w.node_tree;tree.nodes.clear()
    node,link,op=make_nodes(tree)
    bg=node('ShaderNodeBackground')
    xyz=node('ShaderNodeSeparateXYZ')
    D=node('ShaderNodeTexCoord').outputs['Normal']
    link(D,xyz.inputs[0])
    clouds=node('ShaderNodeTexNoise')
    clouds.inputs['Scale'].default_value=5.2
    clouds.inputs['Detail'].default_value=4
    link(D,clouds.inputs['Vector'])
    k=op('ADD',op('MULTIPLY',xyz.outputs['Z'],-1.75),op('MULTIPLY',clouds.outputs[0],.4))
    sky=node('ShaderNodeValToRGB')
    sky.color_ramp.elements[0].color=(.51,.76,1.22,1)
    sky.color_ramp.elements[1].color=(.048,.11,.27,1)
    link(k,sky.inputs[0]);link(sky.outputs[0],bg.inputs['Color'])
    link(bg.outputs[0],node('ShaderNodeOutputWorld').inputs[0])
    try:
        tree=bpy.data.node_groups.new('Diffusion glass','CompositorNodeTree')
        tree.interface.new_socket(name="Image",in_out='OUTPUT',socket_type="NodeSocketColor")
        node,link,op=make_nodes(tree)
        rl=node('CompositorNodeRLayers')
        prev=rl.outputs['Image']
        for strength,size,threshold in [(1.05,.29,1.3),(.34,.86,2.1)]:
            gl=node('CompositorNodeGlare')
            if 'Type' in gl.inputs: gl.inputs['Type'].default_value='Fog Glow'
            if 'Quality' in gl.inputs:gl.inputs['Quality'].default_value='High'
            for key,val in [('Threshold',threshold),('Size',size),('Strength',strength)]:
                if key in gl.inputs:gl.inputs[key].default_value=val
            link(prev,gl.inputs['Image']);prev=gl.outputs['Image']
        link(prev,node('NodeGroupOutput').inputs[0]);s.compositing_node_group=tree
    except Exception as err:print("No diffusion:",err)


def build(width,height,final):
    s=bpy.context.scene
    configure(s,final)
    rng=random.Random(93166)
    R=rng.uniform
    choose=rng.choice
    camdata=bpy.data.cameras.new('25mm coated lens')
    cam=bpy.data.objects.new("Over the gutter",camdata)
    bpy.context.scene.collection.objects.link(cam);s.camera=cam
    camdata.lens=23.2;camdata.sensor_width=36
    camdata.clip_start=.035;camdata.clip_end=220
    camdata.dof.use_dof=True
    camdata.dof.aperture_fstop=3.6;camdata.dof.aperture_blades=8
    road_yaw=.204
    street=null("Matinee");street.rotation_euler.z=road_yaw
    black=material('Oiled iron','111821',.29,.53)
    ebony=material('Lacquer','10131c',.24,.28,coat=.5,fog=False)
    brass=material('Brass','d79647',.25,.84)
    silver=material('Nickel','9bb1bc',.17,.91,fog=False)
    paint=material('Limestone','c59b73',.52,grain=.68,bump=.033,scale=1.3)
    ivory=material('Stone fillet','f0cf9f',.43,grain=.43,bump=.008)
    jade=material('Glazed tile','12535a',.28,.15,grain=.54,coat=.53)
    deep=material('Bottle green','092431',.21,.44,coat=.65)
    rose=material('Oxblood','72202b',.26,.28,grain=.22,coat=.34)
    paving=material('Basalt pavement','37404a',.23,grain=.68,bump=.012,scale=4,coat=.42)
    step=material('Stair','948778',.22,grain=.47,bump=.014,scale=3,coat=.55)
    rust=material('Rust','522824',.49,.45,grain=.62,bump=.004)
    amber=glow('Honeyed glass','ff9942',4.2)
    incandescent=glow('Carbon filament','ffb259',12)
    lemon=glow('Butter','ffd692',4.9)
    ruby=glow('Vermilion neon','ff3017',5.3)
    mint=glow('Aqua neon','3cead6',3.2)
    backdrop=glow('Amber lobby','ff8327',1.19)
    bulbs=[glow('Chase %02d'%i,'ff9c34',7) for i in range(20)]
    chase_nodes=[next(n for n in m.node_tree.nodes if n.type=='EMISSION').inputs['Strength'] for m in bulbs]
    lamp=glow('Arc lamp','ffdfa0',29)
    st=Model("Ceremonial steps and kerb",street)
    for side,edge in [(1,3.97),(-1,3.72)]:
        st.box(paving,(side*(edge+3),27,.037),(6,62,.18))
        for i in range(-4,56):
            st.box(choose([paving,paving,step]),(side*edge,i+.5,.071),(.17,.986,.155))
            st.box(black,(side*(edge-.095),i+.5,.037),(.04,.97,.078))
        for i in range(1,12):
            v=i*3.7
            for j in range(9):
                st.box(black,(side*(edge-.235),v+.044*j,.013),(.24,.025,.009))
    for j in range(4):
        st.box(step,(6.44+.32*j,12,.138+.122*j),(3.15,11.3-j*.29,.132))
        st.box(brass,(4.86+.32*j,12,.182+.122*j),(.028,11.28-j*.29,.028))
    for i in [7.05,9.35,14.88,17.04]:
        st.tube(black,(4.655,i,.15),(4.655,i,.75),.068,12,.055)
        st.tube(brass,(4.655,i,.62),(4.655,i,.71),.062,12)
        st.ball(brass,(4.655,i,.767),.074)
    st.finish()

    a=Model("The Regent • terracotta, silk, brass",street)
    a.box(paint,(11,11,7.15),(7.75,20.8,13.9))
    a.box(rose,(6.97,11,2.28),(.32,20.72,4.25))
    a.box(deep,(6.78,11,.62),(.24,20.72,.89))
    for z,r,h,m in [(4.3,.35,.23,ivory),(4.5,.46,.11,brass),(4.62,.43,.055,mint),
                    (4.8,.32,.20,paint),(7.18,.44,.26,jade),(7.39,.56,.11,ivory),
                    (7.52,.44,.055,ruby),(7.68,.53,.06,brass),(10.82,.44,.36,ivory),(11.07,.5,.1,jade),
                    (13.78,.72,.61,paint),(14.14,.90,.15,brass)]:
        a.box(m,(7.07-r/2,11,z),(r,20.96,h))
    for i in range(9):
        v=1.69+2.28*i
        a.box(deep,(6.987,v,6.02),(.32,1.75,2.16))
        for j in (-1,0,1):
            a.box(choose([jade,brass,backdrop,deep]),(6.81,v+j*.494,5.91),(.08,.414,1.62))
            a.box(brass,(6.74,v+j*.494,6.62),(.11,.40,.06))
        for x in [-.94,.94]:
            a.box(ivory,(6.91,v+x,5.98),(.49,.135,2.4))
        for z in [5.04,6.75,6.91]:
            a.box(brass,(6.7,v,z),(.125,1.82,.061))
        a.box(jade,(7,v,9.16),(.42,1.91,2.84))
        for x in [-.57,0,.57]:
            a.box(deep,(6.65,v+x,9.16),(.39,.37,2.65))
            a.box(brass,(6.49,v+x,9.82),(.12,.09,3.45))
            for z in [8.36,8.54,8.72]:
                a.box(amber,(6.38,v+x,z),(.09,.22,.044))

    # Doors with leaded transoms and interior slatted light
    for i in range(8):
        v=7.42+i*1.32
        a.box(brass,(6.77,v,1.96),(.33,1.306,2.98))
        a.box(choose([amber,backdrop,backdrop,amber]),(6.58,v,2.025),(.045,1.165,2.71))
        for j in [-1,1]:
            a.box(deep,(6.529,v+j*.31,1.72),(.053,.54,1.96))
            a.box(backdrop,(6.495,v+j*.31,1.92),(.05,.464,1.42))
            a.box(rose,(6.455,v+j*.31,.932),(.063,.46,.355))
            for z0 in [1.228,1.312,2.457,2.528]:
                a.box(brass,(6.452,v+j*.31,z0),(.064,.49,.021))
            for r0 in [.115,.074]:
                a.wire(brass,[(6.422,v+j*.31+cos(k*pi/2)*r0,1.893+.286*(r0/.115)*sin(k*pi/2)) for k in range(4)],.011,6,True)
            for sign in [-1,1]:
                a.tube(brass,(6.422,v+j*.31,1.894+sign*.284),(6.422,v+j*.31,1.894+sign*.577),.009,6)
            a.ball(amber,(6.413,v+j*.31,1.893),.042,8,5)
            a.box(brass,(6.405,v+j*.12,1.53),(.101,.048,.57))
        a.box(brass,(6.44,v,2.64),(.13,1.27,.098))
        for j in range(-4,5):
            a.tube(brass,(6.44,v,2.675),(6.44,v+j*.146,3.413-abs(j)*.05),.014)
    for v in [4.02,5.83,6.69,9.39,12.04,14.65,17.33,18.14,20.46]:
        a.box(jade,(6.45,v,2.093),(.67,.29,3.76))
        a.box(brass,(6.075,v,2.113),(.09,.24,3.72))
        for z in [.64,.81,2.97,3.13]:
            a.box(black,(6.1,v,z),(.21,.33,.085))
        a.tube(lemon,(6.045,v,1.97),(6.045,v,2.8),.108,12)
        for z in (1.91,2.833):
            a.tube(brass,(6.045,v,z),(6.045,v,z+.067),.16,12)
        for a1 in [-1,1]:
            a.tube(brass,(5.95,v+.07*a1,1.93),(5.95,v+.07*a1,2.89),.018)
    # Tall stepped fin tower with vertical fluting
    for j in range(-7,8):
        v=12+j*.384;u=6.265+abs(j)*.057
        z=15.67-abs(j)*.75
        a.box(choose([ivory,paint]),(u,v,(5+z)/2),(.84,.35,z-5))
        a.box(jade,(u-.397,v,(5.2+z)/2),(.14,.174,z-5.2))
        a.tube(mint if abs(j)%2==1 else amber,(u-.487,v,5.22),(u-.487,v,z-.18),.038)
        a.box(brass,(u-.12,v,z),(.77,.35,.144))
    a.finish()

    # Rounded, layered marquee with travelling light sockets
    a=Model("Canopy, stepped fascia, scalloped valance",street)
    ctr=(5.535,12.18)
    def perimeter(offset=0):
        return rounded(*ctr,1.963+offset,5.086+offset,.856+offset,15)
    def layer(m,z,height,r,top=None):
        a.loft(m,[[(x,y,h) for x,y in perimeter(k)] for h,k in [(z-height/2,r),(z+height/2,r if top is None else top)]],caps=True,soft=False)
    layer(brass,3.485,.088,-.11)
    layer(rose,3.582,.134,.054)
    layer(brass,3.671,.055,.081)
    layer(deep,3.741,.118,.069)
    layer(mint,3.823,.03,.082)
    layer(rose,4.113,.544,.028)
    layer(brass,4.389,.089,.092)
    layer(ruby,4.45,.043,.093)
    layer(deep,4.531,.106,.141)
    layer(brass,4.62,.082,.175)
    layer(jade,4.71,.119,.122,.019)
    layer(ruby,4.782,.023,.032)
    for z in [3.544,3.603,3.9,4.316,4.503,4.56]:
        a.wire(brass,[(x,y,z) for x,y in perimeter(.13 if z>4.46 else .056)],.021,6,True)
    def onpath(points,n):
        edges=[(Vector(v1),Vector(v2)) for v1,v2 in zip(points,points[1:]+points[:1])]
        length=sum((q-p).length for p,q in edges)
        remaining=0
        for p,q in edges:
            d=(q-p).length
            while remaining<d:
                vec=p.lerp(q,remaining/d)
                yield vec.x,vec.y
                remaining+=length/n
            remaining-=d
    for k,z in enumerate([3.571,3.746,4.517]):
        for i,(x,y) in enumerate(onpath(perimeter([.104,.12,.196][k]),204)):
            if x>6.79:continue
            a.ball(bulbs[(i+3*k)%20],(x,y,z),.056,10,6)
    for k in range(4):
        for i,(x,y) in enumerate(onpath(perimeter(-.2-.155*k),152-k*9)):
            if x>6.5:continue
            a.ball(bulbs[(i+2*k)%20],(x,y,3.423),(.053,.053,.063),8,5)
    # Repeated sun diamonds, warm opal center
    for i,(x,y) in enumerate(onpath(perimeter(.048),64)):
        if x>6.67:continue
        points=list(onpath(perimeter(.048),64))
        d=(Vector(points[(i+1)%64])-Vector(points[i-1])).normalized()
        for length,depth,m in [(.208,.172,brass),(.142,.118,amber),(.074,.074,rose)]:
            a.sheet(m,[(x+u*d.x,y+u*d.y,4.117+v) for u,v in [(-length,0),(0,depth),(length,0),(0,-depth)]])
            x+=d.y*.009;y-=d.x*.009
    # Fan crest on long and short faces. A brass film reel in the heart
    for x,y,dx,dy,w0 in [(3.464,12.28,0,-1,1.59),(5.39,7.02,1,0,1.13)]:
        def p(u,z,h=0):return (x+dx*u+dy*h,y+dy*u-dx*h,4.145+z)
        def arc(r,a0,a1,h):
            return [p(w0*r*cos(k),w0*r*sin(k),h) for k in [mix(a0,a1,i/32) for i in range(33)]]
        a.sheet(deep,[p(0,0,.09)]+arc(1,0,pi,.09))
        for k in range(19):
            theta=pi*(k+.5)/19
            a.sheet(brass if k%2 else amber,[p(0,0,.18)]+[p(w0*.942*cos(theta+j),w0*.942*sin(theta+j),.18) for j in [-.049,.049]])
        for r,h,m,rad in [(1,.13,brass,.066),(.98,.18,ruby,.026),(.945,.21,brass,.033),(.60,.22,brass,.042),(.46,.25,mint,.028)]:
            a.wire(m,arc(r,0,pi,h),rad,8)
        for j in range(23):
            theta=pi*(j+.5)/23
            a.ball(bulbs[(j*2)%20],p(w0*1.04*cos(theta),w0*1.04*sin(theta),.154),.052,8,6)
        a.tube(brass,p(0,0,.15),p(0,0,.36),w0*.34,36)
        a.tube(deep,p(0,0,.36),p(0,0,.38),w0*.303,36)
        a.wire(amber,arc(.316,0,TAU,.386),.027,8)
        for j in range(5):
            theta=pi/2+TAU*j/5
            u,v=w0*.191*cos(theta),w0*.191*sin(theta)
            a.tube(brass,p(u,v,.38),p(u,v,.41),w0*.097,16)
            a.tube(lemon,p(u,v,.41),p(u,v,.42),w0*.077,16)
        a.ball(amber,p(0,0,.412),.065,8,6)
    fascia=a.finish();fascia.scale.y=.92;fascia.location.y=1.645
    light("Portico spill",(5.64,10.2,3.225),(3.45,9,.1),530,'ff9b45',2,street,length=5.1)
    light("Footlights",(5.24,15.3,3.27),(4.89,14.2,.3),288,'ffaf59',2.5,street)
    light("Cabochon",(4.26,7.19,5.1),(5.4,8.5,7.9),485,'ec6937',1.86,street)
    light("Tower wash",(3.72,12.4,5.4),(6.45,12.6,8.4),673,'ffac58',2.15,street)


    # Chawls, projecting galleries and little shops
    facades=[material('Distemper '+c,c,.59,grain=.81,bump=.046,scale=.73) for c in ['607286','5c645e','5d4b52','3a5a63','9d7762','486176']]
    glass=[material('Window '+c,c,.22,.31,lit=c,energy=p) for c,p in [('122537',.22),('102336',.27),('454a55',.54),('ff9147',1.5),('ffcb7d',2.6),('5da6bc',.88)]]
    night=glow('Streetlight','ade5f7',6)
    a=Model('Verandahs with turned railings',street)
    for side,origin in [(-1,1),(1,21.42)]:
        low=origin
        while low<58:
            span=R(5.3,10.8)
            baycount=round(span/1.73)
            bay=span/baycount;mid=low+.5*span
            u=R(6.2,7.65); floors=rng.randint(3,6)
            wall=choose(facades)
            a.box(wall,(side*(u+2.55),mid,1.525*floors),(5.1,span-.19,3.05*floors))
            trim=choose([jade,paint,rust,paving])
            for j in range(floors):
                z=3.05*j
                a.box(trim,(side*(u-.08),mid,z+2.98),(.51,span-.2,.17))
                for k in range(baycount):
                    v=low+(k+.5)*bay
                    a.box(black,(side*(u-.06),v,z+1.47),(.17,bay*.712,2.29))
                    for p0 in [-1,1]:
                        a.box(choose(glass),(side*(u-.151),v+p0*bay*.166,z+1.58),(.054,bay*.287,1.82))
                    a.box(trim,(side*(u-.17),v,z+2.132),(.12,bay*.71,.067))
                    if k%2==1 and j:
                        for k0 in range(3):
                            a.box(rust,(side*(u-.25),v,z+1.15+.133*k0),(.12,bay*.768,.084))
                    if j==0:a.box(trim,(side*(u-.7),v+bay/2,1.61),(.26,.28,3.32))
                if j and (rng.random()<.7 or low<15):
                    a.box(trim,(side*(u-.55),mid,z+.046),(1.31,span-.16,.17))
                    for h in [.22,.86]:a.box(black,(side*(u-1.13),mid,z+h),(.071,span,.065))
                    for k in range(round(span/.22)):
                        v=low+.22*k
                        a.box(black,(side*(u-1.13),v,z+.482),(.039,.038,.83))
                    for k in range(baycount):
                        a.box(trim,(side*(u-1.09),low+k*bay,z+1.55),(.102,.103,3.05))
            a.tube(black,(side*(u+1.7),mid,3.05*floors),(side*(u+1.7),mid,3.05*floors+1.58),1.08,12)
            a.tube(black,(side*u,low+.31,.3),(side*u,low+.31,3.05*floors+2.81),.067)
            a.tube(trim,(side*(u-.35),low+.53,.3),(side*(u-.35),low+.53,3.05*floors),.081)
            low+=span
    for j in range(26):
        u=R(-27,24);v=R(52,79);h=R(6.2,31.2)
        a.box(choose(facades),(u,v,h/2),(R(2,8),6,h))
        for k in range(6):
            a.box(choose(glass),(u+R(-1,1),v-3.05,R(3,h)),(.77,.14,1.16))
        a.tube(black,(u,v,h-.1),(u,v,h+R(.5,5)),.064)
    a.finish()

    # Awnings of wet cloth. Each tarpaulin sags between two taut ropes.
    canvas=[material('Waxed cotton '+c,c,.32,.11,grain=.5,bump=.011,scale=7,coat=.89) for c in ['b32221','014e60','e77428','633653','be3028','356255','ba733c']]
    bamboo=material('Bamboo','926844',.36,grain=.5,coat=.3)
    flower=[material('Market '+c,c,.38,coat=.42) for c in ['ffb326','e53a10','6b9d36','f16419','ce2433']]
    leaf=material('Leaf','174439',.35,coat=.64)
    spills=[];vendors=Model('Night market',street)
    a=vendors
    for k in range(11):
        side=-1 if k<8 else 1
        v=(5.92+3.29*k) if k<8 else (22+(k-8)*3.41)
        edge=R(2.67,3.14); front=side*edge
        h=R(2.18,2.49);skew=R(-.21,.21)
        for j in [-1,1]:
            x=front+R(-.13,.13);y=v+1.665*j
            a.tube(bamboo,(x,y,.08),(front,y,h+.37),.042)
            for z in [h-.115,h+.053,h+.154]:
                a.tube(rust,(front,y,z),(front,y,z+.048),.059)
        a.tube(bamboo,(front,v-1.68,h),(front,v+1.68,h),.046)
        a.tube(black,(front,v-1.67,h),(side*6.14,v-1.67,3.49),.036)
        def awning(t,b):
            d=sin(b*pi)
            return (side*(edge+3.26*t+.061*sin(b*pi*5)),
                    v+(b-.5)*3.37+skew*t,
                    h+1.227*t-.15*sin(t*pi)-.097*d+.049*sin(15*pi*b+t*.37)-.039*sin(9*b+t*6))
        for p0 in range(12):
            m=ivory if k in [1,4,7] and p0%2 else canvas[k%7]
            rows=[[awning(j/8,(p0+i/4)/12) for i in range(5)] for j in range(9)]
            a.loft(m,rows,False)
            lower=[(x,y,z-.256-.095*sin(i*pi/4)) for i,(x,y,z) in enumerate(rows[0])]
            a.loft(m,[rows[0],lower],False)
            a.wire(choose([brass,bamboo]),lower,.009,4)
            if p0%2==0:
                spills.append(lower[2])
        if k<=6:
            for b in [-1.25,-.06,1.12]:
                H=h-R(.18,.46)
                x=side*(edge+.436);y=v+b
                a.tube(black,(x,y,h+.13),(x,y,H),.013)
                a.tube(black,(x,y,H),(x,y,H-.11),.047,12,.178)
                a.tube(incandescent,(x,y,H-.115),(x,y,H-.127),.152,12)
                a.ball(lamp,(x,y,H-.149),.074,8,6)
            a.box(bamboo,(side*4.57,v,.67),(.924,2.97,.16))
            for d in [-1,1]:
                for p0 in [-1,1]:
                    a.box(bamboo,(side*4.57+d*.351,v+p0*1.31,.414),(.068,.072,.59))
            for j in range(4):
                y=v-.994+j*.671; x=side*4.458
                m=choose(flower)
                a.tube(bamboo,(x,y,.712),(x,y,.916),.225,12,.327)
                for k0 in range(29):
                    theta=R(0,TAU);d=sqrt(R(0,1))*.261
                    a.ball(m,(x+d*cos(theta),y+d*sin(theta),1.069-.59*d+R(-.027,.047)),.054,7,4)
            for j in range(5):
                x=side*(edge+.162);y=v+R(-1.37,1.37);ll=R(.28,.83)
                a.tube(bamboo,(x,y,h-.025),(x,y,h-ll),.012,5)
                m=choose(flower)
                for q in range(11):
                    a.ball(m,(x+R(-.04,.04),y+R(-.04,.04),h-.11-q*ll*.09),(.047,.051,.054),7,4)
            if k in [0,1,3,5]:
                light('Bazaar', (side*(edge+.31),v,h-.463),(side*(edge+.987),v,.69),82,'ff9a44',1,street)
    a.finish()
    a=Model("Tangled wires and street lamps",street)
    for side,ys in [(-1,[8.3,18.9,34.2,51.4]),(1,[20.31,37.5,53.6])]:
        for v in ys:
            x=side*3.95
            a.tube(black,(x,v,.06),(x,v,6.121),.086,12,.052)
            a.tube(black,(x,v,.04),(x,v,.58),.143,12,.103)
            a.tube(black,(x,v,5.58),(x-side*1.29,v,6.11),.037)
            a.wire(black,[(x,v,6.05),(x,v,6.41),(x-side*1.58,v,6.19),(x-side*1.8,v,6.044)],.046)
            a.ball(black,(x-side*1.8,v,6.018),(.426,.21,.116))
            a.ball(night,(x-side*1.8,v,5.948),(.356,.161,.085))
        for v,w in zip(ys,ys[1:]):
            for j in range(6):
                dr=R(.3,1.3);z=R(5.3,6.4)
                a.wire(black,[(side*3.95+.136*j,mix(v,w,i/21),z-dr*sin(pi*i/21)) for i in range(22)],.012 if j%2 else .019,4)
    for v in [14.48,20.31,23.6,28.1,35.81,46.31]:
        for j in range(rng.randint(2,6)):
            z=R(6.5,9.2);sag=R(.78,2.01);d=R(-.96,.96)
            a.wire(black,[(-7+.56*i,v+d*i/5,z-sag*sin(pi*i/25)) for i in range(26)],.018,5)
    for i in range(4):
        for k in range(2):
            v=26+i*8.21
            a.ball(choose([lamp,ruby,night]),(-1.74+k*1.12+.51*i,v,.756),(.117,.056,.097))
    a.finish()
    # Windswept coconut crowns emerging between the roofs
    a=Model('Above the balconies',street)
    for x,y,z in [(-4.44,13.4,9.16),(-5.72,27.6,11.91),(5.96,22.57,12.07),(4.77,28.56,8.66),(-3.85,39.4,12.84)]:
        d=1 if x<0 else -1
        a.wire(rust,[(x-d*(1-j/12)**2,y+.44*(1-j/12),z*j/12) for j in range(13)],.132)
        for j in range(19):
            angle=j*2.4;axis=Vector((cos(angle),sin(angle),0))
            side=Vector((-axis.y,axis.x,0));up=Vector((0,0,1));base=Vector((x,y,z))
            r=R(1.8,3.44);h=R(.14,1.5);droop=R(-1.34,1.44)
            def f(t):
                return base+axis*(t*r)+up*(sin(pi*t)*h+droop*t)+Vector((-.78*t*t,.15*t*t,0))
            a.wire(leaf,[f(k/15) for k in range(16)],.029,4)
            for k in range(20):
                t=k/21; w=sin((t+.05)*pi)*.41
                for g in [-1,1]:
                    a.sheet(leaf,[f(t),f(t+.06),f(t+.08)+side*w*g-up*R(.16,.47)])
    a.finish()
    light("Mumbai sky",(0,9,15.4),(-1,7,0),970,'83c9ff',11,street)
    light("Blue street lamp",(-2.12,8.3,5.78),(.37,4.82,.07),392,'69c9ff',1.26,street)
    light("Marquee key",(3.48,6.47,4.04),(-.57,2.68,.55),365,'ff9e49',2.02,street,length=4.4)


    patron = pedestrian(street,black,brass)
    wave = flood(final)
    ride = motor(street,black,ebony,brass,silver,lemon,ruby,lamp)
    rain = downpour(street,spills)
    spray = splash()

    def draw(t):
        q=smooth((t-3.74)/1.36); settle=smooth((t-5.12)/1.13)
        yaw=-.009+.012*sin(.96*t)+.089*q-.055*settle
        pitch=.102+.009*sin(.69*t)-.013*q
        cam.location=(.06-.082*t/6+.025*sin(t*1.2),-.35+.635*smooth(t/5.66),.523-.128*smooth(t/4.74)+.005*sin(2*t))
        cam.rotation_euler=(pi/2+pitch,0,yaw)
        camdata.dof.focus_distance=max(2.47,position(t)[1]-.22)+4.5*smooth((t-5.1)/.94)
        for i,n in enumerate(chase_nodes):
            phase=cos(TAU*(i/20-1.19*t))
            n.default_value=.263+20*((.5+.5*phase)**3.35)
        patron(t)
        wave(t)
        ride(t)
        rain(t)
        spray(t)
    return draw

def position(t):
    v=4.88+(4-t)*4.05+.12*(4-t)**2
    alpha=(6.4-v)/.86
    u=.77-.076*(v-5)-.57*.86*log(1+exp(alpha))
    yaw=.204-atan(-.076+.57/(1+exp(-alpha)))
    return u*cos(.204)-v*sin(.204),u*sin(.204)+v*cos(.204),yaw

def grid_obj(name,mat,coords,faces,smooth=True,cast=True):
    obj=mesh_obj(name);me=obj.data
    me.vertices.add(len(coords));me.vertices.foreach_set("co",np.ascontiguousarray(coords,dtype=np.float32).ravel())
    inds=np.ascontiguousarray(faces,dtype=np.int32)
    me.loops.add(inds.size);me.loops.foreach_set('vertex_index',inds.ravel())
    me.polygons.add(len(faces));me.polygons.foreach_set('loop_start',np.arange(0,inds.size,inds.shape[1],dtype=np.int32))
    me.polygons.foreach_set('use_smooth',np.full(len(faces),smooth))
    me.materials.append(mat);me.update()
    obj.visible_shadow=cast
    return obj

def flood(final):
    m=material("Black mirror",'637890',.079,.94,fog=False)
    # Rows are far denser by the camera where a single raindrop spans many pixels.
    ny=611; nx=409
    Y=np.concatenate([np.linspace(.034,3.9,260,endpoint=False),np.linspace(3.9,9.7,225,endpoint=False),np.geomspace(9.7,64,126)]).astype(np.float32)
    y=np.repeat(Y[:,None],nx,axis=1)
    left=np.maximum(-4.41-.209*Y,-.91*Y-.84)
    right=np.minimum(4.46-.209*Y,.897*Y+.86)
    x=(left[:,None]+(right-left)[:,None]*np.linspace(0,1,nx,dtype=np.float32))
    coords=np.stack((x,y,x*.0),axis=-1)
    ids=np.arange(nx*ny,dtype=np.int32).reshape(ny,nx)[:-1,:-1].ravel()
    sea=grid_obj('Monsoon water',m,coords.reshape(-1,3),ids[:,None]+np.array([0,1,nx+1,nx]))
    rand=np.random.default_rng(884)
    diam=rand.uniform(.82,11,767)
    waves=[]
    for cy in diam:
        cx=rand.uniform(max(-.84*cy,-3.75-.21*cy),min(.72*cy,3.9-.21*cy))
        j,k=np.searchsorted(Y,[cy-.46,cy+.46])
        first,last=np.searchsorted(x[j],[cx-.66,cx+.66])
        if first==last:continue
        sel=np.s_[j:k,first:last]
        distance=np.sqrt((x[sel]-cx)**2+(y[sel]-cy)**2)
        waves.append((sel,distance,rand.uniform(.48,1.01),rand.uniform(0,1),rand.uniform(.0018,.0066)))
    ox,oy,_=position(4)
    impact=np.sqrt((x-ox)**2+(y-oy)**2)
    # Each lobe re-enters the road in a different place. The outward rings
    # follow the exposed back of the passing crest long after the tyres leave.
    splats=[]
    for cx,cy,birth,strength in [(-.75,4.6,4.48,.032),(.83,3.03,4.782,.023),
                                 (1.54,3.86,4.912,.012),(.471,2.54,5.035,.014),
                                 (1.23,2.13,5.161,.012),(.836,3.472,5.313,.011),
                                 (-.39,2.317,5.421,.009),(1.514,3.313,5.53,.006)]:
        splats.append((np.sqrt((x-cx)**2+(y-cy)**2),birth,strength))
    def update(t):
        z=(.0028*np.sin(13*y+4*x+3.6*t)+.00155*np.sin(24.4*y-5.9*x-5.71*t)
           +.00124*np.sin(38*y+1.8*np.sin(6*x+1.41*t)-6.28*t)
           +.00045*np.sin(61*y+16*x-8.62*t)+.00053*np.sin(31.2*x-27*y+7.13*t))
        for sel,d,period,phase,strength in waves:
            f=(t/period+phase)%1
            a=(d-.416*f)/(.019+.016*f)
            z[sel]+=strength*(1-f)**1.62*np.exp(-a*a)*np.cos(a*3.2)
        if t>4:
            age=t-4
            for d,birth,amp in splats:
                dt=t-birth
                if dt<=0:continue
                delta=d-dt*1.36
                z+=amp*min(1,dt*9)*exp(-.97*dt)*np.exp(-9.8*delta*delta)*np.cos(delta*26)
            a=impact-2.03*age
            z+=.069*min(1,age*13)*np.exp(-1.04*age)*np.exp(-3.24*a*a)*np.sin(a*21.5-2*t)
        px,py,angle=position(t)
        along=-(x-px)*sin(angle)+(y-py)*cos(angle)
        across=np.abs((x-px)*cos(angle)+(y-py)*sin(angle))
        d=across-.096-.226*along
        z+=.031*np.exp(-.27*along)*np.exp(-49*d*d)*np.sin(d*28)*np.clip(along*3+.9,0,1)
        coords[:,:,2]=z
        sea.data.vertices.foreach_set('co',coords.ravel());sea.data.update()
    return update


def motor(street,metal,black,brass,chrome,warm,red,bulb):
    # Coordinate origin is the tyre patch of the steering wheel.
    r=random.Random(773)
    yellow=material('Taxi yellow','ffac07',.205,.19,coat=.81,fog=False)
    orange=material('Saffron welt','dc5d06',.24,.36,coat=.5,fog=False)
    vinyl=material('Wet oilcloth','101620',.302,.17,grain=.21,bump=.00042,scale=90,coat=.41,fog=False)
    leath=material('Pillion leather','382423',.414,coat=.35,fog=False)
    rubber=material('Rubber','101215',.46,coat=.18,fog=False)
    white=material('Enamel','ddd0a6',.23,.33,coat=.5,fog=False)
    lens=glow('Lamp lenses','ffe2a1',58,False)
    indicator=glow('Amber blinkers','ff720d',4.6,False)
    root=null('Three wheeler');body=null('Leaf springs',parent=root)
    steer=null('Yoke',parent=root)
    axles=[]
    for i,(x,y) in enumerate([(0,0),(-.568,1.955),(.568,1.955)]):
        axle=null('Wheel',(x,y,.229),root if i else steer)
        axles.append(axle)
        w=Model('Treads and hubs',axle)
        def ring(profile,m):
            w.loft(m,[[(u,rad*cos(TAU*j/40),rad*sin(TAU*j/40)) for j in range(40)] for u,rad in profile],caps=True)
        ring([(-.072,.142),(-.073,.19),(-.056,.222),(-.038,.23),(.038,.23),(.056,.222),(.073,.19),(.072,.142)],rubber)
        for j in range(43):
            a=TAU*j/43
            for g in [-1,1]:
                w.tube(rubber,(.008*g,.225*cos(a),.225*sin(a)),(.058*g,.218*cos(a+.064),.218*sin(a+.064)),.008,5)
        ring([(-.081,.139),(.081,.139)],white)
        for g in [-1,1]:
            w.tube(black,(g*.081,0,0),(g*.084,0,0),.113,24)
            w.tube(chrome,(g*.084,0,0),(g*.09,0,0),.087,24,.079)
            w.ball(metal,(g*.092,0,0),(.022,.054,.054))
            for j in range(5):
                a=j*TAU/5
                w.ball(brass,(g*.096,.061*cos(a),.061*sin(a)),.011,6,4)
        w.finish()
    m=Model('Mudguard',steer)
    for g in [-1,1]:
        m.tube(chrome,(g*.11,0,.22),(g*.11,.116,.718),.026,10)
        m.tube(black,(g*.11,0,.26),(g*.11,.076,.544),.041,10)
        m.ball(brass,(g*.14,0,.231),.027)
    def guard(i,j):
        a=mix(-1.164,1.89,j/32)
        w=sin(pi*(i/12-.5))
        rad=.281+.027*sqrt(max(0,1-w*w))+.009*cos(a)
        return (.136*w,rad*sin(a),.23+rad*cos(a))
    m.loft(black,[[guard(i,j) for i in range(13)] for j in range(33)],False)
    for j in [0,2,31]:
        m.wire(chrome,[guard(i,j) for i in range(13)],.007)
    for i in [0,12]:
        m.wire(chrome,[guard(i,j) for j in range(33)],.008)
    m.finish()

    m=Model("Pressed steel",body)
    def roundedrow(x0,y0,x1,y1,rad,z):
        return [(x,y,z) for x,y in rounded((x0+x1)/2,(y0+y1)/2,(x1-x0)/2,(y1-y0)/2,rad,8)]
    def shell(mat,slices):
        m.loft(mat,[roundedrow(-w,f,w,b,rad,z) for z,w,f,b,rad in slices],caps=True)
    shell(black,[(.253,.543,.36,2.15,.131),(.32,.652,.31,2.334,.18),(.406,.691,.179,2.376,.19),(.446,.69,.185,2.361,.19)])
    shell(rubber,[(.441,.679,.211,2.349,.19),(.478,.673,.226,2.335,.19)])
    shell(black,[(.428,.655,1.41,2.325,.164),(.553,.695,1.422,2.373,.187),(.918,.687,1.535,2.34,.173),(1.039,.672,1.58,2.294,.16)])
    shell(yellow,[(.924,.693,1.547,2.344,.178),(.997,.687,1.573,2.327,.171)])
    for g in [-1,1]:
        for z in [.337,.411,.477]:
            m.wire(chrome if z!=.411 else yellow,[(g*.642,.168,z),(g*.701,.344,z),(g*.704,1.513,z),(g*.698,2.274,z-.006)],.015,8)
        m.box(rubber,(g*.655,1.089,.296),(.234,.593,.045))
        for j in range(5):
            m.box(chrome,(g*.726,1.089+.1*(j-2),.32),(.079,.012,.012))
        m.ball(black,(g*.651,1.957,.434),(.102,.352,.21))
        m.wire(chrome,[(g*.742,1.957+.323*cos(pi*i/22),.348+.239*sin(pi*i/22)) for i in range(23)],.013,7)
        for z in [.646,.724,.802]:
            m.box(brass,(g*.693,1.985,z),(.021,.426,.027))
        m.ball(red,(g*.572,2.305,.831),(.072,.045,.117))
    # Rounded nose and tumblehome
    shell(black,[(.32,.472,.139,.529,.166),(.428,.574,.009,.571,.249),(.595,.618,-.143,.643,.274),
                 (.826,.627,-.171,.687,.286),(.99,.62,-.118,.716,.292),(1.104,.586,-.056,.672,.301)])
    shell(yellow,[(.983,.627,-.136,.685,.278),(1.061,.606,-.087,.691,.29),(1.093,.6,-.075,.69,.291)])
    for z,w,f,b,ra in [(.59,.629,-.154,.645,.273),(.974,.626,-.14,.691,.283),(1.1,.603,-.075,.694,.292)]:
        m.wire(chrome,roundedrow(-w,f,w,b,ra,z),.011,7,True)
    for g in [-1,1]:
        for j in range(3):
            m.box(chrome,(g*.264,-.165+.008*j,.833+.04*j),(.19-.02*j,.026,.012))
        # Indicator pods in chrome recess
        m.ball(black,(g*.456,-.111,.751),(.127,.069,.14))
        m.tube(chrome,(g*.456,-.119,.75),(g*.456,-.173,.75),.106,22,.087)
        m.ball(indicator,(g*.456,-.173,.751),(.072,.039,.072))
        for j in [-1,1]:
            m.tube(black,(g*.456-.079,-.209,.751+j*.021),(g*.456+.079,-.209,.751+j*.021),.004)
        m.wire(chrome,[(g*.162,-.153,.605),(g*.411,-.137,.58),(g*.566,-.041,.576),(g*.634,.19,.567),(g*.637,.591,.56)],.025)
        m.wire(black,[(g*.193,-.164,.564),(g*.398,-.127,.529),(g*.559,.036,.484),(g*.594,.199,.465)],.029)
        m.tube(black,(g*.561,.24,.901),(g*.679,.041,1.204),.012)
        m.tube(chrome,(g*.679,.041,1.204),(g*.802,.017,1.284),.009)
        m.ball(chrome,(g*.806,.029,1.324),(.082,.041,.106))
        m.ball(black,(g*.806,.022,1.324),(.079,.052,.101))
        m.ball(chrome,(g*.806,.067,1.324),(.068,.012,.081))
    for p0,p1,r0,r1,mat in [(-.106,-.205,.165,.158,black),(-.205,-.232,.158,.154,chrome),(-.232,-.245,.148,.133,black),(-.245,-.263,.132,.122,chrome)]:
        m.tube(mat,(0,p0,.767),(0,p1,.767),r0,36,r1)
    m.ball(lens,(0,-.264,.767),(.116,.035,.116),28,14)
    m.box(brass,(0,-.152,.957),(.263,.036,.076))
    m.box(yellow,(0,-.172,.957),(.249,.009,.058))
    for g in [-1,1]:m.ball(black,(g*.108,-.181,.957),.007)
    # Upper arch over the glass and the pleated waterproof hood
    shell(yellow,[(1.627,.564,.067,2.111,.204),(1.686,.639,.046,2.255,.236),
                  (1.809,.673,.063,2.326,.224),(1.867,.655,.112,2.315,.243),
                  (1.923,.547,.173,2.204,.278),(1.961,.466,.307,2.142,.308)])
    shell(vinyl,[(1.817,.674,.067,2.329,.225),(1.886,.644,.12,2.299,.248),(1.938,.558,.17,2.242,.264),(1.972,.424,.339,2.174,.327)])
    for z,w,f,b,ra,mat in [(1.651,.625,.037,2.227,.217,black),(1.809,.681,.052,2.333,.222,orange),(1.84,.673,.08,2.324,.231,chrome)]:
        m.wire(mat,roundedrow(-w,f,w,b,ra,z),.009,7,True)
    for g in [-1,1]:
        m.wire(yellow,[(g*.554,.093,1.046),(g*.581,.129,1.25),(g*.578,.182,1.507),(g*.557,.214,1.685)],.057,12)
        for y0 in [.656,1.294,1.65]:
            m.tube(chrome,(g*.64,y0,.421),(g*.62,y0+.077,1.806),.021,10)
        for j in range(3):
            m.tube(chrome,(g*.65,1.527,.924+j*.097),(g*.66,1.945,.924+j*.097),.012)
        m.loft(vinyl,[[(g*(.675+.009*sin(6*j+i*.31)-.021*cos(i*.24)),1.74-.19*j/11+.593*i/19,1.04+j*.749/11) for i in range(20)] for j in range(12)],False)
        m.wire(yellow,[(g*.685,1.744,1.019),(g*.676,1.563,1.781)],.016)
        m.wire(vinyl,[(g*.641,.492,1.707),(g*.695,1.3,1.657),(g*.689,1.642,1.658),(g*.683,2.152,1.681)],.044,9)
        m.wire(yellow,[(g*.643,.483,1.671),(g*.694,1.305,1.607),(g*.681,1.632,1.61)],.011)
    m.box(vinyl,(0,2.246,1.364),(1.256,.061,.744))
    m.box(rubber,(0,2.214,1.408),(1.009,.029,.347))
    # Rear seat, front bench and handgrips
    shell(leath,[(.599,.581,1.435,2.121,.157),(.701,.594,1.414,2.145,.137),(.742,.57,1.483,2.121,.154)])
    m.box(leath,(0,2.037,.945),(1.132,.154,.498))
    shell(leath,[(.551,.421,.656,1.192,.147),(.692,.413,.621,1.209,.157)])
    m.box(leath,(0,1.157,.901),(.819,.12,.49))
    m.tube(chrome,(0,.239,.487),(0,.507,.993),.048)
    m.wire(metal,[(-.377,.633,.994),(-.29,.485,1.033),(0,.411,.986),(.29,.485,1.033),(.377,.633,.994)],.028)
    for i in range(7):
        m.box(black,(0,.677+.062*i,.491),(.874,.024,.044))
    m.finish()


    # Driver, his khaki shirt and the rear-view mirror on the centre post
    skin=material("Skin","8e4832",.54,fog=False)
    hair=material("Hair","170f12",.54,fog=False)
    tan=material("Khaki","a48553",.56,fog=False)
    seat=Model("Driver",body)
    seat.ball(tan,(0,.887,1.05),(.272,.175,.352))
    seat.tube(skin,(0,.853,1.249),(0,.82,1.423),.077,11)
    seat.ball(skin,(0,.809,1.478),(.123,.128,.158),16,12)
    seat.ball(skin,(0,.773,1.408),(.1,.092,.106))
    seat.ball(skin,(0,.678,1.452),(.023,.032,.041))
    seat.ball(hair,(0,.845,1.549),(.131,.131,.123))
    seat.ball(hair,(0,.748,1.595),(.111,.082,.056))
    seat.ball(hair,(0,.673,1.405),(.059,.011,.017))
    for g in [-1,1]:
        seat.ball(skin,(g*.12,.816,1.454),(.022,.038,.051))
        seat.ball(hair,(g*.044,.688,1.477),(.02,.011,.009))
        seat.ball(hair,(g*.046,.692,1.506),(.031,.009,.007))
        seat.tube(tan,(g*.17,.871,1.18),(g*.345,.792,.999),.105,10,.076)
        seat.ball(tan,(g*.19,.864,1.172),(.108,.12,.106))
        seat.tube(skin,(g*.354,.795,.992),(g*.351,.535,1.023),.063,10,.043)
        seat.ball(skin,(g*.355,.546,1.023),(.048,.072,.042))
        seat.tube(tan,(g*.108,.91,.72),(g*.31,.401,.72),.128,10,.093)
        seat.tube(tan,(g*.31,.401,.72),(g*.29,.573,.485),.097,10,.076)
        seat.wire(tan,[(g*.084,.77,1.327),(g*.151,.739,1.218),(0,.704,1.158)],.025)
    seat.box(metal,(0,.251,1.583),(.206,.042,.07))
    seat.tube(chrome,(0,.262,1.58),(0,.297,1.667),.009)
    seat.finish()
    # Sloping wraparound screen with a narrow black seal
    glass=material('Rain glass','7b9eb3',.074,.9,coat=.63,fog=False)
    tree=glass.node_tree;node,link,op=make_nodes(tree)
    blend=node('ShaderNodeMixShader')
    blend.inputs[0].default_value=.34
    link(node('ShaderNodeBsdfTransparent').outputs[0],blend.inputs[1])
    link(next(n for n in tree.nodes if n.type=='BSDF_PRINCIPLED').outputs[0],blend.inputs[2])
    link(blend.outputs[0],next(n for n in tree.nodes if n.type=='OUTPUT_MATERIAL').inputs[0])
    def screen(u,f,d=0):
        return (u*(.565-.027*f),-.044+.141*f+.199*abs(u)**3-d,1.082+.589*f)
    w=Model('Deep windscreen',body)
    w.loft(glass,[[screen(i/18,j/8) for i in range(-18,19)] for j in range(9)],False)
    for f in [0,1]:
        w.wire(black,[screen(i/18,f,.005) for i in range(-18,19)],.029,8)
        w.wire(chrome,[screen(i/18,f,.031) for i in range(-18,19)],.005,6)
    for g in [-1,1]:
        w.wire(black,[screen(g,j/8,.018) for j in range(9)],.024,7)
        w.wire(chrome,[screen(g,j/8,.043) for j in range(9)],.006,6)
    w.tube(black,screen(0,.006,.019),screen(0,1,.019),.013)
    for k in range(190):
        u=r.uniform(-1,1);f=r.uniform(0,1)
        d=r.uniform(.0013,.0046)
        w.ball(chrome,screen(u,f,.002),(d,d,d*r.uniform(1,3)),5,3)
    w.finish(cast=False)
    orange_flower=material('Marigold','fc7806',.36,lit='ffa525',energy=.28,fog=False)
    w=Model('Garland',body)
    for i in range(36):
        u=i/35
        x=.53*(2*u-1)
        w.ball(orange_flower if i%8 else warm,(x,-.199+.129*abs(x/.53)**4,1.065-.168*sin(pi*u)),r.uniform(.017,.027),7,4)
    for j in range(5):
        w.ball(orange_flower,(.498,.146,1.758-.041*j),.025,7,5)
    w.finish()
    # The blade follows the compound curve instead of leaving the glass.
    blade=Model('Wiper',body)
    blade.wire(metal,[(0,0,j*.019) for j in range(27)],.011,6)
    wipe=blade.finish()
    wcoords=np.zeros((27,6,3),dtype=np.float32)
    def clear_screen(angle):
        for j in range(27):
            x=-.083+.019*j*sin(angle)
            f=(.019*j*cos(angle)+.023)/.589
            u=x/(.565-.027*f)
            x,y,z=screen(u,f,.019)
            rad=.015 if j>6 else .009
            for k in range(6):
                d=k*TAU/6
                wcoords[j,k]=(x+rad*cos(d)*cos(angle),y+rad*sin(d),z-rad*cos(d)*sin(angle))
        wipe.data.vertices.foreach_set('co',wcoords.ravel());wipe.data.update()
    # Pair of actual scene lights for the beam and reflected highlight
    light('Reflector',(0,-.321,.773),(0,-4.3,-.036),164,'ffc577',.114,body,kind='SPOT')
    light('Scattering',(0,-.371,.786),None,12,'ffd79e',.142,body,kind='POINT')
    light('Meter',(.176,.237,1.119),(0,.808,1.44),.86,'ffab5a',.14,body)
    def drive(t):
        x,y,yaw=position(t)
        root.location=(x,y,0)
        root.rotation_euler.z=yaw
        end=(t-4)
        q=exp(-max(end,0)*4.1)*sin(max(end,0)*14)
        body.location=(0,0,.008*sin(11*t)+.005*cos(17*t)-.062*q)
        body.rotation_euler.x=.003*sin(t*17)+q*.032
        body.rotation_euler.y=.009*sin(t*5.1)+.041*exp(-((t-4.136)/.68)**2)-.024*q
        steer.rotation_euler.z=-.232*exp(-((t-3.519)/.754)**2)
        clear_screen(.924*sin(t*6.64))
        for axle in axles:axle.rotation_euler.x=(4.05*t+.12*(16-(4-t)**2))/.229
    return drive


def watery(name,transparency):
    m=material(name,'c0d8dd',.169,.35,lit='92bacb',energy=.31,coat=.62,fog=False)
    tree=m.node_tree;node,link,op=make_nodes(tree)
    bs=next(n for n in tree.nodes if n.type=='BSDF_PRINCIPLED')
    surface=node('ShaderNodeNewGeometry')
    xyz=node('ShaderNodeSeparateXYZ')
    link(surface.outputs['Normal'],xyz.inputs[0])
    rim=node('ShaderNodeLayerWeight').outputs['Facing']
    strength=op('ADD',.008,op('ADD',op('MULTIPLY',op('POWER',rim,2.4),.49),op('MULTIPLY',op('POWER',op('MAXIMUM',xyz.outputs['Z'],0),3),.36)))
    if name=='Fine mist':strength=op('MULTIPLY',strength,2.15)
    link(strength,bs.inputs['Emission Strength'])
    blend=node('ShaderNodeValToRGB')
    blend.color_ramp.elements[0].color=(.21,.51,.86,1)
    blend.color_ramp.elements[1].color=(1,.847,.62,1)
    link(op('MULTIPLY',op('ADD',1,xyz.outputs['X']),.5),blend.inputs[0])
    link(blend.outputs[0],bs.inputs['Emission Color'])
    if transparency>0:
        tree=m.node_tree; node,link,op=make_nodes(tree)
        b=node('ShaderNodeMixShader');b.inputs[0].default_value=transparency
        link(next(n for n in tree.nodes if n.type=='BSDF_PRINCIPLED').outputs[0],b.inputs[1])
        link(node('ShaderNodeBsdfTransparent').outputs[0],b.inputs[2])
        link(b.outputs[0],next(n for n in tree.nodes if n.type=='OUTPUT_MATERIAL').inputs[0])
    return m

def beads(name,mat,n,soft=False):
    """A batch of anisotropic droplets with their major axis along the instantaneous velocity."""
    if soft:
        template=np.array([(0,0,-1)]+[(.873*cos(a*TAU/6),.873*sin(a*TAU/6),z) for z in [-.431,.431] for a in range(6)]+[(0,0,1)])
        faces=[]
        for j in range(6):
            u=1+j; v=1+(j+1)%6
            faces.extend([(0,v,u),(u,v,v+6),(u,v+6,u+6),(u+6,v+6,13)])
    else:
        template=np.array([[0,0,-1],[1,0,0],[0,1,0],[-1,0,0],[0,-1,0],[0,0,1]])
        faces=[(0,2,1),(0,3,2),(0,4,3),(0,1,4),(5,1,2),(5,2,3),(5,3,4),(5,4,1)]
    L=len(template)
    faces=(np.array(faces)[None,:,:]+L*np.arange(n)[:,None,None]).reshape(-1,3)
    ob=grid_obj(name,mat,np.zeros((n*L,3),np.float32),faces,True,False)
    ob.visible_diffuse=False
    def set_particles(x,y,z,vx,vy,vz,rad,blur):
        valid=(rad>.00008)&(z>-.02)
        count=int(valid.sum())
        if count==0:
            ob.hide_render=True
            return
        ob.hide_render=False
        center=np.stack((x[valid],y[valid],z[valid]),1)
        radius=rad[valid,None]
        velocity=np.stack((vx[valid],vy[valid],vz[valid]),1)
        axis=velocity/np.maximum(np.linalg.norm(velocity,axis=1,keepdims=True),.001)
        u=np.stack((-axis[:,1],axis[:,0],axis[:,2]*0),1)
        u/=np.maximum(np.linalg.norm(u,axis=1,keepdims=True),.001)
        v=np.cross(axis,u)
        basis=np.stack((u*radius,v*radius,velocity*blur+axis*radius),1)
        coords=np.full((n,L,3),-.203,dtype=np.float32)
        coords[:count]=center[:,None,:]+(template@basis)
        ob.data.vertices.foreach_set("co",coords.ravel());ob.data.update()
    return set_particles

def downpour(street,spills):
    rand=np.random.default_rng(72491)
    U=rand.uniform
    m=glow('Silver rain',(.44,.58,.76),1,False)
    tree=m.node_tree; node,link,op=make_nodes(tree)
    attr=node('ShaderNodeAttribute',attribute_name='scatter')
    link(attr.outputs[0],next(n for n in tree.nodes if n.type=='EMISSION').inputs['Color'])
    y=np.concatenate([U(.85,6,1050),U(6,13,2710),U(13,24,3050)])
    n=len(y)
    x0=U(-1,1,n)*np.minimum(.86*y,4.2)-.195*y
    zmax=np.minimum(y*.565+1,8)
    z0=U(0,1,n)*zmax
    vel=U(6.4,10.8,n)
    power=U(.56,1.23,n)**3
    half=(.00056+.000193*y)*U(.56,1.35,n)
    drift=U(.084,.149,n)
    fall=vel*U(.007,.021,n)*np.clip(y*.165+.42,.61,1)
    # Eave run-off in brighter, longer streams
    pl=[(x*cos(.204)-y*sin(.204),y*cos(.204)+x*sin(.204),z) for x,y,z in spills if y<20]
    ex,ey,eh=np.array(pl).T
    ex=ex.repeat(12);ey=ey.repeat(12);eh=eh.repeat(12)
    ne=len(ex)
    et=U(0,1,ne);ex+=U(-.018,.018,ne);ey+=U(-.041,.041,ne)
    eco=U(.54,1.54,ne)
    nall=n+ne
    vertices=np.zeros((nall,4,3),np.float32)
    quads=np.arange(4*nall,dtype=np.int32).reshape(-1,4)
    rain=grid_obj('Windblown rain',m,vertices.reshape(-1,3),quads,False,False)
    rain.visible_glossy=False; rain.visible_diffuse=False
    vals=rain.data.attributes.new('scatter','FLOAT_COLOR','FACE')
    colors=np.ones((nall,4),dtype=np.float32)
    def frame(t):
        z=(z0-t*vel)%zmax
        x=x0+z*drift+.05*np.sin(t*2.91+y)
        dx=drift*fall
        vertices[:n,0,:]=np.stack((x-dx*.5,y,z-fall*.5),1)
        vertices[:n,1,:]=np.stack((x+half,y,z),1)
        vertices[:n,2,:]=np.stack((x+dx*.5,y,z+fall*.5),1)
        vertices[:n,3,:]=np.stack((x-half,y,z),1)
        u=x*cos(.204)+y*sin(.204)
        amber=(np.exp(-.23*((u-3.6)**2+(z-3.51)**2))*np.exp(-.039*(y-10.8)**2)
              +.63*np.exp(-.64*((u+3.9)**2+(z-2.38)**2)))
        px,py,yaw=position(t)
        forward=np.clip((py-y),0,10)
        beam=np.exp(-((x-px-sin(yaw)*forward)**2+(z-.73+.11*forward)**2)/(.27+.126*forward**2))*np.clip((py-y)*5,0,1)*np.exp(-.41*forward)*3
        blue=.59+.19*np.cos(2*x+z-y)+.23*power
        colors[:n,0]=(.43*blue+.96*amber+beam)*power
        colors[:n,1]=(.59*blue+.56*amber+.73*beam)*power
        colors[:n,2]=(.79*blue+.18*amber+.41*beam)*power
        g=(et+t*1.52)%1
        ez=eh*(1-g*g)
        a=.019+.148*g
        for j in range(4):
            vertices[n:,j,:]=np.stack((ex+.0051*[0,1,0,-1][j]-g*.066,ey,ez+a*[-1,0,1,0][j]),1)
        colors[n:,0]=eco*.82;colors[n:,1]=eco*.56;colors[n:,2]=eco*.38
        vals.data.foreach_set('color',colors.ravel())
        rain.data.vertices.foreach_set('co',vertices.ravel()); rain.data.update()
    fine=watery('Road spindrift',0)
    nb=690
    baseY=U(1.02,9.6,nb)
    baseX=U(-1,1,nb)*np.minimum(.742*baseY,3.64)-.205*baseY
    period=U(.32,.72,nb)
    delay=U(0,1,nb)
    scale=U(.64,1.31,nb)
    n2=nb*5
    micro=beads("Thousands of impacts",fine,n2)
    angle=U(0,TAU,n2);v0=U(.18,.77,n2)
    vx=v0*np.cos(angle);vy=v0*np.sin(angle);vz=U(.38,.98,n2)*scale.repeat(5)
    size=U(.0017,.0053,n2)*scale.repeat(5)
    def update(t):
        frame(t)
        dt=(((delay+t/period)%1)*period).repeat(5)
        micro(baseX.repeat(5)+vx*dt,baseY.repeat(5)+vy*dt,vz*dt-4.905*dt*dt,
              vx,vy,vz-9.81*dt,size*np.clip(1-3.3*dt,0,1),.0029)
    return update


def splash():
    rand=np.random.default_rng(19386)
    U=rand.uniform
    water=watery('Aerated water',.69)
    spume=watery('Droplets',.037)
    spray=watery('Fine mist',0)
    def path(t,dx=0,dy=0):
        v=4.88+(4-t)*4.05+.12*(4-t)**2
        alpha=(6.4-v)/.86
        u=.77-.076*(v-5)-.57*.86*np.log1p(np.exp(alpha))
        yaw=.204-np.arctan(-.076+.57/(1+np.exp(-alpha)))
        return (u*cos(.204)-v*sin(.204)+np.cos(yaw)*dx-np.sin(yaw)*dy,
                u*sin(.204)+v*cos(.204)+np.sin(yaw)*dx+np.cos(yaw)*dy)
    def wavelets(a,f):
        return (.071*np.cos(a*6.84+f*1.2)+.055*np.sin(a*17+9*f)
                 +.021*np.sin(a*43-7*f)+.009*np.cos(a*87+11*f))
    # A fan of thin sheets. Each row represents a later release along the tyre.
    def shoot(side,a,f,delay,secondary,drift):
        c=wavelets(a*side,f)
        shape=.89+.11*np.cos(a*2.1)+c
        scale=(.83 if secondary else 1)*(.84 if side<0 else 1)
        radial=scale*(.18+f**.85*shape*(4.66+.26*np.cos(3*a)))
        angle=a+.036*np.sin(12*f+3*a)+.023*np.cos(19*a+6*f)
        p=4+delay+.019*(a+1.45)+.217*np.maximum(0,1-f)**1.85+drift
        x,y=path(p,.568 if secondary else 0,1.955 if secondary else 0)
        x+=side*.051
        vx=side*radial*np.cos(angle)-.32-.48*(1-f)
        vy=radial*np.sin(angle)-1.75-.76*(1-f)
        vz=scale*f*(3.77+.78*c+.74*np.sin(4*a+1.7*f)+.204*np.cos(12*a-2*f)+.081*np.sin(28*a+f*11))
        return x,y,vx,vy,vz,p
    pieces=[]
    def sheet(side,delay,secondary,k):
        nx,ny=223,45
        i,j=np.meshgrid(np.linspace(-1.24,1.486,nx),np.linspace(.021,1,ny))
        a=(i+.003*np.sin(98*i+17*j)+.18*k).ravel()
        f=(j*(.911+.026*np.sin(27*i)+.037*np.cos(11*i)+.023*np.sin(57*i))).ravel()
        x,y,vx,vy,vz,birth=shoot(side,a,f,delay,secondary,k*.037)
        vx+=.033*np.sin(a*86+14*f);vy+=.047*np.cos(a*137+64*f)
        vz+=.091*np.sin(46*a+17*f)+.032*np.cos(a*119+18*f)
        if k:vx*=.891;vy*=.87;vz*=.74
        ids=np.arange(nx*ny,dtype=np.int32).reshape(ny,nx)[:-1,:-1].ravel()
        fragile=(.41*np.sin(18*a+4*f)+.37*np.cos(61*a-14*f)+.36*np.sin(23*a-31*f)
                 +.44*np.cos(37*a+17*f)+.28*np.sin(95*a+12*f)+.21*np.cos(11*a-54*f))
        keep=fragile[ids]<.898-.56*f[ids]-.38*k
        faces=ids[keep,None]+np.array([0,1,nx+1,nx])
        ob=grid_obj('Water lace',water,np.zeros((nx*ny,3)),faces,True,False)
        ob.visible_diffuse=False
        def update(t):
            t0=t-4-delay
            if t0<0 or t0>1.27:
                ob.hide_render=True
                return
            ob.hide_render=False
            dt=np.maximum(0,t-birth)
            drag=(1-np.exp(-.53*dt))/.53
            z=vz*dt-4.905*dt*dt
            z=np.where(dt>0,np.maximum(-.039,z),-.029)
            xyz=np.stack((x+vx*drag,y+vy*drag,z),1).astype(np.float32)
            ob.data.vertices.foreach_set('co',xyz.ravel());ob.data.update()
        return update
    for side in [-1,1]:
        pieces.append(sheet(side,0,False,0))
        pieces.append(sheet(side,.022,False,1))
        pieces.append(sheet(side,.491,True,0))
    def ballistic(n,side,delay,secondary,fine):
        fn=beads('Shot silk' if fine else 'Thrown drops',spray if fine else spume,n,not fine)
        a=U(-1.449,1.42,n)
        f=U(.33,1.08,n)**.64
        x,y,vx,vy,vz,birth=shoot(side,a,f,delay,secondary,U(0,.115,n))
        vx+=rand.normal(0,.54,n);vy+=rand.normal(0,.49,n)
        vz*=U(.63,1.28,n);vz+=rand.normal(.365,.591,n)
        if fine:
            vx*=1.07
            vz*=1.13
        rad=U(.0013,.0051,n) if fine else U(.049,1,n)**2*.011+.0015
        def update(t):
            dt=np.maximum(0,t-birth)
            drag=(1-np.exp(-.53*dt))/.53
            z=vz*dt-4.905*dt*dt
            fn(x+vx*drag,y+vy*drag,z,vx,vy,vz-9.81*dt,rad*np.clip(dt*66,0,1),.00165 if fine else .0031)
        return update
    for side in [-1,1]:
        for fine in [True,False]:
            pieces.append(ballistic(7850 if fine else 1550,side,0,False,fine))
            pieces.append(ballistic(1260 if fine else 628,side,.46,True,fine))
    # The stretched edges of each sheet split into ligaments, then foam.
    def foam(side,secondary,n):
        fn=beads('Bubbles in the thin edges',spume,n)
        a=U(-1.29,1.5,n)
        f=U(.203,1.12,n)**.77
        x,y,vx,vy,vz,birth=shoot(side,a,f,.482 if secondary else 0,secondary,U(.0,.025,n))
        width=U(.011,.211,n)
        vx+=rand.normal(0,width);vy+=rand.normal(0,width);vz+=rand.normal(0,width)
        rad=U(.0012,.0074,n)
        def update(t):
            dt=np.maximum(0,t-birth)
            drag=(1-np.exp(-.53*dt))/.53
            z=vz*dt-4.905*dt*dt
            fn(x+vx*drag,y+vy*drag,z,vx,vy,vz-9.81*dt,rad*np.clip(dt*62,0,1),.0029)
        return update
    for side in [-1,1]:
        pieces.append(foam(side,False,10700))
        pieces.append(foam(side,True,3380))
    # The light, continual bow spray as the wheels cut through shallow water.
    n=1610
    fn=beads('Rolling spray',spume,n)
    rear=rand.random(n)>.55
    offsets=rand.choice([-1,1],n)
    dx=np.where(rear,.568*offsets,0)
    dy=np.where(rear,1.955,0)
    side=rand.choice([-1,1],n)
    phase=U(0,1,n);t0=U(.225,.41,n)
    vx=side*U(.21,1.59,n)
    vy=U(-1.92,1.34,n);vz=U(.08,1.59,n)
    rad=U(.003,.014,n)
    def update(t):
        for piece in pieces:piece(t)
        dt=((phase+t/t0)%1)*t0
        x,y=path(t-dt,dx,dy)
        amp=1+1.03*np.exp(-((t-4.015-.48*rear)/.077)**2)
        fn(x+vx*dt+.041*side,y+vy*dt,vz*amp*dt-4.905*dt*dt,vx,vy,vz*amp-9.81*dt,rad*np.clip(1-1.44*dt,0,1),.0035)
    return update


def pedestrian(street,metal,gold):
    """A patron walking away on the narrow strip between the kerb and the bollards."""
    hair=material('Bun','16131a',.37,coat=.21)
    skin=material('Brown skin','995537',.53)
    silk=material('Carmine folds','a21a31',.42,grain=.16,bump=.0007,scale=45)
    drape=material('Vermilion','c83729',.42,grain=.14,bump=.0007,scale=46)
    trim=material('Sari trim','d9993a',.31,.51)
    bag=material('Handbag','533123',.29,coat=.37)
    shades=[material('Wet parasol '+c,c,.254,.23,grain=.28,coat=.72) for c in ['0b303a','0c3945']]
    walk=null('Patron',parent=street)
    torso=null('Walk cycle',parent=walk)
    b=Model('Head, shoulders, blouse and dupatta',torso)
    def row(z,w,d,x=0,y=0,n=24):
        return [(x+w*cos(i*TAU/n),y+d*sin(i*TAU/n),z) for i in range(n)]
    b.loft(silk,[row(z,x,y) for z,x,y in [(.796,.163,.137),(.881,.163,.124),(.965,.132,.111),
                (1.061,.129,.108),(1.178,.162,.122),(1.302,.182,.104),(1.339,.142,.072),(1.371,.066,.058)]],caps=True)
    b.tube(skin,(0,0,1.316),(0,.018,1.473),.06,12,.055)
    b.ball(skin,(0,.021,1.511),(.091,.107,.129),16,12)
    b.ball(hair,(0,-.011,1.54),(.099,.11,.117),16,11)
    b.ball(hair,(0,-.101,1.501),(.076,.068,.07),12,8)
    for i in range(18):
        b.ball(trim,(.074*cos(TAU*i/18),-.101,.035*sin(TAU*i/18)+1.493),.011,6,4)
    for g in [-1,1]:
        b.ball(skin,(g*.091,.015,1.486),(.013,.023,.03))
        b.ball(gold,(g*.094,.019,1.451),.014)
    scarf=[]
    for j in range(19):
        t=j/18
        scarf.append([(.147-.273*t+.048*cos(i*pi/9),-.116-.044*sin(pi*t)+.027*cos(i*1.6),.912+.418*t+.065*i/9) for i in range(10)])
    b.loft(drape,scarf,False)
    b.wire(trim,[r[-1] for r in scarf],.01)
    b.wire(trim,[r[0] for r in scarf],.008)
    b.tube(drape,(-.168,0,1.288),(-.204,-.019,1.124),.062,11,.052)
    b.tube(trim,(-.204,-.019,1.146),(-.204,-.019,1.121),.056,11)
    b.tube(skin,(-.204,-.019,1.122),(-.221,-.049,1.007),.042,11,.037)
    b.ball(skin,(-.221,-.049,1.007),.039)
    b.tube(skin,(-.221,-.049,1.007),(-.191,.151,1.165),.036,11,.022)
    b.ball(skin,(-.191,.151,1.165),(.039,.034,.058))
    for i in range(3):
        y=.111-i*.011
        b.tube(trim,(-.2,y-.007,1.13-.008*i),(-.2,y,1.136-.008*i),.032)
    b.finish()
    arm=null('Swing',(.179,0,1.281),torso)
    b=Model('Handbag',arm)
    b.tube(drape,(0,0,0),(.041,-.04,-.171),.062,11,.054)
    b.tube(trim,(.041,-.04,-.171),(.043,-.043,-.202),.057)
    b.tube(skin,(.044,-.042,-.179),(.057,-.064,-.297),.042,11,.033)
    b.tube(skin,(.057,-.064,-.297),(.057,.038,-.521),.034,11,.023)
    b.ball(skin,(.061,.047,-.552),(.028,.035,.059))
    b.tube(gold,(.058,.025,-.483),(.058,.031,-.501),.032)
    b.wire(bag,[(.063,.051+.098*cos(k*pi/14),-.697+.139*sin(k*pi/14)) for k in range(15)],.012)
    b.loft(bag,[[(x,y,z) for x,y in rounded(.063,.051,w,d,.029,5)] for z,w,d in [(-.862,.061,.158),(-.816,.069,.169),(-.67,.049,.15),(-.645,.037,.149)]],caps=True)
    b.box(trim,(.068,-.108,-.722),(.033,.016,.036))
    b.finish()
    shade=null('Monsoon brolly',(-.191,.151,1.165),torso)
    b=Model('Ten panels',shade)
    b.tube(metal,(0,0,-.128),(0,0,1.083),.011,8)
    b.wire(bag,[(.029-.029*cos(i*pi/10),0,-.116-.038*sin(i*pi/10)) for i in range(11)],.016)
    def canopy(i,j,k):
        a=(k+i/7)*TAU/10
        t=j/9
        d=.638*t*(1-.042*t*sin(pi*i/7))
        return (cos(a)*d,sin(a)*d,1.011-.282*t*t-.023*t-.029*t*sin(pi*i/7))
    for k in range(10):
        rows=[[canopy(i,j,k) for i in range(8)] for j in range(10)]
        b.loft(shades[k%2],rows,False)
        b.wire(metal,[r[0] for r in rows],.006)
        b.wire(trim,rows[-1],.006)
        b.tube(metal,(0,0,.62),rows[6][0],.004)
        b.ball(gold,rows[-1][0],.01,6,4)
    b.ball(metal,(0,0,1.02),.041,10,6)
    b.finish()
    feet=[]
    for side in [-1,1]:
        f=null('Sandal',parent=walk)
        b=Model('Straps and sole',f)
        b.ball(hair,(0,.048,-.062),(.047,.114,.021))
        b.ball(skin,(0,.045,-.037),(.045,.103,.031))
        b.tube(skin,(0,0,-.03),(0,0,.21),.031,10,.049)
        b.tube(trim,(-.045,.082,-.032),(.045,.082,-.032),.021)
        b.finish()
        feet.append(f)
    n=48; h=17
    indices=np.arange(n*h,dtype=np.int32).reshape(h,n)[:-1].ravel()
    right=indices-indices%n+(indices+1)%n
    skirt=grid_obj('Pleated hem',silk,np.zeros((n*h,3)),np.stack((indices,right,right+n,indices+n),axis=1))
    skirt.parent=walk;skirt.data.materials.append(trim)
    skirt.data.polygons.foreach_set('material_index',np.where((indices//n==1)|(indices//n==3),1,0).astype(np.int32))
    a,v=np.meshgrid(np.arange(n)*TAU/n,np.linspace(0,1,h))
    flutes=np.cos(a*13)*.016
    def update(t):
        cycle=1.125
        stride=1.185
        phase=(t/cycle+.09)%1
        bob=.017*cos(2*TAU*(phase-.21))
        sway=.021*sin(TAU*phase)
        walk.location=(4.209,6.391+t*stride/cycle,.127)
        torso.location=(sway,.02,bob)
        torso.rotation_euler=(.027*sin(TAU*phase),.027*sin(TAU*phase),.09*sin(TAU*phase)+.136*exp(-((t-4.53)/.41)**2))
        shade.rotation_euler=(.061+.026*sin(TAU*phase),.137+.031*cos(TAU*phase),.21*sin(2.3*t))
        arm.rotation_euler.x=-.31*cos(TAU*phase)-.056
        ys=[]
        for j,f in enumerate(feet):
            q=(phase+.5*j)%1
            u=clamp((q-.6)/.4)
            y=stride*(.3-q+smooth(u))
            f.location=((2*j-1)*.087,y,.083+.091*sin(pi*u))
            f.rotation_euler.x=-.34*sin(TAU*u)
            ys.append(y)
        ease=(1-v)**1.56
        slit=(ys[1]-ys[0])*.5
        x=np.cos(a)*(.142+.067*ease+flutes)+sway*v
        y=(np.sin(a)*(.141+.038*ease+flutes)+ease*(slit*np.cos(a)+.053*np.sin(a)*abs(slit)*4)
           -.063*ease+.011*np.sin(3*a+5*v+t*6))
        z=.126+v*(.823+bob)+ease*(.016*np.cos(a*6+8*t)+.047*abs(slit)*2)
        skirt.data.vertices.foreach_set('co',np.stack((x,y,z),2).astype(np.float32).ravel());skirt.data.update()
    return update

