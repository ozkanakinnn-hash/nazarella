"""Oyunun butun seslerini ve muzigini uretir (disaridan ses alinmaz): python make.py <assets/audio>"""
import sys, os, subprocess, numpy as np
R = 44100; OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True); rng = np.random.default_rng(7)
T = lambda d: np.arange(int(R*d))/R
def glass(f, d=.5, b=1.): # cam cinlamasi: uyumsuz ust tonlar
    t = T(d); s = sum(a*np.sin(2*np.pi*f*m*t+p)*np.exp(-t*k*b) for m, a, k, p in ((1,1,9,0),(2.76,.45,16,1),(5.4,.22,26,2),(8.9,.1,40,.5)))
    s[:60] *= np.linspace(0,1,60); return s
def noise(d, lo, hi):
    n = np.fft.rfft(rng.standard_normal(int(R*d))); f = np.fft.rfftfreq(int(R*d), 1/R); n[(f<lo)|(f>hi)] = 0; s = np.fft.irfft(n, int(R*d)); return s/np.abs(s).max()
def mix(*xs):
    n = max(int(o*R)+len(x) for o, x in xs); s = np.zeros(n)
    for o, x in xs: s[int(o*R):int(o*R)+len(x)] += x
    return s
def pluck(f, d, br=.5): # Karplus-Strong tel (kanun/baglama tadinda)
    n = int(R/f); buf = rng.uniform(-1,1,n); buf = np.convolve(np.concatenate([buf,buf]), np.ones(3)/3, 'same')[:n]; N = int(R*d); o = np.empty(N)
    k = 0
    while k < N:
        m = min(n, N-k); o[k:k+m] = buf[:m]; buf = .996*(br*buf+(1-br)*np.roll(buf,1)); k += n
    o *= np.exp(-T(d)[:N]*1.6); o[-400:] *= np.linspace(1,0,400); return o
def reverb(s, wet=.18):
    o = np.concatenate([s, np.zeros(int(R*.5))]); b = o.copy()
    for d, g in ((.031,.5),(.047,.42),(.071,.34),(.113,.24),(.173,.16)): k = int(R*d); o[k:] += wet*2*g*b[:-k]
    return o
ONLY = sys.argv[2].split(',') if len(sys.argv) > 2 else None # python make.py <klasor> stone,lock
def write(name, s, pk=.8):
    if ONLY and name not in ONLY: return
    s = np.nan_to_num(s); s = s/np.abs(s).max()*pk; p = f'{OUT}/{name}'; raw = (s*32767).astype('<i2').tobytes()
    subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar',str(R),'-ac','1','-i','-','-c:a','libvorbis','-q:a','4',p+'.ogg'], input=raw, check=True)
HIC = [0,1,4,5,7,8,11,12] # hicaz dizisi
C5 = 523.25; st = lambda n, b=C5: b*2**(n/12)
MAJ = [0,2,4,7,9,12,14,16,19,21]
for i in range(8): f = st(MAJ[i]); write(f'pop{i}', reverb(mix((0,glass(f,.4)),(.012,glass(f*1.5,.3)*.5),(0,noise(.05,2500,9000)*np.linspace(1,0,int(R*.05))*.35))), .62)
t = T(.16); write('swap', noise(.16,500,3200)*np.sin(np.pi*t/.16)**2, .32)
write('no', mix((0,np.sin(2*np.pi*190*T(.12))*np.exp(-T(.12)*22)),(.1,np.sin(2*np.pi*150*T(.16))*np.exp(-T(.16)*20))), .5)
write('line', reverb(mix((0,noise(.4,700,8000)*np.exp(-T(.4)*8)*np.linspace(.4,1,int(R*.4))),(0,glass(C5*2,.5)*.8),(.05,glass(C5*3,.4)*.5),(.1,glass(C5*4,.4)*.3))), .7)
t = T(.7); write('boom', reverb(np.sin(2*np.pi*(150*np.exp(-t*7)+42)*t)*np.exp(-t*6)+.35*noise(.7,200,5000)*np.exp(-t*11)), .85)
write('prism', reverb(mix(*[(i*.045,glass(st(MAJ[i]+12),.6)*.7) for i in range(9)])), .7)
t = T(.42); f = 1500+700*np.sin(2*np.pi*11*t)+900*t; write('bird', reverb(np.sin(2*np.pi*np.cumsum(f)/R)*np.sin(np.pi*t/.42)**1.5*(.6+.4*np.sin(2*np.pi*22*t))), .42)
write('make', reverb(mix((0,glass(st(12),.5)),(.07,glass(st(16),.5)),(.14,glass(st(19),.6)))), .6)
write('ash', noise(.22,300,2600)*np.exp(-T(.22)*17), .42)
write('goal', glass(st(24),.35), .35)
write('tap', glass(st(7),.16,2.4), .4)
write('coin', mix((0,glass(st(28),.3)),(.07,glass(st(33),.4))), .45)
write('hammer', mix((0,noise(.08,300,1800)*np.exp(-T(.08)*40)),(.01,glass(st(5),.35)),(.03,noise(.25,3000,9000)*np.exp(-T(.25)*15)*.5)), .75)
write('shuffle', reverb(mix(*[(i*.05,glass(st(MAJ[(i*3)%8]),.2)*.6) for i in range(8)])), .5)
write('win', reverb(mix(*[(o,mix((0,pluck(st(n,261.63),1.2)),(0,.5*glass(st(n+12),.8)))) for o, n in ((0,0),(.14,4),(.28,7),(.42,12),(.62,11),(.74,12),(.74,4),(.74,7))]), .25), .8)
write('lose', reverb(mix((0,pluck(st(7,261.63),.9)),(.22,pluck(st(5,261.63),.9)),(.44,pluck(st(1,261.63),.9)),(.7,pluck(st(0,261.63),1.3))), .25), .7)
write('rip', mix((0,noise(.5,900,5200)*np.linspace(.2,1,int(R*.5))),(.5,pluck(110,.8)*2),*[(.62+i*.07,glass(st(MAJ[9-i]),.4)*.7) for i in range(9)]), .75)
write('stone', reverb(mix((0,noise(.12,120,1500)*np.exp(-T(.12)*30)),(.015,noise(.3,900,6000)*np.exp(-T(.3)*16)*.55),*[(.05+i*.035,noise(.05,500,3500)*np.exp(-T(.05)*70)*.4) for i in range(5)]),.1), .7)
write('lock', reverb(mix((0,noise(.03,2000,9000)*np.exp(-T(.03)*120)),(.0,glass(st(17),.25,1.6)*.5),(.07,noise(.03,1500,8000)*np.exp(-T(.03)*120)),(.07,glass(st(22),.4)*.6))), .5)
t = T(.34); write('puff', noise(.34,200,1700)*np.sin(np.pi*(t/.34)**.45)**2, .4)
write('chest', reverb(mix((0,noise(.2,150,900)*np.sin(np.pi*T(.2)/.2)*.5),*[(.14+i*.05,glass(st(MAJ[i+2]+12),.45)*.6) for i in range(5)])), .6)
def meow(d, f0, f1, f2): # kaynak-suzgec: gir + formant
    t = T(d); u = t/d; f = np.where(u<.35, f0+(f1-f0)*np.sin(np.pi/2*u/.35), f1+(f2-f1)*(np.maximum(0,u-.35)/.65)**1.4); ph = 2*np.pi*np.cumsum(f*(1+.012*np.sin(2*np.pi*6*t)))/R; s = np.zeros_like(t)
    F1 = 500+650*np.sin(np.pi*u)**.8; F2 = 2300-900*u
    for h in range(1, 22): fh = f*h; s += np.sin(ph*h)*(np.exp(-((fh-F1)/260)**2)+.55*np.exp(-((fh-F2)/420)**2)+.03/h)
    return s*np.minimum(1,u/.12)*np.minimum(1,(1-u)/.3)
