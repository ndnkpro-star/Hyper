# Croquis du 24/12/2026 (2e idée de la personne pour l'Échiquier) : les Ruines du monde 1, mais avec des pièces d'échecs géantes, tombées,
# cassées, un grand cavalier de pierre et un échiquier brisé. Deux teintes : « g » (tout en noir et blanc) et « v » (avec de la verdure).
#   /home/user/hyper-atelier-3d/.venv/bin/python3 docs/croquis/echiquier_ruines.py arrivee_g   ->   docs/croquis/rendus/e_arrivee_g.png
# Les noms possibles : arrivee, tel, et chaque repère de REPERES, suivis de _g ou _v.
import math, random, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import mondes_nouveaux as mn
from mondes_nouveaux import V, Piece, placer, courbe, au_sol, carre, rond, posee, heros, bpy, Matrix, Image, pl
from mondes_nouveaux import nouvelle_camera, rendre, viser, vue_du_jeu, maillages_visibles, habiller_comme_le_jeu, couleurs_du_jeu, lire_exr, _scene_neuve, D

PIERRE = {"b": (0.90, 0.88, 0.83), "b2": (0.74, 0.72, 0.68), "b3": (0.60, 0.59, 0.57), "n": (0.20, 0.20, 0.25), "n2": (0.31, 0.31, 0.37), "n3": (0.13, 0.13, 0.17),
          "casse": (0.52, 0.51, 0.52), "casse2": (0.40, 0.40, 0.42), "trou": (0.07, 0.07, 0.10), "fente": (0.30, 0.29, 0.31), "dalle_b": (0.84, 0.82, 0.78), "dalle_n": (0.24, 0.24, 0.29),
          "m1": (0.66, 0.66, 0.65), "m2": (0.56, 0.56, 0.57), "m3": (0.78, 0.77, 0.74), "danger": (0.95, 0.12, 0.10, 0.55)}
VERT = {**PIERRE, "herbe": (0.40, 0.52, 0.24), "herbe2": (0.50, 0.62, 0.28), "herbe3": (0.33, 0.45, 0.22), "mousse": (0.46, 0.62, 0.22), "mousse2": (0.62, 0.74, 0.30),
        "f1": (0.22, 0.40, 0.24), "f2": (0.32, 0.54, 0.28), "f3": (0.46, 0.66, 0.32), "ecorce": (0.42, 0.30, 0.22), "lierre": (0.20, 0.44, 0.20), "lierre_clair": (0.36, 0.60, 0.26), "tige": (0.30, 0.26, 0.18),
        "ciel": (0.62, 0.72, 0.74), "loin1": (0.52, 0.64, 0.62), "loin2": (0.44, 0.57, 0.52), "colline": (0.40, 0.54, 0.38)}
GRIS = {**PIERRE, "herbe": (0.44, 0.44, 0.45), "herbe2": (0.49, 0.49, 0.49), "herbe3": (0.40, 0.40, 0.42), "mousse": (0.40, 0.40, 0.41), "mousse2": (0.56, 0.56, 0.56),
        "f1": (0.17, 0.17, 0.20), "f2": (0.25, 0.25, 0.28), "f3": (0.38, 0.38, 0.40), "ecorce": (0.30, 0.30, 0.32), "lierre": (0.20, 0.20, 0.22), "lierre_clair": (0.36, 0.36, 0.38), "tige": (0.2, 0.2, 0.2),
        "ciel": (0.72, 0.72, 0.73), "loin1": (0.60, 0.60, 0.62), "loin2": (0.50, 0.50, 0.52), "colline": (0.44, 0.44, 0.46)}
AMB = {**mn.BASE, "couleur_soleil": (1.0, 0.97, 0.92), "energie_soleil": 1.0, "hauteur_soleil": 44.0, "direction_soleil": -42.0, "couleur_ombres": (0.42, 0.45, 0.58), "energie_ombres": 0.55}
AMBIANCES = {"v": {**AMB, "couleur_sol": VERT["herbe"], "saturation": 1.05}, "g": {**AMB, "couleur_ombres": (0.46, 0.46, 0.52), "couleur_sol": GRIS["herbe"]}}
C = {}
def bruit(k, f=1.0): return math.sin(k * 4.3 + 1.0) * f


