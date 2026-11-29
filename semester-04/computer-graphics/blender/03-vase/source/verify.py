import bpy, bmesh
s=bpy.context.scene
assert s.render.fps==30 and s.frame_end==180 and s.frame_start==1
v=bpy.data.objects['OBSIDIAN | sculptural hollow ceramic body']
bm=bmesh.new();bm.from_mesh(v.data)
assert all(edge.is_manifold for edge in bm.edges)
print('MANIFOLD_MESH',len(bm.verts),len(bm.faces),flush=True);bm.free()
assert v.modifiers[0].type=='NODES'
assert v.modifiers[0].node_group.animation_data.action
counts=[]
for f in [1,42,77,165,180]:
    s.frame_set(f)
    dg=bpy.context.evaluated_depsgraph_get()
    mesh=v.evaluated_get(dg).to_mesh()
    counts.append(len(mesh.polygons))
    v.evaluated_get(dg).to_mesh_clear()
print('REVEAL_FACE_COUNTS',counts,flush=True)
assert counts[0]<counts[1]<counts[2]==counts[3]==counts[4]
assert bpy.data.objects['Title | OBSIDIAN'].data.body=='OBSIDIAN'
assert bpy.data.objects['Subtitle | Tales of Scheherazade'].data.body=='TALES OF SCHEHERAZADE'
g=[o for o in bpy.data.collections['03 | Gold inlay — hand-built arabesques'].objects if o.type=='CURVE']
assert len(g)>10 and all(o.data.animation_data and o.data.animation_data.action for o in g)
print('ANIMATED_ORNAMENTS',len(g),flush=True)
assert s.camera.animation_data.action
assert sum(1 for f in bpy.data.fonts if f.packed_file)>=2
print('PACKED_FONTS_OK',flush=True)
print('VERIFIED',s.render.resolution_x,s.render.resolution_y,s.render.fps,s.frame_end,flush=True)
strip=[o for o in s.sequence_editor.sequences_all if o.type=='SOUND']
assert len(strip)==1 and strip[0].frame_final_duration==180 and strip[0].frame_final_start==1
assert strip[0].sound.packed_file, 'Sound should be packed in .blend'
print('PACKED_AUDIO',strip[0].name,strip[0].frame_final_duration,flush=True)
