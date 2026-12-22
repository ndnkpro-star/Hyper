"""Range les photos du photographe dans interface/chargement/ (étape 459).

Usage : python3 outils/essais/ranger_images.py <dossier des captures>
Le dossier vient de lire_captures.py : il contient <scene>_debout.jpg et <scene>_couche.jpg.
Chaque image est recopiée avec son fichier .import, écrit comme Godot le ferait (compression avec
perte : l'image pèse peu dans la version web). Un .import qui existe déjà garde son uid.
"""

import hashlib
import re
import secrets
import shutil
import sys
from pathlib import Path

PROJET = Path(__file__).resolve().parents[2]
CIBLE = "interface/chargement"
CHIFFRES = "abcdefghijklmnopqrstuvwxy012345678"

MODELE = """[remap]

importer="texture"
type="CompressedTexture2D"
uid="{uid}"
path="{sortie}"
metadata={{
"vram_texture": false
}}

[deps]

source_file="{source}"
dest_files=["{sortie}"]

[params]

compress/mode=1
compress/high_quality=false
compress/lossy_quality=0.8
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=false
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
"""


def nouvel_uid() -> str:
    nombre = secrets.randbits(63)
    texte = ""
    while nombre > 0:
        texte = CHIFFRES[nombre % 34] + texte
        nombre //= 34
    return "uid://" + texte


def ranger(photo: Path) -> None:
    dossier = PROJET / CIBLE
    dossier.mkdir(exist_ok=True)
    shutil.copyfile(photo, dossier / photo.name)
    source = f"res://{CIBLE}/{photo.name}"
    empreinte = hashlib.md5(source.encode()).hexdigest()
    sortie = f"res://.godot/imported/{photo.name}-{empreinte}.ctex"
    fiche = dossier / (photo.name + ".import")
    ancien = re.search(r'uid="(uid://\w+)"', fiche.read_text()) if fiche.exists() else None
    uid = ancien.group(1) if ancien else nouvel_uid()
    fiche.write_text(MODELE.format(uid=uid, sortie=sortie, source=source))


photos = sorted(Path(sys.argv[1]).glob("*_debout.jpg")) + sorted(Path(sys.argv[1]).glob("*_couche.jpg"))
for image in photos:
    ranger(image)
print(f"{len(photos)} images rangées dans {CIBLE}")
