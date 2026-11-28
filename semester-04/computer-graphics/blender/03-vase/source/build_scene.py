"""03 — OBSIDIAN / TALES OF SCHEHERAZADE. Original procedural hollow vase + luxury product set."""
import bpy,math,random
from pathlib import Path
from mathutils import Vector,Quaternion
from math import sin,cos,pi,sqrt,radians,exp
R=Path(__file__).resolve().parent
for folder in (R/"package",R/"renders"):folder.mkdir(exist_ok=True)
FONT_DIR=R/"fonts" if (R/"fonts").is_dir() else Path("/usr/share/fonts/truetype/noto")
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene;s.name='OBSIDIAN — Tales of Scheherazade'
s.render.engine='CYCLES';s.cycles.device='CPU';s.cycles.samples=64;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.045
s.cycles.max_bounces=6;s.cycles.diffuse_bounces=2;s.cycles.glossy_bounces=4;s.cycles.volume_bounces=1;s.cycles.volume_step_rate=2.7
s.render.resolution_x=1440;s.render.resolution_y=810;s.render.resolution_percentage=100;s.render.fps=30;s.render.fps_base=1
s.frame_start=1;s.frame_end=180;s.render.use_persistent_data=True;s.render.use_sequencer=False;s.render.image_settings.file_format='PNG';s.render.filepath='//renders/final/frame_'
s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast';s.view_settings.exposure=.0
def coll(n):
 c=bpy.data.collections.new(n);s.collection.children.link(c);return c
C=coll('01 | Product camera and studio lighting');V=coll('02 | OBSIDIAN — original hollow spiral vase');G=coll('03 | Gold inlay — hand-built arabesques');P=coll('04 | Stone pedestal and palace setting');T=coll('05 | Editorial product title');F=coll('06 | Formation effects')
def link(o,c):
 for cc in list(o.users_collection):cc.objects.unlink(o)
 c.objects.link(o);return o
def mat(name):
 m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;n.clear();return m,n,m.node_tree.links
def node(n,t,label=None):
 q=n.new(t)
 if label:q.label=label
 return q
def ramp(n,pts):
 a=n.new('ShaderNodeValToRGB');r=a.color_ramp;r.elements[0].position=pts[0][0];r.elements[0].color=pts[0][1];r.elements[1].position=pts[-1][0];r.elements[1].color=pts[-1][1]
 for p,c in pts[1:-1]:r.elements.new(p).color=c
 return a
def mathn(n,op,a=None,b=None):
 q=n.new('ShaderNodeMath');q.operation=op
 if a is not None:q.inputs[0].default_value=a
 if b is not None:q.inputs[1].default_value=b
 return q
def area(name,loc,target,energy,color,size,size_y=None):
 d=bpy.data.lights.new(name,'AREA');d.energy=energy;d.color=color;d.shape='RECTANGLE' if size_y else 'DISK';d.size=size
 if size_y:d.size_y=size_y
 o=bpy.data.objects.new(name,d);C.objects.link(o);o.location=loc;o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler();return o
def keyframe(o,prop,f,val):
 setattr(o,prop,val);o.keyframe_insert(prop,frame=f)
def curve_obj(name,paths,material,thickness,collection,parent=None,bevel=3):
 c=bpy.data.curves.new(name,'CURVE');c.dimensions='3D';c.resolution_u=8;c.bevel_depth=thickness;c.bevel_resolution=bevel;c.twist_smooth=8
 for points in paths:
  sp=c.splines.new('POLY');sp.points.add(len(points)-1)
  for i,p in enumerate(points):sp.points[i].co=(*p,1)
 o=bpy.data.objects.new(name,c);collection.objects.link(o);c.materials.append(material)
 if parent:o.parent=parent
 return o
