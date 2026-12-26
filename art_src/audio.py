# Sons et musique originaux (balafon, basse, shaker), synthétisés : python art_src/audio.py
import math, os, random, struct, subprocess, wave
SR = 32000
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'audio')
os.makedirs(OUT, exist_ok=True)
random.seed(4)

def buf(sec): return [0.0] * int(sec * SR)

def balafon(b, t0, f, v=.5, dec=5.0, wrap=False):
    n = int(SR * min(1.4, 6 / dec)); s0 = int(t0 * SR); L = len(b)
    for i in range(n):
        j = s0 + i
        if j >= L:
            if not wrap: break
            j -= L
        t = i / SR
        a = math.sin(6.2832 * f * t) * math.exp(-dec * t) + .35 * math.sin(6.2832 * f * 3.93 * t) * math.exp(-dec * 3.2 * t) + .16 * math.sin(6.2832 * f * 9.2 * t) * math.exp(-dec * 9 * t)
        # calebasse : léger bourdonnement
        a += .10 * math.copysign(1, math.sin(6.2832 * f * t)) * math.exp(-dec * 1.8 * t)
        b[j] += v * a * min(1, i / 40)

def bass(b, t0, f, v=.4):
    s0 = int(t0 * SR); L = len(b)
    for i in range(int(SR * .5)):
        t = i / SR
        b[(s0 + i) % L] += v * math.sin(6.2832 * f * t + 1.2 * math.exp(-30 * t)) * math.exp(-5 * t) * min(1, i / 60)

def noise(b, t0, v, dec, lp=.5, wrap=False):
    s0 = int(t0 * SR); y = 0; L = len(b)
    for i in range(int(SR * 4 / dec)):
        j = s0 + i
        if j >= L:
            if not wrap: break
            j -= L
        x = random.uniform(-1, 1); y += lp * (x - y)
        b[j] += v * (x - y) * math.exp(-dec * i / SR)

def clack(b, t0, v=.6, f=1500):
    s0 = int(t0 * SR)
    for i in range(int(SR * .09)):
        if s0 + i >= len(b): break
        t = i / SR
        b[s0 + i] += v * (math.sin(6.2832 * f * t) * math.exp(-70 * t) + .7 * math.sin(6.2832 * f * 1.87 * t) * math.exp(-95 * t) + .5 * math.sin(6.2832 * f * .43 * t) * math.exp(-55 * t))
    noise(b, t0, v * .5, 260)

def save(name, b, peak=.8):
    m = max(abs(x) for x in b) or 1; k = peak / m
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b''.join(struct.pack('<h', int(x * k * 32767)) for x in b))

N = lambda s: 220 * 2 ** (s / 12)   # demi-tons depuis La3
b = buf(.14); clack(b, 0); save('select', b, .5)
b = buf(.9); clack(b, 0, .8, 1300); clack(b, .025, .5, 1700); balafon(b, .02, N(15), .5); balafon(b, .11, N(22), .55); save('match', b, .7)
b = buf(.25); clack(b, 0, .5, 420); clack(b, .09, .5, 360); save('error', b, .45)
b = buf(.8)
for i in range(14): clack(b, i * .045 + random.uniform(0, .02), random.uniform(.25, .6), random.uniform(1100, 1900))
save('shuffle', b, .6)
b = buf(1.0)
for i, s in enumerate([15, 19, 22]): balafon(b, i * .08, N(s), .4)
save('hint', b, .5)
b = buf(.2); clack(b, 0, .6, 800); save('button', b, .45)
b = buf(2.8)
for i, s in enumerate([10, 12, 15, 17, 19, 22, 24, 27]): balafon(b, i * .1, N(s), .5, 4)
for s in (15, 19, 22, 27): balafon(b, .95, N(s), .45, 3)
save('win', b, .8)

# Musique : 16 mesures, 104 bpm, pentatonique, boucle parfaite
beat = 60 / 104; st = beat / 4; bars = 16
b = buf(bars * 4 * beat)
prog = [(3, [15, 19, 22]), (0, [12, 15, 19]), (8, [15, 20, 24]), (10, [14, 17, 22])]
penta = [10, 12, 15, 17, 19, 22, 24, 27]
patt = [1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 0]
pos = 3
for bar in range(bars):
    root, ch = prog[bar % 4]; t = bar * 4 * beat
    for s in (0, 6, 8, 14): bass(b, t + s * st, N(root - 24 + (7 if s == 14 else 0)), .5)
    for s in range(16):
        if patt[s]: balafon(b, t + s * st, N(ch[(s * 2 + bar) % 3] - 12), .17, 7, True)
        if s % 2 == 0: noise(b, t + s * st, .07 if s % 4 else .035, 55, .5, True)
        if bar % 8 not in (3, 7) and patt[(s + 5) % 16] and random.random() < .62:
            pos = max(0, min(7, pos + random.choice([-2, -1, -1, 1, 1, 2])))
            balafon(b, t + s * st, N(penta[pos]), .3, 4.5, True)
save('music', b, .7)
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', os.path.join(OUT, 'music.wav'), '-c:a', 'libvorbis', '-q:a', '4', os.path.join(OUT, 'music.ogg')], check=True)
os.remove(os.path.join(OUT, 'music.wav'))
print(sorted(os.listdir(OUT)))
