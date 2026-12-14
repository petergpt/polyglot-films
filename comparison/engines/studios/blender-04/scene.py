"""Offshore Wind. A moving coordinate frame, in metres, along a breaking reef wave."""
import bpy
import math
from mathutils import Vector, Quaternion
import numpy as np
from numpy import sin, cos, exp, sqrt, pi

def sat(x):
    return np.clip(x, 0., 1.)

def ease(a,b,x):
    u = sat((x-a)/(b-a))
    return u*u*(3-2*u)

def rgb(r,g,b):
    return np.stack(np.broadcast_arrays(r,g,b), axis=-1)

def mix(a,b,t):
    return a+(b-a)*t


# A small builder for the material node trees.
class Socket:
    def __init__(self, s, v=False):
        self.s = s
        self.v = v
    def __add__(self,b): return arithmetic('ADD',self,b)
    def __sub__(self,b): return arithmetic('SUBTRACT',self,b)
    def __mul__(self,b): return arithmetic('MULTIPLY',self,b)
    def __truediv__(self,b): return arithmetic('DIVIDE',self,b)
    def __radd__(self,b): return arithmetic('ADD',b,self)
    def __rsub__(self,b): return arithmetic('SUBTRACT',b,self)
    def __rmul__(self,b): return arithmetic('MULTIPLY',b,self)
    def __rtruediv__(self,b): return arithmetic('DIVIDE',b,self)
    def __rpow__(self,b): return arithmetic("POWER",b,self)
    def __pow__(self,b): return arithmetic('POWER',self,b)
    def __neg__(self): return self * -1

def node(kind):
    return tree.nodes.new('ShaderNode'+kind)

def put(n, inp, value):
    if isinstance(value, Socket):
        tree.links.new(value.s,n.inputs[inp])
    else: n.inputs[inp].default_value = value

def arithmetic(op,*args):
    v = any(isinstance(a,tuple) or (isinstance(a,Socket) and a.v) for a in args)
    n=node('VectorMath' if v else 'Math')
    n.operation=op
    for i,arg in enumerate(args):
        if v and not isinstance(arg,(Socket,tuple)):
            arg=(arg,)*3
        put(n,i,arg)
    if op in ('DOT_PRODUCT','LENGTH'):
        return Socket(n.outputs['Value'])
    return Socket(n.outputs[0],v)

def dot(a,b): return arithmetic('DOT_PRODUCT',a,b)
def norm(a): return arithmetic('NORMALIZE',a)
def absval(a): return arithmetic('ABSOLUTE',a)
def clamp(a):
    n=node('Clamp')
    put(n,0,a)
    return Socket(n.outputs[0])

def ramp(a,b,x):
    k=clamp((x-a)/(b-a))
    return k*k*(3.-2.*k)

def blend(a,b,k): return a*(1-k)+b*k

def split(v):
    n=node('SeparateXYZ')
    put(n,0,v)
    return tuple(Socket(o) for o in n.outputs)

def combine(*values):
    n=node('CombineXYZ')
    for i,a in enumerate(values): put(n,i,a)
    return Socket(n.outputs[0],True)

def noise(v, scale=1., detail=3., rough=.58, distortion=0., color=False):
    n=node('TexNoise')
    n.noise_dimensions='3D'
    put(n,'Vector',v)
    put(n,'Scale',scale)
    put(n,'Detail',detail)
    put(n,'Roughness',rough)
    put(n,'Distortion',distortion)
    return Socket(n.outputs['Color' if color else 'Fac'],color)

def attr(name):
    n=node('Attribute')
    n.attribute_name=name
    return Socket(n.outputs['Vector'],True)

def start(label):
    global tree, geo
    mat=bpy.data.materials.new(label)
    mat.use_nodes=True
    tree=mat.node_tree
    tree.nodes.clear()
    geo=node('NewGeometry')
    return mat

def finish(m,c,opacity=None,diffuse=None):
    em=node('Emission')
    put(em,'Color',c)
    shade=Socket(em.outputs[0])
    if diffuse is not None:
        diffuseNode=node('BsdfDiffuse')
        put(diffuseNode,'Color',diffuse)
        out=node('AddShader')
        put(out,0,shade)
        put(out,1,Socket(diffuseNode.outputs[0]))
        shade=Socket(out.outputs[0])
    if opacity is not None:
        m.surface_render_method='BLENDED'
        m.use_transparency_overlap=True
        transp=node('BsdfTransparent')
        both=node('MixShader')
        put(both,0,clamp(opacity))
        put(both,1,Socket(transp.outputs[0]))
        put(both,2,shade)
        shade=Socket(both.outputs[0])
    put(node('OutputMaterial'),'Surface',shade)
    return m

def geometry(k): return Socket(geo.outputs[k],True)

def wind():
    n=node('Value')
    clocks.append(n.outputs[0])
    return Socket(n.outputs[0])

