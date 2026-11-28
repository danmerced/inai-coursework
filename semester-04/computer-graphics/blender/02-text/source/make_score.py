"""Original six-second orchestral-inspired synth score and movement sound design.
All tones and Foley are generated from mathematical oscillators and filtered noise;
no third-party sound recording or melody."""
import numpy as np, math, wave
from scipy import signal
from pathlib import Path
R=Path(__file__).resolve().parent.parent/'assets';fs=48000;dur=6;N=fs*dur;t=np.arange(N)/fs;rng=np.random.default_rng(786)
mix=np.zeros((N,2),dtype=np.float64)
def tone(m):return 440*2**((m-69)/12)
def add(a,start,amp=1,pan=0):
 i=max(0,round(start*fs));n=min(len(a),N-i)
 if n<=0:return
 a=a[:n]*amp;mix[i:i+n,0]+=a*math.sqrt((1-pan)/2);mix[i:i+n,1]+=a*math.sqrt((1+pan)/2)
def noise(n,lo,hi):
 v=rng.standard_normal(n);sos=signal.butter(2,[lo,hi],btype='bandpass',fs=fs,output='sos');v=signal.sosfilt(sos,v);return v/(np.std(v)+1e-9)
def env(n,a=.1,r=.4):
 x=np.arange(n)/fs;length=n/fs;return np.sin(np.clip(x/a,0,1)*np.pi/2)**2*np.sin(np.clip((length-x)/r,0,1)*np.pi/2)**2
# Long warm pad, with restrained vibrato and independently phased harmonics.
def string(note,length,att=.3,rel=.7,bright=.8):
 n=round(length*fs);x=np.arange(n)/fs;f=tone(note)
 v=np.zeros(n)
 for det in [-.004,0,.005]:
  vib=.075*np.sin(2*np.pi*4.6*x+rng.uniform(0,6.28))
  for h in range(1,10):
   phase=rng.uniform(0,6.28);v+=(1/h**1.72)*(bright**(h-1))*np.sin(2*np.pi*f*(1+det)*h*x+vib*h+phase)
 v/=3.4;return v*env(n,att,rel)
# D minor / Bb / Gm -> D major at dawn; original progression, no melody copied.
for st,length,notes,amp in [(0,2.1,[38,50,57,62,65],.073),(1.55,2.45,[34,46,53,58,62],.065),(3.35,1.75,[43,50,55,58,62],.083),(4.4,1.6,[38,50,57,62,66,69],.105)]:
 for j,m in enumerate(notes):
  a=string(m,length,.31 if st else .45,.62);add(a,st,amp*(.92 if j<2 else .55),pan=(-.45+.9*j/max(1,len(notes)-1)))
# Brass-like low resonant movement and very low warm bed.
def braam(note,length):
 n=int(length*fs);x=np.arange(n)/fs;f=tone(note);s=np.zeros(n)
 sweep=-.07*np.exp(-5*x);p=2*np.pi*np.cumsum(f*(1+sweep))/fs
 for h in range(1,8):s+=np.sin(h*p+.14*np.sin(2*np.pi*1.7*x))/(h**1.39)
 return np.tanh(s*.9)*env(n,.17,.5)
add(braam(26,2.1),0,.115,-.05);add(braam(29,1.6),1.35,.069,.08);add(braam(31,1.6),3.2,.080,-.1);add(braam(26,1.6),4.4,.105,.05)
# Measured impact thuds at word assembly and sunrise. Bass pitch falls naturally.
def hit(start,intensity=1):
 n=int(.95*fs);x=np.arange(n)/fs;phase=2*np.pi*np.cumsum(41+78*np.exp(-13*x))/fs
 a=np.sin(phase)*np.exp(-5.1*x)*(1-np.exp(-160*x));a+=.14*noise(n,85,750)*np.exp(-12*x)*np.minimum(x*150,1)
 add(a,start,.20*intensity)
 for hz in [172,257,386]:
  v=np.sin(2*np.pi*hz*x+rng.uniform(0,2*np.pi))*np.exp(-8*x)*np.minimum(x*120,1);add(v,start,.018*intensity,pan=rng.uniform(-.4,.4))
# Each moving word has a group arrival accent, with short stereo sweeps for glyph motion.
for st,amp in [(.20,.32),(1.83,.75),(2.50,.95),(3.43,1.0),(4.95,1.22)]:hit(st,amp)
def whoosh(start,length,pan,amp):
 n=int(length*fs);x=np.arange(n)/fs;u=x/length;v=noise(n,160,4800)*np.sin(np.pi*u)**2
 # rising airy edge
 v+=.23*np.sin(2*np.pi*(130*x+290*x*x/length))*np.sin(np.pi*u)**2
 add(v,start,amp,pan)
for i,fr in enumerate([8+i*4 for i in range(15)]):
 whoosh((fr-1)/30+.18,.69,-.58 if i%2==0 else .58,.022)
# Shimmering rising arpeggio and golden harmonic bloom at the actual sun-rise.
for st,m in [(3.45,62),(3.82,69),(4.15,74),(4.53,78),(4.86,81)]:
 n=round(.95*fs);x=np.arange(n)/fs;f=tone(m);bell=np.sin(2*np.pi*f*x)+.31*np.sin(2*np.pi*f*2.004*x)+.17*np.sin(2*np.pi*f*3.01*x)
 bell*=np.exp(-4.5*x)*np.minimum(x*90,1);add(bell,st,.028,pan=.32*math.sin(st*3))
whoosh(4.0,1.45,0,.065)
# Distant non-resonant room, stereo early reflections and exponential tail.
dry=mix.copy();rev=np.zeros_like(mix)
for ch in range(2):
 irlen=int(.65*fs);ir=np.zeros(irlen);idx=rng.integers(int(.018*fs),irlen,1100);np.add.at(ir,idx,rng.normal(0,.021,1100)*np.exp(-idx/(fs*.18)))
 ir[int(.037*fs)]+=.19;ir[int(.074*fs)]+=.13
 rev[:,ch]=signal.fftconvolve(dry[:,ch],ir,mode='full')[:N]
mix=dry+.44*rev
fade=np.minimum(t/.055,1)*np.clip((dur-t)/.38,0,1);mix*=fade[:,None]
mix=np.tanh(mix*2.4);mix=mix/(np.max(np.abs(mix))+1e-9)*.86
with wave.open(str(R/'soundtrack.wav'),'wb') as out:out.setnchannels(2);out.setsampwidth(2);out.setframerate(fs);out.writeframes(np.int16(mix*32767).tobytes())
print('SCORE_READY')
