"""After a shower. One independent, deterministic Blender shot."""
import bpy
import math
from math import sin, cos, pi, sqrt, exp, atan2, radians
import random
from mathutils import Vector, Matrix

TAU = 2 * pi
NROW, NSECTOR = 144, 112
RADII = (1.112, .683, .878)
MEET = (2., 3.5)
BEARING = -.456
BX, BY = cos(BEARING), sin(BEARING)


def sat(x):
    return max(0., min(1., x))


def smooth(x):
    x = sat(x)
    return x*x*(3.-2.*x)


def mix(a, b, x):
    return a + x*(b-a)


def mesh(name, vertices, polys):
    data = bpy.data.meshes.new(name)
    data.from_pydata(vertices, [], polys)
    data.polygons.foreach_set('use_smooth', [True]*len(polys))
    data.update()
    return data


def make_object(name, data):
    ob = bpy.data.objects.new(name, data)
    bpy.context.scene.collection.objects.link(ob)
    return ob


class Graph:
    def __init__(self, name):
        self.mat = bpy.data.materials.new(name)
        self.mat.use_nodes = True
        self.nodes = self.mat.node_tree.nodes
        self.nodes.clear()
        self.links = self.mat.node_tree.links
        self.out = self.new('OutputMaterial')
        self.geo = self.new('NewGeometry')

    def new(self, kind):
        return self.nodes.new('ShaderNode'+kind)

    def plug(self, dest, value):
        if isinstance(value, bpy.types.NodeSocket):
            self.links.new(value, dest)
        else:
            dest.default_value = value

    def op(self, code, a, b=None):
        n = self.new('Math')
        n.operation = code
        self.plug(n.inputs[0], a)
        if b is not None:
            self.plug(n.inputs[1], b)
        return n.outputs[0]

    def vec(self, code, a, b=None):
        n = self.new('VectorMath')
        n.operation = code
        self.plug(n.inputs[0], a)
        if b is not None:
            self.plug(n.inputs[3 if code=='SCALE' else 1], b)
        return n.outputs[1 if code in ('DOT_PRODUCT','DISTANCE','LENGTH') else 0]

    def split(self, a):
        n = self.new('SeparateXYZ')
        self.plug(n.inputs[0], a)
        return list(n.outputs)

    def v(self, x, y, z):
        n = self.new('CombineXYZ')
        for i, value in enumerate((x,y,z)):
            self.plug(n.inputs[i], value)
        return n.outputs[0]

    def mul(self, *args):
        a, *rest = args
        for x in rest:
            a = self.op('MULTIPLY', a, x)
        return a

    def add(self, *args):
        a, *rest = args
        for x in rest:
            a = self.op('ADD', a, x)
        return a

    def addv(self, *args):
        a, *rest = args
        for x in rest:
            a = self.vec('ADD', a, x)
        return a

    def scale(self, a, b):
        return self.vec('SCALE', a, b)

    def power(self, a, b):
        return self.op('POWER', self.op('MAXIMUM', a, 0.), b)

    def smooth(self, a, lo, hi):
        n = self.new('MapRange')
        n.interpolation_type = 'SMOOTHSTEP'
        self.plug(n.inputs[0], a)
        n.inputs[1].default_value = lo
        n.inputs[2].default_value = hi
        return n.outputs[0]

    def noise(self, p, scale, detail=2., rough=.55):
        n = self.new('TexNoise')
        self.plug(n.inputs['Vector'], p)
        n.inputs['Scale'].default_value = scale
        n.inputs['Detail'].default_value = detail
        n.inputs['Roughness'].default_value = rough
        return n.outputs[0]

    def palette(self, value, pairs):
        n = self.new('ValToRGB')
        ramp = n.color_ramp
        ramp.interpolation = 'EASE'
        ramp.elements.remove(ramp.elements[1])
        for i,(x,c) in enumerate(pairs):
            e = ramp.elements[0] if i==0 else ramp.elements.new(x)
            e.position = x
            e.color = (*c, 1.)
        self.plug(n.inputs[0], value)
        return n.outputs[0]

    def emission(self, c):
        n = self.new('Emission')
        self.plug(n.inputs['Color'], c)
        return n.outputs[0]

    def finish(self, a, b=None):
        if b is not None:
            n = self.new('AddShader')
            self.plug(n.inputs[0], a)
            self.plug(n.inputs[1], b)
            a = n.outputs[0]
        self.plug(self.out.inputs['Surface'], a)
        return self.mat


