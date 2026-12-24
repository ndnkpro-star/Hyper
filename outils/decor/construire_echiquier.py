# construire_echiquier.py
# Le kit de décor de l'Échiquier (étape 509), fait à partir des croquis validés le 24/12/2026 (docs/croquis/echiquier_arene.py) :
#   /home/user/hyper-atelier-3d/.venv/bin/python3 outils/decor/construire_echiquier.py [nom_de_piece ...]
# écrit modeles/decors/decor_echiquier.glb et sa palette. Sans nom : toutes les pièces. C'est une PREMIÈRE version : l'atelier 3D la
# remplacera (même fichier, mêmes noms de pièces, voir docs/MODELES_DECORS.md, 4e commande).
# Les outils viennent de l'atelier 3D (dépôt hyper-atelier-3d, lu seulement) : la « Piece » et l'export d'un kit.
import math, sys
from pathlib import Path

JEU = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(JEU / "docs" / "croquis"))

import echiquier_arene as ea          # noqa: E402
from echiquier_arene import *         # noqa: E402,F403
import kit                            # noqa: E402  (atelier : outils/kit.py)

T = lambda t: Matrix.Scale(t, 4)
LEGER = [False]      # vrai pendant un grand décor lointain : des blocs sans bords cassés (12 triangles au lieu de 44)
_pierre = Piece.pierre
def _pierre_legere(p, *a, **k):
    if LEGER[0]:
        k["chanfrein"] = 0.0
        if len(a) > 4: a = a[:4]
    return _pierre(p, *a, **k)
Piece.pierre = _pierre_legere
SOL = {"ecart": (99, 99, 99)}
MUR = {"ecart": (99, 99, 99), "mur": True}


def une(nom, f, t=1.0, graine=3, vieux=None, leger=False, boite=None, **k):
    """Une pièce du kit : un croquis, mis à l'échelle, puis vieilli. boite : (demi-largeur, hauteur) qu'elle ne dépasse pas (un pan de mur)."""
    def faire():
        p = Piece(nom, graine)
        LEGER[0] = leger; ea.vieillir = lambda *a, **b: None      # certains croquis se vieillissent eux-mêmes, avant la mise à l'échelle
        with p.dans(T(t)): f(p, **k)
        LEGER[0] = False; ea.vieillir = vieillir
        if vieux: vieillir(p, *vieux)
        if boite: p.sommets = [V((max(-boite[0], min(boite[0], q[0])), q[1], min(boite[1], q[2]))) for q in p.sommets]
        return {"": p}
    return faire


# ------------------------------------------------------------------ les murs, les piliers, la porte
def _rang(p, z, h, decale, ep=1.0, l=4.0, n=4, haut=False):
    """Un rang de blocs noirs et blancs, d'un bord à l'autre du pan (jamais de demi-bloc : les pans se raccordent)."""
    w = l / n
    for k in range(n): p.pierre((-l / 2 + w * (k + 0.5), 0, z), (w * 0.99, ep, h * 0.985), "m3" if (k + decale) % 2 else "dalle_n", chanfrein=0.05, ecart=0.012)


def rempart_damier(p, creneaux=False, breche=False):
    n = 5; h = 3.36 / n
    for j in range(n): _rang(p, h * j, h, j % 2)
    p.pierre((0, 0, 3.36), (4.0, 1.20, 0.24), "m1", chanfrein=0.05)
    if creneaux:
        for x in (-1.5, 0.0, 1.5): p.pierre((x, 0, 3.58), (0.80, 1.0, 0.42), ("m2", "m1")[int(abs(x) > 1)], chanfrein=0.06, ecart=0.02)
    else: p.pierre((0, 0, 3.58), (4.0, 0.92, 0.42), "m2", chanfrein=0.06)
    if breche: p.profil([(-0.20, 1.1), (0.20, 1.1), (0.20, 2.3), (0, 2.62), (-0.20, 2.3)], -0.53, -0.40, "trou", 0.0); p.pierre((0, -0.52, 0.94), (0.86, 0.22, 0.16), "m1", chanfrein=0.03)


