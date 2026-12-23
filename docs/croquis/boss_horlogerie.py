# Croquis de 4 boss qui ne sont PAS des humanoïdes, pour l'Horlogerie (planche : boss_horlogerie_idees.jpg).
# Se lance avec le Python de l'atelier 3D, dont il réutilise les outils (rien n'est écrit dans l'atelier) :
#   /home/user/hyper-atelier-3d/.venv/bin/python3 docs/croquis/boss_horlogerie.py veuve garde    (veuve, cerveau, dragon, oeil ;
#   garde, ouvert, jeu)   ->   une image dans docs/croquis/rendus/ (dossier ignoré par git)
import math, sys
from pathlib import Path
A = Path("/home/user/hyper-atelier-3d")
D = Path(__file__).resolve().parent
sys.path[:0] = [str(A / "outils"), str(A / "modeles" / "ennemis_horlogerie")]
import bpy
from mathutils import Matrix, Vector
from PIL import Image
from decor import Piece, courbe_douce as _courbe, placer
from formes_automates import COULEURS as COMMUNES
from commun import CACHES_CHEVALIER, CHEVALIER, ECHELLE_CHEVALIER, boite, compter_triangles, deplacer, importer_glb
from idees_decor import _scene_neuve, vue_de_pres
import planche as pl
from planche import nouvelle_camera, vue_du_jeu
from rendu_jeu import HORLOGERIE

def courbe_douce(points, n=3):
    return [Vector(q) for q in _courbe([tuple(q) for q in points], n)]


COULEURS = {**COMMUNES,
    "noir": (0.16, 0.16, 0.24), "noir_clair": (0.29, 0.30, 0.42), "noir_sombre": (0.08, 0.08, 0.13),
    "ivoire": (0.95, 0.90, 0.78), "quart": (0.86, 0.14, 0.12, 0.35),
    "or": (1.0, 0.62, 0.10, 0.45), "or_clair": (1.0, 0.80, 0.26, 0.6),
    "rubis": (1.0, 0.10, 0.12, 0.9), "rubis_clair": (1.0, 0.42, 0.34, 1.0), "braise": (1.0, 0.36, 0.10, 0.8),
    "cerveau": (0.92, 0.47, 0.42), "cerveau_clair": (0.98, 0.62, 0.55), "cerveau_sombre": (0.62, 0.24, 0.26),
    "vert": (0.35, 1.0, 0.72, 0.7), "membrane": (0.72, 0.30, 0.14), "membrane_claire": (0.88, 0.44, 0.20),
    "verre": (0.62, 0.90, 0.95)}


def anneau(p, centre, r, ep, couleur, axe="z", n=16, cotes=6):
    c = Vector(centre); pts = []
    for k in range(n + 1):
        a = 2 * math.pi * k / n; u, v = math.cos(a) * r, math.sin(a) * r
        pts.append(c + (Vector((u, v, 0)) if axe == "z" else Vector((u, 0, v)) if axe == "y" else Vector((0, u, v))))
    p.tube(pts, [ep] * len(pts), couleur, cotes, 0.0)


def cadran(p, r, y, heure=8.0, aiguille=True, centre=0.0, fele=False):
    """Un cadran du combat (il regarde -Y) : 12 repères, quart rouge de 9 h à midi, une grosse aiguille."""
    p.disque((0, y, 0), r, 0.10, "email", 28, chanfrein=0.01)
    p.plaque([(0.0, 0.0)] + [(-math.sin(a) * r * .97, math.cos(a) * r * .97) for a in (math.pi / 2 * k / 9 for k in range(10))], y - 0.012, "quart")
    for k in range(12):
        gros = k % 3 == 0
        with p.dans(placer(0, 0, 0, 0, 30 * k, 0)):
            w, b = (0.085, 0.66) if gros else (0.045, 0.78)
            p.plaque([(-w * r, b * r), (w * r, b * r), (w * r, .94 * r), (-w * r, .94 * r)], y - 0.022, "encre")
    if aiguille:
        with p.dans(placer(0, 0, 0, 0, 30 * heure, 0)):
            p.profil([(-.06 * r, centre * r - .2 * r * (centre == 0)), (.06 * r, centre * r - .2 * r * (centre == 0)), (.06 * r, .5 * r), (.17 * r, .5 * r), (0, .88 * r), (-.17 * r, .5 * r), (-.06 * r, .5 * r)], y - .16, y - .05, "encre", 0.0)


