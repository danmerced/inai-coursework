"""Headless Blender 4.5+ Metal/CPU renderer; never overwrites source .blend."""
import bpy,os,platform
from pathlib import Path
root=Path(bpy.data.filepath).resolve().parent
mode=os.environ.get('BLACK_SAILS_MODE','final')
s=bpy.context.scene;flag=bpy.data.objects['Jolly Roger | CLOTH']
assert flag.modifiers[0].point_cache.is_baked,'Missing baked Cloth cache.'
s.render.engine='CYCLES';s.render.image_settings.file_format='PNG';s.render.use_sequencer=False;s.render.use_persistent_data=True
s.render.resolution_x=1440;s.render.resolution_y=1080;s.render.resolution_percentage=50 if mode=='preview' else 100
s.frame_start=21;s.frame_end=200;s.frame_step=1;s.render.fps=30;s.render.fps_base=1
s.cycles.samples=24 if mode=='preview' else 64
s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.08 if mode=='preview' else .04
s.cycles.use_denoising=True;s.cycles.denoiser='OPENIMAGEDENOISE'
if platform.system()=='Darwin':
 p=bpy.context.preferences.addons['cycles'].preferences;p.compute_device_type='METAL';p.refresh_devices()
 for d in p.devices:
  d.use=d.type=='METAL';print('DEVICE',d.name,d.type,d.use)
 assert any(d.type=='METAL' and d.use for d in p.devices),'No Metal GPU available'
 s.cycles.device='GPU'
else:
 s.cycles.device='CPU'
if mode=='still':
 s.frame_set(174);s.render.filepath=str(root/'renders'/'still'/'poster.png');bpy.ops.render.render(write_still=True)
else:
 s.render.filepath=str(root/'renders'/mode/'frame_');bpy.ops.render.render(animation=True)
