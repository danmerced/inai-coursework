import bpy
from pathlib import Path
s=bpy.context.scene
domain=next(o for o in bpy.data.objects if o.name.startswith('FIRE DOMAIN'))
d=next(m.domain_settings for m in domain.modifiers if m.type=='FLUID' and m.fluid_type=='DOMAIN')
assert d.domain_type=='GAS' and d.resolution_max==80 and d.use_noise and d.noise_scale==2
assert d.cache_frame_start==1 and d.cache_frame_end==180
assert d.cache_type=='ALL' and not d.has_cache_baked_data
assert s.render.fps==30 and s.frame_start==1 and s.frame_end==180
assert len([o for o in bpy.data.objects if any(m.type=='FLUID' and m.fluid_type=='FLOW' for m in o.modifiers)])==7
assert len([o for o in bpy.data.objects if o.name.startswith('Airborne ember ')])==105
assert s.camera.animation_data.action
st=[o for o in s.sequence_editor.sequences_all if o.type=='SOUND']
assert len(st)==1 and st[0].frame_final_duration==180 and st[0].sound.packed_file
print('PORTABLE VERIFIED 180 frames, 30fps, GAS 80/noise2, 7 flows, 105 sparks, packed audio')

assert not any(o.type=='FONT' for o in bpy.data.objects), 'Unexpected visible typography'
print('NO TITLE OBJECTS')
