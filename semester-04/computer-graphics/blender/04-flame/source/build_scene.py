"""04 INFERNO — original dark-fantasy sword in stone, Mantaflow fire and smoke."""
import bpy,math,random
from mathutils import Vector
from math import sin,cos,pi,radians
from pathlib import Path
R=Path(__file__).resolve().parent;P=R/'package';P.mkdir(exist_ok=True);(R/'renders').mkdir(exist_ok=True)
random.seed(407)
bpy.ops.wm.read_factory_settings(use_empty=True);s=bpy.context.scene;s.name='INFERNO — The Fire Within'
s.render.engine='CYCLES';s.cycles.device='CPU';s.cycles.samples=48;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.055
s.cycles.max_bounces=6;s.cycles.diffuse_bounces=2;s.cycles.glossy_bounces=3;s.cycles.volume_bounces=1;s.cycles.volume_step_rate=1.6
s.render.resolution_x=1440;s.render.resolution_y=810;s.render.resolution_percentage=100;s.render.fps=30;s.frame_start=1;s.frame_end=180
s.render.image_settings.file_format='PNG';s.render.use_persistent_data=True
s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast';s.view_settings.exposure=.0
def coll(n):
 c=bpy.data.collections.new(n);s.collection.children.link(c);return c
Sword=coll('01 | Forged sword — original artifact');Set=coll('02 | Volcanic stone and ruined sanctuary');Fire=coll('03 | MANTAFLOW — fire and smoke simulation');Sparks=coll('04 | Flying ember sparks');Light=coll('05 | Cinematic camera and lighting')
def link(o,c):
 for cc in list(o.users_collection):cc.objects.unlink(o)
 c.objects.link(o);return o
