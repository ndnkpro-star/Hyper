# Construit les deux formes d'eau du Typhon mystique (étape 535), avec numpy seulement :
#   « Ruban » (Typhon 1 et 2) : un tube qui se referme en anneau ; le jeu l'épaissit derrière chaque orbe.
#   « Dragon » (Typhon 3) : un dragon oriental dessiné TOUT DROIT (l'avant vers +Z, le cou à z = 0, la queue
#   à z = -12 m) ; c'est le jeu (acteurs/effets/dragon_typhon.gdshader) qui l'enroule autour du héros.
# Écrit modeles/effets/typhon_eau.glb. Pas de matériau : le jeu met ses shaders.
# Ce que les sommets racontent aux shaders :
#   UV.x  = la place autour du corps (0 à 1 ; 0,25 = le dos) ; UV.y = 0 : le corps, 1 : une pièce peinte par sa couleur ;
#   UV2.x = l'ancre : la distance (m) derrière le cou où la pièce est accrochée (elle ne s'étire pas) ;
#   UV2.y = la souplesse (0 = rigide, 1 = flotte dans l'eau : bout de la crinière et des moustaches) ;
#   COLOR = la couleur (telle qu'on la voit : le shader la convertit). Le contour sombre est une 2e peau, un peu plus grosse et retournée.
# Usage : python3 outils/modeles/construire_typhon.py <dossier du projet>
import json
import math
import os
import struct
import sys

import numpy as np

LONGUEUR = 12.0
CONTOUR = 0.032
MARINE = (0.02, 0.09, 0.27)
AZUR = (0.09, 0.42, 0.93)
VAGUE = (0.12, 0.55, 0.93)
CLAIR = (0.35, 0.78, 1.0)
ECUME = (0.9, 0.98, 1.0)
IVOIRE = (1.0, 0.93, 0.7)
OR = (1.0, 0.8, 0.22)
NUIT = (0.03, 0.12, 0.34)
NOIR = (0.01, 0.03, 0.12)


class Forme:
    """Une liste de sommets et de triangles qui grandit pièce après pièce."""

    def __init__(self):
        self.points, self.uv, self.uv2, self.couleurs, self.faces = [], [], [], [], []

    def sommet(self, p, uv, uv2, couleur):
        self.points.append(p); self.uv.append(uv); self.uv2.append(uv2); self.couleurs.append(couleur)
        return len(self.points) - 1

    def grille(self, anneaux, ferme=True):
        """Relie des anneaux de sommets (chacun = une liste de numéros), du premier au dernier."""
        for a, b in zip(anneaux, anneaux[1:]):
            n = len(a)
            for k in range(n if ferme else n - 1):
                j = (k + 1) % n
                self.faces += [(a[k], b[k], b[j]), (a[k], b[j], a[j])]

    def bouchon(self, anneau, centre, a_la_fin):
        n = len(anneau)
        for k in range(n):
            j = (k + 1) % n
            self.faces.append((anneau[k], centre, anneau[j]) if a_la_fin else (anneau[j], centre, anneau[k]))


def melange(a, b, t):
    return tuple(x + (y - x) * t for x, y in zip(a, b))


def courbe(points, n):
    """Une courbe douce (Catmull-Rom) qui passe par les points."""
    p = [np.array(x, float) for x in points]
    p = [2 * p[0] - p[1]] + p + [2 * p[-1] - p[-2]]
    sortie = []
    for i in range(n):
        u = i / (n - 1) * (len(p) - 3)
        k = min(int(u), len(p) - 4); t = u - k
        a, b, c, d = p[k:k + 4]
        sortie.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return sortie