# ------------------------------------------------------------------ les pièces géantes, sans visage (ce sont des statues)
PROFILS = {
    "fou": [(0, 2.2), (0.55, 2.2), (0.6, 1.98), (1.05, 1.88), (1.1, 1.62), (1.5, 1.42), (2.2, 1.04), (3.4, 0.80), (4.5, 0.74), (4.55, 1.24), (4.85, 1.24), (4.9, 0.88), (5.15, 0.88), (5.4, 1.18), (6.0, 1.46), (6.6, 1.40), (7.4, 1.02), (8.1, 0.44), (8.3, 0.12)],
    "roi": [(0, 2.3), (0.6, 2.3), (0.65, 2.05), (1.1, 1.95), (1.15, 1.65), (1.6, 1.45), (2.6, 1.05), (4.6, 0.86), (4.65, 1.4), (4.95, 1.4), (5.0, 1.0), (5.25, 1.0), (5.3, 1.2), (5.6, 1.2), (5.65, 0.98), (7.4, 1.46), (7.6, 1.46), (7.65, 1.1), (8.0, 0.4)],
    "dame": [(0, 2.2), (0.6, 2.2), (0.65, 2.0), (1.1, 1.88), (1.15, 1.6), (1.6, 1.4), (2.6, 1.0), (4.4, 0.82), (4.45, 1.32), (4.75, 1.32), (4.8, 0.96), (5.1, 0.96), (6.7, 1.45), (6.9, 1.5), (6.95, 1.0), (7.3, 0.8), (7.6, 0.3)],
    "pion": [(0, 1.7), (0.5, 1.7), (0.55, 1.5), (0.95, 1.42), (1.0, 1.2), (1.4, 1.0), (2.3, 0.66), (3.1, 0.56), (3.15, 1.0), (3.4, 1.0), (3.45, 0.6), (3.6, 0.7), (4.0, 1.0), (4.5, 1.12), (5.0, 1.0), (5.4, 0.62), (5.58, 0.1)],
    "tour": [(0, 2.7), (0.6, 2.7), (0.65, 2.4), (1.1, 2.3), (1.15, 2.0), (1.8, 1.85), (3.4, 1.62), (5.0, 1.62), (5.05, 2.15), (5.4, 2.2), (6.1, 2.25)],
}
def teintes(noir): return ("n", "n2", "n3") if noir else ("b", "b2", "b3")


def rayon(prof, z):
    for (z0, r0), (z1, r1) in zip(prof, prof[1:]):
        if z <= z1: return r0 + (r1 - r0) * max(z - z0, 0) / max(z1 - z0, 1e-6)
    return prof[-1][1]


def tournee(p, prof, noir, coupe=None, garder="bas", n=26, creux=0.35, dedans="casse", graine=0.0):
    """Une pièce tournée ; coupe(angle en degrés) = la hauteur de la cassure ; garder : la moitié du « bas » ou du « haut »."""
    c, c2, _ = teintes(noir)
    ring = [[], []]; pts, num, faces, cols = [], {}, [], []
    def pt(k, z):
        a = 2 * math.pi * k / n; r = rayon(prof, z); q = (round(math.cos(a) * r, 4), round(math.sin(a) * r, 4), round(z, 4))
        if q not in num: num[q] = len(pts); pts.append(q)
        return num[q]
    zc = [None if coupe is None else min(coupe(360 * k / n) + bruit(k + graine, 0.13), prof[-1][0]) for k in range(n)]
    borne = lambda k, z: z if zc[k] is None else min(z, zc[k]) if garder == "bas" else max(z, zc[k])
    for i in range(len(prof) - 1):
        for k in range(n):
            s = (k + 1) % n; f = []
            for q in (pt(k, borne(k, prof[i][0])), pt(s, borne(s, prof[i][0])), pt(s, borne(s, prof[i + 1][0])), pt(k, borne(k, prof[i + 1][0]))):
                if q not in f: f.append(q)
            if len(f) > 2: faces.append(f); cols.append(c2 if prof[i + 1][0] - prof[i][0] < 0.4 and prof[i][1] > 0.9 and i % 2 == 0 else c)
    if coupe is not None:
        m = sum(zc) / n; pts.append((0, 0, m - creux if garder == "bas" else m + creux)); o = len(pts) - 1
        for k in range(n): faces.append([pt(k, borne(k, zc[k])), pt((k + 1) % n, borne((k + 1) % n, zc[(k + 1) % n])), o]); cols.append(dedans)
    p.ajouter(pts, faces, cols)


def tete_du_fou(p, noir):
    p.boule((0, 0, 8.5), 0.36, teintes(noir)[1], 2)
    pts = []      # la fente du fou, qui suit l'arrondi de la tête
    for k in range(7):
        a, z = math.radians(-90 + 17 * (k - 3)), 6.55 + 0.27 * (k - 3); q = rayon(PROFILS["fou"], z) * 0.99; pts.append((math.cos(a) * q, math.sin(a) * q, z))
    p.tube(pts, [0.05, 0.15, 0.17, 0.17, 0.17, 0.15, 0.05], "trou" if not noir else "b3", 6, 0.0)


def croix(p, noir):
    c = teintes(noir)[1]; p.pierre((0, 0, 7.9), (0.42, 0.42, 1.6), c, chanfrein=0.06, pince=1.25); p.pierre((0, 0, 8.55), (1.3, 0.42, 0.42), c, chanfrein=0.06)


def creneaux(p, noir, r=2.0, z=6.1, sauter=(), n=8):
    for k in range(n):
        if k in sauter: continue
        a = 360 / n * k + 12
        with p.dans(placer(math.cos(math.radians(a)) * r, math.sin(math.radians(a)) * r, z - 0.05, 0, 0, a + 90)): p.pierre((0, 0, 0), (0.98, 0.6, 0.95), teintes(noir)[0], chanfrein=0.07, ecart=0.03)