def mat(name,base,metal=0,rough=.5):
 m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;p=n.get('Principled BSDF');p.inputs['Base Color'].default_value=(*base,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough;return m
def texture(m,scale,detail,dist,strength,colors=None):
 n=m.node_tree.nodes;l=m.node_tree.links;p=n.get('Principled BSDF')
 tc=n.new('ShaderNodeTexCoord');noise=n.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=scale;noise.inputs['Detail'].default_value=detail;l.new(tc.outputs['Generated'],noise.inputs['Vector'])
 bump=n.new('ShaderNodeBump');bump.inputs['Strength'].default_value=strength;bump.inputs['Distance'].default_value=dist;l.new(noise.outputs['Fac'],bump.inputs['Height']);l.new(bump.outputs['Normal'],p.inputs['Normal'])
 if colors:
  a=n.new('ShaderNodeValToRGB');a.color_ramp.elements[0].position=.13;a.color_ramp.elements[0].color=(*colors[0],1);a.color_ramp.elements[1].position=.85;a.color_ramp.elements[1].color=(*colors[1],1);l.new(noise.outputs['Fac'],a.inputs[0]);l.new(a.outputs[0],p.inputs['Base Color'])
 return noise
steel=mat('Tempered carbon steel | hammered dark core',(.085,.112,.137),.88,.26);texture(steel,36,4,.020,.23,[(.038,.056,.071),(.16,.19,.23)])
edge=mat('Sharpened steel | bright bevels',(.42,.47,.53),.95,.20);texture(edge,65,3,.009,.10,[(.16,.20,.23),(.50,.55,.62)])
bronze=mat('Ancient brass | oxidized bronze and gold',(.28,.135,.033),.83,.31);texture(bronze,28,4,.017,.24,[(.11,.041,.010),(.54,.29,.075)])
leather=mat('Grip | aged black leather',(.023,.017,.013),0,.68);texture(leather,75,4,.022,.4,[(.009,.006,.004),(.052,.031,.018)])
rockmat=mat('Scorched volcanic basalt | ash, weathered fractures',(.034,.038,.044),.11,.78);texture(rockmat,9,6,.18,.61,[(.013,.015,.018),(.074,.073,.064)])
darkstone=mat('Ruined sanctuary | porous charcoal masonry',(.025,.029,.038),.04,.89);texture(darkstone,7,4,.12,.5,[(.010,.014,.021),(.05,.052,.057)])
floor=mat('Obsidian ground | soot-covered basalt slabs',(.018,.021,.024),.17,.49);texture(floor,5,5,.12,.5,[(.006,.008,.011),(.056,.050,.040)])
gem=mat('Garnet gemstone | deep red heat',(.23,.011,.004),.30,.19);gp=gem.node_tree.nodes['Principled BSDF'];gp.inputs['Coat Weight'].default_value=.37;gp.inputs['Emission Color'].default_value=(.6,.025,.002,1);gp.inputs['Emission Strength'].default_value=.3
def emissive(name,c,strength):
 m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;l=m.node_tree.links;n.clear();p=n.new('ShaderNodeEmission');p.inputs[0].default_value=(*c,1);p.inputs[1].default_value=strength;l.new(p.outputs[0],n.new('ShaderNodeOutputMaterial').inputs[0]);return m
hot=emissive('Incandescent embers | molten amber', (1,.12,.006),5.5)
hot2=emissive('Hot spark core | pale gold', (1,.49,.055),13)
warmline=mat('Blade fuller | copper heat engraving',(.23,.083,.009),.7,.34);p=warmline.node_tree.nodes['Principled BSDF'];p.inputs['Emission Color'].default_value=(1,.10,.003,1);p.inputs['Emission Strength'].default_value=.4
# Heat gradient along forged blade, hotter at the exposed base.
for m in (steel,edge):
 n=m.node_tree.nodes;l=m.node_tree.links;p=n.get('Principled BSDF');tc=n.new('ShaderNodeTexCoord');xyz=n.new('ShaderNodeSeparateXYZ');l.new(tc.outputs['Generated'],xyz.inputs[0])
 ramp=n.new('ShaderNodeValToRGB');r=ramp.color_ramp;r.elements[0].position=.0;r.elements[0].color=(1,.075,.002,1);r.elements[1].position=.35;r.elements[1].color=(0,0,0,1);r.elements.new(.12).color=(.40,.018,.001,1);l.new(xyz.outputs['Z'],ramp.inputs[0]);l.new(ramp.outputs[0],p.inputs['Emission Color']);p.inputs['Emission Strength'].default_value=.95
def mesh(name,verts,faces,m,c,parent=None):
 me=bpy.data.meshes.new(name);me.from_pydata(verts,[],faces);me.update();o=bpy.data.objects.new(name,me);c.objects.link(o)
 if m:me.materials.append(m)
 if parent:o.parent=parent
 return o
def cube(name,loc,scale,m,c,bev=.03):
 bpy.ops.mesh.primitive_cube_add(size=2,location=loc);o=link(bpy.context.object,c);o.name=name;o.dimensions=scale;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 if m:o.data.materials.append(m)
 if bev:
  b=o.modifiers.new('Hand-worn chamfer','BEVEL');b.width=bev;b.segments=3;o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
 return o
def cyl(name,loc,r,dep,m,c,verts=64,bev=.015,parent=None):
 bpy.ops.mesh.primitive_cylinder_add(vertices=verts,radius=r,depth=dep,location=loc);o=link(bpy.context.object,c);o.name=name
 if m:o.data.materials.append(m)
 if bev:
  b=o.modifiers.new('Forged rounded edges','BEVEL');b.width=bev;b.segments=3;o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
 for f in o.data.polygons:f.use_smooth=len(f.vertices)==4
 if parent:o.parent=parent
 return o
def ico(name,loc,scale,m,c,sub=2,rough=.18,seed=1,parent=None):
 bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub,radius=1,location=loc);o=link(bpy.context.object,c);o.name=name;rn=random.Random(seed)
 for v in o.data.vertices:
  d=v.co;f=1+rough*(.6*sin(d.x*8.3+d.y*4.3+d.z*5.2+seed)+.4*rn.uniform(-1,1));v.co=Vector((d.x*scale[0]*f,d.y*scale[1]*f,d.z*scale[2]*f))
 if m:o.data.materials.append(m)
 if parent:o.parent=parent
 return o
