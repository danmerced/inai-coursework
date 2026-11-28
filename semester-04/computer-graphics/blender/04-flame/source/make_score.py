"""INFERNO: original fire soundscape, crackle, wind, dark orchestral rumble."""
import numpy as np
from scipy import signal
from scipy.io import wavfile
from pathlib import Path
R=Path(__file__).resolve().parent
sr=48000;D=6.;N=int(sr*D);t=np.arange(N)/sr;rng=np.random.default_rng(401827);mix=np.zeros((N,2),dtype=np.float64)
def add(start,y,gain=1,pan=0):
    i=max(0,int(start*sr));n=min(len(y),N-i)
    if n<=0:return
    a=(pan+1)*np.pi/4;mix[i:i+n]+=gain*y[:n,None]*np.array((np.cos(a),np.sin(a)))
def time(d):return np.arange(int(d*sr))/sr
def noise(d,lo,hi):
    v=rng.normal(size=int(d*sr));sos=signal.butter(2,[lo,hi],btype='bandpass',fs=sr,output='sos')
    v=signal.sosfilt(sos,v);return v/(np.std(v)+1e-9)
def gate(x,d,a=.04,r=.2):return (1-np.exp(-x/a))*np.clip((d-x)/r,0,1)
grow=.16+.84*(1-np.exp(-t/.75));fade=gate(t,D,.13,.28)
# Low, shifting fire roar, with hot air and higher fizz.
for p in [-.6,.6]:
    v=noise(D,38,290)*.045+noise(D,210,1200)*.028+noise(D,1400,5400)*.017
    modulation=(.76+.13*np.sin(2*np.pi*1.2*t+p)+.11*np.sin(2*np.pi*.63*t+2*p))
    add(0,v*modulation*grow*fade,1,p)
# Tiny burning wood/charcoal snaps. Each transient is a different tone and pan.
starts=[]
for _ in range(72):
    st=rng.uniform(.09,5.84);starts.append(st)
for st in sorted(starts):
    dur=rng.uniform(.045,.18);x=time(dur);f=rng.uniform(600,2700);amp=rng.uniform(.017,.092)*(.45+.55*(1-np.exp(-st/.75)))
    env=np.exp(-x/rng.uniform(.007,.032))*(1-np.exp(-x/.00055));v=noise(dur,900,9000)*.66+np.sin(2*np.pi*(f*x+2.8*(1-np.exp(-x/.009))))*.30
    add(st,v*env,amp,rng.uniform(-.9,.9))
# Larger ember pops with a short low woody resonant tail.
for st,pan in [(0.67,-.43),(1.32,.44),(2.02,-.30),(2.65,.26),(3.36,-.55),(4.13,.45),(5.02,-.2),(5.48,.4)]:
    x=time(.32);v=noise(.32,450,5500)*np.exp(-x/.026)+.32*np.sin(2*np.pi*155*x)*np.exp(-x/.082);v*=1-np.exp(-x/.001)
    add(st,v,.105,pan)
# Dark harmonic bed: bowed textures (not a pre-existing melody).
for f,g,p in [(36.71,.15,0),(55.0,.055,-.42),(73.42,.065,.36),(87.31,.045,-.24),(110.,.038,.35),(146.84,.019,0)]:
    w=np.zeros_like(t)
    for j,a in [(1,1),(2,.23),(3,.09),(4,.035)]:
        w+=a*np.sin(2*np.pi*f*j*t+.23*np.sin(2*np.pi*(.34+.03*j)*t+f))
    env=gate(t,D,.24,.38)*( .69+.28*(1-np.exp(-t/1.2))+.07*np.sin(2*np.pi*.25*t))
    add(0,w*env,g,p)
# A low cinematic onset and rising metallic harmonic; title resolves on final beat.
for st,f,g in [(0,46,.16),(1.94,41,.11),(3.48,37,.15),(4.82,36.71,.19)]:
    x=time(1.10);v=np.sin(2*np.pi*(f*x+3.2*(1-np.exp(-x/.09))))*np.exp(-x/.31)
    v+=(.21*noise(1.10,35,180)+.05*noise(1.10,380,1200))*np.exp(-x/.20)
    v*=1-np.exp(-x/.012);add(st,v,g,0)
for st,f,p,g in [(1.34,293.66,-.25,.027),(2.52,440,.35,.026),(3.56,293.66,.12,.032),(4.82,220,-.12,.042),(5.06,440,.30,.022)]:
    x=time(1.2);v=sum(a*np.sin(2*np.pi*f*k*x+rng.uniform(0,2*np.pi))*np.exp(-x/de) for k,a,de in [(1,1,.63),(2.04,.36,.36),(3.13,.19,.26),(4.41,.05,.15)])
    v*=1-np.exp(-x/.012);add(st,v,g,p)
# Light reflections off a stone hall: original short synthetic echo.
dry=mix.copy()
for delay,a,flip in [(.055,.11,False),(.105,.085,True),(.165,.055,False),(.241,.039,True),(.31,.020,False)]:
    i=int(delay*sr);mix[i:]+=a*(dry[:-i,::-1] if flip else dry[:-i])
mix[:int(.03*sr)]*=np.linspace(0,1,int(.03*sr))[:,None]
mix[-int(.30*sr):]*=np.linspace(1,0,int(.30*sr))[:,None]
mix=np.tanh(mix*1.5);mix*=.87/max(np.max(np.abs(mix)),1e-9)
out=R.parent/'assets'/'Inferno-score.wav';out.parent.mkdir(exist_ok=True);wavfile.write(out,sr,np.int16(mix*32767))
print(out, len(mix)/sr)
