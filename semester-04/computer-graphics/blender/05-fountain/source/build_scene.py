"""AQUA / AUREOLE: monumental brass-ring fountain with native liquid veil."""
import bpy,math,random,shutil,bmesh
from pathlib import Path
from mathutils import Vector
from math import sin,cos,sqrt,pi
R=Path(__file__).resolve().parent;P=R/'package';P.mkdir(exist_ok=True);(R/'final-package').mkdir(exist_ok=True)
random.seed(505870)
bpy.ops.wm.read_factory_settings(use_empty=True);s=bpy.context.scene;s.name='AQUA | Aureole architectural water sculpture'
s.render.engine='CYCLES';s.cycles.device='CPU';s.cycles.samples=80;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.04
s.cycles.max_bounces=9;s.cycles.diffuse_bounces=3;s.cycles.glossy_bounces=4;s.cycles.transmission_bounces=7;s.cycles.transparent_max_bounces=8
s.render.resolution_x=1440;s.render.resolution_y=810;s.render.resolution_percentage=100;s.render.fps=30;s.frame_start=1;s.frame_end=212
s.render.image_settings.file_format='PNG';s.render.use_persistent_data=True
s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast';s.view_settings.exposure=.05
def coll(name):
 c=bpy.data.collections.new(name);s.collection.children.link(c);return c
ART=coll('01 | Monumental sculptural brass ring');ATR=coll('02 | Luxury stone atrium');PHYS=coll('03 | Mantaflow physics: twenty-one falling strands');LGT=coll('04 | Architectural studio lights and camera');DET=coll('05 | Basin, spotlights and crafted detail')
def link(ob,c):
 for old in list(ob.users_collection):old.objects.unlink(ob)
 c.objects.link(ob);return ob