def curve(name,paths,m,c,r=.015,parent=None,bevel=3):
 d=bpy.data.curves.new(name,'CURVE');d.dimensions='3D';d.resolution_u=8;d.bevel_depth=r;d.bevel_resolution=bevel
 for pts in paths:
  sp=d.splines.new('POLY');sp.points.add(len(pts)-1)
  for i,p in enumerate(pts):sp.points[i].co=(*p,1)
 o=bpy.data.objects.new(name,d);c.objects.link(o)
 if m:d.materials.append(m)
 if parent:o.parent=parent
 return o
# Main sword, a real solid forged mesh, slightly tilted like a buried artifact.
root=bpy.data.objects.new('INFERNO | Sword assembly',None);Sword.objects.link(root);root.location=(0,0,.67);root.rotation_euler=(radians(-2),radians(-8),radians(-4))
# Blade cross-sections: defined center fuller, tempered faces and honed bevel edges.
sections=[(-.13,.07,.025),(0,.145,.042),(.20,.215,.050),(.78,.215,.053),(1.65,.208,.052),(2.13,.19,.049),(2.30,.165,.042),(2.40,.15,.040)]
vv=[];ff=[]
for z,w,t in sections:
 vv.extend([(-w,0,z),(-w*.68,-t*.76,z),(-w*.21,-t,z),(0,-t*.73,z),(w*.21,-t,z),(w*.68,-t*.76,z),(w,0,z),(w*.68,t*.76,z),(w*.21,t,z),(0,t*.73,z),(-w*.21,t,z),(-w*.68,t*.76,z)])
L=12
for i in range(len(sections)-1):
 for k in range(L):a=i*L+k;b=i*L+(k+1)%L;ff.append((a,b,b+L,a+L))
ff.extend([tuple(reversed(range(L))),tuple(range((len(sections)-1)*L,len(sections)*L))])
blade=mesh('Blade | edged steel with central fuller',vv,ff,steel,Sword,root);blade.data.materials.append(edge)
for f in blade.data.polygons:
 if f.index%(L) in (0,1,4,5,6,7,10,11) and len(f.vertices)==4:f.material_index=1
b=blade.modifiers.new('Micro bevel — sharpened steel','BEVEL');b.width=.005;b.segments=2
# Fuller inlay and angular runes on front face, deliberately original.
paths=[[(0,-.047,.25),(0,-.062,2.18)],[(.035,-.052,.29),(.035,-.062,2.19)],[(-.035,-.052,.29),(-.035,-.062,2.19)]]
for j in range(6):
 z=.74+j*.20;a=.03+.004*(j%2)
 paths.extend([[(-a,-.061,z),(0,-.061,z+.055),(a,-.061,z)],[(0,-.061,z-.045),(0,-.061,z+.055)]])
curve('Etched blade glyphs | copper-filled fullers',paths,warmline,Sword,.009,root,2)
# Fortified ricasso collar.
for z,r,d in [(2.37,.165,.075),(2.44,.180,.075),(2.50,.115,.065)]:
 o=cyl('Bronze bolster | blade shoulder', (0,0,z),r,d,bronze,Sword,12,.009,root);o.scale.y=.55
# Crossguard with upward curved quillons, sculpted polygon sweep.
xs=[-.78,-.69,-.56,-.43,-.28,-.12,0,.12,.28,.43,.56,.69,.78]
v=[];f=[]
for x in xs:
 a=abs(x);z=2.50+.18*(a/.78)**2-.025*sin(pi*a/.78);w=.095-.044*(a/.78);h=.105-.054*(a/.78)
 for k in range(8):
  t=2*pi*k/8;v.append((x,w*cos(t),z+h*sin(t)))
for j in range(len(xs)-1):
 for k in range(8):
  a=j*8+k;b=j*8+(k+1)%8;f.append((a,b,b+8,a+8))