def make_cuticle():
    g = Graph('Chitin • air lamellae')
    plus, mul, op, scale = g.add, g.mul, g.op, g.scale
    pos, normal, incoming = (g.geo.outputs[x] for x in ('Position','Normal','Incoming'))
    info = g.new('ObjectInfo')
    phase, value, tint = g.split(info.outputs['Color'])
    attr = g.new('Attribute')
    attr.attribute_name = 'lamella'
    u,v,edge = g.split(attr.outputs['Vector'])
    grain = g.noise(pos, 25., 2.25, .59)
    tissue = g.noise(pos, 5., 2.2)
    rib = plus(.5, mul(.5, op('COSINE', mul(TAU, u))))
    shine = g.power(rib, 3.1)
    tread = plus(.5, mul(.5, op('COSINE', plus(mul(v, TAU*53.), mul(grain, 3.2), mul(u, .42)))))
    stitches = mul(g.power(tread, 2.3), plus(1., mul(-1., rib)))
    tip = g.smooth(v, .969, 1.)
    edge_glint = g.smooth(edge,.938,1.)
    angle = g.vec('DOT_PRODUCT', normal, incoming)
    vf = g.vec('DOT_PRODUCT', normal, (-.45,.39,.803))
    hue = plus(phase, mul(.21, plus(.9, mul(-1.,angle))),
               mul(.115, plus(tissue,-.5)), mul(-.092,shine), mul(.16,tip),
               mul(-.092, plus(v,-.75)))
    paint = g.palette(hue, [
        (0., (.006,.013,.066)), (.095,(.011,.041,.235)),
        (.207,(.009,.144,.591)), (.317,(.004,.405,.69)),
        (.414,(.006,.585,.501)), (.54,(.008,.552,.215)),
        (.628,(.114,.474,.097)), (.716,(.83,.598,.068)),
        (.802,(1.12,.386,.021)), (.916,(.828,.152,.014)),
        (1.,(.312,.051,.012))])
    root = plus(.085, mul(.94,g.smooth(v,.487,.835)))
    ribs = plus(.31, mul(.185,rib), mul(.78,shine), mul(.453,stitches),
                mul(.26,edge_glint), mul(.47,tip))
    satin = plus(.53, mul(.52,grain), mul(.42,tissue),mul(.41,g.power(vf,10.)))
    lit = mul(root, ribs, satin, value)
    spec = mul(value,root,plus(.009,mul(.046,shine),mul(.032,tip)),
               plus(.37, mul(3.45,g.power(vf,25.))), plus(.55,grain))
    pigment = g.addv(scale(paint,lit),scale((.68,.88,1.),spec))
    # Ground contact shadow and a thin refracted pool on the scales under each lens.
    frame = g.vec('MULTIPLY',pos,(.159,.224,0.))
    radius = g.vec('LENGTH',frame)
    edge_light = plus(.265,mul(.735,g.smooth(radius,1.457,.30)))
    pigment = scale(pigment, edge_light)
    controls = []
    for i in range(3):
        ctr = g.new('CombineXYZ')
        inv = g.new('Value')
        weight = g.new('Value')
        controls.append((ctr, inv, weight))
        diff = g.vec('MULTIPLY',g.vec('SUBTRACT',pos,ctr.outputs[0]),(1.,1.,0.))
        rel = scale(diff, inv.outputs[0])
        r = g.vec('LENGTH',rel)
        q = g.vec('LENGTH',g.vec('SUBTRACT',rel,(.211,-.188,0.)))
        if i==0:
            pigment = scale(pigment,plus(.733,mul(.50,g.smooth(r,5.54,.97))))
        outline = mul(g.smooth(r,.46,.86),g.smooth(q,1.16,.68))
        glow = mul(g.smooth(q,.1,.385), g.smooth(q,.555,.36))
        shadow = plus(.49, mul(.51,g.smooth(q,.72,1.195)),
                      mul(-.39,outline), mul(1.75,glow), mul(.40,g.smooth(r,.47,.13)))
        pigment = scale(pigment,plus(1.,mul(weight.outputs[0],plus(shadow,-1.))))
    d = g.new('BsdfDiffuse')
    g.plug(d.inputs['Color'],scale(pigment,.79))
    d.inputs['Roughness'].default_value = .34
    return g.finish(g.emission(scale(pigment,.345)),d.outputs[0]), controls


