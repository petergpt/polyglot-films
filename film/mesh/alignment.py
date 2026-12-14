"""Independent projection check against the studio's unaltered build and draw."""
from pathlib import Path
import runpy, hashlib
import bpy, numpy as np

def pose_signature(camera,objects):
    digest=hashlib.sha256()
    def update(a):
        digest.update(np.asarray(a,'<f4').tobytes())
    update(camera.matrix_world)
    d=camera.data
    update([d.lens,d.sensor_width,d.sensor_height,d.shift_x,d.shift_y])
    for ob in sorted(objects,key=lambda o:o.name):
        digest.update(ob.name.encode())
        update(ob.matrix_world)
        xyz=np.empty(3*len(ob.data.vertices),np.float32)
        ob.data.vertices.foreach_get('co',xyz)
        digest.update(xyz.tobytes())
    return digest.hexdigest()

if __name__=='__main__':
    here=Path(__file__).resolve().parent
    source=here/'../../comparison/engines/studios/blender-06/scene.py'
    signatures=(here/'pose.sha256').read_text().splitlines()
    assert len(signatures)==144
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s=bpy.context.scene
    s.render.fps=24
    s.render.fps_base=1.
    s.render.resolution_x,s.render.resolution_y,s.render.resolution_percentage=3840,2160,100
    draw=runpy.run_path(str(source),run_name='studio')['build'](3840,2160,True)
    subjects=[ob for ob in bpy.data.objects['Frame and rider'].children_recursive if ob.type=='MESH']
    assert len(subjects)==43
    for n in range(144):
        s.frame_set(n+1)
        draw(n/24)
        bpy.context.view_layer.update()
        expected=f'{n:03d} {pose_signature(s.camera,subjects)}'
        if signatures[n]!=expected:
            raise ValueError(f'Pose signature mismatch on exposure {n}')
    print('144/144 matched original lens, sensor, shifts, camera and 43 world transforms and local mesh positions.')
