"""Bake native Mantaflow liquid then render with Cycles; Apple Metal preferred."""
import bpy,os,platform
from pathlib import Path
root=Path(bpy.data.filepath).resolve().parent;s=bpy.context.scene;mode=os.environ.get('AQUA_MODE','final')
domain=next(o for o in bpy.data.objects if o.name.startswith('LIQUID DOMAIN'))
d=next(m.domain_settings for m in domain.modifiers if m.type=='FLUID' and m.fluid_type=='DOMAIN')
if mode!='still':
    if not (d.has_cache_baked_data and d.has_cache_baked_mesh):
        cache=root/'liquid_cache_full'
        if cache.exists() and any(cache.iterdir()):
            raise RuntimeError('An incomplete liquid_cache_full exists. Move it aside, then restart.')
        d.cache_type='ALL';d.cache_directory='//liquid_cache_full';d.cache_frame_start=1;d.cache_frame_end=212
        bpy.ops.object.select_all(action='DESELECT');domain.select_set(True);bpy.context.view_layer.objects.active=domain
        s.frame_start=1;s.frame_end=212;s.frame_set(1)
        bpy.ops.wm.save_as_mainfile(filepath=str(root/'Aqua-baked.blend'),compress=True)
        print('Baking 212 native liquid frames on CPU; first 32 frames are preroll.',flush=True)
        bpy.ops.fluid.bake_all()
        assert d.has_cache_baked_data and d.has_cache_baked_mesh,'Mantaflow bake failed'
        s.frame_start=33;s.frame_end=212;s.frame_set(55);bpy.ops.wm.save_as_mainfile(filepath=str(root/'Aqua-baked.blend'),compress=True)
        (root/'.liquid-bake-complete').write_text('212 native Mantaflow LIQUID data + mesh frames\n')
    cache=Path(bpy.path.abspath(d.cache_directory))
    for f in range(33,213):
        for pattern in ('data/fluid_data_{:04d}.vdb','mesh/fluid_mesh_{:04d}.bobj.gz'):
            assert (cache/pattern.format(f)).is_file(),f'Missing cache: {f}: {pattern}'
s.render.engine='CYCLES';s.render.image_settings.file_format='PNG';s.render.use_sequencer=False;s.render.use_persistent_data=True
s.render.resolution_x=1440;s.render.resolution_y=810;s.render.resolution_percentage=40 if mode=='preview' else 100
s.frame_start=33;s.frame_end=212;s.frame_step=1;s.render.fps=30;s.render.fps_base=1
s.cycles.samples=24 if mode=='preview' else 64;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.09 if mode=='preview' else .045
s.cycles.use_denoising=True;s.cycles.denoiser='OPENIMAGEDENOISE'
if platform.system()=='Darwin':
    try:
        p=bpy.context.preferences.addons['cycles'].preferences;p.compute_device_type='METAL';p.refresh_devices()
        for dev in p.devices:dev.use=(dev.type=='METAL');print('DEVICE',dev.name,dev.type,dev.use,flush=True)
        s.cycles.device='GPU' if any(dev.type=='METAL' and dev.use for dev in p.devices) else 'CPU'
    except Exception as e:
        print('Metal unavailable; CPU fallback:',e,flush=True);s.cycles.device='CPU'
else:s.cycles.device='CPU'
if hasattr(s.render,'use_motion_blur'):
    s.render.use_motion_blur=False # changing topology each frame, no unreliable deformation blur
path=root/'renders'/mode;path.mkdir(parents=True,exist_ok=True)
if mode=='still':
    s.frame_set(55);s.render.filepath=str(path/'poster.png');bpy.ops.render.render(write_still=True)
else:
    s.render.filepath=str(path/'frame_');bpy.ops.render.render(animation=True)
