# Bande-son de la pub (120 bpm, djembé + balafon + basse, tout est synthétisé). python son.py <sortie.wav>
import os, sys, math, random, subprocess, wave, struct
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.join(here, '..', '..')
src = open(os.path.join(root, 'art_src', 'audio.py'), encoding='utf8').read().split("b = buf(.14)")[0]
exec(compile(src.replace('__file__', repr(os.path.join(root, 'art_src', 'audio.py'))), 'audio', 'exec'))
random.seed(11); D = 30; b = buf(D)

def drum(t0, f, v, dec, slap=0):
    s0 = int(t0 * SR)
    for i in range(int(SR * .45)):
        if s0 + i >= len(b): break
        t = i / SR
        b[s0 + i] += v * math.sin(6.2832 * (f * t + f * .9 * (1 - math.exp(-28 * t)) / 28)) * math.exp(-dec * t)
    if slap: noise(b, t0, slap, 60, .3)
def dbass(t0, f, v):
    s0 = int(t0 * SR)
    for i in range(int(SR * .45)):
        if s0 + i >= len(b): break
        t = i / SR
        b[s0 + i] += v * (math.sin(6.2832 * f * t) + .3 * math.sin(12.566 * f * t)) * math.exp(-5 * t) * min(1, i / 80)

S = .125
prog = [(3, [15, 19, 22]), (10, [14, 17, 22]), (0, [12, 15, 19]), (8, [15, 20, 24])]
patt = [1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 1, 1, 0]
mel = [22, 0, 24, 22, 0, 19, 0, 17, 19, 0, 22, 0, 19, 17, 15, 0, 17, 0, 19, 22, 0, 24, 0, 27, 24, 0, 22, 0, 19, 0, 22, 0]
drum(.5, 58, 1.1, 6, .5)                       # impact d'ouverture
for k in range(4): noise(b, .1 + k * .1, .05 + .05 * k, 40)
for bar in range(15):
    t = bar * 2.0; r, ch = prog[bar % 4]
    if bar == 14: # accord final
        drum(28, 58, 1.1, 5, .5)
        for i, s in enumerate(ch0 := [15, 19, 22, 27, 31]): balafon(b, 28 + i * .06, N(s), .42, 2.6)
        dbass(28, N(3 - 24), .7); break
    calm = bar == 9 # le créateur : la musique respire
    for s in range(16):
        x = t + s * S
        if x < .95: continue
        if not calm:
            if s % 4 == 0: drum(x, 52, .62, 9)
            if s in (3, 6, 11, 14): drum(x, 190, .22, 16, .10)
            if s in (4, 12): drum(x, 250, .26, 22, .26)
            if s in (7, 15) and bar % 2: drum(x, 230, .16, 24, .14)
        noise(b, x, .085 if s % 4 == 2 else .04, 60)
        if s in (0, 3, 6, 10, 13): dbass(x, N(r - 24 + (7 if s == 10 else 0)), .36)
        if patt[s]: balafon(b, x, N(ch[(s + bar) % 3] - 12), .15, 7)
        m = mel[(bar % 2) * 16 + s]
        if m and bar % 4 != 3: balafon(b, x, N(m), .24, 5)
for cut in (4, 8.5, 13.5, 18.25, 21, 26.5):    # souffle des rideaux
    n0 = int((cut - .3) * SR); y = 0
    for i in range(int(.6 * SR)):
        e = math.sin(math.pi * i / (.6 * SR)) ** 2; y += (.05 + .35 * e) * (random.uniform(-1, 1) - y); b[n0 + i] += .55 * e * y
tmp = sys.argv[1] + '.musique.wav'; m = max(map(abs, b))
with wave.open(tmp, 'wb') as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes(b''.join(struct.pack('<h', int(.8 * 32767 * math.tanh(1.5 * x / m))) for x in b))

V = [.4, 4.12, 8.7, 13.55, 18.6, 21.15, 26.7]  # départ de chaque réplique
fx = [('select', .47, .8), ('win', .72, .22)] + [('match', t, .30) for t in (4.12, 4.64, 5.13, 5.71)] + [('shuffle', 6.75, .5)]
for a, z in [(9.35, 10.05), (10.2, 10.55), (10.55, 10.9), (10.88, 11.22), (11.15, 11.48), (11.4, 11.72), (11.62, 11.94), (11.82, 12.14)]:
    fx += [('select', a, .45), ('select', a + (z - a) * .45, .45), ('match', z, .38)]
fx += [('win', 12.25, .40)] + [('hint', t, .4) for t in (13.62, 14.95, 15.72, 16.4)] + [('match', 18.7, .25), ('hint', 21.2, .4)]
fx += [('match', t, .4) for t in (24.36, 25.05, 25.68)] + [('win', 26.65, .3), ('button', 28.15, .6)]
A = ['-i', tmp]; F = ''; vs = ''; es = ''
for i, t in enumerate(V):
    A += ['-i', os.path.join(here, 'voix', f'p{i + 1}.wav')]
    F += f'[{i + 1}]aresample=48000,adelay={int(t * 1000)}:all=1[v{i}];'; vs += f'[v{i}]'
for j, (n, t, g) in enumerate(fx):
    A += ['-i', os.path.join(root, 'assets', 'audio', n + '.wav')]
    F += f'[{j + 8}]aresample=48000,volume={g},adelay={int(t * 1000)}:all=1[e{j}];'; es += f'[e{j}]'
F += (f'{vs}amix={len(V)}:normalize=0,highpass=85,equalizer=f=180:t=q:w=1:g=2,equalizer=f=3200:t=q:w=1.2:g=3.5,'
      'acompressor=threshold=-22dB:ratio=3.5:attack=6:release=90:makeup=2.6,aecho=.9:.9:28|43:.08|.05,apad,atrim=0:30,asplit=2[v][key];[v]volume=4dB,alimiter=limit=.85:level=0[vo];'
      f'{es}amix={len(fx)}:normalize=0,apad,atrim=0:30[fx];[0]aresample=48000,volume=.55[mu];[mu][fx]amix=2:normalize=0[bed];'
      '[bed][key]sidechaincompress=threshold=.035:ratio=2.6:attack=12:release=260[duck];'
      '[duck]asplit=2[d1][d2];[vo]asplit=2[o1][o2];[d1][o1]amix=2:normalize=0,pan=stereo|c0=c0|c1=c0,loudnorm=I=-14:TP=-1.5:LRA=9,afade=t=out:st=29.4:d=0.6,atrim=0:30[o]')
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', *A, '-filter_complex', F, '-map', '[o]', '-ar', '48000', sys.argv[1], '-map', '[d2]', sys.argv[1] + '.fond.wav', '-map', '[o2]', sys.argv[1] + '.voix.wav'], check=True)
os.remove(tmp)