# ------------------------------------------------------------------ 1 · la Veuve de minuit
def patte(p, cote, angle, pose="sol", portee=1.0):
    a = math.radians(angle); d = Vector((math.cos(a) * cote, math.sin(a), 0))
    o = Vector((0, 0.35, 0))
    h = o + d * 1.95 + Vector((0, 0, 2.05 + 0.25 * math.sin(a)))
    if pose == "leve":
        g, f = o + d * 3.1 + Vector((0, -0.2, 4.7)), o + d * 5.0 + Vector((0, -0.9, 3.0))
    elif pose == "affale":
        g, f = o + d * 3.8 + Vector((0, 0, 1.5)), o + d * 5.9
    else:
        g, f = o + d * 3.45 * portee + Vector((0, 0, 3.75)), o + d * 5.15 * portee
    p.boule(h, 0.42, "laiton", 2)
    p.tube([h, h.lerp(g, 0.5), g], [0.24, 0.33, 0.20], "noir", 8, 0.0, aplati=0.7)
    p.tube([h.lerp(g, 0.55), h.lerp(g, 0.68)], [0.37, 0.34], "laiton_sombre", 8, 0.0, aplati=0.75)
    p.boule(g, 0.33, "laiton", 2)
    t = f - g
    p.tube([g, g + t * .16, g + t * .34, g + t * .52, f], [0.16, 0.20, 0.36, 0.22, 0.0], ["noir_clair", "noir", "noir", "noir"], 8, 0.0, aplati=0.45)
    p.tube([g + t * .30, g + t * .38], [0.40, 0.40], "laiton", 8, 0.0, aplati=0.6)


def veuve(etat="garde"):
    ouvert = etat != "garde"
    p = Piece("veuve", 1)
    for cote in (-1, 1):
        for i, ang in enumerate((-58, -31, -6, 19, 44, 69)):
            patte(p, cote, ang, "leve" if (i == 0 and not ouvert) else "affale" if ouvert else "sol")
    bas = 0.9 if ouvert else 0.0
    with p.dans(placer(0, 0.45, 2.75 - bas, -62, 0, 0)):
        p.boule((0, 0.95, 0.1), (2.0, 1.05, 2.0), "noir", 3)
        p.disque((0, -0.10, 0), 2.45, 0.95, "noir", 32, "noir", chanfrein=0.22)
        p.disque((0, -0.28, 0), 2.40, 0.32, "laiton", 32, "laiton_sombre", chanfrein=0.10)
        for k in range(24):
            with p.dans(placer(0, 0, 0, 0, 15 * k, 0)):
                p.pierre((0, 0.22, 2.42), (0.16, 0.40, 0.10), "laiton", chanfrein=0.0)
        # le remontoir et son anneau : c'est une montre à gousset
        p.tube([(0, 0.3, 2.35), (0, 0.3, 2.75)], [0.34, 0.34], "laiton_sombre", 10, 0.0)
        p.tube([(0, 0.3, 2.72), (0, 0.3, 3.25)], [0.52, 0.52], "laiton", 10, 0.1)
        anneau(p, (0, 0.3, 3.85), 0.62, 0.12, "laiton", "y", 14)
        if not ouvert:
            p.disque((0, -0.46, 0), 2.08, 0.22, "laiton", 32, "laiton_sombre", chanfrein=0.08)
            cadran(p, 1.86, -0.52, 8.0, centre=0.36)
            sablier_plat(p, -0.60)
        else:
            p.disque((0, -0.30, 0), 2.02, 0.10, "cuivre_sombre", 28, chanfrein=0.0)
            for x, z, r, n, c, t in ((-1.05, 1.02, 0.80, 11, "laiton", 0), (1.15, 0.92, 0.72, 10, "cuivre_clair", 12), (-1.22, -0.72, 0.66, 9, "acier_clair", 6), (1.10, -0.86, 0.80, 11, "laiton", 20), (0.0, 1.62, 0.36, 7, "acier_clair", 0)):
                p.roue_dentee((x, -0.52, z), r, n, 0.16, c, t, trou=0.55, moyeu="rubis")
            # le cœur : un sablier de rubis qui brille
            for s in (-1, 1):
                p.tube([(0, -0.80, 0.06 * s), (0, -0.80, 0.62 * s), (0, -0.80, 1.02 * s)], [0.15, 0.62, 0.66], ["rubis", "rubis_clair"], 14, 0.1)
                p.disque((0, -0.80, 0), 0.0001, 0.0001, "laiton", 3)
                p.tube([(0, -0.80, 1.02 * s), (0, -0.80, 1.22 * s)], [0.78, 0.78], "or", 14, 0.0)
            with p.dans(placer(0, -0.42, 2.10, -112, 0, 0)):
                with p.dans(placer(0, 0, -2.08, 0, 0, 0)):
                    p.disque((0, -0.10, 0), 2.08, 0.22, "laiton", 32, "laiton_sombre", chanfrein=0.08)
                    p.disque((0, 0.10, 0), 1.80, 0.06, "cuivre", 28, chanfrein=0.0)
                    for k in range(12):
                        with p.dans(placer(0, 0, 0, 0, 30 * k, 0)):
                            p.pierre((0, 0.17, 0.9), (0.10, 0.06, 1.1), "laiton", chanfrein=0.0)
    # la tête : huit yeux de rubis, deux crochets en aiguilles
    z = 1.75 - bas * 0.9
    p.boule((0, -2.15, z), (1.05, 0.95, 0.78), "noir", 3)
    p.tube([(0, -1.45, z + 0.12), (0, -1.20, z + 0.2)], [0.95, 1.02], "laiton", 14, 0.0, aplati=0.85)
    for c in (-1, 1):
        for x, y, h, r in ((0.27, -0.88, 0.34, 0.23), (0.66, -0.62, 0.34, 0.17), (0.40, -0.52, 0.68, 0.16), (0.80, -0.25, 0.52, 0.12)):
            p.boule((c * x, -2.15 + y, z + h), r, "rubis", 2)
        p.boule((c * 0.40, -2.95, z - 0.30), (0.26, 0.30, 0.26), "laiton", 2)
        p.tube(courbe_douce([(c * 0.40, -3.0, z - 0.30), (c * 0.52, -3.55, z - 0.45), (c * 0.24, -3.75, z - 1.25)], 3), [0.20, 0.21, 0.20, 0.18, 0.14, 0.08, 0.0], "acier_clair", 7)
    return [p.en_objet(COULEURS)]


