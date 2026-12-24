# Croquis du 24/12/2026 (3e lot pour l'Échiquier) : l'arène des pièces. Le décor vieilli (mousse, fissures, coulures, éclats), le sol en
# échiquier cassé, les souvenirs de gladiateurs et de guerre, et les ennemis : pions gladiateurs, tour en char, idées de fou, cavalier, reine.
#   /home/user/hyper-atelier-3d/.venv/bin/python3 docs/croquis/echiquier_arene.py pion   ->   docs/croquis/rendus/m_ar_pion.png
# Les noms possibles : la liste SCENES, tout en bas, et chaque repère de REPERES.
import echiquier_ruines as er
from echiquier_ruines import *
from mondes_nouveaux import anneau, image, camp, tete_cheval, socle, yeux, _scene_neuve
from mathutils.bvhtree import BVHTree

NB = {**GRIS, "fond": (0.13, 0.12, 0.14), "suie": (0.17, 0.16, 0.19), "terre3": (0.43, 0.42, 0.41), "dalle_b": (0.80, 0.78, 0.74), "dalle_b2": (0.70, 0.68, 0.65), "dalle_n": (0.23, 0.23, 0.28), "dalle_n2": (0.29, 0.29, 0.34), "terre": (0.27, 0.26, 0.27), "terre2": (0.35, 0.34, 0.34),
      "mousse": (0.36, 0.41, 0.31), "mousse2": (0.50, 0.55, 0.42), "lierre": (0.20, 0.25, 0.20), "lierre_clair": (0.36, 0.42, 0.33), "coulure": (0.62, 0.61, 0.58), "coulure_n": (0.30, 0.31, 0.33),
      "fente": (0.17, 0.16, 0.18), "fente_n": (0.40, 0.40, 0.44), "noir": (0.20, 0.20, 0.25), "noir2": (0.35, 0.35, 0.42), "fer": (0.52, 0.54, 0.59), "fer2": (0.35, 0.36, 0.42), "lame": (0.82, 0.85, 0.90), "cuir": (0.33, 0.29, 0.28), "cuir2": (0.24, 0.21, 0.21),
      "tissu": (0.66, 0.64, 0.62), "tissu_n": (0.26, 0.25, 0.30), "corde": (0.62, 0.58, 0.50), "magie": (1.0, 0.80, 0.36, 1.2), "magie2": (1.0, 0.93, 0.72, 1.5), "marque": (0.92, 0.14, 0.12, 0.45), "flamme": (1.0, 0.45, 0.10, 1.2), "flamme2": (1.0, 0.82, 0.30, 1.4)}
ARENE = {**AMBIANCES["g"], "couleur_sol": NB["herbe"]}


# ------------------------------------------------------------------ le temps qui passe : mousse, fissures, coulures, éclats
def ruban(p, pts, normales, larges, couleur, leve=0.02):
    """Une bande plate posée sur une surface (fissure, coulure) : des points, la normale en chaque point, une largeur."""
    bords = []
    for i, (q, n, l) in enumerate(zip(pts, normales, larges)):
        t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized(); c = n.cross(t).normalized() * l / 2; bords.append((q + n * leve - c, q + n * leve + c))
    for (a, b), (d, e), n in zip(bords, bords[1:], normales):
        f = [a, b, e, d]; k = (b - a).cross(d - a)
        if k.dot(n) < 0: f.reverse()
        o = len(p.sommets); p.sommets += f; p.faces.append(([o, o + 1, o + 2, o + 3], couleur, True))


def eclat(p, q, n, r, couleur, h):
    """Un éclat parti : une tache de pierre nue, au bord irrégulier."""
    u = n.orthogonal().normalized(); v = n.cross(u); m = h.randint(5, 7); f = [q + n * 0.025 + (u * math.cos(2 * math.pi * k / m) + v * math.sin(2 * math.pi * k / m)) * r * h.uniform(0.6, 1.15) for k in range(m)]
    o = len(p.sommets); p.sommets += f; p.faces.append((list(range(o, o + m)), couleur, True))


def vieillir(p, mousses=10, fissures=5, coulures=8, eclats=6, t=1.0, graine=1, noirs=("n", "n2", "n3", "dalle_n", "noir", "noir2")):
    """Use toute la pièce : la mousse sur ce qui regarde le ciel, le reste sur les côtés que l'on voit."""
    h = random.Random(graine); arbre_ = BVHTree.FromPolygons(p.sommets, [f[0] for f in p.faces]); cols = [f[1] for f in p.faces]
    xs, ys, zs = zip(*p.sommets); bas, haut = V((min(xs), min(ys), max(min(zs), 0.0))), V((max(xs), max(ys), max(zs)))
    def face(tirages=60):
        for _ in range(tirages):      # un point visible, sur un côté (vu de devant, un peu de biais)
            a = math.radians(h.uniform(-62, 62)); d = V((math.sin(a), math.cos(a), 0)); q = V((h.uniform(bas.x, haut.x), h.uniform(bas.y, haut.y), h.uniform(bas.z + 0.1, haut.z)))
            r = arbre_.ray_cast(q - d * 60, d)
            if r[0] and abs(r[1].z) < 0.75 and cols[r[2]] in noirs + ("b", "b2", "b3", "blanc", "blanc2", "m1", "m2", "m3", "dalle_b", "casse"): return r[0], (r[1] if r[1].dot(d) < 0 else -r[1]), d, cols[r[2]] in noirs
        return None
    def suivre(q, d, pas):
        r = arbre_.ray_cast(q + pas - d * 1.2, d, 2.4)
        return (r[0], r[1] if r[1].dot(d) < 0 else -r[1]) if r[0] else None
    a_poser = []
    for _ in range(fissures):
        f = face()
        if not f: continue
        q, n, d, noir = f; pts, ns = [q], [n]; cote = d.cross(V((0, 0, 1))).normalized(); w = h.uniform(-0.4, 0.4); long_ = h.randint(4, 8)
        for k in range(long_):
            w = max(-1.3, min(1.3, w + h.uniform(-0.9, 0.9))); s = suivre(pts[-1], d, (V((0, 0, -1)) * math.cos(w) + cote * math.sin(w)) * 0.30 * t)
            if not s or (s[0] - pts[-1]).length > 0.7 * t: break
            pts.append(s[0]); ns.append(s[1])
            if k in (2, 4) and h.random() < 0.7:
                b = [pts[-1]]; bn = [ns[-1]]; ww = w + h.choice((-1.1, 1.1))
                for _k in range(2):
                    s2 = suivre(b[-1], d, (V((0, 0, -1)) * math.cos(ww) + cote * math.sin(ww)) * 0.24 * t)
                    if not s2 or (s2[0] - b[-1]).length > 0.6 * t: break
                    b.append(s2[0]); bn.append(s2[1])
                if len(b) > 1: a_poser.append((b, bn, [0.06 * t] + [0.015 * t] * (len(b) - 1), "fente_n" if noir else "fente"))
        if len(pts) > 2: a_poser.append((pts, ns, [0.03 * t] + [0.10 * t] * (len(pts) - 2) + [0.015 * t], "fente_n" if noir else "fente"))
    for _ in range(coulures):
        f = face()
        if not f: continue
        q, n, d, noir = f; pts, ns = [q], [n]
        for k in range(h.randint(2, 5)):
            s = suivre(pts[-1], d, V((h.uniform(-0.02, 0.02), 0, -0.30 * t)))
            if not s or (s[0] - pts[-1]).length > 0.45 * t: break
            pts.append(s[0]); ns.append(s[1])
        if len(pts) > 2: l = h.uniform(0.10, 0.24) * t; a_poser.append((pts, ns, [l] * (len(pts) - 1) + [0.02], "coulure_n" if noir else "coulure"))
    for b, n, l, c in a_poser: ruban(p, b, n, l, c, 0.02 if "fente" in c else 0.012)
    for _ in range(eclats):
        f = face()
        if f: eclat(p, f[0], f[1], h.uniform(0.12, 0.30) * t, "casse" if f[3] else "b3", h)
    for _ in range(mousses):
        x, y = h.uniform(bas.x, haut.x), h.uniform(bas.y, haut.y); r = arbre_.ray_cast(V((x, y, haut.z + 5)), V((0, 0, -1)))
        if not r[0] or r[1].z < 0.45 or r[0].z < 0.12: continue
        for k in range(h.randint(5, 9)):
            a, e = h.uniform(0, 6.28), h.uniform(0, 0.62) * t; s = arbre_.ray_cast(V((x + math.cos(a) * e, y + math.sin(a) * e, haut.z + 5)), V((0, 0, -1)))
            if s[0] and s[1].z > 0.3 and abs(s[0].z - r[0].z) < 0.5 * t:
                g = h.uniform(0.12, 0.26) * t; p.boule(s[0], (g, g, g * 0.42), ("mousse", "mousse2")[k % 2], 1, 0.14)
        if h.random() < 0.5:      # une touffe d'herbe qui a poussé dans la pierre
            for k in range(4): p.pointe(r[0], r[0] + V((h.uniform(-0.2, 0.2), h.uniform(-0.15, 0.05), h.uniform(0.25, 0.48))) * t, 0.045 * t, "mousse2", 3)


def terre(p, x, y, r, h=0.4, graine=1):
    """La terre qui monte autour d'une pièce enterrée."""
    g = random.Random(graine)
    p.boule((x, y, -0.12), (r, r * 0.86, h), "terre2", 3, 0.05)
    for k in range(9): a = 2 * math.pi * k / 9 + g.uniform(-0.2, 0.2); s = g.uniform(0.18, 0.42) * r * 0.42; p.pierre((x + math.cos(a) * r * 0.86, y + math.sin(a) * r * 0.76, -0.05), (s, s * 0.8, s * 0.6), ("terre", "b3", "terre2", "n2")[k % 4], (5, -5, g.uniform(0, 90)), 0.04, 0.04)


# ------------------------------------------------------------------ le sol : un grand échiquier en ruine
def couper(poly, q, n):
    """Ce qui reste d'un polygone du côté de n, coupé par la droite qui passe par q."""
    out = []; d = [(V((*a, 0)) - q).dot(n) for a in poly]
    for i in range(len(poly)):
        j = (i + 1) % len(poly)
        if d[i] >= 0: out.append(poly[i])
        if d[i] * d[j] < 0: s = d[i] / (d[i] - d[j]); out.append((poly[i][0] + (poly[j][0] - poly[i][0]) * s, poly[i][1] + (poly[j][1] - poly[i][1]) * s))
    return out


def aire(c): return abs(sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(c, c[1:] + c[:1]))) / 2


def dalle(p, con, z, ep, couleur, pente=(0.0, 0.0)):
    m = V((sum(a[0] for a in con) / len(con), sum(a[1] for a in con) / len(con), 0)); n = len(con); b = 0.03
    def q(a, haut, r=0.0): v = V((*a, 0)); v = v.lerp(m, r); return (v.x, v.y, (z + (v.x - m.x) * pente[0] + (v.y - m.y) * pente[1]) if haut else z - ep)
    pts = [q(a, True, 0.045) for a in con] + [(*q(a, True)[:2], q(a, True)[2] - b) for a in con] + [q(a, False) for a in con]
    p.ajouter(pts, [list(range(n))] + [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)] + [[n + i, n + (i + 1) % n, 2 * n + (i + 1) % n, 2 * n + i] for i in range(n)], couleur, True)


PROFOND = 0.95


