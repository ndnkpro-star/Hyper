#!/usr/bin/env python3
"""Dessine les images des grands décors (étapes 447 à 451), dans modeles/decors/images/ :

- bruit.png (128 x 128, se répète sans raccord) : rouge = grandes taches douces, vert = un réseau
  de fissures (les bords des cases d'un pavage au hasard), bleu = d'autres taches douces.
  Sert à l'eau, à la mer de lave, à la banquise, à la brume, à l'aurore et à la neige ;
- vitrail_a/b/c.png (128 x 256) : les vitraux PROVISOIRES de la Crypte (calice, lune, rose), en
  attendant ceux de l'atelier 3D (mêmes noms : il suffira de les remplacer) ;
- fresque_a/b.png (256 x 192) : les fresques PROVISOIRES des Ruines.

Usage : python3 outils/decor/dessiner_images.py <dossier du projet>   (il faut numpy et Pillow)
"""
import math
import random
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

PLOMB = (18, 14, 24, 255)


def taches(taille, cases, hasard):
    """Des taches douces qui se répètent : des valeurs au hasard sur une grille, adoucies."""
    total = np.zeros((taille, taille))
    poids = 1.0
    somme = 0.0
    n = cases
    for _ in range(3):
        grille = hasard.random((n, n))
        axe = np.arange(taille) * n / taille
        i = axe.astype(int)
        f = axe - i
        f = f * f * (3 - 2 * f)
        a = grille[np.ix_(i % n, i % n)]
        b = grille[np.ix_(i % n, (i + 1) % n)]
        c = grille[np.ix_((i + 1) % n, i % n)]
        d = grille[np.ix_((i + 1) % n, (i + 1) % n)]
        fx, fy = f[None, :], f[:, None]
        total += poids * ((a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy)
        somme += poids
        poids *= 0.5
        n *= 2
    total /= somme
    bas, haut = np.percentile(total, [1, 99])
    return np.clip((total - bas) / (haut - bas), 0, 1)


def fissures(taille, cases, hasard):
    """1 sur les bords des cases (loin du milieu), 0 au milieu des cases."""
    points = (np.stack(np.meshgrid(np.arange(cases), np.arange(cases)), -1).reshape(-1, 2)
              + 0.15 + 0.7 * hasard.random((cases * cases, 2))) * taille / cases
    y, x = np.mgrid[0:taille, 0:taille]
    distances = []
    for px, py in points:
        dx = np.abs(x - px)
        dy = np.abs(y - py)
        dx = np.minimum(dx, taille - dx)
        dy = np.minimum(dy, taille - dy)
        distances.append(np.hypot(dx, dy))
    tri = np.sort(np.array(distances), axis=0)
    ecart = (tri[1] - tri[0]) / (taille / cases)
    return np.clip(1.0 - ecart / 0.55, 0, 1)


def bruit(dossier):
    hasard = np.random.default_rng(447)
    couches = [taches(128, 4, hasard), fissures(128, 7, hasard), taches(128, 3, hasard)]
    image = np.stack([(c * 255).astype(np.uint8) for c in couches], -1)
    Image.fromarray(image, "RGB").save(dossier / "bruit.png", optimize=True)


def ogive(largeur, hauteur, marge):
    """Le contour d'une fenêtre en ogive (deux arcs qui se rejoignent en pointe)."""
    g, d = marge, largeur - marge
    epaule = hauteur * 0.42
    points = [(g, hauteur - marge), (g, epaule)]
    rayon = d - g
    for i in range(1, 13):
        angle = math.radians(60 * i / 12)
        points.append((d - rayon * math.cos(angle), epaule - rayon * math.sin(angle) * 0.98))
    for i in range(11, -1, -1):
        angle = math.radians(60 * i / 12)
        points.append((g + rayon * math.cos(angle), epaule - rayon * math.sin(angle) * 0.98))
    points.append((d, hauteur - marge))
    return points


def vitrail(dossier, nom, fonds, motif, graine):
    """Un fond de morceaux de verre, le motif par-dessus, les plombs presque noirs entre eux."""
    e = 4
    largeur, hauteur = 128 * e, 256 * e
    hasard = random.Random(graine)
    image = Image.new("RGBA", (largeur, hauteur), PLOMB)
    dessin = ImageDraw.Draw(image)
    lignes, colonnes = 9, 4
    grille = [[(largeur * (c + (0 if c in (0, colonnes) else hasard.uniform(-0.22, 0.22))) / colonnes,
                hauteur * (l + (0 if l in (0, lignes) else hasard.uniform(-0.22, 0.22))) / lignes)
               for c in range(colonnes + 1)] for l in range(lignes + 1)]
    for l in range(lignes):
        for c in range(colonnes):
            coins = [grille[l][c], grille[l][c + 1], grille[l + 1][c + 1], grille[l + 1][c]]
            morceaux = [coins[:3], [coins[0], coins[2], coins[3]]] if hasard.random() < 0.5 else [coins]
            for morceau in morceaux:
                teinte = hasard.choice(fonds)
                clair = hasard.uniform(0.82, 1.12)
                dessin.polygon(morceau, fill=tuple(min(255, int(v * clair)) for v in teinte) + (255,))
                dessin.line(morceau + [morceau[0]], fill=PLOMB, width=5 * e // 2)
    motif(dessin, e)
    masque = Image.new("L", (largeur, hauteur), 0)
    crayon = ImageDraw.Draw(masque)
    crayon.polygon(ogive(largeur, hauteur, 3 * e), fill=255)
    noir = Image.new("RGBA", (largeur, hauteur), PLOMB[:3] + (0,))
    noir.paste(image, (0, 0), masque)
    bord = ImageDraw.Draw(noir)
    contour = ogive(largeur, hauteur, 5 * e)
    bord.line(contour + [contour[0]], fill=PLOMB, width=6 * e)
    noir.resize((128, 256), Image.LANCZOS).save(dossier / f"{nom}.png", optimize=True)


def morceau(dessin, points, couleur, e, epais=5):
    points = [(x * e, y * e) for x, y in points]
    dessin.polygon(points, fill=couleur + (255,))
    dessin.line(points + [points[0], points[1]], fill=PLOMB, width=epais * e // 2, joint="curve")


def cercle(cx, cy, r, n=20, depart=0.0):
    return [(cx + r * math.cos(depart + math.tau * i / n), cy + r * math.sin(depart + math.tau * i / n))
            for i in range(n)]


def motif_calice(dessin, e):
    for i in range(12):
        a, b = math.tau * i / 12, math.tau * (i + 0.5) / 12
        morceau(dessin, [(64 + 16 * math.cos(a), 92 + 16 * math.sin(a)),
                         (64 + 44 * math.cos((a + b) / 2), 92 + 44 * math.sin((a + b) / 2)),
                         (64 + 16 * math.cos(b), 92 + 16 * math.sin(b))], (255, 214, 92), e, 3)
    morceau(dessin, cercle(64, 92, 15), (255, 244, 190), e)
    morceau(dessin, [(36, 120), (92, 120), (86, 150), (72, 164), (56, 164), (42, 150)], (232, 168, 40), e)
    morceau(dessin, [(42, 124), (86, 124), (82, 136), (46, 136)], (214, 34, 52), e)
    morceau(dessin, [(59, 164), (69, 164), (69, 190), (59, 190)], (210, 142, 30), e)
    morceau(dessin, [(44, 204), (84, 204), (72, 190), (56, 190)], (232, 168, 40), e)


def motif_lune(dessin, e):
    morceau(dessin, cercle(64, 104, 38, 28), (34, 48, 128), e)
    croissant = [(64 + 32 * math.cos(math.radians(a)), 104 + 32 * math.sin(math.radians(a)))
                 for a in range(50, 311, 13)]
    croissant += [(78 + 25 * math.cos(math.radians(a)), 104 + 25 * math.sin(math.radians(a)))
                  for a in range(290, 69, -13)]
    morceau(dessin, croissant, (244, 240, 208), e)
    for x, y, r in ((36, 168, 9), (92, 172, 11), (64, 200, 13), (64, 44, 9)):
        etoile = []
        for i in range(8):
            rayon = r if i % 2 == 0 else r * 0.4
            etoile.append((x + rayon * math.sin(math.tau * i / 8), y - rayon * math.cos(math.tau * i / 8)))
        morceau(dessin, etoile, (255, 226, 120), e, 3)


def motif_rose(dessin, e):
    morceau(dessin, [(60, 130), (68, 130), (70, 216), (58, 216)], (44, 150, 72), e)
    morceau(dessin, [(68, 176), (92, 156), (98, 172), (84, 186), (70, 188)], (62, 178, 84), e)
    morceau(dessin, [(60, 196), (34, 176), (28, 192), (44, 206), (58, 208)], (62, 178, 84), e)
    for anneau, (rayon, taille, nombre, teinte) in enumerate(
            ((30, 17, 6, (190, 22, 58)), (17, 13, 5, (226, 44, 78)))):
        for i in range(nombre):
            a = math.tau * i / nombre + anneau * 0.5
            morceau(dessin, cercle(64 + rayon * math.cos(a), 100 + rayon * math.sin(a), taille, 12), teinte, e)
    morceau(dessin, cercle(64, 100, 10, 12), (255, 126, 140), e)


def vieillir(image, graine):
    """La peinture s'est écaillée : des trous et des bords mangés (transparents)."""
    hasard = np.random.default_rng(graine)
    h, l = image.size[1], image.size[0]
    usure = np.kron(taches(64, 5, hasard), np.ones((4, 4)))[:h, :l]
    y, x = np.mgrid[0:h, 0:l]
    bord = np.minimum(np.minimum(x, l - 1 - x), np.minimum(y, h - 1 - y)) / 26.0
    garde = np.clip(bord, 0, 1) * 0.75 + 0.42 - usure * 0.55
    points = np.array(image.convert("RGBA")).astype(float)
    points[..., :3] = points[..., :3] * 0.86 + 24
    points[..., 3] = np.where(garde > 0.32, 255, 0)
    return Image.fromarray(points.astype(np.uint8), "RGBA")


def fresques(dossier):
    ocre, rouge, bleu, creme, brun = ((206, 158, 84), (164, 66, 44), (62, 96, 132), (236, 218, 174),
                                      (92, 58, 40))
    # Un héros face à un monstre.
    image = Image.new("RGB", (256, 192), creme)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 160, 256, 192), fill=ocre)
    for i in range(0, 256, 32):
        d.polygon([(i, 0), (i + 16, 18), (i + 32, 0)], fill=rouge)
        d.polygon([(i, 192), (i + 16, 176), (i + 32, 192)], fill=bleu)
    d.polygon([(52, 160), (60, 112), (76, 112), (88, 160)], fill=bleu)
    d.ellipse((56, 84, 80, 110), fill=brun)
    d.polygon([(76, 118), (118, 84), (122, 90), (80, 126)], fill=rouge)
    d.ellipse((40, 112, 66, 144), fill=ocre, outline=brun, width=4)
    d.polygon([(148, 160), (140, 104), (168, 66), (212, 62), (236, 104), (232, 160)], fill=brun)
    d.polygon([(168, 66), (156, 30), (184, 60)], fill=rouge)
    d.polygon([(206, 62), (226, 28), (218, 70)], fill=rouge)
    d.ellipse((160, 84, 176, 100), fill=creme)
    d.polygon([(142, 116), (176, 108), (176, 128), (146, 132)], fill=creme)
    for i in range(4):
        d.polygon([(144 + i * 8, 116), (148 + i * 8, 128), (152 + i * 8, 114)], fill=rouge)
    vieillir(image, 1).save(dossier / "fresque_a.png", optimize=True)
    # Un soleil et des vagues.
    image = Image.new("RGB", (256, 192), creme)
    d = ImageDraw.Draw(image)
    for i in range(16):
        a, b = math.tau * i / 16, math.tau * (i + 0.6) / 16
        d.polygon([(128 + 34 * math.cos(a), 78 + 34 * math.sin(a)),
                   (128 + 66 * math.cos((a + b) / 2), 78 + 66 * math.sin((a + b) / 2)),
                   (128 + 34 * math.cos(b), 78 + 34 * math.sin(b))], fill=rouge if i % 2 else ocre)
    d.ellipse((98, 48, 158, 108), fill=ocre, outline=brun, width=5)
    d.ellipse((114, 68, 122, 78), fill=brun)
    d.ellipse((134, 68, 142, 78), fill=brun)
    d.arc((112, 74, 144, 96), 20, 160, fill=brun, width=4)
    for rang, teinte in enumerate((bleu, (92, 132, 158), bleu)):
        y = 134 + rang * 20
        for i in range(-1, 6):
            x = i * 52 + rang * 26
            d.pieslice((x, y, x + 52, y + 44), 180, 360, fill=teinte)
        d.rectangle((0, y + 20, 256, 199), fill=teinte)
    vieillir(image, 2).save(dossier / "fresque_b.png", optimize=True)


def main():
    dossier = Path(sys.argv[1]) / "modeles/decors/images"
    dossier.mkdir(parents=True, exist_ok=True)
    bruit(dossier)
    vitrail(dossier, "vitrail_a", [(40, 70, 190), (58, 104, 214), (96, 44, 168)], motif_calice, 1)
    vitrail(dossier, "vitrail_b", [(96, 44, 168), (140, 60, 190), (40, 122, 168)], motif_lune, 2)
    vitrail(dossier, "vitrail_c", [(28, 132, 128), (40, 96, 190), (214, 158, 48)], motif_rose, 3)
    fresques(dossier)
    print("dessiné :", ", ".join(sorted(f.name for f in dossier.glob("*.png"))))


if __name__ == "__main__":
    main()
