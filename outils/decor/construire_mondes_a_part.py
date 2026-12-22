# construire_mondes_a_part.py
# Les couleurs des deux mondes à part (étapes 460 et 464) : l'Horlogerie et le Cirque des
# cauchemars. Les mêmes pièces du kit du donjon, repeintes : chaque case de la palette d'origine
# (8 colonnes x 4 lignes) reçoit un dégradé entre une couleur sombre et une claire.
# Usage : python construire_mondes_a_part.py <projet>
import hashlib
import random
import re
import sys

import numpy as np
from PIL import Image

PROJET = sys.argv[1]
DOSSIER = 'modeles/kaykit/donjon/'
COL, LIG = 64, 128

MONDES = {
    'horlogerie': {
        (0, 0): ((0.20, 0.12, 0.09), (0.40, 0.25, 0.16)),   # haut des murs : bronze sombre
        (1, 0): ((0.36, 0.20, 0.13), (0.72, 0.44, 0.27)),   # pierre des murs : cuivre
        (5, 0): ((0.21, 0.26, 0.29), (0.42, 0.48, 0.50)),   # dalles du sol : acier bleuté
        (6, 0): ((0.24, 0.20, 0.17), (0.42, 0.36, 0.29)),   # terre : limaille
        (2, 0): ((0.28, 0.12, 0.08), (0.52, 0.27, 0.17)),   # bois : acajou
        (4, 0): ((0.24, 0.10, 0.07), (0.46, 0.23, 0.15)),
        (7, 0): ((0.22, 0.13, 0.10), (0.40, 0.26, 0.19)),
    },
    'cirque': {
        (0, 0): ((0.15, 0.06, 0.12), (0.32, 0.14, 0.22)),   # haut des murs : pourpre sombre
        (1, 0): ((0.36, 0.07, 0.12), (0.72, 0.17, 0.20)),   # murs : toile cramoisie
        (5, 0): ((0.20, 0.155, 0.21), (0.43, 0.35, 0.41)),   # sol : planches prune, un peu grises
        (6, 0): ((0.36, 0.25, 0.19), (0.62, 0.46, 0.31)),   # terre : sciure de la piste
        (2, 0): ((0.38, 0.22, 0.10), (0.74, 0.51, 0.22)),   # bois : doré
        (4, 0): ((0.30, 0.10, 0.14), (0.56, 0.20, 0.22)),   # bois peint en rouge
        (7, 0): ((0.24, 0.17, 0.27), (0.44, 0.33, 0.44)),
    },
}


def repeindre(image, cases):
    """Le dégradé de chaque case suit les reliefs de la case d'origine (sa luminosité)."""
    peinte = image.copy()
    for (c, l), (sombre, clair) in cases.items():
        zone = image[l * LIG:(l + 1) * LIG, c * COL:(c + 1) * COL]
        lum = zone @ np.array([0.299, 0.587, 0.114])
        t = (lum - lum.min()) / max(lum.max() - lum.min(), 1e-6)
        s, cl = np.array(sombre), np.array(clair)
        peinte[l * LIG:(l + 1) * LIG, c * COL:(c + 1) * COL] = s + (cl - s) * t[..., None]
    return peinte


def uid():
    """Un identifiant au format de Godot (base 34 : a-y puis 0-8)."""
    nombre, texte = random.getrandbits(63), ''
    while nombre:
        texte = 'abcdefghijklmnopqrstuvwxy012345678'[nombre % 34] + texte
        nombre //= 34
    return 'uid://' + texte


def ecrire_import(nom):
    """Le .import de l'image, copié sur celui d'une palette qui marche déjà."""
    modele = open(f'{PROJET}/{DOSSIER}palette_volcan.png.import').read()
    chemin = f'res://{DOSSIER}{nom}'
    texte = modele.replace('palette_volcan.png', nom)
    texte = re.sub(r'-[0-9a-f]{32}', '-' + hashlib.md5(chemin.encode()).hexdigest(), texte)
    cible = f'{PROJET}/{DOSSIER}{nom}.import'
    try:
        garde = re.search(r'uid="([^"]+)"', open(cible).read()).group(1)
    except FileNotFoundError:
        garde = uid()
    open(cible, 'w').write(re.sub(r'uid="[^"]+"', f'uid="{garde}"', texte))


origine = Image.open(f'{PROJET}/{DOSSIER}palette_donjon.png').convert('RGB')
origine = np.asarray(origine).astype(float) / 255.0
for monde, cases in MONDES.items():
    image = (np.clip(repeindre(origine, cases), 0, 1) * 255).round().astype(np.uint8)
    Image.fromarray(image).save(f'{PROJET}/{DOSSIER}palette_{monde}.png', optimize=True)
    ecrire_import(f'palette_{monde}.png')
