import bpy
def frame_camera():
 c=bpy.context.scene.camera.data;c.animation_data_clear();c.lens=43;c.shift_y=-.040
 c.name="Camera | architectural 43mm safe composition"
def polish():
 s=bpy.context.scene
 frame_camera()
 s.view_settings.exposure=-.65
 for name,base,metal,rough in [('AUREOLE | satin champagne gold, finely brushed',(.80,.40,.065),.99,.245),('Polished brass rim | warm gold',(.86,.47,.074),.99,.19)]:
  p=bpy.data.materials[name].node_tree.nodes['Principled BSDF'];p.inputs['Base Color'].default_value=(*base,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
 # Open the bays. The original backing concealed the architectural depth.
 for o in list(bpy.data.objects):
  if o.name.startswith('Dark bronze showroom glass frame'):bpy.data.objects.remove(o,do_unlink=True)
  elif o.name.startswith('Warm-lit recessed display interior panel'):
   o.data.materials.clear();o.data.materials.append(bpy.data.materials['Dark architectural grey stone'])
  elif o.name.startswith('Gallery interior display pedestal'):
   o.scale.z=.60;o.location.z=.34
  elif o.name.startswith('Tall smoked gallery glazing'):
   o.data.materials.clear();o.data.materials.append(bpy.data.materials['Atrium glass | smoked showroom glazing'])
 g=bpy.data.materials['Atrium glass | smoked showroom glazing'].node_tree.nodes['Principled BSDF'];g.inputs['Base Color'].default_value=(.72,.78,.78,1);g.inputs['Transmission Weight'].default_value=.98;g.inputs['Roughness'].default_value=.045
 # Dark polished granite, shadowed stone, controlled warm pools of light.
 for o in bpy.data.objects:
  if o.type!='LIGHT':continue
  n=o.name
  for prefix,factor in [('Gold face',.41),('Gold edge',.69),('Architectural ceiling',.42),('Water curtain',1.08),('Water veil',.71),('Facade main',.39),('Facade right',.30),('Gallery warm internal',1.65),('Warm sculpture uplight',.63)]:
   if n.startswith(prefix):o.data.energy*=factor
 s.world.node_tree.nodes['Background'].inputs[1].default_value=.13
 for m in bpy.data.materials:
  if m.name.startswith('Warm concealed luminaire'):m.node_tree.nodes.get('Emission').inputs[1].default_value=1.9
  if m.name.startswith('Warm gallery downlight'):m.node_tree.nodes.get('Emission').inputs[1].default_value=2.4
 s['polish']='Shadowed architectural glazing; restrained warm gold lighting; physical water refraction.'
if __name__=='__main__':
 polish();bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath,compress=True,relative_remap=False)