def cratere(p, x, y, r, graine=1):
    """Un trou d'obus : un bourrelet de terre, un creux sombre, de la suie et des morceaux de dalles soulevés."""
    g = random.Random(graine); n = 18; bosse = [g.uniform(0.90, 1.10) for _ in range(n)]
    anneaux = ((1.46, 0.15, 0.10), (1.10, 0.36, 0.07), (0.92, 0.26, 0.05), (0.62, -0.26, 0.04), (0.30, -0.52, 0.02))
    pts = [(x + math.cos(2 * math.pi * k / n) * r * a * bosse[k], y + math.sin(2 * math.pi * k / n) * r * a * bosse[k], z + g.uniform(-b, b) * 0.6) for a, z, b in anneaux for k in range(n)] + [(x, y, -0.56)]
    for j, c in enumerate(("terre3", "terre2", "terre", "fond")): p.ajouter(pts, [[j * n + k, j * n + (k + 1) % n, (j + 1) * n + (k + 1) % n, (j + 1) * n + k] for k in range(n)], c, True)
    p.ajouter(pts, [[4 * n + k, 4 * n + (k + 1) % n, 5 * n] for k in range(n)], "fond", True)
    c = [(x + math.cos(2 * math.pi * k / 26) * r * (1.95 if k % 2 else 1.55) * g.uniform(0.9, 1.12), y + math.sin(2 * math.pi * k / 26) * r * (1.95 if k % 2 else 1.55) * g.uniform(0.9, 1.12)) for k in range(26)]      # la suie
    d = [(x + (a - x) * 0.62, y + (b - y) * 0.62) for a, b in c]; p.ajouter([(*a, 0.19) for a in c] + [(*a, 0.19) for a in d], [[k, (k + 1) % 26, 26 + (k + 1) % 26, 26 + k] for k in range(26)], "suie", True)
    for k in range(13):      # les éclats de dalles
        a = 2 * math.pi * k / 13 + g.uniform(-0.2, 0.2); d = r * g.uniform(1.1, 1.75); s = g.uniform(0.16, 0.46) * min(1.0, r); p.pierre((x + math.cos(a) * d, y + math.sin(a) * d, 0.16), (s, s * 0.85, 0.14), ("dalle_b", "dalle_n", "dalle_b2", "dalle_n2")[k % 4], (g.uniform(-30, 30), g.uniform(-34, 34), g.uniform(0, 90)), 0.02, 0.05)


def tranchee(p, pts, l, graine=1, planche=0.5):
    """Une tranchée en zigzag : fond de terre, talus des deux côtés, pieux, planches, un petit pont."""
    g = random.Random(graine); q = [V((*a, 0)) for a in pts]; lg = 0.0; tot = sum((b - a).length for a, b in zip(q, q[1:]))
    def dedans(o):      # dans le creux d'un autre bout de la tranchée
        return any((o - a).dot(b - a) > 0 > (o - b).dot(b - a) and abs((o - a).cross((b - a).normalized()).z) < l / 2 - 0.12 for a, b in zip(q, q[1:]))
    for i, (a, b) in enumerate(zip(q, q[1:])):
        d = (b - a).normalized(); n = V((-d.y, d.x, 0)); L = (b - a).length
        for s in (-1, 1):
            for k in range(int(L / 0.42) + 1):
                o = a + d * min(L, k * 0.42) + n * s * (l / 2 + g.uniform(0.24, 0.36)); e = g.uniform(0.20, 0.31); dedans(o) or p.boule((o.x, o.y, 0.12), (e, e * 0.9, g.uniform(0.13, 0.24)), ("terre2", "terre3", "terre2", "terre")[g.randrange(4)], 1, 0.10)
            for k in range(int(L / 0.62)):      # le bois qui tient la terre
                o = a + d * (0.3 + k * 0.62) + n * s * (l / 2 - 0.05); dedans(o) or p.pierre((o.x, o.y, -PROFOND), (0.13, 0.13, PROFOND + g.uniform(0.18, 0.46)), "cuir", (g.uniform(-5, 5), g.uniform(-5, 5), math.degrees(math.atan2(d.y, d.x))), 0.02)
            for z in (-0.52, -0.16): p.tube([a + n * s * (l / 2 - 0.02) + V((0, 0, z)), b + n * s * (l / 2 - 0.02) + V((0, 0, z + g.uniform(-0.05, 0.05)))], [0.09, 0.09], "cuir", 4, 0.0, aplati=0.4)
        if lg <= planche * tot < lg + L:
            o = a + d * (planche * tot - lg)
            for k in (-1, 0, 1): c = o + d * k * 0.31; p.pierre((c.x, c.y, 0.30), (0.27, l + 1.2, 0.09), "cuir", (g.uniform(-3, 3), 0, math.degrees(math.atan2(d.y, d.x)) + g.uniform(-5, 5)), 0.02)
        lg += L


def sol_casse(x0, y0, n, m, t, graine=4, trous=0.13, fissures=(), manque=(), pas_ici=(), crateres=(), tranchees=()):
    """fissures : des lignes brisées [(x, y), ...] qui fendent toutes les dalles qu'elles croisent."""
    h = random.Random(graine); p = Piece("damier", graine); creux = bool(crateres or tranchees)
    if creux:      # le vrai sol descend, pour laisser la place aux trous ; un sol plat l'entoure
        bpy.context.scene.objects["Sol"].location.z = -PROFOND; a, b, c, d, w = x0 - n * t / 2, x0 + n * t / 2, y0 - m * t / 2, y0 + m * t / 2, 300
        for u0, v0, u1, v1 in ((-w, -w, w, c), (-w, d, w, w), (-w, c, a, d), (b, c, w, d)): p.ajouter([(u0, v0, 0), (u1, v0, 0), (u1, v1, 0), (u0, v1, 0)], [[0, 1, 2, 3]], "herbe", True)
        p.ajouter([(a, c, -PROFOND + 0.02), (b, c, -PROFOND + 0.02), (b, d, -PROFOND + 0.02), (a, d, -PROFOND + 0.02)], [[0, 1, 2, 3]], "fond", True)
        for i, q in enumerate(crateres): cratere(p, *q, graine + i)
        for i, q in enumerate(tranchees): tranchee(p, *q[:2], graine + i, *q[2:])
    tr = [(V((*a, 0)), V((*b, 0)), l) for q, l, *_ in tranchees for a, b in zip(q, q[1:])]
    def creuser(bouts, c, r):
        """Enlève des morceaux de dalle ce qui tombe dans une tranchée ou un trou d'obus."""
        for a, b, l in tr:
            d = (b - a).normalized(); s = (c - a).dot(d)
            if -r * 0.4 < s < (b - a).length + r * 0.4 and abs((c - a).dot(V((-d.y, d.x, 0)))) < l / 2 + r * 1.42: nn = V((-d.y, d.x, 0)); bouts = [k for q in bouts for k in (couper(q, a + nn * l / 2, nn), couper(q, a - nn * l / 2, -nn)) if len(k) > 2 and aire(k) > 0.02]
        for x, y, R in crateres:
            o = V((x, y, 0)); e = c - o
            if e.length < R * 0.75: return []
            if e.length < R + r * 1.42: nn = e.normalized(); bouts = [k for k in (couper(q, o + nn * R * 0.98, nn) for q in bouts) if len(k) > 2 and aire(k) > 0.02]
        return bouts
    if not creux: au_sol(p, [((-n / 2 - 0.1) * t, (-m / 2 - 0.1) * t), ((n / 2 + 0.1) * t, (-m / 2 - 0.1) * t), ((n / 2 + 0.1) * t, (m / 2 + 0.1) * t), ((-n / 2 - 0.1) * t, (m / 2 + 0.1) * t)], 0.015, "terre", x0, y0)
    segs = [(V((*a, 0)), V((*b, 0))) for f in fissures for a, b in zip(f, f[1:])]
    for i in range(n):
        for j in range(m):
            bord = min(i, j, n - 1 - i, m - 1 - j) == 0; x, y = x0 + (i - (n - 1) / 2) * t, y0 + (j - (m - 1) / 2) * t; r = t * 0.488; c = V((x, y, 0))
            if creux:
                for b in creuser([[(x - t / 2, y - t / 2), (x + t / 2, y - t / 2), (x + t / 2, y + t / 2), (x - t / 2, y + t / 2)]], c, r): dalle(p, b, 0.02, PROFOND, "terre")
            if any((c - V((q[0], q[1], 0))).length < q[2] * 0.75 for q in crateres): continue
            tire = h.random()
            if (i, j) in manque or (tire < (trous * 2.0 if bord else trous * 0.5) and (i, j) not in pas_ici):      # une dalle partie : de la terre, des morceaux, de l'herbe
                for k in range(h.randint(3, 6)): s = h.uniform(0.12, 0.30); p.pierre((x + h.uniform(-r, r) * 0.75, y + h.uniform(-r, r) * 0.75, 0.0), (s, s * 0.8, s * 0.55), h.choice(("dalle_b2", "dalle_n2", "terre2")), (h.uniform(-12, 12), 0, h.uniform(0, 90)), 0.03, 0.03)
                for k in range(3): p.pointe((x + h.uniform(-r, r) * 0.6, y + h.uniform(-r, r) * 0.6, 0), (x + h.uniform(-r, r) * 0.6, y - 0.05, h.uniform(0.25, 0.45)), 0.05, "mousse2", 3)
                continue
            col = ("dalle_b", "dalle_b", "dalle_b2")[h.randrange(3)] if (i + j) % 2 else ("dalle_n", "dalle_n", "dalle_n2")[h.randrange(3)]
            bouts = creuser([[(x - r, y - r), (x + r, y - r), (x + r, y + r), (x - r, y + r)]], c, r)
            for a, b in segs:
                d = (b - a).normalized(); s = max(0.0, min((b - a).length, (c - a).dot(d)))
                if (a + d * s - c).length < t * 0.62: nn = V((-d.y, d.x, 0)); bouts = [k for q in bouts for k in (couper(q, a + nn * 0.045, nn), couper(q, a - nn * 0.045, -nn)) if len(k) > 2 and aire(k) > 0.02]
            if h.random() < (0.55 if bord else 0.24):      # un coin ou un bord cassé
                k = h.randrange(4); q = V((x + (r if k in (1, 2) else -r), y + (r if k > 1 else -r), 0)); nn = (c - q).normalized(); nn = (nn + V((h.uniform(-0.4, 0.4), h.uniform(-0.4, 0.4), 0))).normalized(); q = q + nn * h.uniform(0.18, 0.55) * t * 0.6
                petits = [couper(b, q - nn * 0.05, -nn) for b in bouts]; bouts = [couper(b, q, nn) for b in bouts] + ([] if h.random() < 0.55 else petits)
            for b in bouts:
                if len(b) < 3 or aire(b) < 0.02: continue
                if len(bouts) > 1 and aire(b) < 0.10 * t * t and h.random() < 0.4: continue
                petit = len(bouts) > 1; e = 0.075 if petit else 0.03; dalle(p, b, 0.13 + h.uniform(-0.035, 0.035) * (1.4 if petit else 1.0), 0.2, col, (h.uniform(-e, e), h.uniform(-e, e)))
            if h.random() < 0.5:      # une fissure fine, qui ne traverse pas
                a = h.uniform(0, 6.28); q = [V((x + math.cos(a) * r * 0.9, y + math.sin(a) * r * 0.9, 0.17))]
                for _ in range(4): a2 = a + math.pi + h.uniform(-0.9, 0.9); q.append(q[-1] + V((math.cos(a2), math.sin(a2), 0)) * t * 0.17)
                q = [v for v in q if abs(v.x - x) < r and abs(v.y - y) < r and not any((v - V((*k[:2], v.z))).length < k[2] * 1.2 for k in crateres) and not any(abs((v - a).dot(V((-(b - a).normalized().y, (b - a).normalized().x, 0)))) < l / 2 + 0.3 for a, b, l in tr)]
                if len(q) > 2: ruban(p, q, [V((0, 0, 1))] * len(q), [0.05 * t] + [0.032 * t] * (len(q) - 2) + [0.008], "fente_n" if col.startswith("dalle_n") else "fente", 0.012)
            if h.random() < 0.20:
                for k in range(5): p.boule((x + h.choice((-1, 1)) * r + h.uniform(-0.1, 0.1), y + h.uniform(-r, r), 0.10), (h.uniform(0.08, 0.18), h.uniform(0.08, 0.2), 0.07), ("mousse", "mousse2")[k % 2], 1, 0.1)
    return p.en_objet(C)


# ------------------------------------------------------------------ les armes et les souvenirs de guerre
def lame(p, pts, larg, couleur="lame", ep=0.25): p.tube(pts, larg, couleur, 4, 0.0, aplati=ep)