def sablier_plat(p, y):
    p.disque((0, y + 0.06, 0), 0.66, 0.10, "noir", 20, chanfrein=0.02)
    for s in (-1, 1):
        p.profil([(0.07, 0.0), (0.40, 0.46 * s), (-0.40, 0.46 * s), (-0.07, 0.0)], y - 0.06, y + 0.04, "rubis", 0.0)


# ------------------------------------------------------------------ 2 · le Cerveau-moteur
def cerveau(etat="garde"):
    ouvert = etat != "garde"
    p = Piece("cerveau", 2)
    y0 = 0.8
    p.tour_en(0, y0, [(0.0, 3.2), (0.5, 3.2), (0.52, 2.9), (1.3, 2.75), (1.32, 3.0), (1.6, 3.0)], ["acier_sombre", "laiton", "acier", "laiton", "laiton"], 24)
    with p.dans(placer(0, y0, 1.62, -90, 0, 0)):
        p.roue_dentee((0, -0.30, 0), 3.35, 22, 0.30, "cuivre", 0, trou=0.0, haut=0.30, cote="cuivre_sombre")
    for k in range(16):
        a = math.radians(22.5 * k); p.boule((math.cos(a) * 3.22, y0 + math.sin(a) * 3.22, 0.27), 0.12, "laiton", 1)
    # le cerveau : deux moitiés de cuivre rose, des plis, des rouages pris dedans
    c = Vector((0, y0, 3.75))
    for s in (-1, 1):
        p.boule(c + Vector((s * 0.92, 0, 0)), (1.28, 1.95, 1.65), "cerveau_sombre", 3)
    import random
    h = random.Random(5)
    for s in (-1, 1):
        for i, (t0, f0, long) in enumerate(((0.45, 3.4, 9), (0.85, 3.9, 10), (0.9, 0.2, 9), (1.25, 4.3, 9), (1.25, 5.6, 8), (1.3, 1.2, 9), (0.40, 0.8, 8))):
            pts = []
            for k in range(long):
                t, f = t0 + 0.17 * math.sin(k * 1.25 + i), f0 + k * 0.19
                v = Vector((math.sin(t) * math.cos(f) * 1.31 * s, math.sin(t) * math.sin(f) * 1.99, math.cos(t) * 1.68))
                if v.x * s < -0.45: v.x = -0.45 * s
                pts.append(c + Vector((s * 0.92, 0, 0)) + v)
            pts = courbe_douce(pts, 2)
            p.tube(pts, [0.17] * len(pts), "cerveau_clair", 7, 0.5)
    p.tube([c + Vector((0, -1.75, 0.2)), c + Vector((0, -1.0, 1.35)), c + Vector((0, 0, 1.68)), c + Vector((0, 1.0, 1.35))], [0.14, 0.2, 0.22, 0.14], "cerveau_sombre", 7)
    for x, y, z, r, rx, ry in ((-1.55, -0.95, 1.05, 0.62, -52, -40), (1.45, 0.5, 1.30, 0.70, -70, 45), (-1.2, 1.0, 1.35, 0.5, -95, -35)):
        with p.dans(placer(x, y0 + y, 3.75 + z, rx, 0, ry)):
            p.roue_dentee((0, -0.10, 0), r, 10, 0.2, "laiton", 0, trou=0.5, moyeu="rubis")
    # l'œil unique : une horloge
    if ouvert:
        with p.dans(placer(0, y0 - 1.90, 3.45, -22, 0, 0)):
            p.disque((0, -0.25, 0), 1.10, 0.5, "laiton", 22, "laiton_sombre", chanfrein=0.10)
            p.disque((0, -0.32, 0), 0.92, 0.1, "ivoire", 22, chanfrein=0.02)
            p.boule((0, -0.35, -0.02), (0.56, 0.26, 0.56), "rubis", 3)
            p.profil([(0, 0.46), (0.11, 0), (0, -0.46), (-0.11, 0)], -0.66, -0.52, "encre", 0.0)
    # les quatre montants de la cloche, et la couronne
    for k in range(6):
        a = math.radians(60 * k + 30)
        d = Vector((math.cos(a), math.sin(a), 0))
        if ouvert and math.sin(a) < -0.9: continue
        pts = [Vector((0, y0, 0)) + d * r + Vector((0, 0, z)) for r, z in ((2.72, 1.6), (2.78, 3.6), (2.35, 5.1), (1.35, 6.0), (0.5, 6.25))]
        p.tube(courbe_douce(pts, 2), [0.13] * (4 * 2 + 1), "laiton", 7, 0.0)
    p.tour_en(0, y0, [(6.05, 0.75), (6.45, 0.85), (6.5, 0.5), (7.0, 0.45)], ["laiton", "laiton_sombre", "laiton"], 16)
    # les tuyaux : ses bras. Ils rampent au sol et finissent en pinces ou en bouches
    for s in (-1, 1):
        for i, (pts, r) in enumerate(((((2.4, 0.2, 1.0), (4.4, -0.2, 2.6), (5.3, -1.6, 1.6), (4.7, -3.2, 0.9)), 0.36), (((2.5, 1.4, 1.0), (5.0, 1.8, 3.4), (6.2, 0.6, 2.4), (6.4, -0.9, 1.7)), 0.28),
                                      (((1.7, 2.6, 1.2), (3.0, 3.4, 5.2), (4.4, 2.8, 6.4), (4.8, 1.4, 5.8)), 0.28))):
            ch = courbe_douce([Vector((s * x, y + y0 - 0.8, z)) for x, y, z in pts], 4)
            p.tube(ch, [r] * len(ch), "cuivre" if i != 1 else "acier", 9, 0.0)
            for k in range(1, len(ch) - 1, 3):
                v = (ch[k + 1] - ch[k]).normalized() * 0.11
                p.tube([ch[k] - v, ch[k] + v], [r * 1.32] * 2, "laiton", 9, 0.0)
            b, t = ch[-1], (ch[-1] - ch[-2]).normalized()
            if i == 0:
                p.boule(b, r * 1.5, "laiton", 2)
                cote = t.cross(Vector((0, 0, 1))).normalized()
                for e in (-1, 0, 1):
                    q = b + t * 0.55 + (cote * e * 0.75 if e else Vector((0, 0, 0.62)))
                    p.tube([b, q, b + t * 1.35 + (cote * e * 0.2)], [0.18, 0.2, 0.0], "acier_clair", 6)
            else:
                p.tube([b, b + t * 0.35, b + t * 0.7], [r * 1.1, r * 1.35, r * 1.9], "laiton", 10, 0.0)
                p.tube([b + t * 0.66, b + t * 0.72], [r * 1.5, r * 1.4], "braise", 10, 0.0)
    # le bouclier : la porte ronde d'un coffre
    if not ouvert:
        with p.dans(placer(0, y0 - 2.75, 3.15, -24, 0, 0)):
            p.disque((0, -0.10, 0), 2.05, 0.45, "acier", 30, "acier_sombre", chanfrein=0.10)
            p.disque((0, -0.24, 0), 1.92, 0.2, "laiton", 30, "laiton_sombre", chanfrein=0.06)
            cadran(p, 1.68, -0.30, 8.0)
            p.disque((0, -0.50, 0), 0.26, 0.2, "rubis", 14, chanfrein=0.04)
    else:
        with p.dans(placer(3.1, y0 - 2.2, 2.6, -14, 0, 62)):
            p.disque((0, -0.10, 0), 2.05, 0.45, "acier", 30, "acier_sombre", chanfrein=0.10)
            p.disque((0, -0.24, 0), 1.92, 0.2, "laiton", 30, "laiton_sombre", chanfrein=0.06)
            cadran(p, 1.68, -0.30, 0.0)
    return [p.en_objet(COULEURS)]