def couronne(p, noir):
    for k in range(9):
        a = 2 * math.pi * k / 9; d = V((math.cos(a), math.sin(a), 0)); p.pointe(d * 1.3 + V((0, 0, 6.8)), d * 1.62 + V((0, 0, 7.75)), 0.36, teintes(noir)[0], 5)
    p.boule((0, 0, 7.6), 0.42, teintes(noir)[1], 2)


def entiere(p, nom, noir):
    tournee(p, PROFILS[nom], noir, (lambda a: 99.0) if nom == "zz" else None)
    {"fou": tete_du_fou, "roi": croix, "tour": creneaux, "dame": couronne}.get(nom, lambda *_: None)(p, noir)
    if nom == "tour": p.tour([(6.02, 1.6), (6.12, 1.6), (6.13, 0.0)], "trou", 20)


def cheval(p, noir=False, usee=True):
    """La grande tête de cheval d'un cavalier d'échecs ; elle regarde +x, 8 m du cou aux oreilles."""
    c, c2, c3 = teintes(noir)
    cou = [(2.1, 0), (2.2, 0.8), (1.95, 1.9), (1.4, 2.9), (1.05, 3.8), (1.2, 4.6), (1.7, 5.6), (1.6, 7.3), (0.7, 8.0), (-0.3, 7.95), (-1.25, 7.5), (-2.05, 6.7), (-2.6, 5.6), (-2.8, 4.3), (-2.7, 2.9), (-2.45, 1.5), (-2.4, 0)]
    tete = [(0.9, 4.9), (1.7, 4.42), (2.5, 4.05), (3.2, 3.72), (3.8, 3.55), (4.3, 3.72), (4.52, 4.2), (4.5, 4.85), (4.1, 5.45), (3.4, 6.15), (2.7, 6.95), (2.1, 7.55), (1.4, 8.0), (0.5, 8.1), (-0.4, 7.3), (0.0, 5.8)]
    p.profil(cou, -1.22, 1.22, c, 0.34); p.profil(tete, -0.92, 0.92, c, 0.26)
    p.tube([(1.9, 0, 0.2), (1.95, 0, 1.3), (1.55, 0, 2.6), (1.15, 0, 3.7)], [0.9, 1.0, 0.85, 0.5], c, 9, 0.3)      # le poitrail
    for s in (-1, 1):
        p.boule((1.5, s * 0.62, 5.55), (1.15, 0.62, 1.15), c, 3); p.boule((3.85, s * 0.45, 4.55), (0.62, 0.55, 0.66), c, 2)      # la joue, le naseau
        p.boule((4.12, s * 0.90, 4.72), (0.17, 0.12, 0.24), "trou", 1)
        with p.dans(placer(2.35, s * 0.90, 6.35, 0, 38, 0)): p.pierre((0, 0, -0.18), (0.74, 0.30, 0.40), "trou", chanfrein=0.06); p.pierre((0, s * 0.05, 0.20), (1.05, 0.46, 0.20), c2, chanfrein=0.05)
        p.tube([(4.35, s * 0.86, 4.12), (3.7, s * 0.95, 4.16), (3.1, s * 0.95, 4.42)], [0.06, 0.075, 0.03], "fente", 5, 0.0)
        for i in range(6):      # les mèches de la crinière, sculptées sur le cou
            t = i / 5; a = V((-0.5 - 1.95 * math.sin(t * 1.55), s * 1.12, 7.5 - 5.6 * t)); q = a + V((1.35 - 0.3 * t, s * 0.16, -1.05))
            p.tube(courbe([a, a.lerp(q, 0.5) + V((0.18, s * 0.10, 0.16)), q], 2), [0.42, 0.44, 0.36, 0.22, 0.0], c2, 6, 0.0, aplati=0.7)
    for i in range(8):      # la crinière, en crête derrière la nuque
        t = i / 7; x, z, a = -0.1 - 2.65 * math.sin(t * 1.57), 7.95 - 5.9 * t ** 1.15, -8 - 92 * t
        with p.dans(placer(x, 0, z, 0, a, 0)): p.pierre((0, 0, -0.35), (0.96, 0.98, 1.2), (c2, c3)[i % 2], chanfrein=0.12, pince=0.6)
    p.tube(courbe([(1.0, 0, 8.05), (1.75, 0, 7.85), (2.45, 0, 7.1)], 2), [0.42, 0.46, 0.4, 0.28, 0.0], c2, 6, 0.0)      # le toupet
    for s in (-1, 1):
        if s == 1 and usee: p.tube([(0.7, 0.55, 7.8), (0.75, 0.62, 8.35)], [0.45, 0.38], "casse", 7, 0.0); continue      # une oreille cassée
        p.pointe((0.7, s * 0.55, 7.7), (0.95, s * 0.72, 9.6), 0.5, c, 6, ventre=0.35)
    if usee:
        for pts in ([(-0.2, -1.25, 6.3), (0.15, -1.25, 5.3), (-0.25, -1.25, 4.4), (0.1, -1.25, 3.3), (-0.1, -1.25, 2.6)], [(0.15, -1.25, 5.3), (0.8, -1.25, 4.75)], [(-0.25, -1.25, 4.4), (-1.0, -1.25, 3.9)]):
            p.tube(pts, [0.05] + [0.08] * (len(pts) - 2) + [0.0], "fente", 4, 0.0)