def atmosphere():
    m=start('Amber light • high cloud')
    # Sky in camera directions. Perspective narrows the cirrus near the horizon.
    d=-geometry('Incoming')
    dx,dy,z=split(d)
    t=wind()
    sunsep=clamp(1-dot(d,solar))
    horizon=clamp(1.-z)
    sunward=clamp(dot(d,solar))
    zenith=blend((.043,.19,.4),(.26,.54,.87),horizon**3)
    warm=blend((1.5,1.20,.85),(3.62,1.73,.54),sunward**5)
    sky=blend(zenith,warm,horizon**9)
    sky=sky+(1.0,.59,.26)*(1.6*sunward**13*horizon**2.5)
    c=d/(.085+clamp(z))*(1.7,.8,2.9)+(.019,-.025,.0)*t
    warp=noise(c,1.4,4,.57,.25,True)
    cloud=noise(c+warp*.38,2.2,6,.58,.09)
    veil=noise(c*(.6,.19,1.)+warp*.14,10.,5,.54)
    opacity=ramp(.474,.636,cloud*.73+veil*.27)*.82
    cloudcol=blend((.57,.47,.56),(3.9,2.17,.96),sunward**6*horizon**1.4)
    cloudcol=cloudcol*(1.24-1.36*(cloud-.48))+(.6,.5,.43)*veil
    sky=blend(sky,cloudcol,opacity*ramp(.0,.08,z))
    halo=1./(.003+sunsep)
    sky=sky*.67+(1.,.54,.13)*(.006*halo)+(1.,.66,.24)*(.000016*halo*halo)
    disc=ramp(.00018,.000146,sunsep)
    sky=sky+(1.,.88,.52)*(disc*52.)
    return finish(m,sky)

def water():
    m=start('Sun through moving water')
    p=geometry('Position')
    v=geometry('Incoming')
    n=geometry('Normal')
    x,y,z=split(p)
    flow=attr('stream')
    glow=attr('dye')
    wall, air, froth=split(attr('state'))
    # Folds run lengthwise on the falling sheet. Microgeometry is carried with the flow.
    u,vv,w=split(flow)
    uv=combine(u,vv*(1.-wall*.62),w)
    a=noise(uv,1.7,4.2,.56,.28,True)
    b=noise(uv+a*.16,6.1,3.3,.55)
    tiny=noise(uv,29.,2.1,.6)
    height=(b-.5)*.63+(tiny-.5)*.14+noise(uv,2.,2.,.5)
    bump=node('Bump')
    put(bump,'Strength',.73)
    put(bump,'Distance',.033+wall*.018+froth*.13)
    put(bump,'Height',height)
    put(bump,'Normal',n)
    nm=Socket(bump.outputs[0],True)
    facing=clamp(dot(v,nm))
    r=2.*facing*nm-v
    rx,ry,rz=split(r)
    nx,ny,nz=split(nm)
    # Approximate the reflected sky and the occlusion of it by the barrel.
    wet=.027+.93*(1.-facing)**4.7
    light=clamp(dot(r,solar))
    behind=ramp(-.16,.2,rz-ry*(.66+.036*y)+.23*rx-.015)
    sky=blend((.22,.48,.77),(1.6,1.89,2.18),(1.-clamp(rz))**4)
    sky=blend(sky,(3.86,1.8,.64),light**18.)
    reflected=blend((.004,.04,.06),(.045,.45,.31),clamp(.27+rx*.31+rz*.82))
    reflected=blend(reflected,sky,behind*ramp(-.12,.09,rz))
    caustic=(.78+.73*(b-.37)+.46*split(a)[1])
    color=glow*caustic*(1.-wet*.67)+reflected*wet*(1.-.59*wall)
    # Sun glints, both rough and pin-sharp.
    sunvis=behind*ramp(-.15,.032,rz)
    glitter=light**86*1.7+light**680*15+light**4800*165
    color=color+(1.,.65,.254)*(glitter*sunvis*(wet+.017))
    # There is a sunlit fringe on each short ridge, above cooler dark water.
    color=color+(.019,.148,.154)*((1.-wall)*clamp(z+.044)*(.28+.68*nx))
    # Stretched, broken traces of leftover foam, then the highly aerated lip.
    drift=flow*(.83,1.05,.67)
    breakup=noise(drift*.9+a*.33,1.35,5,.63,.32)
    swirl=drift+noise(drift,2.2,3,.56,.5,True)*.45
    cells=node('TexVoronoi')
    cells.feature='DISTANCE_TO_EDGE'
    cells.voronoi_dimensions='2D'
    put(cells,'Vector',swirl)
    put(cells,'Scale',6.3)
    lace=ramp(.119,.009,Socket(cells.outputs[0]))
    foam_noise=(breakup-.535)*2.3+(b-.46)*.6+(tiny-.5)*.81
    amount=air+(lace-.54)*.24+foam_noise
    islands=ramp(.45,.77,amount)
    foam=clamp(islands+ramp(.48,.86,froth)*1.2)
    shade=clamp(.36+.22*nz+.28*dot(nm,solar)+.45*(breakup-.4)+.73*(tiny-.43))
    milk=blend((.062,.256,.32),(2.63,2.57,2.27),shade**1.62)
    milk=milk+(.32,.16,.025)*clamp(nx+.24)*(.35+.65*froth)
    color=blend(color,milk,foam)
    haze=1.-.992**arithmetic('LENGTH',p)
    color=blend(color,(1.57,1.13,.72),haze*haze*.74)
    return finish(m,color,diffuse=(.26,.24,.17)*foam)

