"""Cherche les noms qui n'existent pas dans les scripts (types, fonctions, variables d'une de nos classes) :
la faute que gdlint ne voit pas, et qui empêche un script de se lancer sur GitHub. Appelé par verif.py.
Ce que Godot fournit (et que nos scripts utilisent) est noté dans noms_godot.txt : un nom de Godot jamais
utilisé avant est signalé ; s'il est juste (à vérifier dans la documentation), l'ajouter à cette liste :
  noms.py                 dit ce qui est inconnu
  noms.py --accepter      ajoute à la liste tout ce qui est inconnu (à faire seulement après l'avoir relu)
  noms.py --dans <dossier>    la même chose pour une copie du projet"""
import pathlib, re, sys
LISTE = pathlib.Path(__file__).with_name('noms_godot.txt')
BASE = set('void bool int float String StringName NodePath Array Dictionary Callable Signal Variant'.split())
T = r'([A-Z]\w*|void|bool|int|float)'


def nettoyer(s):
    """Sans les textes ni les commentaires ; les lignes gardent leur numéro."""
    s = re.sub(r'"""(?:.|\n)*?"""', lambda m: '""' + '\n' * m.group(0).count('\n'), s)
    return re.sub(r'(&|\^)?"(?:\\.|[^"\\\n])*"|#[^\n]*', lambda m: '' if m.group(0)[0] == '#' else '""', s)


class Script:
    def __init__(self, chemin, texte):
        self.chemin, self.s = chemin, nettoyer(texte)
        m = re.search(r'^class_name (\w+)', self.s, re.M); self.nom = m.group(1) if m else None
        m = re.search(r'^extends (\w+)', self.s, re.M); self.parent = m.group(1) if m else 'RefCounted'
        self.types = {}      # variable du script -> son type (None : inconnu)
        self.membres = set(re.findall(r'^(?:static )?func (\w+)', self.s, re.M))
        self.membres |= set(re.findall(r'^(?:signal|class) (\w+)', self.s, re.M))
        for l in re.finditer(r'^(?:@[^\n]*?\s)?(?:static )?(?:var|const) (\w+)([^\n]*)', self.s, re.M):
            self.membres.add(l.group(1)); self.types[l.group(1)] = type_de(l.group(2))
        self.enums = {}
        for nom, corps in re.findall(r'^enum\s*(\w*)\s*\{([^}]*)\}', self.s, re.M):
            valeurs = set(re.findall(r'(?:^|,)\s*(\w+)', corps))
            if nom: self.enums[nom] = valeurs; self.membres.add(nom)
            else: self.membres |= valeurs


def type_de(suite):
    """Le type d'une variable, d'après ce qui suit son nom ; None s'il n'est pas écrit."""
    m = re.match(r'\s*:\s*' + T + r'\s*(\[|\.)?', suite)
    if m: return None if m.group(2) else m.group(1)
    if re.match(r'\s*:=', suite):
        m = re.match(r'\s*:=\s*([A-Z]\w*)\.new\([^\n]*\)\s*$', suite) or re.search(r'\bas ([A-Z]\w*)\s*$', suite)
        if m: return m.group(1)
    return None


