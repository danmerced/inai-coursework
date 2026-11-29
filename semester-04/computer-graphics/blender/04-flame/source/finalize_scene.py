import bpy
from pathlib import Path
R=Path(__file__).resolve().parent;s=bpy.context.scene
domain=next(o for o in bpy.data.objects if o.name.startswith('FIRE DOMAIN'))
d=next(m.domain_settings for m in domain.modifiers if m.type=='FLUID')
assert d.has_cache_baked_data and d.has_cache_baked_noise and d.cache_frame_end==180
assert (Path(bpy.path.abspath(d.cache_directory))/'noise/fluid_noise_0180.vdb').exists()
seq=s.sequence_editor_create()
for st in list(seq.sequences_all):
    if st.type=='SOUND':seq.sequences.remove(st)
st=seq.sequences.new_sound('INFERNO | original score and fire Foley',str(R/'assets'/'Inferno-score.wav'),1,1);st.frame_final_duration=180
s.render.resolution_x=1440;s.render.resolution_y=810;s.render.resolution_percentage=100
s.render.fps=30;s.render.fps_base=1;s.frame_start=1;s.frame_end=180
s.cycles.samples=64;s.cycles.use_denoising=True;s.cycles.adaptive_threshold=.045
s.render.use_sequencer=False;s.render.filepath='//renders/final/frame_'
if hasattr(s.render,'use_motion_blur'):
    s.render.use_motion_blur=True;s.render.motion_blur_shutter=.24
s['status']='180 native Mantaflow frames baked, complete original soundscape, continuous camera orbit and animated sparks.'
s.frame_set(63);bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(R/'package'/'Inferno.blend'),compress=True)
print('FULL_BAKED_SCENE_READY',flush=True)