# Authentic glossy obsidian ceramic with subtle micro-texture and keyed glazing.
cer,n,l=mat('OBSIDIAN | polished black ceramic glaze');out=node(n,'ShaderNodeOutputMaterial');bs=node(n,'ShaderNodeBsdfPrincipled')
tc=node(n,'ShaderNodeTexCoord');noise=node(n,'ShaderNodeTexNoise','Microscopic fired ceramic texture');noise.inputs['Scale'].default_value=30;noise.inputs['Detail'].default_value=4;noise.inputs['Roughness'].default_value=.7;l.new(tc.outputs['Generated'],noise.inputs['Vector'])
col=ramp(n,[(.12,(.006,.008,.012,1)),(.50,(.014,.019,.023,1)),(.88,(.033,.040,.045,1))]);l.new(noise.outputs[0],col.inputs[0])
coatmix=node(n,'ShaderNodeMixRGB','Raw charcoal to glazed obsidian');coatmix.inputs[1].default_value=(.059,.052,.046,1);l.new(col.outputs[0],coatmix.inputs[2]);l.new(coatmix.outputs[0],bs.inputs['Base Color'])
for f,value in [(1,0),(48,.16),(82,1),(180,1)]:coatmix.inputs[0].default_value=value;coatmix.inputs[0].keyframe_insert('default_value',frame=f)
bs.inputs['Metallic'].default_value=.18;bs.inputs['Specular IOR Level'].default_value=.48
r=node(n,'ShaderNodeMapRange');r.inputs['To Min'].default_value=.18;r.inputs['To Max'].default_value=.30;l.new(noise.outputs['Fac'],r.inputs['Value']);l.new(r.outputs[0],bs.inputs['Roughness'])
for f,value in [(1,.0),(45,.04),(82,.39),(180,.39)]:bs.inputs['Coat Weight'].default_value=value;bs.inputs['Coat Weight'].keyframe_insert('default_value',frame=f)
bs.inputs['Coat Roughness'].default_value=.17
fine=node(n,'ShaderNodeTexNoise');fine.inputs['Scale'].default_value=170;fine.inputs['Detail'].default_value=2.1;l.new(tc.outputs['Generated'],fine.inputs['Vector'])
b=node(n,'ShaderNodeBump');b.inputs['Strength'].default_value=.12;b.inputs['Distance'].default_value=.009;l.new(fine.outputs['Fac'],b.inputs['Height']);l.new(b.outputs[0],bs.inputs['Normal']);l.new(bs.outputs[0],out.inputs[0])
# Deep burnished brass inlay, not emission paint.
gold,n,l=mat('INLAY | aged 22k gold, hand-polished');out=node(n,'ShaderNodeOutputMaterial');p=node(n,'ShaderNodeBsdfPrincipled');tc=node(n,'ShaderNodeTexCoord')
noise=node(n,'ShaderNodeTexNoise');noise.inputs['Scale'].default_value=22;noise.inputs['Detail'].default_value=4;l.new(tc.outputs['Generated'],noise.inputs['Vector'])
r=ramp(n,[(.1,(.25,.105,.018,1)),(.52,(.64,.33,.061,1)),(.9,(.91,.64,.20,1))]);l.new(noise.outputs['Fac'],r.inputs[0]);l.new(r.outputs[0],p.inputs['Base Color']);p.inputs['Metallic'].default_value=.86;p.inputs['Roughness'].default_value=.30
rr=node(n,'ShaderNodeMapRange');rr.inputs['To Min'].default_value=.245;rr.inputs['To Max'].default_value=.39;l.new(noise.outputs[0],rr.inputs['Value']);l.new(rr.outputs[0],p.inputs['Roughness'])
b=node(n,'ShaderNodeBump');b.inputs['Strength'].default_value=.11;b.inputs['Distance'].default_value=.008;l.new(noise.outputs[0],b.inputs['Height']);l.new(b.outputs[0],p.inputs['Normal']);l.new(p.outputs[0],out.inputs[0])
# Dark polished onyx pedestal with very fine organic veins.
stone,n,l=mat('ONYX | dark stone with muted mineral veins');out=node(n,'ShaderNodeOutputMaterial');p=node(n,'ShaderNodeBsdfPrincipled');tc=node(n,'ShaderNodeTexCoord');noise=node(n,'ShaderNodeTexNoise');noise.inputs['Scale'].default_value=4;noise.inputs['Detail'].default_value=5;noise.inputs['Roughness'].default_value=.76;l.new(tc.outputs['Object'],noise.inputs['Vector']);r=ramp(n,[(.08,(.007,.009,.012,1)),(.4,(.020,.024,.027,1)),(.64,(.045,.038,.031,1)),(.83,(.088,.064,.034,1)),(.92,(.13,.094,.045,1))]);l.new(noise.outputs[0],r.inputs[0]);l.new(r.outputs[0],p.inputs['Base Color'])
p.inputs['Roughness'].default_value=.26;p.inputs['Metallic'].default_value=.05;p.inputs['Coat Weight'].default_value=.16;b=node(n,'ShaderNodeBump');b.inputs['Strength'].default_value=.1;b.inputs['Distance'].default_value=.015;l.new(noise.outputs[0],b.inputs['Height']);l.new(b.outputs[0],p.inputs['Normal']);l.new(p.outputs[0],out.inputs[0])
def simple_mat(name,color,metal=0,rough=.5):
 m=bpy.data.materials.new(name);m.use_nodes=True;p=m.node_tree.nodes['Principled BSDF'];p.inputs['Base Color'].default_value=(*color,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough;return m
wall=simple_mat('Palace stone | midnight ultramarine charcoal',(.017,.027,.040),.05,.74)
archmat=simple_mat('Architectural relief | shadowed bronze stone',(.041,.046,.049),.28,.56)
darkbronze=simple_mat('Architectural trim | patinated dark brass',(.095,.056,.022),.61,.46)
floor=simple_mat('Floor | polished basalt black',(.014,.018,.020),.12,.31)
# Parametric lathe with smooth nonuniform shape, twisted fluting and real hollow walls.
anchors=[(.025,.66),(.085,.78),(.19,.80),(.29,.71),(.41,.75),(.62,.98),(.91,1.24),(1.25,1.36),(1.55,1.39),(1.86,1.32),(2.12,1.16),(2.38,.91),(2.57,.63),(2.72,.48),(2.89,.435),(3.13,.45),(3.30,.53),(3.43,.65),(3.51,.66),(3.57,.62)]
H=anchors[-1][0]
def base(z):
 z=max(anchors[0][0],min(H,z))
 for i in range(len(anchors)-1):
  z0,r0=anchors[i];z1,r1=anchors[i+1]
  if z<=z1+1e-8:
   h=z1-z0;t=(z-z0)/h
   if i: m0=(r1-anchors[i-1][1])/(z1-anchors[i-1][0])
   else:m0=(r1-r0)/h
   if i+2<len(anchors):m1=(anchors[i+2][1]-r0)/(anchors[i+2][0]-z0)
   else:m1=(r1-r0)/h
   return (2*t**3-3*t*t+1)*r0+(t**3-2*t*t+t)*h*m0+(-2*t**3+3*t*t)*r1+(t**3-t*t)*h*m1
 return anchors[-1][1]
def twist(z):return .42+1.25*(z/H)+.19*sin(pi*z/H)
def rad(z,t,inner=False):
 amp=.062*max(0,sin(pi*(z-.03)/(H-.03)))**1.32
 # fluted shoulder and body, subtle sculptural helix rather than a flat lathe.
 a=amp*(.78 if inner else 1)
 r=base(z)+a*cos(10*(t-twist(z)))+.012*amp/.062*cos(20*(t-twist(z))+.3)
 if inner:r-=.105+.035*exp(-((z-.45)/.4)**2)
 return r
def surf(z,t,offset=.0):
 rr=rad(z,t)+offset;return (rr*cos(t),rr*sin(t),z)
root=bpy.data.objects.new('Vase turntable | complete sculptural assembly',None);V.objects.link(root);root.location=(1.39,0,.39)
for f,a in [(1,-23),(65,-13),(120,-3),(165,5),(180,7)]:
 root.rotation_euler.z=radians(a);root.keyframe_insert('rotation_euler',frame=f)
# Closed manifold including inner cavity, rounded upper rim and solid foot.
N=256;nr=162;ring=[]
for j in range(nr+1):ring.append((.025+(H-.025)*j/nr,False))
# Mouth lip connecting the outer surface to the inner wall.
ring.append((H-.007,True))
for j in range(nr-1,-1,-1):ring.append((.19+(H-.19)*j/nr,True))
verts=[];faces=[];matids=[]
for z,inner in ring:
 for i in range(N):
  a=2*pi*i/N;rr=rad(z,a,inner);verts.append((rr*cos(a),rr*sin(a),z))
for j in range(len(ring)-1):
 for i in range(N):
  a=j*N+i;b=j*N+(i+1)%N;c=b+N;d=a+N;faces.append((a,b,c,d))
# Caps make the main vessel a real solid object with cavity.
faces.append(tuple(reversed(range(N))));faces.append(tuple((len(ring)-1)*N+i for i in range(N)))
me=bpy.data.meshes.new('Lathe profile / twisted flutes / inner ceramic wall');me.from_pydata(verts,[],faces);me.update()
vase=bpy.data.objects.new('OBSIDIAN | sculptural hollow ceramic body',me);V.objects.link(vase);vase.parent=root;me.materials.append(cer)
for p in me.polygons:p.use_smooth=len(p.vertices)==4
# Geometry Nodes: successive lathe rings emerge as the tracing spiral climbs.
ng=bpy.data.node_groups.new('FORM | animated spiral height reveal','GeometryNodeTree')
ng.interface.new_socket(name='Geometry',in_out='INPUT',socket_type='NodeSocketGeometry');ng.interface.new_socket(name='Geometry',in_out='OUTPUT',socket_type='NodeSocketGeometry')
n=ng.nodes;l=ng.links;gi=n.new('NodeGroupInput');go=n.new('NodeGroupOutput');pos=n.new('GeometryNodeInputPosition');sep=n.new('ShaderNodeSeparateXYZ');l.new(pos.outputs['Position'],sep.inputs[0]);gt=n.new('ShaderNodeMath');gt.operation='GREATER_THAN';gt.label='Spiral formation height';l.new(sep.outputs['Z'],gt.inputs[0]);delete=n.new('GeometryNodeDeleteGeometry');delete.domain='FACE';delete.mode='ALL';l.new(gi.outputs['Geometry'],delete.inputs['Geometry']);l.new(gt.outputs[0],delete.inputs['Selection']);l.new(delete.outputs['Geometry'],go.inputs['Geometry'])
# Shape appears from base to lip over first 2s, then the glaze/inlay develops.
for f,z in [(1,-.015),(8,.03),(24,.55),(42,1.55),(63,2.83),(77,3.65),(180,3.65)]:gt.inputs[1].default_value=z;gt.inputs[1].keyframe_insert('default_value',frame=f)
mo=vase.modifiers.new('01 | spiral construction reveal','NODES');mo.node_group=ng
# Real gold ornament paths follow the vessel's curved fluting exactly.
def animate_inlay(o,start,end):
 o.data.bevel_factor_end=0;o.data.keyframe_insert('bevel_factor_end',frame=1);o.data.keyframe_insert('bevel_factor_end',frame=start)
 o.data.bevel_factor_end=1;o.data.keyframe_insert('bevel_factor_end',frame=end)
def ring_path(z,offset=.016,count=256):
 return [surf(z,2*pi*i/count,offset) for i in range(count+1)]
def band_mesh(z0,z1,name):
 vv=[];ff=[]
 for j in range(6):
  z=z0+(z1-z0)*j/5
  for i in range(N):vv.append(surf(z,2*pi*i/N,.011))
 for j in range(5):
  for i in range(N):
   a=j*N+i;b=j*N+(i+1)%N;ff.append((a,b,b+N,a+N))
 me=bpy.data.meshes.new(name);me.from_pydata(vv,[],ff);me.update()
 o=bpy.data.objects.new(name,me);G.objects.link(o);o.parent=root;me.materials.append(gold)
 for p in me.polygons:p.use_smooth=True
 return o
# Fine collar bands / rims, animated sweep.
for j,(z,thick,start) in enumerate([(.095,.021,12),(.242,.011,17),(.48,.012,25),(.55,.008,28),(2.38,.012,57),(2.445,.019,61),(2.79,.012,68),(2.835,.014,70),(3.39,.014,75),(3.525,.023,79),(3.565,.011,80)]):
 o=curve_obj(f'Gold fillet {j+1:02d} | lathe trim',[ring_path(z,.018)],gold,thick,G,root,3);animate_inlay(o,start,start+15)
# Main decorative arabesque: repeating slender leaves and curling branches.
paths=[]
for k in range(10):
 cent=2*pi*k/10
 # Main tapered marquise-shaped arabesque around each fluted panel.
 for lev,zmid,dh,span in [(0,1.52,.65,.205),(1,1.52,.54,.13)]:
  pp=[]
  for j in range(145):
   q=2*pi*j/144;z=zmid+dh*cos(q)
   a=cent+twist(z)+span*sin(q)*(0.65+0.35*abs(sin(q)))
   pp.append(surf(z,a,.018+lev*.003))
  paths.append(pp)
 # Slender S-shaped stem crossing inside the panel.
 pp=[]
 for j in range(100):
  t=j/99;z=.94+1.14*t;a=cent+twist(z)+.09*sin(2*pi*t)
  pp.append(surf(z,a,.025))
 paths.append(pp)
 # delicate opposing curls / buds on the upper and lower parts of every leaf.
 for idx,zz in enumerate([1.19,1.78]):
  pp=[]
  for j in range(70):
   t=j/69;q=2*pi*t;span=.075*(1-.78*t);z=zz+.105*sin(q)*(1-.7*t);a=cent+twist(z)+((-1)**idx)*(.065+span*cos(q))
   pp.append(surf(z,a,.022))
  paths.append(pp)
orn=curve_obj('Gold arabesques | twenty leaf outlines and hand-curled stems',paths,gold,.0072,G,root,3);animate_inlay(orn,52,108)
# Fine geometric rosettes on shoulder/lower waist, genuine tube curves.
for name,zmid,ampz,span,start in [('Shoulder mosaic',2.277,.093,.083,63),('Lower mosaic',.655,.074,.076,31)]:
 paths=[]
 for k in range(24):
  ct=2*pi*k/24
  pp=[]
  for j in range(73):
   q=2*pi*j/72;rr=.74+.26*cos(8*q);z=zmid+ampz*rr*sin(q);a=ct+twist(z)+span*rr*cos(q)
   pp.append(surf(z,a,.018))
  paths.append(pp)
 o=curve_obj(name+' | gold eight-point rosettes',paths,gold,.006,G,root,2);animate_inlay(o,start,start+28)
# Ornamented neck band: vertical gilded teardrop-like shapes, not an external texture.
paths=[]
for k in range(20):
 ct=2*pi*k/20
 pp=[]
 for j in range(81):
  q=2*pi*j/80;z=2.99+.105*cos(q);a=ct+twist(z)+.055*sin(q)
  pp.append(surf(z,a,.017))
 paths.append(pp)
neck=curve_obj('Neck | elongated gold teardrops',paths,gold,.0068,G,root,3);animate_inlay(neck,72,94)
# Glowing spiral traces the evolving geometry then disappears, revealing permanent inlay.
trailmat,n,l=mat('Formation | warm flowing golden filament');out=node(n,'ShaderNodeOutputMaterial');em=node(n,'ShaderNodeEmission');em.inputs['Color'].default_value=(1,.35,.04,1);em.inputs['Strength'].default_value=4.2;l.new(em.outputs[0],out.inputs[0])
pts=[]
for i in range(801):
 t=i/800;z=.03+(H-.03)*t;a=2*pi*5.3*t+pi/2;pts.append(surf(z,a,.042))
trail=curve_obj('Spiral casting | tracing the rising profile',[pts],trailmat,.015,F,root,3)
for f,start,end in [(1,0,0),(8,0,.025),(24,.0,.17),(42,.19,.45),(63,.52,.79),(77,.80,1),(91,1,1),(180,1,1)]:
 trail.data.bevel_factor_start=start;trail.data.bevel_factor_end=end;trail.data.keyframe_insert('bevel_factor_start',frame=f);trail.data.keyframe_insert('bevel_factor_end',frame=f)
# A solid, beveled black onyx pedestal with engraved gold rings.
def cyl(name,radius,depth,z,material,bev=.035,x=1.39):
 bpy.ops.mesh.primitive_cylinder_add(vertices=128,radius=radius,depth=depth,location=(x,0,z));o=link(bpy.context.object,P);o.name=name;o.data.materials.append(material)
 mo=o.modifiers.new('Precision polished edges','BEVEL');mo.width=bev;mo.segments=4;o.modifiers.new('Weighted surface normals','WEIGHTED_NORMAL')
 for poly in o.data.polygons:poly.use_smooth=len(poly.vertices)==4
 return o
cyl('Onyx | lower plinth',1.67,.13,.065,stone,.035)
cyl('Gold separation | base reveal',1.60,.024,.146,gold,.008)
cyl('Onyx | cylindrical exhibition plinth',1.57,.185,.252,stone,.026)
cyl('Gold separation | top bezel',1.561,.018,.354,gold,.006)
cyl('Onyx | polished top',1.555,.032,.379,stone,.009)
# Floor + real architectural wall & a tall pointed arch relief as elegant palace context.
def cube(name,loc,scale,material,bev=0):
 bpy.ops.mesh.primitive_cube_add(size=2,location=loc);o=link(bpy.context.object,P);o.name=name;o.dimensions=scale;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(material)
 if bev:
  m=o.modifiers.new('Soft dressed stone edges','BEVEL');m.width=bev;m.segments=3;o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
 return o
cube('Polished basalt studio ground',(0,0,-.17),(32,28,.22),floor,.012)
cube('Palace masonry | shadow wall',(0,4.6,3.6),(22,.32,12),wall,.02)
# Outer / inner pointed arch paths, extruded frame in the background.
def arch_path(a,height,basez=.08,shoulder=2.7,xc=1.39,y=4.30):
 pts=[(xc-a,y,basez),(xc-a,y,shoulder)]
 for i in range(1,61):
  t=i/60;x=-a*cos(pi*t/2);z=shoulder+(height-shoulder)*sin(pi*t/2);pts.append((xc+x,y,z))
 for i in range(1,61):
  t=i/60;x=a*sin(pi*t/2);z=shoulder+(height-shoulder)*cos(pi*t/2);pts.append((xc+x,y,z))
 pts.append((xc+a,y,basez));return pts
outer=arch_path(2.37,5.82,shoulder=3.02,y=4.25);inner=arch_path(2.12,5.50,shoulder=3.02,y=4.25)
vv=[];ff=[]
for arr in (outer,inner):vv+=arr
n=len(outer)
for i in range(n-1):ff.append((i,i+1,i+1+n,i+n))
me=bpy.data.meshes.new('Palace pointed arch frame');me.from_pydata(vv,[],ff);me.update();o=bpy.data.objects.new('Carved palace arch | monumental backdrop',me);P.objects.link(o);me.materials.append(archmat)
m=o.modifiers.new('Stone depth','SOLIDIFY');m.thickness=.18;m=o.modifiers.new('Soft chiseled edges','BEVEL');m.width=.035;m.segments=3
curve_obj('Palace arch | thin antique bronze trim',[arch_path(2.10,5.46,shoulder=3.02,y=4.14)],darkbronze,.016,P)
curve_obj('Palace arch | secondary rim',[arch_path(2.34,5.79,shoulder=3.02,y=4.13)],darkbronze,.009,P)
# Recess array of fine geometric lozenges, low contrast, does not compete with the vessel.
paths=[]
for i in range(-5,6):
 for j in range(10):
  x=1.39+i*.35;z=.48+j*.43
  if abs(i*.35)<1.91 and z<5.23-.55*abs(i*.35):
   paths.append([(x,4.38,z+.18),(x+.145,4.38,z),(x,4.38,z-.18),(x-.145,4.38,z),(x,4.38,z+.18)])
curve_obj('Palace recess | subdued geometric trellis',paths,darkbronze,.006,P,bevel=1)
# Title in 3D, aligned to the luxury product composition.
font=bpy.data.fonts.load(str(FONT_DIR/'NotoSerifDisplay-Regular.ttf'))
sans=bpy.data.fonts.load(str(FONT_DIR/'NotoSansDisplay-Regular.ttf'))
def textmat(name,color):
 m,n,l=mat(name);out=node(n,'ShaderNodeOutputMaterial');p=node(n,'ShaderNodeBsdfPrincipled');p.inputs['Base Color'].default_value=(*color,1);p.inputs['Metallic'].default_value=.31;p.inputs['Roughness'].default_value=.39;p.inputs['Emission Color'].default_value=(*color,1);p.inputs['Emission Strength'].default_value=.12
 tr=node(n,'ShaderNodeBsdfTransparent');mix=node(n,'ShaderNodeMixShader');l.new(tr.outputs[0],mix.inputs[1]);l.new(p.outputs[0],mix.inputs[2]);l.new(mix.outputs[0],out.inputs[0]);return m,mix
textgold,mix=textmat('Editorial | champagne letters',(.78,.56,.27));textsub,mix2=textmat('Editorial | subtle brass subtitle',(.47,.30,.12))
def text_obj(name,body,font,loc,size,desired,material,tracking):
 d=bpy.data.curves.new(name,'FONT');d.body=body;d.font=font;d.size=size;d.align_x='LEFT';d.align_y='CENTER';d.space_character=tracking;d.extrude=.004;d.bevel_depth=.0015;d.bevel_resolution=2
 o=bpy.data.objects.new(name,d);T.objects.link(o);d.materials.append(material);bpy.context.view_layer.update();fac=desired/o.dimensions.x;o.scale=(fac,1,1);o.rotation_euler=(radians(82),0,0);o.location=loc;return o
main=text_obj('Title | OBSIDIAN','OBSIDIAN',font,(-3.77,-.28,2.08),.82,3.45,textgold,1.08)
sub=text_obj('Subtitle | Tales of Scheherazade','TALES OF SCHEHERAZADE',sans,(-3.74,-.27,1.47),.18,3.19,textsub,1.27)
line=curve_obj('Editorial | slender gold rule',[[(-3.74,-.26,1.76),(-2.95,-.26,1.76)]],textsub,.005,T,bevel=3)
for o,mm,start,end in [(main,mix,104,138),(sub,mix2,120,151)]:
 loc=o.location.copy()
 o.location=loc+Vector((0,0,-.13));o.keyframe_insert('location',frame=1);o.keyframe_insert('location',frame=start)
 o.location=loc;o.keyframe_insert('location',frame=end)
 mm.inputs[0].default_value=0;mm.inputs[0].keyframe_insert('default_value',frame=1);mm.inputs[0].keyframe_insert('default_value',frame=start)
 mm.inputs[0].default_value=1;mm.inputs[0].keyframe_insert('default_value',frame=end)
animate_inlay(line,116,145)
# Cinematic lights and single unbroken controlled camera dolly.
world=bpy.data.worlds.new('Dark studio | warm twilight');world.use_nodes=True;world.node_tree.nodes['Background'].inputs['Color'].default_value=(.035,.049,.067,1);world.node_tree.nodes['Background'].inputs['Strength'].default_value=.29;s.world=world
camd=bpy.data.cameras.new('Product lens | 57mm');cam=bpy.data.objects.new('Camera | continuous luxury reveal',camd);C.objects.link(cam);s.camera=cam;camd.lens=57;camd.sensor_width=36;camd.clip_end=90
for fr,loc,target,lens in [(1,(.65,-13.0,3.79),(.15,0,1.82),50),(70,(.35,-12.65,3.61),(.075,0,1.82),51),(135,(0,-12.50,3.52),(0,0,1.82),51),(165,(-.08,-12.50,3.52),(0,0,1.82),51),(180,(-.12,-12.52,3.54),(0,0,1.82),51)]:
 cam.location=loc;cam.rotation_euler=(Vector(target)-cam.location).to_track_quat('-Z','Y').to_euler();camd.lens=lens;cam.keyframe_insert('location',frame=fr);cam.keyframe_insert('rotation_euler',frame=fr);camd.keyframe_insert('lens',frame=fr)
key=area('Key | golden silk softbox',(-3.7,-5.3,6.2),(1.39,0,2.0),1700,(1,.75,.42),3.4,5.0)
fill=area('Cool edge | tall blue strip',(5.1,-2.7,4.7),(1.39,0,2.0),950,(.43,.67,1.0),1.2,4.8)
rim=area('Gold rim | warm palace slit',(3.1,2.15,5.25),(1.39,0,2.05),1850,(1,.46,.14),1.9,4.3)
front=area('Face | controlled soft ceramic highlights',(0,-6.7,3.0),(1.39,0,2.1),320,(1,.86,.70),3.7,3.6)
panel=area('Arch cove | low amber pool',(1.39,3.9,4.7),(1.39,4.43,2.1),390,(1,.40,.115),2.0)
textlight=area('Text | quiet gold reflection',(-4.1,-4.7,3.5),(-2,-.3,1.88),190,(1,.79,.50),4.0)
for f,e in [(1,720),(60,1250),(104,1650),(155,1850),(180,1800)]:rim.data.energy=e;rim.data.keyframe_insert('energy',frame=f)
# Subtle true fog for warm atmospheric depth without drowning the product.
fog,n,l=mat('Atmosphere | extremely light palace haze');out=node(n,'ShaderNodeOutputMaterial');vol=node(n,'ShaderNodeVolumePrincipled');vol.inputs['Density'].default_value=.008;vol.inputs['Color'].default_value=(.56,.43,.29,1);vol.inputs['Anisotropy'].default_value=.25;l.new(vol.outputs[0],out.inputs['Volume'])
ob=cube('Palace haze | low density volume',(0,2.3,2.8),(14,7.6,6.6),fog)
# Small accent only, no strong neon.
s.use_nodes=True;n=s.node_tree.nodes;l=s.node_tree.links;n.clear();rl=n.new('CompositorNodeRLayers');gl=n.new('CompositorNodeGlare');gl.glare_type='FOG_GLOW';gl.quality='HIGH';gl.threshold=2.25;gl.mix=-.60;gl.size=7;out=n.new('CompositorNodeComposite');l.new(rl.outputs['Image'],gl.inputs[0]);l.new(gl.outputs['Image'],out.inputs[0])
for name,f in [('01 | SPIRAL FORMATION',1),('02 | BODY LOCK',77),('03 | GILDING',90),('04 | TITLE',104),('05 | HERO',165)]:s.timeline_markers.new(name,frame=f)
s['assignment']='Vase: sculptural hollow mesh, Geometry Nodes construction animation, gold inlay curves, animated glaze and 3D text, original luxury product composition.'
for f in bpy.data.fonts:
 if f.filepath not in ('','<builtin>'):
  try:f.pack()
  except:pass
bpy.ops.file.pack_all();s.frame_set(165);bpy.ops.wm.save_as_mainfile(filepath=str(R/'package'/'Obsidian-lookdev.blend'),compress=True)
print('OBSIDIAN_SCENE_SAVED',flush=True)
# Actual render only — the complete animation will be approved by the user first.
s.render.resolution_percentage=70;s.cycles.use_denoising=False;s.cycles.samples=36;s.cycles.adaptive_threshold=.075
s.render.filepath=str(R/'renders'/'hero-raw.png');bpy.ops.render.render(write_still=True)
print('OBSIDIAN_HERO_READY',flush=True)