def rempart_niche(p):
    """Une niche avec un pion gardien dedans."""
    rempart_damier(p); p.profil([(-0.78, 0.55), (0.78, 0.55), (0.78, 2.2), (0.45, 2.78), (0, 3.0), (-0.45, 2.78), (-0.78, 2.2)], -0.54, -0.42, "trou", 0.0)
    p.pierre((0, -0.52, 0.38), (1.9, 0.36, 0.20), "m1", chanfrein=0.04)
    with p.dans(placer(0, -0.44, 0.56) @ T(0.36)): entiere(p, "pion", False)


def muret_damier(p):
    _rang(p, 0, 0.42, 0); _rang(p, 0.42, 0.36, 1); p.pierre((0, 0, 0.78), (4.0, 1.14, 0.22), "m1", chanfrein=0.05)


def pilier_tour(p):
    with p.dans(T(0.335)): entiere(p, "tour", False)


def pilier_tour_noire(p):
    with p.dans(T(0.335)): tournee(p, PROFILS["tour"], True); creneaux(p, True, sauter=(1, 6)); p.tour([(6.02, 1.6), (6.12, 1.6), (6.13, 0.0)], "trou", 20)


def pilier_pion(p):
    with p.dans(T(0.50)): entiere(p, "pion", True)


def porte(noir=False):
    """Deux tours, une blanche et une noire, un linteau en damier, une petite couronne, et une herse."""
    p, g = Piece("porte_echiquier", 3), Piece("Grille", 3)
    for s, n in ((-1, False), (1, True)):
        with p.dans(placer(s * 1.34, 0, 0) @ Matrix.Diagonal((0.20, 0.22, 0.50, 1.0))): entiere(p, "tour", n)
    for k in range(6): p.pierre((-1.0 + 0.4 * k, 0, 2.62), (0.395, 0.62, 0.42), "m3" if k % 2 else "dalle_n", chanfrein=0.04)
    p.pierre((0, 0, 3.04), (2.6, 0.80, 0.16), "m1", chanfrein=0.04)
    with p.dans(placer(0, 0, 3.18) @ T(0.17)): p.tour([(0, 1.6), (0.35, 1.6), (0.4, 1.2), (1.9, 1.75), (2.0, 1.75)], ["b", "b2", "b", "b2", "b"], 18); [p.boule((math.cos(a) * 1.7, math.sin(a) * 1.7, 2.3), 0.34, "b2", 1) for a in [2 * math.pi * k / 8 for k in range(8)]]
    for k in range(6): x = -0.75 + 0.30 * k; g.tube([(x, 0, 0.10), (x, 0, 2.62)], [0.045, 0.045], "fer2", 6, 0.0); g.pointe((x, 0, 0.16), (x, 0, 0.0), 0.07, "fer", 4)
    for z in (0.55, 1.25, 1.95): g.pierre((0, 0, z), (1.76, 0.07, 0.10), "fer2", chanfrein=0.02)
    vieillir(p, 6, 4, 8, 5, 0.5, 4)
    return {"": p, "Grille": g}


# ------------------------------------------------------------------ les objets le long des murs
def enterree(piece, noir, bas, t, rx, ry):
    def f(p):
        with p.dans(placer(0, 0, -bas, rx, ry, 0) @ T(t)): entiere(p, piece, noir)
        terre(p, bas * math.tan(math.radians(ry)) * 0.9, -bas * math.tan(math.radians(rx)) * 0.9, 0.85, 0.24, 2)
    return f


def couchee(piece, noir, t):
    def f(p):
        r = max(q[1] for q in PROFILS[piece]) * t; l = PROFILS[piece][-1][0] * t
        with p.dans(placer(-l / 2, 0, r * 0.90, 0, 84, 0) @ T(t)): entiere(p, piece, noir)
    return f


def tour_cassee(p):
    with p.dans(T(0.36)): tournee(p, PROFILS["tour"], True, lambda a: 3.0 + 0.9 * math.sin(math.radians(a)), "bas"); cailloux(p, (-2.4, -2.4, 1.1, 20, True), (3.0, -1.8, 0.9, 50, True))