def water():
    g = Graph('Rain • 20 degrees')
    plus,mul,scale = g.add,g.mul,g.scale
    normal, incoming = (g.geo.outputs[x] for x in ('Normal','Incoming'))
    refl = g.vec('REFLECT',scale(incoming,-1.),normal)
    x,y,z = g.split(refl)
    ndv = g.vec('DOT_PRODUCT',normal,incoming)
    fresnel = plus(.0212,mul(.9788,g.power(plus(1.,mul(-1.,ndv)),5.)))
    outside = plus(1.,mul(-1.,g.geo.outputs['Backfacing']))
    # A broken reflection of bright sky through foliage. Evaluated on the
    # reflected ray, so every moving curved surface sees the same environment.
    leaf = g.noise(refl,5.3,3.5,.62)
    fleck = g.noise(refl,16.,1.5,.55)
    patch = g.smooth(plus(mul(.82,leaf),mul(.18,fleck)),.465,.61)
    sky = g.smooth(plus(mul(-.53,x),mul(.78,y),mul(-.21,z)),.34,.77)
    light = mul(sky,plus(.14, mul(2.3,patch)))
    base = g.addv(scale((.12,.28,.30),leaf),scale((.85,1.23,1.43),light))
    def spot(direction, power, energy, color):
        v = Vector(direction).normalized()
        h = g.power(g.vec('DOT_PRODUCT',refl,tuple(v)),power)
        return scale(color,mul(energy,h))
    base = g.addv(base,spot((-.61,.68,.21),19.,6.,(.73,.91,1.)),
        spot((-.64,.74,.20),118.,28.,(.91,.965,1.)),
        spot((-.61,.73,.108),510.,118.,(1.,.99,.92)),
        spot((-.39,.90,.06),270.,54.,(1.,1.,1.)),
        spot((.645,-.46,-.54),62.,5.5,(.78,.98,1.)),
        spot((.78,-.45,-.49),490.,18.,(1.,.76,.43)),
        spot((-.75,-.57,-.16),44.,2.,(.62,.81,1.)))
    skyline = g.smooth(plus(mul(-.67,x),mul(.63,y),mul(-.31,z)),.77,.89)
    line = mul(g.smooth(ndv,.54,.41),g.smooth(ndv,.33,.45))
    base = g.addv(base,scale((.65,.94,1.),mul(skyline,line,plus(2.7,mul(2.98,patch)))))
    rim = mul(g.smooth(ndv,.255,.025),plus(.177,mul(1.8,patch)))
    base = g.addv(scale(base,fresnel),scale((.34,.61,.73),rim))
    refraction = g.new('BsdfRefraction')
    refraction.inputs['IOR'].default_value = 1.333
    refraction.inputs['Roughness'].default_value = 0.
    g.plug(refraction.inputs['Color'],scale((.981,.998,1.),plus(1.,mul(-.99,fresnel))))
    return g.finish(g.emission(scale(base,outside)),refraction.outputs[0])


def blade(key, mat):
    rng = random.Random(key+456)
    freq = rng.randrange(12,18)
    teeth = rng.randrange(4,8)
    sw = rng.uniform(-.081,.081)
    curve = rng.uniform(.62,1.27)
    taper = rng.uniform(-.023,.042)
    curl = rng.uniform(.025,.066)
    nx, ny = freq*6, 37
    wav = rng.random()*TAU
    amp = rng.uniform(.72,1.17)
    vertices, uvw, faces = [], [], []
    for j in range(ny+1):
        t = j/ny
        # Tighter sampling near the serrated free edge.
        v = 1.-(1.-t)**1.22
        for i in range(nx+1):
            s = i/nx
            a = 2.*s-1.
            tooth_phase = s*teeth + .105*sin(s*11.+wav)+.08*sin(s*19.)
            d = .5-.5*cos(TAU*tooth_phase)
            notch = .136*d**1.60 + .025*sin(s*18.+wav) + .125*a**6
            rib = s*freq+.104*sin(7.*v+wav+4.*s)+.068*sin(31.*s)
            peak = (.5+.5*cos(TAU*rib))**2.05
            free = smooth((v-.65)/.35)
            tip = v*(1.81+sw*a)-free*(notch+.014*(1.-peak))
            w = .506*(.22+.78*smooth(v/.66))*(1.-.047*free+taper*v)
            xx = a*w + sw*v*v + .017*sin(v*6.+wav) + .014*sin(s*13.+v*6.+wav)*v
            yy = .953-tip
            zz = -.143+.327*v+curve*.043*(1.-a*a)-.056*a**8
            zz += .011*sin(wav+v*6.+s*9.)+.010*a*sin(wav+v*4.)
            zz += free*(curl*(1.-d*.5)+.019*sin(s*10.+wav))
            zz += amp*(.016*peak+.006*sin(13.*s+v*4.))
            vertices.append((xx,yy,zz))
            uvw.extend((rib,v,abs(a)))
            if j and i:
                k = j*(nx+1)+i
                faces.append((k-nx-2,k-1,k,k-nx-1))
    data = mesh('Notched fan %02d'%key, vertices, faces)
    att = data.attributes.new('lamella','FLOAT_VECTOR','POINT')
    att.data.foreach_set('vector',uvw)
    data.materials.append(mat)
    return data