f.extend([tuple(reversed(range(8))),tuple(range((len(xs)-1)*8,len(xs)*8))])
guard=mesh('Crossguard | swept cast bronze quillons',v,f,bronze,Sword,root);m=guard.modifiers.new('Soft forged highlights','BEVEL');m.width=.026;m.segments=3;guard.modifiers.new('Weighted guard normals','WEIGHTED_NORMAL')
for sign in [-1,1]:
 ico('Quillon cap | carved bronze', (sign*.743,0,2.66),(.10,.10,.095),bronze,Sword,2,.025,110+sign,root)
 curve('Crossguard engraved contour', [[(sign*x,-.10+.045*(x/.78),2.54+.18*(x/.78)**2) for x in [.09,.20,.32,.45,.56,.68]]],warmline,Sword,.008,root,2)
# Grip and wrapped leather.
o=cyl('Grip core | leather', (0,0,2.91),.103,.73,leather,Sword,48,.023,root);o.scale.y=.84
grippath=[]
for i in range(601):
 t=i/600;q=t*2*pi*10.5;grippath.append((.109*cos(q),.091*sin(q),2.56+.68*t))
curve('Grip | leather spiral wrap', [grippath],leather,Sword,.021,root,2)
for z,r,d in [(2.56,.13,.075),(2.65,.121,.037),(3.23,.13,.075),(3.29,.151,.075)]:
 o=cyl('Hilt | turned brass collar',(0,0,z),r,d,bronze,Sword,32,.011,root);o.scale.y=.88
pom=ico('Pommel | sculpted bronze crown',(0,0,3.43),(.20,.15,.18),bronze,Sword,2,.02,6,root)
ico('Pommel inset | blood garnet',(0,-.134,3.43),(.078,.043,.098),gem,Sword,2,.015,9,root)
curve('Pommel | fine metal bezel', [[(.083*cos(2*pi*i/64),-.14,3.43+.106*sin(2*pi*i/64)) for i in range(65)]],edge,Sword,.013,root,2)
# Main basalt boulder, ash ring, coals and broken slabs.
ground=cube('Sanctuary floor | charred basalt',(0,0,-.20),(30,30,.32),floor,Set,.04)
rock=ico('The stone | irregular monolithic basalt',(0,0,.38),(1.12,.89,.65),rockmat,Set,3,.21,427)
# Reduce top roundness using cap deformation, making a believable sword seat.
for v in rock.data.vertices:
 if v.co.z>.41:v.co.z=.41+.35*(v.co.z-.41)
# Base outcrops and individual incandescent coals with black flecks.
for i in range(22):
 a=2*pi*i/22+random.uniform(-.14,.14);rr=random.uniform(.78,1.58);z=random.uniform(.03,.13)
 o=ico('Basalt rubble %02d'%i,(rr*cos(a),rr*sin(a),z),(random.uniform(.14,.31),random.uniform(.14,.31),random.uniform(.10,.25)),rockmat,Set,2,.27,700+i);o.rotation_euler=(random.random(),random.random(),random.random()*6)
for i in range(34):
 a=random.uniform(0,2*pi);rr=random.uniform(.89,1.55);z=random.uniform(.018,.07)
 o=ico('Glowing cinder %02d'%i,(rr*cos(a),rr*sin(a),z),(random.uniform(.027,.085),random.uniform(.024,.065),random.uniform(.018,.053)),hot,Set,1,.22,901+i)
# Fractures glowing between dark broken floor slabs.
paths=[]
for i in range(13):
 a=2*pi*i/13+random.uniform(-.2,.2);rr=random.uniform(.73,.97);pp=[]
 for j in range(7):
  r=rr+.12*j;ang=a+random.uniform(-.085,.085);pp.append((r*cos(ang),r*sin(ang),.004+.003*sin(j)))
 paths.append(pp)
curve('Ember fissures | glowing jagged cracks',paths,hot,Set,.009,bevel=1)
# Low circular ruined platform ring, not an overt sci-fi set.
for i in range(18):
 a=2*pi*i/18;r=2.4;loc=(r*cos(a),r*sin(a),-.01);o=cube('Ancient floor block %02d'%i,loc,(.74,.36,random.uniform(.10,.16)),darkstone,Set,.035);o.rotation_euler.z=a+pi/2+random.uniform(-.035,.035)
