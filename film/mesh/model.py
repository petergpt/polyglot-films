"""Clay and selected edge-loop pass through the original Blender studio."""
import os, sys, runpy, subprocess, time, hashlib
from pathlib import Path
import bpy
import numpy as np

HERE = Path(__file__).resolve().parent
SOURCE = HERE / '../../comparison/engines/studios/blender-06/scene.py'
W,H = 3840,2160
proof = '--proof' in sys.argv
frames = [0,90] if proof else range(144)
out = HERE / ('test.mp4' if proof else 'model.mp4')
tmp = HERE / ('.exposure-%s.png'%os.getpid())
start = time.monotonic()
sys.dont_write_bytecode=True
sys.path.insert(0,str(HERE))
from alignment import pose_signature
signatures=[]
bpy.ops.wm.read_factory_settings(use_empty=True)
s = bpy.context.scene
s.render.fps,s.render.fps_base = 24,1.
s.render.resolution_x,s.render.resolution_y,s.render.resolution_percentage = W,H,100

# Observe how the studio batches its parametric surfaces. Preserve vertex indexing,
# polygon order, materials, transforms and generator calls. The extra metadata lets
# us pick stable edge loops even when the surface is animated.
studio = runpy.run_path(str(SOURCE),run_name='studio')
Batch = studio['Batch']
surface = Batch.surface
finish = Batch.finish
grids={}
def record(self,v,col,mat=None,closed=False,flip=False,ring=False):
    n,m = v.shape[-3:-1]
    if not hasattr(self,'patches'):
        self.patches=[]
    self.patches.append((sum(len(f) for f in self.f), n,m,
                         v.size//(n*m*3),closed,flip,ring))
    return surface(self,v,col,mat,closed,flip,ring)
def store(self,name,parent=None,flat=False):
    ob=finish(self,name,parent,flat)
    grids[ob.name]=getattr(self,'patches',[])
    return ob
Batch.surface, Batch.finish = record, store
draw = studio['build'](W,H,True)
Batch.surface, Batch.finish = surface, finish
bike=bpy.data.objects['Frame and rider']
subjects=[]
riders=set(bike.children_recursive)
scenery=[]
for ob in s.objects:
    if ob.type=='MESH' and ob in riders:
        subjects.append(ob)
    elif ob.type in {'LIGHT','MESH'}:
        scenery.append(ob)
        ob.hide_render=True

# Native EEVEE shading. The incoming three-vectors store four edge distances,
# a clay value and ink strength. Only the actual perimeter of each quad can ink.
def rgb(code):
    return (*studio['c'](code),1.)
def graph(data):
    data.use_nodes=True
    nt=data.node_tree
    nt.nodes.clear()
    def node(kind,**attrs):
        a=nt.nodes.new('ShaderNode'+kind)
        for k,v in attrs.items():
            setattr(a,k,v)
        return a
    def feed(a,b):
        if isinstance(a,bpy.types.NodeSocket):
            nt.links.new(a,b)
        else: b.default_value=a
    def make(kind,ins,idx=0,**attrs):
        n=node(kind,**attrs)
        for k,v in ins.items(): feed(v,n.inputs[k])
        return n.outputs[idx]
    def math(op,a,b):
        return make('Math',{0:a,1:b},operation=op)
    def tint(a,b,weight):
        return make('MixRGB',{0:weight,1:a,2:b})
    return node,feed,make,math,tint
clay = bpy.data.materials.new('Bluestone • shaded quad loops')
node,feed,make,math,tint = graph(clay)
def attribute(key):
    att=make('Attribute',{},'Vector',attribute_name=key)
    sep=node('SeparateXYZ')
    feed(att,sep.inputs[0])
    return sep.outputs[:]
d0,d1,d2=attribute('ruling')
d3,tone,strength=attribute('clay')
dist=math('MINIMUM',math('MINIMUM',d0,d1),math('MINIMUM',d2,d3))
stroke=make('MapRange',{'Value':dist,'From Min':.45,'From Max':1.30,
                        'To Min':1.,'To Max':0.},interpolation_type='SMOOTHSTEP')
# Keep a fine outline around reflected contours. TAA also resolves oblique wires.
grazing=make('LayerWeight',{'Blend':.5},'Facing')
edge=make('MapRange',{'Value':grazing,'From Min':.68,'From Max':.96,
                      'To Min':0.,'To Max':.85},interpolation_type='SMOOTHSTEP')
coverage=math('MAXIMUM',edge,math('MULTIPLY',stroke,strength))
base=tint(rgb('314A55'),rgb('E8F1EE'),tone)
clay_bsdf=make('BsdfPrincipled',{'Base Color':base,'Specular IOR Level':.22,'Roughness':.62})
ink=make('Emission',{'Color':rgb('162E3C'),'Strength':1.})
material=make('MixShader',{0:coverage,1:clay_bsdf,2:ink})
feed(material,node('OutputMaterial').inputs[0])

# A seamless warm paper sweep. Ground contact follows the two wheel patches.
def paper(data,ground):
    node,feed,make,math,tint=graph(data)
    xy=make('TexCoord',{},'Window')
    dist=make('VectorMath',{0:xy,1:(.49,.54,0)},'Value',operation='DISTANCE')
    shade=tint(rgb('FFEFD5'),rgb('D6AC8B'),math('MULTIPLY',dist,1.04))
    if ground:
        pos=make('NewGeometry',{},'Position')
        def oval(x,w,h):
            local=make('VectorMath',{0:pos,1:(x,0,0)},operation='SUBTRACT')
            scale=make('VectorMath',{0:local,1:(1/w,1/h,0)},operation='MULTIPLY')
            length=make('VectorMath',{0:scale,1:scale},'Value',operation='DOT_PRODUCT')
            return math('POWER',.368,length)
        opacity=math('MULTIPLY',.21,oval(0,2.05,.46))
        for x in (studio['front'],studio['rear']):
            opacity=math('ADD',opacity,math('MULTIPLY',.58,oval(x,.31,.19)))
            opacity=math('ADD',opacity,math('MULTIPLY',.20,oval(x,.84,.28)))
        shade=tint(shade,rgb('513E38'),opacity)
        feed(make('Emission',{0:shade}),node('OutputMaterial').inputs[0])
    else:
        # World supplies a cool ambient fill, warm only in camera rays.
        use=make('LightPath',{},'Is Camera Ray')
        shade=tint((.153,.196,.228,1.),shade,use)
        feed(make('Background',{0:shade}),node('OutputWorld').inputs[0])
paper(s.world,False)
floor=bpy.data.materials.new('Paper • contact')
paper(floor,True)
bpy.ops.mesh.primitive_plane_add(size=200.,location=(0.,0.,-.012))
bpy.context.object.data.materials.append(floor)
light = studio['light']
light('Key','AREA',(-3,-4,8.5),(0,0,3),'FFF8E8',600,5.)
light('Sky','AREA',(5.2,-2.,4.2),(0,0,3),'BFE5FF',265,5.)
light('Bounce','AREA',(-2.9,-5.6,1.8),(0,0,3),'E4F1FF',100,5.).data.use_shadow=False
light('Edge','AREA',(1.9,4.8,6.1),(0,0,3),'FFF5E4',780,4.1)
s.view_settings.view_transform='Standard'
s.view_settings.look='None'
s.render.image_settings.file_format='PNG'
s.render.image_settings.color_mode='RGB'
s.render.image_settings.color_depth='8'
s.render.image_settings.compression=7
s.render.filepath=str(tmp)
s.render.film_transparent=False
s.eevee.taa_render_samples=20
s.eevee.shadow_pool_size='1024'

def style(name,k,n,m):
    # Each tuple selects every i-th and j-th original grid line, plus clay and ink.
    if 'primaries' in name:
        if k==0:return 3,3,.70,.87
        return (4 if k==1 else 5), 4, .87-.025*k, .91
    if 'S neck' in name or 'Cream down' in name:
        return (2,2,.92,.92) if k==0 else (5,4,.95,.70)
    if 'Crown' in name:
        return (2,2,1.,.93) if k<2 else (4,4,.95,.79)
    if 'crest' in name or 'Arch' in name:return 4,4,.92,.91
    if 'Pearl' in name:return 5,5,.96 if k==4 else .44,.71 if k<4 else .07
    if 'Watchful' in name:return 4,6,0. if not k else 1.,.2 if not k else 0.
    if 'lid' in name:return 6,4,.72 if k==0 else .09,.64
    if 'sac' in name:return 2,3,.74,.95
    if 'unguis' in name:return (3,3,.86,.95) if not k else (8,4,.57,.69)
    if 'bill edge' in name:return 7,4,.37,.68
    if 'tyre' in name:return (1,3,.29,.94) if not k else (5,6,.17,.60)
    if 'spokes' in name:
        if n==2:return 1,3,.13,.45
        return (2,4,.56,.86) if k<5 else (3,3,.54,.88)
    if 'Scarlet' in name:
        if n==96 and m==22:return 2,5,.67,.95
        return max(1,n//11),max(3,m//5),.50,.89
    if 'Scaled' in name:return 3,3,.67,.94
    if 'Feathered' in name:return 2,3,.78,.84
    if 'Web' in name:return 4,4,.62,.84
    if 'spider' in name:return 6,3,.35,.68
    if 'link' in name:return 4,4,.28,.35
    return 4,4,.36,.81

def prepare(ob):
    me=ob.data
    key=ob.name
    me.materials.clear()
    me.materials.append(clay)
    nf=len(me.polygons)
    q=np.empty((nf,4),np.int32)
    me.loops.foreach_get('vertex_index',q.ravel())
    x=np.empty((len(me.vertices),3),np.float32)
    enabled=np.zeros((nf,4),bool)
    tone=np.full(nf,.41 if 'links' not in key else .20,np.float32)
    strength=np.zeros(nf,np.float32)
    for k,(first,n,m,count,closed,flip,ring) in enumerate(grids[key]):
        nr,nc=n-1+ring,m-1+closed
        part=slice(first,first+count*nr*nc)
        di,dj,t,a=style(key,k,n,m)
        ii,jj=np.mgrid[:nr,:nc]
        # Edges correspond to the order in faces() for each patch winding.
        i=np.arange(n)
        j=np.arange(m)
        pick=(i%di)==0
        run=(j%dj)==0
        if not ring: pick[-1]=True
        if not closed:run[-1]=True
        mask=np.stack([run[jj],pick[(ii+1)%n],run[(jj+1)%m],pick[ii]],-1)
        if flip:mask=mask[:,:,::-1]
        enabled[part]=np.tile(mask.reshape(-1,4),(count,1))
        tone[part]=t
        strength[part]=a
    me.attributes.new('ruling','FLOAT_VECTOR','CORNER')
    me.attributes.new('clay','FLOAT_VECTOR','CORNER')
    b=np.empty((nf,4,3),np.float32)
    b[:,:,1]=tone[:,None]
    b[:,:,2]=strength[:,None]
    return (ob,q,x,enabled,b)
models=[prepare(ob) for ob in subjects]
print('NATIVE',bpy.app.version_string,len(models),'meshes',
      sum(len(m[1]) for m in models),'quads',flush=True)

def expose(model,projection):
    ob,q,x,enabled,b=model
    me=ob.data
    me.vertices.foreach_get('co',x.ravel())
    p=projection@np.asarray(ob.matrix_world,dtype='f')
    # Project to output pixel coordinates. Corner attributes are distances to the
    # opposite border. Smooth perspective interpolation is handled by EEVEE.
    v=x@p[:2,:3].T+p[:2,3]
    v*=np.array([W/2,H/2],np.float32)/(x@p[3,:3]+p[3,3])[:,None]
    points=v[q]
    d=np.full((len(q),4,4),2000,np.float32)
    for i in range(4):
        x0,y0=points[:,i].T
        dx,dy=(points[:,(i+1)%4]-points[:,i]).T
        length=np.sqrt(dx*dx+dy*dy+1e-8)
        ok=enabled[:,i]
        d[:,i,i]=d[:,(i+1)%4,i]=np.where(ok,0.,2000.)
        for j in ((i+2)%4,(i+3)%4):
            x1,y1=points[:,j].T
            h=np.abs((x1-x0)*dy-(y1-y0)*dx)/length
            d[:,j,i]=np.where(ok,np.maximum(h,1.8),2000.)
    b[:,:,0]=d[:,:,3]
    me.attributes['clay'].data.foreach_set('vector',b.ravel())
    me.attributes['ruling'].data.foreach_set('vector',np.ascontiguousarray(d[:,:,:3]).ravel())
    me.update()

command=['ffmpeg','-v','error','-nostdin','-y',
    '-f','image2pipe','-c:v','png','-framerate','24','-i','pipe:0',
    '-an','-vf','scale=out_color_matrix=bt709:out_range=tv,format=yuv420p',
    '-c:v','libx264','-threads','5','-crf','11','-preset','fast','-g','24',
    '-color_primaries','bt709','-color_trc','bt709','-colorspace','bt709',
    '-movflags','+faststart',str(out)]
proc=subprocess.Popen(command,stdin=subprocess.PIPE)
try:
    for n in frames:
        then=time.monotonic()
        s.frame_set(n+1)
        draw(n/24)
        # The spray animation resets visibility every exposure.
        for ob in scenery:ob.hide_render=True
        bpy.context.view_layer.update()
        signatures.append(f'{n:03d} {pose_signature(s.camera,subjects)}')
        camera=s.camera
        camera.data.dof.use_dof=False
        projection=camera.calc_matrix_camera(bpy.context.evaluated_depsgraph_get(),x=W,y=H)
        projection=np.asarray(projection@camera.matrix_world.inverted(),dtype='f')
        for model in models:expose(model,projection)
        bpy.context.view_layer.update()
        if 'FINISHED' not in bpy.ops.render.render(write_still=True):
            raise RuntimeError('Exposure failed')
        proc.stdin.write(tmp.read_bytes())
        tmp.unlink()
        print('FRAME',n,'seconds',round(time.monotonic()-then,3),
              'elapsed',round(time.monotonic()-start,3),flush=True)
finally:
    tmp.unlink(missing_ok=True)
    proc.stdin.close()
    code=proc.wait()
    if code: raise RuntimeError('Encoding failed')
if not proof:
    (HERE/'pose.sha256').write_text('\n'.join(signatures)+'\n')
print('SHA256',hashlib.sha256(out.read_bytes()).hexdigest(),out.name,flush=True)
