import bpy,os
from pathlib import Path
s=bpy.context.scene;kind=os.environ.get('AQUA_VERIFY','hero')
o=next(o for o in bpy.data.objects if o.name.startswith('LIQUID DOMAIN'));d=o.modifiers[0].domain_settings
assert s.frame_start==33 and s.frame_end==212 and s.render.fps==30
assert d.domain_type=='LIQUID' and d.simulation_method=='FLIP' and d.use_mesh
assert d.resolution_max==128 and d.mesh_scale==3 and d.cache_frame_start==1 and d.cache_frame_end==212
flows=[m.flow_settings for ob in bpy.data.objects for m in ob.modifiers if m.type=='FLUID' and m.fluid_type=='FLOW']
assert len(flows)==22 and sum(f.flow_behavior=='INFLOW' for f in flows)==21 and sum(f.flow_behavior=='OUTFLOW' for f in flows)==1
assert any(m.fluid_type=='EFFECTOR' for ob in bpy.data.objects for m in ob.modifiers if m.type=='FLUID')
pool=next(x for x in bpy.data.objects if x.name.startswith('Reflecting basin waterline'))
assert len(pool.data.vertices)>5000 and pool.modifiers[0].type=='NODES'
assert any(q.bl_idname=='GeometryNodeInputSceneTime' for q in pool.modifiers[0].node_group.nodes)
assert not any(ob.type=='FONT' for ob in bpy.data.objects) and s.camera.animation_data.action
sounds=[x for x in s.sequence_editor.sequences_all if x.type=='SOUND']
assert len(sounds)==1 and sounds[0].frame_final_start==33 and sounds[0].frame_final_duration==180 and sounds[0].sound.packed_file
if kind=='hero':
 assert s.frame_current==55 and d.has_cache_baked_data and d.has_cache_baked_mesh
 cache=Path(bpy.path.abspath(d.cache_directory))
 for key in ('config/config_0055.uni','data/fluid_data_0055.vdb','mesh/fluid_mesh_0055.bobj.gz'):assert (cache/key).is_file()
 dep=bpy.context.evaluated_depsgraph_get();ev=o.evaluated_get(dep);me=ev.to_mesh();assert len(me.vertices)>1000
 print('Native mesh verified',len(me.vertices),len(me.polygons));ev.to_mesh_clear()
else:assert not d.has_cache_baked_data and d.cache_directory=='//liquid_cache_full'
print('Verified',kind,'21 native liquid flows, 1 submerged return, 128 grid / 3x mesh, procedural pool ripples, packed sound, 180-frame camera, no titles')