# ------------------------------------------------------------------ 3 · le Dragon à ressort
def dragon(etat="garde"):
    sol = etat != "garde"
    p = Piece("dragon", 3)
    dz = -2.6 if sol else 0.0
    if sol:
        axe = courbe_douce([Vector(q) for q in ((0.4, -3.6, 0.75), (0.3, -2.0, 0.9), (0.0, 0.0, 1.0), (0.3, 1.8, 0.9), (1.6, 3.2, 0.7), (3.6, 3.4, 0.5), (4.9, 2.2, 0.35))], 5)
    else:
        axe = courbe_douce([Vector(q) for q in ((0.0, -3.5, 3.1), (0.0, -2.2, 4.3), (0.0, 0.0, 4.2), (0.2, 2.0, 3.7), (1.6, 3.4, 3.9), (3.4, 3.4, 3.6), (4.6, 2.2, 3.0))], 5)
    n = len(axe)
    def gros(i): 
        u = i / (n - 1)
        return 0.34 + 0.52 * math.exp(-((u - 0.33) / 0.17) ** 2) if u < 0.9 else 0.30
    p.tube(axe, [gros(i) * 0.55 * (1 - 0.5 * i / n) for i in range(n)], "noir", 8)
    # le corps : un immense ressort de laiton
    spire, tours = [], 17
    N = tours * 10
    for k in range(N + 1):
        u = 0.06 + 0.88 * k / N; f = u * (n - 1); i = min(int(f), n - 2); c = axe[i].lerp(axe[i + 1], f - i)
        t = (axe[i + 1] - axe[i]).normalized(); a = Vector((1, 0, 0)); a = (a - t * a.dot(t)).normalized() if abs(t.x) < 0.9 else Vector((0, 0, 1)); b = t.cross(a)
        r = gros(f) * (1.12 - 0.35 * u); w = 2 * math.pi * tours * k / N
        spire.append(c + a * math.cos(w) * r + b * math.sin(w) * r)
    p.tube(spire, [0.13] * len(spire), "laiton", 6, 0.0)
    for i in (3, 13, 17, 21, 25):      # la crête : des rouages debout
        r = 0.62 * (1.1 - i / n * 0.7)
        with p.dans(placer(*(axe[i] + Vector((0, 0, gros(i) * 0.9))), 0, 0, 90)):
            p.roue_dentee((0, -0.07, 0), r, 8, 0.14, "cuivre_clair", 10, trou=0.0)
    # la tête
    t = axe[0]
    with p.dans(placer(t.x, t.y, t.z, 12 if not sol else 0, 0, 0)):
        p.boule((0, 0, 0.1), (0.78, 0.86, 0.66), "noir", 3)
        p.pierre((0, -1.05, -0.05), (0.98, 1.40, 0.48), "noir", chanfrein=0.14, pince=0.7)
        p.pierre((0, -0.95, -0.55 if not sol else -0.42), (0.80, 1.30, 0.24), "noir_clair", (16 if not sol else 4, 0, 0), chanfrein=0.08)
        p.pierre((0, -0.95, -0.16), (0.62, 1.05, 0.12), "braise", chanfrein=0.0)
        for c in (-1, 1):
            p.boule((c * 0.50, -0.62, 0.40), (0.20, 0.28, 0.17), "rubis", 2)
            p.boule((c * 0.24, -1.66, 0.40), 0.10, "braise", 1)
            p.tube(courbe_douce([(c * 0.45, 0.1, 0.55), (c * 0.85, 0.75, 1.0), (c * 0.75, 1.55, 1.75)], 3), [0.20, 0.19, 0.17, 0.14, 0.11, 0.06, 0.0], "ivoire", 7)
            for k in range(3): p.pointe((c * 0.36, -0.75 - k * 0.32, 0.02), (c * 0.38, -0.78 - k * 0.32, -0.28), 0.09, "ivoire")
    # le poitrail : l'horloge
    k0 = 8
    with p.dans(placer(axe[k0].x, axe[k0].y - 0.1, axe[k0].z + gros(k0) * 0.85, -78, 0, 0)):
        p.disque((0, -0.12, 0), 1.12, 0.35, "laiton", 24, "laiton_sombre", chanfrein=0.07)
        if sol:
            p.boule((0, -0.12, 0), (0.86, 0.34, 0.86), "rubis", 3); p.roue_dentee((0, -0.50, 0), 0.52, 9, 0.12, "or_clair", 0, trou=0.5)
        else:
            cadran(p, 0.98, -0.16, 8.0)
    # les ailes : des aiguilles d'horloge et des voiles de cuivre
    ep = axe[k0]
    for c in (-1, 1):
        base = ep + Vector((c * 0.6, -0.2, 0.2))
        if sol: coude, bouts = ep + Vector((c * 2.7, -0.9, 0.5)), [ep + Vector((c * x, y, z)) for x, y, z in ((5.9, -2.6, -0.8), (6.3, -0.4, -0.85), (5.2, 1.7, -0.85), (3.2, 2.7, -0.8))]
        else: coude, bouts = ep + Vector((c * 2.6, -0.8, 1.5)), [ep + Vector((c * x, y, z)) for x, y, z in ((6.3, -1.9, 2.3), (6.9, 0.5, 1.5), (5.7, 2.6, 0.8), (3.3, 3.2, 0.3))]
        p.tube([base, base.lerp(coude, 0.5), coude], [0.26, 0.24, 0.20], "noir", 8)
        p.boule(coude, 0.34, "laiton", 2)
        for i, b in enumerate(bouts):
            d = b - coude
            p.tube([coude, coude + d * .55, coude + d * .70, b], [0.11, 0.12, 0.26, 0.0], "noir", 7, 0.0, aplati=0.5)
        arr = ep + Vector((c * 0.5, 1.5, 0.05))
        for i, (a, b) in enumerate(zip(bouts, bouts[1:] + [arr])):
            q1 = coude + (a - coude) * 0.90; q2 = coude + (b - coude) * 0.90 if i < 3 else arr
            m = (q1 + q2) * 0.5; m = m + (coude - m) * 0.22
            pts = [coude, q1, m, q2]; bas = [q - Vector((0, 0, 0.05)) for q in pts]
            f = [[0, 1, 2], [0, 2, 3], [6, 5, 4], [7, 6, 4], [1, 5, 6, 2], [2, 6, 7, 3]]
            p.ajouter(pts + bas, f, ["membrane" if i % 2 else "membrane_claire"] * 6)
        q = [base, coude, arr]; b2 = [v - Vector((0, 0, 0.05)) for v in q]
        p.ajouter(q + b2, [[0, 1, 2], [5, 4, 3]], "membrane")
        # les serres
        s0 = ep + Vector((c * 0.55, 0.9, -0.4))
        if not sol:
            p.tube([s0, s0 + Vector((c * 0.4, 0.2, -0.9)), s0 + Vector((c * 0.4, -0.5, -1.4))], [0.24, 0.2, 0.16], "acier", 7)
            for e in (-1, 0, 1): p.tube([s0 + Vector((c * 0.4, -0.5, -1.4)), s0 + Vector((c * 0.4 + e * 0.3, -0.95, -1.6)), s0 + Vector((c * 0.4 + e * 0.3, -0.95, -2.1))], [0.13, 0.12, 0.0], "acier_clair", 5)
    # le bout de la queue : un balancier
    b, t = axe[-1], (axe[-1] - axe[-2]).normalized()
    e = b + t * 0.8
    p.tube([b, e], [0.12, 0.12], "laiton_sombre", 7)
    with p.dans(placer(e.x, e.y, e.z, -65, 0, 0)):
        p.disque((0, -0.10, 0), 0.72, 0.24, "or", 20, "laiton_sombre", chanfrein=0.06)
    return [p.en_objet(COULEURS)]