# ------------------------------------------------------------------ ce qui pousse, ce qui est tombé
def mousse(p, *touffes):
    for i, (x, y, z, r) in enumerate(touffes):
        for k, (dx, dy, e) in enumerate(((0, 0, 0.62), (0.62, 0.16, 0.44), (-0.55, 0.10, 0.48), (0.12, -0.42, 0.36))): p.boule((x + dx * r, y + dy * r, z), (r * e, r * e * 0.9, r * e * 0.48), ("mousse", "mousse2")[(i + k) % 2], 1, 0.12)


def cailloux(p, *pierres):
    for i, (x, y, t, rz, noir) in enumerate(pierres): p.pierre((x, y, -0.08), (t, t * 0.8, t * 0.72), teintes(noir)[i % 2], (6, -7, rz), 0.08, 0.06, 0.88)


def sapin(p, x, y, h=6.0, c="f1", c2="f2"):
    p.tube([(x, y, 0), (x, y, h * 0.25)], [h * 0.05, h * 0.045], "ecorce", 6, 0.0)
    for i, (z, r) in enumerate(((0.16, 0.26), (0.40, 0.20), (0.62, 0.14))): p.tube([(x, y, h * z), (x, y, h * (z + 0.40))], [h * r, 0.0], (c, c2)[i % 2], 8, 0.0, facettes=True)


def arbre(p, x, y, h=6.0):
    p.tube(courbe([(x, y, 0), (x + 0.2, y, h * 0.3), (x, y, h * 0.6)], 2), [h * 0.07, h * 0.055, h * 0.05, h * 0.045, h * 0.03], "ecorce", 7, 0.0)
    for dx, dz, r, c in ((0, 0.74, 0.30, "f2"), (-0.22, 0.60, 0.22, "f1"), (0.24, 0.62, 0.22, "f1"), (0.05, 0.92, 0.18, "f3")): p.boule((x + dx * h, y + dx * h * 0.3, dz * h), (r * h, r * h, r * h * 0.78), c, 2, 0.10, dessus="f3" if c != "f1" else "f2", limite=0.62)


def rempart(p, x0, x1, y, hauts, noir=False, rz=0.0, ep=1.0):
    """Un mur de blocs noirs et blancs, usés, plus ou moins haut (en rangs de 0,75 m)."""
    n = len(hauts); l = (x1 - x0) / n
    with p.dans(placer((x0 + x1) / 2, y, 0, 0, 0, rz)):
        for k, h in enumerate(hauts):
            for j in range(h): p.pierre((x0 - (x0 + x1) / 2 + l * (k + 0.5), 0, 0.75 * j), (l * 0.985, ep, 0.74), "m3" if (k + j) % 2 else "dalle_n", chanfrein=0.06, ecart=0.025)
            if h > 1: p.pierre((x0 - (x0 + x1) / 2 + l * (k + 0.5), 0, 0.75 * h), (l * 1.0, ep * 1.24, 0.26), ("m1", "m2")[k % 2], chanfrein=0.06, ecart=0.02)


# ------------------------------------------------------------------ les grands repères
def fait(nom, f, x=0.0, y=0.0, rz=0.0, z=0.0, t=1.0, **k):
    p = Piece(nom, 3)
    with p.dans(placer(x, y, z, 0, 0, rz) @ Matrix.Scale(t, 4)): f(p, **k)
    return p.en_objet(C)


def cavalier_geant(p, tourne=-52):
    p.pierre((0, 0, 0), (7.6, 7.6, 0.7), "m2", chanfrein=0.12, ecart=0.05); p.pierre((0, 0, 0.68), (6.6, 6.6, 0.6), "m1", chanfrein=0.12, ecart=0.05)
    with p.dans(placer(0, 0, 1.25)):
        p.tour([(0, 3.05), (0.6, 3.05), (0.65, 2.8), (1.1, 2.75), (1.15, 2.55), (1.7, 2.45), (1.75, 2.9), (2.0, 2.9), (2.05, 2.4)], ["b", "b2", "b", "b2", "b", "b2", "b", "b2"], 26)
        with p.dans(placer(0, 0, 1.95, 0, 0, tourne)): cheval(p); mousse(p, (-0.5, -0.2, 8.05, 0.6), (3.2, 0.1, 6.35, 0.45), (-2.5, -0.3, 5.7, 0.5))
    mousse(p, (-2.4, -2.6, 1.32, 0.9), (2.6, -2.2, 1.32, 0.7), (-1.9, -1.9, 2.95, 0.6), (3.2, -3.2, 0.72, 0.7), (-3.4, -3.3, 0.72, 0.6))
    p.lierre(courbe([(-1.2, -2.6, 3.3), (-1.5, -3.05, 2.4), (-1.3, -3.2, 1.6), (-1.9, -3.4, 0.8)]), taille=0.5, pas=0.3, large=0.25)
    cailloux(p, (4.4, -3.6, 1.2, 20, False), (5.2, -2.4, 0.8, -30, False), (-4.8, -3.4, 0.9, 40, False), (3.0, -4.6, 0.6, 10, False))


