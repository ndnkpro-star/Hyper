# Croquis des nouveaux mondes proposés le 24/12/2026 : l'Échiquier, et 4 univers pour le second monde.
# Se lance avec le Python de l'atelier 3D, dont il réutilise les outils (rien n'est écrit dans l'atelier) :
#   /home/user/hyper-atelier-3d/.venv/bin/python3 docs/croquis/mondes_nouveaux.py pion   ->   docs/croquis/rendus/m_pion.png
# Les noms possibles : la liste SCENES, tout en bas.
import math, random, sys
from pathlib import Path
A = Path("/home/user/hyper-atelier-3d")
D = Path(__file__).resolve().parent
sys.path[:0] = [str(A / "outils"), str(A / "modeles" / "ennemis_horlogerie")]
import bpy
from mathutils import Matrix, Vector
from PIL import Image
from decor import Piece, courbe_douce as _courbe, placer
from commun import CACHES_CHEVALIER, CHEVALIER, ECHELLE_CHEVALIER, deplacer, importer_glb, maillages_visibles
from idees_decor import _scene_neuve
import planche as pl
from planche import nouvelle_camera, rendre, viser, vue_du_jeu
from rendu_jeu import couleurs_du_jeu, habiller_comme_le_jeu, lire_exr

V = Vector


def courbe(points, n=3):
    return [V(q) for q in _courbe([tuple(q) for q in points], n)]


C = {
    # l'Échiquier
    "blanc": (0.93, 0.91, 0.87), "blanc2": (0.74, 0.72, 0.70), "noir": (0.13, 0.13, 0.17), "noir2": (0.27, 0.27, 0.33),
    "case_b": (0.80, 0.79, 0.77), "case_n": (0.19, 0.19, 0.23), "danger": (0.95, 0.12, 0.10, 0.55), "vide": (0.03, 0.03, 0.05),
    "oeil_b": (1.0, 1.0, 1.0, 1.6), "oeil_n": (0.05, 0.05, 0.07), "velours": (0.72, 0.06, 0.12), "velours2": (0.45, 0.03, 0.08),
    "or": (1.0, 0.66, 0.16, 0.25), "or2": (0.72, 0.42, 0.08), "trace": (0.95, 0.12, 0.10, 0.8),
    # les yokai
    "vermillon": (0.86, 0.16, 0.10), "vermillon2": (0.58, 0.08, 0.08), "encre": (0.10, 0.09, 0.14), "creme": (0.96, 0.88, 0.72),
    "ivoire": (0.98, 0.94, 0.84), "langue": (0.95, 0.30, 0.36), "bois": (0.48, 0.28, 0.16), "bois2": (0.32, 0.18, 0.12),
    "lanterne": (1.0, 0.52, 0.14, 0.9), "lanterne2": (1.0, 0.72, 0.30, 1.1), "violet": (0.52, 0.28, 0.60), "violet2": (0.74, 0.46, 0.78),
    "kappa": (0.36, 0.66, 0.34), "kappa2": (0.62, 0.80, 0.42), "carapace": (0.42, 0.30, 0.18), "eau": (0.30, 0.74, 0.98, 0.7),
    "silure": (0.16, 0.36, 0.46), "silure2": (0.26, 0.52, 0.60), "ventre": (0.92, 0.78, 0.62), "jaune": (1.0, 0.86, 0.20, 1.0),
    "rose": (0.98, 0.60, 0.70), "rose2": (0.88, 0.42, 0.56), "pierre": (0.50, 0.50, 0.54), "pierre2": (0.34, 0.33, 0.40), "terre": (0.10, 0.07, 0.10),
    "dalle_y": (0.33, 0.30, 0.44),
    # le papier
    "p_rouge": (0.92, 0.26, 0.22), "p_rouge2": (0.68, 0.14, 0.18), "p_vert": (0.40, 0.76, 0.36), "p_vert2": (0.22, 0.54, 0.32),
    "p_orange": (0.98, 0.58, 0.18), "p_orange2": (0.80, 0.38, 0.12), "p_blanc": (0.98, 0.96, 0.92), "p_blanc2": (0.80, 0.80, 0.84),
    "p_bleu": (0.26, 0.52, 0.86), "p_bleu2": (0.16, 0.34, 0.64), "p_jaune": (1.0, 0.82, 0.24), "p_jaune2": (0.86, 0.60, 0.12),
    "p_violet": (0.50, 0.28, 0.72), "p_violet2": (0.32, 0.16, 0.52), "crayon": (0.55, 0.62, 0.74), "carton": (0.72, 0.56, 0.38),
    # l'arcade
    "n_vert": (0.25, 1.0, 0.40, 0.75), "n_vert2": (0.08, 0.48, 0.20), "n_rose": (1.0, 0.24, 0.66, 0.75), "n_rose2": (0.52, 0.08, 0.34),
    "n_cyan": (0.20, 0.88, 1.0, 0.75), "n_cyan2": (0.06, 0.36, 0.50), "n_jaune": (1.0, 0.88, 0.16, 0.75), "n_orange": (1.0, 0.50, 0.10, 0.75),
    "ecran": (0.03, 0.05, 0.10), "borne": (0.24, 0.16, 0.48), "borne2": (0.14, 0.09, 0.30), "grille": (0.30, 0.20, 0.75, 0.5), "gris": (0.55, 0.57, 0.66),
    # les Arcanes
    "nuit": (0.09, 0.12, 0.34), "nuit2": (0.17, 0.22, 0.52), "dore": (1.0, 0.72, 0.24, 0.3), "dore2": (0.76, 0.46, 0.12), "lune": (0.98, 0.93, 0.76, 0.25),
    "lune2": (0.80, 0.72, 0.60), "acier": (0.74, 0.82, 0.92), "acier2": (0.48, 0.56, 0.70), "feu": (1.0, 0.44, 0.08, 1.1), "feu2": (1.0, 0.80, 0.24, 1.3),
    "carte": (0.96, 0.90, 0.76),
}
BASE = {"couleur_soleil": (1.0, 0.96, 0.9), "energie_soleil": 0.98, "hauteur_soleil": 48.0, "direction_soleil": -38.0, "couleur_ombres": (0.44, 0.46, 0.56),
        "energie_ombres": 0.55, "exposition": 1.0, "saturation": 1.0, "contraste": 1.1}
ECHECS = {**BASE, "couleur_ombres": (0.46, 0.47, 0.52), "couleur_sol": (0.05, 0.05, 0.07)}
YOKAI = {**BASE, "couleur_soleil": (0.86, 0.82, 1.0), "couleur_ombres": (0.46, 0.36, 0.66), "energie_ombres": 0.62, "saturation": 1.0, "couleur_sol": (0.20, 0.19, 0.30)}
PAPIER = {**BASE, "energie_soleil": 0.95, "couleur_ombres": (0.60, 0.60, 0.74), "energie_ombres": 0.62, "saturation": 1.1, "couleur_sol": (0.90, 0.85, 0.74)}
ARCADE = {**BASE, "couleur_soleil": (0.86, 0.84, 1.0), "couleur_ombres": (0.42, 0.30, 0.76), "saturation": 1.1, "couleur_sol": (0.07, 0.05, 0.15)}
ARCANES = {**BASE, "couleur_soleil": (1.0, 0.92, 0.80), "couleur_ombres": (0.38, 0.40, 0.76), "saturation": 1.05, "couleur_sol": (0.09, 0.11, 0.30)}


# ------------------------------------------------------------------ les outils
def anneau(p, centre, r, ep, couleur, axe="z", n=16, cotes=6):
    c = V(centre); pts = []
    for k in range(n + 1):
        a = 2 * math.pi * k / n; u, v = math.cos(a) * r, math.sin(a) * r
        pts.append(c + (V((u, v, 0)) if axe == "z" else V((u, 0, v)) if axe == "y" else V((0, u, v))))
    p.tube(pts, [ep] * len(pts), couleur, cotes, 0.0)


def au_sol(p, contour, z, couleur, x=0.0, y=0.0, rz=0.0):
    """Une feuille plate posée par terre, qui regarde le ciel."""
    with p.dans(placer(x, y, z, 0, 0, rz) @ placer(0, 0, 0, -90, 0, 0)):
        p.plaque(contour, 0.0, couleur)


def carre(t): return [(-t / 2, -t / 2), (t / 2, -t / 2), (t / 2, t / 2), (-t / 2, t / 2)]
def rond(r, n=24): return [(math.cos(2 * math.pi * k / n) * r, math.sin(2 * math.pi * k / n) * r) for k in range(n)]


