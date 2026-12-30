"""Vérifie le projet Hyper avant chaque envoi :  python3 outils/claude/verif.py
gdlint de tous les .gd (seulement ceux qui ont changé), puis les .tres / .tscn (fichiers et UID cités,
propriétés), les emojis de l'interface, et les consignes de Claude (CLAUDE.md court, dossiers des fiches).
La 1re fois, il installe gdlint à part (~/.cache/hyper-outils), hors du projet."""
import pathlib, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
R = pathlib.Path(__file__).resolve().parents[2]
CACHE = pathlib.Path.home() / '.cache/hyper-outils'; V = CACHE / 'venv/bin'
if not (V / 'gdlint').exists():
    subprocess.run([sys.executable, '-m', 'venv', str(CACHE / 'venv')], check=True)
    subprocess.run([str(V / 'pip'), 'install', '-q', 'gdtoolkit', 'fonttools'], check=True)
gds = sorted(str(p) for p in R.rglob('*.gd'))
import hashlib, json
C = CACHE / 'gdlint_vus.json'   # empreintes des fichiers déjà vérifiés, sans défaut
vus_ok = set(json.loads(C.read_text())) if C.exists() else set()
emp = {g: hashlib.sha1((g + open(g).read()).encode()).hexdigest() for g in gds}
a_voir = [g for g in gds if emp[g] not in vus_ok]
# Défauts connus depuis longtemps (laissés tels quels).
CONNUS = ('max-returns', 'max-public-methods')
ko = 0; mauvais = set()
def lance(liste):
    if not liste: return ''
    r = subprocess.run([str(V / 'gdlint'), *liste], capture_output=True, text=True, cwd=R)
    return r.stdout + r.stderr
with ThreadPoolExecutor(4) as ex:
    for s in ex.map(lance, [a_voir[i::4] for i in range(4)]):
        for l in s.split('\n'):
            if 'Error' in l or 'rror' in l and 'problem' not in l:
                if any(c in l for c in CONNUS): continue
                ko += 1; print('KO', l); mauvais.add(l.split(':')[0])
        if 'Traceback' in s or 'Unexpected' in s: ko += 1; print('KO', s[-1500:]); mauvais |= set(a_voir)
C.write_text(json.dumps(sorted(vus_ok | {emp[g] for g in a_voir if g not in mauvais})))
uids = {}
for p in R.rglob('*.uid'):
    uids[str(p)[:-4].replace(str(R) + '/', 'res://')] = p.read_text().strip()
textes = {p: p.read_text() for e in ('*.tres', '*.tscn') for p in R.rglob(e)}
for p, t in textes.items():
    m = re.match(r'\[gd_(?:resource|scene)[^\]]*uid="([^"]+)"', t)
    if m: uids['res://' + str(p.relative_to(R))] = m.group(1)
for p in R.rglob('*.import'):
    m = re.search(r'^uid="([^"]+)"', p.read_text(), re.M)
    if m: uids[str(p)[:-7].replace(str(R) + '/', 'res://')] = m.group(1)
import functools
sources = {g: open(g).read() for g in gds}
classes = {}
for g, s in sources.items():
    m = re.search(r'^class_name (\w+)', s, re.M)
    if m: classes[m.group(1)] = pathlib.Path(g)
@functools.lru_cache(None)
def variables(f):
    s = sources[str(f)]; v = set(re.findall(r'^[^\t\n#]*\bvar (\w+)', s, re.M))
    e = re.search(r'^extends (\w+)', s, re.M)
    return v | (variables(classes[e.group(1)]) if e and e.group(1) in classes else set())
vus = {}
for c, u in uids.items():
    if u in vus: ko += 1; print('KO uid en double', u, c, vus[u])
    vus[u] = c
for g in gds:
    if not pathlib.Path(g + '.uid').exists(): ko += 1; print('KO sans .uid', g)