def foam_mat():
    m=start('Churning breakers')
    uv=attr('stream')
    tint=attr('dye')
    bubbles=noise(uv,5.1,3.5,.58,.23)
    small=noise(uv,29.,2,.66)
    n=node('Bump')
    put(n,'Strength',.46)
    put(n,'Distance',.054)
    put(n,'Height',bubbles+.51*small)
    put(n,'Normal',geometry('Normal'))
    fuzzy=Socket(n.outputs[0],True)
    sunlit=clamp(.11+.67*dot(fuzzy,solar)+.26*split(fuzzy)[2]+.64*(bubbles-.5))
    color=tint*(.81+.74*(small-.5)+.78*(bubbles-.49))+(.41,.36,.26)*(sunlit**1.56)
    return finish(m,color,diffuse=tint*.38)


# Geometry is stored as reusable contiguous arrays. No cache or simulation.
def mesh(name,faces,vertices,mat,fields=(),smooth=True):
    me=bpy.data.meshes.new(name)
    ob=bpy.data.objects.new(name,me)
    bpy.context.collection.objects.link(ob)
    me.vertices.add(vertices)
    me.loops.add(faces.size)
    me.polygons.add(len(faces))
    me.loops.foreach_set('vertex_index',np.ascontiguousarray(faces.flatten(),np.int32))
    me.polygons.foreach_set('loop_start',np.arange(len(faces),dtype=np.int32)*faces.shape[1])
    me.polygons.foreach_set('use_smooth',np.full(len(faces),smooth,bool))
    me.update(calc_edges=True)
    me.materials.append(mat)
    for s in fields: me.attributes.new(s,'FLOAT_VECTOR','POINT')
    def change(points,*data):
        me.vertices.foreach_set('co',np.ascontiguousarray(points,dtype=np.float32).reshape(-1))
        for name,arr in zip(fields,data):
            me.attributes[name].data.foreach_set('vector',np.ascontiguousarray(arr,dtype=np.float32).reshape(-1))
        me.update()
    return change

def grid(name,nx,ny,mat,fields=()):
    origin=np.arange(nx*ny,dtype=np.int32).reshape(ny,nx)[:-1,:-1].reshape(-1,1)
    return mesh(name,origin+np.array([[0,1,nx+1,nx]]),nx*ny,mat,fields)

def backdrop():
    # Giant upward-curved cyclorama around the shot.
    yaw=np.linspace(-.4,1.98,39)[None,:]
    elev=np.linspace(-.72,1.3,28)[:,None]
    p=rgb(sin(yaw)*cos(elev),cos(yaw)*cos(elev),sin(elev))
    grid('Late summer',39,28,atmosphere())(p*530.)

def chop(x,y,t):
    # Differently oriented wave trains. The observer is travelling with the main swell.
    q=y-1.91*t
    m=.44*sin(.72*x-.49*q-.64*t)+.18*cos(2.29*x+1.13*q+1.04*t)
    x=x+.39*sin(.91*q+1.18*t)+.117*sin(2.32*q+.56*x+1.48*t)
    q=q+.23*cos(.91*x+.54*q+1.36*t)+.052*cos(3.5*x-1.42*q+.84*t)
    a=(.098+.047*m)*sin(1.39*x+1.81*q-1.08*t+.92*sin(1.4*x-.87*q))
    a+=.089*sin(.87*x-.95*q+1.72*t+.61*cos(.25*x+.67*q))
    b=(.062-.027*m)*sin(3.62*x-2.78*q-.62*t+.59*cos(1.43*q+.41*x))
    b+=.038*sin(-.57*x-4.26*q+.41*t+.22*sin(3.5*x+.64*q))
    c=.037*sin(6.17*x+5.32*q+.55*t+.6*sin(1.89*x-4.9*q-.76*t))
    d=.023*sin(13.11*x-7.12*q+1.23*t+.62*cos(3.3*x+2.33*q))
    f=.014*sin(19.78*x+15.46*q-2.31*t+.41*sin(9.24*x-4.1*q))
    g=.009*sin(-27.3*x+32.36*q+1.71*t-.76*sin(-4.3*x+3.15*q))
    return a+b+c+d+f+g+1.42*(a*b+b*c+2.*c*d)+.8*(a+b)**2-.022

def comb(x,t):
    x=x+.067*sin(4.19*x-.72*t)+.24*cos(.84*x+.51*t)
    return (.066*sin(x*3.62+.71*t+.4*sin(x*2.46-1.3*t))+.062*sin(x*1.74-1.86*t+.24*sin(x*3.4))
           +.034*cos(x*8.32-.62*t)+.027*sin(x*12.8+2.32*t+.54*cos(x*9.7))
           +.017*sin(x*19.3-2.73*t)+.012*cos(x*29.4-1.84*t)+.011*sin(x*42.8+4.36*t))

