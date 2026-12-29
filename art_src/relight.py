"""Turns the flat drawings into lit, rounded, textured pictures.

python3 relight.py <in dir> <assets dir> [name prefix ...]
Outlines split a drawing into parts. Each part is inflated into a rounded height field and lit
from the upper left, with fabric or stone grain, glossy highlights, a cool rim light and soft
coloured outlines instead of black ones.
"""
import sys, os, glob
import numpy as np, cv2
INK = np.array([0x2e, 0x12, 0x17], np.float32)  # BGR
L = np.array([-.45, -.68, .58]); L /= np.linalg.norm(L)
H = L + np.array([0, 0, 1.]); H /= np.linalg.norm(H)


def noise(h, w, cells, seed, wrap=False):
    r = np.random.default_rng(seed); out = np.zeros((h, w), np.float32); amp = 1.; tot = 0
    for c in cells:
        gw, gh = max(2, round(w / c)), max(2, round(h / c))
        g = r.random((gh, gw)).astype(np.float32)
        if wrap: g = np.concatenate([g[:, -2:], g, g[:, :2]], 1)
        k = cv2.resize(g, (round(w * g.shape[1] / gw), h), interpolation=cv2.INTER_CUBIC)
        if wrap: o = round(2 * w / gw); k = k[:, o:o + w]
        out += amp * k[:h, :w]; tot += amp; amp *= .6
    return out / tot - .5


def light(rgb, a, radius, bump=0., gloss=.25, seed=1, soft=1.2, wrap=False, rim=.35, ink_keep=.42, near_ink=34):
    """rgb: float BGR 0..255, a: 0..1"""
    h, w = a.shape
    if wrap: rgb = np.concatenate([rgb[:, -200:], rgb, rgb[:, :200]], 1); a = np.concatenate([a[:, -200:], a, a[:, :200]], 1)
    dist_ink = np.linalg.norm(rgb - INK, axis=2)
    ink = (dist_ink < near_ink) & (a > .3)
    solid = ((a > .5) & ~ink).astype(np.uint8)
    d = cv2.distanceTransform(solid, cv2.DIST_L2, 5)
    t = np.clip(d / radius, 0, 1); z = np.sqrt(1 - (1 - t) ** 2) * radius * .8
    # the whole silhouette adds a broad roundness on top of each part
    ds = cv2.distanceTransform((a > .5).astype(np.uint8), cv2.DIST_L2, 5)
    ts = np.clip(ds / (radius * 2.6), 0, 1); z += np.sqrt(1 - (1 - ts) ** 2) * radius * .9
    z = cv2.GaussianBlur(z.astype(np.float32), (0, 0), soft * 2)
    hh, ww = a.shape
    n = noise(hh, ww, [26, 11, 5, 2.4], seed)
    if bump: z = z + n * bump * 6
    gx, gy = cv2.Sobel(z, cv2.CV_32F, 1, 0, ksize=3) / 8, cv2.Sobel(z, cv2.CV_32F, 0, 1, ksize=3) / 8
    nz = 1 / np.sqrt(gx * gx + gy * gy + 1); nx, ny = -gx * nz, -gy * nz
    dif = np.clip(nx * L[0] + ny * L[1] + nz * L[2], 0, 1)
    sp = np.clip(nx * H[0] + ny * H[1] + nz * H[2], 0, 1) ** 26
    back = np.clip(nx * .75 + ny * .35, 0, 1) ** 2
    # outlines take the colour of the part next to them
    col = rgb.copy(); m = ink.astype(np.uint8)
    w0 = cv2.GaussianBlur((1 - m) * a.astype(np.float32), (0, 0), 5) + 1e-4
    near = np.dstack([cv2.GaussianBlur(col[..., c] * (1 - m) * a, (0, 0), 5) / w0 for c in range(3)]).astype(np.float32)
    f = cv2.GaussianBlur(m.astype(np.float32), (0, 0), soft * .7)[..., None]
    col = col * (1 - f) + (near * ink_keep * .75 + INK * .3) * f
    sh = (.46 + .72 * dif)[..., None]
    warm = np.array([.93, 1., 1.05]); cool = np.array([1.14, .98, .9])
    out = col * sh * (warm * dif[..., None] + cool * (1 - dif[..., None]))
    out += (sp * gloss * 255 * (1 - f[..., 0]))[..., None] * np.array([.96, 1, 1])
    out += (back * rim * 70)[..., None] * np.array([1.25, .9, .62])
    out *= (1 + n * .16)[..., None]
    g = out.mean(2, keepdims=True); out = g + (out - g) * .93
    if wrap: out = out[:, 200:-200]
    return np.clip(out, 0, 255)


