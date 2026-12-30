"""Tout ce que Claude fait avec GitHub, en une commande (à lancer en arrière-plan : elle attend la fin).
  github.py publier "message"     vérifie, enregistre, envoie sur main, attend la version web, dit ce qui ne va pas
  github.py envoyer "message"     la même chose sans rien attendre ([skip ci] ajouté si seuls des documents changent)
  github.py essai <nom> "--monde 0 --reglages --lot-30 combat" ["autre séance" ...]
                                  joue l'essai sur GitHub, écrit les lignes « ESSAI », range les photos dans
                                  <travail>/<nom>/ et en fait des planches (<nom>/planche_1.jpg, ...)
  github.py lire <nom> <numéro du run>   relit un essai déjà joué
  github.py web [numéro du run]   relit une construction de la version web
<travail> : le dossier de $HYPER_TRAVAIL, sinon ~/.cache/hyper-outils/essais. Rien n'y est versionné."""
import base64, collections, json, os, pathlib, re, subprocess, sys, time
R = pathlib.Path(__file__).resolve().parents[2]; DEPOT = 'repos/ndnkpro-star/hyper'
TRAVAIL = pathlib.Path(os.environ.get('HYPER_TRAVAIL', pathlib.Path.home() / '.cache/hyper-outils/essais'))
SIGNATURE = os.environ.get('HYPER_SIGNATURE', '')
# Ces lignes ERROR reviennent à chaque construction (1re ouverture du projet, pas d'écran) : sans gravité.
CONNUES = re.compile(r'fontconfig|theme_verre\.tres|polices/|\.fontdata')


def lancer(*c, **k): return subprocess.run(c, capture_output=True, text=True, cwd=R, **k)


def api(chemin, *plus):
    for _ in range(5):
        r = lancer('gh', 'api', f'{DEPOT}/{chemin}', *plus)
        if r.returncode == 0: return r.stdout
        time.sleep(8)
    raise SystemExit('GitHub ne répond pas : ' + r.stderr[-300:])


def attendre(run):
    while True:
        d = json.loads(api(f'actions/runs/{run}'))
        if d['status'] == 'completed': return d['conclusion']
        time.sleep(15)


def journaux(run, dossier):
    dossier.mkdir(parents=True, exist_ok=True); sortie = []
    for j in json.loads(api(f'actions/runs/{run}/jobs?per_page=50'))['jobs']:
        if j['conclusion'] == 'skipped': continue
        f = dossier / f"{re.sub(r'[^0-9A-Za-z]+', '_', j['name'])[:70]}.txt"; f.write_text(api(f"actions/jobs/{j['id']}/logs"))
        sortie.append((j['name'], j['conclusion'], f))
    return sortie


def lignes(f):
    for l in open(f, encoding='utf8', errors='replace'): yield re.sub(r'^\ufeff?\S+Z ', '', l.rstrip('\n'))


def web(run):
    print('version web, run', run, ':', attendre(run))
    dossier = TRAVAIL / f'web_{run}'; soucis = collections.Counter(); verif = fins = 0
    for nom, fin, f in journaux(run, dossier):
        print(' ', fin, '|', nom)
        for l in lignes(f):
            verif += 'VERIF ' in l; fins += l.startswith('VERIF fin') and l.strip() == 'VERIF fin'
            if ('ERROR' in l or 'Parse Error' in l or 'HORS DU SOL' in l or '::warning::' in l or 'KO' in l.split()) \
                    and not CONNUES.search(l) and 'echo' not in l: soucis[l[:220]] += 1
            if 'Notre moteur est en place' in l and 'echo' not in l: print('  notre moteur est en place')
    print(' ', verif, 'lignes VERIF,', fins, 'vérifications allées au bout (4 attendues)')
    for l, n in soucis.most_common(25): print('  SOUCI ×%d %s' % (n, l))
    if not soucis: print('  aucun souci')
    print('  journaux :', dossier)