def station(x,t):
    # Pitch advances along the reef. The interval is measured from first contact.
    delay=.171*(x-2.72)+.124*np.maximum(0.,x-6.27)+.077*cos(x*.87-.43)+.042*sin(x*2.17)+.018*cos(x*5.96)
    age=t-delay-.126*ease(2.45,3.58,t)*ease(6.37,2.84,x)
    after=age-3.75
    swell=ease(44,23,x)*ease(-4.6,1.97,t-.139*(x-3.1))
    peak=.744+.256*ease(-.48,1.89,.68*age+.32*(t-.139*(x-3.1)))
    collapse=ease(-.25,2.19,after)
    h=(7.06+.29*sin(x*.54-.6*t)+.18*sin(x*.97+.56*t))*peak*(1-.53*collapse)
    draw=-.47-.16*sin(.32*x+1.51*t)
    bend=ease(.26,1.82,age)
    # Position of the rising water wall, underside of the roof, and contact.
    # Refraction around the far edge of the reef swings the green shoulder into view.
    bank=14.18-.23*t+.27*cos(x*.72-.46*t)+.24*sin(x*.24-.66*t)
    bank-=4.32*ease(12.,24.7,x)*ease(2.42,5.93,t)
    shoulder=bank-(.65+2.21*ease(.44,2.31,age)+.46*exp(-1.38*(age-1.86)**2))*(1-.5*collapse)
    span=.24+2.53*ease(.64,3.5,age)
    thickness=.75+.47*ease(.86,2.7,age)+.09*sin(x*2.41-1.5*t)
    top=h-thickness+comb(x,t)
    # The lowering edge continues through the free surface, closing the tube.
    progress=sat((age-.73)/3.02)
    fall=(top-draw-.26)*(progress**1.78)+.58*ease(-.12,.14,after)+1.4*ease(0,.55,after)
    fall+=comb(x+.31,t)*1.19*ease(.65,2.,age)
    rim=.19+.17*ease(.9,2.69,age)+.24*collapse+.047*sin(2.7*x-t)
    contact=shoulder-span-1.8*rim
    return age,after,swell,h,draw,bend,bank,shoulder,span,thickness,top,fall,rim,contact

def cubic(p0,p1,p2,p3,u):
    v=1.-u
    return p0*v**3+3.*p1*v*v*u+3.*p2*v*u*u+p3*u**3

