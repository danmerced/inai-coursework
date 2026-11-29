import bpy,os
from pathlib import Path
s=bpy.context.scene
assert s.frame_current==63
assert s.render.fps==30 and s.frame_start==1 and s.frame_end==180
dobj=next(o for o in bpy.data.objects if o.name.startswith('FIRE DOMAIN'))
d=next(m.domain_settings for m in dobj.modifiers if m.type=='FLUID' and m.fluid_type=='DOMAIN')
assert d.domain_type=='GAS' and d.resolution_max==80 and d.use_noise and d.noise_scale==2
assert d.has_cache_baked_data and d.has_cache_baked_noise and d.cache_frame_end==180
flows=[o for o in bpy.data.objects if any(m.type=='FLUID' and m.fluid_type=='FLOW' for m in o.modifiers)]
assert len(flows)==7
for o in flows:
    m=next(m for m in o.modifiers if m.type=='FLUID')
    assert m.flow_settings.flow_type=='BOTH' and m.flow_settings.flow_behavior=='INFLOW'
cache=Path(bpy.path.abspath(d.cache_directory))
for name in ('config/config_0063.uni','data/fluid_data_0063.vdb','noise/fluid_noise_0063.vdb'):
    assert (cache/name).is_file() and (cache/name).stat().st_size>0
assert s.camera.animation_data.action
sparks=[o for o in bpy.data.objects if o.name.startswith('Airborne ember ')]
assert len(sparks)==105 and all(o.animation_data.action for o in sparks)
assert any(o.name.startswith('Blade |') and len(o.data.polygons)>20 for o in bpy.data.objects)
print('Native Mantaflow GAS domain, baked 1–180:',d.has_cache_baked_data,d.has_cache_baked_noise)
print('Flows',len(flows),'animated spark objects',len(sparks),'cache path',cache)
print('VERIFIED',s.render.resolution_x,s.render.resolution_y,s.render.fps,s.frame_current)

st=[o for o in s.sequence_editor.sequences_all if o.type=='SOUND'];assert len(st)==1 and st[0].frame_final_duration==180 and st[0].sound.packed_file
print('ORIGINAL AUDIO PACKED')

assert not any(o.type=='FONT' for o in bpy.data.objects), 'Unexpected visible typography'
print('NO TITLE OBJECTS')