def tube(f, points, rayons, couleurs, ancre, cotes=6, plat=(1.0, 1.0), souple=(0.0, 0.0), n=7, dessus=(0, 1, 0)):
    """Un tube qui suit une courbe et finit en pointe : corne, moustache, mèche, patte, griffe."""
    lieux = courbe(points, n)
    anneaux = []
    for i, c in enumerate(lieux):
        t = i / (n - 1)
        avant = lieux[min(i + 1, n - 1)] - lieux[max(i - 1, 0)]
        avant /= np.linalg.norm(avant) + 1e-9
        cote = np.cross(np.array(dessus, float), avant)
        if np.linalg.norm(cote) < 1e-3:
            cote = np.cross(np.array((1.0, 0, 0)), avant)
        cote /= np.linalg.norm(cote)
        haut = np.cross(avant, cote)
        r = np.interp(t, np.linspace(0, 1, len(rayons)), rayons)
        teinte = melange(*couleurs, t)
        s = souple[0] + (souple[1] - souple[0]) * t * t
        if i == n - 1:
            bout = f.sommet(c, (0, 1), (ancre, s), teinte)
        else:
            anneaux.append([f.sommet(c + cote * math.cos(a) * r * plat[0] + haut * math.sin(a) * r * plat[1],
                                     (0, 1), (ancre, s), teinte)
                            for a in (2 * math.pi * k / cotes for k in range(cotes))])
    f.grille(anneaux)
    f.bouchon(anneaux[-1], bout, True)
    base = f.sommet(lieux[0], (0, 1), (ancre, souple[0]), melange(*couleurs, 0))
    f.bouchon(anneaux[0], base, False)


def boule(f, centre, tailles, couleur, ancre, m=8, l=5):
    c = np.array(centre, float)
    anneaux = []
    for i in range(1, l):
        a = math.pi * i / l
        anneaux.append([f.sommet(c + np.array((math.cos(b) * math.sin(a) * tailles[0], math.sin(b) * math.sin(a) * tailles[1],
                                               -math.cos(a) * tailles[2])), (0, 1), (ancre, 0), couleur)
                        for b in (2 * math.pi * k / m for k in range(m))])
    f.grille(anneaux)
    f.bouchon(anneaux[0], f.sommet(c - np.array((0, 0, tailles[2])), (0, 1), (ancre, 0), couleur), False)
    f.bouchon(anneaux[-1], f.sommet(c + np.array((0, 0, tailles[2])), (0, 1), (ancre, 0), couleur), True)


def epaisseur(d):
    """Le rayon du corps à « d » mètres du cou."""
    return float(np.interp(d, [0, 0.5, 1.4, 3.0, 6.0, 8.5, 10.5, 11.6, LONGUEUR],
                           [0.27, 0.25, 0.31, 0.39, 0.38, 0.29, 0.17, 0.08, 0.02]))


def le_corps(f):
    segments, cotes = 116, 14
    anneaux = []
    for i in range(segments + 1):
        d = LONGUEUR * i / segments
        r = epaisseur(d)
        # (cotes + 1 : le dernier point est sur le premier, pour que UV.x aille bien de 0 à 1.)
        anneaux.append([f.sommet((math.cos(a) * r, math.sin(a) * r * 0.94, -d), (k / cotes, 0), (d, 0), AZUR)
                        for k, a in ((k, 2 * math.pi * k / cotes) for k in range(cotes + 1))])
    # Du cou vers la queue : on recule (z diminue), d'où l'ordre inversé.
    f.grille(anneaux[::-1], ferme=False)


def loft(f, profils, couleur_haut, couleur_bas, cotes=12, carre=2.5):
    """Le crâne et la mâchoire : des tranches (z, hauteur, demi-largeur, demi-hauteur), arrondies au carré."""
    anneaux = []
    for z, y, l, h in profils:
        anneau = []
        for k in range(cotes):
            a = 2 * math.pi * k / cotes
            c, s = math.cos(a), math.sin(a)
            x = math.copysign(abs(c) ** (2 / carre), c) * l
            v = math.copysign(abs(s) ** (2 / carre), s) * h
            anneau.append(f.sommet((x, y + v, z), (0, 1), (0, 0), couleur_haut if s > -0.3 else couleur_bas))
        anneaux.append(anneau)
    f.grille(anneaux)
    f.bouchon(anneaux[0], f.sommet((0, profils[0][1], profils[0][0]), (0, 1), (0, 0), couleur_bas), False)
    f.bouchon(anneaux[-1], f.sommet((0, profils[-1][1], profils[-1][0] + 0.02), (0, 1), (0, 0), couleur_haut), True)


