"""Original procedural courtyard fountain Foley; no samples or downloaded music."""
from pathlib import Path
import numpy as np
from scipy import signal
import wave
R=Path(__file__).resolve().parent;sr=48000;duration=6.0;n=int(sr*duration);rng=np.random.default_rng(505870);t=np.arange(n)/sr
def band(low,high):
    a=rng.standard_normal(n);sos=signal.butter(2,[low,high],fs=sr,btype='bandpass',output='sos')
    y=signal.sosfilt(sos,a);return y/max(np.std(y),1e-9)
def slow(rate):
    points=rng.uniform(.55,1.45,int(duration*rate)+3)
    return np.interp(t,np.arange(len(points))/rate,points)
# Wide top waterfall: fine aerated rushing texture.
mono_top=(.11*band(250,1050)+.15*band(1100,2800)+.09*band(3000,7800))*slow(9)
# Lower sheet impact in the stone catch pool. Layered broad splash noise.
mono_low=(.085*band(105,420)+.16*band(430,1500)+.12*band(1800,4800))*slow(12)
left=.83*mono_top+.71*mono_low+.035*band(600,9000)
right=.72*mono_top+.87*mono_low+.035*band(620,9000)
# Overlapping, non-periodic micro-splashes and droplet chirps.
for _ in range(1600):
    start=rng.integers(0,n-4000);length=int(sr*rng.uniform(.014,.072));tt=np.arange(length)/sr
    env=np.minimum(1,tt/.0025)*np.exp(-tt/rng.uniform(.006,.024))
    f=rng.uniform(460,4400);chirp=np.sin(2*np.pi*(f*tt+0.5*f*2.7*tt**2))
    noise=signal.sosfilt(signal.butter(1,[max(200,f*.6),min(9500,f*2.1)],fs=sr,btype='bandpass',output='sos'),rng.standard_normal(length))
    splash=(.38*chirp+.62*noise)*env*rng.uniform(.003,.033)
    pan=rng.uniform(.08,.92);left[start:start+length]+=splash*np.sqrt(1-pan);right[start:start+length]+=splash*np.sqrt(pan)
# Mild virtual camera change: perspective comes toward center over the shot.
balance=.92+.08*(t/duration);left*=balance;right*=1.01
dry=np.stack([left,right],axis=1)
wet=dry.copy()
# Architectural early reflections, softer on treble; short natural late tail.
for delay,gain,cross in [(0.028,.12,.24),(0.054,.092,.63),(0.085,.072,.41),(0.137,.054,.70),(0.214,.033,.58),(0.31,.022,.6)]:
    k=int(delay*sr);a=dry[:-k]*(1-cross)+dry[:-k,::-1]*cross
    wet[k:]+=a*gain
wet=signal.sosfilt(signal.butter(2,60,btype='highpass',fs=sr,output='sos'),wet,axis=0)
wet=np.tanh(1.6*wet)
fade=np.ones(n);fade[:int(.13*sr)]=np.sin(np.linspace(0,np.pi/2,int(.13*sr)))**2;fade[-int(.22*sr):]=np.cos(np.linspace(0,np.pi/2,int(.22*sr)))**2
wet*=fade[:,None];wet*=.63/max(abs(wet).max(),1e-9)
out=R/'assets'/'Aqua-water.wav';out.parent.mkdir(exist_ok=True)
with wave.open(str(out),'wb') as f:f.setnchannels(2);f.setsampwidth(2);f.setframerate(sr);f.writeframes((wet*32767).astype('<i2').tobytes())
print(out,'peak',np.max(np.abs(wet)),'rms',np.sqrt(np.mean(wet**2)))