def field(x,y,t):
    a = .83*x+.37*y-3.34*t
    b = .41*x-.89*y+2.56*t
    c = .82*t-.126*x
    return (.164*sin(a)+.097*sin(b)+.116*sin(c)+.021*y,
            .13612*cos(a)+.03977*cos(b)-.014616*cos(c),
            .06068*cos(a)-.08633*cos(b)+.021)


def membrane():
    g = Graph('Pigmented wing membrane')
    noise = g.noise(g.geo.outputs['Position'], 18., 3.)
    m = g.finish(g.emission(g.scale((.0023,.011,.024),noise)))
    base = mesh('Wing membrane',[(-16.,-16.,-.59),(16.,-16.,-.59),
               (16.,16.,-.59),(-16.,16.,-.59)],[(0,1,2,3)])
    base.materials.append(m)
    make_object('Wing membrane',base)


def arrange_scales(mat):
    rng = random.Random(341081)
    models = [blade(k,mat) for k in range(23)]
    scales = []
    alpha = .449
    ca,sa = cos(alpha),sin(alpha)
    for j in range(-13,14):
        for i in range(-13,14):
            u = (i+.5*(j%2))*.813 + rng.uniform(-.065,.065)
            v = j*.686 + rng.uniform(-.079,.079)
            a = u+.461*sin(v*.56)+.187*sin(u*.401+v*.49)
            b = v+.513*sin(.556*u-.51)+.147*sin(.947*u+.49*v)
            x,y = a*ca-b*sa,a*sa+b*ca
            if abs(x)>8.3 or abs(y)>5.91:
                continue
            spin = alpha+.225*cos(.556*u-.51)-.12*cos(v*.56)+rng.uniform(-.094,.094)
            ob = make_object('Scale',rng.choice(models))
            ob.rotation_mode = 'QUATERNION'
            ob.scale = (rng.uniform(.923,1.078),rng.uniform(.905,1.094),rng.uniform(.833,1.108))
            seed = rng.random()*TAU
            band = .34*u-.914*v+.843*sin(.603*u)-1.38
            base = .296+.086*sin(.72*v-.35*u)+.067*sin(.93*u+.35*v)
            base += .089*cos(1.18*u-.21*v)+.48*exp(-.44*band*band)
            base += .158*exp(-.41*(band-5.2)**2) + rng.uniform(-.061,.061)
            val = rng.uniform(.665,.975)
            if rng.random()<.052:
                val *= .49
            scales.append((ob,x,y,spin,seed,base,val))
    def flex(t):
        for ob,x,y,spin,seed,base,val in scales:
            z,dx,dy = field(x,y,t)
            drift = sin(3.52*t-.72*x-.417*y+.22*sin(seed))
            ripple = sin(4.31*t-.7*y+.47*x+.23*seed)
            ob.location = (x+.019*drift,y+.026*ripple,z+.011*sin(seed))
            tilt = -.019*drift-.015*sin(seed)
            n = Vector((-dx+tilt,-dy+.017*ripple,1.)).normalized()
            vx = Vector((cos(spin),sin(spin),0.))
            vy = n.cross(vx).normalized()
            vx = vy.cross(n)
            ob.rotation_quaternion = Matrix((vx,vy,n)).transposed().to_quaternion()
            phase = base+.99*dx+.54*dy+.068*drift+.021*ripple
            lobe = exp(-155.*(dx+.45*dy-.074+.012*sin(seed))**2)
            flash = .787+.14*cos(.61*x-.2*y+3.33*t+.47*sin(seed))+.204*lobe
            ob.color = (sat(phase),sat(val*flash),.5,1.)
    return flex