def mat(name,base,metal=0,rough=.45):
 m=bpy.data.materials.new(name);m.use_nodes=True;p=m.node_tree.nodes['Principled BSDF'];p.inputs['Base Color'].default_value=(*base,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough;return m
def stone(name,c1,c2,nscale,rough=.4,bump=.012,vein=False):
 m=mat(name,c1,0,rough);n=m.node_tree.nodes;l=m.node_tree.links;p=n['Principled BSDF'];tc=n.new('ShaderNodeTexCoord');no=n.new('ShaderNodeTexNoise');no.inputs['Scale'].default_value=nscale;no.inputs['Detail'].default_value=4;no.inputs['Roughness'].default_value=.65;l.new(tc.outputs['Object'],no.inputs['Vector'])
 r=n.new('ShaderNodeValToRGB');r.color_ramp.elements[0].position=.15;r.color_ramp.elements[0].color=(*c1,1);r.color_ramp.elements[1].position=.85;r.color_ramp.elements[1].color=(*c2,1);l.new(no.outputs['Fac'],r.inputs[0])
 if vein:
  vm=n.new('ShaderNodeVectorMath');vm.operation='MULTIPLY';l.new(tc.outputs['Object'],vm.inputs[0]);vm.inputs[1].default_value=(1.7,1.7,.38)
  wa=n.new('ShaderNodeTexWave');wa.wave_type='BANDS';wa.bands_direction='X';wa.inputs['Scale'].default_value=2.6;wa.inputs['Distortion'].default_value=8.8;wa.inputs['Detail'].default_value=4;l.new(vm.outputs[0],wa.inputs['Vector'])
  vr=n.new('ShaderNodeValToRGB');vr.color_ramp.elements[0].position=.05;vr.color_ramp.elements[0].color=(.32,.29,.24,1);vr.color_ramp.elements[1].position=.14;vr.color_ramp.elements[1].color=(.89,.85,.76,1);l.new(wa.outputs['Color'],vr.inputs[0]);mix=n.new('ShaderNodeMixRGB');mix.blend_type='MULTIPLY';mix.inputs[0].default_value=.32;l.new(r.outputs[0],mix.inputs[1]);l.new(vr.outputs[0],mix.inputs[2]);l.new(mix.outputs[0],p.inputs['Base Color'])
 else:l.new(r.outputs[0],p.inputs['Base Color'])
 f=n.new('ShaderNodeTexNoise');f.inputs['Scale'].default_value=75;f.inputs['Detail'].default_value=2.8;l.new(tc.outputs['Object'],f.inputs['Vector']);b=n.new('ShaderNodeBump');b.inputs['Strength'].default_value=.22;b.inputs['Distance'].default_value=bump;l.new(f.outputs['Fac'],b.inputs['Height']);l.new(b.outputs[0],p.inputs['Normal'])
 return m
gold=mat('AUREOLE | satin champagne gold, finely brushed',(.78,.48,.134),.94,.235);p=gold.node_tree.nodes['Principled BSDF']
n=gold.node_tree.nodes;l=gold.node_tree.links;tc=n.new('ShaderNodeTexCoord');vm=n.new('ShaderNodeVectorMath');vm.operation='MULTIPLY';l.new(tc.outputs['Generated'],vm.inputs[0]);vm.inputs[1].default_value=(5,92,5);no=n.new('ShaderNodeTexNoise');no.inputs['Scale'].default_value=58;no.inputs['Detail'].default_value=2;l.new(vm.outputs[0],no.inputs['Vector']);b=n.new('ShaderNodeBump');b.inputs['Strength'].default_value=.08;b.inputs['Distance'].default_value=.0018;l.new(no.outputs[0],b.inputs['Height']);l.new(b.outputs[0],p.inputs['Normal'])
brightgold=mat('Polished brass rim | warm gold',(.82,.49,.127),.97,.19)
darkgold=mat('Antique blackened champagne bronze',(.23,.115,.033),.86,.29)
black=mat('Black bronze framing',(.014,.019,.021),.72,.25)
basalt=stone('Black granite | polished dark stone',(.009,.013,.015),(.039,.050,.052),9.0,.24,.008)
tile=stone('Warm ivory marble floor | large-format',(.30,.255,.19),(.59,.54,.44),3.5,.31,.014,True)
trav=stone('Cream travertine architectural wall',(.25,.211,.164),(.49,.446,.36),4.2,.47,.02,True)
darkwall=stone('Dark architectural grey stone',(.026,.031,.032),(.078,.084,.08),4,.42,.015)
goldmullion=mat('Dark champagne mullions',(.16,.095,.035),.80,.27)
pebble=stone('Black river stone | wet basin',(.011,.017,.019),(.052,.058,.053),8,.25,.011)
glass=mat('Atrium glass | smoked showroom glazing',(.24,.28,.27),.02,.12);gp=glass.node_tree.nodes['Principled BSDF'];gp.inputs['Transmission Weight'].default_value=.75;gp.inputs['IOR'].default_value=1.45
def emit(name,c,e):
 m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;l=m.node_tree.links;n.clear();p=n.new('ShaderNodeEmission');p.inputs[0].default_value=(*c,1);p.inputs[1].default_value=e;l.new(p.outputs[0],n.new('ShaderNodeOutputMaterial').inputs[0]);return m
led=emit('Warm concealed luminaire | 3000K',(1,.65,.30),3.4)
lightwhite=emit('Warm gallery downlight',(1,.82,.58),3.1)
# Water physically refractive, slightly aerated thin strands, no opaque foam.
water=mat('WATER | clear falling liquid, physical refraction',(.96,.99,1),0,.054);n=water.node_tree.nodes;l=water.node_tree.links;p=n['Principled BSDF'];p.inputs['IOR'].default_value=1.333;p.inputs['Transmission Weight'].default_value=.98
geo=n.new('ShaderNodeNewGeometry');vm=n.new('ShaderNodeVectorMath');vm.operation='MULTIPLY';l.new(geo.outputs['Position'],vm.inputs[0]);vm.inputs[1].default_value=(4.4,4.4,.82)
no=n.new('ShaderNodeTexNoise');no.inputs['Scale'].default_value=45;no.inputs['Detail'].default_value=2.5;l.new(vm.outputs[0],no.inputs['Vector']);b=n.new('ShaderNodeBump');b.inputs['Strength'].default_value=.20;b.inputs['Distance'].default_value=.004;l.new(no.outputs[0],b.inputs['Height']);l.new(b.outputs[0],p.inputs['Normal'])
ab=n.new('ShaderNodeVolumeAbsorption');ab.inputs['Color'].default_value=(.65,.85,.94,1);ab.inputs['Density'].default_value=.045;l.new(ab.outputs[0],n['Material Output'].inputs['Volume'])
def mesh_obj(name,v,f,m,c,smooth=False):
 me=bpy.data.meshes.new(name);me.from_pydata(v,[],f);me.update();ob=bpy.data.objects.new(name,me);c.objects.link(ob)
 if m:me.materials.append(m)
 # closed custom solids need consistent outward normals
 bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(me);bm.free()
 if smooth:
  for p in me.polygons:p.use_smooth=True
 return ob
def cube(n,loc,dim,m,c,bev=.018):
 bpy.ops.mesh.primitive_cube_add(size=2,location=loc);o=link(bpy.context.object,c);o.name=n;o.dimensions=dim;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 if m:o.data.materials.append(m)
 if bev:
  mod=o.modifiers.new('Precision eased edges','BEVEL');mod.width=bev;mod.segments=3;o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
 return o
def cyl(name,loc,r,dep,mat,c,scale=(1,1,1),bev=.01,segments=96):
 bpy.ops.mesh.primitive_cylinder_add(vertices=segments,radius=r,depth=dep,location=loc);o=link(bpy.context.object,c);o.name=name;o.scale=scale;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 if mat:o.data.materials.append(mat)
 if bev:
  b=o.modifiers.new('Bevel precision profile','BEVEL');b.width=bev;b.segments=3;o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
 for p in o.data.polygons:p.use_smooth=True
 return o
# Reference form: broad, upright annulus, solid machined metal, subtle rounded edge bevels.
zc=1.83;ri=1.175;ro=1.480;depth=.385;be=.037;seg=192
# Profile ordered through radial/axial cross-section: front face, outer rounded edge, back, inner.
profile=[(ri+be,-depth/2),(ro-be,-depth/2),(ro-.010,-depth/2+.012),(ro,-depth/2+be),(ro,depth/2-be),(ro-.010,depth/2-.012),(ro-be,depth/2),(ri+be,depth/2),(ri+.010,depth/2-.012),(ri,depth/2-be),(ri,-depth/2+be),(ri+.010,-depth/2+.012)]
v=[];f=[];K=len(profile)
for i in range(seg):
 a=2*pi*i/seg
 for r,y in profile:v.append((r*cos(a),y,zc+r*sin(a)))
for i in range(seg):
 for j in range(K):
  a=i*K+j;b=((i+1)%seg)*K+j;c=((i+1)%seg)*K+(j+1)%K;dd=i*K+(j+1)%K;f.append((a,b,c,dd))
ring=mesh_obj('AUREOLE | continuous sculptural gold annulus',v,f,gold,ART,True)
ring.data.materials.append(brightgold)
for j,p in enumerate(ring.data.polygons):
 if j%K in (1,2,4,5,7,8,10,11):p.material_index=1
# Ring face is flat and elegant, cross-section edges softly eased.
ring.modifiers.new('Smooth machined surface normals','WEIGHTED_NORMAL')
# Rounded rectangular pool, intentionally not round, with bevelled granite rim.
def rounded_rect(w,d,r,N=24):
 pts=[]
 for i,(cx,cy,a) in enumerate(((w/2-r,d/2-r,0),(-w/2+r,d/2-r,pi/2),(-w/2+r,-d/2+r,pi),(w/2-r,-d/2+r,3*pi/2))):
  for j in range(N):
   ang=a+j*(pi/2)/N;pts.append((cx+r*cos(ang),cy+r*sin(ang)))
 return pts
def rounded_solid(name,w,d,r,z0,z1,m,c):
 ps=rounded_rect(w,d,r);N=len(ps);vv=[(x,y,z) for z in (z0,z1) for x,y in ps];ff=[tuple(range(N-1,-1,-1)),tuple(range(N,2*N))]
 for i in range(N):ff.append((i,(i+1)%N,(i+1)%N+N,i+N))
 ob=mesh_obj(name,vv,ff,m,c,False);b=ob.modifiers.new('Eased stone profile','BEVEL');b.width=.024;b.segments=3;ob.modifiers.new('Weighted stone normals','WEIGHTED_NORMAL');return ob
def rounded_wall(name,w,d,r,wi,di,ri,z0,z1,m,c):
 O=rounded_rect(w,d,r);I=rounded_rect(wi,di,ri);N=len(O);vv=[(x,y,z) for z,points in [(z0,O),(z0,I),(z1,O),(z1,I)] for x,y in points];ff=[]
 for i in range(N):
  j=(i+1)%N;ff.extend([(i,j,j+2*N,i+2*N),(i+2*N,j+2*N,j+3*N,i+3*N),(i+N,i+3*N,j+3*N,j+N),(i,j,i+N,j+N)])
 ob=mesh_obj(name,vv,ff,m,c,False);b=ob.modifiers.new('Edge polish','BEVEL');b.width=.021;b.segments=3;ob.modifiers.new('Weighted normal','WEIGHTED_NORMAL');return ob
rounded_solid('Black granite foundation | rectangular with curved corners',4.34,2.70,.46,-.07,.125,basalt,DET)
rounded_wall('Raised black granite coping',4.34,2.70,.46,4.06,2.42,.36,.125,.278,basalt,DET)
rounded_solid('Dark submerged reflecting basin floor',4.07,2.43,.36,.125,.148,pebble,DET)
# Lower broad elliptical gold plinth. Physical ring is supported at z .35.
cyl('Black plinth under ring',(0,0,.192),1.38,.12,basalt,ART,scale=(1.08,.51,1),bev=.020)
cyl('Warm sculptural brass plinth',(0,0,.287),1.39,.15,gold,ART,scale=(1.075,.50,1),bev=.028)
cyl('Polished upper gold catch deck',(0,0,.365),1.38,.040,brightgold,ART,scale=(1.075,.50,1),bev=.012)
# Recessed round warm fixtures around the plinth and black basin.
for i in range(13):
 a=2*pi*i/13+.08;x=1.35*cos(a);y=.62*sin(a)
 cyl('Bronze downlight bezel %02d'%i,(x,y,.393),.047,.018,darkgold,DET,bev=.004,segments=32)
 cyl('Recessed warm light lens %02d'%i,(x,y,.404),.033,.009,led,DET,bev=.002,segments=32)
# A highly detailed calm reflecting waterline below the sculpture at z=.228.
# Its concentric ripples are a procedural secondary surface; the water curtain itself is FLIP.
poolmat=mat('BASIN WATER | refractive surface',(.92,.97,1),0,.045)
pp=poolmat.node_tree.nodes['Principled BSDF'];pp.inputs['IOR'].default_value=1.333;pp.inputs['Transmission Weight'].default_value=1
# mesh as radial rings inside rounded rectangle; avoid solid plinth's interior surface visually.
N=128;M=42;outline=rounded_rect(4.055,2.415,.35,32);vv=[];ff=[]
for j in range(M):
 r=(j+1)/M
 for x,y in outline:vv.append((r*x,r*y,.228))
for j in range(M-1):
 for i in range(N):
  a=j*N+i;b=j*N+(i+1)%N;ff.append((a,b,b+N,a+N))
ff.append(tuple(range(N-1,-1,-1)))
pool=mesh_obj('Reflecting basin waterline | fine animated waves',vv,ff,poolmat,DET,True)
ng=bpy.data.node_groups.new('AQUA | damped ripples around gold sculpture','GeometryNodeTree');ng.interface.new_socket(name='Geometry',in_out='INPUT',socket_type='NodeSocketGeometry');ng.interface.new_socket(name='Geometry',in_out='OUTPUT',socket_type='NodeSocketGeometry')
gn=ng.nodes;gl=ng.links;gi=gn.new('NodeGroupInput');go=gn.new('NodeGroupOutput')
def put(q,i,v):
 if hasattr(v,'is_output'):gl.new(v,q.inputs[i])
 else:q.inputs[i].default_value=v
def mathn(op,a,b=0):
 q=gn.new('ShaderNodeMath');q.operation=op;put(q,0,a);put(q,1,b);return q.outputs[0]
pos=gn.new('GeometryNodeInputPosition').outputs['Position'];tm=gn.new('GeometryNodeInputSceneTime').outputs['Seconds']
# Water motion around elliptical lower deck, two superimposed subtle traveling rings.
vm=gn.new('ShaderNodeVectorMath');vm.operation='MULTIPLY';gl.new(pos,vm.inputs[0]);vm.inputs[1].default_value=(.72,1.54,0)
ln=gn.new('ShaderNodeVectorMath');ln.operation='LENGTH';gl.new(vm.outputs[0],ln.inputs[0]);rad=ln.outputs['Value']
wave=mathn('SINE',mathn('SUBTRACT',mathn('MULTIPLY',rad,42),mathn('MULTIPLY',tm,17)))
wave2=mathn('SINE',mathn('SUBTRACT',mathn('MULTIPLY',rad,25),mathn('MULTIPLY',tm,11)))
height=mathn('ADD',mathn('MULTIPLY',wave,.0045),mathn('MULTIPLY',wave2,.0027));co=gn.new('ShaderNodeCombineXYZ');gl.new(height,co.inputs['Z']);sp=gn.new('GeometryNodeSetPosition');gl.new(gi.outputs['Geometry'],sp.inputs['Geometry']);gl.new(co.outputs[0],sp.inputs['Offset']);gl.new(sp.outputs['Geometry'],go.inputs['Geometry'])
mod=pool.modifiers.new('Animated radial water ripples','NODES');mod.node_group=ng
mo=pool.modifiers.new('Physical waterline thickness','SOLIDIFY');mo.thickness=.044
# Atrium, full-height warm gallery storefront with stone columns and black frames.
cube('Atrium structural floor',(0,0,-.25),(26,26,.30),darkwall,ATR,.025)
for ix in range(-6,7):
 for iy in range(-5,7):
  x=ix*1.65;y=iy*1.72
  if abs(x)<2.11 and abs(y)<1.35:continue
  cube('Polished ivory marble slab',(x,y,-.095),(1.625,1.695,.15),tile,ATR,.009)
# Plinth below elevated showroom glazing; real architectural recess depth and interiors.
cube('Rear gallery raised stone threshold',(0,3.35,.10),(13.1,1.05,.22),trav,ATR,.022)
cube('Rear gallery upper dark lintel',(0,3.45,4.20),(13.1,.70,.42),darkwall,ATR,.025)
cube('Atrium upper cream stone spandrel',(0,3.55,4.76),(13.1,.48,.75),trav,ATR,.028)
cube('Gallery interior back wall',(0,5.04,2.15),(13.2,.25,4.34),darkwall,ATR,.022)
cube('Gallery dark interior ceiling',(0,4.26,4.02),(13.1,2.0,.15),darkwall,ATR,.022)
for i,x in enumerate((-5.45,-3.65,-1.84,0,1.84,3.65,5.45)):
 cube('Tall travertine gallery pier %02d'%i,(x,3.32,2.12),(.25,.55,4.23),trav,ATR,.027)
 cube('Pier recessed dark metal trim',(x+.13,3.00,2.02),(.045,.10,3.72),black,ATR,.006)
for i,x in enumerate((-4.55,-2.75,-.92,.92,2.75,4.55)):
 cube('Dark bronze showroom glass frame %02d'%i,(x,3.08,2.08),(1.52,.12,3.63),black,ATR,.008)
 # Carve visual frame with reflective smoked glass slightly in front.
 cube('Tall smoked gallery glazing %02d'%i,(x,3.003,2.08),(1.42,.035,3.46),glass,ATR,.008)
 for dx in (-.71,.71):cube('Vertical bronze glazing jamb',(x+dx,2.973,2.08),(.055,.09,3.49),goldmullion,ATR,.007)
 for zz in (.38,3.78):cube('Horizontal bronze glazing rail',(x,2.973,zz),(1.48,.09,.065),goldmullion,ATR,.007)
 # Warm panel behind glass and discreet shelf forms; visually reads luxurious interiors.
 cube('Warm-lit recessed display interior panel',(x,4.85,2.17),(1.53,.13,3.64),trav,ATR,.014)
 cube('Gallery interior display pedestal',(x,4.29,.56),(1.21,.66,1.14),darkwall,ATR,.024)
 cube('Brass gallery ceiling strip',(x,4.16,3.89),(1.32,.055,.031),lightwhite,ATR,.006)
# Golden vertical inset trim and high-end soffit / cove.
cube('Atrium black bronze continuous ceiling fascia',(0,3.05,4.38),(13.1,.12,.13),black,ATR,.018)
cube('Atrium gallery concealed warm ceiling cove',(0,2.98,4.34),(12.8,.044,.028),led,ATR,.008)
# Side walls with broad stone bays and dark inset feature.
cube('Left monumental stone atrium flank',(-6.12,-.3,2.44),(.42,6.7,4.92),trav,ATR,.033)
cube('Right monumental stone atrium flank',(6.12,-.3,2.44),(.42,6.7,4.92),trav,ATR,.033)
for x in (-5.89,5.89):
 for y in (-2.6,-.9,.8,2.5):
  cube('Tall flank recessed vertical black bronze joint',(x,y,2.28),(.025,.036,4.56),black,ATR,.004)
# Tall dark upper ceiling to prevent empty background; subtly reflective, warm lights.
cube('Atrium ceiling slab',(0,0,5.35),(13,8,.25),darkwall,ATR,.028)
for x in (-4.55,-1.60,1.60,4.55):
 cube('Ceiling warm linear architectural light',(x,0,5.20),(.046,4.9,.025),lightwhite,ATR,.005)
# Native ring collision exactly matches sculptural curved profile; hidden proxy.
collider=bpy.data.objects.new('RING COLLISION | watertight sculptural annulus',ring.data.copy());PHYS.objects.link(collider);collider.hide_render=True;collider.display_type='WIRE'
cm=collider.modifiers.new('Native solid Mantaflow effector','FLUID');cm.fluid_type='EFFECTOR';cm.effector_settings.surface_distance=.001
def flow(name,ob,behavior,vel=None,sd=.14):
 ob.name=name;ob.hide_render=True;ob.display_type='WIRE';m=ob.modifiers.new('Native liquid '+behavior,'FLUID');m.fluid_type='FLOW';f=m.flow_settings;f.flow_type='LIQUID';f.flow_behavior=behavior;f.surface_distance=sd;f.use_initial_velocity=vel is not None
 if vel:f.velocity_coord=vel;f.subframes=3
 return ob
# 21 separate fine vertical emitters from the curved inside rim of the upright ring.
xs=[i*.098 for i in range(-10,11)]
for i,x in enumerate(xs):
 ztop=zc+sqrt(ri*ri-x*x);z=ztop-.062
 ob=cube('Hidden water nozzle', (x,0,z),(.032,.032,.060),None,PHYS,0)
 flow('WATER VEIL %02d | continuous thin falling strand'%(i+1),ob,'INFLOW',(0,0,-.48-.015*cos(i)),.13)
 # Actual tiny inside-rim nozzle machining detail, hidden behind front face.
 cyl('Inside gold water outlet %02d'%i,(x,0,ztop-.016),.018,.023,darkgold,DET,bev=.003,segments=24)
# Curved submerged collector: liquid recirculates at the inside lower rim.
# A thin closed volume follows the exact lower arc, keeping the flow localized.
vv=[];ff=[];NN=72
for j in range(NN+1):
 x=-1.09+2.18*j/NN;z=zc-sqrt(ri*ri-x*x)
 vv.extend([(x,-.18,z-.013),(x,.18,z-.013),(x,-.18,z+.105),(x,.18,z+.105)])
for j in range(NN):
 a=j*4;b=(j+1)*4;ff.extend([(a,a+1,b+1,b),(a+2,b+2,b+3,a+3),(a,b,b+2,a+2),(a+1,a+3,b+3,b+1)])
ff.extend([(0,2,3,1),(NN*4,NN*4+1,NN*4+3,NN*4+2)])
collector=mesh_obj('Curved lower inner-rim return',vv,ff,None,PHYS)
flow('RECIRCULATION | lower brass catch-channel outflow',collector,'OUTFLOW',None,.10)
# Native Mantaflow domain hugs the narrow plane of the sculpture for efficient high resolution.
dobj=cube('LIQUID DOMAIN | 21 native falling water strands',(0,0,1.79),(3.24,.86,3.40),None,PHYS,0)
m=dobj.modifiers.new('Mantaflow LIQUID | physical FLIP jet mesh','FLUID');m.fluid_type='DOMAIN';d=m.domain_settings;d.domain_type='LIQUID';d.resolution_max=128;d.simulation_method='FLIP';d.flip_ratio=.96;d.particle_number=3;d.particle_min=8;d.particle_max=16;d.particle_radius=1.0;d.use_mesh=True;d.mesh_scale=3;d.mesh_particle_radius=.84;d.mesh_smoothen_pos=1;d.mesh_smoothen_neg=1
d.cache_type='ALL';d.cache_frame_start=1;d.cache_frame_end=212;d.cache_directory='//liquid_cache';d.cache_data_format='OPENVDB';d.cache_mesh_format='BOBJECT';d.cache_resumable=False;d.openvdb_cache_compress_type='BLOSC';d.openvdb_data_depth='16'
d.time_scale=1;d.use_adaptive_timesteps=True;d.timesteps_min=1;d.timesteps_max=5;d.cfl_condition=1.8;dobj.data.materials.append(water);dobj.display_type='WIRE'
# Cinematic architectural lighting, controlled gold reflections and silver water.
def area(name,loc,target,energy,color,size,size_y=None):
 d=bpy.data.lights.new(name,'AREA');d.energy=energy;d.color=color;d.shape='RECTANGLE' if size_y else 'DISK';d.size=size
 if size_y:d.size_y=size_y
 o=bpy.data.objects.new(name,d);LGT.objects.link(o);o.location=loc;o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler();return o
world=bpy.data.worlds.new('Luxury atrium | restrained neutral ambience');world.use_nodes=True;world.node_tree.nodes['Background'].inputs[0].default_value=(.16,.17,.18,1);world.node_tree.nodes['Background'].inputs[1].default_value=.20;s.world=world
area('Gold face | broad warm key',(-4.7,-4.3,4.5),(0,0,1.6),1150,(1,.83,.58),4.5,3.2)
area('Gold edge | tall champagne softbox',(4.0,-2.8,3.55),(0,0,1.75),870,(1,.9,.72),1.65,4.2)
area('Architectural ceiling bounce',(0,-.7,5.0),(0,0,.5),1050,(1,.87,.65),5.0,3.6)
area('Water curtain | cool white rear strip',(.0,1.95,2.30),(0,0,1.75),355,(.83,.90,1),2.9,.36)
area('Water veil | subtle silver fill',(-.1,-4.6,2.6),(0,0,1.9),190,(.87,.92,1),2.8,.8)
area('Facade main warm wash',(-2.5,1.9,4.5),(-2.5,3.0,2.0),800,(1,.77,.50),4.5,1.6)
area('Facade right soft warm wash',(3.5,1.8,4.1),(3.5,3.0,2.0),530,(1,.82,.61),4.2,1.5)
for i in range(6):
 x=-4.55+1.82*i;area('Gallery warm internal ceiling %02d'%i,(x,4.05,3.86),(x,4.72,.6),90,(1,.76,.45),1.22,.45)
for i in range(9):
 a=2*pi*i/9+.08;x=1.31*cos(a);y=.61*sin(a);li=bpy.data.lights.new('Warm sculpture uplight %02d'%i,'POINT');li.energy=11;li.color=(1,.63,.28);li.shadow_soft_size=.075;ob=bpy.data.objects.new(li.name,li);LGT.objects.link(ob);ob.location=(x,y,.44)
# Smooth arc around the whole sculpture, no crop or hard cuts.
cd=bpy.data.cameras.new('Camera | architectural 49mm');cam=bpy.data.objects.new('Camera | slow sculpture reveal',cd);LGT.objects.link(cam);s.camera=cam;cd.sensor_width=36
for f,loc,tar,foc in [(33,(4.35,-9.65,3.55),(0,0,1.64),49),(92,(3.80,-9.35,3.35),(0,0,1.65),49),(152,(3.10,-9.15,3.23),(0,0,1.65),49),(212,(2.45,-9.03,3.16),(0,0,1.65),49)]:
 cam.location=loc;cam.rotation_euler=(Vector(tar)-cam.location).to_track_quat('-Z','Y').to_euler();cd.lens=foc;cam.keyframe_insert('location',frame=f);cam.keyframe_insert('rotation_euler',frame=f);cd.keyframe_insert('lens',frame=f)
s.use_nodes=True;n=s.node_tree.nodes;l=s.node_tree.links;n.clear();rl=n.new('CompositorNodeRLayers');g=n.new('CompositorNodeGlare');g.glare_type='FOG_GLOW';g.quality='HIGH';g.threshold=2.6;g.mix=-.89;g.size=7;out=n.new('CompositorNodeComposite');l.new(rl.outputs[0],g.inputs[0]);l.new(g.outputs[0],out.inputs[0])
for label,f in [('PREROLL | establish water veil',1),('FILM IN',33),('BRASS SCULPTURE',100),('FILM OUT',212)]:s.timeline_markers.new(label,frame=f)
s['assignment']='Non-round fountain: monumental brass ring, actual 21 native FLIP water inflows, solid ring collider and curved submerged return; procedural basin ripples; no on-screen titles.'
bpy.ops.object.select_all(action='DESELECT');dobj.select_set(True);bpy.context.view_layer.objects.active=dobj;s.frame_set(1);bpy.ops.wm.save_as_mainfile(filepath=str(P/'Aqua.blend'),compress=True)
shutil.copyfile(P/'Aqua.blend',R/'final-package'/'Aqua-bake-ready.blend');print('AQUA_RING_PREBAKE_READY',flush=True)
bpy.ops.fluid.bake_all();print('AQUA_RING_BAKED',d.has_cache_baked_data,d.has_cache_baked_mesh,flush=True)
s.frame_start=33;s.frame_end=212;s.frame_set(55);bpy.ops.wm.save_as_mainfile(filepath=str(P/'Aqua.blend'),compress=True)
print('AQUA_RING_FULL_BAKE_READY',flush=True)