def ocean(final):
    # More tessellation in the foreground, on the steep face and at the lip.
    count=[396,232,132,55] if final else [272,154,102,46]
    xx=np.concatenate([np.linspace(a,b,num,endpoint=False) for a,b,num in zip([-2.,9.,20.,43.],[9.,20.,43.,169.],count)])[None,:]
    samples=[176,74,58,56,21,61,108,33] if final else [108,46,42,36,14,45,62,19]
    units=[np.linspace(0.,1.,s,endpoint=False)[:,None] for s in samples]
    change=grid('One continuous wave',xx.size,sum(samples),water(),('stream','dye','state'))
    x=xx
    def update(t):
        age,after,swell,h,draw,bend,bank,shoulder,span,thick,top,fall,rim,contact=station(x,t)
        tail=ease(43.,25.,x)
        start=7.04+.29*cos(.83*x-.79*t)-1.24*ease(.2,1.8,after)
        start-=3.21*ease(12.,24.7,x)*ease(2.42,5.93,t)
        cut=top*.51
        # The longitudinal grid passes under the roof, around the nose and over the back.
        pts=[]
        def section(q,z,d,base_q,base_z,wall,lip,air,white,core):
            shape=bend if base_q is not None else 1.
            if base_q is not None:
                q=mix(base_q,q,shape)
                z=mix(base_z,z,shape)
            pts.append(np.stack(np.broadcast_arrays(q,z,d,wall,lip,air,white,core,x),axis=0))
        u=units[0]
        q=-1.47+(start+1.47)*u
        section(q,draw*ease(.16,1.,u),q-start,None,None,0.,0.,.1,0.,0.)
        # Convex throat, quarter arch, accelerating tongue.
        u=units[1]
        q=cubic(start,start+3.72,bank,bank,u)
        z=cubic(draw,draw,cut*.22,cut,u)
        base_q=cubic(start,start+3.71,bank-.31,bank+.88,u)
        base_z=cubic(draw,draw,h*.18,h*.53,u)
        section(q,z,8.2*u,base_q,base_z,ease(.0,.87,u),0.,.09-.22*ease(0.,.7,u),0.,ease(.04,.94,u)*.72)
        u=units[2]
        q=shoulder+(bank-shoulder)*cos(u*pi/2.)
        z=cut+(top-cut)*sin(u*pi/2.)
        base_q=cubic(bank+.88,bank+1.62,bank+2.02,bank+2.48,u)
        base_z=cubic(h*.53,h*.75,h*.88,h*.95,u)
        section(q,z,8.2+4.58*u,base_q,base_z,1.,u,-.13+.14*u,0.,.72+.28*u)
        u=units[3]
        q=shoulder-span*(1.18*u-.18*u*u)
        z=top-fall*u*u
        base_q=bank+2.48+.52*u
        base_z=h*(.95+.05*(1.-(1.-u)**2))
        section(q,z,12.78+5.25*u,base_q,base_z,1.,1.+u,.01+.65*u**2,.28*u**4,1.)
        # Roll a varying-radius nose around the flow tangent.
        angle=np.arctan2(2.*fall,.82*span)
        sn=sin(angle)
        cs=cos(angle)
        yc=shoulder-span-rim*sn
        zc=top-fall+rim*cs
        u=units[4]
        q=yc+rim*(sn*cos(pi*u)-cs*sin(pi*u))
        z=zc+rim*(-cs*cos(pi*u)-sn*sin(pi*u))
        section(q,z,18.03+1.1*u,bank+3.+.38*u,h,1.,2.,.66+.28*sin(pi*u*.5),.28+.27*sin(pi*u*.5),1.)
        u=1.-units[5]
        q=cubic(shoulder,shoulder-span*.5,shoulder-span-2*rim*sn+span*.286,shoulder-span-2*rim*sn,u)
        z=cubic(top+thick,top+thick,top+thick-.26*fall,top-fall+2*rim*cs,u)
        base_q=bank+4.4-1.02*u
        base_z=h*(1.-.08*(1.-u)**2)
        section(q,z,12.78+6.35*u,base_q,base_z,1.,1.+u,.54+.4*u,.19+.36*u,1.)
        u=units[6]
        q=cubic(shoulder,shoulder+5.,23.8,33.,u)
        z=cubic(top+thick,top+thick,0.,0.,u)
        base_q=cubic(bank+4.4,bank+6.93,25.,33.,u)
        base_z=cubic(h*.92,h*.61,0.,0.,u)
        section(q,z,12.78-20.2*u,base_q,base_z,1.-ease(.0,.44,u),1.-u,.54-.48*ease(0.,.48,u),.19*(1.-ease(.0,.4,u)),1.-ease(.0,.72,u))
        u=units[7]
        q=33.+124.*u**2
        section(q,0.,25.58-q,None,None,0.,0.,.06,0.,0.)
        q,z,d,wall,lip,air,white,core,X=np.concatenate(pts,axis=1)
        # Flatten where the reef ends. Modify depth as well as height to preserve an
        # unfolded surface in the gradually sloping section beyond the wave.
        calm=ease(.06,.68,swell)
        free=np.concatenate([np.broadcast_to(mix(a,b,v), (len(v),x.size))
                    for v,a,b in zip(units,[-1.47,start,14.12,16.1,16.9,17.3,18.5,33.],[start,14.12,16.1,16.9,17.3,18.5,33.,157.])],axis=0)
        q=mix(free,q,calm)
        z=z*swell
        wall=wall*calm
        d=mix(free-7.,d,calm)
        # Broader, quieter surface bumps inside the tube. Fold the edge finely.
        drift=d-3.05*t
        whisk=comb(X+.063*sin(.7*drift),t+.15*d)
        rib=.051*sin(3.25*X-.7*drift+sin(.68*drift))+whisk*.65
        ridge=(.54*wall+1.01*ease(1.1,2.,lip)*bend)*calm
        q=q+ridge*(rib+.024*sin(4.34*X+4.25*drift))
        z=z+ridge*(.82*whisk+.044*cos(2.27*X+1.47*drift)+.021*cos(11.71*X-5.71*drift))
        sea=chop(X,q,t)
        z+=sea*(1.-.94*wall)*(.58+.36*ease(9.,4.,q))
        # A curved water column is dark at the foot. Light can cross the
        # unfurling wall and gets scattered inside the thinner far shoulder.
        level=sat((z+.26)/6.24)
        rear=ease(.0,23.,X)
        transmitted=(.29+.85*rear)*(.52+.48*(.5+.5*sin(.97*X-.47*t+.31*d))**.4)
        shade=1.-bend*.92*ease(.11,.72,core)*ease(.98,2.54,age)*(1.-ease(.69,1.61,lip))
        strength=(.10+.37*core+.8*level**1.4)*transmitted*shade
        surf=rgb(.004+.006*sat(sea+.3), .026+.052*sat(sea+.28), .043+.084*sat(sea+.39))
        hue=rgb(.002+.041*strength**1.5,.03+.66*strength,.039+.424*strength)
        dye=mix(surf,hue,wall[...,None])
        # Aeration increases as the roof closes, from bottom to top.
        crash=ease(-.04,1.47,after)*ease(.63,1.16,lip)
        air=air*calm*(1.-.31*bend)+.54*crash+.08*sea+.073*ease(1.68,2.,lip)
        white=white*calm+.85*crash
        # Shallow travelling streaks of microfoam on the open sea.
        air+=.19*(1.-wall)*sin(.8*X-.82*q+1.4*t+.45*cos(2.4*q+X))-.025*(1.-wall)
        # White swash runs ahead of the denser aerated bore.
        _,leading,energy,boil,_=floodfront(x,t)
        wash=ease(-.08,.24,after)*(1.-wall)*ease(-1.81,-.05,q-leading+.53*sea+.17*whisk)
        air+=wash*.73
        white+=wash*.57
        z+=wash*(.081+.88*sea)
        stream=rgb(X+.13*sin(.86*drift)+.071*t,drift+.68*t*(1.-wall),.29*z+.11*t)
        change(rgb(X,q,z),stream,dye,rgb(wall,air,white))
    return update

def lighting():
    data=bpy.data.lights.new('Grazing sunlight','SUN')
    data.energy=2.6
    data.color=(1.,.78,.48)
    data.angle=.065
    data.use_shadow=False
    ob=bpy.data.objects.new('Grazing sunlight',data)
    ob.rotation_euler=(-Vector(solar)).to_track_quat('-Z','Y').to_euler()
    bpy.context.collection.objects.link(ob)