def glaive(p, l=0.92):
    """Un glaive court, lame vers +z, la poignée en 0."""
    p.boule((0, 0, -0.16), 0.075, "fer2", 1); p.tube([(0, 0, -0.12), (0, 0, 0.14)], [0.045, 0.045], "cuir", 6, 0.0); p.pierre((0, 0, 0.12), (0.30, 0.12, 0.08), "fer2", chanfrein=0.02)
    p.profil([(-0.075, 0.2), (0.075, 0.2), (0.065, 0.2 + l * 0.45), (0.085, 0.2 + l * 0.72), (0, 0.2 + l), (-0.085, 0.2 + l * 0.72), (-0.065, 0.2 + l * 0.45)], -0.02, 0.02, "lame", 0.0)


def lance(p, h=2.7, r=0.045):
    p.tube([(0, 0, 0), (0, 0, h)], [r, r], "cuir", 6, 0.0); p.profil([(-0.05, h - 0.04), (0.05, h - 0.04), (0.13, h + 0.14), (0, h + 0.52), (-0.13, h + 0.14)], -0.025, 0.025, "lame", 0.0); p.tour([(h - 0.14, r * 1.7), (h, r * 1.7)], "fer2", 6)


def trident(p, h=2.3):
    p.tube([(0, 0, 0), (0, 0, h)], [0.045, 0.045], "cuir", 6, 0.0); p.tour([(h - 0.12, 0.08), (h + 0.02, 0.08)], "fer2", 6)
    for s in (-1, 1): p.tube([(0, 0, h - 0.02), (s * 0.20, 0, h + 0.06), (s * 0.26, 0, h + 0.30), (s * 0.24, 0, h + 0.62)], [0.05, 0.055, 0.05, 0.0], "lame", 5, 0.0)
    p.tube([(0, 0, h), (0, 0, h + 0.74)], [0.055, 0.0], "lame", 5, 0.0)