def pendule(x, y, casse=False):
    p = Piece("pendule%s" % x, 4)
    with p.dans(placer(x, y, 0)):
        p.tour([(0.0, 0.95), (0.35, 0.95), (0.36, 0.72), (0.8, 0.62), (2.3, 0.55), (2.32, 0.8), (2.6, 0.85)], ["acier_sombre", "laiton", "cuivre", "cuivre", "laiton", "laiton"], 10)
        if not casse:
            p.boule((0, 0, 3.35), 0.62, "vert", 3)
            anneau(p, (0, 0, 3.35), 0.86, 0.07, "laiton", "z", 16); anneau(p, (0, 0, 3.35), 0.86, 0.07, "laiton", "x", 16)
    return p.en_objet(COULEURS)


# ------------------------------------------------------------------ 4 · l'Œil et ses deux pinces
def pince(p, centre, taille, rx, ry, rz, ferme=0.0, couleur="laiton"):
    """Une main géante sans bras : un poignet de cloche, un rouage, quatre griffes en aiguilles. Elle regarde vers le bas (-Z)."""
    with p.dans(placer(*centre, rx, ry, rz) @ Matrix.Scale(taille, 4)):
        p.tour([(0.10, 0.95), (0.25, 1.0), (0.8, 0.85), (0.82, 1.0), (1.05, 1.0), (1.07, 0.62), (1.6, 0.5)], ["acier_sombre", couleur, couleur, "laiton_sombre", "laiton_sombre", "acier"], 16)
        with p.dans(placer(0, 0, 1.62, -90, 0, 0)):
            p.roue_dentee((0, -0.16, 0), 0.80, 10, 0.2, "cuivre_clair", 0, trou=0.45, moyeu="rubis")
        for k in range(4):
            a = math.radians(90 * k + 45); d = Vector((math.cos(a), math.sin(a), 0)); w = 1.0 - 0.5 * ferme
            pts = [d * 0.72 + Vector((0, 0, 0.35)), d * (1.55 * w) + Vector((0, 0, 0.12)), d * (1.80 * w) + Vector((0, 0, -0.85)), d * (1.25 * w * w) + Vector((0, 0, -1.75))]
            p.boule(pts[1], 0.27, "laiton_sombre", 2)
            p.tube(pts, [0.24, 0.25, 0.30, 0.0], ["noir", "noir", "noir_clair"], 7, 0.0, aplati=0.7)