for p, t in textes.items():
    ext, sub, noeuds = {}, set(), set()
    for ligne in t.split('\n'):
        for genre, i in re.findall(r'(Ext|Sub)Resource\("([^"]+)"\)', ligne):
            if i not in (ext if genre == 'Ext' else sub): ko += 1; print('KO', p, genre, i)
        if ligne.startswith('[ext_resource'):
            a = dict(re.findall(r'(\w+)="([^"]*)"', ligne)); ext[a['id']] = a
            f = R / a['path'][6:]
            if not f.exists(): ko += 1; print('KO', p, 'fichier absent', a['path'])
            if 'uid' in a and a['path'] in uids and uids[a['path']] != a['uid']:
                ko += 1; print('KO', p, 'uid', a['path'])
        elif ligne.startswith('[sub_resource'):
            sub.add(re.search(r' id="([^"]+)"', ligne).group(1))
        elif ligne.startswith('[node'):
            n = re.search(r' name="([^"]+)"', ligne).group(1); q = re.search(r' parent="([^"]+)"', ligne)
            if q: noeuds.add(n if q.group(1) == '.' else q.group(1) + '/' + n)
    m = re.search(r'\[resource\]\nscript = ExtResource\("([^"]+)"\)\n(.*)', t, re.S)
    if m:
        dispo = variables(R / ext[m.group(1)]['path'][6:])
        for x in re.findall(r'^([a-z_0-9]+) = ', re.sub(r'"[^"]*"', '""', m.group(2)), re.M):
            if x not in dispo and x not in ('resource_name', 'resource_local_to_scene'):
                ko += 1; print('KO', p, 'propriété inconnue', x)
# Les noms qui n'existent pas (types, fonctions, variables de nos classes) : voir noms.py.
import noms
for x, l in noms.verifier(R).items(): ko += 1; print('KO nom inconnu', x, ':', ', '.join(l[:3]))
# Images : tout ce que Godot importe a son .import.
suivis = subprocess.run(['git', 'ls-files', '-co', '--exclude-standard'], capture_output=True, text=True,
    cwd=R).stdout.split('\n')
for f in suivis:
    if f.startswith(('docs/', 'outils/')) or not (R / f).exists(): continue
    if any((d / '.gdignore').exists() for d in (R / f).parents if d != R.parent): continue
    if f.endswith(('.png', '.jpg', '.glb', '.obj', '.ttf')) and not (R / (f + '.import')).exists():
        ko += 1; print('KO sans .import', f)
# Emojis : la police du jeu n'en contient qu'une sélection.
lire = f"from fontTools.ttLib import TTFont;print(*TTFont(r'{R}/interface/polices/emoji.ttf').getBestCmap())"
police = {chr(int(x)) for x in subprocess.run([str(V / 'python'), '-c', lire], capture_output=True,
    text=True).stdout.split()}
for p, t in textes.items():
    for i in re.findall(r'^icone(?:_speciale)? = "([^"]+)"', t, re.M):
        for c in i:
            if ord(c) > 0x2100 and c not in police: ko += 1; print('KO emoji absent de la police', p, c)
# Les consignes de Claude.
n = len((R / 'CLAUDE.md').read_text().split('\n'))
if n > 200: ko += 1; print('KO CLAUDE.md :', n, 'lignes (200 au plus) : ranger dans .claude/rules/')
for fiche in (R / '.claude/rules').glob('*.md'):
    for motif in re.findall(r'^  - "([^"]+)"', fiche.read_text().split('---')[1], re.M):
        x = re.compile(re.escape(motif).replace(r'\*\*', '§').replace(r'\*', '[^/]*').replace('§', '.*') + '$')
        if not any(x.match(f) for f in suivis): ko += 1; print('KO', fiche.name, ': aucun fichier pour', motif)
print('VERIF', 'KO' if ko else 'OK', len(gds), 'scripts,', len(textes), 'ressources')
sys.exit(1 if ko else 0)