write('meow', meow(.62,480,760,430), .5); write('meow_short', meow(.3,620,860,640), .45); write('meow_shock', meow(.5,700,1180,900), .5)
t = T(.9); g = np.sin(2*np.pi*np.cumsum(120+25*np.sin(2*np.pi*4.6*t)-30*t)/R); write('kem', reverb(np.tanh(3*g)*np.abs(np.sin(2*np.pi*2.4*t))*np.exp(-t*.6), .3), .5)
# muzik: 16 olculuk neseli hicaz ezgi, 9/8 degil sakin 4/4, dongu bir sarkinin tam boyu
bpm = 96; b = 60/bpm; base = 220.0
A1 = [(0,7,1),(1,8,.5),(1.5,7,.5),(2,5,1),(3,4,1),(4,5,1),(5,4,.5),(5.5,1,.5),(6,0,2)]
A2 = [(0,0,1),(1,4,1),(2,5,.5),(2.5,7,.5),(3,8,1),(4,7,1.5),(5.5,5,.5),(6,7,2)]
B1 = [(0,12,1),(1,11,.5),(1.5,8,.5),(2,7,1),(3,8,1),(4,7,.5),(4.5,5,.5),(5,4,1),(6,5,2)]
B2 = [(0,7,1),(1,5,.5),(1.5,4,.5),(2,5,1),(3,1,1),(4,4,.5),(4.5,1,.5),(5,0,3)]
song = [A1,A2,A1,B2,B1,B2,B1,B2]; ev = []
for k, ph in enumerate(song):
    for o, n, d in ph:
        ev.append(((k*8+o)*b, .9*pluck(st(n,base*2),max(.6,d*b*1.6))))
        if k >= 4 and o == int(o): ev.append(((k*8+o)*b, .16*glass(st(n+12,base*2),.6)))
CH = [(0,7),(0,7),(5,12),(0,7),(1,8),(5,12),(1,8),(0,7)]
for m in range(16):
    r, q = CH[m % 8]
    for beat in range(4):
        ev.append(((m*4+beat)*b, (.75 if beat == 0 else .4)*pluck(st(r if beat%2==0 else q, base/2), 1.1, .5)))
        ev.append(((m*4+beat+.5)*b, .22*pluck(st(q, base), .5)))
        d = T(.12); ev.append(((m*4+beat)*b, (.35 if beat in (0,) else .16)*np.sin(2*np.pi*(95 if beat==0 else 210)*np.exp(-d*9)*d)*np.exp(-d*26)))
L = int(64*b*R); s = np.zeros(L+R*3)
for o, x in ev: i = int(o*R); s[i:i+len(x)] += x
s = reverb(s, .16); tail = s[L:]; s = s[:L]; s[:len(tail)] += tail # dikissiz dongu
write('music', s, .6)
