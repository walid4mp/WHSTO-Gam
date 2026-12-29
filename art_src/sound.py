"""Synthesises every sound added in 0.3: python3 sound.py <assets/audio>. Needs numpy and ffmpeg."""
import sys, os, wave, subprocess, tempfile
import numpy as np
O = sys.argv[1]; R = 44100; rng = np.random.default_rng(11); T = lambda d: np.arange(int(R * d)) / R

def band(x, lo, hi):
    f = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / R)
    return np.fft.irfft(f * (1 / (1 + (lo / np.maximum(q, 1)) ** 4)) * (1 / (1 + (q / hi) ** 4)), len(x))
def nz(d, lo=20, hi=20000): x = band(rng.standard_normal(int(R * d)), lo, hi); return x / np.abs(x).max()
def env(d, a, k): t = T(d); return np.minimum(t / max(a, 1e-4), 1) * np.exp(-k * t)
def osc(f, d, h=(1,), vib=0, vf=5):
    t = T(d); f = (np.geomspace(f[0], f[1], len(t)) if isinstance(f, tuple) else np.full(len(t), float(f))) * (1 + vib * np.sin(2 * np.pi * vf * t))
    p = 2 * np.pi * np.cumsum(f) / R; return sum(a * np.sin(p * (i + 1)) for i, a in enumerate(h))
def mix(*xs):
    o = np.zeros(max(int(s * R) + len(x) for s, x in xs))
    for s, x in xs: i = int(s * R); o[i:i + len(x)] += x
    return o
def rev(x, d=.5, wet=.25, lo=150, hi=5000):
    ir = nz(d, lo, hi) * np.exp(-6 * T(d) / d); n = len(x) + len(ir)
    w = np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(ir, n), n); o = np.zeros(n); o[:len(x)] = x
    return o + w / np.abs(w).max() * np.abs(x).max() * wet
def sat(x, g=2.): return np.tanh(x / np.abs(x).max() * g)
def growl(f0, f1, d, rough, form, k=3):
    s = osc((f0, f1), d, [1 / (i + 1) for i in range(22)], .02, 6) * (1 + rough * nz(d, 20, 70))
    return sat(sum(band(s, c * .8, c * 1.25) * g for c, g in form) + nz(d, 400, 3000) * .15, 1.6) * env(d, .05, k)