def build(width,height,final):
    global solar, clocks
    clocks=[]
    az=math.radians(78.7)
    alt=math.radians(6.)
    solar=(sin(az)*cos(alt),cos(az)*cos(alt),sin(alt))
    s=bpy.context.scene
    s.render.engine='BLENDER_EEVEE'
    s.render.film_transparent=False
    s.eevee.taa_render_samples=12 if final else 4
    s.view_settings.view_transform='AgX'
    s.view_settings.look='AgX - Medium High Contrast'
    s.view_settings.exposure=.18
    if s.world is None: s.world=bpy.data.worlds.new('Air')
    s.world.color=(.05,.08,.11)
    camera=bpy.data.objects.new('Surface',bpy.data.cameras.new('Surface'))
    bpy.context.collection.objects.link(camera)
    camera.data.lens=21.5
    camera.data.clip_start=.055
    camera.data.clip_end=700
    s.camera=camera
    lighting()
    backdrop()
    layers=[ocean(final),roller(final),aerosols(final)]
    def draw(t):
        yaw=math.radians(46.+.57*sin(1.7*t)+1.25*ease(3.,6.2,t))
        pitch=math.radians(8.8+1.38*exp(-1.49*(t-2.26)**2)+.39*sin(2.61*t-.64)-2.65*ease(3.86,6.4,t))
        kick=exp(-4.8*(t-4.09)**2)*sin(10.26*(t-3.8))
        pos=(.16*sin(2.06*t+.57)+2.25*ease(3.32,6.43,t),.16*cos(1.94*t),
             .893+.098*sin(3.1*t)+.044*sin(5.92*t+2.06)+.087*kick)
        camera.location=pos
        ray=Vector((sin(yaw)*cos(pitch),cos(yaw)*cos(pitch),sin(pitch)))
        roll=.012*sin(2.16*t+.73)+.005*sin(4.42*t)-.009*kick
        camera.rotation_euler=(ray.to_track_quat('-Z','Y')@Quaternion((0,0,1),roll)).to_euler()
        for value in clocks: value.default_value=t
        for layer in layers: layer(t)
    return draw

def churning(x,u,t):
    """A sum of sheared plane waves, with the small eddies riding the large ones."""
    a=sin(3.36*x+1.39*u+1.05*t+.8*sin(1.94*u-2.91*x-.63*t))
    b=cos(2.65*x-2.76*u+.79*t+.75*sin(2.34*x+.54*t+3.56*u))
    X=x+.13*a
    U=u+.17*b
    c=sin(5.34*X-6.19*U+.71*t+sin(3.46*x+5.62*u))
    d=cos(9.77*X+7.18*U+1.15*t+.6*sin(7.9*X-.66*t))
    X=X+.035*d
    U=U+.073*c
    e=sin(21.4*X-14.77*U-1.61*t+.83*cos(13.8*X+11.5*U+1.35*t))
    f=cos(31.3*X+16.87*U-2.8*t+.89*c+.56*sin(27.2*X-18.6*U))
    g=sin(46.6*X-36.8*U+3.31*t+.9*e)
    return .37*a+.32*b+.188*c+.141*d+.072*e+.049*f+.031*g

def floodfront(X,t):
    phase=station(X,t)
    after=phase[1]
    h=phase[3]
    qhit=station(X,t-after)[-1]
    dt=np.maximum(0.,after)
    rush=(3.43*(1.-exp(-.88*dt))+.52*dt)*(1.-.39*ease(2.9,10.8,X))
    roll=(1.-exp(-3.46*dt))*(2.46+.57*exp(-2.*(dt-.76)**2))
    boil=.48*sin(1.47*X+1.74*t)+.29*cos(3.45*X-.62*t)+.15*sin(5.53*X-1.37*t+.45*cos(3.6*X))
    front=qhit-rush+boil*ease(.0,.78,dt)
    return after,front,roll,boil,qhit

def churning_front(x,u,t):
    after,qfront,roll,boil,qhit=floodfront(x,t)
    emerge=ease(-.027,.12,after)
    width=qhit-qfront+3.3
    # The rounded head outruns the slower foot; the back folds into the surface.
    d=(u-.24)*8.6+2.73*t
    fold=churning(x,d,t)
    eddy=churning(x*.78+.94,d*.72+1.73,t*1.23)
    curl=churning(x*1.68+2.2*fold,.88*d+eddy,t*.71)
    surf=sin(u*pi)**.73
    depth=roll*.33
    crest=exp(-13.7*(u-.36)**2)
    z=-.54-.1*cos(2.33*x+1.42*t)
    z=z+roll*surf*(.66+.31*crest-.12*boil+.104*cos(5.*x-1.9*t+2.88*u))
    z=z+depth*surf*(.37*fold+.49*eddy+.265*curl)
    q=qfront-.91*(1.-u)**3+width*u-depth*surf*(1.47*crest+.3*eddy+.35*fold-.23*curl)
    z=mix(-2.,z,emerge)
    X=x+.17*fold*depth*surf
    cloud=.47+.33*fold+.23*eddy+.16*sin(4.92*X+3.14*d)+.17*curl
    bright=sat(.058+.59*cloud+.45*sat(z/3.1))
    return X,q,z,d,bright,eddy,fold,emerge

def roller(final):
    nx,nu=(562,155) if final else (394,99)
    deploy=grid('The bore',nx,nu,foam_mat(),('stream','dye'))
    x=np.linspace(-2.8,17.,nx)[None,:]
    u=np.linspace(0.,1.,nu)[:,None]
    def update(t):
        X,q,z,d,bright,eddy,fold,emerge=churning_front(x,u,t)
        hue=mix(np.array([.037,.14,.198]),np.array([1.43,1.58,1.64]),bright[...,None]**2.38)
        deploy(rgb(X,q,z),rgb(x+.4*eddy,d+.39*fold,z*1.26),hue)
    return update