def fou_casse(p):
    coupe = lambda a: 3.45 + 0.42 * math.sin(math.radians(a + 200))
    tournee(p, PROFILS["fou"], True, coupe, "bas", graine=1)
    with p.dans(placer(2.5, -1.2, 1.22, 0, 92, -20) @ placer(0, 0, -3.0, 0, 0, -28)): tournee(p, PROFILS["fou"], True, coupe, "haut", graine=1); tete_du_fou(p, True)
    cailloux(p, (1.7, -2.6, 0.8, 20, True), (2.5, -0.4, 0.6, -30, True), (0.6, -3.0, 0.5, 60, True), (-2.6, -1.8, 0.7, 10, True), (5.6, -4.6, 0.5, 35, True))
    mousse(p, (-0.9, -1.6, 1.08, 0.6), (0.9, -1.55, 1.08, 0.5), (4.6, -2.0, 2.4, 0.6), (6.1, -2.5, 2.6, 0.5), (-1.5, 0.9, 1.1, 0.5))


def echiquier_brise(p, t=1.5):
    """Un échiquier de 12 m, planté de travers dans la terre, fendu en deux ; un coin est tombé."""
    manque = {(7, 7), (6, 7), (7, 6), (0, 7)}
    def moitie(gauche):
        for i in range(8):
            for j in range(8):
                if (i < 4 + (j % 3 == 1) - (j % 4 == 2)) != gauche or (i, j) in manque: continue
                p.pierre(((i - 3.5) * t, (j - 3.5) * t, 0), (t * 0.985, t * 0.985, 0.62), "dalle_b" if (i + j) % 2 else "dalle_n", chanfrein=0.05, ecart=0.015)
                for a, dx, dy in ((i == 0, -1, 0), (i == 7, 1, 0), (j == 0, 0, -1), (j == 7, 0, 1)):
                    if a: p.pierre(((i - 3.5) * t + dx * (t / 2 + 0.24), (j - 3.5) * t + dy * (t / 2 + 0.24), -0.06), (0.48 if dx else t, 0.48 if dy else t, 0.82), "m2", chanfrein=0.06, ecart=0.02)
    with p.dans(placer(-0.35, 0.4, 3.2, 40, -5, -6)): moitie(True)
    with p.dans(placer(0.75, -0.3, 2.35, 29, 9, 7)): moitie(False)
    with p.dans(placer(6.2, -4.2, 0.0, 6, -8, 34)): p.pierre((0, 0, -0.2), (t, t, 0.62), "dalle_b", chanfrein=0.05); p.pierre((t, 0, -0.2), (t, t, 0.62), "dalle_n", chanfrein=0.05)
    cailloux(p, (-6.8, -4.4, 0.9, 20, True), (4.4, -5.2, 0.6, -20, False), (-3.4, -5.4, 0.7, 45, False), (0.6, -5.5, 0.5, 5, True))
    mousse(p, (-4.6, -5.0, 0.1, 0.9), (3.2, -4.9, 0.1, 0.8), (-0.4, -5.2, 0.1, 0.7))


def roi_renverse(p):
    with p.dans(placer(-4.0, 0, 1.75, 0, 82, 0)): entiere(p, "roi", False)
    mousse(p, (-3.4, 0, 3.85, 0.6), (0.4, -0.2, 2.75, 0.55), (2.7, -0.2, 2.35, 0.6), (-1.9, -0.9, 2.1, 0.5))
    p.lierre(courbe([(-0.4, -0.7, 2.4), (-0.5, -1.25, 1.6), (-0.2, -1.35, 0.9), (-0.6, -1.7, 0.25)]), taille=0.45, pas=0.28, large=0.22)
    cailloux(p, (-5.6, -1.9, 0.9, 20, False), (5.4, -1.6, 0.6, -20, False), (1.6, -2.2, 0.5, 40, False))


