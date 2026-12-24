#!/usr/bin/env python3
"""Réduit un peu les dessins de la police des emojis (étape 544).

Godot range les lettres d'une police dans des images carrées de 256 points de côté. Un emoji de
Noto Color Emoji fait 136 x 128 points : il n'en tient qu'UN par image (deux feraient 280 points).
Chaque emoji prenait donc une image entière, et cela pour chaque taille d'écriture du jeu : 25 Mo
de mémoire graphique. Réduits à 116 x 109 points, il en tient quatre : 4 fois moins de mémoire,
pour une différence qu'on ne voit pas.

    python3 outils/polices/alleger_emojis.py interface/polices/emoji.ttf

À relancer après avoir refait la police (voir interface/polices/LISEZMOI.md). Si elle est déjà
réduite, l'outil ne fait rien. Il demande « fonttools » et « pillow ».
"""
import io
import sys

from fontTools.ttLib import TTFont
from PIL import Image

LARGEUR_VOULUE = 116


def principal(chemin):
    police = TTFont(chemin)
    dessins = police["CBDT"].strikeData[0]
    taille = police["CBLC"].strikes[0].bitmapSizeTable
    largeur = max(dessin.metrics.width for dessin in dessins.values())
    if largeur <= LARGEUR_VOULUE:
        print("Déjà réduite (%d points de large)." % largeur)
        return
    # La taille annoncée par la police doit rester entière : on part d'elle.
    nouvelle = round(taille.ppemY * LARGEUR_VOULUE / largeur)
    part = nouvelle / taille.ppemY
    for dessin in dessins.values():
        mesures = dessin.metrics
        image = Image.open(io.BytesIO(dessin.imageData)).convert("RGBA")
        mesures.width = round(mesures.width * part)
        mesures.height = round(mesures.height * part)
        # Couleurs multipliées par la transparence pendant la réduction : pas de liseré sombre.
        image = image.convert("RGBa").resize((mesures.width, mesures.height), Image.LANCZOS)
        sortie = io.BytesIO()
        # Toutes les couleurs : réduits à 256, les dégradés faisaient des taches (essayé).
        image.convert("RGBA").save(sortie, "PNG", optimize=True)
        dessin.imageData = sortie.getvalue()
        mesures.BearingX = round(mesures.BearingX * part)
        mesures.BearingY = round(mesures.BearingY * part)
        mesures.Advance = round(mesures.Advance * part)
    taille.ppemX = taille.ppemY = nouvelle
    for ligne in (taille.hori, taille.vert):
        ligne.ascender = round(ligne.ascender * part)
        ligne.descender = round(ligne.descender * part)
        ligne.widthMax = round(ligne.widthMax * part)
    police.save(chemin)
    print("%d emojis réduits : %d points de large, taille %d." % (
        len(dessins), max(d.metrics.width for d in dessins.values()), nouvelle))


if __name__ == "__main__":
    principal(sys.argv[1])
