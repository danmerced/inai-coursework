import gzip, struct, numpy as np,hashlib,json
from pathlib import Path
R=Path(__file__).resolve().parent;p=R/'package/liquid_cache/mesh'
unique=[];outside=0;counts=[];strands=[];bounds=[]
for f in range(1,213):
 path=p/f'fluid_mesh_{f:04d}.bobj.gz'
 assert path.exists(),f
 for fmt in ('config/config_{:04d}.uni','data/fluid_data_{:04d}.vdb'):assert (p.parent/fmt.format(f)).exists(),(f,fmt)
 with gzip.open(path,'rb') as z:
  n=struct.unpack('<i',z.read(4))[0];buf=z.read(n*12);v=np.frombuffer(buf,dtype='<f4').reshape(n,3)*3.4+np.array([0,0,1.79])
 if f<33:continue
 unique.append(hashlib.sha256(buf).hexdigest())
 x,y,z=v.T;outside=max(outside,int((abs(y)>.32).sum()));counts.append(n)
 strands.append([int(((abs(x-i*.098)<.048)&(z>1.4)&(z<2.25)).sum()) for i in range(-10,11)])
 bounds.append([v.min(0),v.max(0)])
res={'native_frames':212,'film_frames':180,'unique_liquid_meshes':len(set(unique)),'maximum_outside_ring_plane_vertices':outside,'vertex_count_range':[min(counts),max(counts)],'minimum_vertex_counts_in_each_of_21_strands':np.array(strands).min(0).tolist(),'all_frames_bounds':[np.array(bounds)[:,0].min(0).round(4).tolist(),np.array(bounds)[:,1].max(0).round(4).tolist()]}
print(json.dumps(res,indent=2));(R/'physics-verification.json').write_text(json.dumps(res,indent=2))
assert res['unique_liquid_meshes']==180 and min(res['minimum_vertex_counts_in_each_of_21_strands'])>20 and outside==0