def tour_en_ruine(p):
    """Une tour d'échecs grande comme une vraie tour, ouverte devant."""
    def coupe(a): d = abs((a - 292 + 180) % 360 - 180); return 9 if d > 74 else 2.0 + 4.6 * (d / 74) ** 1.5
    tournee(p, PROFILS["tour"], False, coupe, "bas", 34, 3.4, "casse2", 2)
    creneaux(p, False, sauter=(5, 6, 7))
    p.profil([(-0.62, 0), (0.62, 0), (0.62, 1.5), (0.4, 2.0), (0, 2.25), (-0.4, 2.0), (-0.62, 1.5)], -2.72, -1.5, "trou", 0.0)
    cailloux(p, (0.9, -3.4, 1.3, 20, False), (2.3, -2.9, 0.9, -30, False), (-1.7, -3.3, 0.8, 50, False), (3.2, -1.7, 1.1, 10, False), (1.8, -4.4, 0.7, 35, False), (-3.2, -1.9, 0.7, 15, False))
    mousse(p, (-1.9, -1.4, 1.15, 0.6), (2.2, -0.8, 1.15, 0.6), (-0.9, 1.9, 6.95, 0.6))
    p.lierre(courbe([(-1.55, -1.1, 5.0), (-1.45, -1.35, 3.9), (-1.6, -1.2, 2.8), (-1.55, -1.7, 1.6)]), taille=0.5, pas=0.3, large=0.24)


REPERES = {"cavalier_geant": cavalier_geant, "fou_casse": fou_casse, "echiquier_brise": echiquier_brise, "roi_renverse": roi_renverse, "tour_en_ruine": tour_en_ruine}


# ------------------------------------------------------------------ le sol, le lointain
def sol_en_damier(x0, y0, n, m, t, graine=4, trous=0.16, rouges=()):
    """L'échiquier de la salle : des dalles usées, des trous où l'herbe a poussé."""
    h = random.Random(graine); p = Piece("damier", 1)
    for i in range(n):
        for j in range(m):
            bord = i in (0, n - 1) or j in (0, m - 1); x, y = x0 + (i - (n - 1) / 2) * t, y0 + (j - (m - 1) / 2) * t
            if h.random() < (trous * 2.1 if bord else trous * 0.35) and (i, j) not in rouges: continue
            r = t * 0.485; con = [(-r, -r), (r, -r), (r, r), (-r, r)]
            if h.random() < (0.45 if bord else 0.14): k = h.randrange(4); a = V(con[k]).to_2d(); b, c = V(con[k - 1]).to_2d(), V(con[(k + 1) % 4]).to_2d(); con[k:k + 1] = [tuple(a.lerp(b, 0.45)), tuple(a.lerp(c, 0.38))]
            col = "dalle_b" if (i + j) % 2 else "dalle_n"; au_sol(p, con, 0.03, col, x, y, h.uniform(-1.6, 1.6))
            if (i, j) in rouges: au_sol(p, carre(t * 0.88), 0.045, "danger", x, y); au_sol(p, carre(t * 0.70), 0.055, col, x, y); au_sol(p, carre(t * 0.32), 0.065, "danger", x, y)
    return p.en_objet(C)


def herbe(xs, ys, nombre, graine=2, eviter=None):
    h = random.Random(graine); p = Piece("herbe", 1)
    for _ in range(nombre):
        x, y = h.uniform(*xs), h.uniform(*ys)
        if eviter and eviter(x, y): continue
        r = h.uniform(0.5, 2.4); au_sol(p, [(math.cos(a) * r * h.uniform(0.7, 1.1), math.sin(a) * r * h.uniform(0.6, 1.0)) for a in [2 * math.pi * k / 9 for k in range(9)]], 0.006 + h.random() * 0.008, h.choice(("herbe2", "herbe3", "herbe2")), x, y)
    q = Piece("brins", 1)
    for _ in range(nombre // 2):
        x, y = h.uniform(*xs), h.uniform(*ys)
        if eviter and eviter(x, y): continue
        for k in range(3): a = h.uniform(-0.5, 0.5); q.pointe((x + k * 0.10, y, 0), (x + k * 0.10 + a * 0.4, y - 0.05, h.uniform(0.25, 0.55)), 0.05, "herbe2", 3)
    return [p.en_objet(C), q.en_objet(C)]


def lointain(y=70.0):
    """Le ciel et deux rangs de silhouettes : des pièces hautes comme des montagnes. À plat, sans contour, comme dans le jeu."""
    out = []
    def plat(nom, couleur, contours, yy):
        me = bpy.data.meshes.new(nom); pts, fs = [], []
        for con in contours: fs.append(list(range(len(pts), len(pts) + len(con)))); pts += [(x, yy, z) for x, z in con]
        me.from_pydata(pts, [], fs); me.update(); m = bpy.data.materials.new(nom); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); e = nt.nodes.new("ShaderNodeEmission"); s = nt.nodes.new("ShaderNodeOutputMaterial")
        lin = [((v + 0.055) / 1.055) ** 2.4 for v in C[couleur]]; e.inputs["Color"].default_value = (*lin, 1); nt.links.new(e.outputs[0], s.inputs[0]); m["fait"] = True; me.materials.append(m)
        o = bpy.data.objects.new(nom, me); o["sans_contour"] = True; bpy.context.scene.collection.objects.link(o); out.append(o)
    def silhouette(nom, x, e, z=-3.0):
        pr = PROFILS[nom]; c = [(x + r * e, z + h * e) for h, r in pr] + [(x - r * e, z + h * e) for h, r in reversed(pr)]
        return c
    plat("ciel", "ciel", [[(-400, -60), (400, -60), (400, 200), (-400, 200)]], y + 60)
    dents = [[(x + a * 3.0, z), (x + b * 3.0, z), (x + b * 3.0, z + 3.2), (x + a * 3.0, z + 3.2)] for x, z in ((-46, 15.0),) for a, b in ((-2.2, -1.2), (-0.5, 0.5), (1.2, 2.2))]
    plat("loin1", "loin1", [silhouette("roi", 8, 4.2), silhouette("dame", -20, 3.6), silhouette("fou", 34, 3.6), silhouette("tour", -46, 3.0), silhouette("pion", 56, 3.8), silhouette("pion", -72, 4.2), *dents,
                            [(7, 30), (9, 30), (9, 37), (7, 37)], [(4.8, 32.6), (11.2, 32.6), (11.2, 34.6), (4.8, 34.6)]], y + 40)
    plat("loin2", "loin2", [silhouette("pion", x, e) for x, e in ((-34, 2.0), (-8, 1.7), (21, 1.9), (45, 2.3), (-58, 2.4))], y + 22)
    plat("colline", "colline", [[(-300, -20)] + [(x, 2.6 + 1.8 * math.sin(x * 0.07) + 1.1 * math.sin(x * 0.19 + 2)) for x in range(-300, 301, 6)] + [(300, -20)]], y + 10)
    return out