# Broken Gothic sanctuary columns and distant low wall in silhouette.
for k,(x,y,h) in enumerate([(-3.7,3.5,5.5),(2.8,3.7,5.2),(-5.0,6.5,6.2),(4.4,6.7,6.4),(-.7,7.5,5.8)]):
 for z,r,d in [(.18,.57,.36),(.44,.45,.19),(h/2,.29,h-.8),(h-.26,.42,.23),(h-.09,.49,.25)]:
  ob=cyl('Ruined column %02d'%k,(x,y,z),r,d,darkstone,Set,12,.035)
 if k in (0,1):
  for j in range(3):
   ob=ico('Fallen masonry',(x+.35*j,y-.5-.2*j,.19),(.42,.27,.26),darkstone,Set,2,.3,200+j+k)
# Actual Mantaflow inflow meshes around the stone, smoke and fuel.
emitters=[]
for i,(a,r,rad) in enumerate([(0,1.04,.31),(.8,1.08,.25),(1.75,1.02,.30),(2.75,1.05,.30),(3.55,1.06,.27),(4.43,1.09,.31),(5.35,1.02,.27)]):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,radius=1,location=(r*cos(a),r*sin(a),.24))
 o=link(bpy.context.object,Fire);o.name='Fuel & Smoke inflow %02d'%(i+1);o.scale=(rad,rad,.16);bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 m=o.modifiers.new('Fire + Smoke | Mantaflow inflow','FLUID');m.fluid_type='FLOW';fs=m.flow_settings;fs.flow_type='BOTH';fs.flow_behavior='INFLOW';fs.surface_distance=1.25;fs.fuel_amount=.85+random.random()*.22;fs.density=.22;fs.temperature=1.65;fs.use_initial_velocity=True;fs.velocity_coord=(.08*cos(a),.08*sin(a),.50);fs.velocity_random=.1
 # Growth over time; maintain sustained flames, no hard resets.
 for frame,fuel in [(1,.25),(20,.65),(39,1.0),(75,.95),(120,1.10),(180,.96)]:fs.fuel_amount=fuel*(.85+.20*sin(i*1.61)**2);fs.keyframe_insert('fuel_amount',frame=frame)
 o.display_type='WIRE';o.hide_render=True;emitters.append(o)