def save(p, rgb, a=None, q=90):
    o = rgb if a is None else np.dstack([rgb, a * 255])
    cv2.imwrite(p, np.clip(o, 0, 255).astype(np.uint8), [cv2.IMWRITE_WEBP_QUALITY, q])


def one(f, out):
    n = os.path.basename(f)[:-4]; i = cv2.imread(f, -1); k = n[:2]
    rgb = i[..., :3].astype(np.float32); a = i[..., 3].astype(np.float32) / 255 if i.shape[2] == 4 else np.ones(i.shape[:2], np.float32)
    s = sum(map(ord, n))
    if k == 'o_':
        armor = any(x in n for x in ('ice', 'king', 'knight', 'gold', 'robot', 'royal', 'galaxy', 'samurai', 'titan', 'mecha', 'racer', 'dragon', 'demon', 'fire', 'viking', 'pharaoh', 'phoenix'))
        save(f'{out}/outfits/{n}.webp', light(rgb + 14 * (1 - rgb / 255), a, 20, .1 if armor else .2, .7 if armor else .16, s, near_ink=30, ink_keep=.6), a, 95)
    elif k == 'p_': save(f'{out}/props/{n}.webp', light(rgb, a, 16, .7 if n[2:] in ('boulder', 'stal', 'pillar', 'crate', 'portal', 'chest', 'idol', 'cart', 'ore', 'cage') else .1, .5, s), a, 95)
    elif k == 'w_': save(f'{out}/weapons/{n}.webp', light(rgb, a, 11, .08, .85, s, 1.), a, 95)
    elif k in ('m_', 'b_'): u = i.shape[1] / 640; save(f'{out}/mobs/{n}.webp', light(rgb, a, 7 * u * 1.25, .6, .28, s, .28 * u + .3), a, 92)
    else:
        kind, reg = n.split('_', 1); h, w = a.shape
        if kind == 'sky':
            g = noise(h, w, [420, 200, 90, 40], s); o = rgb * (1 + g * .22)[..., None]
            o = cv2.GaussianBlur(o, (0, 0), 2.2) * .75 + o * .25
        else:
            r = {'far': 60, 'mid': 34, 'gnd': 26}[kind]
            o = light(rgb, a, r, {'far': .5, 'mid': 1., 'gnd': 1.5}[kind], .05, s, 1.6, True, .15, .55)
            fine = noise(h, w, [7, 3.2, 1.7], s + 9, True); o *= (1 + fine * {'far': .2, 'mid': .34, 'gnd': .5}[kind])[..., None]
            sky = cv2.imread(os.path.join(os.path.dirname(f), f'sky_{reg}.png'))
            haze = sky[int(sky.shape[0] * .45):int(sky.shape[0] * .6)].reshape(-1, 3).mean(0)
            if kind != 'gnd':     # distance and ground mist
                y = np.linspace(0, 1, h)[:, None, None]
                m = ({'far': .34, 'mid': .06}[kind] + np.clip((y - .35) * 1.3, 0, .32) * {'far': 1, 'mid': .6}[kind])
                o = o * (1 - m) + haze * 1.05 * m
                if kind == 'far': o = cv2.GaussianBlur(o, (0, 0), 1.6)
            else: y = np.linspace(0, 1, h)[:, None, None]; o *= 1.06 - .55 * y
        save(f'{out}/stage/{n}.webp', o, None if kind == 'sky' else a, 86)
    print(n, flush=True)


if __name__ == '__main__':
    from concurrent.futures import ProcessPoolExecutor
    cv2.setNumThreads(1)
    fs = [f for f in sorted(glob.glob(sys.argv[1] + '/*.png')) if os.path.basename(f).split('_')[0] in 'o w m b p sky far mid gnd'.split() and (len(sys.argv) < 4 or any(os.path.basename(f).startswith(x) for x in sys.argv[3:]))]
    with ProcessPoolExecutor(4) as e: list(e.map(one, fs, [sys.argv[2]] * len(fs)))