def bois(places, graine=5):
    h = random.Random(graine); p = Piece("bois", 4)
    for i, (x, y) in enumerate(places): (sapin if i % 3 else arbre)(p, x, y, h.uniform(5.0, 8.0))
    return p.en_objet(C)


# ------------------------------------------------------------------ les vues
def vue(nom, objets, ambiance, ici, la, champ, taille):
    sol = bpy.context.scene.objects["Sol"]; sol.scale = (9, 9, 1); bpy.context.view_layer.update()
    habiller_comme_le_jeu([o for o in maillages_visibles(objets)], sol, ambiance)
    s = bpy.context.scene; s.render.use_freestyle = False; s.cycles.diffuse_bounces = s.cycles.glossy_bounces = 0
    cam = nouvelle_camera("Vue"); cam.data.sensor_fit = "HORIZONTAL"; cam.data.angle_x = math.radians(champ); cam.data.clip_end = 900.0; viser(cam, V(ici), V(la))
    f = D / "rendus" / f"e_{nom}.png"; rendre(cam, f.with_suffix(".exr"), taille)
    Image.fromarray((couleurs_du_jeu(lire_exr(f.with_suffix(".exr")), ambiance) * 255 + 0.5).astype("uint8"), "RGB").save(f); f.with_suffix(".exr").unlink(); print("CASE", nom)


def arrivee(nom, amb):
    r = Piece("murs", 3); rempart(r, -20, -7.2, 8.5, [3, 3, 2, 3, 2, 1, 1]); rempart(r, 5.0, 17, 8.5, [1, 2, 2, 3, 2, 3, 3])
    mousse(r, (-18.4, 8.4, 2.55, 0.7), (-13.4, 8.4, 2.55, 0.6), (11.5, 8.4, 2.55, 0.7), (8.0, 8.4, 1.8, 0.5)); r.lierre(courbe([(-14.2, 7.8, 2.4), (-14.4, 7.75, 1.6), (-14.1, 7.75, 0.8)]), taille=0.5, pas=0.28, large=0.25)
    r.lierre(courbe([(14.0, 7.8, 2.4), (14.2, 7.75, 1.6), (13.9, 7.75, 0.8)]), taille=0.5, pas=0.28, large=0.25)
    o = [r.en_objet(C), fait("cav", cavalier_geant, 1.0, 24, z=-0.2, t=1.28), fait("fou", fou_casse, -14.0, 18.0, rz=-4, t=1.15), fait("ech", echiquier_brise, 16.2, 22.5, rz=-14, t=1.0), fait("tour", tour_en_ruine, -25.5, 38, t=1.6),
         sol_en_damier(0, 1.2, 8, 7, 1.75)]
    p = Piece("renverse", 3)
    with p.dans(placer(-7.6, 2.6, 0, 0, 0, 28) @ Matrix.Scale(0.40, 4)): roi_renverse(p)
    with p.dans(placer(8.6, 3.6, 0.55, 0, 86, -160) @ Matrix.Scale(0.42, 4)): entiere(p, "pion", True)
    with p.dans(placer(10.8, 0.2, 0, 0, 0, 0) @ Matrix.Scale(0.42, 4)): tournee(p, PROFILS["tour"], True, lambda a: 3.0 + 0.8 * math.sin(math.radians(a)), "bas")
    o += [p.en_objet(C), bois([(-32, 36), (-27, 40), (-12, 38), (-7, 42), (13, 41), (22, 36), (28, 33), (32, 38), (-36, 28), (38, 28), (9, 46), (-18, 44)])]
    o += herbe((-26, 30), (-6, 40), 260, eviter=lambda x, y: abs(x) < 7.4 and -5.2 < y < 7.6) + lointain() + heros(-0.9, 1.6)
    vue(nom, o, amb, (0.2, -21.5, 9.2), (0.2, 16.0, 3.9), 50, (1600, 1000))