def aerosol_material(mist):
    m=start('Whipped spray' if mist else 'Drops')
    col=attr('light')
    if not mist:
        loc=attr('disk')
        dx,dy,bias=split(loc)
        rad=clamp(1.-dx*dx-dy*dy)
        return finish(m,col*(.73+.33*dx+.41*dy+.77*rad),opacity=ramp(0.,.79,rad))
    # Periodic fBm made here in frequency space. Scanning a patch of it across
    # each expanding wake avoids evaluating many octaves for each translucent layer.
    n=512
    base=np.random.default_rng(123797).normal(size=(n,n))
    k=np.fft.fftfreq(n)
    power=(k[:,None]**2+k[None,:]**2+.00076)**(-.68)
    raw=np.fft.ifft2(np.fft.fft2(base)*power).real
    raw=sat(.5+(raw-raw.mean())*.17/raw.std())
    im=bpy.data.images.new('Airborne foam detail',width=n,height=n,is_data=True)
    field=np.repeat(raw[...,None],4,axis=2)
    field[:,:,3]=1.
    im.pixels.foreach_set(field.astype(np.float32).ravel())
    im.update()
    loc=attr('disk')
    amount,offset,rough=split(attr('weight'))
    dx,dy,bias=split(loc)
    radial=clamp(1.-dx*dx-dy*dy)
    tex=node('TexImage')
    tex.image=im
    coords=combine(dx*.19+bias+offset*.3,dy*.19+bias*.46+rough*.12,bias)
    put(tex,'Vector',coords)
    detail=split(Socket(tex.outputs[0],True))[0]-.5
    alpha=amount*radial**.66*ramp(-.029,.8,radial+detail*2.24)
    light=col*(.94+.34*dx+.46*dy+.76*detail)
    return finish(m,light,opacity=alpha)

