from PIL import Image,ImageDraw,ImageFilter
from scipy.ndimage import distance_transform_edt,gaussian_filter
import numpy as np,json
from pathlib import Path
R=Path(__file__).resolve().parent.parent/'assets';w,h=4096,2048
rng=np.random.default_rng(1194)
def px(p):return ((p[0]+180)/360*(w-1),(90-p[1])/180*(h-1))
land=Image.new('L',(w,h));d=ImageDraw.Draw(land)
for f in json.load(open(Path(__file__).resolve().parent/'land50.geojson'))['features']:
 g=f['geometry'];polys=[g['coordinates']] if g['type']=='Polygon' else g['coordinates']
 for p in polys:
  d.polygon([px(x) for x in p[0]],fill=255)
  for ring in p[1:]:d.polygon([px(x) for x in ring],fill=0)
mask=np.asarray(land,dtype=np.float32)/255
borders=Image.new('L',(w,h));d=ImageDraw.Draw(borders)
for f in json.load(open(Path(__file__).resolve().parent/'borders.geojson'))['features']:
 g=f['geometry'];lines=[g['coordinates']] if g['type']=='LineString' else g['coordinates']
 for line in lines:
  if len(line)>1:d.line([px(x) for x in line],fill=170,width=1)
border=np.asarray(borders,dtype=np.float32)/255
def noise(nx,ny):
 a=np.uint8(rng.random((ny,nx))*255)
 return np.asarray(Image.fromarray(a).resize((w,h),Image.Resampling.BICUBIC),dtype=np.float32)/255
f0=noise(17,9);f1=noise(48,24);f2=noise(150,75);f3=noise(450,225);f4=noise(1100,550)
grain=rng.random((h,w),dtype=np.float32)
# Pitted brass and layered oxidation, with rich fibrous hammered detail.
f=.17*f0+.28*f1+.26*f2+.16*f3+.09*f4+.04*grain
pat=np.clip((.65*f1+.35*f2-.39)*2.4,0,1)
grung=np.clip((.48*f2+.30*f3+.22*f4-.37)*2.1,0,1)
landdist=distance_transform_edt(mask>0).astype(np.float32);waterdist=distance_transform_edt(mask==0).astype(np.float32)
coast=np.exp(-landdist/3.2)*mask;darkshore=np.exp(-waterdist/2.4)*(1-mask)
shorelip=np.exp(-((landdist-3.8)/2.5)**2)*mask
x=np.arange(w)[None,:]/(w-1)*360;y=np.arange(h)[:,None]/(h-1)*180
grid=np.maximum(np.exp(-((np.minimum(x%15,15-x%15))/.12)**2),np.exp(-((np.minimum(y%15,15-y%15))/.12)**2)).astype(np.float32)
# The globe is monochromatic antique brass, not a blue ocean / orange continent toy.
gold=np.stack([.43+.31*f+.15*grung,.32+.29*f+.115*grung,.125+.20*f+.055*grung],axis=-1)
ocean=np.stack([.225+.28*f+.10*grung,.175+.23*f+.060*grung,.084+.16*f+.030*grung],axis=-1)
gold*=1-.34*coast[...,None]-.19*border[...,None]-.085*grid[...,None]
gold+=shorelip[...,None]*np.array([.10,.07,.02],np.float32)
ocean*=1-.41*darkshore[...,None]-.11*grid[...,None]
rgb=gold*mask[...,None]+ocean*(1-mask[...,None])
# Uneven oxidation, dark pores, metal flecks.
rgb*=((.74+.28*pat)[...,None]);rgb+=((grain-.5)*.052)[...,None]
pits=(np.maximum(0,.25-f3)*2.2)*(.4+.6*f4)
rgb-=pits[...,None]*np.array([.12,.087,.043])
Image.fromarray(np.uint8(np.clip(rgb,0,1)*255+.5)).save(R/'brass_atlas.jpg',quality=95,subsampling=0)
height=(.20+.18*f+.09*f3+.025*grain)*(1-mask)+(.42+.22*f+.11*f3+.027*grain-.065*coast-.028*border)*mask
height+=.045*shorelip-.025*darkshore-.013*grid
Image.fromarray(np.uint8(np.clip(height,0,1)*255+.5)).save(R/'brass_relief.png',compress_level=5)
land.save(R/'landmask.png',compress_level=7)
print('ATLAS_READY',flush=True)
# Original optical / cartographic backplate: antique dark brass vignette, etched orbit lines, dust.
W,H=2048,1536;xx=(np.linspace(-1.25,1.25,W))[None,:];yy=(np.linspace(1,-1,H))[:,None]
rr=np.sqrt((xx*.91)**2+yy**2);theta=np.arctan2(yy,xx)
ang=theta+.22*rr
# Broad warm backlight and very subtle rays spread from the globe's outer edge.
base=np.exp(-((rr-.66)/.75)**2)*.55+np.exp(-((xx-.36)**2+(yy-.26)**2)*2.5)*.33
ray=np.maximum(0,np.cos(ang*47+rr*2.2))**18
ray+=.38*np.maximum(0,np.cos(ang*81-rr*1.9))**24
ray*=np.clip((rr-.41)*1.9,0,1)*np.exp(-((rr-.92)/.59)**2)
noise0=np.asarray(Image.fromarray(np.uint8(rng.random((32,40))*255)).resize((W,H),Image.Resampling.BICUBIC),dtype=np.float32)/255
n2=np.asarray(Image.fromarray(np.uint8(rng.random((250,333))*255)).resize((W,H),Image.Resampling.BICUBIC),dtype=np.float32)/255
vign=np.exp(-.83*(rr**2.2))
L=(.025+.09*base+.025*noise0+.014*n2+.065*ray)*vign
rgb=np.stack([L*1.32,L*.86,L*.35],axis=-1);im=Image.fromarray(np.uint8(np.clip(rgb,0,1)*255+.5),'RGB')
# Faint astronomical rings and tangent lines in the dark, no labels or distracting clutter.
draw=ImageDraw.Draw(im)
for k in range(6):
 a=455+k*110;b=385+k*82;draw.arc((W/2-a,H/2-b,W/2+a,H/2+b),12+k*13,310-k*8,fill=(31+3*(k%2),19,8),width=1)
for i in range(150):
 a=rng.uniform(0,2*np.pi);r=rng.uniform(.63,1.5);pxi=int(W/2+W*.46*r*np.cos(a));pyi=int(H/2+H*.5*r*np.sin(a))
 if 0<=pxi<W and 0<=pyi<H:
  bright=int(rng.uniform(28,85));draw.point((pxi,pyi),fill=(bright,int(bright*.62),int(bright*.25)))
im.save(R/'vintage_sky.jpg',quality=94,subsampling=0)
print('BG_READY')