def la_tete(f):
    loft(f, [(-0.12, 0.0, 0.25, 0.24), (0.1, 0.05, 0.33, 0.29), (0.32, 0.09, 0.37, 0.27), (0.5, 0.08, 0.31, 0.2),
             (0.68, 0.05, 0.235, 0.14), (0.88, 0.05, 0.225, 0.125), (1.03, 0.055, 0.25, 0.135), (1.14, 0.03, 0.19, 0.09)],
         VAGUE, ECUME)
    # La mâchoire du bas, ouverte.
    loft(f, [(0.16, -0.17, 0.25, 0.09), (0.45, -0.24, 0.22, 0.07), (0.75, -0.31, 0.18, 0.055), (0.95, -0.34, 0.12, 0.04)],
         NUIT, ECUME)
    for c in (-1.0, 1.0):
        # Les narines, les arcades, les yeux.
        boule(f, (c * 0.14, 0.17, 1.06), (0.085, 0.06, 0.08), CLAIR, 0)
        # (Des arcades basses vers le museau : le regard est sévère, pas étonné.)
        tube(f, [(c * 0.13, 0.17, 0.72), (c * 0.28, 0.3, 0.5), (c * 0.44, 0.44, 0.02)], [0.03, 0.095, 0.07, 0.0],
             (ECUME, CLAIR), 0, plat=(1.15, 0.7), n=6)
        boule(f, (c * 0.31, 0.19, 0.42), (0.08, 0.085, 0.13), OR, 0)
        boule(f, (c * 0.365, 0.2, 0.44), (0.045, 0.075, 0.04), NOIR, 0, m=6, l=4)
        # Deux crocs de chaque côté.
        for z, l in ((1.0, 0.17), (0.74, 0.12)):
            tube(f, [(c * 0.17, -0.02, z), (c * 0.17, -0.02 - l * 0.6, z + 0.01), (c * 0.15, -0.02 - l, z - 0.03)],
                 [0.04, 0.03, 0.0], (IVOIRE, ECUME), 0, cotes=4, n=4)
        # Les cornes, avec une branche, comme les bois d'un cerf.
        tube(f, [(c * 0.15, 0.27, 0.16), (c * 0.25, 0.52, -0.1), (c * 0.36, 0.68, -0.5), (c * 0.58, 0.74, -0.98)],
             [0.085, 0.07, 0.05, 0.0], (IVOIRE, ECUME), 0, n=9)
        tube(f, [(c * 0.31, 0.61, -0.3), (c * 0.52, 0.78, -0.3), (c * 0.68, 0.9, -0.46)], [0.05, 0.035, 0.0], (IVOIRE, ECUME), 0, n=5)
        # Les moustaches : elles partent des narines et flottent vers l'arrière.
        tube(f, [(c * 0.2, 0.05, 1.05), (c * 0.52, 0.12, 1.14), (c * 0.82, 0.1, 0.82), (c * 0.92, 0.04, 0.25), (c * 1.12, 0.1, -0.35),
                 (c * 1.02, 0.02, -0.95)], [0.04, 0.036, 0.03, 0.024, 0.0], (ECUME, CLAIR), 0, cotes=5, souple=(0.0, 1.0), n=14)
        # Les oreilles en nageoire.
        tube(f, [(c * 0.3, 0.12, 0.1), (c * 0.55, 0.2, -0.12), (c * 0.7, 0.24, -0.42)], [0.1, 0.12, 0.0], (VAGUE, ECUME), 0,
             plat=(1.0, 0.3), n=5)
    # La crinière : des mèches d'écume tout autour du cou, sauf dessous.
    for rang, (nombre, recul, long, ecart) in enumerate([(9, 0.02, 0.72, 0.34), (8, 0.3, 0.8, 0.3)]):
        for k in range(nombre):
            a = math.radians(-25 + 230 * (k + 0.5 * rang) / (nombre - 1 + 0.5 * rang))
            c, s = math.cos(a), math.sin(a)
            l = long * (1.0 + 0.18 * (k % 2))
            tube(f, [(c * 0.24, s * 0.22, -recul), (c * (0.3 + ecart * 0.55), s * (0.28 + ecart * 0.5), -recul - l * 0.45),
                     (c * (0.26 + ecart), s * (0.26 + ecart * 0.7), -recul - l)], [0.1, 0.12, 0.0],
                 ((ECUME, CLAIR) if rang == 0 else (CLAIR, VAGUE)), recul, cotes=4, souple=(0.0, 0.8), n=5)
    # La barbe.
    for x, l in ((-0.1, 0.34), (0.0, 0.5), (0.1, 0.34)):
        tube(f, [(x, -0.33, 0.8), (x * 1.6, -0.48, 0.66), (x * 2.2, -0.5, 0.72 - l)], [0.05, 0.05, 0.0], (ECUME, CLAIR), 0, cotes=4,
             souple=(0.0, 0.6), n=4)


