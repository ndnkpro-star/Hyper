# lire_heaptrack.py — range par famille ce que heaptrack a compté (étape 631).
#   python3 lire_heaptrack.py <piles.txt>
# Chaque ligne du fichier (« heaptrack_print -F piles.txt --flamegraph-cost-type peak ») est une suite
# d'appels de fonctions, puis le nombre d'octets gardés au moment où la mémoire était la plus pleine.
import re, sys
from collections import Counter

FAMILLES = [
    ('brouillons des scripts (parser, analyseur)', r'GDScriptParser|GDScriptAnalyzer|GDScriptTokenizer'),
    ('scripts compilés', r'GDScriptCompiler|GDScriptFunction|GDScriptByteCode|GDScript::'),
    ('physique (Jolt)', r'Jolt|JPH::'),
    ('animations', r'Animation'),
    ('formes 3D', r'ArrayMesh|MeshStorage|mesh_|Mesh::|SurfaceTool|MultiMesh'),
    ('images', r'Image|Texture|texture_'),
    ('polices et textes', r'TextServer|Font|FT_|hb_|icu'),
    ('navigation', r'Nav|Recast|Detour|rc[A-Z]'),
    ('shaders', r'Shader'),
    ('scènes (SceneState)', r'SceneState|PackedScene'),
    ('ressources (.tres, .res)', r'ResourceLoader'),
    ('classes de Godot (au lancement)', r'ClassDB|register_|initialize_|setup'),
]
total, familles, fonctions = 0, Counter(), {}
for ligne in open(sys.argv[1], errors='replace'):
    pile, _, cout = ligne.rstrip('\n').rpartition(' ')
    if not cout.isdigit():
        continue
    cout = int(cout)
    total += cout
    noms = [re.sub(r'<.*|\(.*', '', n) for n in pile.split(';')]
    # La famille de la fonction la plus proche de la demande de mémoire : lire un script fait aussi
    # charger les modèles qu'il cite, et ce ne sont pas des brouillons.
    famille = 'autre'
    for nom_fonction in reversed(noms):
        trouvee = next((nom for nom, motif in FAMILLES if re.search(motif, nom_fonction)), None)
        if trouvee:
            famille = trouvee
            break
    familles[famille] += cout
    fonctions.setdefault(famille, Counter()).update({' > '.join(noms[-6:])[:230]: cout})
print('TAS total %.1f Mo' % (total / 1048576))
for famille, cout in familles.most_common():
    print('TAS %7.1f Mo  %s' % (cout / 1048576, famille))
    for nom, c in fonctions[famille].most_common(5):
        if c > 400000:
            print('TAS          %6.1f  %s' % (c / 1048576, nom))