def drop_mesh(index, mat):
    n = NSECTOR
    end = (NROW-1)*n + 1
    faces = []
    for k in range(n):
        kn = (k+1)%n
        faces.append((0,kn+1,k+1))
        faces.append((end-n+k,end-n+kn,end))
        for r in range(NROW-2):
            p = r*n+1
            faces.append((p+k,p+kn,p+n+kn,p+n+k))
    m = mesh('Meniscus %d'%index,[(0.,0.,0.)]*(end+1),faces)
    m.materials.append(mat)
    o = make_object('Raindrop %d'%index,m)
    o.visible_shadow = False
    return o


def course(t):
    l = -5.205 + 1.724*t + .098*sin(2.74*t)+.041*sin(5.28*t)
    h = -.163+.142*sin(1.61*t+.412)+.042*sin(3.10*t-1.3)
    return (l*BX-h*BY,l*BY+h*BX+.304*smooth((t-3.58)/2.42))


def union_radius(a,b):
    return (a**3+b**3)**(1./3.)


def smooth_max(a,b,soft):
    return max(a,b)+.25*max(soft-abs(a-b),0.)**2/soft


ARCS = [(cos(TAU*k/NSECTOR),sin(TAU*k/NSECTOR)) for k in range(NSECTOR)]


def flow(obj, pos, r, t, mate=0., since=10., mobile=False):
    # Each ring samples the smoothed upper envelope of two sphere profiles.
    # The cross-section integral constrains the recoiling drop to its new volume.
    joining = mate>0. and since<.48
    wobble = max(0.,since-.174)
    recovery = exp(-2.97*wobble)*smooth(wobble/.211)
    w = .221*sin(18.6*wobble+.23)*recovery
    rnew = union_radius(r,mate)
    if joining:
        h = smooth(since/.48)
        sep = (r+mate)*(1.-h)
        left,right = mix(r,rnew,h), mix(mate,rnew,h)
        softness = (.073+1.48*smooth(since/.23))*(1.-smooth((since-.287)/.193))
        # Let the merged lens recoil toward the mass centroid before resuming the roll.
        advance = -(1.-h)*min(.72,since*1.95)
        x0,x1 = -left, sep+right
    else:
        x0,x1 = -rnew,rnew
        advance = 0.
    sections = []
    measure = 0.
    for j in range(NROW+1):
        xx = mix(x0,x1,.5-.5*cos(pi*j/NROW))
        if joining:
            qa = left*left-xx*xx
            qb = right*right-(xx-sep)**2
            # Keep the envelope exactly anchored at both poles.
            fade = min(1.,(xx-x0)*3.,(x1-xx)*3.)
            q2 = smooth_max(qa,qb,max(.000001,softness*fade*fade))
            q2 = max(0.,q2)
        else:
            q2 = max(0.,rnew*rnew-xx*xx)
        if j:
            measure += .5*(q2+sections[-1][1])*(xx-sections[-1][0])
        sections.append((xx,q2))
    qscale = sqrt(4.*rnew**3/(3.*measure))
    sx = 1.-w+.015*sin(7.23*t) if mobile else 1.
    sy = sx**(-.62)
    sz = sx**(-.38)
    angle = BEARING
    if mobile:
        angle += .015*sin(t*4.42)
    ca,sa = cos(angle),sin(angle)
    px,py = pos
    zc = .49 + .018*rnew
    co = []
    for j,(xx,q2) in enumerate(sections):
        q = sqrt(q2)*qscale
        q *= 1.+.04*recovery*sin(6.91*xx-22.1*wobble)
        x = sx*xx+advance
        if mobile:
            x += .021*sin(3.*xx-5.1*t)*q
        for cy,cz in (ARCS if 0<j<NROW else [(0.,0.)]):
            y = sy*q*cy
            # Tension waves travel around the water before the next encounter.
            z = zc + sz*.934*q*cz
            if mobile:
                z += .026*q*(cy*sin(4.13*t+.29)+cz*sin(xx*5.-5.12*t))
                z += .092*recovery*cy*cz*q*cos(11.2*wobble-1.84*x)
            xw,yw = px+x*ca-y*sa, py+x*sa+y*ca
            level = field(xw,yw,t)[0]
            base = .192+.017*(x*x+y*y)
            height = smooth_max(z,0.,.205)
            zw = level + base + height
            co.extend((xw,yw,zw))
    obj.data.vertices.foreach_set('co', co)
    obj.data.update()