def le_reste(f):
    # La crête : des flammes d'eau tout le long du dos.
    d = 0.85
    while d < 11.3:
        h = 0.14 + epaisseur(d) * 0.62
        y = epaisseur(d) * 0.86
        tube(f, [(0, y, -d + 0.13), (0, y + h * 0.62, -d - 0.04), (0, y + h, -d - 0.34)], [0.15, 0.1, 0.0], (CLAIR, ECUME), d,
             cotes=4, plat=(0.34, 1.0), souple=(0.0, 0.25), n=4)
        d += 0.36
    # Quatre petites pattes griffues.
    for d in (2.3, 6.6):
        for c in (-1.0, 1.0):
            tube(f, [(c * 0.26, -0.12, -d), (c * 0.62, -0.16, -d - 0.12), (c * 0.74, -0.3, -d + 0.2), (c * 0.76, -0.36, -d + 0.36)],
                 [0.15, 0.1, 0.075, 0.07, 0.0], (VAGUE, CLAIR), d, n=7)
            for e in (-0.6, 0.0, 0.6):
                tube(f, [(c * 0.75, -0.34, -d + 0.26), (c * 0.75 + e * 0.16, -0.34, -d + 0.42), (c * 0.75 + e * 0.26, -0.44, -d + 0.56)],
                     [0.05, 0.04, 0.0], (ECUME, ECUME), d, cotes=4, n=4)
    # Le bout de la queue : une touffe de mèches.
    for k in range(6):
        a = 2 * math.pi * k / 6 + 0.5
        c, s = math.cos(a), math.sin(a)
        tube(f, [(c * 0.03, s * 0.03, -11.5), (c * 0.24, s * 0.22, -11.85), (c * 0.2, s * 0.18, -12.5)], [0.06, 0.1, 0.0],
             (CLAIR, ECUME), 11.5, cotes=4, souple=(0.0, 0.8), n=5)


def normales(points, faces):
    """Une normale douce par LIEU (les sommets posés au même endroit partagent la même)."""
    p = np.array(points); f = np.array(faces)
    cles = {}
    lieu = np.array([cles.setdefault(tuple(np.round(q, 4)), len(cles)) for q in p])
    n = np.cross(p[f[:, 1]] - p[f[:, 0]], p[f[:, 2]] - p[f[:, 0]])
    somme = np.zeros((len(cles), 3))
    for k in range(3):
        np.add.at(somme, lieu[f[:, k]], n)
    longueur = np.linalg.norm(somme, axis=1, keepdims=True)
    return (somme / np.maximum(longueur, 1e-9))[lieu]


def construire_dragon():
    f = Forme()
    le_corps(f); la_tete(f); le_reste(f)
    # Les pièces sont tissées l'intérieur dehors : on retourne chaque triangle.
    faces = np.array(f.faces)[:, ::-1]
    p = np.array(f.points); n = normales(f.points, faces)
    nombre = len(p)
    couleurs = np.array(f.couleurs)
    uv, uv2 = np.array(f.uv, float), np.array(f.uv2, float)
    # La 2e peau : plus grosse, retournée, marine (UV.y = 2 : ni lumière, ni dessin dessus).
    peau_uv = np.stack([np.zeros(nombre), np.full(nombre, 2.0)], 1)
    return {"points": np.vstack([p, p + n * CONTOUR]), "normales": np.vstack([n, n]), "uv": np.vstack([uv, peau_uv]),
            "uv2": np.vstack([uv2, uv2]), "couleurs": np.vstack([couleurs, np.tile(MARINE, (nombre, 1))]),
            "faces": np.vstack([faces, faces[:, ::-1] + nombre])}


