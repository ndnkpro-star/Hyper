"""Fabrique docs/CARTE.md : pour chaque chose du jeu, les fichiers qui la font. Refaite à chaque envoi
(github.py), donc toujours juste. On ne la lit jamais en entier :  grep -i "valseuse" docs/CARTE.md"""
import collections, pathlib, re, subprocess
R = pathlib.Path(__file__).resolve().parents[2]
fichiers = [f for f in subprocess.run(['git', 'ls-files', '-co', '--exclude-standard'], capture_output=True, text=True,
    cwd=R).stdout.split('\n') if f and (R / f).exists()]
gd = {f: (R / f).read_text(encoding='utf8') for f in fichiers if f.endswith('.gd')}
classe = {m[1]: f for f, t in gd.items() if (m := re.search(r'^class_name (\w+)', t, re.M))}
code = {f: re.sub(r'#[^\n]*', '', t) for f, t in gd.items()}
utilise = {f: {c for c in set(re.findall(r'\b[A-Z]\w+', t)) if c in classe and classe[c] != f} for f, t in code.items()}
par = collections.defaultdict(set)
for f, cs in utilise.items():
    for c in cs: par[c].add(f)
nom = lambda f: pathlib.Path(f).stem
sortie = ['# Carte du jeu', '', 'Fabriquée par `outils/claude/carte.py` : ne pas la modifier à la main, ne pas la lire en entier.',
    'Chercher un mot : `grep -i "valseuse" docs/CARTE.md`. (Une classe utilisée par plus de 25 scripts n\'est pas répétée.)', '']


def resume(t):
    l = []
    for x in t.split('\n')[1:12]:
        if not x.startswith('#'): break
        l.append(x.lstrip('# ').strip())
    s = re.split(r'(?<=[.:;]) ', ' '.join(l))
    return (s[0] if len(s[0]) > 45 or len(s) < 2 else s[0] + ' ' + s[1])[:190]


ressources = {f: (R / f).read_text(encoding='utf8') for f in fichiers if f.endswith(('.tres', '.tscn'))}
montre = collections.defaultdict(set)   # script -> scènes et ressources qui le portent
for f, t in ressources.items():
    for s in re.findall(r'type="Script"[^\n]*path="res://([^"]+)"', t): montre[s].add(f)
sortie += ['## Scripts : fichier | classe | ce qu\'il fait | utilise | utilisé par | scènes']
dossier = ''
for f in sorted(gd):
    d = str(pathlib.Path(f).parent)
    if d != dossier: dossier = d; sortie += ['', f'### {d}']
    t = gd[f]; c = re.search(r'^class_name (\w+)', t, re.M); e = re.search(r'^extends (\S+)', t, re.M)
    cs = sorted(x for x in utilise[f] if len(par[x]) <= 25 and x != (e and e[1]))
    qui = sorted({nom(x) for x in par.get(c[1], ())}) if c else []
    sc = sorted(x for x in montre.get(f, ()) if x.endswith('.tscn'))
    sortie.append(f'- `{f}` ({t.count(chr(10))} l.) | {c[1] if c else "-"} < {e[1] if e else "?"} | {resume(t)}'
        + (f' | utilise : {", ".join(cs[:16])}' if cs else '') + (f' | utilisé par : {", ".join(qui)}' if 0 < len(qui) <= 25 else '')
        + (f' | scènes : {", ".join(sc[:6])}' if sc else ''))
CHAMPS = ('nom', 'nom_bestiaire', 'nom_annonce', 'titre')
sortie += ['', '## Ressources et scènes qui ont un nom : fichier | nom dans le jeu | fichiers cités']
dossier = ''
for f in sorted(ressources):
    if f in ('donnees/lexique.tres', 'donnees/mises_a_jour.tres'): continue
    t = ressources[f]
    if f.endswith('.tres'): corps = t[t.find('[resource]'):]
    else:
        m = re.search(r'^\[node [^\n]*\]\n(.*?)(?=^\[node |\Z)', t, re.M | re.S); corps = m[1] if m else ''
    noms = [m[1] for c in CHAMPS if (m := re.search(r'^%s = "((?:[^"\\]|\\.)*)"' % c, corps, re.M)) and m[1]]
    if not noms: continue
    d = str(pathlib.Path(f).parent)
    if d != dossier: dossier = d; sortie += ['', f'### {d}']
    cites = [x for x in re.findall(r'path="res://([^"]+)"', t) if not x.startswith(('systemes/combat/', 'systemes/progression/', 'donnees/elements/'))]
    sortie.append(f'- `{f}` | {" / ".join(dict.fromkeys(noms))}' + (f' | {", ".join(cites[:14])}' if cites else ''))
(R / 'docs/CARTE.md').write_text('\n'.join(sortie) + '\n', encoding='utf8')
print('carte :', len(gd), 'scripts,', sum(l.startswith('- ') for l in sortie) - len(gd), 'ressources nommées')
