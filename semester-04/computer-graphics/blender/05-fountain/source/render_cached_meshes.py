"""Render actual Mantaflow BOBJ meshes while baking proceeds; no interpolation.
The native editable scene (with domain) is retained separately. Cache vertices
were verified against Blender's evaluated native mesh within 1.2e-7 scene units.
"""
import bpy,os,time,gzip,struct,numpy as np,hashlib,json,shutil
from pathlib import Path
R=Path(__file__).resolve().parent;s=bpy.context.scene
domain=next(o for o in bpy.data.objects if o.name.startswith('LIQUID DOMAIN'))
material=domain.data.materials[0];location=domain.location.copy();scale=max(domain.dimensions)
bpy.data.objects.remove(domain,do_unlink=True)
mesh=bpy.data.meshes.new('Mantaflow cache mesh');ob=bpy.data.objects.new('Rendered native Mantaflow liquid mesh',mesh);s.collection.objects.link(ob);ob.location=location;mesh.materials.append(material)
cache=R/'package'/'liquid_cache'/'mesh';folder=R/'renders'/'raw';folder.mkdir(exist_ok=True)
oldhash=json.loads((R/'previous_mesh_hashes.json').read_text()) if (R/'previous_mesh_hashes.json').exists() else {}
start=int(os.environ.get('AQUA_FIRST','33'));end=int(os.environ.get('AQUA_LAST','212'))
s.render.engine='CYCLES';s.render.use_sequencer=False;s.render.resolution_percentage=int(os.environ.get('AQUA_PERCENT','40'))
s.render.image_settings.file_format='PNG';s.render.fps=30
s.cycles.samples=int(os.environ.get('AQUA_SAMPLES','8'));s.cycles.use_denoising=False;s.cycles.use_adaptive_sampling=False
s.cycles.max_bounces=6;s.cycles.diffuse_bounces=1;s.cycles.glossy_bounces=3;s.cycles.transmission_bounces=5;s.cycles.transparent_max_bounces=6;s.cycles.volume_bounces=0;s.cycles.use_animated_seed=False
s.render.use_persistent_data=True
if hasattr(s.render,'use_motion_blur'):s.render.use_motion_blur=False
s.render.threads_mode='FIXED';s.render.threads=int(os.environ.get('AQUA_THREADS','5'))
for f in range(start,end+1):
    fp=R/'renders'/'hero-raw.png' if os.environ.get('AQUA_HERO') else folder/f'frame_{f:04d}.png'
    if fp.exists():continue
    path=cache/f'fluid_mesh_{f:04d}.bobj.gz'
    while True:
        try:
            with gzip.open(path,'rb') as fh:
                n=struct.unpack('<i',fh.read(4))[0];v=np.frombuffer(fh.read(12*n),dtype='<f4').reshape(n,3)*scale
                nn=struct.unpack('<i',fh.read(4))[0];norm=np.frombuffer(fh.read(12*nn),dtype='<f4').reshape(nn,3)
                m=struct.unpack('<i',fh.read(4))[0];tri=np.frombuffer(fh.read(12*m),dtype='<i4').reshape(m,3)
                assert n>100 and n==nn and m>100
                fh.read()
            break
        except (FileNotFoundError,EOFError,ValueError,struct.error,OSError):time.sleep(.45)
    if str(f) in oldhash and (R/'renders'/'raw-attempt1'/fp.name).exists() and hashlib.sha256(gzip.open(path,'rb').read()).hexdigest()==oldhash[str(f)]:
        shutil.copyfile(R/'renders'/'raw-attempt1'/fp.name,fp)
        oldclean=R/'renders'/'clean-attempt1'/fp.name
        if oldclean.exists():shutil.copyfile(oldclean,R/'renders'/'clean'/fp.name)
        print('REUSED_IDENTICAL',f,flush=True);continue
    newer=bpy.data.meshes.new(f'Mantaflow liquid {f:04d}')
    newer.vertices.add(n);newer.vertices.foreach_set('co',v.ravel())
    newer.loops.add(m*3);newer.loops.foreach_set('vertex_index',tri.ravel())
    newer.polygons.add(m);newer.polygons.foreach_set('loop_start',np.arange(m,dtype=np.int32)*3)
    newer.polygons.foreach_set('loop_total',np.full(m,3,dtype=np.int32));newer.polygons.foreach_set('use_smooth',np.ones(m,dtype=np.bool_))
    newer.update(calc_edges=True);newer.normals_split_custom_set_from_vertices(norm.tolist());newer.materials.append(material)
    old=ob.data;ob.data=newer;bpy.data.meshes.remove(old)
    s.frame_set(f);s.render.filepath=str(fp)
    # While CPU solver is active, leave its threads available. Once complete use all but denoiser.
    if (R/'bake.log').exists() and 'AQUA_RING_FULL_BAKE_READY' in (R/'bake.log').read_text(errors='ignore'):s.render.threads=8
    bpy.ops.render.render(write_still=True)
    print('RENDERED',f,n,m,flush=True)
