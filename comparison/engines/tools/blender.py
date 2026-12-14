"""Entry point for Blender. Retains at most one PNG."""
from pathlib import Path
import os,sys,struct,json,runpy,time,bpy
k=json.loads(sys.argv[sys.argv.index('--')+1])
out=Path.cwd()/'.work'/('exposure-%d.png'%os.getpid())
f=os.fdopen(int(os.environ['FRAME_FD']),'wb')
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
s.render.fps=24;s.render.fps_base=1
s.render.resolution_x=k['width'];s.render.resolution_y=k['height'];s.render.resolution_percentage=100
draw=runpy.run_path(str(Path.cwd()/'scene.py'),run_name='studio')['build'](k['width'],k['height'],k['final'])
assert callable(draw),'build must return draw(t)'
s=bpy.context.scene
assert s.camera,'No camera'
print('ENGINE',json.dumps(dict(version=bpy.app.version_string,engine=s.render.engine,device=getattr(s.cycles,'device',None))),flush=True)
s.render.fps=24;s.render.fps_base=1
s.render.resolution_x=k['width'];s.render.resolution_y=k['height'];s.render.resolution_percentage=100
s.render.film_transparent=False
s.render.image_settings.file_format='PNG';s.render.image_settings.color_mode='RGB'
s.render.image_settings.color_depth='8';s.render.image_settings.compression=12
s.render.filepath=str(out)
try:
 for n in k['frames']:
  start=time.monotonic()
  s.frame_set(n+1);draw(n/24);bpy.context.view_layer.update()
  assert s.render.filepath==str(out)
  if 'FINISHED' not in bpy.ops.render.render(write_still=True):raise RuntimeError('Rendering failed')
  value=out.read_bytes();out.unlink()
  f.write(struct.pack('>I',len(value)));f.write(value);f.flush()
  print('EXPOSE',n,round(time.monotonic()-start,3),flush=True)
finally:
 f.close();out.unlink(missing_ok=True)