def feuille(p, pts, couleur, ep=0.05, dos=""):
    """Une feuille de papier : un polygone de l'espace, avec une petite épaisseur."""
    pts = [V(q) for q in pts]; n = (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized() * ep / 2; k = len(pts)
    p.ajouter([q + n for q in pts] + [q - n for q in pts], [list(range(k)), list(range(k, 2 * k))] + [[i, (i + 1) % k, k + (i + 1) % k, k + i] for i in range(k)],
              [couleur, dos or couleur] + [dos or couleur] * k, True)


def echiquier(n, m, t=2.0, rouges=(), traces=(), y0=0.0, hauteur=0.0):
    """n x m cases ; rouges = les cases menacées (colonne, rang)."""
    p = Piece("echiquier", 1)
    for i in range(-n, n + 1):
        for j in range(-m, m + 1):
            x, y = i * t, j * t + y0
            au_sol(p, carre(t * 0.985), 0.012, "case_n" if (i + j) % 2 else "case_b", x, y)
            if (i, j) in rouges:
                au_sol(p, carre(t * 0.90), 0.022, "danger", x, y); au_sol(p, carre(t * 0.74), 0.030, "case_n" if (i + j) % 2 else "case_b", x, y)
                au_sol(p, carre(t * 0.34), 0.038, "danger", x, y)
    for a, b in traces:
        a, b = V((a[0] * t, a[1] * t + y0, 0)), V((b[0] * t, b[1] * t + y0, 0)); m2 = (a + b) / 2
        au_sol(p, [(-(b - a).length / 2, -0.10), ((b - a).length / 2, -0.10), ((b - a).length / 2, 0.10), (-(b - a).length / 2, 0.10)], 0.045, "trace", m2.x, m2.y,
               math.degrees(math.atan2((b - a).y, (b - a).x)))
    return p.en_objet(C)


# ------------------------------------------------------------------ l'Échiquier : les pièces
DORT = [False]
def camp(noir): return ("noir", "noir2", "noir2" if DORT[0] else "oeil_b") if noir else ("blanc", "blanc2", "oeil_n")


def yeux(p, r, z, ecart, couleur, taille=0.11, penche=24, y=0.0):
    for s in (-1, 1):
        with p.dans(placer(s * ecart, -r + y, z, 0, s * penche, 0)):
            p.pierre((0, 0, -taille * 0.4), (taille * 2.1, 0.10, taille), couleur, chanfrein=0.0)


def socle(p, r, c, c2):
    p.tour([(0.0, r), (0.16, r), (0.18, r * .92), (0.32, r * .86), (0.34, r * .74), (0.46, r * .66)], [c, c2, c, c2, c], 22)


def pion(p, noir=False, lames=True):
    c, c2, o = camp(noir)
    socle(p, 0.58, c, c2)
    p.tour([(0.44, 0.40), (0.75, 0.24), (1.02, 0.20), (1.03, 0.36), (1.12, 0.36), (1.13, 0.2)], [c, c, c2, c2, c], 18)
    p.boule((0, 0, 1.42), 0.38, c, 3); yeux(p, 0.33, 1.46, 0.15, o, 0.10)
    if lames:      # deux lames, qui pointent en diagonale : il ne frappe jamais droit devant
        for s in (-1, 1):
            d = V((s * 0.72, -0.70, 0)); b = d * 0.38 + V((0, 0, 0.92))
            p.boule(b, 0.13, c2, 2); p.tube([b, b + d * 0.25, b + d * 0.62, b + d * 1.02 + V((0, 0, 0.12))], [0.07, 0.10, 0.12, 0.0], [c2, c, c], 6, 0.0, aplati=0.45)


def tour(p, noir=False):
    c, c2, o = camp(noir)
    socle(p, 1.0, c, c2)
    p.tour([(0.44, 0.78), (1.7, 0.66), (1.72, 0.90), (1.95, 0.94), (1.97, 0.94), (2.06, 0.94)], [c, c2, c, c, c2], 22)
    for k in range(6):
        a = math.radians(60 * k + 30)
        with p.dans(placer(math.cos(a) * 0.78, math.sin(a) * 0.78, 2.04, 0, 0, 60 * k + 120)):
            p.pierre((0, 0, 0), (0.52, 0.30, 0.40), c, chanfrein=0.04)
    p.profil([(-0.30, 0.50), (0.30, 0.50), (0.30, 0.86), (0.16, 1.02), (-0.16, 1.02), (-0.30, 0.86)], -0.80, -0.55, "vide" if noir else "noir", 0.0)      # la herse : sa bouche
    for k in range(-1, 2): p.tube([(k * 0.16, -0.82, 0.48), (k * 0.16, -0.80, 0.95)], [0.035, 0.035], c2, 5, 0.0)
    yeux(p, 0.72, 1.36, 0.27, o, 0.17)
    for x in (-0.38, 0.38):
        for z in (0.62, 1.12): p.pierre((x * 1.35, -0.60 + abs(x) * 0.28, z), (0.22, 0.10, 0.12), c2, (0, 0, x * 95), chanfrein=0.0)


def fou(p, noir=False):
    c, c2, o = camp(noir)
    socle(p, 0.72, c, c2)
    p.tour([(0.44, 0.50), (0.95, 0.27), (1.35, 0.23), (1.36, 0.46), (1.46, 0.46), (1.47, 0.30), (1.56, 0.30)], [c, c, c2, c2, c, c], 20)
    p.tour([(1.54, 0.34), (1.70, 0.46), (1.92, 0.50), (2.20, 0.40), (2.46, 0.20), (2.58, 0.05)], c, 20); p.boule((0, 0, 2.66), 0.13, c2, 2)
    with p.dans(placer(0.02, 0, 2.02, 0, 38, 0)):      # la fente du fou : un seul œil, en diagonale
        p.pierre((0, -0.40, -0.10), (0.92, 0.30, 0.20), "noir" if not noir else "vide", chanfrein=0.0)
        p.pierre((0, -0.44, -0.045), (0.66, 0.28, 0.09), "noir2" if DORT[0] else "oeil_b", chanfrein=0.0)


def tete_cheval(p, c, c2, o, crinieres=True):
    """Une tête de cheval d'échecs, qui regarde +x ; du sol à 2 m."""
    con = [(-0.60, 0.0), (0.50, 0.0), (0.44, 0.30), (0.26, 0.62), (0.28, 0.86), (0.60, 0.74), (0.88, 0.66), (1.04, 0.80), (1.02, 1.02), (0.70, 1.34), (0.44, 1.60), (0.26, 1.66),
           (0.16, 1.98), (0.00, 1.72), (-0.32, 1.56), (-0.56, 1.22), (-0.70, 0.80), (-0.70, 0.40)]
    p.profil(con, -0.30, 0.30, c, 0.12)
    p.profil([(x * 0.985, 0.02 + z * 0.985) for x, z in con], 0.0, 0.302, c, 0.02)
    for s in (-1, 1):
        with p.dans(placer(0.36, s * 0.29, 1.24, 0, 30, 0)): p.pierre((0, s * 0.03, -0.06), (0.30, 0.10, 0.13), o, chanfrein=0.0)
        p.boule((0.90, s * 0.24, 0.92), (0.07, 0.05, 0.06), "vide" if c == "noir" else "noir", 1)
        p.boule((0.02, s * 0.24, 0.98), (0.30, 0.12, 0.32), c, 2)
        p.pointe((0.10, s * 0.17, 1.64), (0.10, s * 0.24, 2.10), 0.13, c2, 5)
    if crinieres:
        for i, (x, z, a) in enumerate(((-0.02, 1.74, -10), (-0.32, 1.58, -34), (-0.56, 1.26, -58), (-0.70, 0.88, -78), (-0.72, 0.48, -92))):
            with p.dans(placer(x, 0, z, 0, a, 0)): p.pierre((0, 0, -0.10), (0.34, 0.26, 0.42), c2, chanfrein=0.05, pince=0.5)


def cavalier(p, noir=False, tourne=-28):
    c, c2, o = camp(noir)
    socle(p, 0.80, c, c2)
    with p.dans(placer(0, 0, 0.44, 0, 0, tourne)): tete_cheval(p, c, c2, o)


def dame(p, noir=False, lames=8):
    c, c2, o = camp(noir)
    socle(p, 1.0, c, c2)
    p.tour([(0.44, 0.74), (0.90, 0.46), (1.6, 0.30), (2.1, 0.34), (2.12, 0.62), (2.22, 0.62), (2.24, 0.40), (2.36, 0.40), (2.38, 0.36), (2.86, 0.56), (2.95, 0.58), (2.96, 0.42)],
           [c, c, c, c2, c2, c, c2, c, c, c2, c2], 22)
    for k in range(8):
        a = math.radians(45 * k + 22.5); d = V((math.cos(a), math.sin(a), 0))
        p.pointe(d * 0.50 + V((0, 0, 2.90)), d * 0.66 + V((0, 0, 3.30)), 0.14, c, 5); p.boule(d * 0.67 + V((0, 0, 3.33)), 0.075, c2, 1)
    p.boule((0, 0, 3.02), 0.30, c2, 2); yeux(p, 0.42, 2.60, 0.18, o, 0.13)
    for k in range(lames):      # huit lames, une par direction
        a = math.radians(45 * k); d = V((math.cos(a), math.sin(a), 0)); b = d * 1.05 + V((0, 0, 1.35))
        p.tube([b, b + d * 0.25, b + d * 0.95], [0.03, 0.20, 0.0], [c2, c], 4, 0.0, aplati=0.35)


def roi(p, noir=False, croix=True):
    c, c2, o = camp(noir)
    socle(p, 0.74, c, c2)
    p.tour([(0.44, 0.60), (0.80, 0.50), (1.15, 0.40), (1.16, 0.58), (1.26, 0.58), (1.27, 0.42), (1.75, 0.54), (1.84, 0.56), (1.86, 0.40), (2.0, 0.16)], [c, c, c2, c2, c, c, c2, c2, c], 22)
    if croix: p.pierre((0, 0, 1.96), (0.13, 0.13, 0.46), c2, chanfrein=0.02); p.pierre((0, 0, 2.14), (0.40, 0.13, 0.12), c2, chanfrein=0.02)
    for s in (-1, 1): p.boule((s * 0.17, -0.44, 1.52), (0.11, 0.07, 0.14), o, 2)
    p.boule((0, -0.44, 1.30), (0.06, 0.05, 0.05), o, 1)


PIECES = {"pion": pion, "tour": tour, "fou": fou, "cavalier": cavalier, "dame": dame, "roi": roi}


def posee(nom, x, y, noir, rz=0.0, **k):
    p = Piece(f"{nom}{x}{y}", 1)
    with p.dans(placer(x, y, 0, 0, 0, rz)): PIECES[nom](p, noir, **k)
    return p.en_objet(C)


# ------------------------------------------------------------------ les boss de l'Échiquier
def gambit():
    """La boîte d'échecs vivante : deux moitiés d'échiquier, une gueule de velours rouge, des pions pour dents."""
    p = Piece("gambit", 2); L, P, H = 7.6, 3.9, 0.95
    def coque(dessus, dedans):
        p.pierre((0, -P / 2, 0), (L, P, H), "noir", chanfrein=0.10)
        p.pierre((0, -P / 2, H - 0.10), (L - 0.7, P - 0.7, 0.12), dedans, chanfrein=0.0)
        for s in (-1, 1):
            for y in (-0.35, -P + 0.35): p.pierre((s * (L / 2 - 0.30), y, -0.06), (0.72, 0.72, H + 0.14), "or", chanfrein=0.06)
    for x in (-2.9, 2.9):
        for y in (-1.4, 1.4):
            p.boule((x, y, 0.95), 0.62, "noir2", 2); p.boule((x * 1.06, y * 1.15, 0.42), (0.66, 0.72, 0.42), "or", 2)
            for e in (-1, 0, 1): p.pointe((x * 1.06 + e * 0.34, y * 1.15 - 0.55, 0.30), (x * 1.06 + e * 0.42, y * 1.15 - 1.0, 0.04), 0.15, "blanc", 5)
    with p.dans(placer(0, P / 2, 1.15)):      # le bas
        coque("noir", "velours")
        for i in range(8):
            for j in range(1): p.pierre((-L / 2 + (i + 0.5) * L / 8, -P - 0.02, 0.18), (L / 8 - 0.04, 0.08, 0.56), "case_b" if i % 2 else "case_n", chanfrein=0.0)
        for i in range(7):
            with p.dans(placer(-3.0 + i, -P + 0.42, H - 0.12, 0, 0, 0) @ Matrix.Scale(0.66 if i % 2 else 0.80, 4)): pion(p, False, False)
        for s in (-1, 1):
            for j in range(2):
                with p.dans(placer(s * 3.35, -P + 1.45 + j * 0.95, H - 0.12) @ Matrix.Scale(0.62, 4)): pion(p, False, False)
        # le Roi avalé : son point faible
        with p.dans(placer(0, -1.45, H - 0.08) @ Matrix.Scale(0.95, 4)): roi(p, False)
        anneau(p, (0, -1.45, H + 0.10), 0.95, 0.10, "or", "z", 18)
        langue = courbe([(1.5, -1.9, H), (1.9, -3.3, H + 0.55), (2.3, -4.5, 0.6), (2.0, -5.6, -0.72), (1.1, -6.6, -0.95)], 3)
        p.tube(langue, [0.62] * (len(langue) - 2) + [0.5, 0.25], "velours", 8, 0.4, aplati=0.22)
    with p.dans(placer(0, P / 2, 1.15 + H, 0, 0, 0) @ placer(0, 0, 0, -58, 0, 0)):      # le haut, ouvert
        with p.dans(Matrix.Diagonal((1, 1, -1, 1)) @ placer(0, 0, -H)): coque("noir", "velours2")
        for i in range(8):
            for j in range(4): p.pierre((-L / 2 + 0.36 + (i + 0.5) * (L - 0.72) / 8, -0.36 - (j + 0.5) * (P - 0.72) / 4, H - 0.02), ((L - 0.72) / 8 - 0.02, (P - 0.72) / 4 - 0.02, 0.07), "case_b" if (i + j) % 2 else "case_n", chanfrein=0.0)
        for i in range(6):
            with p.dans(placer(-2.5 + i, -P + 0.42, 0.10, 180, 0, 0) @ Matrix.Scale(0.56, 4)): pion(p, True, False)
        for s in (-1, 1):      # ses yeux, au fond de la gueule
            with p.dans(placer(s * 1.75, -1.75, -0.02, 0, 0, s * 20)): p.pierre((0, 0, -0.14), (1.70, 0.62, 0.24), "oeil_b", chanfrein=0.0)
        p.pierre((0, -P - 0.10, 0.10), (0.9, 0.3, 0.75), "or", chanfrein=0.06)
    return [p.en_objet(C)]


def main_gantee(p, noir, doigts, pouce):
    """Une main géante : le poignet en +z, les doigts vers -z, le dos de la main vers -Y, la paume vers +Y."""
    c, c2, _ = camp(noir)
    p.boule((0, 0.10, 0), (1.55, 0.62, 1.40), c, 3); p.boule((0, 0.05, 0.9), (1.10, 0.62, 0.9), c, 3)
    p.tube([(0, 0, 1.40), (0, 0, 1.75), (0, 0, 2.7)], [0.85, 0.98, 1.50], c2, 18, 0.0); anneau(p, (0, 0, 2.7), 1.50, 0.20, "or", "z", 20)
    for x in (-0.60, 0.0, 0.60): p.tube([(x, -0.50, -0.55), (x * 0.9, -0.60, 0.1), (x * 0.7, -0.56, 0.75)], [0.07, 0.09, 0.06], "noir" if not noir else "noir2", 6)
    for i, pts in enumerate(doigts):
        x = -1.14 + i * 0.76; q = courbe([(x, 0.05, -0.75)] + [(x + a, b, d) for a, b, d in pts], 3)
        p.boule((x, 0.0, -0.95), 0.40, c, 2); p.tube(q, [0.37 - 0.07 * k / (len(q) - 1) for k in range(len(q))], c, 10, 0.7)
    q = courbe([(1.05, 0.1, 0.35)] + [tuple(v) for v in pouce], 3); p.tube(q, [0.44 - 0.08 * k / (len(q) - 1) for k in range(len(q))], c, 10, 0.7)


def mains():
    """Les deux mains des joueurs invisibles : la blanche abat une tour géante, la noire pointe sa cible."""
    p = Piece("main_b", 3)
    serre = [[(-0.25 + 0.12 * i, 0.20, -1.75), (-0.30 + 0.2 * i, 0.95, -2.45), (-0.20 + 0.16 * i, 2.0, -2.5)] for i in range(4)]
    with p.dans(placer(-2.6, 1.0, 7.0, -42, 0, 14)): main_gantee(p, False, serre, [(1.75, 0.7, -0.35), (1.75, 1.7, -0.95), (1.15, 2.6, -1.35)])
    with p.dans(placer(-2.8, 1.15, 0.6, 5, 4, 20) @ Matrix.Scale(1.65, 4)): tour(p, False)
    n = Piece("main_n", 3)
    plie = [(0.0, 0.25, -1.55), (0.0, 1.15, -1.70), (0.0, 1.30, -0.75)]
    with n.dans(placer(4.3, 3.0, 2.3, -66, 0, -30)): main_gantee(n, True, [[(0.0, 0.05, -1.9), (0.0, 0.15, -3.0), (0.02, 0.40, -4.0)], plie, plie, plie], [(1.5, 0.7, -0.4), (1.0, 1.35, -1.0), (0.2, 1.5, -1.25)])
    return [p.en_objet(C), n.en_objet(C)]


def hydre():
    """Le Cavalier à trois têtes, sorti de l'échiquier."""
    p = Piece("hydre", 4)
    p.tour([(0.0, 3.3), (0.45, 3.3), (0.48, 3.0), (0.95, 2.85), (0.98, 2.45), (1.4, 2.1), (1.9, 1.7), (2.1, 0.9)], ["noir", "blanc", "noir", "blanc", "noir", "noir", "noir"], 26)
    for k in range(20):
        a = math.radians(18 * k); p.boule((math.cos(a) * 3.25, math.sin(a) * 3.25, 0.24), 0.17, "or", 1)
    cous = [((0.0, 0.2, 1.5), (0.1, 1.1, 3.6), (0.0, 0.5, 5.6), (0.0, -0.4, 6.4), True, -140, 1.75, 6), ((-0.9, 0, 1.5), (-2.8, 0.6, 2.9), (-3.4, 0.0, 4.4), (-3.2, -0.8, 5.0), False, -165, 1.55, 2),
            ((0.9, 0, 1.5), (2.8, 0.4, 2.6), (3.6, -0.4, 3.6), (3.6, -1.4, 3.9), False, -18, 1.55, 2)]
    for a, b, d, e, noir, rz, t, penche in cous:
        c, c2, o = camp(noir); q = courbe([a, b, d, e], 5); n = len(q)
        p.tube(q, [1.02 - 0.42 * k / (n - 1) for k in range(n)], [(c if (k // 2) % 2 else c2) for k in range(n - 1)], 12, 0.0)
        for k in range(2, n - 1, 2):
            u = (q[k + 1] - q[k]).normalized(); arr = V((0, 1, 0)) - u * u.y; arr.normalize(); r = 1.02 - 0.42 * k / (n - 1)
            p.pointe(q[k] + arr * r * 0.8, q[k] + arr * (r + 0.75) + V((0, 0, 0.25)), 0.30, "blanc" if noir else "noir", 5)
        with p.dans(placer(*(V(e) + V((0, 0.1, -0.55))), 0, 0, rz) @ placer(0, 0, 0, 0, 16 + penche, 0) @ Matrix.Scale(t, 4)): tete_cheval(p, c, c2, "oeil_b" if noir else "oeil_n")
    return [p.en_objet(C)]


# ------------------------------------------------------------------ la Nuit des yokai
def oeil_rond(p, x, y, z, r, regard=0.0, pupille="encre"):
    p.boule((x, y, z), (r, r * 0.45, r), "ivoire", 3); p.boule((x + regard * r, y - r * 0.36, z), (r * 0.42, r * 0.22, r * 0.52), pupille, 2)


def langue(p, pts, l=0.17):
    q = courbe(pts, 3); p.tube(q, [l * (1 - 0.35 * k / (len(q) - 1)) for k in range(len(q))], "langue", 7, 0.5, aplati=0.45)


def kasa(p):
    """Le parapluie borgne : il saute sur sa seule jambe."""
    p.tube([(0, 0, 0.95), (0, 0, 0.24)], [0.14, 0.11], "creme", 8, 0.0); p.boule((0, -0.12, 0.24), (0.16, 0.26, 0.12), "creme", 2)
    p.pierre((0, -0.10, 0.10), (0.34, 0.62, 0.08), "bois", chanfrein=0.02)
    for y in (-0.28, 0.10): p.pierre((0, y, 0.0), (0.34, 0.09, 0.12), "bois2", chanfrein=0.0)
    n = 12
    for k in range(n):
        a, b = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n; m = (a + b) / 2
        def q(t, r, z): return (math.cos(t) * r, math.sin(t) * r, z)
        c = "violet" if k % 2 else "violet2"
        p.ajouter([q(a, 0.86, 0.86), q(b, 0.86, 0.86), q(m, 0.70, 0.98), q(a, 0.52, 1.75), q(b, 0.52, 1.75), (0, 0, 2.75), (0, 0, 0.98)], [[0, 2, 3], [2, 1, 4], [2, 4, 3], [3, 4, 5], [0, 6, 2], [2, 6, 1], [0, 3, 5, 6], [1, 4, 5, 6]], c)
        p.tube([q(a, 0.88, 0.80), q(a, 0.54, 1.75), (0, 0, 2.75)], [0.035, 0.03, 0.03], "encre", 5, 0.0)
    p.tube([(0, 0, 2.66), (0, 0, 2.98)], [0.11, 0.06], "bois", 7)
    oeil_rond(p, 0.0, -0.55, 1.62, 0.34, 0.1, "vermillon")
    langue(p, [(0, -0.72, 1.10), (0.05, -1.02, 1.02), (0.16, -1.12, 0.66), (0.30, -1.02, 0.36)])
    for s in (-1, 1): p.tube(courbe([(s * 0.62, -0.1, 1.45), (s * 1.02, -0.25, 1.36), (s * 1.20, -0.5, 1.62)], 2), [0.07] * 5, "creme", 6)


def lanterne(p, visage=True):
    """La lanterne fendue."""
    prof = [(0.0, 0.34), (0.10, 0.34)]; cs = ["encre", "encre"]
    for k in range(9):
        u = k / 8; prof.append((0.12 + 1.35 * u, 0.40 + 0.36 * math.sin(math.pi * u) + (0.05 if k % 2 else 0.0))); cs.append("lanterne" if not 3 <= k <= 5 else "lanterne2")
    prof += [(1.50, 0.34), (1.62, 0.34)]; cs[-1] = "encre"; cs.append("encre")
    p.tour(prof, cs[:len(prof) - 1], 18); anneau(p, (0, 0, 1.78), 0.18, 0.04, "encre", "y", 10)
    if visage:
        for s in (-1, 1): oeil_rond(p, s * 0.30, -0.66, 1.10, 0.20, -s * 0.2)
        dents = [(-0.52, 0.66)] + [(-0.52 + 0.13 * k, 0.62 + (0.13 if k % 2 else -0.0)) for k in range(1, 8)] + [(0.52, 0.66)]
        bas = [(0.40, 0.40), (0.26, 0.48), (0.13, 0.36), (0, 0.46), (-0.13, 0.36), (-0.26, 0.48), (-0.40, 0.40)]
        p.profil(dents + bas, -0.80, -0.40, "encre", 0.0); langue(p, [(0.05, -0.76, 0.50), (0.05, -1.02, 0.44), (0.0, -1.08, 0.10), (-0.10, -1.0, -0.22)], 0.15)


def kappa(p):
    """Le kappa : sa force est dans l'eau de son crâne."""
    for s in (-1, 1):
        p.tube([(s * 0.26, 0, 0.55), (s * 0.34, -0.06, 0.16)], [0.17, 0.13], "kappa", 8); p.boule((s * 0.36, -0.22, 0.08), (0.18, 0.30, 0.08), "kappa2", 2)
        p.tube(courbe([(s * 0.42, -0.1, 0.98), (s * 0.80, -0.2, 0.76), (s * 0.86, -0.55, 0.92)], 2), [0.12] * 5, "kappa", 7); p.boule((s * 0.86, -0.62, 0.95), 0.17, "kappa2", 2)
    p.boule((0, 0.0, 0.82), (0.50, 0.42, 0.50), "kappa", 3); p.boule((0, -0.12, 0.78), (0.38, 0.36, 0.40), "ventre", 3)
    p.boule((0, 0.32, 0.88), (0.58, 0.32, 0.62), "carapace", 2, facettes=True)
    p.boule((0, -0.05, 1.56), (0.44, 0.40, 0.36), "kappa", 3)
    p.tube([(0, -0.32, 1.48), (0, -0.62, 1.40), (0, -0.80, 1.34)], [0.24, 0.17, 0.05], "jaune" if False else "p_jaune", 8, 0.2, aplati=0.6)
    for s in (-1, 1): oeil_rond(p, s * 0.20, -0.36, 1.66, 0.12)
    for k in range(12):
        a = 2 * math.pi * k / 12; d = V((math.cos(a), math.sin(a), 0)); p.pointe(d * 0.34 + V((0, -0.05, 1.84)), d * 0.62 + V((0, -0.05, 1.64)), 0.13, "encre", 5)
    p.tour([(1.80, 0.20), (1.92, 0.42), (1.98, 0.42)], "ivoire", 16); au_sol(p, rond(0.36, 16), 1.985, "eau")


def daruma(p):
    """Le daruma : on ne peut pas le renverser. Son deuxième œil se peint quand il se met en colère."""
    p.boule((0, 0, 0.86), (0.92, 0.88, 0.88), "vermillon", 3); p.boule((0, 0, 0.30), (0.72, 0.70, 0.30), "vermillon2", 2)
    p.boule((0, -0.40, 1.00), (0.70, 0.62, 0.56), "creme", 3)
    for s in (-1, 1):
        p.boule((s * 0.27, -0.93, 1.04), (0.20, 0.12, 0.20), "oeil_b", 3)
        p.tube(courbe([(s * 0.08, -0.98, 1.27), (s * 0.34, -0.92, 1.47), (s * 0.64, -0.66, 1.36)], 2), [0.06, 0.09, 0.09, 0.07, 0.03], "encre", 6)
        p.tube(courbe([(s * 0.10, -1.00, 0.76), (s * 0.40, -0.94, 0.66), (s * 0.62, -0.72, 0.84)], 2), [0.04, 0.06, 0.06, 0.05, 0.02], "encre", 6)
        for k in range(2): p.tube([(s * (0.26 + 0.22 * k), -0.84 + 0.10 * k, 0.40 - 0.02 * k), (s * (0.20 + 0.24 * k), -0.78 + 0.10 * k, 0.22)], [0.035, 0.03], "dore", 5)
    p.boule((-0.25, -1.04, 1.04), (0.12, 0.07, 0.13), "encre", 2)
    p.tube([(-0.12, -1.0, 0.66), (0.12, -1.0, 0.66)], [0.045, 0.045], "vermillon2", 6)


def torii(p, h=5.2, l=5.6):
    for s in (-1, 1):
        p.tube([(s * l * 0.42, 0, 0), (s * l * 0.38, 0, h)], [0.28, 0.23], "vermillon", 12, 0.0); p.tube([(s * l * 0.42, 0, 0), (s * l * 0.415, 0, 0.6)], [0.36, 0.34], "encre", 12, 0.0)
    p.pierre((0, 0, h * 0.74), (l * 0.98, 0.26, 0.34), "vermillon", chanfrein=0.03); p.pierre((0, 0, h * 0.74 + 0.3), (0.42, 0.22, h * 0.2), "vermillon2", chanfrein=0.02)
    p.profil([(-l * .62, h + .42), (-l * .3, h + .10), (0, h), (l * .3, h + .10), (l * .62, h + .42), (l * .66, h + .86), (l * .3, h + .56), (0, h + .46), (-l * .3, h + .56), (-l * .66, h + .86)], -0.30, 0.30, "encre", 0.04)
    p.profil([(-l * .56, h + .10), (-l * .3, h - .16), (0, h - .26), (l * .3, h - .16), (l * .56, h + .10), (l * .58, h + .40), (0, h + .06), (-l * .58, h + .40)], -0.24, 0.24, "vermillon", 0.03)


def cerisier(p, h=3.4):
    q = courbe([(0, 0, 0), (0.25, 0.1, h * 0.4), (-0.2, 0, h * 0.75), (0.1, 0, h)], 3); p.tube(q, [0.42 - 0.24 * k / (len(q) - 1) for k in range(len(q))], "bois2", 8)
    for x, y, z, r, c in ((-1.1, 0, 0.0, 1.05, "rose"), (0.95, 0.2, 0.15, 1.15, "rose2"), (0.0, 0.3, 0.75, 1.30, "rose"), (0.35, -0.75, -0.15, 0.85, "rose"), (-0.6, -0.6, 0.65, 0.75, "rose2")):
        p.boule((x, y, h + z), (r, r, r * 0.72), c, 2, 0.10, facettes=True)


def namazu():
    """Le silure des tremblements de terre, cloué au sol par une pierre sacrée."""
    s0 = Piece("trou", 5); h = random.Random(3)
    bord = [(math.cos(2 * math.pi * k / 18) * h.uniform(4.0, 5.2), math.sin(2 * math.pi * k / 18) * h.uniform(3.2, 4.2)) for k in range(18)]
    au_sol(s0, bord, 0.03, "terre", 0, 0.5)
    for k in range(9):
        a = 2 * math.pi * k / 9 + 0.2; d = V((math.cos(a), math.sin(a) * 0.85, 0))
        au_sol(s0, [(3.4, -0.30), (5.4, -0.14), (7.4, 0.0), (5.4, 0.16), (3.4, 0.34)], 0.028, "terre", 0, 0.5, math.degrees(a))
        s0.pierre(d * 4.7 + V((0, 0.5, -0.4)), (1.7, 1.0, 1.0), "dalle_y", (h.uniform(-28, 28), h.uniform(-28, 28), math.degrees(a) + 90), 0.10, 0.12)
    p = Piece("namazu", 5)
    p.boule((0, 0.4, 1.6), (3.5, 3.2, 2.1), "silure", 3); p.boule((0, -1.4, 1.55), (3.35, 2.1, 1.35), "silure2", 3)
    p.boule((0, -1.55, 0.95), (3.15, 2.05, 1.0), "ventre", 3)
    p.boule((0, -2.35, 1.35), (2.75, 1.45, 0.62), "encre", 3)      # la gueule
    p.tube(courbe([(-2.95, -1.7, 1.55), (-1.9, -3.25, 1.95), (0, -3.85, 2.10), (1.9, -3.25, 1.95), (2.95, -1.7, 1.55)], 4), [0.34] * 17, "silure2", 9, 0.4)
    p.tube(courbe([(-2.95, -1.7, 1.45), (-1.9, -3.35, 0.85), (0, -4.0, 0.72), (1.9, -3.35, 0.85), (2.95, -1.7, 1.45)], 4), [0.34] * 17, "ventre", 9, 0.4)
    q = courbe([(0, -2.2, 1.2), (0.2, -3.9, 1.22), (0.9, -5.0, 0.55), (1.5, -5.8, 0.16)], 3); p.tube(q, [0.95, 0.95, 0.92, 0.86, 0.80, 0.74, 0.66, 0.56, 0.42, 0.2], "langue", 9, 0.4, aplati=0.28)
    for s in (-1, 1):
        p.boule((s * 2.35, -1.75, 2.72), (0.52, 0.48, 0.52), "silure2", 3); p.boule((s * 2.42, -2.08, 2.80), (0.36, 0.26, 0.36), "jaune", 3); p.boule((s * 2.42, -2.32, 2.80), (0.09, 0.08, 0.26), "encre", 2)
        for i, pts in enumerate((((2.6, -2.9, 1.9), (4.6, -4.0, 3.4), (6.0, -3.4, 2.2), (6.4, -4.6, 0.9)), ((1.6, -3.5, 2.1), (2.6, -5.2, 3.0), (4.0, -5.8, 1.8), (4.4, -6.8, 0.5)))):
            q = courbe([(s * x, y, z) for x, y, z in pts], 5); p.tube(q, [0.26 * (1 - k / len(q)) + 0.05 for k in range(len(q))], "silure", 7)
        p.profil([(s * 3.0, 1.2), (s * 4.7, 2.5), (s * 5.2, 1.6), (s * 4.9, 0.5), (s * 3.3, 0.5)], 0.2, 0.55, "silure2", 0.08)
    for k, x in enumerate((-0.9, -0.3, 0.3, 0.9)): p.boule((x * 1.9, -0.2 + abs(x) * 0.4, 3.35), (0.34, 0.5, 0.12), "silure2", 2)
    q = courbe([(0.6, 3.6, 0.2), (1.6, 5.0, 2.6), (2.6, 5.2, 4.6)], 4); p.tube(q, [1.3, 1.25, 1.15, 1.0, 0.86, 0.72, 0.58, 0.46, 0.36], "silure", 10)
    with p.dans(placer(2.6, 5.2, 4.5, 0, 14, 0)): p.profil([(0, 0), (1.2, 1.0), (1.7, 2.3), (0.6, 1.7), (0, 1.3), (-0.6, 1.7), (-1.7, 2.3), (-1.2, 1.0)], -0.14, 0.14, "silure2", 0.05)
    with p.dans(placer(0, 0.35, 3.45, 0, 0, 8)):      # la pierre qui le tient
        p.pierre((0, 0, 0), (1.7, 1.45, 2.3), "pierre", chanfrein=0.22, ecart=0.10, pince=0.72)
        p.tube([(math.cos(2 * math.pi * k / 14) * 1.0, math.sin(2 * math.pi * k / 14) * 0.88, 1.15) for k in range(15)], [0.17] * 15, "creme", 7, 0.0)
        for x in (-0.55, 0.0, 0.55):
            for i in range(3): p.pierre((x + (0.09 if i % 2 else -0.09), -0.98, 0.86 - i * 0.26), (0.24, 0.04, 0.28), "ivoire", chanfrein=0.0)
    return [s0.en_objet(C), p.en_objet(C)]


# ------------------------------------------------------------------ le Monde de papier
def cocotte(p, c="p_jaune", c2="p_jaune2"):
    """La cocotte en papier."""
    p.ajouter([(-1.0, 0, 0.85), (-0.2, -0.34, 0.0), (-0.2, 0.34, 0.0), (0.1, 0, 0.75)], [[0, 1, 3], [0, 3, 2], [0, 2, 1], [1, 2, 3]], [c, c2, c, c2], True)
    p.ajouter([(-0.25, -0.30, 0.0), (-0.25, 0.30, 0.0), (0.75, 0, 0.0), (0.35, 0, 1.25), (-0.15, 0, 0.75)], [[0, 2, 3], [1, 3, 2], [0, 3, 4], [1, 4, 3], [0, 1, 2], [0, 4, 1]], [c, c2, c2, c, c, c], True)
    p.ajouter([(0.35, -0.13, 1.18), (0.35, 0.13, 1.18), (0.05, 0, 1.55), (0.95, 0, 1.05), (0.42, 0, 0.88)], [[0, 3, 2], [1, 2, 3], [0, 4, 3], [1, 3, 4], [0, 2, 1], [0, 1, 4]], [c, c2, c2, c, c, c], True)
    p.ajouter([(-1.05, 0, 1.55), (-0.62, -0.15, 0.62), (-0.62, 0.15, 0.62), (-0.35, 0, 0.75)], [[0, 1, 3], [0, 3, 2], [0, 2, 1], [1, 2, 3]], [c, c2, c, c2], True)
    for s in (-1, 1): p.boule((0.45, s * 0.12, 1.20), 0.055, "encre", 1)


def grue(p, c="p_blanc", c2="p_blanc2", c3="p_rouge", bat=0.75):
    """La grue en papier, ailes levées ; elle regarde -Y."""
    p.ajouter([(0, -0.75, 0.05), (0.34, 0, 0.0), (0, 0.75, 0.05), (-0.34, 0, 0.0), (0, 0, 0.46), (0, 0, -0.30)], [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4], [1, 0, 5], [2, 1, 5], [3, 2, 5], [0, 3, 5]], [c, c2, c, c2, c2, c, c2, c], True)
    for s in (-1, 1):
        feuille(p, [(s * 0.08, -0.52, 0.22), (s * 1.05, -0.30, 0.42 + bat * 0.55), (s * 0.08, 0.52, 0.22)], c, 0.05, c2); feuille(p, [(s * 1.05, -0.30, 0.42 + bat * 0.55), (s * 2.05, 0.10, 0.30 + bat), (s * 0.08, 0.52, 0.22)], c2, 0.05, c3)
    p.pointe((0, -0.55, 0.05), (0, -1.45, 1.05), 0.17, c, 4, True); p.pointe((0, 0.55, 0.05), (0, 1.50, 0.95), 0.17, c2, 4, True)
    p.pointe((0, -1.36, 1.02), (0, -1.86, 0.80), 0.10, c3, 4, True)


def grenouille(p, c="p_vert", c2="p_vert2"):
    """La grenouille pliée : ses pattes sont un ressort."""
    p.ajouter([(0, -1.0, 0.42), (0.62, -0.35, 0.36), (0.50, 0.75, 0.22), (-0.50, 0.75, 0.22), (-0.62, -0.35, 0.36), (0, -0.2, 0.92), (0, 0.6, 0.55), (0, -0.2, 0.12)],
              [[0, 1, 5], [4, 0, 5], [1, 2, 6, 5], [3, 4, 5, 6], [2, 3, 6], [1, 0, 7], [0, 4, 7], [2, 1, 7], [4, 3, 7], [3, 2, 7]], [c, c2, c2, c, c2, c2, c, c, c2, c], True)
    for s in (-1, 1):
        feuille(p, [(s * 0.50, -0.45, 0.42), (s * 1.02, -0.85, 0.30), (s * 0.92, -1.25, 0.03), (s * 0.70, -0.85, 0.20)], c2, 0.07, c)
        feuille(p, [(s * 0.42, 0.45, 0.36), (s * 1.20, 0.10, 0.62), (s * 0.95, 0.95, 0.05)], c, 0.07, c2); feuille(p, [(s * 1.20, 0.10, 0.62), (s * 1.42, 0.95, 0.03), (s * 0.95, 0.95, 0.05)], c2, 0.07, c)
        p.ajouter([(s * 0.16, -0.62, 0.68), (s * 0.44, -0.50, 0.62), (s * 0.30, -0.26, 0.76), (s * 0.30, -0.52, 1.02)], [[0, 1, 3], [1, 2, 3], [2, 0, 3], [0, 2, 1]], [c, c2, c, c], True); p.boule((s * 0.30, -0.66, 0.84), 0.075, "encre", 1)


def renard(p, c="p_orange", c2="p_orange2"):
    """Le renard assis, plié en trois."""
    p.ajouter([(0, -0.42, 0.0), (0.52, 0.28, 0.0), (-0.52, 0.28, 0.0), (0, 0.02, 1.35)], [[0, 1, 3], [2, 0, 3], [1, 2, 3], [0, 2, 1]], [c, c2, c, c], True)
    feuille(p, [(0, -0.36, 0.30), (0.17, -0.20, 0.75), (0, -0.12, 1.10), (-0.17, -0.20, 0.75)], "p_blanc", 0.05)
    p.ajouter([(-0.62, -0.10, 1.62), (0.62, -0.10, 1.62), (0, -0.78, 1.02), (0, 0.24, 1.25), (0, -0.18, 1.72)], [[0, 2, 4], [2, 1, 4], [0, 4, 3], [1, 3, 4], [0, 3, 2], [1, 2, 3]], [c, c2, c2, c, "p_blanc", "p_blanc"], True)
    for s in (-1, 1):
        p.pointe((s * 0.42, -0.06, 1.60), (s * 0.60, 0.02, 2.22), 0.20, c2 if s > 0 else c, 4, True); p.boule((s * 0.23, -0.44, 1.46), 0.06, "encre", 1)
    p.boule((0, -0.78, 1.03), 0.07, "encre", 1)
    feuille(p, [(0.30, 0.30, 0.05), (1.10, 0.35, 0.10), (1.55, 0.30, 0.95), (0.85, 0.32, 0.62)], c, 0.10, c2); feuille(p, [(1.55, 0.30, 0.95), (1.62, 0.28, 1.40), (0.85, 0.32, 0.62)], "p_blanc", 0.10)


def dragon_papier():
    """Le grand origami : il se replie en plein combat (dragon, grue, bateau...)."""
    p = Piece("dragon", 6); c, c2, d, d2 = "p_rouge", "p_rouge2", "p_jaune", "p_jaune2"
    axe = courbe([(0, -3.0, 4.6), (0, -1.9, 5.0), (0, -0.6, 3.2), (0, 1.2, 2.2), (0.6, 3.2, 2.0), (2.4, 4.6, 1.2), (4.6, 4.2, 0.7), (5.8, 2.6, 0.6)], 2); n = len(axe)
    def g(i): u = i / (n - 1); return 0.42 + 0.85 * math.exp(-((u - 0.42) / 0.20) ** 2) - 0.25 * u
    for i in range(n - 1):
        a, b = axe[i], axe[i + 1]; t = (b - a).normalized(); s = t.cross(V((0, 0, 1))).normalized(); h = s.cross(t)
        A1, B1 = max(g(i), 0.1), max(g(i + 1), 0.06)
        pts = [a - s * A1, a + h * A1 * 1.15, a + s * A1, a - h * A1 * 0.8, b - s * B1, b + h * B1 * 1.15, b + s * B1, b - h * B1 * 0.8]
        p.ajouter(pts, [[0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7], [0, 3, 2, 1], [4, 5, 6, 7]], [c if i % 2 else c2, c2 if i % 2 else c, d, d2, c, c], True)
        if i > 2: p.ajouter([a + h * A1 * 1.05, b + h * B1 * 1.05, (a + b) / 2 + h * (A1 + 0.75), (a + b) / 2 + h * A1 + s * 0.08], [[0, 1, 2], [1, 3, 2], [3, 0, 2], [0, 3, 1]], [d, d2, d, d], True)
    e = axe[-1]; feuille(p, [e, e + V((1.3, -0.4, 0.5)), e + V((0.9, -1.7, 0.7)), e + V((-0.5, -1.2, 0.2))], d, 0.10, c)
    with p.dans(placer(0, -3.0, 4.7, 10, 0, 0)):      # la tête
        p.ajouter([(-0.62, 0.3, 0.1), (0.62, 0.3, 0.1), (0.34, -1.9, -0.05), (-0.34, -1.9, -0.05), (0, 0.2, 0.75), (0, -1.75, 0.32)], [[0, 3, 5, 4], [2, 1, 4, 5], [3, 2, 5], [1, 0, 4], [0, 1, 2, 3]], [c, c2, c, c, d], True)
        p.ajouter([(-0.50, 0.1, -0.05), (0.50, 0.1, -0.05), (0.0, -1.6, -0.62), (0, 0.0, -0.45)], [[0, 1, 2], [0, 2, 3], [2, 1, 3], [1, 0, 3]], [d2, c2, c, c], True)
        for s in (-1, 1):
            p.pointe((s * 0.36, 0.2, 0.55), (s * 0.95, 1.6, 1.45), 0.22, d, 4, True); feuille(p, [(s * 0.55, 0.2, 0.2), (s * 1.5, 0.7, 0.5), (s * 0.6, 0.8, 0.0)], c, 0.08, d)
            with p.dans(placer(s * 0.42, -0.55, 0.42, 0, s * 30, 0)): p.pierre((0, 0, -0.08), (0.34, 0.42, 0.16), "encre", chanfrein=0.0)
            for k in range(3): p.pointe((s * 0.30, -1.0 - 0.32 * k, -0.02), (s * 0.30, -1.0 - 0.32 * k, -0.34), 0.10, "p_blanc", 4, True)
            q = courbe([(s * 0.3, -1.75, 0.05), (s * 1.0, -2.2, 0.5), (s * 1.5, -1.8, 1.0)], 2); p.tube(q, [0.07, 0.06, 0.05, 0.04, 0.0], d, 4)
    ep = axe[5]
    for s in (-1, 1):      # les ailes en éventail plié
        base = ep + V((s * 0.6, 0.0, 0.6)); bouts = [V((s * 3.0, -1.7, 6.6)), V((s * 5.4, -0.9, 6.7)), V((s * 6.7, 0.4, 5.3)), V((s * 6.6, 1.8, 3.6)), V((s * 5.0, 2.7, 2.2))]
        for i, (a, b) in enumerate(zip(bouts, bouts[1:])):
            m = (a + b) / 2 * 0.86 + base * 0.14 + V((0, 0.35, -0.2)); feuille(p, [base, a, m], c if i % 2 else d, 0.09, c2); feuille(p, [base, m, b], c2 if i % 2 else d2, 0.09, c)
        for y, k in ((-0.3, 0), (2.2, 1)):      # les pattes
            b = V((s * 0.8, y, 1.9)); p.pointe(b, b + V((s * 0.9, -0.3, -0.9)), 0.42, c2, 4, True); p.pointe(b + V((s * 0.65, -0.2, -0.6)), V((s * 1.9, y - 0.9, 0.0)), 0.30, d, 4, True)
    return [p.en_objet(C)]


def montagne_papier(p, x, y, pts, c, c2):
    p.profil([(x + a, b) for a, b in pts], y, y + 0.12, c, 0.0, c2); p.pierre((x + (pts[0][0] + pts[-1][0]) / 2, y - 0.25, 0), (abs(pts[-1][0] - pts[0][0]) * 0.96, 0.5, 0.05), c2, chanfrein=0.0)


def sapin_papier(p, x, y, h=2.4, c="p_vert", c2="p_vert2"):
    for rz in (0, 90):
        with p.dans(placer(x, y, 0, 0, 0, rz + 25)):
            p.profil([(-.10, 0), (.10, 0), (.10, .3 * h), (.36 * h, .26 * h), (.16 * h, .52 * h), (.27 * h, .52 * h), (.10 * h, .76 * h), (.17 * h, .76 * h), (0, h), (-.17 * h, .76 * h), (-.10 * h, .76 * h), (-.27 * h, .52 * h), (-.16 * h, .52 * h), (-.36 * h, .26 * h), (-.10, .3 * h)], -0.05, 0.05, c if rz else c2, 0.0)


# ------------------------------------------------------------------ la Borne d'arcade
def pixels(p, lignes, couleurs, t=0.2, ep=0.4):
    """Une image en pixels, debout : une lettre par cube."""
    H, L = len(lignes), max(map(len, lignes))
    for j, ligne in enumerate(lignes):
        i = 0
        while i < len(ligne):
            q = ligne[i]; k = i
            while k < len(ligne) and ligne[k] == q: k += 1
            if q in couleurs: p.pierre(((i + k) / 2 * t - L * t / 2, 0, (H - 1 - j) * t), ((k - i) * t, ep if q != "o" else ep + 0.08, t), couleurs[q], chanfrein=0.0)
            i = k


ENVAHISSEUR = ["..x......x..", "...x....x...", "..xxxxxxxx..", ".xxooxxooxx.", "xxxooxxooxxx", "xxxxxxxxxxxx", "x.xx....xx.x", "x.x......x.x", "...xx..xx..."]


def envahisseur(p, c="n_vert"): pixels(p, ENVAHISSEUR, {"x": c, "o": "ecran"}, 0.17, 0.44)


def serpent(p, chemin, c="n_jaune", c2="n_orange"):
    for k, (x, y) in enumerate(chemin):
        p.pierre((x, y, 0.06), (0.74, 0.74, 0.74 if k else 0.92), c if k % 2 == 0 else c2, chanfrein=0.05)
        if k == 0:
            for s in (-1, 1): p.pierre((x + s * 0.20, y - 0.38, 0.52), (0.17, 0.10, 0.22), "ecran", chanfrein=0.0)
            p.pierre((x, y - 0.55, 0.22), (0.12, 0.42, 0.07), "n_rose", chanfrein=0.0)


def raquettes(p):
    for x, c in ((-1.7, "n_cyan"), (1.7, "n_rose")): p.pierre((x, 0, 0.12), (0.42, 1.9, 0.72), c, chanfrein=0.06); p.pierre((x, 0, 0.84), (0.16, 1.2, 0.06), "ivoire", chanfrein=0.0)
    p.pierre((0.35, -0.3, 0.30), (0.42, 0.42, 0.42), "oeil_b", chanfrein=0.03)
    for k in range(4): p.pierre((-0.05 - k * 0.42, -0.46 - k * 0.18, 0.40), (0.26 - k * 0.05,) * 3, "n_cyan", chanfrein=0.0)


def bloc_qui_tombe(p, forme, c, z, x0, y0, t=0.95):
    for i, j in forme:
        p.pierre((x0 + i * t, y0 + j * t, z), (t * 0.97, t * 0.97, t * 0.97), c, chanfrein=0.07); p.pierre((x0 + i * t, y0 + j * t, z + t * 0.95), (t * 0.55, t * 0.55, 0.05), "ivoire", chanfrein=0.0)
        if z > 1: au_sol(p, carre(t * 0.95), 0.03, "danger", x0 + i * t, y0 + j * t); au_sol(p, carre(t * 0.72), 0.035, "ecran", x0 + i * t, y0 + j * t)


def borne():
    """La Borne : une machine d'arcade vivante, qui change de jeu en plein combat."""
    p = Piece("borne", 7)
    cote = [(2.0, 0.6), (2.0, 8.2), (0.2, 8.4), (-1.35, 7.6), (-1.35, 6.7), (-0.35, 6.3), (0.05, 3.7), (-1.9, 3.15), (-1.9, 2.55), (-0.9, 2.2), (-0.9, 0.6)]
    for x in (-2.75, 2.75):
        with p.dans(placer(x, 0, 0, 0, 0, 90)): p.profil([(y, z) for y, z in cote], -0.18, 0.18, "borne", 0.05, "n_rose")
    with p.dans(placer(0, 0, 0, 0, 0, 90)):
        rentre = [(min(y + 0.18, 1.9) if y < 1 else 1.9, max(0.7, z - 0.06)) for y, z in cote]; p.profil(rentre, -2.62, 2.62, "borne2", 0.0)
    with p.dans(placer(0, -0.24, 4.98, -9, 0, 0)):      # l'écran : son visage
        p.pierre((0, 0.12, -1.35), (5.0, 0.22, 2.7), "ecran", chanfrein=0.05)
        with p.dans(placer(0, -0.02, -1.14)): pixels(p, ["rr..........rr", "rrr........rrr", ".rrr......rrr.", "..rr......rr..", "..............", "..............", "r.r.r.r.r.r.r.", "rrrrrrrrrrrrrr", ".r.r.r.r.r.r.r"], {"r": "n_vert"}, 0.27, 0.12)
    p.pierre((0, -1.28, 6.85), (5.0, 0.2, 0.8), "n_cyan", chanfrein=0.03)
    for i, l in enumerate(((0, 1), (2, 3), (4, 6), (7, 8), (9, 10), (11, 13))): p.pierre((-2.1 + i * 0.85, -1.42, 7.06), (0.58, 0.08, 0.38), "ecran", chanfrein=0.0)
    with p.dans(placer(0, -1.15, 3.42, 15.5, 0, 0)):      # le pupitre
        p.tube([(-1.6, 0, 0), (-1.7, -0.1, 0.95)], [0.10, 0.09], "gris", 8); p.boule((-1.7, -0.1, 1.15), 0.36, "danger", 2)
        for k, c in enumerate(("n_jaune", "n_cyan", "n_rose", "n_vert")): p.tube([(0.2 + 0.55 * k, 0.2 - 0.32 * (k % 2), 0.0), (0.2 + 0.55 * k, 0.2 - 0.32 * (k % 2), 0.17)], [0.23, 0.20], c, 12, 0.0)
    p.pierre((0, -0.98, 0.95), (1.5, 0.2, 1.1), "gris", chanfrein=0.05)      # la fente à pièces : le point faible
    p.pierre((0, -1.10, 1.22), (0.22, 0.06, 0.60), "danger", chanfrein=0.0); anneau(p, (0, -1.12, 1.52), 0.52, 0.06, "n_jaune", "y", 14)
    for s in (-1, 1):      # ses bras : des câbles, une prise au bout
        q = courbe([(s * 2.8, 0.6, 2.2), (s * 4.6, 0.8, 4.4), (s * 6.0, -1.0, 3.6), (s * 5.4, -2.8, 1.6)], 5); p.tube(q, [0.26] * len(q), "ecran", 8)
        b, t = q[-1], (q[-1] - q[-2]).normalized(); p.tube([b, b + t * 0.75], [0.55, 0.62], "gris", 10, 0.0)
        for e in (-1, 1): p.tube([b + t * 0.7 + V((e * 0.26, 0, 0)), b + t * 1.45 + V((e * 0.26, 0, 0))], [0.10, 0.08], "n_jaune", 6)
        for y in (-0.5, 1.4): p.tube(courbe([(s * 2.2, y, 0.9), (s * 3.2, y - 0.2, 1.1), (s * 3.5, y - 0.4, 0.0)], 2), [0.30, 0.28, 0.26, 0.22, 0.14], "gris", 7)
    return [p.en_objet(C)]


# ------------------------------------------------------------------ les Arcanes
def epee(p):
    p.profil([(0, -0.1), (0.24, 0.34), (0.20, 1.9), (-0.20, 1.9), (-0.24, 0.34)], -0.09, 0.09, "acier", 0.06, "acier2")
    p.profil([(-0.85, 2.20), (-0.62, 1.86), (0.62, 1.86), (0.85, 2.20), (0.55, 2.10), (-0.55, 2.10)], -0.16, 0.16, "dore", 0.04)
    p.disque((0, -0.20, 2.05), 0.27, 0.4, "dore2", 14); p.boule((0, -0.22, 2.05), (0.19, 0.08, 0.12), "ivoire", 2); p.boule((0, -0.29, 2.05), (0.06, 0.05, 0.10), "encre", 1)
    p.tube([(0, 0, 2.15), (0, 0, 2.75)], [0.11, 0.11], "nuit2", 8, 0.0); p.boule((0, 0, 2.88), 0.18, "dore", 2)
    for s in (-1, 1):
        for k in range(3): p.pointe((s * 0.75, 0.02, 2.06), (s * (1.65 - 0.22 * k), 0.10, 2.72 - 0.42 * k), 0.15, "ivoire", 4)


def coupe(p):
    p.tour([(0.0, 0.52), (0.10, 0.52), (0.18, 0.22), (0.52, 0.10), (0.62, 0.20), (0.72, 0.12), (0.86, 0.40), (1.15, 0.70), (1.60, 0.80), (1.68, 0.84), (1.70, 0.74)], ["dore", "dore2", "dore", "dore2", "dore", "dore", "dore", "dore", "dore2", "dore"], 18)
    au_sol(p, rond(0.74, 18), 1.70, "eau")
    for k, (x, y, z) in enumerate(((0.2, -0.2, 2.0), (-0.25, 0.1, 2.22), (0.05, 0.1, 2.52))): p.boule((x, y, z), 0.13 - 0.02 * k, "eau", 2)
    for s in (-1, 1):
        p.tube(courbe([(s * 0.72, 0, 1.45), (s * 1.20, 0, 1.45), (s * 1.10, 0, 0.95), (s * 0.60, 0, 0.92)], 3), [0.07] * 10, "dore2", 6); p.boule((s * 0.27, -0.66, 1.28), (0.11, 0.08, 0.17), "encre", 2)
    p.boule((0, -0.68, 1.02), (0.16, 0.10, 0.09), "encre", 2)


def denier(p):
    with p.dans(placer(0, 0, 0.95, 0, 0, 0)):
        p.disque((0, -0.17, 0), 0.95, 0.34, "dore", 28, "dore2", 0.05); anneau(p, (0, -0.19, 0), 0.78, 0.05, "dore2", "y", 24); p.etoile((0, -0.24, 0), 0.62, 0.10, "lune", 5, 0.5)
        for s in (-1, 1): p.boule((s * 0.15, -0.27, 0.08), (0.06, 0.05, 0.11), "encre", 1)
        for k in range(24):
            with p.dans(placer(0, 0, 0, 0, 15 * k, 0)): p.pierre((0, 0, 0.93), (0.10, 0.30, 0.07), "dore", chanfrein=0.0)


def baton(p):
    q = courbe([(0, 0, 0.0), (0.12, 0, 0.7), (-0.10, 0, 1.4), (0.0, 0, 2.05)], 3); p.tube(q, [0.12, 0.15, 0.17, 0.18, 0.18, 0.19, 0.20, 0.22, 0.27, 0.30], "bois", 8)
    p.tube([(0.10, 0, 0.9), (0.55, -0.05, 1.25)], [0.09, 0.05], "bois", 6); p.boule((0.66, -0.05, 1.34), (0.20, 0.08, 0.13), "p_vert", 2); p.tube([(-0.05, 0, 1.3), (-0.46, -0.05, 1.55)], [0.08, 0.05], "bois", 6); p.boule((-0.56, -0.05, 1.63), (0.18, 0.08, 0.12), "p_vert", 2)
    for s in (-1, 1): p.boule((s * 0.13, -0.24, 1.86), (0.06, 0.06, 0.10), "feu2", 1)
    p.boule((0, 0, 2.30), (0.42, 0.40, 0.42), "feu", 2)
    for x, y, z, r in ((0, 0, 3.10, 0.30), (0.28, 0.0, 2.85, 0.20), (-0.28, 0.05, 2.80, 0.20)): p.pointe((x * 0.6, y, 2.35), (x, y, z), r + 0.06, "feu", 7)
    p.boule((0, -0.26, 2.28), (0.22, 0.20, 0.24), "feu2", 2)


def lune():
    """La Lune : un astre-visage immense, tenu par des chaînes d'étoiles."""
    p = Piece("lune", 8); R = 3.6; z0 = 4.4
    with p.dans(placer(0.4, 0, z0, -12, 0, 0)):
        n = 30; ang = [math.radians(58 + 245 * k / n) for k in range(n + 1)]; an2 = [math.radians(86 + 186 * k / n) for k in range(n + 1)]
        p.couronne([(math.cos(a) * R, math.sin(a) * R) for a in ang], [(1.75 + math.cos(a) * 3.05, math.sin(a) * 3.05) for a in an2], -0.62, 0.62, "lune", "lune2", False)
        # le visage, tourné vers la droite : front, nez, bouche
        p.pointe((-1.15, -0.2, 0.42), (0.55, -0.35, -0.35), 0.62, "lune", 7); p.boule((-1.9, -0.72, 0.95), (0.62, 0.20, 0.34), "ivoire", 3); p.boule((-1.68, -0.90, 0.95), (0.21, 0.13, 0.30), "danger", 2)
        p.tube(courbe([(-2.65, -0.82, 1.20), (-1.95, -0.92, 1.62), (-1.10, -0.80, 1.30)], 3), [0.10, 0.15, 0.17, 0.17, 0.15, 0.13, 0.08], "dore", 7)
        p.tube(courbe([(-2.0, -0.80, -1.25), (-1.4, -0.86, -1.42), (-0.75, -0.76, -1.12)], 3), [0.05, 0.10, 0.14, 0.16, 0.14, 0.10, 0.05], "encre", 7)
        for a in range(70, 300, 23):
            d = V((math.cos(math.radians(a)), 0, math.sin(math.radians(a)))); p.pointe(d * (R + 0.02), d * (R + (1.25 if (a // 23) % 2 else 0.75)), 0.34, "dore", 4)
        for x, z, r in ((-2.9, 0.1, 0.30), (-2.55, -0.9, 0.22), (-1.9, 2.3, 0.26), (-1.2, -2.5, 0.24)): p.disque((x, -0.80, z), r, 0.1, "lune2", 12, chanfrein=0.0)
    for x, y, ph in ((3.0, 0.6, 1.0), (4.9, 0.0, 0.5), (4.2, 1.6, 0.0)):      # ses phases : de petites lunes qui tournent autour d'elle
        z = 5.6 - abs(x - 4) * 1.5; p.boule((x, y, z), 0.72, "lune" if ph > 0.2 else "nuit2", 3); anneau(p, (x, y, z), 0.98, 0.05, "dore", "z", 18)
        if ph == 0.5: p.boule((x + 0.20, y - 0.20, z), 0.66, "nuit2", 3)
    for x, y in ((-2.6, 0.8), (1.9, 0.9)):
        for k in range(8): anneau(p, (x, y, 7.4 + k * 0.52), 0.30, 0.08, "dore2", "y" if k % 2 else "x", 9, 5)
    return [p.en_objet(C)]


def carte_debout(p, x, y, rz, motif):
    with p.dans(placer(x, y, 0, -6, 0, rz)):
        p.pierre((0, 0, 0), (2.2, 0.14, 3.7), "nuit2", chanfrein=0.05); p.pierre((0, -0.08, 0.16), (1.92, 0.06, 3.38), "carte", chanfrein=0.0); p.pierre((0, -0.12, 0.34), (1.60, 0.04, 3.02), "nuit", chanfrein=0.0)
        if motif == "soleil":
            p.disque((0, -0.20, 1.95), 0.42, 0.1, "dore", 18)
            for k in range(12):
                a = math.radians(30 * k); p.pointe((math.cos(a) * .48, -0.16, 1.95 + math.sin(a) * .48), (math.cos(a) * .78, -0.16, 1.95 + math.sin(a) * .78), 0.08, "dore", 4)
        elif motif == "etoile": p.etoile((0, -0.22, 1.95), 0.72, 0.1, "dore", 8, 0.42)
        else:
            p.disque((0, -0.20, 1.95), 0.70, 0.08, "dore", 18, chanfrein=0.0); p.disque((0, -0.26, 1.95), 0.50, 0.08, "nuit", 18, chanfrein=0.0); p.disque((0, -0.30, 1.95), 0.16, 0.08, "dore", 12, chanfrein=0.0)


# ------------------------------------------------------------------ les images
def heros(x, y, rz=0.0):
    h = importer_glb(CHEVALIER, CACHES_CHEVALIER, ECHELLE_CHEVALIER, "Idle"); deplacer(h, V((x, y, 0))); return h


def fait(nom, x, y, f, rz=0.0, z=0.0, t=1.0, rx=0.0, ry=0.0, **k):
    p = Piece(nom + f"{x}{y}", 2)
    with p.dans(placer(x, y, z, rx, ry, rz) @ Matrix.Scale(t, 4)): f(p, **k)
    return p.en_objet(C)


def image(nom, sujets, decor, ambiance, az=16.0, h=30.0, taille=(1200, 800), marge=1.10, champ=26.0, decale=(0.0, 0.0)):
    """Une vue de trois quarts, un peu en perspective, cadrée sur les « sujets »."""
    sol = bpy.context.scene.objects["Sol"]; bpy.context.view_layer.update()
    a, e = math.radians(az), math.radians(h); d = V((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e))); dr = V((math.cos(a), math.sin(a), 0)); ht = d.cross(dr)
    pts = [o.matrix_world @ s.co for o in maillages_visibles(sujets) if o.type == "MESH" for s in o.data.vertices]
    u, v = [q.dot(dr) for q in pts], [q.dot(ht) for q in pts]
    habiller_comme_le_jeu(maillages_visibles(sujets + decor), sol, ambiance)
    s = bpy.context.scene; s.render.use_freestyle = False; s.cycles.diffuse_bounces = s.cycles.glossy_bounces = 0
    cam = nouvelle_camera("Vue"); cam.data.sensor_fit = "HORIZONTAL"; cam.data.angle_x = math.radians(champ); cam.data.clip_end = 900.0
    larg = max(max(u) - min(u), (max(v) - min(v)) * taille[0] / taille[1]) * marge; dist = larg / 2 / math.tan(math.radians(champ / 2)) + 2.0
    m = [q.dot(d) for q in pts]; c = dr * ((max(u) + min(u)) / 2 + decale[0]) + ht * ((max(v) + min(v)) / 2 + decale[1]) + d * ((max(m) + min(m)) / 2)
    viser(cam, c + d * dist, c); f = D / "rendus" / f"m_{nom}.png"
    rendre(cam, f.with_suffix(".exr"), taille)
    Image.fromarray((couleurs_du_jeu(lire_exr(f.with_suffix(".exr")), ambiance) * 255 + 0.5).astype("uint8"), "RGB").save(f); f.with_suffix(".exr").unlink()
    print("CASE", nom, sum(len(o.data.polygons) for o in sujets if o.type == "MESH"), "faces")


def seule(nom, noir):
    r = {"pion": {(-1, -1), (1, -1)}, "tour": {(k, 0) for k in range(-6, 7) if k} | {(0, k) for k in range(-6, 7) if k}, "fou": {(k, k) for k in range(-6, 7) if k} | {(k, -k) for k in range(-6, 7) if k},
         "cavalier": {(1, -2), (-1, -2), (2, -1), (-2, -1), (2, 1), (-2, 1), (1, 2), (-1, 2)}, "roi": set()}
    r["dame"] = r["tour"] | r["fou"]
    o = posee(nom, 0, 0, noir, rz=12)
    image(nom, [o], [echiquier(7, 7, 1.7, r[nom])], ECHECS, 14, 34, (640, 640), 1.55 if nom != "pion" else 1.75, decale=(0, -0.1))


def partie():
    """La salle vue sur le téléphone : c'est au tour des Blancs, les Noirs dorment."""
    sol = bpy.context.scene.objects["Sol"]
    r = {(-2, k) for k in range(-2, 3)} | {(k, 3) for k in range(-6, 1) if k != -2}
    o = [echiquier(9, 9, 2.0, r, (((3, 2), (3, 0)), ((3, 0), (2, 0))))]
    for x in (-1, 0, 1, 2): o.append(posee("pion", x * 2, 10, False))
    o += [posee("tour", -4, 6, False), posee("cavalier", 6, 4, False, tourne=-165), posee("roi", 1.2, 14, False)]
    DORT[0] = True; o += [posee("fou", 2, -4, True), posee("pion", -2, -4, True), posee("pion", 4.0, -5.2, True)]; DORT[0] = False
    g = Piece("geants", 2)      # au loin, des pièces géantes et des arches
    for nom, x, y, noir, s in (("cavalier", -11, 26, True, 5.0), ("tour", 11.5, 27, False, 5.0), ("roi", 0.0, 32, True, 5.6)):
        with g.dans(placer(x, y, -2) @ Matrix.Scale(s, 4)): PIECES[nom](g, noir)
    for x in range(-9, 10): g.pierre((x * 2, 19.4, 0), (1.94, 0.8, 1.6 if x % 2 else 1.2), "case_n" if x % 2 else "case_b", chanfrein=0.06)
    o.append(g.en_objet(C)); o += heros(0.6, 0.4); pl.ECRAN, pl.TAILLE_VUE = (1080, 2340), 1080
    f = D / "rendus" / "m_partie.png"; vue_du_jeu(nouvelle_camera("Camera"), o, sol, f, (0.6, 0.4, 0.0), plein_ecran=(150, 1750), ambiance=ECHECS); f.with_suffix(".exr").unlink()


def scene_boss(nom, objets, decor, ambiance, hx, hy, az=16.0, h=30.0, **k): image(nom, objets + heros(hx, hy), decor, ambiance, az, h, **k)


def yokai():
    d = Piece("decor", 3)
    with d.dans(placer(-0.4, 4.6, 0)): torii(d)
    with d.dans(placer(-6.2, 4.4, 0)): cerisier(d)
    with d.dans(placer(6.4, 5.0, 0)): cerisier(d, 3.8)
    for k in range(5):
        with d.dans(placer(3.0 + k * 1.1, 3.4 - k * 0.2, 2.6 - 0.35 * math.sin(math.pi * k / 4)) @ Matrix.Scale(0.55, 4)): lanterne(d, False)
    for k in range(9):
        for j in range(3): d.pierre((-1.6 + j * 1.25 + (k % 2) * 0.4, -5 + k * 1.15, -0.10), (1.15, 1.05, 0.14), "dalle_y", (0, 0, 4 * ((k + j) % 3 - 1)), 0.05, 0.05)
    s = [fait("kasa", -3.6, 0.3, kasa, 14), fait("lant", -1.2, 1.2, lanterne, 4, 1.05), fait("kappa", 1.3, -0.4, kappa, -8), fait("daruma", 3.7, 0.5, daruma, -14, ry=8)]
    image("yokai", s + heros(-1.3, -1.9), [d.en_objet(C)], YOKAI, 6, 22, marge=1.22, decale=(0, 0.35))


def papier():
    d = Piece("decor", 3)
    montagne_papier(d, -4.6, 5.2, [(-3.4, 0), (-1.9, 2.6), (-1.0, 1.9), (0.4, 4.2), (1.8, 2.0), (3.2, 0)], "p_bleu", "p_bleu2"); montagne_papier(d, 3.6, 6.2, [(-3.8, 0), (-1.6, 3.4), (-0.4, 2.3), (1.2, 4.6), (4.2, 0)], "p_violet", "p_violet2")
    montagne_papier(d, -0.6, 4.0, [(-3.0, 0), (-1.4, 1.3), (0.2, 0.9), (1.6, 1.7), (3.2, 0)], "p_vert", "p_vert2")
    for x, y, h in ((-6.2, 2.6, 2.6), (6.4, 2.8, 3.0), (5.0, 4.0, 2.2)): sapin_papier(d, x, y, h)
    d.disque((0.6, 7.0, 5.0), 1.1, 0.12, "p_jaune", 20, "p_jaune2", 0.0); d.tube([(0.6, 7.06, 0), (0.6, 7.06, 4)], [0.05, 0.05], "carton", 5)
    for k in range(-6, 7): au_sol(d, [(-14, -0.02), (14, -0.02), (14, 0.02), (-14, 0.02)], 0.02, "crayon", 0, k * 1.5 - 0.5)
    s = [fait("cocotte", -3.9, 0.4, cocotte, 12, t=1.30), fait("grue", -1.2, 1.0, grue, 14, 1.9, 1.0, rx=38, bat=0.35), fait("grenouille", 1.4, -0.4, grenouille, -12, t=1.05), fait("renard", 4.0, 0.5, renard, -10, t=1.05)]
    image("papier", s + heros(-1.4, -1.9), [d.en_objet(C)], PAPIER, 6, 22, marge=1.22, decale=(0, 0.35))


def arcade():
    d = Piece("decor", 3)
    for k in range(-9, 10):
        for rz in (0, 90): au_sol(d, [(-22, -0.03), (22, -0.03), (22, 0.03), (-22, 0.03)], 0.02, "grille", 0 if rz == 0 else k * 1.5, k * 1.5 if rz == 0 else 0, rz)
    for x, y, f, c in ((-7.4, 7.0, ((0, 0), (1, 0), (2, 0), (1, 1)), "n_rose"), (4.6, 5.2, ((0, 0), (1, 0), (1, 1), (2, 1)), "n_orange"), (-1.6, 8.4, ((0, 0), (1, 0), (2, 0), (3, 0)), "n_cyan")):
        bloc_qui_tombe(d, f, c, 0.0, x, y); 
    bloc_qui_tombe(d, ((0, 0), (0, 1), (1, 0)), "n_jaune", 0.92, -6.4, 7.0); bloc_qui_tombe(d, ((0, 0), (1, 0), (0, 1), (1, 1)), "n_vert", 3.6, 5.0, 2.2)
    s = [fait(f"env{k}", -4.6 + 2.35 * k, 1.9, envahisseur, 0, 0.9, 1.0, c=c) for k, c in enumerate(("n_vert", "n_rose", "n_vert"))]
    q = Piece("serpent", 1); serpent(q, [(2.3, -0.9), (2.3, -0.12), (2.3, 0.66), (3.08, 0.66), (3.86, 0.66), (3.86, 1.44), (3.86, 2.22), (4.64, 2.22)]); s.append(q.en_objet(C)); s.append(fait("raq", -3.4, -0.9, raquettes, 0, t=0.85))
    image("arcade", s + heros(0.4, -1.9), [d.en_objet(C)], ARCADE, 6, 26, marge=1.18, decale=(0, 0.3))


def arcanes():
    d = Piece("decor", 3)
    for x, y, rz, m in ((-5.4, 4.4, 14, "soleil"), (-2.0, 5.2, 5, "lune"), (1.6, 5.2, -5, "etoile"), (5.0, 4.4, -14, "roue")): carte_debout(d, x, y, rz, m)
    for r in (3.0, 5.2, 7.6):
        for k in range(48):
            a = 2 * math.pi * k / 48; au_sol(d, [(-r * 0.066, -0.035), (r * 0.066, -0.035), (r * 0.066, 0.035), (-r * 0.066, 0.035)], 0.02, "dore2", math.cos(a) * r, math.sin(a) * r, math.degrees(a) + 90)
    for k in range(12):
        a = 2 * math.pi * k / 12; au_sol(d, [(3.0, -0.03), (5.2, -0.03), (5.2, 0.03), (3.0, 0.03)], 0.02, "dore2", 0, 0, math.degrees(a)); au_sol(d, [(math.cos(math.pi * j / 4) * (0.42 if j % 2 == 0 else 0.14), math.sin(math.pi * j / 4) * (0.42 if j % 2 == 0 else 0.14)) for j in range(8)], 0.025, "dore", math.cos(a + .26) * 6.4, math.sin(a + .26) * 6.4)
    s = [fait("epee", -3.9, 0.4, epee, 10, 0.55, 1.0, ry=10), fait("coupe", -1.3, 1.0, coupe, 4, 0.25, 1.05), fait("denier", 1.3, -0.2, denier, -24, 0.0, 1.05), fait("baton", 3.8, 0.4, baton, -8, 0.0, 0.95)]
    image("arcanes", s + heros(-1.3, -1.9), [d.en_objet(C)], ARCANES, 6, 22, marge=1.22, decale=(0, 0.35))


def boss(nom):
    if nom == "gambit": scene_boss(nom, gambit(), [echiquier(12, 12)], ECHECS, -3.4, -5.4, 20, 32, champ=24)
    elif nom == "mains": scene_boss(nom, mains(), [echiquier(12, 12, 2.0, {(-1, 0), (-2, 0), (-1, -1), (-2, -1), (-1, 1), (-2, 1)})], ECHECS, 0.6, -4.2, 10, 30)
    elif nom == "hydre": scene_boss(nom, hydre(), [echiquier(12, 12)], ECHECS, -2.6, -5.6, 14, 28)
    elif nom == "namazu": scene_boss(nom, namazu(), [], YOKAI, -3.2, -6.6, 14, 34)
    elif nom == "dragon_papier":
        d = Piece("lignes", 1)
        for k in range(-12, 13): au_sol(d, [(-24, -0.03), (24, -0.03), (24, 0.03), (-24, 0.03)], 0.02, "crayon", 0, k * 1.5)
        scene_boss(nom, dragon_papier(), [d.en_objet(C)], PAPIER, -2.6, -4.8, 18, 28)
    elif nom == "borne":
        d = Piece("grille", 1)
        for k in range(-14, 15):
            for rz in (0, 90): au_sol(d, [(-26, -0.03), (26, -0.03), (26, 0.03), (-26, 0.03)], 0.02, "grille", 0 if rz == 0 else k * 1.5, k * 1.5 if rz == 0 else 0, rz)
        scene_boss(nom, borne(), [d.en_objet(C)], ARCADE, -2.4, -5.0, 16, 26)
    elif nom == "lune":
        d = Piece("ciel", 1)
        for r in (4.0, 7.0, 10.5):
            for k in range(60):
                a = 2 * math.pi * k / 60; au_sol(d, [(-r * .053, -.04), (r * .053, -.04), (r * .053, .04), (-r * .053, .04)], 0.02, "dore2", math.cos(a) * r, math.sin(a) * r, math.degrees(a) + 90)
        scene_boss(nom, lune(), [d.en_objet(C)], ARCANES, -1.6, -4.2, 14, 26)


BOSS = ("gambit", "mains", "hydre", "namazu", "dragon_papier", "borne", "lune")
SCENES = list(PIECES) + ["partie", "yokai", "papier", "arcade", "arcanes", *BOSS]

if __name__ == "__main__":
    (D / "rendus").mkdir(exist_ok=True)
    for nom in sys.argv[1:]:
        _scene_neuve()
        if nom in PIECES: seule(nom, nom in ("fou", "dame"))
        elif nom in BOSS: boss(nom)
        else: globals()[nom]()
