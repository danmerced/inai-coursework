import bpy,math,random
from pathlib import Path
from mathutils import Vector
R=Path(__file__).resolve().parent;s=bpy.context.scene;random.seed(518)
# Keep the baked Mantaflow cache; art direction changes only.
cam=s.camera;cd=cam.data;cam.animation_data_clear();cd.animation_data_clear()
for f,loc,tar,lens in [(1,(2.7,-12.0,3.46),(.0,0,1.98),46),(60,(1.85,-11.8,3.26),(.0,0,1.98),46),(120,(.85,-11.65,3.16),(-.02,0,1.98),46),(180,(-.24,-11.8,3.05),(-.04,0,1.98),46)]:
 cam.location=loc;cam.rotation_euler=(Vector(tar)-cam.location).to_track_quat('-Z','Y').to_euler();cd.lens=lens;cam.keyframe_insert('location',frame=f);cam.keyframe_insert('rotation_euler',frame=f);cd.keyframe_insert('lens',frame=f)
# A colder thin edge, with darkness retained in stone and remote architecture.
for name,power in [('Moonlit edge | cold steel strip',470),('Rear sanctuary | pale rim',850),('Amber sword highlight | side softbox',460),('Deep blue ruined walls',135)]:bpy.data.lights[name].energy=power
world=s.world.node_tree.nodes['Background'];world.inputs[0].default_value=(.012,.019,.034,1);world.inputs[1].default_value=.15
for light in bpy.data.lights:
 if light.name.startswith('Firelight '):
  if light.animation_data:
   for fc in light.animation_data.action.fcurves:
    if fc.data_path=='energy':
     for k in fc.keyframe_points:k.co.y*=.6;k.handle_left.y*=.6;k.handle_right.y*=.6
  light.color=(1,.17,.025)
m=next(m for m in bpy.data.materials if m.name.startswith('FIRE | physical density'));nt=m.node_tree;nodes=nt.nodes
strength=next(q for q in nodes if q.type=='MATH' and q.inputs[1].default_value>5);strength.inputs[1].default_value=9.2
info=next(q for q in nodes if q.type=='VOLUME_INFO');pw=nodes.new('ShaderNodeMath');pw.operation='POWER';pw.inputs[1].default_value=1.42;nt.links.new(info.outputs['Flame'],pw.inputs[0]);nt.links.new(pw.outputs[0],strength.inputs[0]);pw.label='Concentrated hot flame sheets'
r=next(q for q in nodes if q.type=='VALTORGB').color_ramp
for elm in r.elements:
 if elm.position>.99:elm.color=(1,.78,.34,1)
 elif elm.position>.79:elm.color=(1,.55,.09,1)
 elif elm.position>.54:elm.color=(1,.29,.012,1)
 elif elm.position>.20:elm.color=(1,.085,.002,1)
 elif elm.position>.06:elm.color=(.22,.006,.001,1)
pv=next(q for q in nodes if q.type=='PRINCIPLED_VOLUME');pv.inputs['Color'].default_value=(.25,.23,.21,1);pv.inputs['Anisotropy'].default_value=.34
bpy.data.materials['Blade fuller | copper heat engraving'].node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value=.17
den=next(q for q in nodes if q.type=='MATH' and q!=strength);den.inputs[1].default_value=1.05
# More detailed rock and floor; blackened charcoal rather than smooth blue gravel.
for name,colors,scale,dist,bstrength in [
 ('Scorched volcanic basalt | ash, weathered fractures',[(.004,.006,.008,1),(.032,.033,.032,1)],13,.105,.65),
 ('Ruined sanctuary | porous charcoal masonry',[(.004,.006,.010,1),(.022,.025,.032,1)],9,.075,.72),
 ('Obsidian ground | soot-covered basalt slabs',[(.002,.003,.004,1),(.019,.016,.013,1)],8,.09,.72)]:
 m=bpy.data.materials[name];n=m.node_tree.nodes;l=m.node_tree.links;r=next(q for q in n if q.type=='VALTORGB').color_ramp;r.elements[0].color=colors[0];r.elements[1].color=colors[1]
 noise=next(q for q in n if q.type=='TEX_NOISE');noise.inputs['Scale'].default_value=scale
 bump=next(q for q in n if q.type=='BUMP');bump.inputs['Distance'].default_value=dist;bump.inputs['Strength'].default_value=bstrength
 if name.startswith('Obsidian ground'):
  tc=next(q for q in n if q.type=='TEX_COORD');l.new(tc.outputs['Object'],noise.inputs['Vector'])
  p=n['Principled BSDF'];p.inputs['Roughness'].default_value=.58