def aerosols(final):
    # Ballistic seeds persist in their own coordinate system. They do not depend on
    # the order in which frames are drawn. Their finite spans are line-integrated
    # as small patches, so a near drop catches the sun along its direction of flight.
    rng=np.random.default_rng(755184)
    cap=11300 if final else 8200
    lip=41700 if final else 23100
    blow=34300 if final else 20800
    mistn=2300 if final else 1750
    veiln=6350 if final else 3780
    risen=3700 if final else 2750
    def make(name,num,mat):
        return mesh(name,np.arange(4*num).reshape(-1,4),4*num,mat,('disk','light','weight') if mat==cloudy else ('disk','light'),False)
    small=aerosol_material(False)
    cloudy=aerosol_material(True)
    a=np.array([-1.,1.,1.,-1.])[None,:]
    b=np.array([-1.,-1.,1.,1.])[None,:]
    def family(name,count,is_mist,kind):
        upload=make(name,count,cloudy if is_mist else small)
        seed=rng.random((12,count))
        ph,r1,r2,r3,r4,r5,r6,r7,r8,r9,r10,r11=seed
        U=(r1-.5)*2.
        V=(r2-.5)*2.
        W=(r3-.5)*2.
        if kind==0: x0=r8*36.-4.
        elif kind==1: x0=r8*29.-2.
        elif kind==2: x0=r8*16.5-2.
        else: x0=r8*15.1-1.4
        disk=rgb(a,b,121.*r9[:,None])
        def animate(t):
            # Three sources, each with a distinct wind and gravity balance.
            if kind==0:
                cycle=(ph+t/(.82+r5*.67))%1.
                flight=cycle*(.81+.53*r5)
                age,after,swell,h,draw,bend,bank,shoulder,span,thick,top,fall,rim,contact=station(x0,t-flight)
                source=mix(bank+2.86,shoulder,bend)
                gust=.5+sin(x0*1.43-1.16*t+sin(.86*x0+.63*t))*.5
                vx=-2.38+1.33*U
                vy=5.41+1.95*V+1.65*gust
                vz=4.08+1.97*r3+2.2*gust
                X=x0+vx*flight+.09*W
                Y=source+.65*U+vy*flight*.91
                Z=(h+comb(x0,t-flight)*bend)*swell+(vz-4.48*flight)*flight-.06+.13*V
                alpha=(.44+.56*ease(-.5,1.36,age))*ease(1.83,.12,after)*swell*ease(.01,.135,cycle)*ease(.97,.5,cycle)
                alpha*=.47+.53*gust
                jx=.57*vx-.8*vy
                jz=vz-8.96*flight
                hue=rgb(2.3+1.87*r6,2.43+1.44*r6,2.19+1.1*r6)
                if is_mist:
                    radius=(.048+.19*r7**1.7)*(.71+flight)
                    alpha*=.465*ease(.88,.07,cycle)+.079
                    stretch=1.81+2.44*r4
                else:
                    radius=.003+.021*r7**4.2
                    alpha*=.89
                    stretch=.9+1.68*r6
            elif kind==1:
                cycle=(ph+t/(.31+r5*.36))%1.
                flight=cycle*(.26+.29*r5)
                age,after,swell,h,draw,bend,bank,shoulder,span,thick,top,fall,rim,contact=station(x0,t-flight)
                angle=np.arctan2(2.*fall,.82*span)
                speed=.95+.82*ease(1.,2.61,age)
                vx=1.26*U+.42*sin(x0*3.1-.62*t)
                vy=-speed+1.83*V
                vz=-1.41*np.maximum(0.,age-.9)+1.28*W
                X=x0+flight*vx
                Y=shoulder-span-rim*sin(angle)*1.77+flight*vy+.19*V
                Z=top-fall+rim*(.92*cos(angle)-.44)+flight*(vz-4.9*flight)+.12*U
                alpha=bend*swell*ease(.41,.025,after)*ease(.0,.07,cycle)*ease(.98,.47,cycle)
                jx=.61*vx-.78*vy
                jz=vz-9.8*flight
                bright=.28+.64*r6+.48*ease(-1.,7.,Z)
                hue=rgb(.86*bright,1.07*bright,1.14*bright)
                if is_mist:
                    radius=.016+.043*r7**1.7
                    alpha*=.27
                    stretch=2.17+2.21*r4
                else:
                    radius=.002+.011*r7**3.6
                    alpha*=.96
                    stretch=1.12+1.76*r4
            elif kind==2:
                after,front,roll,boil,qhit=floodfront(x0,t)
                # Successive jets follow first contact, then outrun the bore.
                offset=r5**1.86*1.97-.093
                flight=np.maximum(after-offset,0.)
                launch=qhit-.12
                launch-=(2.08*(1.-exp(-1.32*offset))+.41*offset)*(1.-.37*ease(2.9,10.8,x0))
                spike=sin(4.57*x0-2.16*offset+.86*sin(x0*7.14+2.52*offset))
                blast=.89+.17*spike+.12*cos(8.27*x0+1.43*offset)+.22*W
                vx=.44+1.23*U+.79*sin(3.26*x0)+.38*V
                vy=-1.72+.61*ease(3.,9.3,x0)+1.11*V+.37*sin(6.21*x0-1.58*offset)
                vz=(8.32-1.23*offset)*blast
                X=x0+flight*vx+.11*V
                Y=launch+flight*vy+.34*U
                Z=-.43+flight*(vz-5.38*flight)+.32*W+.77*ease(.16,1.2,offset)
                alpha=ease(.0,.114,flight)*ease(1.62,.75,flight)*ease(1.99,1.12,offset)
                jx=.64*vx-.79*vy
                jz=vz-10.76*flight
                bright=sat(.102+.418*ease(-.2,3.45,Z)+.317*r6+.122*spike+.112*U)
                glow=bright**2.35
                hue=rgb(.041+2.35*glow,.165+2.19*glow,.257+1.76*glow)
                if is_mist:
                    radius=.053+.218*r7**1.72
                    alpha*=.45
                    stretch=1.37+1.04*r4
                else:
                    radius=.0022+.015*r7**2.96
                    alpha*=1.0
                    stretch=1.06+1.36*r4
            else:
                # Convection continuously carries clumps over the top of the roller,
                # under its leading edge, and back into the green water.
                phase=(ph-t*(.459+.071*U))%1.
                u=phase*.67
                X,Y,Z,d,bright,eddy,fold,emerge=churning_front(x0,u,t)
                skin=.56+.44*cos(1.74*d+3.13*x0+1.46*eddy)
                X=X+.082*U-.077*skin
                Y=Y-.227-.19*V-.13*skin
                Z=Z+.115+.12*W+.18*skin
                alpha=emerge*ease(.0,.11,phase)*ease(.99,.74,phase)
                jx=-.79+.75*U+eddy
                jz=-2.6+2.73*phase+.7*W
                hot=sat(.007+.79*bright+.21*r6+.109*skin+.147*eddy)
                lit=hot**2.46
                hue=rgb(.028+1.73*lit,.113+1.62*lit,.163+1.51*lit)
                if is_mist:
                    radius=(.041+.147*r7**1.45)*(.79+.33*skin)
                    alpha*=.73
                    stretch=1.+.57*r4
                else:
                    radius=.0024+.011*r7**3.29
                    Y=Y-.6*r6**3
                    Z=Z+.43*W
                    X=X+.31*U
                    stretch=1.+1.14*r4
                    hue=hue*1.12+np.array([.21,.22,.23])
            # Expired wakes and yet-to-launch particles contribute no fragments.
            if is_mist:
                radius*=ease(.0001,.014,alpha)
            else:
                depth=np.maximum(.1,.72*X+.68*Y)
                radius=np.minimum(radius*sqrt(alpha),depth*.0027)
            frac=radius/(sqrt(jx*jx+jz*jz)+.0001)
            rx=(frac*jx)[:,None]
            ry=(frac*jz)[:,None]
            sx=a*rx*stretch[:,None]-b*ry
            sy=a*ry*stretch[:,None]+b*rx
            pos=rgb(X[:,None]+.667*sx,Y[:,None]-.745*sx,Z[:,None]+sy)
            weights=rgb(alpha,ph+t*.19,t*.52+r3)
            if is_mist:
                upload(pos,disk,np.repeat(hue,4,axis=0),np.repeat(weights,4,axis=0))
            else:
                upload(pos,disk,np.repeat(hue,4,axis=0))
        return animate
    layers=[family('Air combed off the crest',mistn,True,0),family('Backswept drops',cap,False,0),
            family('Broken sheet',veiln,True,1),family('Rim drops',lip,False,1),
            family('Plough',risen,True,2),family('Front spume',blow,False,2),
            family('Rolling foam',9600 if final else 6500,True,3),
            family('Seething drops',22800 if final else 15200,False,3)]
    def draw(t):
        for layer in layers: layer(t)
    return draw
