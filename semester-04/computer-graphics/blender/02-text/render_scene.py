"""Headless Blender renderer: chooses Metal on an Apple GPU and preserves the source."""
import bpy,os,platform
from pathlib import Path
r=Path(bpy.data.filepath).resolve().parent;s=bpy.context.scene;mode=os.environ.get('WORLD_MODE','final')
s.render.engine='CYCLES';s.render.image_settings.file_format='PNG';s.render.use_sequencer=False;s.render.use_persistent_data=True
s.render.resolution_x=1440;s.render.resolution_y=1080;s.render.resolution_percentage=40 if mode=='preview' else 100
s.frame_start=1;s.frame_end=180;s.frame_step=1;s.render.fps=30;s.render.fps_base=1
s.cycles.samples=20 if mode=='preview' else 64
s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.085 if mode=='preview' else .04
s.cycles.use_denoising=True;s.cycles.denoiser='OPENIMAGEDENOISE'
if platform.system()=='Darwin':
 p=bpy.context.preferences.addons['cycles'].preferences;p.compute_device_type='METAL';p.refresh_devices()
 for d in p.devices:d.use=d.type=='METAL';print('DEVICE',d.name,d.type,d.use)
 s.cycles.device='GPU' if any(d.type=='METAL' and d.use for d in p.devices) else 'CPU'
else:
 s.cycles.device='CPU'
if hasattr(s.render,'use_motion_blur'):
 s.render.use_motion_blur=mode!='still';s.render.motion_blur_shutter=.27
if mode=='still':
 s.frame_set(165);s.render.filepath=str(r/'renders'/'still'/'poster.png');bpy.ops.render.render(write_still=True)
else:
 s.render.filepath=str(r/'renders'/mode/'frame_');bpy.ops.render.render(animation=True)