def construire_ruban():
    segments, cotes = 144, 8
    points, uv, faces = [], [], []
    for i in range(segments + 1):
        for k in range(cotes + 1):
            a = 2 * math.pi * k / cotes
            points.append((math.cos(a), math.sin(a), i / segments)); uv.append((i / segments, k / cotes))
    for i in range(segments):
        for k in range(cotes):
            a = i * (cotes + 1) + k; b = a + cotes + 1
            faces += [(a, a + 1, b + 1), (a, b + 1, b)]
    p = np.array(points); n = p * (1, 1, 0)
    return {"points": p, "normales": n, "uv": np.array(uv), "uv2": np.zeros((len(p), 2)),
            "couleurs": np.ones((len(p), 3)), "faces": np.array(faces)}


def ecrire_glb(formes, chemin):
    octets = bytearray(); vues, acces, maillages, noeuds = [], [], [], []

    def ajouter(tableau, code, sorte, cible, bornes=False):
        while len(octets) % 4:
            octets.append(0)
        donnees = np.asarray(tableau).astype(code).tobytes()
        vues.append({"buffer": 0, "byteOffset": len(octets), "byteLength": len(donnees), "target": cible})
        octets.extend(donnees)
        a = {"bufferView": len(vues) - 1, "componentType": {"<f4": 5126, "<u4": 5125}[code], "count": len(tableau), "type": sorte}
        if bornes:
            a["min"] = [float(x) for x in np.min(tableau, 0)]; a["max"] = [float(x) for x in np.max(tableau, 0)]
        acces.append(a)
        return len(acces) - 1

    for nom, m in formes.items():
        sommets = {"POSITION": ajouter(m["points"].astype("<f4"), "<f4", "VEC3", 34962, True),
                   "NORMAL": ajouter(m["normales"], "<f4", "VEC3", 34962), "TEXCOORD_0": ajouter(m["uv"], "<f4", "VEC2", 34962),
                   "TEXCOORD_1": ajouter(m["uv2"], "<f4", "VEC2", 34962), "COLOR_0": ajouter(m["couleurs"], "<f4", "VEC3", 34962)}
        indices = ajouter(m["faces"].reshape(-1), "<u4", "SCALAR", 34963)
        maillages.append({"name": nom, "primitives": [{"attributes": sommets, "indices": indices}]})
        noeuds.append({"name": nom, "mesh": len(maillages) - 1})
    while len(octets) % 4:
        octets.append(0)
    texte = json.dumps({"asset": {"version": "2.0", "generator": "construire_typhon.py"}, "scene": 0,
                        "scenes": [{"nodes": list(range(len(noeuds)))}], "nodes": noeuds, "meshes": maillages, "accessors": acces,
                        "bufferViews": vues, "buffers": [{"byteLength": len(octets)}]}, separators=(",", ":")).encode()
    texte += b" " * (-len(texte) % 4)
    with open(chemin, "wb") as sortie:
        sortie.write(struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(texte) + 8 + len(octets)))
        sortie.write(struct.pack("<II", len(texte), 0x4E4F534A) + texte + struct.pack("<II", len(octets), 0x004E4942) + octets)


if __name__ == "__main__":
    projet = sys.argv[1] if len(sys.argv) > 1 else "."
    formes = {"Ruban": construire_ruban(), "Dragon": construire_dragon()}
    ecrire_glb(formes, os.path.join(projet, "modeles", "effets", "typhon_eau.glb"))
    for nom, m in formes.items():
        print(nom, len(m["points"]), "sommets,", len(m["faces"]), "triangles")