def oeil(etat="garde"):
    ouvert = etat != "garde"
    p = Piece("oeil", 5)
    z0, y0 = (2.35, 0.6) if ouvert else (4.35, 0.9)
    with p.dans(placer(0, y0, z0, -30, 0, 0)):
        p.boule((0, 1.15, 0), (2.05, 1.40, 2.05), "noir", 3)
        with p.dans(placer(0, 0, 0)):
            p.roue_dentee((0, -0.20, 0), 2.75, 24, 0.55, "laiton", 0, trou=0.0, haut=0.30, cote="laiton_sombre")
            p.disque((0, -0.42, 0), 2.28, 0.4, "cuivre", 30, "cuivre_sombre", chanfrein=0.10)
        if not ouvert:
            for k in range(6):      # la paupière : six lames, comme un appareil photo, le cadran dessus
                with p.dans(placer(0, 0, 0, 0, 60 * k, 0)):
                    p.profil([(-0.2, 0.1), (1.1, 1.72), (0.2, 2.05), (-1.0, 1.78)], -0.62, -0.44, "acier" if k % 2 else "acier_clair", 0.02)
            cadran(p, 1.72, -0.70, 8.0, centre=0.40)
            p.disque((0, -0.78, 0), 0.62, 0.1, "noir", 20, chanfrein=0.02)
            p.disque((0, -0.84, 0), (0.17, 0.50), 0.1, "rubis", 14, chanfrein=0.02)
        else:
            p.boule((0, -0.20, 0), (1.92, 1.05, 1.92), "ivoire", 3)
            p.boule((0, -0.62, 0), (1.12, 0.84, 1.12), "rubis", 3)
            p.boule((0, -1.12, 0), (0.30, 0.42, 0.80), "noir_sombre", 3)
            for k in range(6):
                with p.dans(placer(0, 0, 0, 0, 60 * k + 12, 0)):
                    p.profil([(-0.35, 1.62), (0.45, 1.70), (0.2, 2.15), (-0.7, 2.05)], -0.80, -0.55, "acier" if k % 2 else "acier_clair", 0.02)
            for k in range(7):
                a = 0.9 * k; r1, r2 = 1.25, 1.75
                p.tube([(math.cos(a) * r1, -0.98, math.sin(a) * r1), (math.cos(a + .1) * r2, -0.62, math.sin(a + .1) * r2)], [0.05, 0.03], "rouge", 4, 0.0)
    # les chaînes : il pend du plafond
    for x, y in ((-1.5, 0.6), (1.5, 0.6), (0, 1.4)):
        for k in range(9 if not ouvert else 5):
            z = z0 + 2.0 + k * 0.52 if not ouvert else z0 + 1.2 + k * 0.25
            xx = x if not ouvert else x * (1 + k * 0.28)
            anneau(p, (xx, y0 + y + (0 if not ouvert else k * 0.3), z if not ouvert else max(0.2, 2.6 - k * 0.6)), 0.30, 0.085, "acier_clair", "y" if k % 2 else "x", 9, 5)
    if ouvert:
        pince(p, (-4.4, -0.6, 1.0), 0.95, 70, 25, 20, 0.7); pince(p, (4.5, 0.2, 1.3), 1.25, 80, -20, -30, 0.7, "cuivre")
    else:
        pince(p, (-4.2, -1.6, 4.3), 0.95, -14, 14, 0, 0.0); pince(p, (4.1, -2.3, 2.1), 1.30, -8, -6, 20, 0.15, "cuivre")
    return [p.en_objet(COULEURS)]


