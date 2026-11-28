"""OBSIDIAN — original 6 sec sound design, procedurally synthesized, no samples."""
import numpy as np
from scipy import signal
from scipy.io import wavfile
from pathlib import Path
R=Path(__file__).resolve().parent
rate=48000;dur=6.;N=int(rate*dur);rng=np.random.default_rng(17023);mix=np.zeros((N,2),np.float64)
def midi(n):return 440.*2**((n-69)/12)
def add(start,y,gain=1.,pan=.0):
    i=int(start*rate);n=min(len(y),N-i)
    if n<=0:return
    theta=(pan+1)*np.pi/4
    mix[i:i+n]+=gain*y[:n,None]*np.array([np.cos(theta),np.sin(theta)])
def ts(d):return np.arange(int(d*rate))/rate
def smooth(t,a,r,d):return (1-np.exp(-t/a))*np.minimum(1,np.maximum(0,(d-t)/r))
def filtered_noise(d,lo,hi):
    x=rng.standard_normal(int(d*rate));sos=signal.butter(2,[lo,hi],btype='bandpass',fs=rate,output='sos')
    x=signal.sosfilt(sos,x);return x/(np.std(x)+1e-9)
# Subtle dark bowed-string bed: D, A, D, F# in shifting voicings.
for m,g,p in [(38,.115,-.3),(45,.068,.32),(50,.055,-.45),(54,.035,.45)]:
    t=ts(6);f=midi(m);y=np.zeros_like(t)
    for j,a in [(1,1),(2,.23),(3,.10),(4,.035)]:
        y+=a*np.sin(2*np.pi*(f*j*t+.22*np.sin(2*np.pi*(.26+.035*j)*t+m))+.6*j)
    y*=smooth(t,.25,.36,6)*(.72+.15*np.sin(2*np.pi*.31*t+m))
    add(0,y,g,p)
# A lightly plucked oud-like voice. Decaying harmonics and gentle pitch settling.
def pluck(start,n,g=.11,p=0,decay=.65):
    t=ts(1.65);f=midi(n);y=np.zeros_like(t)
    for j,a in enumerate([1,.52,.30,.16,.095,.048,.024],1):
        phase=2*np.pi*f*j*t+(.65/j)*(1-np.exp(-t/.018))+rng.uniform(0,2*np.pi)
        y+=a*np.sin(phase)*np.exp(-t*(1.8+.44*j)/decay)
    transient=.10*filtered_noise(1.65,900,5500)*np.exp(-t/.018)
    y=(y+transient)*(1-np.exp(-t/.003))
    add(start,y,g,p)
# Original motif in D Hijaz, rather than referring to any existing composition.
for n,t,g,p in [(50,.12,.11,-.25),(57,.47,.085,.16),(62,.74,.11,-.18),(63,1.01,.095,.12),(66,1.32,.13,-.12),(67,1.64,.10,.18),(69,1.97,.125,-.18),(66,2.32,.13,.11),(63,2.68,.105,-.23),(62,2.98,.14,.1),(57,3.53,.095,-.17),(62,3.91,.12,.18),(66,4.24,.1,-.15),(69,4.56,.09,.2),(74,5.02,.115,-.1)]:
    pluck(t,n,g,p)
# Hand-drum hits with layered skin tone and soft finger impact.
def drum(start,g,p=0,high=False):
    t=ts(.75);f=144 if high else 69
    y=np.sin(2*np.pi*(f*t+5.5*(1-np.exp(-t/.038))))*np.exp(-t/(.10 if high else .17))
    y+=.19*filtered_noise(.75,270,2200)*np.exp(-t/(.046 if high else .067))
    y*=1-np.exp(-t/.0018)
    add(start,y,g,p)
for t,g,p,hi in [(.15,.13,0,False),(.88,.058,.15,True),(1.46,.09,-.1,False),(2.06,.075,.12,True),(2.51,.15,0,False),(3.15,.055,-.2,True),(3.47,.11,0,False),(4.18,.065,.2,True),(5.03,.15,0,False)]:drum(t,g,p,hi)
# Timed glints of molten gold: two non-harmonic metallic partial clusters.
def chime(start,n,g,pan):
    t=ts(2.);f=midi(n);y=np.zeros_like(t)
    for k,a,dec in [(1,1,.7),(2.01,.5,.44),(2.76,.24,.33),(4.07,.13,.20),(5.43,.055,.11)]:
        y+=a*np.sin(2*np.pi*f*k*t+rng.uniform(0,2*np.pi))*np.exp(-t/dec)
    add(start,y*(1-np.exp(-t/.004)),g,pan)
for t,n,g,p in [(1.35,74,.025,-.45),(2.22,76,.035,.25),(2.6,78,.065,.36),(2.83,81,.042,-.45),(3.06,86,.042,.3),(3.47,74,.045,0),(4.05,81,.03,.32),(5.03,74,.053,-.17),(5.16,81,.025,.23)]:chime(t,n,g,p)
# Formation and title's breathy swishes; tailored to real reveal/titling.
for start,d,g,pan in [(.18,2.55,.028,-.2),(2.15,.84,.03,.2),(3.38,1.12,.022,-.12)]:
    t=ts(d);env=np.sin(np.pi*t/d)**1.85
    x=filtered_noise(d,220,3400)*env*.65+filtered_noise(d,3500,8500)*env*.17
    add(start,x,g,pan)
# Small room echoes, no imported assets.
dry=mix.copy()
for delay,g,m in [(.039,.12,False),(.077,.09,True),(.12,.07,False),(.184,.05,True),(.261,.035,False),(.347,.02,True)]:
    a=int(delay*rate);mix[a:]+=g*(dry[:-a,::-1] if m else dry[:-a])
fade=int(.28*rate);mix[-fade:]*=np.linspace(1,0,fade)[:,None];mix[:int(.025*rate)]*=np.linspace(0,1,int(.025*rate))[:,None]
mix=np.tanh(1.3*mix);mix*=.86/max(np.max(abs(mix)),1e-9)
out=R.parent/'assets/Obsidian-score.wav';out.parent.mkdir(parents=True,exist_ok=True);wavfile.write(out,rate,np.int16(np.clip(mix,-1,1)*32767))
print(out,len(mix)/rate)