# Stone as a smoke collider, keep the flow around it.
m=rock.modifiers.new('Basalt | smoke collision effector','FLUID');m.fluid_type='EFFECTOR';m.effector_settings.surface_distance=.001
domain=cube('FIRE DOMAIN | Mantaflow adaptive gas simulation',(0,0,2.38),(4.65,4.65,4.76),None,Fire,0)
mod=domain.modifiers.new('Mantaflow gas | real fire, smoke and vorticity','FLUID');mod.fluid_type='DOMAIN';d=mod.domain_settings;d.domain_type='GAS';d.resolution_max=80;d.use_adaptive_domain=True;d.adapt_margin=5;d.adapt_threshold=.015;d.use_noise=True;d.noise_scale=2;d.noise_strength=.95;d.noise_pos_scale=1.8;d.noise_time_anim=.12;d.cache_type='ALL';d.cache_frame_start=1;d.cache_frame_end=180;d.cache_directory='//fire_cache';d.cache_data_format='OPENVDB';d.cache_noise_format='OPENVDB';d.cache_resumable=False;d.openvdb_cache_compress_type='BLOSC';d.openvdb_data_depth='16'
d.vorticity=.24;d.flame_vorticity=1.05;d.burning_rate=.53;d.flame_smoke=.72;d.flame_ignition=.95;d.flame_max_temp=2.45;d.flame_smoke_color=(.11,.10,.09);d.alpha=-.001;d.beta=1.50;d.use_dissolve_smoke=True;d.dissolve_speed=39;d.use_dissolve_smoke_log=True
d.use_collision_border_top=False;d.use_collision_border_bottom=True;d.time_scale=1
# Shader samples the actual VDB density and flame fields.
vol=bpy.data.materials.new('FIRE | physical density and incandescence from simulated flame field');vol.use_nodes=True;n=vol.node_tree.nodes;l=vol.node_tree.links;n.clear();info=n.new('ShaderNodeVolumeInfo');pv=n.new('ShaderNodeVolumePrincipled');out=n.new('ShaderNodeOutputMaterial')
pv.inputs['Color'].default_value=(.13,.115,.10,1);pv.inputs['Density Attribute'].default_value='';pv.inputs['Temperature Attribute'].default_value='';pv.inputs['Anisotropy'].default_value=.21
den=n.new('ShaderNodeMath');den.operation='MULTIPLY';den.inputs[1].default_value=1.22;l.new(info.outputs['Density'],den.inputs[0]);l.new(den.outputs[0],pv.inputs['Density'])
ramp=n.new('ShaderNodeValToRGB');ramp.label='Fire temperature palette';cr=ramp.color_ramp;cr.elements[0].position=0;cr.elements[0].color=(.10,.004,.001,1);cr.elements[1].position=1;cr.elements[1].color=(1.0,.85,.46,1)
for pos,col in [(.075,(.69,.025,.001,1)),(.24,(1,.15,.006,1)),(.55,(1,.36,.027,1)),(.80,(1,.63,.15,1))]:cr.elements.new(pos).color=col
l.new(info.outputs['Flame'],ramp.inputs[0]);l.new(ramp.outputs[0],pv.inputs['Emission Color'])
strength=n.new('ShaderNodeMath');strength.operation='MULTIPLY';strength.inputs[1].default_value=13.5;l.new(info.outputs['Flame'],strength.inputs[0]);l.new(strength.outputs[0],pv.inputs['Emission Strength']);l.new(pv.outputs[0],out.inputs['Volume']);domain.data.materials.append(vol);domain.display_type='WIRE'
# Flying sparks: emissive tapered micro-streaks, actual keyframed geometry with turbulence.
# Shared mesh per particle, each follows unique seeded ballistic drift. Loops start off-scale.
sparkbase=ico('Spark master',(0,0,-20),(.018,.018,.067),hot2,Sparks,1,.08,57);sparkmesh=sparkbase.data;bpy.data.objects.remove(sparkbase,do_unlink=True)
for i in range(105):
 o=bpy.data.objects.new('Airborne ember %03d'%i,sparkmesh);Sparks.objects.link(o);a=random.uniform(0,2*pi);rr=random.uniform(.70,1.5);life=random.randint(28,56);start=random.randint(-45,160);size=random.uniform(.20,1.2)
 for cyc in range(3):
  f=start+cyc*life
  if f>180 or f+life<1:continue
  x=rr*cos(a);y=rr*sin(a);dx=random.uniform(-.60,.60);dy=random.uniform(-.65,.65);rise=random.uniform(1.0,3.8)
  for tt,ss in [(0,0),(.14,size),(.45,size*.82),(.87,size*.36),(1,0)]:
   fr=f+max(0,round(tt*life));o.location=(x+tt*dx+.13*sin(tt*7+a),y+tt*dy,.22+rise*tt);o.scale=(ss,ss,ss*(.75+.75*tt));o.rotation_euler=(radians(-9)*dx, radians(18)*dy,a);o.keyframe_insert('location',frame=fr);o.keyframe_insert('scale',frame=fr);o.keyframe_insert('rotation_euler',frame=fr)
# Lights: high drama, cool edge and warm practical fire illumination.
def area(name,loc,target,energy,color,size,size_y=None):
 d=bpy.data.lights.new(name,'AREA');d.energy=energy;d.color=color;d.shape='RECTANGLE' if size_y else 'DISK';d.size=size
 if size_y:d.size_y=size_y
 o=bpy.data.objects.new(name,d);Light.objects.link(o);o.location=loc;o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler();return o