def armes(noir):
    def f(p): champ_de_bataille(p, 0, 0.2, 0.9, 0, noir)
    return f


def roue_de_char(p):
    with p.dans(placer(0, 0, 0.66, -22, 0, 0)): roue(p, 0.62)


def buisson(p, g=1):
    h = random.Random(g)
    for k in range(6): a = 2 * math.pi * k / 6; r = 0.34 if k else 0.0; e = h.uniform(0.34, 0.48); p.boule((math.cos(a) * r, math.sin(a) * r, e * 0.72), (e, e, e * 0.86), ("f1", "f2", "f3")[k % 3], 1, 0.12, facettes=True)


def touffe(p, g=2):
    h = random.Random(g)
    for k in range(7): x, y = h.uniform(-0.16, 0.16), h.uniform(-0.12, 0.12); p.pointe((x, y, 0), (x * 2.0, y * 2.0, h.uniform(0.24, 0.46)), 0.05, ("mousse", "mousse2", "herbe2")[k % 3], 3)


# ------------------------------------------------------------------ les dix grands décors, à la taille du jeu
GRANDS = {  # pièce : (croquis, échelle, vieillissement (mousses, fissures, coulures, éclats, taille, graine))
    "cavalier_geant": (REPERES["cavalier_geant"], 0.80, (8, 4, 10, 8, 0.7, 3)), "pieces_enterrees": (pieces_enterrees, 0.86, (5, 5, 8, 5, 0.6, 4)),
    "arene_effondree": (arene_effondree, 0.62, (3, 4, 8, 5, 0.6, 5)), "fou_casse": (REPERES["fou_casse"], 1.0, (8, 6, 8, 8, 0.7, 6)),
    "main_de_pierre": (main_de_pierre, 1.15, (4, 5, 8, 4, 0.6, 7)), "pendule_arretee": (pendule_arretee, 1.0, (8, 5, 8, 6, 0.6, 8)),
    "pieces_prises": (pieces_prises, 0.72, (3, 4, 8, 4, 0.6, 9)), "echiquier_brise": (REPERES["echiquier_brise"], 0.80, (8, 6, 6, 8, 0.7, 10)),
    "roi_renverse": (REPERES["roi_renverse"], 1.0, (8, 6, 8, 8, 0.7, 11)), "tour_en_ruine": (REPERES["tour_en_ruine"], 1.0, (8, 5, 10, 8, 0.7, 12)),
}