def rain(mat, controls):
    droplets = [drop_mesh(i,mat) for i in range(3)]
    a, b, c = RADII
    ab = union_radius(a,b)
    fixed = []
    for tm,dist in zip(MEET,(a+b,ab+c)):
        x,y = course(tm)
        fixed.append((x+BX*dist,y+BY*dist))
    def shadow(i,p,r,strength=1.):
        ctr,inv,weight = controls[i]
        weight.outputs[0].default_value = strength
        for j in range(2):
            ctr.inputs[j].default_value = p[j]
        inv.outputs[0].default_value = 1./max(.00001,r)
    def move(t):
        p = course(t)
        if t<MEET[0]:
            big,other,age = a,0.,10.
        elif t<MEET[1]:
            big,other,age = a,b,t-MEET[0]
        else:
            big,other,age = ab,c,t-MEET[1]
        flow(droplets[0],p,big,t,other,age,True)
        shadow(0,p,mix(big,union_radius(big,other),smooth(age/.48)))
        for i,(q,event,rsmall) in enumerate(zip(fixed,MEET,(b,c)),1):
            rest = event-t
            droplets[i].hide_render = rest<=0.
            if rest>0.:
                flow(droplets[i],q,rsmall,t)
            f = smooth(-rest/.42)
            # Dissipate the little caustic before the lens rounds out. Shrinking
            # it to a point would leave a second, artificial ring inside the bead.
            shadow(i, (mix(q[0],p[0],f),mix(q[1],p[1],f)),
                   rsmall*(1.-.25*f),1.-smooth(-rest/.285))
    return move


def build(width,height,final):
    sc = bpy.context.scene
    sc.render.engine = 'CYCLES'
    sc.cycles.samples = 18 if final else 6
    sc.cycles.max_bounces = 6
    sc.cycles.transmission_bounces = 6
    sc.cycles.diffuse_bounces = 0
    sc.cycles.glossy_bounces = 0
    sc.cycles.use_adaptive_sampling = False
    sc.cycles.use_denoising = False
    sc.cycles.seed = 63
    sc.cycles.caustics_reflective = False
    sc.cycles.caustics_refractive = False
    sc.cycles.sample_clamp_indirect = 2.4
    sc.cycles.sample_clamp_direct = 5.4
    sc.render.use_persistent_data = True
    sc.render.filter_size = 1.27
    try:
        prefs = bpy.context.preferences.addons['cycles'].preferences
        prefs.compute_device_type = 'METAL'
        prefs.get_devices()
        for dev in prefs.devices:
            dev.use = dev.type=='METAL'
        if any(d.use for d in prefs.devices):
            sc.cycles.device = 'GPU'
    except Exception as exc:
        print('Metal unavailable',str(exc))
    sc.view_settings.view_transform = 'AgX'
    sc.view_settings.look = 'AgX - Medium High Contrast'
    sc.view_settings.exposure = .36
    sc.world = bpy.data.worlds.new('Dark velvet')
    sc.world.color = (.001,.006,.013)
    key = bpy.data.lights.new('Skylight','SUN')
    key.energy = 3.12
    key.angle = .20
    sun = make_object('Skylight',key)
    sun.rotation_euler = Vector((.55,-.56,-.82)).to_track_quat('-Z','Y').to_euler()
    cam = make_object('Macro objective',bpy.data.cameras.new('Macro objective'))
    sc.camera = cam
    cam.data.type = 'PERSP'
    cam.data.lens = 91.
    cam.data.sensor_width = 36.
    cam.data.dof.use_dof = True
    cam.data.dof.aperture_fstop = .066
    cam.data.dof.aperture_blades = 8
    cam.data.clip_start = .2
    cam.data.clip_end = 80.
    cut,controls = make_cuticle()
    membrane()
    flex = arrange_scales(cut)
    move = rain(water(),controls)
    def draw(t):
        flex(t)
        move(t)
        x,y = course(t)
        focus = Vector((x,y,field(x,y,t)[0]+.342))
        center = Vector((.051*sin(.78*t),.07*cos(.723*t),.175))
        dist = 33.32+.29*sin(.633*t-.52)
        theta = .303+.018*sin(.827*t-.41)
        beam = Vector((-.023*sin(.5*t+.51),-sin(theta),cos(theta))).normalized()
        cam.location = center+beam*dist
        cam.rotation_euler = (-beam).to_track_quat('-Z','Y').to_euler()
        cam.data.dof.focus_distance = (cam.location-focus).dot(beam)
    return draw