def wav(n, x, v=.8):
    x = x / np.abs(x).max() * v; f = int(.01 * R); x[-f:] *= np.linspace(1, 0, f)
    with wave.open(f'{O}/{n}.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype('<i2').tobytes())
def ogg(n, x, v=.7, q=4):
    x = x / np.abs(x).max() * v; p = tempfile.mktemp('.wav')
    with wave.open(p, 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', p, '-c:a', 'libvorbis', '-q:a', str(q), f'{O}/{n}.ogg'], check=True); os.remove(p)
def shot(d, body, crack, k, tail=.4, wet=.35): return rev(sat(nz(d, 900, 9000) * env(d, .0005, k * 1.6) * crack + nz(d, 60, 900) * env(d, .001, k) * body + osc((body * 130, 42), d) * env(d, .001, k * .8), 2.6), tail, wet, 100, 3500)

wav('gun', shot(.22, .9, 1, 26)); wav('smg', shot(.14, .6, 1, 40, .25, .2)); wav('sniper', shot(.5, 1.5, 1.3, 11, 1.1, .6)); wav('shotgun', shot(.42, 1.7, 1.1, 13, .7, .5))
wav('boom', rev(sat(nz(1.2, 25, 500) * env(1.2, .002, 4) * 1.5 + nz(1.2, 400, 5000) * env(1.2, .001, 12) + osc((110, 26), 1.2) * env(1.2, .002, 4), 3), 1.1, .4, 40, 1500), .9)
wav('rocket', mix((0, nz(.7, 200, 4000) * env(.7, .03, 4)), (0, osc((90, 190), .5, (1, .5, .3)) * env(.5, .02, 5) * .6)))
wav('flame', nz(.35, 120, 2600) * env(.35, .05, 5) * (1 + .5 * nz(.35, 8, 30)))
wav('laser', rev(osc((2600, 280), .24, (1, .5, .4, .2)) * env(.24, .001, 12) + nz(.24, 2000, 9000) * env(.24, .001, 40) * .4, .3, .2)); wav('plasma', rev(osc((880, 150), .4, (1, .7, .5, .3), .12, 34) * env(.4, .004, 8), .4, .3)); wav('saber', osc((210, 330), .32, (1, .6, .5, .4, .3), .05, 26) * env(.32, .05, 6) + nz(.32, 800, 6000) * env(.32, .06, 11) * .3)
wav('slash', nz(.2, 1400, 9000) * np.exp(-((T(.2) - .055) / .032) ** 2) + osc((3200, 2600), .2, (1, .6, .5)) * env(.2, .03, 22) * .12); wav('swing', nz(.24, 300, 2600) * np.exp(-((T(.24) - .08) / .045) ** 2))
wav('hit', sat(nz(.16, 90, 1500) * env(.16, .001, 30) + osc((190, 60), .16) * env(.16, .001, 20) + nz(.16, 2000, 8000) * env(.16, .001, 70) * .5, 2.2)); wav('clang', rev(sum(osc(f, .6) * env(.6, .001, k) for f, k in ((1130, 8), (1870, 11), (2790, 13), (4210, 18))) + nz(.6, 3000, 9000) * env(.6, .001, 60), .4, .2))
for i in range(2): wav(f'step{i}', nz(.09, 100, 1300 + i * 500) * env(.09, .002, 50) + osc((95, 60), .09) * env(.09, .001, 45) * .7, .4)
wav('land', nz(.18, 60, 900) * env(.18, .002, 24) + osc((110, 48), .18) * env(.18, .001, 20), .6); wav('spike', rev(nz(.25, 2500, 9000) * env(.25, .001, 26) + osc((2400, 3100), .25, (1, .5)) * env(.25, .002, 18) * .5, .25, .2)); wav('saw', sat(osc(420, .5, [1 / (i + 1) for i in range(12)], .03, 40) + nz(.5, 2500, 9000) * .8) * np.sin(np.pi * T(.5) / .5) ** 1.2, .5)
wav('rock', rev(mix((0, nz(.5, 40, 700) * env(.5, .003, 9)), (.09, nz(.2, 200, 2500) * env(.2, .002, 24) * .6), (.2, nz(.2, 200, 2000) * env(.2, .002, 26) * .4)), .6, .3)); wav('spring', osc((180, 620), .35, (1, .5, .3), .06, 22) * env(.35, .004, 8))
wav('portal', rev(osc((160, 900), .7, (1, .4, .3), .05, 9) * np.sin(np.pi * T(.7) / .7) + nz(.7, 500, 5000) * np.sin(np.pi * T(.7) / .7) ** 2 * .4, .8, .5)); wav('chest', rev(mix((0, nz(.12, 100, 1200) * env(.12, .002, 28)), (.05, osc((120, 210), .3, [1 / (i + 1) for i in range(9)], .06, 17) * env(.3, .05, 6) * .3), *[(.3 + i * .08, osc(f, .4, (1, .3)) * env(.4, .002, 9) * .5) for i, f in enumerate((784, 988, 1175, 1568))]), .5, .3))
wav('gem', rev(mix(*[(i * .055, osc(f, .5, (1, .25, .15)) * env(.5, .001, 11)) for i, f in enumerate((1568, 2093, 2637, 3136))]), .6, .35)); wav('tick', nz(.03, 1500, 7000) * env(.03, .0005, 160) + osc(1900, .03) * env(.03, .0005, 150), .5)
wav('jackpot', rev(mix(*[(i * .09, osc(f, .55, (1, .5, .3, .2)) * env(.55, .003, 6)) for i, f in enumerate((523, 659, 784, 1047, 784, 1047, 1319, 1568))]), .7, .3)); wav('kiss', mix((0, osc((900, 2300), .06, (1, .4)) * env(.06, .01, 30)), (.05, nz(.05, 1500, 7000) * env(.05, .001, 90) * .7), (.12, osc(1319, .5, (1, .2)) * env(.5, .01, 8) * .35), (.2, osc(1760, .5, (1, .2)) * env(.5, .01, 8) * .3)), .55)
wav('chat', mix(*[(i * .07, osc((f, f * 1.1), .08, (1, .6, .3)) * env(.08, .01, 25)) for i, f in enumerate((320, 410, 360, 480))]), .4)
F = lambda *a: list(a)
wav('v_zombie', rev(growl(95, 70, 1., .9, F((420, 1), (1050, .5), (2300, .2)), 2.6), .5, .25)); wav('v_beast', rev(growl(120, 62, .8, 1.4, F((300, 1), (750, .8), (1700, .4)), 3.2), .6, .3)); wav('v_goblin', growl(260, 190, .35, .8, F((800, 1), (1700, .8), (2900, .4)), 7))
wav('v_ghost', rev(osc((330, 560), 1.1, (1, .15, .1), .05, 6) * np.sin(np.pi * T(1.1) / 1.1) + nz(1.1, 500, 1500) * np.sin(np.pi * T(1.1) / 1.1) * .25, 1.2, .8)); wav('v_bat', mix(*[(i * .07, osc((3800, 2700), .06, (1, .5)) * env(.06, .003, 40)) for i in range(4)]), .45); wav('v_bug', nz(.45, 2500, 9000) * env(.45, .03, 7) * (1 + np.sign(osc(38, .45))) , .45)
wav('v_robot', mix(*[(i * .09, np.sign(osc(f, .08)) * env(.08, .003, 14)) for i, f in enumerate((440, 330, 660, 220))]), .35); wav('v_bones', mix(*[(q, nz(.04, 900, 5000) * env(.04, .0005, 90)) for q in (0, .05, .09, .17, .21, .28)]), .6); wav('v_slime', osc((160, 420), .25, (1, .4), .2, 24) * env(.25, .02, 9), .6)
wav('roar', rev(growl(150, 48, 1.7, 1.5, F((260, 1.2), (620, 1), (1400, .5), (2800, .2)), 1.7), 1.3, .45), .92); wav('hurt', growl(230, 140, .28, .4, F((650, 1), (1150, .7), (2500, .2)), 9)); wav('door', rev(nz(.7, 50, 600) * env(.7, .1, 4) + osc((70, 55), .7, [1 / (i + 1) for i in range(8)]) * env(.7, .08, 5), .6, .3))

# --- looping ambience, 16 s ---
D = 16
def loop(x, f=1.5): n = int(D * R); k = int(f * R); x = x[:n + k].copy(); w = np.linspace(0, 1, k); x[:k] = x[:k] * w + x[n:n + k] * (1 - w); return x[:n]
L = D + 1.5
wind = lambda lo, hi, dep: nz(L, lo, hi) * (1 - dep + dep * np.interp(T(L), np.linspace(0, L, 12), rng.random(12)))
def drops(n, make): return mix((0, np.zeros(int(L * R))), *[(rng.uniform(0, L - 2), make()) for _ in range(n)])[:int(L * R)]
bird = lambda: mix(*[(i * .13, osc((rng.uniform(2300, 3900), rng.uniform(2300, 4200)), .1, (1, .2)) * np.sin(np.pi * T(.1) / .1)) for i in range(rng.integers(2, 6))]) * rng.uniform(.15, .5)
drip = lambda: rev(osc((rng.uniform(700, 1500), rng.uniform(1500, 2400)), .07) * env(.07, .002, 45), 1.2, .6) * rng.uniform(.3, 1)
frog = lambda: np.sign(osc(rng.uniform(90, 130), .3)) * (1 + np.sin(2 * np.pi * 28 * T(.3))) * np.sin(np.pi * T(.3) / .3) * .12
owl = lambda: rev(mix((0, osc((420, 380), .3) * np.sin(np.pi * T(.3) / .3)), (.45, osc((420, 360), .5) * np.sin(np.pi * T(.5) / .5))), 1., .5) * .35
bub = lambda: osc((rng.uniform(80, 160), rng.uniform(200, 380)), .2) * np.sin(np.pi * T(.2) / .2) * .8
siren = lambda: rev(osc((500, 760), 2., (1, .2), .1, .6) * np.sin(np.pi * T(2.) / 2), 1.5, .8) * .1
for n, x in dict(forest=wind(200, 1400, .6) * .25 + drops(22, bird), desert=wind(150, 900, .9), swamp=wind(100, 500, .5) * .3 + drops(16, frog) + drops(8, drip) * .4, ice=wind(400, 2600, .95), cave=wind(50, 240, .5) * .5 + drops(18, drip),
    city=wind(60, 420, .4) * .7 + drops(2, siren), grave=wind(180, 800, .9) * .6 + drops(4, owl), volcano=wind(30, 190, .4) + drops(24, bub) * .5, sky=wind(300, 1700, .85), fortress=wind(120, 520, .8) * .6 + drops(5, drip) * .5).items(): ogg('amb_' + n, loop(x), .5, 2)

# --- music ---
M = lambda m: 440 * 2 ** ((m - 69) / 12)
def song(name, bpm, chords, mel, bass, drums, lead, pad=.13, wet=.3):
    b = 60 / bpm; n = int(len(chords) * 4 * b * R); o = np.zeros(n + 3 * R)
    def add(x, s, g): i = int(s * R); o[i:i + len(x)] += x[:len(o) - i] * g
    for i, c in enumerate(chords):
        for m in c:
            d = 4 * b * 1.05; p = (osc(M(m) * .997, d, (1, .5, .33, .2, .12)) + osc(M(m) * 1.004, d, (1, .5, .33, .2, .12))) * np.sin(np.pi * np.minimum(T(d) / d, 1)) ** .5; add(p, i * 4 * b, pad)
        for k, on in enumerate(bass):
            if on: d = b * .48; add(sat(osc(M(c[0] - 12 - (0 if on == 1 else -12)), d, (1, .6, .3, .2)), 1.5) * env(d, .004, 5), (i * 4 + k / 2) * b, .34)
        for k in range(16):
            s = (i * 4 + k / 4) * b
            if drums[0][k % len(drums[0])] == 'x': add(osc((140, 42), .28) * env(.28, .001, 14) + nz(.28, 1000, 5000) * env(.28, .0005, 120) * .2, s, .85)
            if drums[1][k % len(drums[1])] == 'x': add(nz(.22, 300, 7000) * env(.22, .001, 18) + osc((240, 170), .22) * env(.22, .001, 22) * .5, s, .42)
            if drums[2][k % len(drums[2])] == 'x': add(nz(.06, 6000, 16000) * env(.06, .0005, 70), s, .16)
    q = len(mel) and len(chords) * 16 // len(mel)
    for i, m in enumerate(mel):
        if m: d = q * b / 4 * 1.6; add(osc(M(m), d, lead, .006, 5.5) * env(d, .012, 3.2), i * q / 4 * b, .24)
    r = rev(o[:], .9, wet, 200, 5000)[:len(o)]; r[:len(o) - n] += r[n:]; ogg(name, r[:n], .75, 4)
Am, F_, C, G, Dm, E = [57, 60, 64], [53, 57, 60], [60, 64, 67], [55, 59, 62], [50, 53, 57], [52, 56, 59]
song('boss', 164, [Am, Am, F_, E, Am, Dm, F_, E] * 2, [69, 0, 69, 72, 76, 0, 75, 76, 77, 76, 74, 72, 71, 0, 68, 71] * 2 + [81, 0, 79, 77, 76, 74, 72, 0, 74, 0, 77, 76, 80, 76, 71, 68] * 2, [1, 1, 2, 1, 1, 2, 1, 2], ('x.x...x.x.xx..x.', '....x.......x..x', 'x.xxx.xxx.xxx.xx'), (1, .6, .5, .35, .25))
song('cave', 84, [Am, F_, Dm, E] * 3, [69, 0, 0, 72, 0, 71, 0, 0, 65, 0, 69, 0, 68, 0, 0, 0] * 3, [1, 0, 0, 1, 0, 0, 0, 0], ('x.........x.....', '................', '....x.......x...'), (1, .1, .25), .17, .6)
song('war', 138, [Am, C, G, Am, F_, C, E, E] * 2, [69, 0, 72, 74, 76, 0, 76, 79, 77, 76, 74, 71, 72, 0, 69, 0] * 2 + [81, 0, 79, 76, 77, 0, 74, 72, 71, 0, 74, 76, 80, 0, 76, 0] * 2, [1, 0, 1, 1, 1, 0, 2, 1], ('x...x.x.x...x.x.', '....x.......x.x.', 'x.x.x.x.x.x.x.x.'), (1, .5, .4, .25))
song('waltz', 92, [F_, C, Dm, G, F_, C, G, C] * 2, [72, 76, 79, 77, 76, 72, 74, 0, 77, 76, 74, 71, 74, 79, 76, 0] * 2 + [81, 79, 77, 76, 79, 76, 72, 0, 77, 76, 74, 77, 74, 71, 72, 0] * 2, [1, 0, 2, 0, 2, 0, 2, 0], ('x...............', '................', '........x.......'), (1, .2, .1), .15, .5)

# --- far lands (0.4) ---
chirp = lambda: mix(*[(i * .09, osc((rng.uniform(1500, 2600), rng.uniform(900, 1700)), .08, (1, .4)) * np.sin(np.pi * T(.08) / .08)) for i in range(rng.integers(3, 7))]) * .35
bubble = lambda: osc((rng.uniform(250, 420), rng.uniform(600, 1100)), .12) * np.sin(np.pi * T(.12) / .12) * rng.uniform(.3, .8)
gull = lambda: rev(mix(*[(i * .3, osc((1500, 900), .26, (1, .6, .3), .03, 20) * np.sin(np.pi * T(.26) / .26)) for i in range(3)]), .8, .4) * .25
bell = lambda: rev(osc(rng.choice([1047, 1319, 1568, 2093]), .6, (1, .1, .3)) * env(.6, .002, 7), .9, .5) * .22
pick = lambda: rev(sum(osc(f, .3) * env(.3, .001, 14) for f in (1900, 2750)) + nz(.3, 1500, 6000) * env(.3, .001, 40), 1.3, .6) * rng.uniform(.2, .5)
beep = lambda: rev(osc(rng.choice([660, 880, 1320]), .12, (1, .2)) * np.sin(np.pi * T(.12) / .12), 1.2, .6) * .16
waves = nz(L, 150, 1600) * (.35 + .65 * np.sin(2 * np.pi * T(L) / 8) ** 2)
for n, x in dict(jungle=wind(300, 1200, .5) * .25 + drops(26, chirp) + drops(10, bird), sea=nz(L, 40, 300) * .5 + drops(60, bubble) * .6, pirate=waves * .7 + drops(5, gull), candy=wind(500, 1500, .5) * .15 + drops(16, bell),
    mine=wind(40, 200, .5) * .5 + drops(12, pick) + drops(8, drip) * .5, space=nz(L, 35, 160) * .7 + drops(14, beep)).items(): ogg('amb_' + n, loop(x), .5, 2)
song('sea', 92, [F_, Am, Dm, C] * 3, [69, 0, 72, 0, 76, 0, 74, 72, 0, 69, 0, 72, 77, 0, 76, 0] * 3, [1, 0, 0, 1, 0, 0, 2, 0], ('x.........x.....', '........x.......', 'x...x...x...x...'), (1, .2, .1), .17, .6)
song('pirate', 126, [Am, G, Am, E, Am, G, F_, E] * 2, [69, 69, 71, 72, 71, 69, 67, 0, 69, 72, 76, 76, 74, 72, 71, 0] * 2 + [76, 76, 77, 76, 74, 72, 74, 0, 72, 71, 69, 71, 68, 71, 69, 0] * 2, [1, 0, 2, 1, 0, 2, 1, 2], ('x.....x...x.....', '....x.......x...', 'x.xxx.xxx.xxx.xx'), (1, .7, .45, .3), .13, .3)
song('candy', 140, [C, F_, G, C, Am, F_, G, C] * 2, [79, 0, 76, 79, 84, 0, 81, 79, 77, 0, 74, 77, 83, 0, 79, 0] * 4, [1, 0, 2, 0, 1, 0, 2, 0], ('x...x...x...x...', '....x.......x...', '..x...x...x...x.'), (1, .1, .35, .05, .15), .1, .3)
song('space', 112, [Am, Am, F_, G, Dm, Am, F_, E] * 2, [81, 0, 0, 76, 0, 0, 79, 0, 77, 0, 0, 72, 0, 74, 0, 0] * 4, [1, 1, 2, 1, 1, 1, 2, 1], ('x...x...x...x...', '....x.......x...', '..x...x...x...x.'), (1, .3, .5, .2, .3), .16, .5)