PIECES_DU_KIT = {
    "rempart_damier": (une("rempart_damier", rempart_damier, 1, 3, (3, 2, 4, 4, 0.5, 1), boite=(2.0, 4.0)), 1600, (), SOL),
    "rempart_creneaux": (une("rempart_creneaux", rempart_damier, 1, 4, (3, 3, 4, 4, 0.5, 2), boite=(2.0, 4.0), creneaux=True), 1600, (), SOL),
    "rempart_meurtriere": (une("rempart_meurtriere", rempart_damier, 1, 5, (3, 2, 5, 4, 0.5, 3), boite=(2.0, 4.0), creneaux=True, breche=True), 1600, (), SOL),
    "rempart_niche": (une("rempart_niche", rempart_niche, 1, 6, (3, 2, 4, 4, 0.5, 4), boite=(2.0, 4.0)), 2400, (), SOL),
    "muret_damier": (une("muret_damier", muret_damier, 1, 7, (4, 1, 2, 3, 0.5, 5), boite=(2.0, 1.0)), 900, (), SOL),
    "pilier_tour": (une("pilier_tour", pilier_tour, 1, 3, (5, 3, 4, 4, 0.5, 6)), 1600, (), SOL),
    "pilier_tour_noire": (une("pilier_tour_noire", pilier_tour_noire, 1, 3, (5, 3, 4, 4, 0.5, 7)), 1600, (), SOL),
    "pilier_pion": (une("pilier_pion", pilier_pion, 1, 3, (5, 3, 4, 4, 0.5, 8)), 1600, (), SOL),
    "porte_echiquier": (porte, 3600, ("Grille",), SOL),
    "pion_enterre": (une("pion_enterre", enterree("pion", True, 0.95, 0.42, 14, -20), 1, 3, (4, 2, 2, 3, 0.4, 9)), 1500, (), SOL),
    "fou_enterre": (une("fou_enterre", enterree("fou", False, 1.35, 0.42, 10, 18), 1, 3, (4, 2, 2, 3, 0.4, 10)), 1500, (), SOL),
    "dame_enterree": (une("dame_enterree", enterree("dame", False, 1.35, 0.42, 8, -16), 1, 3, (4, 2, 2, 3, 0.4, 11)), 1500, (), SOL),
    "pion_couche": (une("pion_couche", couchee("pion", False, 0.40), 1, 3, (3, 2, 2, 3, 0.4, 12)), 1300, (), SOL),
    "roi_couche": (une("roi_couche", couchee("roi", True, 0.30), 1, 3, (3, 2, 2, 3, 0.4, 13)), 1500, (), SOL),
    "tour_cassee": (une("tour_cassee", tour_cassee, 1, 3, (4, 2, 3, 3, 0.4, 14)), 1300, (), SOL),
    "etendard_blanc": (une("etendard_blanc", etendard, 0.86, 3, None, noir=False), 700, (), SOL),
    "etendard_noir": (une("etendard_noir", etendard, 0.86, 3, None, noir=True), 700, (), SOL),
    "trophee": (une("trophee", trophee, 0.95), 2600, (), SOL),
    "armes_a": (une("armes_a", armes(True)), 1700, (), SOL), "armes_b": (une("armes_b", armes(False)), 1700, (), SOL),
    "roue_de_char": (une("roue_de_char", roue_de_char), 1200, (), SOL),
    "pile_de_dalles": (une("pile_de_dalles", lambda p: pile_de_dalles(p, 0, 0, 1.25, 12, 4)), 400, (), SOL),
    "buisson_gris_a": (une("buisson_gris_a", buisson, g=1), 600, (), SOL), "buisson_gris_b": (une("buisson_gris_b", buisson, 0.8, g=5), 600, (), SOL),
    "touffe_grise_a": (une("touffe_grise_a", touffe, g=2), 100, (), SOL), "touffe_grise_b": (une("touffe_grise_b", touffe, g=6), 100, (), SOL),
    "sapin_noir_grand": (une("sapin_noir_grand", lambda p: sapin(p, 0, 0, 6.4)), 300, (), SOL), "sapin_noir_moyen": (une("sapin_noir_moyen", lambda p: sapin(p, 0, 0, 4.6)), 300, (), SOL),
    "arbre_noir": (une("arbre_noir", lambda p: arbre(p, 0, 0, 5.4)), 900, (), SOL),
    **{nom: (une(nom, f, t, 3, v, nom not in ("cavalier_geant", "fou_casse", "roi_renverse", "tour_en_ruine")), 5000, (), SOL) for nom, (f, t, v) in GRANDS.items()},
}


if __name__ == "__main__":
    ea.er.C.clear(); ea.er.C.update(mn.C); ea.er.C.update(ea.NB)
    demandees = sys.argv[1:] or list(PIECES_DU_KIT)
    kit.COMMANDE["decor_echiquier"] = {n: ((1, 1, 1), l, parts, r) for n, (_, l, parts, r) in PIECES_DU_KIT.items()}
    faites = {n: PIECES_DU_KIT[n][0]() for n in demandees}
    servies = {f[1] for parties in faites.values() for p in parties.values() for f in p.faces}      # la palette : 64 couleurs au plus
    couleurs = {n: c for n, c in ea.er.C.items() if n in servies}
    print("KIT", len(couleurs), "couleurs")
    sortie = JEU / "modeles" / "decors" if not sys.argv[1:] else Path(__import__("os").environ.get("ESSAI", "/tmp"))
    kit.construire_kit("decor_echiquier", couleurs, {n: (lambda q=q: q) for n, q in faites.items()}, sortie)
