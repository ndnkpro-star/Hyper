# preparer_page.py — prépare la page du jeu avant sa publication (étape 543), lancé par GitHub.
#   python3 preparer_page.py <dossier de la version web> <version (numéro du commit)>
# 1. Les gros fichiers du jeu prennent un nom qui dépend de leur contenu (« jeu-3f9a1c.pck ») : un
#    navigateur ne peut plus ressortir une vieille copie à la place du nouveau fichier, et un
#    fichier qui n'a pas changé (le moteur) n'est pas téléchargé une 2e fois.
# 2. Le gardien (gardien.html) est ajouté en haut de la page : il vérifie la version et remplace le
#    message « WebGL context lost ».
# 3. version.txt donne le numéro de la dernière version.
import hashlib, json, os, re, sys

dossier, version = sys.argv[1], sys.argv[2]
ici = os.path.dirname(os.path.abspath(__file__))
if not re.fullmatch(r'[0-9a-f]{7,40}', version):
    sys.exit('Version inattendue : ' + version)
version = version[:10]


def chemin(nom):
    return os.path.join(dossier, nom)


def empreinte(*noms):
    h = hashlib.sha256()
    for nom in noms:
        with open(chemin(nom), 'rb') as f:
            h.update(f.read())
    return h.hexdigest()[:10]


page = open(chemin('index.html'), encoding='utf-8').read()
trouve = re.search(r'const GODOT_CONFIG = (\{.*?\});', page)
if trouve is None:
    sys.exit('GODOT_CONFIG introuvable : la page de Godot a changé.')
config = json.loads(trouve.group(1))
if config.get('executable') != 'index' or page.count('<script src="index.js"></script>') != 1:
    sys.exit('La page de Godot a changé (nom du moteur).')

# Les noms neufs : le jeu (.pck) et le moteur (.js, .wasm et ses petits fichiers).
moteur = 'moteur-' + empreinte('index.js', 'index.wasm')
jeu = 'jeu-' + empreinte('index.pck') + '.pck'
renommes = {'index.pck': jeu}
for nom in sorted(os.listdir(dossier)):
    if nom.startswith('index.') and nom.endswith(('.js', '.wasm')):
        renommes[nom] = moteur + nom[len('index'):]
for ancien, nouveau in renommes.items():
    os.rename(chemin(ancien), chemin(nouveau))
config['executable'] = moteur
config['mainPack'] = jeu
config['fileSizes'] = {
    renommes.get(nom, nom): taille for nom, taille in config.get('fileSizes', {}).items()
}
page = page.replace(trouve.group(1), json.dumps(config), 1)
page = page.replace('<script src="index.js"></script>', '<script src="%s.js"></script>' % moteur)

# Le gardien, juste après <head> et l'encodage des lettres : avant tout le reste.
gardien = open(os.path.join(ici, 'gardien.html'), encoding='utf-8').read()
gardien = gardien.replace('@VERSION@', version)
repere = re.search(r'<meta charset="utf-8">', page, re.I)
if repere is None:
    sys.exit('<meta charset> introuvable : la page de Godot a changé.')
page = page[:repere.end()] + '\n' + gardien + page[repere.end():]
with open(chemin('index.html'), 'w', encoding='utf-8') as f:
    f.write(page)

with open(chemin('version.txt'), 'w') as f:
    f.write(version + '\n')
# Une très vieille page (d'avant le gardien) cherche encore « index.js » : il l'envoie sur la neuve.
with open(chemin('index.js'), 'w') as f:
    f.write('window.location.replace(window.location.pathname + "?v=%s");\n' % version)
print('Page prête : version', version, ';', ', '.join('%s -> %s' % r for r in renommes.items()))