def rond_de_guerre(p, r=0.5, c="blanc", c2="noir2"):
    """Un petit bouclier rond, à quartiers noirs et blancs, qui regarde -Y."""
    p.disque((0, -0.07, 0), r, 0.10, "fer2", 20, "fer2", 0.02); n = 16
    for k in range(n):
        a, b = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n; p.plaque([(0, 0), (math.cos(a) * r * 0.88, math.sin(a) * r * 0.88), (math.cos(b) * r * 0.88, math.sin(b) * r * 0.88)], -0.082, c if (k // 2) % 2 else c2)
    p.boule((0, -0.10, 0), (r * 0.27, 0.10, r * 0.27), "fer", 2)


def scutum(p, c="blanc", c2="noir2", l=0.86, h=1.22):
    """Le grand bouclier courbe du gladiateur, bombé vers -Y, un pion peint au milieu."""
    def bombe(z0, z1, a, ep, couleur, y=0.0, n=8, r=0.62):
        ang = [math.radians(-90 - a + 2 * a * k / n) for k in range(n + 1)]; pts = [(math.cos(t) * (r + e), math.sin(t) * (r + e) + r * 0.72 + y, z) for z in (z0, z1) for e in (0, ep) for t in ang]; m = n + 1; f = []
        for k in range(n): f += [[m + k, m + k + 1, 3 * m + k + 1, 3 * m + k], [k, 2 * m + k, 2 * m + k + 1, k + 1], [k, k + 1, m + k + 1, m + k], [2 * m + k, 3 * m + k, 3 * m + k + 1, 2 * m + k + 1]]
        f += [[0, m, 3 * m, 2 * m], [n, 2 * m + n, 3 * m + n, m + n]]; p.ajouter(pts, f, couleur, False)
    a = math.degrees(math.asin(min(0.98, l / 2 / 0.62)))
    bombe(-h / 2, h / 2, a, 0.05, "fer2"); bombe(-h / 2 + 0.06, h / 2 - 0.06, a - 5, 0.075, c)
    for z in (-h / 2 + 0.17, h / 2 - 0.23): bombe(z, z + 0.06, a - 5, 0.09, c2)
    y = 0.62 * 0.72 - 0.62 - 0.10
    p.tour([(0, 0)], c2) if False else None
    p.boule((0, y - 0.01, 0.19), (0.11, 0.05, 0.11), c2, 2); p.profil([(-0.17, -0.25), (0.17, -0.25), (0.15, -0.17), (0.07, -0.10), (0.045, 0.06), (0.12, 0.08), (0.12, 0.12), (-0.12, 0.12), (-0.12, 0.08), (-0.045, 0.06), (-0.07, -0.10), (-0.15, -0.17)], y - 0.03, y + 0.06, c2, 0.0)


def casque_gladiateur(p, c, c2, o, r=0.37):
    """Le casque du pion : une boule, un large bord, une grille percée de deux trous, une crête."""
    p.boule((0, 0, 0), (r, r, r * 1.04), "fer" if c == "blanc" else "fer2", 3)
    with p.dans(placer(0, 0, 0.05, 6, 0, 0)): p.tour([(-0.03, r * 0.98), (-0.02, r * 1.52), (0.03, r * 1.52), (0.06, r * 0.98)], c, 22)
    p.profil([(-0.24, -0.02), (0.24, -0.02), (0.24, -0.20), (0.12, -0.36), (-0.12, -0.36), (-0.24, -0.20)], -r * 1.12, -r * 0.62, c2, 0.03)
    for s in (-1, 1): p.profil([(s * 0.03, -0.17), (s * 0.20, -0.14), (s * 0.205, -0.055), (s * 0.03, -0.10)][::s], -r * 1.15, -r * 1.05, "trou", 0.0); p.profil([(s * 0.055, -0.145), (s * 0.175, -0.118), (s * 0.178, -0.088), (s * 0.055, -0.118)][::s], -r * 1.175, -r * 1.05, o, 0.0)
    for k in range(-1, 2): p.tube([(k * 0.07, -r * 1.14, -0.22), (k * 0.06, -r * 1.14, -0.32)], [0.017, 0.017], "trou", 4, 0.0)
    with p.dans(placer(0, 0, 0, 0, 0, 90)): p.profil([(-0.34, 0.12), (-0.40, 0.26), (-0.28, 0.44), (-0.04, 0.56), (0.20, 0.56), (0.40, 0.44), (0.50, 0.22), (0.50, 0.02), (0.36, 0.06), (0.30, 0.22), (0.10, 0.34), (-0.12, 0.33), (-0.26, 0.22)], -0.045, 0.045, c2, 0.015)


def etendard(p, h=4.4, noir=True, dechire=True):
    """Un étendard de guerre, déchiré : la bannière d'un camp."""
    c, c2 = ("tissu_n", "blanc") if noir else ("tissu", "noir")
    p.tube([(0, 0, 0), (0, 0, h)], [0.075, 0.06], "cuir", 7, 0.0); p.tube([(-0.85, 0, h - 0.35), (0.85, 0, h - 0.35)], [0.05, 0.05], "cuir2", 6, 0.0)
    for s in (-1, 1): p.boule((s * 0.88, 0, h - 0.35), 0.09, "fer", 1)
    bas = [(0.72, h - 2.3), (0.52, h - 2.62), (0.40, h - 2.0), (0.22, h - 2.75), (0.02, h - 2.35), (-0.16, h - 2.95), (-0.34, h - 2.2), (-0.50, h - 2.5), (-0.72, h - 1.75)] if dechire else [(0.72, h - 2.3), (0, h - 2.75), (-0.72, h - 2.3)]
    p.profil([(-0.72, h - 0.38), (0.72, h - 0.38), *bas], -0.10, -0.06, c, 0.0)
    pr = [(r * 0.26, h - 1.92 + z * 0.17) for z, r in PROFILS["roi"]]; p.profil([(x, z) for x, z in pr] + [(-x, z) for x, z in reversed(pr)], -0.13, -0.09, c2, 0.0); p.profil([(-0.17, h - 0.50 + 0.03), (0.17, h - 0.47), (0.17, h - 0.41), (-0.17, h - 0.41)], -0.13, -0.09, c2, 0.0)
    p.tour([(h, 0.10), (h + 0.08, 0.17), (h + 0.14, 0.17), (h + 0.2, 0.07)], "fer", 10); p.pointe((0, 0, h + 0.18), (0, 0, h + 0.62), 0.09, "fer", 5)


def trophee(p):
    """Un trophée de guerre : les armes d'un vaincu, accrochées à un poteau."""
    p.tube([(0, 0, 0), (0, 0, 3.0)], [0.12, 0.10], "ecorce", 7, 0.0); p.tube([(-0.95, 0, 2.25), (0.95, 0, 2.25)], [0.08, 0.08], "ecorce", 6, 0.0)
    p.tour([(1.35, 0.44), (1.5, 0.36), (1.9, 0.44), (2.35, 0.42), (2.45, 0.22)], ["cuir", "fer", "fer", "fer2"], 14)
    for k in range(9): a = 2 * math.pi * k / 9; p.pierre((math.cos(a) * 0.42, math.sin(a) * 0.42, 1.02), (0.20, 0.20, 0.36), ("cuir", "cuir2")[k % 2], chanfrein=0.02)
    with p.dans(placer(0, 0, 2.95)): casque_gladiateur(p, "blanc", "noir2", "trou", 0.36)
    for s in (-1, 1):
        with p.dans(placer(s * 0.92, -0.14, 2.0, 0, s * 10, 0)): rond_de_guerre(p, 0.52)
        with p.dans(placer(s * 0.9, 0.18, 0.0, 0, -s * 24, 0)): lance(p, 3.0)
    for s in (-1, 1): p.pierre((s * 0.5, -0.3, -0.05), (0.7, 0.5, 0.35), "b3", (0, 0, s * 20), 0.05, 0.05)


def roue(p, r=0.62, y=0.0, rayons=8):
    anneau(p, (0, y, 0), r, 0.075, "cuir2", "y", 20); anneau(p, (0, y, 0), r + 0.05, 0.045, "fer2", "y", 20, 5)
    for k in range(rayons): a = 2 * math.pi * k / rayons + 0.2; p.tube([(0, y, 0), (math.cos(a) * r, y, math.sin(a) * r)], [0.06, 0.045], "tissu", 5, 0.0)
    p.boule((0, y, 0), (0.15, 0.13, 0.15), "fer", 2)


def plantee(p, x, y, f, penche=(12, 0), rz=0.0, z=-0.15, **k):
    with p.dans(placer(x, y, z, penche[0], penche[1], rz)): f(p, **k)


def champ_de_bataille(p, x, y, t=1.0, rz=0.0, noir=True):
    """Ce qui reste d'un combat : une lance plantée, un bouclier, un casque, un glaive dans le sol."""
    with p.dans(placer(x, y, 0, 0, 0, rz) @ Matrix.Scale(t, 4)):
        plantee(p, 0.0, 0.3, lance, (10, 14)); plantee(p, 0.5, 0.1, lance, (-6, -20), h=2.2)
        with p.dans(placer(-0.7, -0.35, 0.22, -58, 8, 24)): rond_de_guerre(p, 0.56, *(("blanc", "noir2") if noir else ("noir2", "blanc")))
        with p.dans(placer(0.75, -0.6, 0.30, 24, 30, 20)): casque_gladiateur(p, "blanc", "noir2", "trou")
        with p.dans(placer(-0.1, -0.95, 0.86, 176, 8, 0)): glaive(p)


# ------------------------------------------------------------------ les corps des gladiateurs
def corps(p, c, c2, md, mg, pieds=((-0.20, -0.10), (0.22, 0.10)), z=0.0, manche=True, haut=1.0):
    """Le corps d'une pièce-gladiateur : jambes nues, jambières, pagne, ceinture, torse nu, la collerette du pion. md, mg : ses mains."""
    H = haut; peau = c
    for i, (x, y) in enumerate(pieds):
        s = -1 if i == 0 else 1; g = V((x * 1.05, y * 0.55 - 0.10, 0.36 * H)); q = V((x, y, 0.10))
        p.tube([(s * 0.15, 0, 0.68 * H), g, q], [0.135, 0.115, 0.085], peau, 8, 0.2); p.boule(q + V((0, -0.08, -0.03)), (0.10, 0.18, 0.07), "cuir", 2)
        p.tube([g + V((0, -0.05, 0.06)), g.lerp(q, 0.5) + V((0, -0.055, 0)), q + V((0, -0.02, 0.05))], [0.125, 0.115, 0.095], "fer", 8, 0.0); p.boule(g + V((0, -0.10, 0.04)), (0.095, 0.06, 0.10), "fer2", 1)
    p.tour([(0.50 * H, 0.39), (0.80 * H, 0.27)], "tissu" if c == "blanc" else "tissu_n", 14)
    for k in range(11):      # les lanières du pagne
        a = 2 * math.pi * (k + 0.5) / 11
        with p.dans(placer(math.cos(a) * 0.335, math.sin(a) * 0.335, 0.47 * H, 0, 0, math.degrees(a) + 90) @ placer(0, 0, 0, -14, 0, 0)): p.pierre((0, 0, 0), (0.12, 0.05, 0.34 * H), c2, chanfrein=0.015)
    p.tour([(0.78 * H, 0.285), (0.80 * H, 0.315), (0.93 * H, 0.315), (0.95 * H, 0.285)], "cuir", 16); p.disque((0, -0.335, 0.865 * H), 0.10, 0.05, "fer", 10)
    p.tour([(0.93 * H, 0.25), (1.10 * H, 0.30), (1.27 * H, 0.33), (1.38 * H, 0.27), (1.44 * H, 0.15)], peau, 16)
    for s in (-1, 1): p.boule((s * 0.13, -0.20, 1.22 * H), (0.15, 0.12, 0.10), peau, 2)      # le torse
    p.tube(courbe([(0.27, -0.12, 1.38 * H), (0.04, -0.34, 1.20 * H), (-0.20, -0.29, 0.98 * H)], 2), [0.05] * 5, "cuir", 5, 0.0, aplati=0.5)
    p.tour([(1.39 * H, 0.20), (1.40 * H, 0.40), (1.47 * H, 0.42), (1.48 * H, 0.18)], c2, 20)      # la collerette du pion
    for s, m in ((-1, md), (1, mg)):
        m = V(m); e = V((s * 0.34, 0.0, 1.31 * H)); k = e.lerp(m, 0.5) + V((s * 0.13, 0.05, -0.12)); q = courbe([e, k, m], 3)
        p.tube(q, [0.125, 0.12, 0.11, 0.10, 0.095, 0.085, 0.08][:len(q)], peau, 8, 0.3); p.boule(m, 0.105, "cuir", 2)
        if s == -1 and manche:      # la manche de plaques, et l'épaulière
            for i in range(1, len(q) - 1): anneau(p, q[i], 0.10, 0.05, ("fer", "fer2")[i % 2], "x" if abs((q[i + 1] - q[i - 1]).normalized().x) > 0.6 else "z", 9, 5)
            p.boule(e + V((-0.03, 0, 0.05)), (0.20, 0.20, 0.17), "fer", 2, dessus="fer", limite=0.0)


def pion_gladiateur(p, noir=False, bouclier=True, saute=False):
    c, c2, o = camp(noir)
    pieds = ((-0.24, 0.30), (0.26, -0.22)) if saute else ((-0.22, 0.10), (0.24, -0.12))
    corps(p, c, c2, (-0.56, -0.38, 1.08), (0.60, -0.30, 1.04) if not saute else (0.38, -0.44, 1.02), pieds)
    with p.dans(placer(0, -0.02, 1.80)): casque_gladiateur(p, "blanc" if not noir else "noir", c2, "magie2" if noir else "oeil_b")
    with p.dans(placer(-0.56, -0.42, 1.08, 34, -16, 0) if not saute else placer(-0.55, -0.40, 1.10, 70, 30, 0)): glaive(p)
    if bouclier:
        with p.dans(placer(0.36, -0.60, 0.98, 0, 0, 14) if saute else placer(0.80, -0.34, 0.92, 0, -5, 44)): scutum(p, c, "noir2" if not noir else "blanc2")


def cheval_attele(p, noir, t=1.0, plume=False):
    """Un cavalier d'échecs attelé : la pièce entière, avec son socle, un collier et un plumet. Il regarde +x."""
    c, c2, o = camp(noir)
    with p.dans(Matrix.Scale(t, 4)):
        socle(p, 0.58, c, c2)
        with p.dans(placer(0, 0, 0.40)):
            tete_cheval(p, c, c2, o); 
            for a, b in (((0.50, 0.28), (-0.66, 0.66)),): p.tube([(a[0], 0, a[1]), (a[0] - 0.1, -0.33, a[1] + 0.03), (b[0] + 0.1, -0.33, b[1]), (b[0] - 0.08, 0, b[1]), (b[0] + 0.1, 0.33, b[1]), (a[0] - 0.1, 0.33, a[1] + 0.03), (a[0], 0, a[1])], [0.06] * 7, "cuir2", 6, 0.0)
            for s in (-1, 1): p.tube([(0.62, s * 0.33, 0.80), (0.30, s * 0.34, 1.0), (0.0, s * 0.33, 1.30)], [0.035] * 3, "cuir", 5, 0.0); p.boule((0.62, s * 0.34, 0.80), 0.07, "fer", 1)
            p.profil([(0.40, 1.66), (0.98, 1.04), (1.09, 1.10), (0.51, 1.76)], -0.13, 0.13, "fer", 0.03); p.pointe((0.55, 0, 1.62), (0.86, 0, 2.02), 0.09, "fer2", 5)
            if plume: p.tube(courbe([(0.22, 0, 1.78), (0.24, 0, 2.18), (0.02, 0, 2.44), (-0.34, 0, 2.40)], 2), [0.05, 0.10, 0.14, 0.17, 0.16, 0.12, 0.0], c2, 7, 0.0)


def tour_en_char(p, noir=False):
    """La Tour sur un char romain, tiré par deux cavaliers. Elle avance vers +x."""
    c, c2, o = camp(noir)
    for s in (-1, 1):
        with p.dans(placer(0, s * 1.02, 0.70)):
            roue(p, 0.64)
            p.tour([(0, 0)], c) if False else None
            p.pointe((0, s * 0.10, 0), (0, s * 0.78, 0), 0.12, "lame", 6)      # une faux sur chaque roue
    p.tube([(0, -1.0, 0.70), (0, 1.0, 0.70)], [0.08, 0.08], "cuir2", 6, 0.0)
    p.pierre((-0.10, 0, 0.70), (1.75, 1.62, 0.16), "cuir", chanfrein=0.04)
    def paroi(r, z0, z1, ep, couleur, a0=-112, a1=112, n=14):      # la caisse arrondie, plus haute devant
        ang = [math.radians(a0 + (a1 - a0) * k / n) for k in range(n + 1)]; m = n + 1; pts = []
        for haut in (0, 1):
            for e in (0, ep): pts += [(math.cos(t) * (r + e) * 1.02, math.sin(t) * (r + e) * 0.96, z0 if not haut else z0 + (z1 - z0) * (0.60 + 0.40 * max(0.0, math.cos(t)))) for t in ang]
        f = []
        for k in range(n): f += [[m + k, m + k + 1, 3 * m + k + 1, 3 * m + k], [k, 2 * m + k, 2 * m + k + 1, k + 1], [k, k + 1, m + k + 1, m + k], [2 * m + k, 3 * m + k, 3 * m + k + 1, 2 * m + k + 1]]
        p.ajouter(pts, f + [[0, m, 3 * m, 2 * m], [n, 2 * m + n, 3 * m + n, m + n]], couleur, False)
    paroi(0.84, 0.84, 1.74, 0.08, c); paroi(0.83, 0.84, 0.98, 0.13, "fer2")
    q = [(math.cos(math.radians(a)) * 0.90, math.sin(math.radians(a)) * 0.85, 0.84 + 0.9 * (0.60 + 0.40 * max(0.0, math.cos(math.radians(a))))) for a in range(-112, 113, 16)]; p.tube(q, [0.065] * len(q), "fer2", 6, 0.3)
    with p.dans(placer(0.98, 0, 1.30, 0, 0, 90)): rond_de_guerre(p, 0.30, c, "noir2" if not noir else "blanc2")
    for s in (-1, 1):
        with p.dans(placer(0.62, s * 0.76, 1.24, 0, 0, 90 + s * 52)): p.boule((0, 0, 0), (0.10, 0.06, 0.10), "fer", 1)
    with p.dans(placer(-0.12, 0, 0.84, 0, 0, 90) @ Matrix.Scale(0.80, 4)): mn.tour(p, noir)
    with p.dans(placer(-0.55, -0.62, 0.9, 0, -12, 0)): etendard(p, 3.1, noir)
    p.tube([(0.6, 0, 0.80), (1.6, 0, 0.72), (3.0, 0, 1.05)], [0.08, 0.075, 0.07], "cuir2", 6, 0.0); p.tube([(2.62, -0.95, 1.16), (2.62, 0.95, 1.16)], [0.065, 0.065], "cuir2", 6, 0.0)
    for s, a, z in ((-1, -7, 0.18), (1, 6, 0.04)):
        with p.dans(placer(2.62, s * 0.66, z, 0, a, 0)): cheval_attele(p, noir, 1.0)
        p.tube(courbe([(3.2, s * 0.98, 1.36 + z), (1.9, s * 0.80, 1.52), (0.5, s * 0.34, 2.02)], 2), [0.028] * 5, "cuir", 5, 0.0)


# ------------------------------------------------------------------ les idées pour le fou, le cavalier, la reine
def lituus(p, h=2.5):
    """Le bâton recourbé des prêtres romains, une lumière au milieu de la boucle."""
    q = [V((0, 0, 0)), V((0, 0, h * 0.5)), V((0, 0, h))] + [V((-0.30 + math.cos(a) * r, 0, h + math.sin(a) * r)) for a, r in [(math.radians(28 * k), 0.30 - 0.017 * k) for k in range(1, 14)]]
    p.tube(q, [0.05] * (len(q) - 1) + [0.02], "fer", 7, 0.2); p.boule((-0.30, 0, h), 0.115, "magie2", 2)


def oiseau(p, c="magie", t=1.0):
    """Un oiseau de lumière : le présage. Il vole vers -Y."""
    with p.dans(Matrix.Scale(t, 4)):
        p.tube([(0, 0.34, 0.0), (0, 0.0, 0), (0, -0.28, 0.05), (0, -0.44, 0.04)], [0.0, 0.10, 0.08, 0.0], c, 6, 0.0)
        for s in (-1, 1): p.ajouter([(s * 0.05, -0.16, 0.05), (s * 0.05, 0.14, 0.03), (s * 0.46, 0.02, 0.30), (s * 0.86, 0.22, 0.22), (s * 0.44, -0.20, 0.32)], [[0, 1, 2, 4], [4, 2, 3]], "magie2")


def fou_augure(p, noir=True):
    """L'Augure : un prêtre-devin. Il flotte, sa mitre est la tête du fou, et il lit l'avenir dans le vol des oiseaux."""
    c, c2, o = camp(noir); t = "tissu_n" if noir else "tissu"
    p.tour([(0.16, 0.30), (0.17, 0.74), (0.34, 0.72), (0.70, 0.50), (1.05, 0.33), (1.30, 0.27)], [c2, c2, c, c, c], 22)
    for k in range(10): a = 2 * math.pi * k / 10; p.tube([(math.cos(a) * 0.73, math.sin(a) * 0.73, 0.24), (math.cos(a) * 0.52, math.sin(a) * 0.52, 0.70), (math.cos(a) * 0.33, math.sin(a) * 0.33, 1.10)], [0.05, 0.045, 0.02], c2, 5, 0.0)
    p.profil([(-0.17, 0.34), (0.17, 0.34), (0.15, 1.20), (-0.15, 1.20)], -0.70, -0.30, c2, 0.0) if False else None
    p.tour([(1.26, 0.30), (1.32, 0.35), (1.55, 0.36), (1.72, 0.24)], c, 18); p.tour([(1.70, 0.20), (1.71, 0.46), (1.79, 0.48), (1.80, 0.32), (1.86, 0.32), (1.87, 0.22)], [c2, c2, c2, "magie", c2], 22)
    for s, m in ((-1, (-0.72, -0.42, 1.62)), (1, (0.74, -0.46, 1.86))):
        q = courbe([(s * 0.30, 0, 1.58), (s * 0.60, 0.02, 1.36), m], 3); p.tube(q, [0.13, 0.15, 0.17, 0.19, 0.21, 0.24, 0.26][:len(q)], c, 9, 0.0); d = (q[-1] - q[-2]).normalized(); p.tube([q[-1] + d * 0.004, q[-1] + d * 0.012], [0.215, 0.215], "trou", 9, 0.0); p.tube([q[-1], q[-1] + d * 0.17], [0.075, 0.07], c2, 7, 0.0); p.boule(q[-1] + d * 0.24, (0.10, 0.10, 0.085), c2, 2); [p.tube([q[-1] + d * 0.26 + V((0.05 * j, 0, 0.02)), q[-1] + d * 0.38 + V((0.085 * j, 0, 0.09 - 0.02 * abs(j)))], [0.034, 0.024], c2, 5, 0.3) for j in (-1, 0, 1)]
        p.pointe(V(m) + V((0, 0.05, -0.05)), V(m) + V((s * 0.02, 0.18, -0.70)), 0.20, t, 5)
    with p.dans(placer(0, 0, 0.32)):      # la mitre du fou, avec sa fente
        p.tour([(1.54, 0.30), (1.68, 0.42), (1.92, 0.46), (2.22, 0.37), (2.48, 0.18), (2.58, 0.05)], c, 20); p.boule((0, 0, 2.66), 0.12, "magie", 2)
        with p.dans(placer(0.02, 0, 2.00, 0, 38, 0)): p.pierre((0, -0.37, -0.10), (0.86, 0.28, 0.19), "trou", chanfrein=0.0); p.pierre((0, -0.41, -0.045), (0.60, 0.26, 0.09), "magie2", chanfrein=0.0)
    with p.dans(placer(-0.75, -0.50, 0.25, 0, -4, 0)): lituus(p, 2.35)
    for x, y, z, r, s in ((1.35, -0.55, 2.45, 24, 0.85), (0.85, 0.55, 3.35, -30, 0.80), (-1.45, 0.35, 3.05, 40, 0.75)):
        with p.dans(placer(x, y, z, 0, 0, r)): oiseau(p, t=s)


def filet(p, l=1.25, h=1.55):
    """Un filet lesté qui pend de la main : des mailles en losange, des plombs en bas."""
    def q(u, v): return V(((u - 0.5) * l * (0.30 + 0.85 * v) + 0.10 * math.sin(v * 4), 0.16 * math.sin(u * 11 + v * 2) * (0.35 + v), -h * v * (1 - 0.10 * math.cos(u * 9))))
    n, m = 7, 7
    for i in range(-m, n + 1):
        for s in (0, 1):
            pts = [q((k / m * n + i) / n if s == 0 else 1 - (k / m * n + i) / n, k / m) for k in range(m + 1) if -0.01 <= (k / m * n + i) / n <= 1.01]
            if len(pts) > 1: p.tube(pts, [0.02] * len(pts), "corde", 4, 0.0)
    for v0, v1, u in ((0, 1, 0), (0, 1, 1)): p.tube([q(u, k / 6) for k in range(7)], [0.03] * 7, "corde", 5, 0.0)
    p.tube([q(k / 12, 1) for k in range(13)], [0.034] * 13, "corde", 5, 0.0)
    for k in range(7): p.boule(q(k / 6, 1) + V((0, 0, -0.05)), 0.075, "fer2", 1)


def fou_retiaire(p, noir=False):
    """Le Rétiaire : le gladiateur au filet et au trident ; son casque lisse à une fente est déjà une tête de fou."""
    c, c2, o = camp(noir)
    corps(p, c, c2, (-0.62, -0.34, 1.22), (0.84, -0.36, 1.58), ((-0.28, 0.18), (0.28, -0.20)), haut=1.12)
    with p.dans(placer(0, -0.02, 0.10)):
        p.tour([(1.54, 0.26), (1.66, 0.36), (1.88, 0.40), (2.16, 0.32), (2.38, 0.16), (2.46, 0.05)], "fer", 20); p.boule((0, 0, 2.52), 0.10, c2, 2)
        with p.dans(placer(0.02, 0, 1.94, 0, 38, 0)): p.pierre((0, -0.32, -0.09), (0.74, 0.24, 0.17), "trou", chanfrein=0.0); p.pierre((0, -0.355, -0.04), (0.50, 0.22, 0.08), "magie2", chanfrein=0.0)
    with p.dans(placer(-0.62, -0.38, 1.22, 8, -10, 0) @ placer(0, 0, -1.12)): trident(p, 2.35)
    with p.dans(placer(0.92, -0.44, 1.60, 0, -6, -10)): filet(p)


def cavalier_lancier(p, noir=False):
    """Le Lancier : un guerrier à tête de cheval. Il saute en L et retombe la lance en avant."""
    c, c2, o = camp(noir)
    corps(p, c, c2, (-0.66, -0.34, 1.42), (0.56, -0.46, 1.36), ((-0.30, 0.22), (0.30, -0.24)), haut=1.22)
    with p.dans(placer(-0.10, 0.02, 1.70, 0, 0, -26) @ Matrix.Scale(0.66, 4)):
        tete_cheval(p, c, c2, o); p.profil([(0.40, 1.68), (0.98, 1.06), (1.10, 1.12), (0.52, 1.78)], -0.16, 0.16, "fer", 0.03)
        p.tube(courbe([(0.10, 0, 1.80), (0.06, 0, 2.30), (-0.30, 0, 2.55), (-0.85, 0, 2.30)], 2), [0.07, 0.14, 0.20, 0.24, 0.22, 0.16, 0.0], c2, 7, 0.0)
    with p.dans(placer(-0.66, -0.38, 1.42, 26, -24, 0) @ placer(0, 0, -1.25)): lance(p, 2.7, 0.055)
    with p.dans(placer(0.60, -0.60, 1.34, 0, 0, 16)): rond_de_guerre(p, 0.52, c, "noir2" if not noir else "blanc2")


def destrier(p, noir=True):
    """Le Destrier : un cheval de guerre entier, qui porte l'étendard de son camp. Il regarde +x."""
    c, c2, o = camp(noir)
    p.boule((-0.20, 0, 1.52), (1.05, 0.46, 0.50), c, 3); p.boule((0.50, 0, 1.56), (0.50, 0.44, 0.56), c, 3); p.boule((-0.85, 0, 1.58), (0.48, 0.44, 0.50), c, 3)
    for x, s, g, f in ((0.62, -1, 0.42, 0.10), (0.60, 1, 0.10, 0.06), (-0.92, -1, -0.10, -0.38), (-0.96, 1, 0.16, -0.06)):
        p.tube([(x, s * 0.26, 1.42), (x + g * 0.6, s * 0.27, 0.92), (x + g * 0.7 + f * 0.5, s * 0.27, 0.52), (x + g * 0.6 + f, s * 0.27, 0.16)], [0.24, 0.15, 0.10, 0.10], c, 8, 0.2); p.pierre((x + g * 0.6 + f, s * 0.27, 0.0), (0.27, 0.25, 0.20), c2, chanfrein=0.04, pince=0.75)
    with p.dans(placer(0.72, 0, 1.42, 0, 8, 0) @ Matrix.Scale(0.86, 4)):
        tete_cheval(p, c, c2, o); p.profil([(0.40, 1.68), (0.98, 1.06), (1.10, 1.12), (0.52, 1.78)], -0.14, 0.14, "fer", 0.03)
        for s in (-1, 1): p.tube([(0.72, s * 0.33, 0.82), (0.34, s * 0.34, 1.0), (0.0, s * 0.33, 1.30)], [0.035] * 3, "cuir", 5, 0.0)
    p.tube(courbe([(-1.25, 0, 1.75), (-1.62, 0, 1.75), (-1.82, 0, 1.25), (-1.70, 0, 0.72)], 2), [0.13, 0.18, 0.20, 0.18, 0.15, 0.10, 0.0], c2, 7, 0.0)
    for i in range(5):      # la housse en damier
        for j in range(4):
            for s in (-1, 1): a = math.radians(24 + 27 * j); x = -0.82 + 0.27 * i; q = lambda aa, xx: (xx, s * math.sin(aa) * 0.54, 1.54 + math.cos(aa) * 0.56); feuille_(p, [q(a, x), q(a, x + 0.26), q(a + 0.45, x + 0.26), q(a + 0.45, x)], "blanc" if (i + j) % 2 else "noir2")
    with p.dans(placer(-0.55, 0, 1.95, 0, -8, 0)): etendard(p, 3.0, not noir, True)


def feuille_(p, pts, couleur): mn.feuille(p, pts, couleur, 0.05)


def main_pouce(p, c, sens=-1):
    """Un poing fermé, le pouce vers le bas (ou vers le haut)."""
    p.boule((0, 0, 0), (0.17, 0.15, 0.17), c, 2)
    for k in range(4): p.boule((0.10 - 0.02 * abs(k - 1.5), -0.10, 0.12 - 0.08 * k), (0.09, 0.09, 0.05), c, 1)
    p.tube([(0, -0.04, sens * 0.10), (0, -0.07, sens * 0.26), (0, -0.05, sens * 0.38)], [0.07, 0.065, 0.05], c, 6, 0.5)


def reine_imperatrice(p, noir=True):
    """L'Impératrice : la reine des échecs assise sur la tribune de l'arène. Elle flotte, huit lances tournent derrière elle, et elle baisse le pouce."""
    c, c2, o = camp(noir)
    p.tour([(0.25, 0.45), (0.26, 1.18), (0.46, 1.16), (0.48, 1.02), (0.85, 0.78), (1.40, 0.46), (1.80, 0.30), (1.92, 0.27)], [c2, c2, c2, c, c, c, c], 24)
    for k in range(12): a = 2 * math.pi * k / 12; p.tube([(math.cos(a) * 1.06, math.sin(a) * 1.06, 0.48), (math.cos(a) * 0.80, math.sin(a) * 0.80, 0.86), (math.cos(a) * 0.46, math.sin(a) * 0.46, 1.42)], [0.06, 0.055, 0.02], c2, 5, 0.0)
    p.tour([(1.88, 0.31), (1.90, 0.35), (2.0, 0.35), (2.02, 0.29)], "magie", 18)
    p.tour([(2.0, 0.28), (2.22, 0.37), (2.44, 0.38), (2.58, 0.24)], c, 18); p.tour([(2.56, 0.20), (2.57, 0.50), (2.65, 0.52), (2.66, 0.30), (2.73, 0.30), (2.74, 0.16)], c2, 22)
    p.tour([(2.72, 0.16), (2.82, 0.26), (3.04, 0.32), (3.30, 0.36), (3.31, 0.42), (3.40, 0.44), (3.42, 0.30)], [c, c, c, "magie", "magie", c2], 20)
    for k in range(8): a = math.radians(45 * k + 22.5); d = V((math.cos(a), math.sin(a), 0)); p.pointe(d * 0.38 + V((0, 0, 3.38)), d * 0.56 + V((0, 0, 3.80)), 0.11, c, 5); p.boule(d * 0.57 + V((0, 0, 3.83)), 0.055, "magie2", 1)
    p.boule((0, 0, 3.44), 0.20, c2, 2)
    for s in (-1, 1):
        with p.dans(placer(s * 0.12, -0.30, 3.05, 0, s * 16, 0)): p.pierre((0, 0, -0.03), (0.17, 0.06, 0.075), "magie2", chanfrein=0.0)
    q = courbe([(-0.34, 0, 2.42), (-0.86, -0.10, 2.34), (-1.30, -0.42, 2.52)], 3); p.tube(q, [0.12, 0.12, 0.115, 0.11, 0.10, 0.09, 0.085], c, 8, 0.3)
    with p.dans(placer(-1.38, -0.50, 2.54) @ Matrix.Scale(1.35, 4)): main_pouce(p, c2)
    q = courbe([(0.34, 0, 2.42), (0.72, -0.05, 2.08), (0.86, -0.42, 1.86)], 3); p.tube(q, [0.12, 0.12, 0.115, 0.11, 0.10, 0.09, 0.085], c, 8, 0.3); p.boule((0.88, -0.50, 1.88), 0.12, c2, 2)
    with p.dans(placer(0.88, -0.52, 0.80)): p.tube([(0, 0, 0), (0, 0, 2.3)], [0.05, 0.05], "fer", 7, 0.0); p.boule((0, 0, 2.42), 0.15, "magie", 2); [p.pointe((math.cos(a) * 0.10, 0, 2.42 + math.sin(a) * 0.10), (math.cos(a) * 0.34, 0, 2.42 + math.sin(a) * 0.34), 0.05, "magie2", 4) for a in (0, 0.785, 1.57, 2.356, 3.1416)]
    for k in range(8):      # les huit lances, une par direction
        with p.dans(placer(0, 0.62, 2.35, 0, 45 * k + 22.5, 0) @ placer(0, 0, 0.95) @ Matrix.Scale(0.62, 4)): lance(p, 1.7, 0.05)
    anneau(p, (0, 0.62, 2.35), 1.12, 0.045, "magie", "y", 32)


def reine_championne(p, noir=False):
    """La Championne : une gladiatrice couronnée, deux lames courbes ; elle fonce dans les huit directions."""
    c, c2, o = camp(noir)
    p.tube(courbe([(-0.05, 0.22, 1.98), (0.15, 0.62, 1.40), (-0.10, 0.95, 0.70), (0.25, 1.35, 0.35)], 3), [0.18, 0.28, 0.36, 0.42, 0.46, 0.50, 0.52, 0.52, 0.50, 0.40], c2, 8, 0.0, aplati=0.16)
    with p.dans(Matrix.Scale(1.18, 4)):
        corps(p, c, c2, (-0.72, -0.42, 1.36), (0.74, -0.40, 1.10), ((-0.36, 0.26), (0.34, -0.26)), haut=1.20)
        p.tour([(1.10, 0.31), (1.30, 0.345), (1.50, 0.38), (1.62, 0.36), (1.66, 0.24)], "fer", 16)
        for s in (-1, 1): p.boule((s * 0.36, 0, 1.62), (0.21, 0.22, 0.16), "fer", 2); p.pointe((s * 0.45, 0, 1.66), (s * 0.74, 0, 1.86), 0.10, "fer2", 5)
        with p.dans(placer(0, 0, -0.92)):
            p.tour([(2.70, 0.16), (2.80, 0.27), (3.02, 0.33), (3.26, 0.36), (3.27, 0.43), (3.36, 0.45), (3.38, 0.30)], [c, "fer", "fer", "fer2", "fer2", c2], 20)
            for k in range(8): a = math.radians(45 * k + 22.5); d = V((math.cos(a), math.sin(a), 0)); p.pointe(d * 0.39 + V((0, 0, 3.34)), d * 0.56 + V((0, 0, 3.74)), 0.11, "fer2" if noir else "fer", 5)
            p.pierre((0, -0.31, 2.98), (0.46, 0.08, 0.10), "trou", chanfrein=0.0)
            for s in (-1, 1): p.pierre((s * 0.12, -0.335, 3.005), (0.12, 0.06, 0.05), "magie2", chanfrein=0.0)
            for k in range(-2, 3): p.tube([(k * 0.055, -0.325, 2.78), (k * 0.065, -0.335, 2.94)], [0.014, 0.014], "trou", 4, 0.0)
        for s, q, r in ((-1, (-0.72, -0.44, 1.36), (30, -30, 0)), (1, (0.74, -0.42, 1.10), (38, 48, 0))):      # deux lames courbes
            with p.dans(placer(*q, *r)): p.tube([(0, 0, -0.16), (0, 0, 0.14)], [0.05, 0.05], "cuir", 6, 0.0); p.pierre((0, 0, 0.12), (0.26, 0.12, 0.07), "fer2", chanfrein=0.02); p.profil([(-0.07, 0.18), (0.07, 0.18), (0.10 * 1, 0.60), (0.05, 0.92), (-0.16, 1.26), (-0.05, 0.90), (-0.05, 0.60)], -0.022, 0.022, "lame", 0.0)


# ------------------------------------------------------------------ les nouveaux repères
def pieces_enterrees(p):
    """Des pièces géantes à moitié avalées par la terre."""
    with p.dans(placer(-3.6, 0.4, -3.1, 8, 20, 0)): entiere(p, "dame", False)
    with p.dans(placer(1.4, 2.6, -4.5, -6, -14, 0)): entiere(p, "roi", True)
    with p.dans(placer(4.9, -0.4, -3.6, 14, 26, 0) @ Matrix.Scale(0.95, 4)): entiere(p, "tour", False)
    with p.dans(placer(-0.2, -2.6, -2.5, 18, -24, 0) @ Matrix.Scale(0.9, 4)): entiere(p, "pion", True)
    n = len(p.sommets); vieillir(p, 22, 9, 14, 12, 1.0, 3)
    terre(p, -2.6, 0.2, 2.1, 0.55, 1); terre(p, 1.0, 2.6, 1.9, 0.5, 2); terre(p, 5.9, -0.2, 2.6, 0.6, 3); terre(p, -0.8, -2.4, 1.6, 0.45, 4)


def pieces_prises(p):
    """Les pièces prises, alignées au bord du plateau, comme à côté d'un vrai échiquier."""
    p.pierre((0, 0, 0), (17.5, 4.2, 0.7), "m2", chanfrein=0.12, ecart=0.08); p.pierre((0, 0.2, 0.68), (16.6, 3.5, 0.4), "m1", chanfrein=0.10, ecart=0.06)
    for i, (nom, noir, t) in enumerate((("pion", True, 0.74), ("pion", False, 0.74), ("fou", True, 0.72), ("tour", False, 0.60), ("dame", True, 0.74), ("pion", False, 0.74))):
        x = -7.0 + 2.72 * i
        if i == 5:
            with p.dans(placer(x + 0.6, -0.3, 1.9, 0, 84, -24) @ Matrix.Scale(t, 4)): entiere(p, nom, noir)
        else:
            with p.dans(placer(x, 0.1, 1.05, 0, (0, 0, -4, 0, 3)[i], 0) @ Matrix.Scale(t, 4)):
                if i == 2: tournee(p, PROFILS["fou"], noir, lambda a: 5.6 + 0.5 * math.sin(math.radians(a + 60)), "bas", graine=2)
                else: entiere(p, nom, noir)
    vieillir(p, 24, 10, 16, 14, 0.8, 5); cailloux(p, (3.4, -2.8, 0.8, 20, True), (1.9, -2.5, 0.5, -30, True), (-8.4, -2.6, 0.7, 40, False))


def pendule_arretee(p):
    """Une pendule d'échecs géante, à moitié enterrée et penchée."""
    with p.dans(placer(0, 0, -1.2, 4, 11, 0)):
        p.pierre((0, 0, 0), (9.4, 2.8, 5.6), "n", chanfrein=0.22, ecart=0.04); p.pierre((0, 0, 5.55), (9.9, 3.2, 0.45), "n2", chanfrein=0.12)
        for s in (-1, 1):
            p.disque((s * 2.25, -1.42, 3.25), 1.86, 0.30, "b2", 30, "b2", 0.06); p.disque((s * 2.25, -1.58, 3.25), 1.58, 0.12, "b", 30, "b", 0.0)
            for k in range(12):
                with p.dans(placer(s * 2.25, -1.70, 3.25, 0, 30 * k, 0)): p.pierre((0, 0, 1.20), (0.13 if k % 3 else 0.22, 0.05, 0.27 if k % 3 else 0.36), "n", chanfrein=0.0)
            for a, l, e in ((-6 if s < 0 else 118, 1.25, 0.15), (-28 if s < 0 else 60, 0.86, 0.22)):
                with p.dans(placer(s * 2.25, -1.76, 3.25, 0, a, 0)): p.profil([(-e / 2, -0.25), (e / 2, -0.25), (e * 0.6, l * 0.7), (0, l), (-e * 0.6, l * 0.7)], -0.04, 0.04, "n3", 0.0)
            p.boule((s * 2.25, -1.78, 3.25), (0.17, 0.10, 0.17), "fer2", 1)
            p.tube([(s * 2.25, 0, 5.9), (s * 2.25, 0, 6.5 if s < 0 else 6.95)], [0.55, 0.55], "b2", 14, 0.25)      # les deux boutons ; l'un est resté enfoncé
        q = [(2.6, -1.66, 4.75), (2.2, -1.66, 4.1), (2.75, -1.66, 3.7), (2.3, -1.66, 2.9), (2.9, -1.66, 2.2), (2.6, -1.66, 1.75)]; ruban(p, [V(a) for a in q], [V((0, -1, 0))] * 6, [0.04, 0.10, 0.12, 0.12, 0.10, 0.03], "fente", 0.0) if False else None
    vieillir(p, 14, 7, 12, 8, 1.1, 7); terre(p, -2.6, -1.4, 2.6, 0.55, 5); terre(p, 3.2, -1.2, 2.4, 0.8, 6); cailloux(p, (-6.0, -1.6, 0.9, 10, True), (5.8, -2.2, 0.8, 30, True))


def main_de_pierre(p):
    """Une main géante sortie de terre : elle tient encore la pièce qu'elle allait jouer."""
    c, c2, c3 = teintes(False)
    p.tube([(0.1, 0.3, -0.6), (0.05, 0.25, 0.7), (0, 0.15, 1.5)], [1.15, 1.02, 0.98], c, 14, 0.0); p.tour([(0.42, 1.24), (0.47, 1.36), (0.82, 1.34), (0.87, 1.16)], c2, 20)      # le poignet, sa manchette
    p.tube([(0, 0.15, 1.35), (0, 0.10, 1.75), (0, 0.0, 2.05)], [0.98, 1.45, 1.62], c, 16, 0.0); p.boule((0, 0.0, 1.98), (1.68, 1.42, 0.42), c, 3)      # la paume, tournée vers le ciel
    for i in range(4):      # les quatre doigts montent derrière la pièce et se referment au-dessus
        x = -1.20 + 0.78 * i; l = (0.92, 1.10, 1.14, 0.98)[i]; q = [V((x, 1.02, 2.0)), V((x * 1.04, 1.52, 2.0 + 1.35 * l)), V((x * 1.0, 1.28, 2.0 + 2.65 * l)), V((x * 0.92, 0.42, 2.0 + 3.45 * l))]
        for u, v, r0, r1 in ((0, 1, 0.42, 0.39), (1, 2, 0.39, 0.35), (2, 3, 0.35, 0.27)): p.tube([q[u], q[u].lerp(q[v], 0.5), q[v]], [r0, (r0 + r1) / 2 * 0.93, r1], c, 10, 0.5)
        for k in (1, 2): p.boule(q[k], (0.43, 0.43, 0.43) if k == 1 else (0.38, 0.38, 0.38), c, 2)
    q = [V((-1.25, -0.25, 1.95)), V((-2.05, -0.75, 2.75)), V((-1.72, -1.05, 3.85))]      # le pouce
    p.tube([q[0], q[0].lerp(q[1], 0.5), q[1]], [0.50, 0.44, 0.42], c, 10, 0.5); p.tube([q[1], q[1].lerp(q[2], 0.5), q[2]], [0.42, 0.40, 0.30], c, 10, 0.5); p.boule(q[1], 0.45, c, 2)
    with p.dans(placer(0.10, -0.25, 2.30, 4, 7, 0) @ Matrix.Scale(0.52, 4)): entiere(p, "pion", True)
    vieillir(p, 16, 8, 12, 9, 0.9, 9); terre(p, 0.1, 0.1, 2.2, 0.5, 7); cailloux(p, (-2.7, -1.8, 0.9, 20, False), (2.4, -1.9, 0.7, -20, False), (1.2, -2.6, 0.5, 35, True))
    p.lierre(courbe([(0.9, -1.25, 1.8), (1.0, -1.15, 1.2), (0.8, -1.1, 0.6), (1.0, -1.3, 0.1)]), taille=0.45, pas=0.28, large=0.22)


def arene_effondree(p):
    """Un morceau de l'arène des gladiateurs : des arches en damier, des gradins, les étendards des deux camps."""
    R = 13.0
    def travee(a, etages, casse=False):
        with p.dans(placer(math.sin(math.radians(a)) * R, 6 - (1 - math.cos(math.radians(a))) * -R - R * 0 - 0.0, 0, 0, 0, -a)) if False else p.dans(placer(math.sin(math.radians(a)) * R, 4.0 - R + math.cos(math.radians(a)) * R, 0, 0, 0, -a)):
            for e in range(etages):
                z = 4.5 * e
                for s in (-1, 1):
                    for k in range(4): p.pierre((s * 1.72, 0, z + 0.62 * k), (0.86, 1.5, 0.61), "m3" if (k + e + (s > 0)) % 2 else "dalle_n", chanfrein=0.05, ecart=0.02)
                n = 9; ded = [(math.cos(math.pi * k / n) * 1.30, z + 2.45 + math.sin(math.pi * k / n) * 1.25) for k in range(n + 1)]
                p.arche(ded, 0.72, -0.72, 0.72, ["dalle_n", "m3"], 0.04, **({"sauter": (3, 4)} if casse and e == etages - 1 else {}))
                if not (casse and e == etages - 1):
                    ext = [(math.cos(math.pi * k / 12) * 1.98, z + 2.45 + math.sin(math.pi * k / 12) * 1.93) for k in range(13)]; p.profil([(2.17, z + 2.45), *ext, (-2.17, z + 2.45), (-2.17, z + 4.30), (2.17, z + 4.30)], -0.60, 0.60, "m2", 0.0)
                    p.pierre((0, 0, z + 4.18), (4.35, 1.75, 0.34), "m1", chanfrein=0.07, ecart=0.03)
            if etages == 2 and not casse:
                for k in range(3): p.pierre((-1.4 + 1.4 * k, 0, 9.0), (0.85, 1.2, 0.7 if k != 1 else 0.4), ("m3", "dalle_n")[k % 2], chanfrein=0.06, ecart=0.04)
    for a, e, x in ((-38, 1, True), (-19, 2, False), (0, 2, False), (19, 2, True), (38, 1, False)): travee(a, e, x)
    vieillir(p, 26, 9, 18, 14, 1.0, 11)
    for x, y, n in ((-2.2, 2.6, True), (2.2, 2.6, False)):
        with p.dans(placer(x, y, 0) @ Matrix.Scale(1.25, 4)): etendard(p, 4.4, n)
    cailloux(p, (6.4, 0.2, 1.4, 20, False), (7.6, -1.2, 1.0, -30, True), (5.2, -0.8, 0.8, 50, False), (-8.2, -1.6, 1.1, 10, True), (-7.0, -2.2, 0.7, 35, False), (8.6, -2.6, 0.7, 5, False))
    with p.dans(placer(0, 0.2, 0)): trophee(p)


for _n, _k in (("cavalier_geant", dict(mousses=26, fissures=9, coulures=16, eclats=12, t=1.0, graine=2)), ("fou_casse", dict(mousses=14, fissures=6, coulures=8, eclats=9, t=0.9, graine=4)), ("echiquier_brise", dict(mousses=0, fissures=9, coulures=0, eclats=14, t=0.9, graine=5)),
               ("roi_renverse", dict(mousses=20, fissures=7, coulures=9, eclats=10, t=0.9, graine=6)), ("tour_en_ruine", dict(mousses=16, fissures=7, coulures=14, eclats=10, t=0.9, graine=8))):
    def _use(p, _f=REPERES[_n], _k=_k, **k): _f(p, **k); vieillir(p, **_k)
    REPERES[_n] = _use
NEUFS = {"pieces_enterrees": pieces_enterrees, "pieces_prises": pieces_prises, "pendule_arretee": pendule_arretee, "main_de_pierre": main_de_pierre, "arene_effondree": arene_effondree}
REPERES.update(NEUFS)


# ------------------------------------------------------------------ les images
def bande(p, x0, y0, x1, y1, l, couleur="marque", z=0.20, fleches=True):
    """Le chemin d'une attaque, écrit au sol : une bande rouge et ses flèches."""
    a, b = V((x0, y0, 0)), V((x1, y1, 0)); L = (b - a).length; rz = math.degrees(math.atan2(b.y - a.y, b.x - a.x))
    with p.dans(placer(x0, y0, z, 0, 0, rz) @ placer(0, 0, 0, -90, 0, 0)):
        for s in (-1, 1): p.plaque([(0, s * l / 2 - 0.05), (L, s * l / 2 - 0.05), (L, s * l / 2 + 0.05), (0, s * l / 2 + 0.05)], 0.0, couleur)
        if fleches:
            for k in range(int(L / 1.1)): x = 0.5 + 1.1 * k; e = l * 0.32; p.plaque([(x, -e), (x + 0.42, 0), (x, e), (x + 0.24, e), (x + 0.66, 0), (x + 0.24, -e)][:6], 0.0, couleur)


def cercle_rouge(p, x, y, r, z=0.20):
    n = 28
    for k in range(n): a, b = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n; au_sol(p, [(math.cos(a) * r, math.sin(a) * r), (math.cos(b) * r, math.sin(b) * r), (math.cos(b) * (r - 0.1), math.sin(b) * (r - 0.1)), (math.cos(a) * (r - 0.1), math.sin(a) * (r - 0.1))][::1], z, "marque", x, y)


def portrait(nom, f, az=20, h=20, rz=0.0, marge=1.22, fiss=((-4.0, 2.2), (-1.4, 1.0), (0.6, 1.7), (3.8, 0.4)), decor=None, hero=None, taille=(800, 800), graine=9, **k):
    bpy.context.scene.objects["Sol"].scale = (16, 16, 1)
    p = Piece(nom, 3)
    with p.dans(placer(0, 0, 0.13, 0, 0, rz)): f(p, **k)
    d = Piece("traits", 1)
    if decor: decor(d)
    o = [p.en_objet(C)] + (heros(*hero) if hero else [])
    image("ar_" + nom, o, [sol_casse(0, 0, 11, 11, 1.7, graine, 0.10, [fiss], pas_ici={(5, 5), (5, 4), (4, 5), (6, 5), (5, 6)}), d.en_objet(C)] + herbe((-12, 12), (-10, 14), 40, eviter=lambda x, y: abs(x) < 9.4 and abs(y) < 9.4), ARENE, az, h, taille, marge)


def pion(): portrait("pion", pion_gladiateur, 14, 14, -4)
def tour(): portrait("tour", tour_en_char, 16, 20, -30, 1.12, taille=(1200, 800))
def fou_a(): portrait("fou_a", fou_augure, 14, 14, -8, noir=False)
def fou_b(): portrait("fou_b", fou_retiaire, 14, 14, -10)
def cavalier_a(): portrait("cavalier_a", cavalier_lancier, 14, 14, -10)
def cavalier_b(): portrait("cavalier_b", destrier, 14, 14, -40)
def reine_a(): portrait("reine_a", reine_imperatrice, 10, 17, -4, 1.12)
def reine_b(): portrait("reine_b", reine_championne, 14, 14, -10)


def boule_de_feu(p, x, y, z, d):
    d = V(d).normalized(); q = V((x, y, z)); p.boule(q, 0.34, "flamme", 2); p.boule(q + d * 0.10, 0.24, "flamme2", 2)
    for k in range(5): a = 2 * math.pi * k / 5; n = d.orthogonal().normalized(); n = n * math.cos(a) + d.cross(n) * math.sin(a); p.pointe(q - d * 0.1 + n * 0.17, q - d * (1.0 + 0.25 * (k % 2)) + n * 0.10, 0.17, "flamme" if k % 2 else "flamme2", 5)


def protege():
    """Un pion bondit devant l'Augure pour prendre la boule de feu à sa place."""
    p = Piece("scene", 3)
    with p.dans(placer(3.0, 1.9, 0.13, 0, 0, -48)): fou_augure(p, False)
    with p.dans(placer(1.15, 0.75, 0.95, -8, 6, -62)): pion_gladiateur(p, False, True, True)
    with p.dans(placer(4.3, -1.3, 0.13, 0, 0, -70)): pion_gladiateur(p, False)
    boule_de_feu(p, -0.75, -0.25, 1.75, (0.9, 0.42, 0.0))
    q = Piece("saut", 1); arc = [V((3.0 - 1.75 * u, 0.0 + 0.55 * u, 0.5 + 1.5 * math.sin(math.pi * u * 0.55))) for u in [k / 8 for k in range(8)]]
    o = [p.en_objet(C)] + heros(-3.4, -1.5, 60)
    image("ar_protege", o, [sol_casse(0.5, 0, 11, 9, 1.7, 12, 0.10, [((-6, -2.0), (-2.5, -0.6), (0.8, -1.8), (6, -0.8))])] + herbe((-12, 12), (-10, 14), 40, eviter=lambda x, y: abs(x) < 9.4 and abs(y) < 8), ARENE, 6, 20, (1200, 800), 1.10)


def charge():
    """La Tour s'aligne avec le héros, puis fonce."""
    p = Piece("scene", 3)
    with p.dans(placer(-4.2, 1.4, 0.13, 0, 0, 0)): tour_en_char(p, True)
    d = Piece("traits", 1); bande(d, -0.4, 1.4, 6.6, 1.4, 2.5)
    o = [p.en_objet(C)] + heros(5.0, 1.4, -90)
    image("ar_charge", o, [sol_casse(0, 0, 13, 9, 1.7, 21, 0.10, [((-8, 3.4), (-3, 2.6), (1, 3.6), (8, 2.8)), ((1.5, -6), (2.4, -2), (1.8, 0.2))]), d.en_objet(C)] + herbe((-14, 14), (-10, 14), 40, eviter=lambda x, y: abs(x) < 11 and abs(y) < 8), ARENE, 8, 28, (1200, 800), 1.10)


def arrivee():
    r = Piece("murs", 3); rempart(r, -20, -7.2, 8.5, [3, 3, 2, 3, 2, 1, 1]); rempart(r, 5.0, 17, 8.5, [1, 2, 2, 3, 2, 3, 3]); vieillir(r, 34, 6, 20, 16, 0.8, 3)
    for x in (-14.2, 14.0): r.lierre(courbe([(x, 7.8, 2.4), (x - 0.2, 7.75, 1.6), (x + 0.1, 7.75, 0.8)]), taille=0.5, pas=0.28, large=0.25)
    o = [r.en_objet(C), er.fait("cav", REPERES["cavalier_geant"], 1.0, 24, z=-0.2, t=1.28), er.fait("fou", REPERES["fou_casse"], -14.0, 18.0, rz=-4, t=1.15), er.fait("ech", REPERES["echiquier_brise"], 17.6, 23.5, rz=-14, t=1.0), er.fait("tour", REPERES["tour_en_ruine"], -25.5, 38, t=1.6),
         sol_casse(0, 1.2, 9, 7, 1.75, 6, 0.15, [((-8.0, 4.4), (-4.6, 3.3), (-1.8, 4.6), (1.2, 3.6), (4.0, 5.2), (8.4, 4.4)), ((-1.8, 4.6), (-2.9, 1.0), (-1.7, -1.6), (-3.0, -5.4)), ((4.0, 5.2), (3.2, 2.2), (5.0, -0.4), (4.2, -5.2))], {(2, 5), (3, 5), (8, 4)}, crateres=((-4.4, 0.6, 1.15), (0.9, 4.9, 0.8)), tranchees=((((1.6, -1.3), (3.4, 0.1), (5.2, -1.0), (7.9, 0.4)), 1.55),))]
    p = Piece("renverse", 3)
    with p.dans(placer(-8.4, 2.9, 0, 0, 0, 28) @ Matrix.Scale(0.40, 4)): er.roi_renverse(p)
    with p.dans(placer(10.2, 3.9, 0.55, 0, 86, -160) @ Matrix.Scale(0.42, 4)): entiere(p, "pion", True)
    with p.dans(placer(11.6, -0.3, 0) @ Matrix.Scale(0.42, 4)): tournee(p, PROFILS["tour"], True, lambda a: 3.0 + 0.8 * math.sin(math.radians(a)), "bas")
    # les pièces à moitié enterrées, entre le rempart et la statue
    with p.dans(placer(-6.4, 15.0, -2.2, 10, 24, 0) @ Matrix.Scale(0.62, 4)): entiere(p, "dame", False)
    with p.dans(placer(8.8, 13.4, -2.0, 6, -20, 0) @ Matrix.Scale(0.60, 4)): entiere(p, "roi", True)
    with p.dans(placer(-3.4, 11.4, -1.4, 12, -26, 0) @ Matrix.Scale(0.52, 4)): entiere(p, "pion", True)
    vieillir(p, 30, 12, 16, 16, 0.55, 13); terre(p, -5.6, 14.9, 1.4, 0.4, 1); terre(p, 8.2, 13.3, 1.4, 0.4, 2); terre(p, -3.8, 11.3, 0.9, 0.3, 3)
    g = Piece("guerre", 4)
    for x, y, t, n in ((-9.4, 10.6, 1.25, True), (4.6, 10.4, 1.25, False)): plantee(g, x, y, etendard, (4, 5 if n else -6), 0, h=5.4, noir=n)
    champ_de_bataille(g, 6.6, 6.2, 1.1, -14); champ_de_bataille(g, -5.6, -1.6, 1.0, 24, False)
    with g.dans(placer(11.4, 10.6, 0)): trophee(g)
    for x, y, a, b in ((-1.6, 9.2, 14, 10), (-0.9, 9.6, 8, -14), (2.4, 7.4, 18, 6), (-6.9, 7.2, 10, -16)): plantee(g, x, y, lance, (a, b), h=2.3)
    with g.dans(placer(-11.6, 6.4, 0.55, 60, 0, 20)): roue(g, 0.72)
    o += [p.en_objet(C), g.en_objet(C), bois([(-32, 36), (-27, 40), (-12, 38), (-7, 42), (13, 41), (22, 36), (28, 33), (32, 38), (-36, 28), (38, 28), (9, 46), (-18, 44)])]
    o += herbe((-26, 30), (-6, 40), 260, eviter=lambda x, y: abs(x) < 8.2 and -5.4 < y < 7.8) + lointain() + heros(-0.9, 1.6)
    vue("ar_arrivee", o, ARENE, (0.2, -21.5, 9.2), (0.2, 16.0, 3.9), 50, (1600, 1000))


def tel():
    """La salle vue sur le téléphone : l'arène et ses gladiateurs."""
    r = Piece("murs", 3); rempart(r, -13, 13, 9.2, [2, 2, 3, 3, 2, 2, 1, 2, 2, 3, 3, 2, 2]); vieillir(r, 40, 5, 16, 14, 0.7, 3)
    for x in (-4.6, 5.8): r.lierre(courbe([(x, 8.55, 1.9), (x + 0.2, 8.5, 1.1), (x - 0.1, 8.5, 0.4)]), taille=0.42, pas=0.26, large=0.22)
    q = Piece("tombees", 3)
    with q.dans(placer(-5.6, -3.0, 0.62, 0, 84, 200) @ Matrix.Scale(0.46, 4)): entiere(q, "pion", True)
    with q.dans(placer(5.7, 6.3, 0) @ Matrix.Scale(0.44, 4)): tournee(q, PROFILS["dame"], False, lambda a: 3.0 + 0.9 * math.sin(math.radians(a)), "bas")
    with q.dans(placer(5.7, -5.6, 0) @ Matrix.Scale(0.40, 4)): tournee(q, PROFILS["tour"], True, lambda a: 2.6 + 0.8 * math.sin(math.radians(a + 40)), "bas"); cailloux(q, (-2.6, -2.2, 1.0, 20, True), (3.0, -1.6, 0.8, 50, True))
    with q.dans(placer(-5.4, 13.0, -2.4, 6, 20, 0) @ Matrix.Scale(0.62, 4)): entiere(q, "dame", False)
    with q.dans(placer(7.4, 12.4, -1.8, 6, -20, 0) @ Matrix.Scale(0.60, 4)): entiere(q, "roi", True)
    vieillir(q, 30, 10, 12, 14, 0.5, 5); terre(q, -4.6, 12.9, 1.3, 0.35, 1); terre(q, 6.8, 12.3, 1.3, 0.35, 2)
    g = Piece("guerre", 4); plantee(g, -6.1, 7.9, etendard, (4, 4), h=3.9); plantee(g, 0.4, 8.0, etendard, (4, -3), h=3.7, noir=False); champ_de_bataille(g, -5.6, 3.6, 0.9, 10); champ_de_bataille(g, 5.7, 4.2, 0.85, -30, False); champ_de_bataille(g, -4.6, -7.6, 0.9, 40)
    for x, y in ((3.6, -6.8), (4.1, -7.2), (-6.4, 0.6)): plantee(g, x, y, lance, (12, 10), h=1.9)
    e = Piece("ennemis", 5)
    with e.dans(placer(0.2, 5.3, 0.13, 0, 0, -90) @ Matrix.Scale(0.82, 4)): tour_en_char(e, False)
    for x, y, z in ((-3.4, 3.4, -12), (3.6, 3.0, 18), (-2.9, -3.6, 160)):
        with e.dans(placer(x, y, 0.13, 0, 0, z)): pion_gladiateur(e, y < 0)
    with e.dans(placer(4.1, -3.2, 0.13, 0, 0, 140)): fou_augure(e, True)
    d = Piece("traits", 1); bande(d, 0.2, 2.4, 0.2, -5.6, 2.0)
    f1 = ((-6.3, 2.0), (-3.6, 1.2), (-1.4, 2.4), (1.6, 1.4), (4.0, 2.6), (6.3, 2.0)); f2 = ((-1.4, 2.4), (-2.2, -0.6), (-0.9, -3.0), (-2.0, -6.0)); f3 = ((4.0, 2.6), (3.2, -0.8), (4.6, -3.6))
    o = [r.en_objet(C), q.en_objet(C), g.en_objet(C), e.en_objet(C), d.en_objet(C), sol_casse(0, 0.4, 8, 8, 1.55, 27, 0.11, [f1, f2, f3], {(1, 5), (2, 1), (5, 6)}, crateres=((-4.2, 0.5, 1.0), (1.9, -4.7, 0.62)), tranchees=((((1.9, 0.9), (3.9, -0.1), (6.2, 0.9)), 1.35, 0.84),)), er.fait("cav", REPERES["cavalier_geant"], 1.6, 15.6, z=-1.5, t=0.60, tourne=-60)]
    o += herbe((-9, 9), (-14, 26), 150, eviter=lambda x, y: abs(x) < 6.3 and abs(y - 0.4) < 6.3) + heros(0.3, -1.4)
    sol = bpy.context.scene.objects["Sol"]; sol.scale = (4, 4, 1); pl.ECRAN, pl.TAILLE_VUE = (1080, 2340), 1080
    f = D / "rendus" / "e_ar_tel.png"; vue_du_jeu(nouvelle_camera("Camera"), o, sol, f, (0.6, -0.4, 0.0), plein_ecran=(150, 1900), ambiance=ARENE); f.with_suffix(".exr").unlink(); print("CASE tel")


CADRES = {"cavalier_geant": (14, 13, 25, 5.0, 0), "fou_casse": (12, 20, 17, 1.7, 2.0), "echiquier_brise": (10, 20, 22, 2.6, 0), "roi_renverse": (10, 22, 16, 1.6, 0), "tour_en_ruine": (12, 16, 19, 3.2, 0),
          "pieces_enterrees": (8, 20, 22, 1.7, 1.5), "pieces_prises": (12, 16, 28, 2.9, 0.7), "pendule_arretee": (10, 14, 19, 2.4, 0), "main_de_pierre": (12, 15, 17, 2.7, 0), "arene_effondree": (6, 14, 29, 4.0, 0)}
HEROS = {"cavalier_geant": (-4.4, -4.8), "fou_casse": (-1.6, -3.6), "echiquier_brise": (-1.8, -6.6), "roi_renverse": (0.4, -3.4), "tour_en_ruine": (-2.6, -4.4),
         "pieces_enterrees": (2.6, -3.6), "pieces_prises": (-5.6, -4.2), "pendule_arretee": (-0.4, -4.2), "main_de_pierre": (3.0, -3.0), "arene_effondree": (-3.4, -3.4)}


def un_repere(cle):
    r = CADRES[cle]; az, h, d, z = math.radians(r[0]), math.radians(r[1]), r[2] * 1.18, r[3]; mx = r[4]
    o = [er.fait(cle, REPERES[cle])] + herbe((-14, 14), (-12, 14), 80) + lointain(40) + heros(*HEROS[cle])
    if cle in ("fou_casse", "roi_renverse", "tour_en_ruine", "cavalier_geant"): g = Piece("guerre", 4); champ_de_bataille(g, *{"fou_casse": (-3.6, -2.2), "roi_renverse": (4.2, -2.9), "tour_en_ruine": (3.4, -4.6), "cavalier_geant": (5.4, -5.4)}[cle], 1.0, 8); o.append(g.en_objet(C))
    vue("ar_" + cle, o, ARENE, (mx + math.sin(az) * math.cos(h) * d, -math.cos(az) * math.cos(h) * d, z + math.sin(h) * d), (mx, 0, z), 36, (900, 720))


def terrain():
    """Le sol de près : une tranchée et des trous d'obus."""
    g = Piece("guerre", 4); champ_de_bataille(g, 6.0, -2.2, 1.0, 12); plantee(g, -1.5, 3.9, etendard, (6, 8), h=3.8)
    for x, y, a, b in ((-0.4, 3.0, 14, 12), (2.7, 3.4, 8, -16)): plantee(g, x, y, lance, (a, b), h=2.1)
    with g.dans(placer(-6.3, 2.4, 0.62, 56, 0, 20)): roue(g, 0.72)
    o = [g.en_objet(C)] + heros(0.7, -1.4)
    sol = sol_casse(0, 0, 11, 9, 1.7, 17, 0.10, [((-9, -2.6), (-4.6, -3.4), (-1.6, -2.4), (2.0, -3.6), (9, -2.8))], crateres=((-3.7, -1.1, 1.35), (4.6, -0.6, 0.85), (2.4, 5.2, 0.9)), tranchees=((((-7.6, 1.6), (-4.6, 2.8), (-1.9, 1.3), (1.6, 2.6), (4.2, 1.5), (9.0, 2.9)), 1.6),))
    vue("ar_terrain", o + [sol] + herbe((-14, 14), (-10, 14), 60, eviter=lambda x, y: abs(x) < 9.6 and abs(y) < 8), ARENE, (1.2, -13.0, 11.6), (0.1, 0.5, 0.0), 44, (1200, 800))


def boss(nom, f, hx, hy, az, h):
    """Les trois idées de boss, posées sur le nouveau sol."""
    bpy.context.scene.objects["Sol"].scale = (16, 16, 1)
    image("ar_" + nom, f() + heros(hx, hy), [sol_casse(0, 0, 13, 11, 2.0, 31, 0.10, [((-13, 4), (-6, 2.6), (-1, 4.4), (5, 3), (13, 4.4)), ((-1, 4.4), (-3.4, -1.5), (-1.6, -6), (-3, -11))], pas_ici={(i, j) for i in range(3, 11) for j in range(3, 9)})] + herbe((-18, 18), (-14, 20), 70, eviter=lambda x, y: abs(x) < 13 and abs(y) < 11), ARENE, az, h)


def gambit(): boss("gambit", mn.gambit, -3.4, -5.4, 20, 30)
def mains(): boss("mains", mn.mains, 0.6, -4.2, 10, 28)
def hydre(): boss("hydre", mn.hydre, -2.6, -5.6, 14, 26)


SCENES = ("terrain", "gambit", "mains", "hydre", "pion", "tour", "protege", "charge", "fou_a", "fou_b", "cavalier_a", "cavalier_b", "reine_a", "reine_b", "arrivee", "tel")
if __name__ == "__main__":
    (D / "rendus").mkdir(exist_ok=True)
    for nom in sys.argv[1:]:
        _scene_neuve(); C.clear(); C.update({**mn.C, **NB}); mn.C.update(C)
        un_repere(nom) if nom in REPERES else globals()[nom]()