def chercher(racine):
    """Rend {nom inconnu: [où, ...]} (sans regarder la liste des noms de Godot)."""
    tous = [Script(p.relative_to(racine), p.read_text()) for p in sorted(racine.rglob('*.gd'))]
    classes = {s.nom: s for s in tous if s.nom}
    par_chemin = {str(s.chemin): s for s in tous}
    projet = (racine / 'project.godot').read_text().split('[autoload]')[-1].split('\n[')[0]
    for nom, chemin in re.findall(r'^(\w+)="\*?res://([^"]+)"', projet, re.M):
        if chemin in par_chemin: classes.setdefault(nom, par_chemin[chemin])
    inconnus = {}

    def lignee(s):
        while s:
            yield s
            s = classes.get(s.parent)

    def noter(nom, s, place):
        ligne = s.s.count('\n', 0, place) + 1
        inconnus.setdefault(nom, []).append(f'{s.chemin}:{ligne}')

    for s in tous:
        ici = set()
        for a in lignee(s): ici |= a.membres
        motifs = (r'\b(?:var|for) \w+\s*:\s*', r'\bconst \w+\s*:\s*', r'[(,]\s*\w+\s*:\s*(?=[A-Z]\w*\s*[,)=])', r'->\s*',
            r'\bas\s+', r'\bis\s+(?:not\s+)?', r'^extends\s+', r'\b(?:Array|Dictionary)\[(?:\w+,\s*)?')
        for motif in motifs:
            for m in re.finditer(motif + r'([A-Z]\w*)', s.s, re.M):
                t = m.group(1)
                if t not in classes and t not in BASE and t not in ici: noter('type ' + t, s, m.start(1))
        # Chaque fonction : ses variables, puis les noms écrits après un point.
        debuts = [0] + [m.start() for m in re.finditer(r'^(?:static )?func ', s.s, re.M)] + [len(s.s)]
        for k, debut in enumerate(debuts[:-1]):
            bloc = s.s[debut:debuts[k + 1]]; locales = {}
            for m in re.finditer(r'\b(?:var|for|const) (\w+)([^\n]*)', bloc) if k else ():
                t = type_de(m.group(2).split(' in ')[0]); n = m.group(1)
                locales[n] = t if locales.get(n, t) == t else None
            for m in re.finditer(r'[(,]\s*(\w+)\s*:\s*' + T + r'(\[|\.)?', bloc) if k else ():
                t = None if m.group(3) else m.group(2); n = m.group(1)
                locales[n] = t if locales.get(n, t) == t else None
            for n in re.findall(r'[(,]\s*(\w+)\s*(?=[,)=])', bloc.split('\n')[0]): locales.setdefault(n, None)
            for m in re.finditer(r'(?<![\w.)\]$%])([A-Za-z_]\w*)((?:\.[A-Za-z_]\w*)+)', bloc):
                premier, suite = m.group(1), m.group(2)[1:].split('.')
                if premier in locales: t = locales[premier]
                elif premier in ici:
                    t = next((a.types[premier] for a in lignee(s) if premier in a.types), None)
                    e = next((a.enums[premier] for a in lignee(s) if premier in a.enums), None)
                    if e is not None and suite[0] not in e and suite[0] not in ('keys', 'values', 'size', 'find_key'):
                        noter(f'{premier}.{suite[0]}', s, debut + m.start())
                    if e is not None: continue
                elif premier in classes: t = premier
                elif premier == 'photographe' and 'verification' in str(s.chemin): t = '_photographe'
                else: continue
                for i, x in enumerate(suite):
                    c = classes.get(t) or (par_chemin.get('systemes/verification/photographe.gd') if t == '_photographe' else None)
                    if c is None: break
                    if not any(x in a.membres for a in lignee(c)):
                        if x != 'new': noter('.' + x, s, debut + m.start()); inconnus['.' + x][-1] += f' ({t}.{x})'
                        break
                    e = next((a.enums[x] for a in lignee(c) if x in a.enums), None)
                    if e is not None:
                        if i + 1 < len(suite) and suite[i + 1] not in e and suite[i + 1] not in ('keys', 'values', 'size', 'find_key'):
                            noter(f'{x}.{suite[i + 1]}', s, debut + m.start())
                        break
                    t = next((a.types[x] for a in lignee(c) if x in a.types), None)
    return inconnus


def verifier(racine):
    connus = set(LISTE.read_text().split('\n')) if LISTE.exists() else set()
    return {n: l for n, l in chercher(racine).items() if n not in connus}


if __name__ == '__main__':
    racine = pathlib.Path(sys.argv[sys.argv.index('--dans') + 1]) if '--dans' in sys.argv else LISTE.parents[2]
    manque = verifier(racine)
    for n, l in sorted(manque.items()): print('inconnu :', n, '|', len(l), 'fois |', ', '.join(l[:3]))
    if '--accepter' in sys.argv:
        deja = set(LISTE.read_text().split('\n')) if LISTE.exists() else set()
        LISTE.write_text('\n'.join(sorted((deja | set(manque)) - {''})) + '\n')
