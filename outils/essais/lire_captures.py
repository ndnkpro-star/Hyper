# Retrouve les captures d'écran et les mesures écrites dans le journal du banc d'essai de l'image
# (systemes/verification/essai_images.gd). Usage : lire_captures.py <journal> <dossier de sortie>
import base64, os, re, sys

journal, dossier = sys.argv[1], sys.argv[2]
os.makedirs(dossier, exist_ok=True)
nom, morceaux = None, []
for ligne in open(journal, encoding='utf-8', errors='replace'):
    # GitHub met la date devant chaque ligne.
    texte = re.sub(r'^\S+Z ', '', ligne.rstrip('\n'))
    if texte.startswith('MESURE') or texte.startswith('ESSAI') or 'ERROR' in texte:
        print(texte[:300])
    elif texte.startswith('CAPTURE_DEBUT '):
        nom, morceaux = texte[14:].strip(), []
    elif texte.startswith('CAPTURE_LIGNE ') and nom:
        morceaux.append(texte[14:].strip())
    elif texte.startswith('CAPTURE_FIN') and nom:
        propre = re.sub(r'[^0-9A-Za-zÀ-ÿ_-]', '_', nom)
        with open(os.path.join(dossier, propre + '.jpg'), 'wb') as f:
            f.write(base64.b64decode(''.join(morceaux)))
        nom = None
print(len(os.listdir(dossier)), 'captures dans', dossier)