IDEES = {"veuve": veuve, "cerveau": cerveau, "dragon": dragon, "oeil": oeil}
VUES = {"garde": ("garde", 22.0, 30.0), "ouvert": ("ouvert", -20.0, 40.0)}


def heros(x, y):
    h = importer_glb(CHEVALIER, CACHES_CHEVALIER, ECHELLE_CHEVALIER, "Idle"); deplacer(h, Vector((x, y, 0))); return h


def fabrique(nom, etat, jeu=False):
    o = IDEES[nom](etat)
    if nom == "dragon": o += [pendule(-5.6, 2.6, etat != "garde"), pendule(5.9, 4.6 if not jeu else 5.2, etat != "garde")]
    return o


def rendre(nom, vue):
    (D / "rendus").mkdir(exist_ok=True)
    sol = _scene_neuve(); im = D / "rendus" / f"{nom}_{vue}.png"
    if vue.startswith("jeu"):
        o = fabrique(nom, "garde", True); bpy.context.view_layer.update()
        for b in o: b.matrix_world = Matrix.Translation((0, {'veuve': 0.9, 'cerveau': 0.6, 'dragon': 0.9, 'oeil': 0.2}[nom], 0)) @ b.matrix_world
        o += heros(-1.2, -5.2); bpy.context.view_layer.update()
        pl.ECRAN, pl.TAILLE_VUE = (1080, 2340), 1080
        e = vue_du_jeu(nouvelle_camera("Camera"), o, sol, im, (0.0, -1.5, 0.0), ambiance=HORLOGERIE); e.save(im); print(e.size); return
    etat, az, h = VUES[vue]
    o = fabrique(nom, etat); bpy.context.view_layer.update(); mi, ma = boite(o)
    print(f"CASE {nom} {vue} {compter_triangles(o)} tri, {ma.x-mi.x:.1f} x {ma.z-mi.z:.1f} x {ma.y-mi.y:.1f} m, bas {mi.z:.2f}")
    if vue == "garde": o = o + heros(-3.4 if nom != "dragon" else -2.8, mi.y - 0.4)
    else: o = o + heros(-1.9, mi.y - 1.0)
    vue_de_pres(o, sol, im, HORLOGERIE, az, h)


if __name__ == "__main__":
    rendre(sys.argv[1], sys.argv[2])