def point(name,loc,energy,color,r=.55):
 d=bpy.data.lights.new(name,'POINT');d.energy=energy;d.color=color;d.shadow_soft_size=r;o=bpy.data.objects.new(name,d);Light.objects.link(o);o.location=loc;return o
world=bpy.data.worlds.new('Night | ash blue ambient');world.use_nodes=True;world.node_tree.nodes['Background'].inputs[0].default_value=(.018,.029,.050,1);world.node_tree.nodes['Background'].inputs[1].default_value=.27;s.world=world
area('Moonlit edge | cold steel strip',(-3.0,-2.1,5.5),(0,0,2.4),1150,(.37,.57,1),2.2,4.0)
area('Rear sanctuary | pale rim',(2.8,3.6,5.6),(0,0,2.3),1700,(.37,.48,1),3.0,4.6)
area('Amber sword highlight | side softbox',(3.4,-2.0,3.9),(0,0,2.2),570,(1,.61,.25),1.25,3.2)
area('Deep blue ruined walls',(-3.5,5.0,6.6),(0,5,1.5),520,(.20,.32,.56),4.6)
for j,(x,y,z,e) in enumerate([(-1,-.5,.6,120),(.7,-.85,.45,155),(.8,.65,.8,150),(-.65,.85,.6,110)]):
 o=point('Firelight %02d | flickering orange'%j,(x,y,z),e,(1,.19,.035),.42)
 for fr in range(1,181,5):
  o.data.energy=e*(.73+.27*sin(fr*.42+j)+random.uniform(.0,.25));o.data.keyframe_insert('energy',frame=fr)
# Camera: continuous deliberate orbit, sword and base remain within view.
cd=bpy.data.cameras.new('Cinematic portrait lens');cam=bpy.data.objects.new('Camera | continuous slow orbit',cd);Light.objects.link(cam);s.camera=cam;cd.lens=52;cd.sensor_width=36
for f,loc,tar,lens in [(1,(2.6,-10.9,4.65),(0,0,1.88),51),(60,(1.75,-10.4,4.3),(-.05,0,1.89),51),(120,(.77,-10.15,4.15),(-.08,0,1.9),52),(180,(-.35,-10.35,4.0),(-.1,0,1.9),52)]:
 cam.location=loc;cam.rotation_euler=(Vector(tar)-cam.location).to_track_quat('-Z','Y').to_euler();cd.lens=lens;cam.keyframe_insert('location',frame=f);cam.keyframe_insert('rotation_euler',frame=f);cd.keyframe_insert('lens',frame=f)
# Cinematic optical glow only around high emissive flame and sparks.
s.use_nodes=True;n=s.node_tree.nodes;l=s.node_tree.links;n.clear();rl=n.new('CompositorNodeRLayers');gl=n.new('CompositorNodeGlare');gl.glare_type='FOG_GLOW';gl.quality='HIGH';gl.threshold=1.8;gl.mix=-.33;gl.size=8;out=n.new('CompositorNodeComposite');l.new(rl.outputs['Image'],gl.inputs[0]);l.new(gl.outputs[0],out.inputs[0])
for name,f in [('IGNITION',1),('RISING FLAMES',20),('BLAZE',60)]:s.timeline_markers.new(name,frame=f)
s['assignment']='Flame simulation: true Mantaflow fire and smoke, animated fuel, gas domain, smoke collider, emissive particles, flickering lights and camera orbit.'
# Cache path is relative to .blend. Bake 1–72 for proof, extend to 180 after approval.
bpy.ops.object.select_all(action='DESELECT');domain.select_set(True);bpy.context.view_layer.objects.active=domain;s.frame_set(1);bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(P/'Inferno.blend'),compress=True)
print('SAVED_PREBAKE',flush=True)
bpy.ops.fluid.bake_all()
print('BAKE_DONE',d.has_cache_baked_data,d.has_cache_baked_noise,flush=True)
s.frame_set(63);bpy.ops.wm.save_as_mainfile(filepath=str(P/'Inferno.blend'),compress=True)
print('SAVED_BAKED',flush=True)
print('REFINED_BAKE_READY',flush=True)