def tel(nom, amb):
    """La salle vue sur le téléphone."""
    r = Piece("murs", 3); rempart(r, -13, 13, 9.2, [2, 2, 3, 3, 2, 2, 1, 2, 2, 3, 3, 2, 2]); mousse(r, (-7, 9.2, 2.55, 0.6), (3, 9.2, 1.75, 0.5), (8, 9.2, 2.5, 0.6))
    for x in (-4.6, 5.8): r.lierre(courbe([(x, 8.55, 1.9), (x + 0.2, 8.5, 1.1), (x - 0.1, 8.5, 0.4)]), taille=0.42, pas=0.26, large=0.22)
    with r.dans(placer(-5.4, 3.4, 0.62, 0, 84, 200) @ Matrix.Scale(0.46, 4)): entiere(r, "pion", True)
    with r.dans(placer(5.7, 6.0, 0) @ Matrix.Scale(0.44, 4)): tournee(r, PROFILS["dame"], False, lambda a: 3.0 + 0.9 * math.sin(math.radians(a)), "bas")
    with r.dans(placer(5.6, -5.4, 0) @ Matrix.Scale(0.40, 4)): tournee(r, PROFILS["tour"], True, lambda a: 2.6 + 0.8 * math.sin(math.radians(a + 40)), "bas"); cailloux(r, (-2.6, -2.2, 1.0, 20, True), (3.0, -1.6, 0.8, 50, True))
    with r.dans(placer(-5.7, -7.2, 0.5, 0, 0, 70) @ Matrix.Scale(0.36, 4)): entiere(r, "zz" if False else "roi", False) if False else None
    rouges = {(k, 5) for k in range(8)} | {(2, k) for k in range(8)}
    o = [r.en_objet(C), sol_en_damier(0, 0.4, 8, 8, 1.55, 4, 0.13, rouges - {(2, 5)}), fait("cav", cavalier_geant, 2.4, 15.2, z=-1.5, t=0.60, tourne=-60), fait("fou", fou_casse, -7.4, 14.6, t=0.74, z=-0.3)]
    for x, y in ((0.8, 6.8), (2.4, 7.2), (-0.8, 7.0)): o.append(posee("pion", x, y, False))
    o += [posee("tour", -2.35, 2.75, False), posee("cavalier", 3.9, -2.6, True, tourne=-150)] + herbe((-9, 9), (-14, 26), 150, eviter=lambda x, y: abs(x) < 6.3 and abs(y - 0.4) < 6.3) + heros(0.6, -0.8)
    sol = bpy.context.scene.objects["Sol"]; sol.scale = (4, 4, 1); pl.ECRAN, pl.TAILLE_VUE = (1080, 2340), 1080
    f = D / "rendus" / f"e_{nom}.png"; vue_du_jeu(nouvelle_camera("Camera"), o, sol, f, (0.6, -0.4, 0.0), plein_ecran=(150, 1900), ambiance=amb); f.with_suffix(".exr").unlink(); print("CASE", nom)


def repere(nom, amb, cle):
    r = {"cavalier_geant": (14, 13, 25, 5.0), "fou_casse": (12, 20, 17, 1.7), "echiquier_brise": (10, 20, 22, 2.6), "roi_renverse": (10, 22, 16, 1.6), "tour_en_ruine": (12, 16, 19, 3.2)}[cle]
    az, h, d, z = math.radians(r[0]), math.radians(r[1]), r[2] * 1.18, r[3]; mx = 2.0 if cle == "fou_casse" else 0.0
    o = [fait(cle, REPERES[cle])] + herbe((-12, 12), (-10, 12), 70) + lointain(40) + heros(*{"cavalier_geant": (-4.4, -4.8), "fou_casse": (-1.6, -3.6), "echiquier_brise": (-1.8, -6.6), "roi_renverse": (0.4, -3.4), "tour_en_ruine": (-2.6, -4.4)}[cle])
    vue(nom, o, amb, (mx + math.sin(az) * math.cos(h) * d, -math.cos(az) * math.cos(h) * d, z + math.sin(h) * d), (mx, 0, z), 36, (900, 720))


if __name__ == "__main__":
    (D / "rendus").mkdir(exist_ok=True)
    for nom in sys.argv[1:]:
        _scene_neuve(); cle, t = nom.rsplit("_", 1); C.clear(); C.update(VERT if t == "v" else GRIS); mn.C.update({k: v for k, v in C.items() if k not in mn.C})
        if cle in REPERES: repere(nom, AMBIANCES[t], cle)
        else: globals()[cle](nom, AMBIANCES[t])
