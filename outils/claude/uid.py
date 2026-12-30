"""Les UID de Godot (base 34 : a à y, puis 0 à 8).
  python3 outils/claude/uid.py                 écrit les .gd.uid / .gdshader.uid qui manquent dans tout le projet
  python3 outils/claude/uid.py -n 3            écrit 3 UID neufs (pour l'en-tête d'une scène ou d'une ressource)"""
import pathlib, secrets, subprocess, sys
R = pathlib.Path(__file__).resolve().parents[2]
LETTRES = 'abcdefghijklmnopqrstuvwxy012345678'


def uid() -> str:
    n, s = secrets.randbits(63), ''
    while n:
        n, r = divmod(n, 34)
        s = LETTRES[r] + s
    return 'uid://' + s


if __name__ == '__main__':
    if '-n' in sys.argv:
        print(*[uid() for _ in range(int(sys.argv[sys.argv.index('-n') + 1]))], sep='\n')
        sys.exit()
    for f in subprocess.run(['git', 'ls-files', '-co', '--exclude-standard'], capture_output=True, text=True,
            cwd=R).stdout.split('\n'):
        if f.endswith(('.gd', '.gdshader')) and (R / f).exists() and not (R / (f + '.uid')).exists():
            (R / (f + '.uid')).write_text(uid() + '\n'); print('écrit', f + '.uid')
