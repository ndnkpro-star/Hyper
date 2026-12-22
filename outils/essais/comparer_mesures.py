# Compare, dans les journaux du banc d'essai de l'image (lignes « MESURE », essai_images.gd), chaque
# qualité à l'« avant » : la même salle, sur la même machine, sans les grands décors.
# Usage : comparer_mesures.py <journaux...>
import re, sys

LIGNE = re.compile(r"MESURE (\S+)-(avant|q\d) (\w+)(?: \((\d+) ennemis\))? \| ([\d.]+) images/s \| ([\d.]+) ms"
                   r".*?\| (\d+) dessins \| (\d+) tri\w+ \| (\d+) Mo")
NOMS = {"avant": "avant", "q0": "Économe", "q1": "Normale", "q2": "Belle"}

print(f"{'monde':15s} {'lieu':7s} {'qualité':8s} {'image':>8s} {'écart':>7s} {'dessins':>8s} {'triangles':>10s} {'mémoire':>8s}")
for chemin in sys.argv[1:]:
    reperes = {}
    for monde, sorte, lieu, ennemis, _ips, ms, dessins, triangles, memoire in LIGNE.findall(
            open(chemin, encoding="utf-8", errors="replace").read()):
        ms = float(ms)
        if sorte == "avant":
            reperes[lieu] = ms
        ecart = f"{(ms / reperes[lieu] - 1) * 100:+.0f} %" if lieu in reperes and sorte != "avant" else ""
        print(f"{monde:15s} {lieu:7s} {NOMS[sorte]:8s} {ms:5.0f} ms {ecart:>7s} {dessins:>8s} {int(triangles) // 1000:>8d} k"
              f" {memoire:>5s} Mo" + (f"  ({ennemis} ennemis)" if ennemis else ""))