def lire(nom, run):
    print('essai', nom, ':', attendre(run)); dossier = TRAVAIL / nom; images = []
    for titre, fin, f in journaux(run, dossier):
        print(' ', fin, '|', titre); capture, morceaux = None, []
        for l in lignes(f):
            if l.startswith('CAPTURE_DEBUT '): capture, morceaux = re.sub(r'[^0-9A-Za-zÀ-ÿ_-]', '_', l[14:].strip()), []
            elif l.startswith('CAPTURE_LIGNE ') and capture: morceaux.append(l[14:].strip())
            elif l.startswith('CAPTURE_FIN') and capture:
                p = dossier / (capture + '.jpg'); p.write_bytes(base64.b64decode(''.join(morceaux))); images.append(p); capture = None
            elif l.startswith(('ESSAI', 'MESURE', 'ENNEMI')) or 'VERIF' in l and 'ERROR' not in l: print('   ', l[:400])
            elif 'ERROR' in l and not CONNUES.search(l): print('    !!', l[:300])
    planches(dossier, images); print('  journaux et photos :', dossier)


def planches(dossier, images, colonnes=5, par_planche=20, hauteur=300):
    try: from PIL import Image, ImageDraw
    except ImportError: return
    for k in range(0, len(images), par_planche):
        vues = []
        for p in images[k:k + par_planche]:
            i = Image.open(p).convert('RGB'); i = i.resize((max(1, i.width * hauteur // i.height), hauteur))
            ImageDraw.Draw(i).text((4, 4), p.stem, fill='yellow'); vues.append(i)
        l = max(i.width for i in vues); n = min(colonnes, len(vues))
        page = Image.new('RGB', (l * n, hauteur * ((len(vues) - 1) // n + 1)))
        for x, i in enumerate(vues): page.paste(i, (x % n * l, x // n * hauteur))
        sortie = dossier / f'planche_{k // par_planche + 1}.jpg'; page.save(sortie, quality=88); print('  planche :', sortie)


def dernier_run(workflow, avant=()):
    for _ in range(20):
        time.sleep(6)
        for r in json.loads(api(f'actions/workflows/{workflow}/runs?branch=main&per_page=5'))['workflow_runs']:
            if r['id'] not in avant: return r['id']
    raise SystemExit('le travail ne part pas : ' + workflow)


def envoyer(message, documents_seulement):
    if message:
        if lancer('git', 'status', '--porcelain').stdout.strip():
            lancer(sys.executable, 'outils/claude/carte.py')
            v = lancer(sys.executable, 'outils/claude/verif.py'); print(v.stdout.strip()[-3000:])
            if v.returncode: raise SystemExit('rien n\'est envoyé')
            lancer('git', 'add', '-A')
            change = lancer('git', 'diff', '--cached', '--name-only').stdout.split()
            if documents_seulement and all(f.startswith(('docs/', '.claude/', 'outils/claude/')) or f == 'CLAUDE.md' for f in change):
                message += ' [skip ci]'
            r = lancer('git', 'commit', '-m', message + ('\n\n' + SIGNATURE if SIGNATURE else ''))
            if r.returncode: raise SystemExit(r.stdout + r.stderr)
            print(r.stdout.split('\n')[0])
    for attente in (2, 4, 8, 16, 0):
        r = lancer('git', 'push', 'origin', 'main')
        if r.returncode == 0: print('envoyé'); return message.endswith('[skip ci]')
        if 'rejected' in r.stderr or not attente: raise SystemExit(r.stderr)
        time.sleep(attente)


m = sys.argv[1:]
sys.stdout.reconfigure(line_buffering=True)
if m[:1] == ['envoyer']: envoyer(m[1], True)
elif m[:1] == ['publier']:
    avant = {r['id'] for r in json.loads(api('actions/workflows/version_web.yml/runs?branch=main&per_page=5'))['workflow_runs']}
    if not envoyer(m[1], False): web(dernier_run('version_web.yml', avant))
elif m[:1] == ['web']: web(m[1] if len(m) > 1 else json.loads(api('actions/workflows/version_web.yml/runs?branch=main&per_page=1'))['workflow_runs'][0]['id'])
elif m[:1] == ['lire']: lire(m[1], m[2])
elif m[:1] == ['essai']:
    if lancer('git', 'status', '--porcelain').stdout.strip(): print('ATTENTION : des changements ne sont pas envoyés, l\'essai ne les verra pas')
    avant = {r['id'] for r in json.loads(api('actions/workflows/photos.yml/runs?branch=main&per_page=5'))['workflow_runs']}
    api('actions/workflows/photos.yml/dispatches', '-X', 'POST', '-f', 'ref=main', '-f', 'inputs[quoi]=' + '", "'.join(m[2:]))
    lire(m[1], dernier_run('photos.yml', avant))
else: sys.exit(__doc__)