# Break the perfect stone ring: hide some slabs, scatter darker rubble and broad irregular slab pieces.
Set=bpy.data.collections['02 | Volcanic stone and ruined sanctuary'];dark=bpy.data.materials['Ruined sanctuary | porous charcoal masonry'];rock=bpy.data.materials['Scorched volcanic basalt | ash, weathered fractures']
for i in [0,2,3,7,11,13,16]:
 ob=bpy.data.objects.get('Ancient floor block %02d'%i);ob.hide_render=True
# Add shallow charcoal pavers in the ruined courtyard, unevenly seated.
for i in range(38):
 a=random.uniform(0,2*math.pi);r=random.uniform(2.4,6.1)
 if math.sin(a)<-.9 and r>4.8:continue
 x,y=r*math.cos(a),r*math.sin(a)
 bpy.ops.mesh.primitive_cube_add(size=2,location=(x,y,random.uniform(-.105,-.07)));o=bpy.context.object
 for c in list(o.users_collection):c.objects.unlink(o)
 Set.objects.link(o);o.name='Ash-covered broken courtyard slab %02d'%i;o.dimensions=(random.uniform(.48,1.13),random.uniform(.39,.88),random.uniform(.045,.085));o.rotation_euler.z=random.uniform(0,2*math.pi);o.data.materials.append(dark);bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 b=o.modifiers.new('Worn fractured sides','BEVEL');b.width=.018;b.segments=2
# Distant ruin wall / occlusion; keeps the horizon offscreen and adds visual depth.
def stonecube(name,loc,dimensions,mat):
 bpy.ops.mesh.primitive_cube_add(size=2,location=loc);o=bpy.context.object
 for c in list(o.users_collection):c.objects.unlink(o)
 Set.objects.link(o);o.name=name;o.dimensions=dimensions;o.data.materials.append(mat);bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 b=o.modifiers.new('Weathered wall bevel','BEVEL');b.width=.045;b.segments=2;return o
for j in range(3):
 for i in range(13):
  x=-8+i*1.32+(j%2)*.62
  if abs(x)<2.15 and j>0:continue
  o=stonecube('Rear ruined masonry %02d %02d'%(j,i),(x,8.5,.42+j*.73+random.uniform(-.025,.025)),(1.28,.46,.69),dark);o.rotation_euler.z=random.uniform(-.035,.035)
# Broken voussoir arch behind the artifact; largely silhouetted.
for i in range(19):
 a=math.pi*i/18;rad=2.75
 x=rad*math.cos(a);z=2.55+rad*math.sin(a)
 if i in (2,3,13,14):continue
 o=stonecube('Ruined sanctuary arch voussoir %02d'%i,(x,6.15,z),(.50,.56,.61),dark);o.rotation_euler.y=math.pi/2-a
# A small separate ash haze, concentrated behind the sword so distant columns fade.
m=bpy.data.materials.new('Atmosphere | faint ash haze behind shrine');m.use_nodes=True;n=m.node_tree.nodes;l=m.node_tree.links;n.clear();v=n.new('ShaderNodeVolumePrincipled');v.inputs['Density'].default_value=.008;v.inputs['Color'].default_value=(.31,.29,.26,1);v.inputs['Anisotropy'].default_value=.35;o=n.new('ShaderNodeOutputMaterial');l.new(v.outputs[0],o.inputs['Volume'])
bpy.ops.mesh.primitive_cube_add(size=2,location=(0,5.45,3.1));ob=bpy.context.object
for c in list(ob.users_collection):c.objects.unlink(ob)
Set.objects.link(ob);ob.name='Air | subtle ash between ruin columns';ob.dimensions=(15,6.6,6.2);ob.data.materials.append(m)
# Reduce optical bloom to retain texture within the real fire.
g=next(q for q in s.node_tree.nodes if q.type=='GLARE');g.threshold=2.1;g.mix=-.62
# Keep a restrained sparks count (all are still modeled and animated, but hide 28)
for i in range(0,105,4):
 ob=bpy.data.objects.get('Airborne ember %03d'%i)
 if ob:ob.hide_render=True
s.frame_set(63);bpy.ops.wm.save_as_mainfile(filepath=str(R/'package'/'Inferno.blend'),compress=True)
print('POLISHED_SCENE_SAVED',flush=True)
print('PRODUCTION_POLISH_READY',flush=True)
