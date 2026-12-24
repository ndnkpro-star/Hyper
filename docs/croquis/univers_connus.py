# Croquis du 24/12/2026 (2e lot) : quatre autres univers connus pour le second monde, et les grands Arcanes en ennemis.
#   /home/user/hyper-atelier-3d/.venv/bin/python3 docs/croquis/univers_connus.py merveilles   ->   docs/croquis/rendus/m_merveilles.png
# Les noms possibles : la liste SCENES, tout en bas.
import mondes_nouveaux as mn
from mondes_nouveaux import *
from mondes_nouveaux import _scene_neuve

C.update({
    # le Pays des merveilles, la nuit
    "carton_c": (0.95, 0.91, 0.82), "carton_c2": (0.76, 0.71, 0.64), "coeur": (0.80, 0.10, 0.15), "coeur2": (0.52, 0.05, 0.12), "pique": (0.13, 0.11, 0.18), "porcelaine": (0.90, 0.92, 0.96), "porcelaine2": (0.24, 0.38, 0.66),
    "the": (0.86, 0.50, 0.16, 0.5), "chat": (0.40, 0.20, 0.50), "chat2": (0.74, 0.42, 0.72), "dents": (1.0, 0.98, 0.88, 0.6), "oeil_chat": (0.70, 1.0, 0.35, 1.2), "haie": (0.10, 0.28, 0.26), "haie2": (0.16, 0.38, 0.33), "chenille": (0.22, 0.46, 0.66),
    "chenille2": (0.42, 0.68, 0.80), "champi": (0.68, 0.16, 0.22), "champi2": (0.88, 0.82, 0.72), "fumee": (0.70, 0.86, 0.96, 0.35), "jab": (0.24, 0.30, 0.36), "jab2": (0.38, 0.46, 0.48), "aile": (0.46, 0.18, 0.28), "braise": (1.0, 0.36, 0.10, 1.3), "allee_b": (0.62, 0.58, 0.62), "allee_n": (0.26, 0.24, 0.34),
    # le Tombeau du pharaon
    "gres": (0.80, 0.62, 0.40), "gres2": (0.62, 0.45, 0.29), "gres3": (0.44, 0.31, 0.24), "lapis": (0.12, 0.26, 0.60), "turquoise": (0.16, 0.66, 0.66), "turquoise2": (0.10, 0.44, 0.48), "soleil": (1.0, 0.76, 0.24, 0.9), "bande": (0.86, 0.78, 0.62), "bande2": (0.66, 0.56, 0.42),
    "croco": (0.30, 0.46, 0.34), "croco2": (0.46, 0.60, 0.40), "lion": (0.82, 0.56, 0.26), "lion2": (0.52, 0.26, 0.16), "hippo": (0.44, 0.38, 0.46), "ame": (0.40, 1.0, 0.86, 1.2), "coeur_v": (0.86, 0.14, 0.18, 0.4),
    # Vingt mille lieues sous les mers
    "laiton": (0.80, 0.56, 0.24), "laiton2": (0.54, 0.34, 0.16), "toile": (0.56, 0.50, 0.42), "toile2": (0.36, 0.33, 0.32), "hublot": (0.50, 0.96, 1.0, 1.1), "poisson": (0.24, 0.26, 0.36), "poisson2": (0.40, 0.40, 0.48), "leurre": (0.60, 1.0, 0.74, 1.6), "meduse": (0.74, 0.44, 0.86, 0.55),
    "meduse2": (0.96, 0.72, 0.98, 0.8), "crabe": (0.80, 0.30, 0.20), "crabe2": (0.56, 0.16, 0.16), "fonte": (0.22, 0.24, 0.30), "kraken": (0.62, 0.18, 0.26), "kraken2": (0.88, 0.48, 0.42), "epave": (0.34, 0.24, 0.20), "epave2": (0.48, 0.36, 0.27), "voile": (0.62, 0.62, 0.56), "corail": (0.90, 0.36, 0.34), "corail2": (0.94, 0.60, 0.30), "algue": (0.12, 0.42, 0.36), "roche": (0.16, 0.24, 0.36), "roche2": (0.22, 0.32, 0.46),
    # le Bestiaire enluminé
    "parchemin": (0.84, 0.74, 0.56), "parchemin2": (0.76, 0.62, 0.42), "encre_b": (0.20, 0.14, 0.14), "encre_c": (0.40, 0.28, 0.22), "outremer": (0.15, 0.22, 0.46), "outremer2": (0.32, 0.42, 0.64), "minium": (0.68, 0.22, 0.15), "minium2": (0.44, 0.13, 0.12), "vert_g": (0.22, 0.36, 0.26), "vert_g2": (0.40, 0.50, 0.32),
    "feuille_or": (1.0, 0.74, 0.26, 0.35), "feuille_or2": (0.76, 0.48, 0.14), "poil": (0.74, 0.62, 0.48), "poil2": (0.92, 0.84, 0.72), "bure": (0.38, 0.28, 0.24), "bure2": (0.26, 0.19, 0.18), "rose_g": (0.88, 0.58, 0.52),
})
MERVEILLES = {**BASE, "couleur_soleil": (0.82, 0.90, 1.0), "couleur_ombres": (0.34, 0.36, 0.62), "energie_ombres": 0.60, "saturation": 1.05, "couleur_sol": (0.12, 0.25, 0.25)}
PHARAON = {**BASE, "couleur_soleil": (1.0, 0.88, 0.66), "couleur_ombres": (0.42, 0.34, 0.56), "energie_ombres": 0.60, "couleur_sol": (0.62, 0.47, 0.31)}
ABYSSES = {**BASE, "couleur_soleil": (0.72, 0.94, 1.0), "couleur_ombres": (0.26, 0.42, 0.62), "energie_ombres": 0.66, "saturation": 0.92, "couleur_sol": (0.15, 0.30, 0.42)}
ENLUMINE = {**BASE, "couleur_ombres": (0.62, 0.50, 0.44), "energie_ombres": 0.66, "saturation": 0.86, "couleur_sol": (0.74, 0.62, 0.44)}


def enseigne(p, sorte, x, z, t, couleur, y):
    """Pique, cœur, carreau ou trèfle, à plat, face à -Y."""
    if sorte == "carreau": c = [(0, -1), (0.72, 0), (0, 1), (-0.72, 0)]
    elif sorte == "coeur": c = [(0, -1), (0.55, -0.35), (0.92, 0.22), (0.86, 0.66), (0.50, 0.86), (0.16, 0.70), (0, 0.42), (-0.16, 0.70), (-0.50, 0.86), (-0.86, 0.66), (-0.92, 0.22), (-0.55, -0.35)]
    else: c = [(-0.34, -1), (0.34, -1), (0.08, -0.62), (0.10, -0.34), (0.50, -0.52), (0.88, -0.30), (0.84, 0.10), (0.42, 0.52), (0, 1), (-0.42, 0.52), (-0.84, 0.10), (-0.88, -0.30), (-0.50, -0.52), (-0.10, -0.34), (-0.08, -0.62)]
    p.profil([(x + a * t, z + b * t) for a, b in c], y - 0.03, y + 0.03, couleur, 0.0)


def membre(p, pts, r0, r1, couleur, n=3):
    q = courbe(pts, n); m = len(q); p.tube(q, [r0 + (r1 - r0) * k / (m - 1) for k in range(m)], couleur, 8, 0.3); return q


# ------------------------------------------------------------------ 1. le Pays des merveilles
def soldat_carte(p, sorte="coeur"):
    r = "coeur" if sorte in ("coeur", "carreau") else "pique"
    p.pierre((0, 0, 0.62), (1.20, 0.13, 1.72), "carton_c2", chanfrein=0.03); p.pierre((0, -0.03, 0.66), (1.10, 0.13, 1.64), "carton_c", chanfrein=0.0)
    enseigne(p, sorte, 0, 1.40, 0.34, r, -0.11)
    for x, z, s in ((-0.40, 2.12, 1), (0.40, 0.84, -1)): enseigne(p, sorte, x, z, 0.105 * s, r, -0.11)
    for s in (-1, 1):
        membre(p, [(s * 0.28, 0, 0.66), (s * 0.34, -0.06, 0.34), (s * 0.30, 0.02, 0.06)], 0.075, 0.06, "pique"); p.boule((s * 0.30, -0.08, 0.05), (0.11, 0.18, 0.07), r, 2)
    p.tour([(2.32, 0.10), (2.40, 0.10)], "pique", 8); p.boule((0, 0, 2.62), (0.25, 0.25, 0.28), "carton_c", 3); p.tour([(2.60, 0.29), (2.64, 0.33), (2.70, 0.30), (2.88, 0.24), (3.00, 0.06)], "acier2", 14); enseigne(p, sorte, 0, 3.10, 0.17, r, 0)
    p.profil([(-0.16, 2.60), (0.16, 2.60), (0.15, 2.545), (-0.15, 2.545)], -0.27, -0.20, "pique", 0.0)
    membre(p, [(-0.58, 0, 2.05), (-0.86, -0.12, 1.72), (-0.70, -0.38, 1.44)], 0.07, 0.06, "pique"); membre(p, [(0.58, 0, 2.05), (0.88, -0.02, 1.70), (0.80, -0.26, 1.34)], 0.07, 0.06, "pique")
    p.boule((-0.70, -0.40, 1.42), 0.10, r, 2); p.boule((0.80, -0.28, 1.32), 0.10, r, 2)
    with p.dans(placer(-0.70, -0.42, 0.1, 0, -6, 0)): p.tube([(0, 0, 0), (0, 0, 2.75)], [0.045, 0.045], "bois2", 6, 0.0); enseigne(p, "pique", 0, 3.05, 0.30, "acier", 0)


def theiere(p):
    p.tour([(0.42, 0.30), (0.50, 0.46), (0.75, 0.80), (1.10, 0.92), (1.45, 0.78), (1.66, 0.50), (1.70, 0.50)], ["porcelaine2", "porcelaine", "porcelaine", "porcelaine", "porcelaine", "porcelaine2"], 22)
    with p.dans(placer(0.05, 0, 1.86, 0, 14, 0)): p.tour([(0.0, 0.50), (0.05, 0.54), (0.16, 0.42), (0.28, 0.14), (0.32, 0.10), (0.40, 0.14), (0.50, 0.04)], ["porcelaine2", "porcelaine", "porcelaine", "porcelaine2", "porcelaine2", "porcelaine2"], 18)
    p.tour([(1.68, 0.46), (1.80, 0.42)], "vide", 14)      # dans l'ombre du couvercle, deux yeux
    for s in (-1, 1): p.boule((s * 0.17, -0.40, 1.80), (0.075, 0.05, 0.055), "oeil_chat", 2)
    p.tube(courbe([(-0.72, 0, 1.0), (-1.20, 0, 1.06), (-1.32, 0, 1.52), (-1.62, 0, 1.74)], 3), [0.26, 0.23, 0.19, 0.16, 0.14, 0.12, 0.11, 0.11, 0.12, 0.14], "porcelaine", 9, 0.0)
    p.tube(courbe([(0.62, 0, 1.52), (1.22, 0, 1.62), (1.30, 0, 0.96), (0.78, 0, 0.80)], 3), [0.09] * 10, "porcelaine2", 7)
    for k in range(7): a = math.radians(-150 + 20 * k); q = V((math.cos(a) * 0.90, math.sin(a) * 0.90, 1.10)); p.disque(q, 0.10, 0.05, "porcelaine2", 8, chanfrein=0.0)
    for x, y in ((-0.34, -0.26), (0.34, -0.26), (-0.32, 0.30), (0.32, 0.30)): membre(p, [(x, y, 0.62), (x * 1.9, y * 1.8, 0.44), (x * 1.7, y * 1.6, 0.04)], 0.09, 0.06, "porcelaine2")
    p.tube(courbe([(-1.66, 0, 1.78), (-2.00, -0.05, 1.86), (-2.25, -0.1, 1.40), (-2.35, -0.1, 0.06)], 3), [0.10, 0.10, 0.10, 0.10, 0.10, 0.11, 0.12, 0.13, 0.15, 0.17], "the", 7); au_sol(p, [(math.cos(a) * r, math.sin(a) * r * 0.8) for a, r in ((k * 0.42, 0.55 + 0.12 * math.sin(k * 2.3)) for k in range(15))], 0.03, "the", -2.4, -0.1)


def chat_sourire(p):
    p.boule((0, 0, 1.75), (0.86, 0.66, 0.70), "chat", 3)
    for s in (-1, 1):
        p.pointe((s * 0.52, 0.02, 2.18), (s * 0.80, 0.02, 2.82), 0.30, "chat", 5); p.pointe((s * 0.53, -0.12, 2.22), (s * 0.74, -0.10, 2.64), 0.15, "chat2", 4)
        with p.dans(placer(s * 0.36, -0.56, 1.96, 0, s * 18, 0)): p.boule((0, 0, 0), (0.21, 0.13, 0.15), "oeil_chat", 2); p.boule((0, -0.12, 0), (0.035, 0.03, 0.12), "vide", 1)
        for k in range(3): p.tube([(s * 0.52, -0.46, 1.62 + 0.09 * k), (s * 1.20, -0.60, 1.52 + 0.20 * k)], [0.016, 0.008], "carton_c", 4, 0.0)
    n = 13      # le sourire, plus large que la tête
    haut = [(-0.80 + 1.6 * k / n, 1.66 - 0.36 * math.sin(math.pi * k / n)) for k in range(n + 1)]; bas = [(x, z - 0.34 * math.sin(math.pi * k / n) - 0.02) for k, (x, z) in enumerate(haut)]
    y = lambda x: -0.72 * math.sqrt(max(0.10, 1 - (x / 0.95) ** 2)) - 0.03
    for k in range(n):
        a, b, c, d = haut[k], haut[k + 1], bas[k + 1], bas[k]; feuille(p, [(q[0], y(q[0]), q[1]) for q in (a, b, c, d)], "dents", 0.05); p.tube([(b[0], y(b[0]) - 0.05, b[1]), (c[0], y(c[0]) - 0.05, c[1])], [0.014, 0.014], "vide", 4, 0.0)
    for l in (haut, bas): p.tube([(x, y(x) - 0.04, z) for x, z in l], [0.032] * (n + 1), "vide", 5)
    m = [((q[0] + w[0]) / 2, y(q[0]) - 0.055, (q[1] + w[1]) / 2) for q, w in zip(haut, bas)]; p.tube(m[1:-1], [0.014] * (n - 1), "vide", 4)
    q = courbe([(1.2, 0.3, 0.5), (1.75, 0.3, 0.7), (1.80, 0.3, 1.5), (1.40, 0.3, 1.9), (1.55, 0.3, 2.4)], 4)      # la queue rayée, toute seule
    for i in range(len(q) - 1): p.tube([q[i], q[i + 1]], [0.17, 0.17], ("chat", "chat2")[i % 2], 9, 0.0)
    p.boule(q[0], 0.17, "chat", 2); p.boule(q[-1], 0.19, "chat2", 2)
    for x, z, r in ((-0.6, 0.72, 0.13), (0.2, 0.55, 0.09), (0.55, 0.82, 0.11), (-0.2, 0.35, 0.07)): p.boule((x, 0.1, z), r, "chat2", 1)      # le corps qui s'efface


def champignon(p, r=1.0, h=1.2, c="champi"):
    p.tube([(0, 0, 0), (0.05, 0, h * 0.5), (0, 0, h)], [0.30 * r, 0.22 * r, 0.26 * r], "champi2", 10); p.tour([(h, 0.95 * r), (h + 0.02, r), (h + 0.16 * r, 0.96 * r), (h + 0.40 * r, 0.62 * r), (h + 0.52 * r, 0.10)], c, 18)
    for a, u in ((0.3, 0.6), (1.6, 0.75), (2.7, 0.55), (3.9, 0.78), (5.2, 0.66), (4.6, 0.30)): p.boule((math.cos(a) * u * r, math.sin(a) * u * r, h + (0.50 - 0.42 * u * u) * r), (0.13 * r, 0.13 * r, 0.06 * r), "champi2", 1)


def chenille(p):
    champignon(p, 1.25, 1.1, "champi")
    q = courbe([(0.85, 0.25, 1.78), (0.35, 0.10, 1.80), (-0.10, 0, 1.92), (-0.30, -0.05, 2.45), (-0.05, -0.18, 2.95)], 2); m = len(q)
    for i, v in enumerate(q): p.boule(v, 0.36 + 0.05 * math.sin(i) if i < m - 1 else 0.46, ("chenille", "chenille2")[i % 2], 2)
    t = q[-1]
    for s in (-1, 1):
        p.boule(t + V((s * 0.17, -0.40, 0.08)), (0.10, 0.07, 0.06), "oeil_chat", 1); p.tube(courbe([t + V((s * 0.12, 0, 0.40)), t + V((s * 0.22, 0, 0.75)), t + V((s * 0.45, -0.05, 0.86))], 2), [0.04] * 5, "pique", 5); p.boule(t + V((s * 0.45, -0.05, 0.86)), 0.08, "champi", 1)
        for k in (3, 4, 5, 6): p.tube([q[k] + V((s * 0.28, -0.12, 0)), q[k] + V((s * 0.50, -0.32, -0.12))], [0.06, 0.04], "pique", 5)
    with p.dans(placer(1.62, -0.55, 0)): p.tour([(0, 0.26), (0.08, 0.28), (0.12, 0.12), (0.26, 0.26), (0.46, 0.30), (0.62, 0.10), (1.1, 0.06), (1.16, 0.20), (1.26, 0.20)], ["laiton2", "laiton", "laiton2", "turquoise2", "turquoise2", "laiton", "laiton", "laiton"], 12); p.boule((0, 0, 1.30), (0.15, 0.15, 0.09), "braise", 1)
    p.tube(courbe([(1.62, -0.75, 0.5), (1.2, -1.30, 0.8), (0.4, -1.1, 2.1), (-0.02, -0.62, 2.86)], 3), [0.045] * 10, "coeur", 6)
    for x, z, r, y in ((-0.85, 3.20, 0.24, -0.7), (-1.55, 3.42, 0.36, -0.7), (-2.35, 3.55, 0.48, -0.6)):
        with p.dans(placer(x, y, z, 0, 0, 62)): anneau(p, (0, 0, 0), r, 0.075, "fumee", "y", 18)


def haie(p, x0, x1, y, h=2.0):
    g = random.Random(int(x0 * 7 + 50))
    for k in range(int((x1 - x0) / 0.85) + 1):
        for z in (0.45, 1.25, h - 0.15): p.boule((x0 + k * 0.85 + g.uniform(-0.1, 0.1), y + g.uniform(-0.12, 0.12), z), (0.62, 0.50, 0.56), ("haie", "haie2")[g.random() < 0.4], 1, 0.10)
        if g.random() < 0.55: r = V((x0 + k * 0.85, y - 0.52, g.uniform(0.7, h))); p.boule(r, 0.17, "coeur" if g.random() < 0.7 else "carton_c", 1); p.boule(r + V((0, -0.10, 0)), 0.09, "coeur2", 1)


def merveilles():
    d = Piece("decor", 3)
    for i in range(-9, 10):
        for j in range(-6, 5):
            if abs(i * 0.9 + j * 0.25) < 7.4: d.pierre((i * 1.05 + (j % 2) * 0.1, j * 1.05, -0.12), (0.98, 0.98, 0.16), "allee_b" if (i + j) % 2 else "allee_n", (0, 0, 3 * ((i * j) % 3 - 1)), 0.04, 0.04)
    haie(d, -8.6, -1.9, 5.0, 2.9); haie(d, 2.3, 8.6, 5.0, 2.9)
    for x, y, h, c in ((-4.4, 7.5, 5.4, "champi"), (4.0, 8.0, 6.0, "chat"), (-8.0, 8.0, 4.6, "chat"), (8.2, 7.5, 5.0, "champi")):
        with d.dans(placer(x, y, 0)): champignon(d, 1.9, h, c)
    for x, y, r, h in ((-6.8, 3.4, 1.1, 1.9), (-5.7, 4.0, 0.7, 1.1), (7.0, 3.6, 1.3, 2.6), (5.9, 4.0, 0.6, 1.0)):
        with d.dans(placer(x, y, 0)): champignon(d, r, h, "champi" if r > 0.8 else "chat")
    d.pierre((0.2, 5.4, 0), (3.4, 0.5, 4.4), "haie", chanfrein=0.35); enseigne(d, "coeur", 0.2, 3.45, 0.42, "coeur", 5.1); d.profil([(-0.62, 0), (1.02, 0), (1.02, 2.0), (0.2, 2.7), (-0.62, 2.0)], 5.02, 5.14, "vide", 0.0)
    s = [fait("carte", -4.0, 0.2, soldat_carte, 14), fait("theiere", -0.9, 1.0, theiere, 0, 0, 0.92), fait("chat", 1.9, 0.0, chat_sourire, -6, 0.2, 0.92), fait("chenille", 4.7, 1.1, chenille, -10, 0, 0.84), fait("carte2", -5.7, 1.9, soldat_carte, 20, sorte="pique")]
    image("merveilles", s + heros(-2.0, -1.9), [d.en_objet(C)], MERVEILLES, 6, 20, marge=1.12, decale=(0, 0.55))


def jabberwock():
    p = Piece("jab", 5)
    p.boule((0, 0, 1.9), (1.75, 1.35, 1.35), "jab", 3); p.boule((-0.35, -0.55, 1.75), (1.25, 0.95, 1.05), "jab2", 3); p.boule((1.4, 0.5, 1.6), (1.15, 1.0, 1.0), "jab", 3)
    cou = courbe([(-0.8, -0.3, 2.6), (-1.9, -0.6, 3.9), (-0.9, -0.5, 5.3), (-0.6, -1.0, 6.3), (-1.7, -1.9, 6.35)], 4); m = len(cou); p.tube(cou, [0.92 - 0.52 * min(1.0, k / (m - 5)) for k in range(m)], "jab", 11, 0.0)
    for k in range(1, m - 3): p.pointe(cou[k] + V((0.15, 0.1, 0.1)), cou[k] + V((0.95 - 0.02 * k, 0.35, 0.55)), 0.26, "aile", 4)
    for k in range(0, m - 2, 2): d_ = (cou[k + 1] - cou[k]).normalized(); p.boule(cou[k] - V((0.30, 0.42, 0.1)), (0.42 - 0.012 * k, 0.36 - 0.01 * k, 0.24), "jab2", 1)
    with p.dans(placer(*cou[-1], 0, 0, 34)):      # la tête : une gueule de poisson, de longues incisives, des moustaches
        p.boule((0, 0, 0.12), (0.62, 0.95, 0.52), "jab", 3); p.profil([(-0.5, 0.0), (0.5, 0.0), (0.38, -0.30), (-0.38, -0.30)], -1.55, -0.35, "jab", 0.12)
        with p.dans(placer(0, -0.25, -0.30, 26, 0, 0)): p.profil([(-0.42, 0.0), (0.42, 0.0), (0.30, -0.24), (-0.30, -0.24)], -1.15, 0.1, "jab2", 0.08)
        p.boule((0, -0.75, -0.42), (0.34, 0.45, 0.10), "coeur", 2)
        for s in (-1, 1):
            p.boule((s * 0.42, -0.62, 0.36), (0.20, 0.22, 0.20), "braise", 2); p.boule((s * 0.45, -0.80, 0.36), (0.05, 0.05, 0.15), "vide", 1); p.pointe((s * 0.13, -1.45, -0.18), (s * 0.12, -1.55, -0.72), 0.11, "carton_c", 4)
            for k in range(4): p.pointe((s * (0.44 - 0.02 * k), -1.25 + 0.24 * k, -0.24), (s * (0.44 - 0.02 * k), -1.27 + 0.24 * k, -0.48), 0.07, "carton_c", 4)
            p.tube(courbe([(s * 0.40, -1.30, 0.0), (s * 1.05, -1.55, 0.15), (s * 1.5, -1.35, -0.45)], 3), [0.05] * 6 + [0.01], "aile", 5); p.tube(courbe([(s * 0.24, 0.1, 0.55), (s * 0.55, 0.3, 1.25), (s * 1.15, 0.2, 1.45)], 3), [0.07] * 7, "jab", 6); p.boule((s * 1.15, 0.2, 1.45), 0.15, "braise", 1)
    for s in (-1, 1):      # les ailes déchirées
        o = V((0.5, 0.5, 2.8)); g = V((o.x + s * 2.1 + 0.3, 1.3, 6.0)); q = [V((o.x + s * a + 0.2, b, c)) for a, b, c in ((5.4, 1.6, 5.1), (4.9, 1.7, 3.5), (3.7, 1.7, 2.6), (2.0, 1.4, 2.1))]
        p.tube([o, o.lerp(g, 0.5) + V((s * 0.35, 0, 0.1)), g], [0.32, 0.22, 0.15], "jab", 7)
        for v in q: p.tube([g, g.lerp(v, 0.5) + V((0, 0, 0.25)), v], [0.12, 0.09, 0.03], "jab", 6)
        for a, b in zip(q, q[1:]): c_ = (a + b) / 2; c_ = c_.lerp(g, 0.22); feuille(p, [g, a, c_], "aile", 0.05); feuille(p, [g, c_, b], "aile", 0.05)
        feuille(p, [g, q[-1], o], "aile", 0.05)
        membre(p, [(s * 0.95 - 0.5, -0.7, 2.4), (s * 1.75 - 0.5, -1.35, 1.9), (s * 1.45 - 0.7, -2.0, 0.75)], 0.38, 0.24, "jab")      # les longs bras griffus
        for k in range(4): x = s * 1.45 - 0.7 + 0.30 * (k - 1.5); p.pointe((x, -2.05, 0.72), (x + 0.25 * (k - 1.5), -2.75, 0.06), 0.13, "carton_c", 4)
        membre(p, [(s * 1.05 + 0.5, 0.2, 1.5), (s * 1.65 + 0.4, -0.45, 1.0), (s * 1.35 + 0.4, -0.2, 0.15)], 0.55, 0.30, "jab"); p.boule((s * 1.35 + 0.4, -0.55, 0.14), (0.36, 0.55, 0.18), "jab", 2)
    q = courbe([(1.8, 0.8, 1.5), (3.6, 0.9, 0.7), (5.0, -0.4, 0.45), (4.4, -1.9, 0.35)], 4); p.tube(q, [0.72 - 0.05 * k for k in range(len(q))], "jab", 9)
    for i in range(3): p.disque((-0.55 + 0.0 * i, -1.50 + 0.12 * i, 2.35 - 0.42 * i), 0.13, 0.08, "feuille_or", 10)      # trois boutons de gilet
    return [p.en_objet(C)]


# ------------------------------------------------------------------ 2. le Tombeau du pharaon
def canope(p, tete="chacal"):
    p.tour([(0.0, 0.34), (0.10, 0.42), (0.60, 0.56), (1.05, 0.60), (1.25, 0.48), (1.30, 0.44)], ["bande2", "bande", "bande", "bande", "lapis"], 18)
    for z, r, c in ((0.44, 0.535, "lapis"), (1.02, 0.615, "feuille_or")): p.tour([(z, r), (z + 0.09, r + 0.02)], c, 18)
    p.profil([(-0.17, 0.56), (0.17, 0.56), (0.17, 0.98), (-0.17, 0.98)], -0.62, -0.50, "feuille_or", 0.0)
    for k in range(3): p.pierre((0, -0.63, 0.62 + 0.12 * k), (0.20 - 0.05 * (k % 2), 0.03, 0.05), "lapis", chanfrein=0.0)
    if tete == "chacal":
        p.boule((0, 0, 1.62), (0.38, 0.38, 0.36), "pique", 3); p.tube([(0, -0.15, 1.60), (0, -0.62, 1.50), (0, -0.88, 1.46)], [0.24, 0.15, 0.09], "pique", 8)
        for s in (-1, 1): p.pointe((s * 0.20, 0.06, 1.80), (s * 0.27, 0.10, 2.62), 0.16, "pique", 5); p.boule((s * 0.19, -0.33, 1.70), (0.085, 0.05, 0.05), "ame", 1)
    else:
        p.boule((0, 0, 1.62), (0.40, 0.38, 0.38), "poil2", 3); p.pointe((0, -0.30, 1.62), (0, -0.70, 1.40), 0.16, "feuille_or", 6); p.disque((0, 0.0, 2.38), 0.36, 0.12, "soleil", 18)
        for s in (-1, 1): p.boule((s * 0.20, -0.31, 1.70), (0.08, 0.05, 0.06), "ame", 1); p.tube([(s * 0.22, -0.32, 1.64), (s * 0.27, -0.30, 1.40)], [0.03, 0.01], "lapis", 4)
    p.tour([(1.26, 0.52), (1.34, 0.54), (1.40, 0.44)], ["turquoise", "feuille_or"], 18)
    for x, y in ((-0.2, -0.1), (0.22, 0.05)): p.boule((x * 3.2, y - 0.25, 0.06), (0.20, 0.14, 0.05), "gres2", 1)


def scarabee(p):
    p.boule((0, 0.3, 0.75), (0.86, 1.05, 0.56), "turquoise2", 3)
    for s in (-1, 1):
        with p.dans(placer(s * 0.36, 0.45, 0.92, 0, s * 14, s * -6)): p.boule((0, 0, 0), (0.48, 0.92, 0.42), "turquoise", 3)
        for k, (y, a) in enumerate(((-0.35, -30), (0.25, 5), (0.85, 35))): membre(p, [(s * 0.62, y, 0.62), (s * 1.18, y + 0.012 * a, 0.80), (s * 1.42, y + 0.022 * a, 0.04)], 0.10, 0.05, "feuille_or2")
        p.pointe((s * 0.18, -1.05, 0.62), (s * 0.40, -1.55, 0.86), 0.12, "feuille_or", 5); p.boule((s * 0.34, -0.98, 0.80), 0.11, "ame", 1)
    p.boule((0, -0.62, 0.72), (0.60, 0.42, 0.42), "lapis", 3); p.boule((0, -0.95, 0.62), (0.38, 0.30, 0.28), "feuille_or2", 2)
    p.tube([(0, -0.35, 1.18), (0, 0.5, 1.34), (0, 1.25, 1.0)], [0.035] * 3, "feuille_or", 5)
    p.boule((-0.05, -2.30, 0.98), 0.98, "soleil", 3)
    for k in range(9): a = 2 * math.pi * k / 9; p.pointe((-0.05 + math.cos(a) * 1.02, -2.3, 0.98 + math.sin(a) * 1.02), (-0.05 + math.cos(a) * 1.36, -2.3, 0.98 + math.sin(a) * 1.36), 0.13, "braise", 4)


def momie(p):
    corps = [((-0.24, -0.12, 0.08), (-0.25, -0.05, 0.62), (-0.14, 0, 1.10)), ((0.26, 0.12, 0.08), (0.25, 0.04, 0.62), (0.14, 0, 1.10))]
    for q in corps: p.tube([V(a) for a in q], [0.14, 0.15, 0.19], "bande2", 8); p.boule(V(q[0]) + V((0, -0.08, -0.01)), (0.14, 0.22, 0.09), "bande", 1)
    p.tour([(1.0, 0.26), (1.2, 0.34), (1.6, 0.40), (1.85, 0.36), (2.0, 0.16)], "bande2", 14)
    with p.dans(placer(0, -0.05, 2.25, 8, -6, 0)): p.boule((0, 0, 0), (0.33, 0.33, 0.38), "bande", 3); p.profil([(-0.30, -0.04), (0.30, 0.06), (0.30, 0.17), (-0.30, 0.09)], -0.36, -0.16, "vide", 0.0); p.boule((0.12, -0.36, 0.09), (0.075, 0.04, 0.05), "ame", 1); p.boule((-0.13, -0.36, 0.06), (0.05, 0.04, 0.035), "ame", 1); [p.tube([(-0.32, -0.12, z), (0.0, -0.36, z + 0.06 * s), (0.33, -0.10, z)], [0.03] * 3, "bande2", 4) for z, s in ((-0.16, 1), (0.27, -1))]
    for k in range(6):      # les bandes, de travers
        z = 1.10 + 0.15 * k; r = 0.33 + 0.10 * math.sin(math.pi * (k + 0.6) / 6)
        with p.dans(placer(0, 0, z, 0, (-14, 10, -8, 14, -12, 8)[k], 0)): p.tour([(-0.045, r + 0.01), (0.045, r + 0.01)], "bande", 14)
    membre(p, [(-0.36, 0, 1.82), (-0.80, -0.35, 1.62), (-0.95, -0.95, 1.72)], 0.14, 0.11, "bande"); membre(p, [(0.36, 0, 1.82), (0.78, -0.20, 1.50), (0.95, -0.75, 1.30)], 0.14, 0.11, "bande")
    for q in ([(-0.95, -0.95, 1.72), (-1.55, -1.5, 2.2), (-2.3, -1.6, 1.5), (-2.8, -2.1, 1.75)], [(0.95, -0.75, 1.30), (1.4, -1.2, 0.8), (1.2, -1.6, 0.2), (1.8, -1.8, 0.08)], [(0.1, 0.35, 1.6), (0.7, 0.9, 1.3), (1.0, 1.3, 0.6), (1.7, 1.4, 0.3)]): v = courbe(q, 3); p.tube(v, [0.10] * (len(v) - 1) + [0.03], "bande", 6, 0.0, aplati=0.25)


def signe(p, sorte, x, z, t, c, y):
    """Un signe gravé dans le mur : croix de vie, eau, soleil, œil, oiseau."""
    if sorte == "ankh": p.tube([(x + math.cos(a) * t * 0.36, y, z + t * 0.55 + math.sin(a) * t * 0.46) for a in (2 * math.pi * k / 12 for k in range(13))], [t * 0.13] * 13, c, 5); p.tube([(x, y, z + t * 0.1), (x, y, z - t)], [t * 0.14] * 2, c, 5); p.tube([(x - t * 0.55, y, z - t * 0.05), (x + t * 0.55, y, z - t * 0.05)], [t * 0.13] * 2, c, 5)
    elif sorte == "eau": [p.tube([(x + (k - 3) * t * 0.33, y, z + dz * t + (t * 0.20 if k % 2 else -t * 0.20)) for k in range(7)], [t * 0.10] * 7, c, 4) for dz in (0.55, 0.0, -0.55)]
    elif sorte == "soleil": p.tube([(x + math.cos(a) * t * 0.72, y, z + math.sin(a) * t * 0.72) for a in (2 * math.pi * k / 16 for k in range(17))], [t * 0.12] * 17, c, 5); p.boule((x, y, z), (t * 0.24, 0.04, t * 0.24), c, 1)
    elif sorte == "oeil": p.tube(courbe([(x - t, y, z), (x, y, z + t * 0.62), (x + t, y, z)], 3), [t * 0.10] * 7, c, 5); p.tube(courbe([(x - t, y, z), (x, y, z - t * 0.42), (x + t, y, z)], 3), [t * 0.09] * 7, c, 5); p.boule((x, y, z + t * 0.05), (t * 0.27, 0.04, t * 0.27), c, 1); p.tube([(x + t * 0.1, y, z - t * 0.4), (x + t * 0.25, y, z - t)], [t * 0.09] * 2, c, 4)
    else: p.profil([(x + a * t, z + b * t) for a, b in ((-1.0, -0.35), (-0.2, 0.30), (0.10, 0.85), (0.42, 0.95), (0.80, 0.72), (0.42, 0.62), (0.36, 0.05), (0.05, -0.35), (0.10, -0.95), (-0.10, -0.95), (-0.12, -0.38))], y - 0.02, y + 0.04, c, 0.0)


def oeil_horus(p):
    """Un petit obélisque qui flotte, l'œil gravé tire un rayon."""
    p.tour([(0.55, 0.02), (0.95, 0.34)], "gres2", 4); p.tour([(0.95, 0.40), (1.02, 0.42), (2.60, 0.30), (2.62, 0.34)], ["feuille_or", "gres", "feuille_or"], 4); p.tour([(2.62, 0.34), (3.10, 0.01)], "feuille_or", 4)
    with p.dans(placer(0, 0, 0, 0, 0, 45)):
        pass
    y = -0.40
    p.boule((0, y, 1.98), (0.42, 0.10, 0.22), "ivoire", 3); p.boule((0, y - 0.08, 1.98), (0.16, 0.06, 0.17), "ame", 2); p.boule((0, y - 0.13, 1.98), (0.07, 0.04, 0.09), "vide", 1)
    p.tube(courbe([(-0.52, y - 0.03, 1.96), (0, y - 0.09, 2.26), (0.54, y - 0.03, 1.98)], 3), [0.04, 0.05, 0.06, 0.06, 0.06, 0.05, 0.04], "lapis", 6); p.tube(courbe([(-0.50, y - 0.02, 2.20), (0, y - 0.06, 2.48), (0.58, y - 0.02, 2.24)], 3), [0.03, 0.05, 0.06, 0.06, 0.06, 0.05, 0.03], "lapis", 6)
    p.tube(courbe([(-0.10, y - 0.05, 1.78), (-0.16, y - 0.03, 1.45), (-0.08, y, 1.28)], 2), [0.05, 0.05, 0.04, 0.03, 0.01], "lapis", 5); q = courbe([(0.12, y - 0.05, 1.78), (0.42, y - 0.02, 1.42), (0.72, y, 1.42), (0.70, y, 1.62), (0.56, y, 1.58)], 2); p.tube(q, [0.045] * len(q), "lapis", 5)
    for k in range(3): anneau(p, (0, 0, 0.30 - 0.12 * k), 0.36 - 0.10 * k, 0.03, "ame", "z", 14)


def pharaon():
    d = Piece("decor", 3)
    for i in range(-7, 8):
        for j in range(-4, 4): d.pierre((i * 1.5 + (j % 2) * 0.7, j * 1.35, -0.14), (1.44, 1.29, 0.17), ("gres", "gres2", "gres")[(i * 5 + j * 3) % 3], (0, 0, 0), 0.05, 0.05)
    d.pierre((0, 6.4, 0), (22, 1.0, 4.6), "gres2", chanfrein=0.10); d.pierre((0, 6.2, 4.5), (22.4, 1.6, 0.6), "gres", chanfrein=0.10)
    d.profil([(-1.4, 0), (1.4, 0), (1.15, 3.3), (-1.15, 3.3)], 5.75, 5.95, "vide", 0.0); d.disque((0, 5.35, 5.2), 0.42, 0.12, "soleil", 18)
    for s in (-1, 1): [feuille(d, [(s * 0.42, 5.36, 5.05 + 0.16 * k), (s * (2.3 - 0.35 * k), 5.36, 5.35 + 0.12 * k), (s * (2.2 - 0.35 * k), 5.36, 5.18 + 0.12 * k)], ("lapis", "turquoise", "feuille_or")[k], 0.06) for k in range(3)]
    for x in (-7.4, -4.0, 4.0, 7.4):
        with d.dans(placer(x, 4.6, 0)): d.tour([(0, 0.85), (0.22, 0.85), (0.26, 0.60), (3.2, 0.52), (3.35, 0.62), (3.9, 1.0), (4.0, 1.0)], ["gres3", "gres", "gres", "lapis", "turquoise2", "feuille_or"], 14); [d.tour([(z, 0.60 - 0.02 * i), (z + 0.12, 0.60 - 0.02 * i)], c, 14) for i, (z, c) in enumerate(((0.8, "lapis"), (1.0, "coeur"), (2.6, "turquoise"), (2.85, "feuille_or")))]
    for k, x in enumerate((-6.2, -5.6, -2.7, -2.2, 2.4, 2.95, 5.4, 5.95)):      # les signes gravés
        for j, z in enumerate((1.0, 1.85, 2.7, 3.5)): signe(d, ("ankh", "eau", "oiseau", "oeil", "soleil")[(k * 2 + j * 3) % 5], x, z, 0.24, ("gres3", "lapis", "gres3", "turquoise2")[(k + j) % 4], 5.86)
    s = [fait("canope", -4.4, 0.5, canope, 12, 0, 1.02), fait("canope2", -5.9, 1.9, canope, 18, 0, 0.92, tete="faucon"), fait("momie", -1.5, 0.9, momie, 6, 0, 1.0), fait("scarabee", 2.0, 1.3, scarabee, -26, 0, 0.90), fait("horus", 5.0, 0.7, oeil_horus, -10, 0, 1.02)]
    image("pharaon", s + heros(-3.1, -1.9), [d.en_objet(C)], PHARAON, 6, 22, marge=1.12, decale=(0, 0.25))


def ammout():
    """Ammout la Dévoreuse : crocodile devant, lion au milieu, hippopotame derrière ; la Balance des âmes est plantée sur son dos."""
    p = Piece("ammout", 5)
    p.boule((1.9, 0.6, 2.0), (1.9, 1.55, 1.6), "hippo", 3); p.boule((-0.2, 0, 2.3), (1.7, 1.35, 1.45), "lion", 3)
    for s, x, y in ((-1, 2.4, -0.55), (1, 2.6, 1.8)): p.tube([(x, y, 1.7), (x + 0.1, y - 0.05, 0.9), (x, y - 0.1, 0.2)], [0.75, 0.58, 0.55], "hippo", 10); p.boule((x, y - 0.25, 0.18), (0.62, 0.66, 0.24), "hippo", 2)
    for x, y in ((-1.2, -0.95), (-0.9, 1.0)):
        p.tube([(x, y, 2.2), (x - 0.35, y - 0.15, 1.2), (x - 0.35, y - 0.25, 0.25)], [0.62, 0.42, 0.40], "lion", 9); p.boule((x - 0.40, y - 0.50, 0.22), (0.50, 0.62, 0.28), "lion", 2)
        for k in range(3): p.pointe((x - 0.68 + 0.28 * k, y - 0.95, 0.22), (x - 0.70 + 0.28 * k, y - 1.35, 0.06), 0.11, "ivoire", 4)
    c = V((-1.65, -0.45, 3.0))      # la crinière
    for r, n, l, col in ((1.25, 16, 1.0, "lion2"), (0.95, 13, 0.9, "feuille_or2")):
        for k in range(n): a = 2 * math.pi * k / n; d_ = V((0.18, math.cos(a), math.sin(a))); p.pointe(c + V((0.35 if r > 1 else 0.05, 0, 0)) + d_ * 0.55, c + V((0.75 if r > 1 else 0.35, 0, 0)) + d_ * (0.55 + r), 0.36, col, 5)
    with p.dans(placer(-1.9, -0.6, 3.1, 0, 0, 28)):      # la gueule du crocodile, ouverte vers -X
        p.boule((0, 0, 0.1), (0.90, 0.80, 0.70), "croco", 3)
        for haut, a in ((True, 12), (False, -20)):
            with p.dans(placer(-0.35, 0, 0.12 if haut else -0.12, 0, a, 0)):
                p.ajouter([(0, -0.62, 0), (0, 0.62, 0), (-2.9, 0.34, 0), (-2.9, -0.34, 0), (0, -0.48, 0.55 if haut else -0.34), (0, 0.48, 0.55 if haut else -0.34), (-2.75, 0.24, 0.30 if haut else -0.22), (-2.75, -0.24, 0.30 if haut else -0.22)], [[0, 1, 2, 3], [4, 7, 6, 5], [0, 3, 7, 4], [1, 5, 6, 2], [2, 6, 7, 3], [0, 4, 5, 1]] if haut else [[3, 2, 1, 0], [5, 6, 7, 4], [4, 7, 3, 0], [2, 6, 5, 1], [3, 7, 6, 2], [1, 5, 4, 0]], "croco" if haut else "croco2")
                for s in (-1, 1):
                    for k in range(8): x = -0.45 - 0.31 * k; y = s * (0.58 - 0.030 * k); p.pointe((x, y, 0.02), (x, y, (-0.34 if haut else 0.32) * (1 if k % 2 else 0.7)), 0.09, "ivoire", 4)
                if haut: [p.boule((-2.6, s * 0.14, 0.34), (0.16, 0.12, 0.12), "croco2", 1) for s in (-1, 1)]; [p.pointe((-0.4 - 0.5 * k, s * 0.2, 0.42 - 0.04 * k), (-0.3 - 0.5 * k, s * 0.24, 0.72 - 0.05 * k), 0.13, "croco2", 4) for k in range(4) for s in (-1, 1)]
                else: p.boule((-1.2, 0, 0.06), (1.1, 0.30, 0.08), "coeur", 2)
        for s in (-1, 1): p.boule((-0.42, s * 0.50, 0.72), 0.25, "croco", 2); p.boule((-0.60, s * 0.56, 0.76), (0.13, 0.13, 0.14), "ame", 1)
    p.tube(courbe([(-1.1, -1.25, 2.4), (-1.7, -1.25, 1.75), (-2.0, -0.2, 1.5), (-1.7, 0.9, 1.75), (-1.1, 1.1, 2.4)], 3), [0.20] * 13, "feuille_or", 7, 0.3, aplati=0.6)
    p.tube(courbe([(3.6, 1.2, 1.9), (4.6, 1.5, 1.5), (5.5, 0.8, 0.9), (6.2, -0.4, 0.8)], 3), [0.55 - 0.05 * k for k in range(10)], "croco", 8)
    # la Balance : le mât, le fléau penché, un cœur contre une plume
    p.tube([(0.5, 0.2, 3.3), (0.5, 0.2, 7.2)], [0.20, 0.13], "feuille_or2", 8); p.boule((0.5, 0.2, 7.3), 0.30, "feuille_or", 2)
    with p.dans(placer(0.5, 0.0, 6.9, 0, -13, 0)): p.profil([(-3.1, -0.05), (-3.1, 0.10), (-0.4, 0.26), (0.4, 0.26), (3.1, 0.10), (3.1, -0.05), (0.4, -0.16), (-0.4, -0.16)], -0.12, 0.12, "feuille_or", 0.03)
    for s, z in ((-1, 6.15), (1, 7.55)):
        x = 0.5 + s * 2.95; b = z - 1.9
        for a in (0.5, 2.6, 4.7): p.tube([(x, 0, z), (x + math.cos(a) * 0.95, math.sin(a) * 0.95, b + 0.12)], [0.03, 0.03], "feuille_or2", 4)
        p.tour([(0, 0)], "feuille_or") if False else None
        with p.dans(placer(x, 0, b)): p.tour([(-0.28, 0.25), (-0.12, 0.75), (0.10, 1.05), (0.12, 0.95)], "feuille_or", 18)
        if s < 0: p.boule((x - 0.17, -0.1, b + 0.42), (0.34, 0.32, 0.40), "coeur_v", 2); p.boule((x + 0.20, -0.1, b + 0.44), (0.32, 0.30, 0.38), "coeur_v", 2); p.pointe((x, -0.1, b + 0.45), (x + 0.03, -0.1, b - 0.05), 0.40, "coeur_v", 7)
        else: v = courbe([(x - 0.3, 0, b + 0.1), (x - 0.05, 0, b + 0.8), (x + 0.35, 0, b + 1.5)], 3); p.tube(v, [0.10, 0.26, 0.34, 0.34, 0.30, 0.20, 0.04], "ivoire", 7, 0.0, aplati=0.2); p.tube(v, [0.03] * 7, "feuille_or2", 4)
    return [p.en_objet(C)]


# ------------------------------------------------------------------ 3. Vingt mille lieues sous les mers
def scaphandrier(p):
    for s in (-1, 1): p.tube([(s * 0.24, 0, 0.95), (s * 0.30, 0, 0.50), (s * 0.30, 0, 0.18)], [0.26, 0.23, 0.22], "toile", 9); p.pierre((s * 0.30, -0.10, 0.0), (0.42, 0.68, 0.24), "laiton2", chanfrein=0.06); p.tour([(0, 0)], "toile") if False else None
    p.tour([(0.75, 0.42), (1.0, 0.50), (1.45, 0.52), (1.72, 0.40)], "toile", 14); p.tour([(0.98, 0.52), (1.10, 0.53)], "toile2", 14); p.pierre((0, -0.54, 0.98), (0.26, 0.10, 0.16), "laiton", chanfrein=0.02)
    p.tour([(1.58, 0.62), (1.66, 0.62), (1.82, 0.44), (1.90, 0.44)], ["laiton2", "laiton", "laiton2"], 16); p.boule((0, 0, 2.25), (0.52, 0.52, 0.50), "laiton", 3); p.tour([(2.70, 0.16), (2.80, 0.16), (2.84, 0.08)], "laiton2", 10)
    for y, x, r, rz in ((-0.48, 0, 0.27, 0), (-0.10, 0.46, 0.18, 90), (-0.10, -0.46, 0.18, -90)):
        with p.dans(placer(x, y, 2.27, 0, 0, rz)): anneau(p, (0, 0, 0), r, 0.06, "laiton2", "y", 16); p.disque((0, 0.02, 0), r, 0.05, "hublot", 16, chanfrein=0.0)
        if r > 0.2: [p.tube([(x + dx, y - 0.06, 2.27 - 0.25), (x + dx, y - 0.06, 2.27 + 0.25)], [0.022, 0.022], "laiton2", 4) for dx in (-0.09, 0.09)]
    for k in range(4): a = 2 * math.pi * k / 4 + 0.8; p.boule((math.cos(a) * 0.55, math.sin(a) * 0.55, 1.70), 0.055, "laiton", 1)
    membre(p, [(-0.45, 0, 1.55), (-0.85, -0.10, 1.25), (-0.72, -0.58, 1.20)], 0.21, 0.17, "toile"); membre(p, [(0.45, 0, 1.55), (0.92, -0.05, 1.30), (0.55, -0.72, 1.25)], 0.21, 0.17, "toile")
    for q in ((-0.72, -0.64, 1.20), (0.52, -0.80, 1.25)): p.boule(q, 0.17, "laiton2", 2)
    with p.dans(placer(-0.10, -0.76, 1.24, 0, 84, 0)): p.tube([(0, 0, -1.1), (0, 0, 0.9)], [0.09, 0.09], "fonte", 8, 0.0); p.tube([(0, 0, -1.1), (0, 0, -2.0)], [0.035, 0.035], "acier", 5); p.pointe((0, 0, -1.95), (0, 0, -2.45), 0.12, "acier", 4); [p.pointe((0, 0, -2.10), (s * 0.24, 0, -1.80), 0.05, "acier", 4) for s in (-1, 1)]
    q = courbe([(0.15, 0.48, 2.45), (0.5, 0.9, 3.0), (1.0, 0.9, 3.5), (0.7, 1.0, 4.4)], 3); p.tube(q, [0.075] * len(q), "coeur2", 6)      # le tuyau d'air : on peut le couper
    for x, z, r in ((0.75, 4.55, 0.13), (0.55, 4.85, 0.09), (0.86, 5.0, 0.07)): p.boule((x, 1.0, z), r, "hublot", 1)


def baudroie(p):
    p.boule((0, 0.2, 1.35), (1.05, 1.20, 1.0), "poisson", 3, 0.06); p.boule((0, -0.35, 0.95), (0.92, 0.85, 0.62), "poisson2", 3)
    p.boule((0, -0.92, 1.12), (0.80, 0.36, 0.42), "vide", 3)
    for k in range(9):
        a = math.pi * k / 8; x = math.cos(a) * 0.78; p.pointe((x, -1.02 - 0.22 * math.sin(a), 0.80), (x * 0.96, -1.16 - 0.22 * math.sin(a), 1.22 + 0.14 * (k % 2)), 0.075, "ivoire", 4)
        if 0 < k < 8: p.pointe((x * 0.95, -1.05 - 0.18 * math.sin(a), 1.50), (x * 0.92, -1.14 - 0.18 * math.sin(a), 1.16 - 0.10 * (k % 2)), 0.065, "ivoire", 4)
    p.tube(courbe([(-0.84, -0.95, 0.82), (0, -1.38, 0.72), (0.84, -0.95, 0.82)], 3), [0.13] * 7, "poisson2", 7); p.tube(courbe([(-0.80, -0.95, 1.50), (0, -1.32, 1.62), (0.80, -0.95, 1.50)], 3), [0.12] * 7, "poisson", 7)
    for s in (-1, 1): p.boule((s * 0.60, -0.70, 1.86), (0.16, 0.12, 0.16), "ivoire", 2); p.boule((s * 0.62, -0.81, 1.86), (0.06, 0.05, 0.07), "vide", 1); feuille(p, [(s * 0.95, 0.1, 1.2), (s * 1.7, 0.45, 1.65), (s * 1.75, 0.55, 1.0), (s * 1.35, 0.40, 0.75)], "poisson2", 0.06)
    for k in range(5): p.pointe((0, 0.0 + 0.28 * k, 2.25 - 0.10 * k), (0, 0.25 + 0.30 * k, 2.72 - 0.16 * k), 0.14, "poisson2", 4)
    p.tube([(0, 1.2, 1.35), (0, 1.75, 1.35)], [0.42, 0.22], "poisson", 8); feuille(p, [(0, 1.7, 1.45), (0, 2.45, 2.05), (0, 2.25, 1.35), (0, 2.45, 0.75), (0, 1.7, 1.25)], "poisson2", 0.07)
    q = courbe([(0, -0.45, 2.25), (0, -0.9, 3.2), (0, -1.9, 3.1), (0, -2.15, 2.35)], 3); p.tube(q, [0.07, 0.065, 0.06, 0.055, 0.05, 0.045, 0.04, 0.04, 0.035, 0.03], "poisson2", 6); p.boule((0, -2.15, 2.20), 0.22, "leurre", 2)


def bernard(p):
    """Un bernard-l'ermite qui a pris un vieux canon pour coquille."""
    with p.dans(placer(0.15, 0.35, 1.35, 0, 0, 0) @ placer(0, 0, 0, -14, 0, 0)):
        p.tube([(0, 1.35, 0), (0, 1.10, 0), (0, -0.4, 0), (0, -1.25, 0), (0, -1.45, 0)], [0.44, 0.58, 0.50, 0.40, 0.50], "fonte", 14, 0.0); p.tube([(0, -1.44, 0), (0, -1.47, 0)], [0.31, 0.31], "vide", 14, 0.0); p.boule((0, 1.55, 0), 0.20, "fonte", 2)
        for y in (0.75, 0.05, -0.75): anneau(p, (0, y, 0), 0.52 - 0.06 * (0.75 - y), 0.055, "laiton2", "y", 16)
        for k in range(4): p.boule(((-0.4, 0.35, -0.2, 0.42)[k], (0.4, -0.3, -0.6, 0.6)[k], 0.40), (0.16, 0.16, 0.10), ("corail2", "ivoire")[k % 2], 1)
    p.boule((0, -0.35, 0.72), (0.62, 0.62, 0.42), "crabe", 3)
    for s in (-1, 1):
        p.tube([(s * 0.18, -0.80, 0.85), (s * 0.24, -1.0, 1.22)], [0.05, 0.04], "crabe2", 5); p.boule((s * 0.24, -1.02, 1.28), 0.12, "ivoire", 2); p.boule((s * 0.24, -1.12, 1.29), 0.055, "vide", 1)
        for k in range(3): membre(p, [(s * 0.5, -0.35 + 0.30 * k, 0.65), (s * (1.15 + 0.08 * k), -0.45 + 0.42 * k, 0.90), (s * (1.42 + 0.06 * k), -0.50 + 0.52 * k, 0.03)], 0.13, 0.05, "crabe")
        g = 1.35 if s < 0 else 0.9; membre(p, [(s * 0.45, -0.70, 0.62), (s * 1.02, -1.15, 0.62), (s * 0.80, -1.62, 0.70)], 0.16, 0.14, "crabe")
        with p.dans(placer(s * 0.80, -1.70, 0.72, 0, 0, s * -12) @ Matrix.Scale(g, 4)): p.boule((0, -0.18, 0), (0.28, 0.34, 0.20), "crabe", 2); p.pointe((0.10, -0.38, 0), (0.05, -0.92, 0.04), 0.15, "crabe2", 5); p.pointe((-0.13, -0.38, 0), (-0.16, -0.80, 0.04), 0.11, "crabe2", 5)


def meduse(p):
    p.tour([(1.72, 0.80), (1.76, 0.98), (1.95, 1.0), (2.35, 0.80), (2.65, 0.42), (2.75, 0.06)], ["meduse2", "meduse", "meduse", "meduse", "meduse"], 18)
    for k in range(10): a = 2 * math.pi * k / 10; p.boule((math.cos(a) * 0.92, math.sin(a) * 0.92, 1.78), 0.13, "meduse2", 1)
    for k in range(7):
        a = 2 * math.pi * k / 7; q = courbe([(math.cos(a) * 0.62, math.sin(a) * 0.62, 1.72), (math.cos(a) * 0.78 + 0.14, math.sin(a) * 0.70, 1.15), (math.cos(a) * 0.52 - 0.14, math.sin(a) * 0.55, 0.62), (math.cos(a) * 0.66 + 0.10, math.sin(a) * 0.62, 0.12)], 3); p.tube(q, [0.055 - 0.004 * j for j in range(len(q))], "meduse2", 5)
    for k in range(3): a = 2 * math.pi * k / 3 + 0.4; q = courbe([(math.cos(a) * 0.2, math.sin(a) * 0.2, 1.75), (math.cos(a) * 0.36, math.sin(a) * 0.3, 1.2), (math.cos(a) * 0.12, math.sin(a) * 0.2, 0.72)], 3); p.tube(q, [0.17, 0.19, 0.17, 0.18, 0.14, 0.12, 0.03], "meduse", 7)
    for k in range(6): a = 2 * math.pi * k / 6 + 0.2; p.tube([(math.cos(a) * 0.98, math.sin(a) * 0.98, 1.95), (math.cos(a) * 0.80, math.sin(a) * 0.80, 2.38), (math.cos(a) * 0.40, math.sin(a) * 0.40, 2.69)], [0.03, 0.04, 0.02], "meduse2", 4)


def algue(p, x, y, h, c="algue"):
    for k in range(3): dx = (k - 1) * 0.28; q = courbe([(x + dx, y, 0), (x + dx + 0.22, y, h * 0.35), (x + dx - 0.18, y, h * 0.7), (x + dx + 0.16, y, h * (1 - 0.14 * k))], 3); p.tube(q, [0.10, 0.17, 0.20, 0.20, 0.20, 0.19, 0.17, 0.14, 0.09, 0.02], c, 5, 0.0, aplati=0.3)


def corail(p, x, y, t, c):
    g = random.Random(int(x * 10 + y))
    for k in range(5): a = g.uniform(-0.8, 0.8); b = V((x + math.sin(a) * t * 0.7, y + g.uniform(-0.2, 0.2), t * g.uniform(0.7, 1.1))); p.tube([(x, y, 0), V((x, y, 0)).lerp(b, 0.5) + V((0.1 * a, 0, 0)), b], [0.16 * t, 0.12 * t, 0.09 * t], c, 6, 0.5); m = V((x, y, 0)).lerp(b, 0.6); p.tube([m, m + V((g.uniform(-0.3, 0.3), 0, 0.3)) * t], [0.09 * t, 0.06 * t], c, 5, 0.5)


def fond_marin(d, large=9.0):
    g = random.Random(3)
    for k in range(34): x, y = g.uniform(-large, large), g.uniform(-5, 5); au_sol(d, [(math.cos(a) * r, math.sin(a) * r * 0.6) for a, r in ((j * 0.7, g.uniform(0.6, 1.1)) for j in range(9))], 0.01 + 0.0006 * k, ("roche", "roche2")[k % 2], x, y)
    for x, y, h in ((-7.6, 3.2, 3.6), (-6.7, 4.2, 2.8), (7.6, 3.4, 3.8), (6.6, 4.4, 2.6), (-2.6, 5.2, 2.2), (3.2, 5.4, 2.4)): algue(d, x, y, h)
    for x, y, t, c in ((-5.4, 4.0, 1.2, "corail"), (5.6, 3.7, 1.3, "corail2"), (-8.2, 0.9, 1.0, "corail2"), (8.4, 0.6, 1.1, "corail"), (1.4, 5.4, 1.0, "corail")): corail(d, x, y, t, c)


def abysses():
    d = Piece("decor", 3); fond_marin(d)
    d.disque((0, 6.7, 2.2), 2.3, 0.3, "fonte", 22, chanfrein=0.05); anneau(d, (0, 6.45, 2.2), 1.5, 0.16, "laiton", "y", 22); d.disque((0, 6.50, 2.2), 1.4, 0.1, "hublot", 22, chanfrein=0.0)
    for k in range(10): a = 2 * math.pi * k / 10; d.boule((math.cos(a) * 1.95, 6.42, 2.2 + math.sin(a) * 1.95), 0.15, "laiton", 1)
    s = [fait("scaph", -4.4, 0.3, scaphandrier, 12, 0, 0.98), fait("baudroie", -1.0, 1.0, baudroie, 6, 0.35, 0.92), fait("bernard", 2.1, 0.5, bernard, -10, 0, 0.92), fait("meduse", 5.0, 0.8, meduse, -8, 0.35, 0.95)]
    image("abysses", s + heros(-2.7, -1.9), [d.en_objet(C)], ABYSSES, 6, 22, marge=1.10, decale=(0, 0.1))


def kraken():
    """Le Kraken : une pieuvre géante qui porte une épave de galion comme un casque."""
    p = Piece("kraken", 6)
    p.boule((0, 0, 2.0), (2.1, 1.8, 1.7), "kraken", 3, 0.04); p.boule((0, 0.4, 3.0), (1.9, 1.7, 1.6), "kraken", 3)
    for s in (-1, 1): p.boule((s * 1.05, -1.45, 2.35), (0.56, 0.36, 0.44), "ivoire", 3); p.boule((s * 1.02, -1.72, 2.33), (0.36, 0.18, 0.17), "vide", 2); p.boule((s * 1.02, -1.82, 2.33), (0.16, 0.10, 0.08), "braise", 1); p.tube(courbe([(s * 0.42, -1.72, 2.66), (s * 1.05, -1.82, 2.92), (s * 1.66, -1.45, 2.66)], 2), [0.10, 0.20, 0.22, 0.18, 0.10], "kraken", 7)
    # l'épave : la coque renversée sur la tête, la proue vers l'avant, un mât brisé
    ry, n = 3.1, 9
    def coque(u, a, e=0.0): w = (1.55 + e) * math.sqrt(max(0.02, 1 - (abs(u) ** 2.4))); return V((math.sin(a) * w * 1.35, u * ry - 0.2 - (0.35 if u < -0.8 else 0), 3.55 + 0.5 * u * u + (math.cos(a) * w * 1.15 if math.cos(a) > -0.2 else -0.23 * w)))
    for i in range(n * 2):
        u0, u1 = -1 + i / n, -1 + (i + 1) / n
        for j in range(8):
            a0, a1 = math.radians(-100 + 25 * j), math.radians(-100 + 25 * (j + 1))
            if (i, j) in ((7, 5), (8, 5), (8, 6), (12, 2), (13, 2), (4, 1)): continue
            p.ajouter([coque(u0, a0), coque(u0, a1), coque(u1, a1), coque(u1, a0), coque(u0, a0, 0.13), coque(u0, a1, 0.13), coque(u1, a1, 0.13), coque(u1, a0, 0.13)], [[0, 1, 2, 3], [7, 6, 5, 4], [4, 5, 1, 0], [6, 7, 3, 2], [5, 6, 2, 1], [7, 4, 0, 3]], ("epave", "epave2")[(j + i // 3) % 2])
    p.tube([coque(u / 9, 0, 0.18) for u in range(-9, 10)], [0.15] * 19, "epave", 6); p.tube([(0, -3.4, 4.3), (0, -4.7, 5.0)], [0.20, 0.08], "epave2", 7)
    p.tube([(0.2, 0.6, 5.3), (0.9, 0.8, 8.0)], [0.20, 0.13], "epave2", 8); p.tube([(-0.7, 0.5, 7.0), (2.2, 0.9, 7.5)], [0.09, 0.09], "epave", 6); feuille(p, [(-0.5, 0.45, 6.9), (2.0, 0.8, 7.35), (1.9, 0.75, 6.2), (1.35, 0.7, 6.5), (0.9, 0.65, 5.9), (0.3, 0.6, 6.3), (-0.3, 0.5, 5.8)], "voile", 0.05)
    for k, (a, l, leve) in enumerate(((-158, 5.4, 1.2), (-128, 4.6, 3.4), (-100, 3.4, 0.3), (-72, 4.0, 0.3), (-44, 4.9, 3.8), (-16, 5.6, 1.4), (18, 5.0, 2.2), (162, 5.0, 2.4))):      # huit bras
        t = math.radians(a); d_ = V((math.cos(t), math.sin(t), 0)); c_ = V((-d_.y, d_.x, 0)) * (1 if k % 2 else -1)
        q = courbe([d_ * 1.2 + V((0, 0, 1.0)), d_ * (l * 0.55) + V((0, 0, 0.35)), d_ * (l * 0.85) + c_ * 0.5 + V((0, 0, 0.4 + leve * 0.45)), d_ * l + c_ * 1.2 + V((0, 0, 0.4 + leve)), d_ * (l * 0.90) + c_ * 1.7 + V((0, 0, 0.35 + leve * 0.9))], 4); m = len(q); r = [0.62 * (1 - k_ / (m - 1)) ** 0.8 + 0.06 for k_ in range(m)]; p.tube(q, r, "kraken", 9, 0.4)
        for i in range(3, m - 1): p.boule(q[i] + V((0, -r[i] * 0.72, 0.10 if leve < 1 else 0)), (r[i] * 0.42, r[i] * 0.35, r[i] * 0.42), "kraken2", 1)
    return [p.en_objet(C)]


# ------------------------------------------------------------------ 4. le Bestiaire enluminé
def escargot(p):
    q = courbe([(1.35, 0, 0.12), (0.5, 0, 0.22), (-0.5, 0, 0.25), (-1.05, 0, 0.75), (-1.15, 0, 1.45)], 3); p.tube(q, [0.10, 0.20, 0.28, 0.32, 0.34, 0.34, 0.33, 0.32, 0.30, 0.29, 0.28, 0.27, 0.27], "poil2", 9)
    n = 44      # la coquille en spirale
    s_ = [V((0.35 + math.cos(a) * r, 0, 1.18 + math.sin(a) * r)) for a, r in ((-1.9 + k * 0.36, 0.92 * (0.945 ** k)) for k in range(n))]; p.tube(s_, [0.46 * (0.945 ** k) + 0.02 for k in range(n)], "outremer", 9)
    for k in range(0, 24, 2): p.tube([s_[k] + V((0, -0.46 * 0.945 ** k * 0.9, 0)), s_[k + 1] + V((0, -0.46 * 0.945 ** (k + 1) * 0.9, 0))], [0.05 * 0.96 ** k] * 2, "feuille_or", 5)
    with p.dans(placer(-1.18, 0, 1.62)):      # le heaume
        p.tour([(-0.22, 0.30), (0.15, 0.33), (0.36, 0.25), (0.46, 0.05)], "acier2", 12); p.pierre((-0.24, 0, 0.02), (0.22, 0.52, 0.06), "vide", chanfrein=0.0); [p.pierre((-0.26, y, -0.14), (0.16, 0.05, 0.10), "vide", chanfrein=0.0) for y in (-0.12, 0, 0.12)]
        for s in (-1, 1): p.tube(courbe([(-0.10, s * 0.12, 0.38), (-0.25, s * 0.20, 0.75), (-0.42, s * 0.26, 0.85)], 2), [0.05] * 5, "poil2", 5); p.boule((-0.44, s * 0.26, 0.86), 0.09, "encre_b", 1)
        p.tube(courbe([(0.05, 0, 0.45), (0.35, 0, 0.85), (0.85, 0, 0.70)], 3), [0.05, 0.12, 0.15, 0.16, 0.14, 0.10, 0.02], "minium", 6)
    with p.dans(placer(-0.55, -0.55, 1.10, 0, -86, 0)): p.tour([(-1.2, 0.07), (0.05, 0.10), (0.12, 0.30), (0.20, 0.10), (3.0, 0.035)], ["minium", "acier2", "acier2", "ivoire"], 9)


def lapin(p):
    for s in (-1, 1): p.boule((s * 0.30, -0.20, 0.13), (0.17, 0.42, 0.13), "poil", 2); p.boule((s * 0.32, 0.08, 0.48), (0.26, 0.34, 0.36), "poil", 2)
    p.tour([(0.40, 0.42), (0.75, 0.46), (1.15, 0.36), (1.42, 0.22)], ["minium", "minium", "minium2"], 14); p.boule((0, 0.45, 0.62), 0.19, "poil2", 2); p.tour([(0.76, 0.47), (0.85, 0.46)], "encre_b", 14)
    p.boule((0, -0.10, 1.72), (0.35, 0.40, 0.34), "poil", 3); p.boule((0, -0.40, 1.62), (0.20, 0.17, 0.15), "poil2", 2); p.boule((0, -0.55, 1.68), (0.055, 0.04, 0.04), "encre_b", 1)
    for s in (-1, 1):
        q = courbe([(s * 0.13, 0.02, 1.95), (s * 0.22, 0.10, 2.45), (s * 0.40, 0.18 if s > 0 else 0.0, 2.95 if s < 0 else 2.70)], 3); p.tube(q, [0.09, 0.13, 0.15, 0.15, 0.13, 0.10, 0.03], "poil", 7, 0.0, aplati=0.55); p.boule((s * 0.20, -0.38, 1.82), (0.055, 0.05, 0.085), "encre_b", 1); p.tube([(s * 0.10, -0.46, 1.98), (s * 0.30, -0.36, 1.92)], [0.03, 0.03], "encre_b", 4)
    membre(p, [(-0.32, 0, 1.28), (-0.62, -0.25, 1.05), (-0.42, -0.62, 1.12)], 0.11, 0.09, "poil"); membre(p, [(0.32, 0, 1.28), (0.66, -0.22, 1.18), (0.42, -0.60, 1.42)], 0.11, 0.09, "poil")
    with p.dans(placer(0.02, -0.66, 1.28, 0, 52, 0)):
        p.tube([(0, 0, -1.1), (0, 0, 1.25)], [0.05, 0.05], "bure", 6, 0.0); p.profil([(0.02, 0.62), (-0.42, 0.40), (-0.66, 0.62), (-0.74, 0.90), (-0.66, 1.18), (-0.42, 1.38), (0.02, 1.10)], -0.05, 0.05, "acier", 0.02); p.profil([(0.02, 0.70), (0.30, 0.86), (0.02, 1.02)], -0.05, 0.05, "acier2", 0.0)


def copiste(p):
    """Le Copiste : une bure sans visage, une plume plus grande que lui ; ce qu'il dessine devient vrai."""
    p.tour([(0.0, 0.62), (0.12, 0.64), (0.80, 0.46), (1.40, 0.40), (1.68, 0.26)], "bure", 16); p.tube([(-0.42, -0.10, 0.92), (0, -0.50, 0.86), (0.42, -0.10, 0.92)], [0.05] * 3, "poil2", 5); p.tube([(0.12, -0.50, 0.86), (0.14, -0.56, 0.35)], [0.04, 0.03], "poil2", 5)
    p.boule((0, 0.02, 1.92), (0.40, 0.42, 0.44), "bure", 3); p.boule((0, -0.20, 1.88), (0.29, 0.26, 0.32), "vide", 3); p.pointe((0, 0.20, 2.05), (0.05, 0.62, 2.30), 0.28, "bure", 6); [p.boule((s * 0.10, -0.44, 1.92), (0.045, 0.03, 0.06), "feuille_or", 1) for s in (-1, 1)]
    q = membre(p, [(-0.34, 0, 1.45), (-0.72, -0.20, 1.20), (-0.70, -0.62, 1.15)], 0.17, 0.24, "bure"); p.boule((-0.70, -0.70, 1.16), 0.11, "poil2", 2)
    membre(p, [(0.34, 0, 1.45), (0.72, -0.10, 1.12), (0.62, -0.56, 1.02)], 0.17, 0.24, "bure"); p.boule((0.62, -0.64, 1.02), 0.11, "poil2", 2)
    with p.dans(placer(0.62, -0.72, 1.02, 12, 6, 0)): p.pierre((0, 0, -0.06), (0.78, 0.10, 0.62), "encre_c", (-70, 0, 0), 0.02); p.pierre((0, -0.02, 0.0), (0.68, 0.06, 0.54), "ivoire", (-70, 0, 0), 0.0)
    a, b = V((-1.05, -1.10, 0.05)), V((-0.10, 0.10, 3.15)); d_ = (b - a).normalized(); n = d_.cross(V((0, -1, 0.2))).normalized(); p.tube([a, a.lerp(b, 0.2), b], [0.015, 0.045, 0.02], "ivoire", 6)
    for s, r in ((-1, 0.42), (1, 0.34)):      # la grande plume
        for k in range(8): u = 0.34 + 0.08 * k; w = r * math.sin(math.pi * (0.18 + 0.80 * k / 8)) + 0.05; v = a.lerp(b, u); feuille(p, [v, a.lerp(b, u + 0.085), a.lerp(b, u + 0.12) + n * s * w, a.lerp(b, u + 0.02) + n * s * w * 0.95], "outremer" if k % 3 else "outremer2", 0.03)
    q = [V((-1.05 + 0.13 * k - 0.9, -1.35 + 0.22 * math.sin(k * 0.9), 0.05)) for k in range(9)]; p.tube(q, [0.02, 0.05, 0.06, 0.05, 0.06, 0.07, 0.05, 0.05, 0.03], "encre_b", 5)


def grylle(p):
    """Le Grylle : une tête posée sur deux jambes, comme dans les marges des vrais manuscrits."""
    p.boule((0, 0, 1.35), (0.74, 0.70, 0.78), "rose_g", 3)
    for s in (-1, 1): membre(p, [(s * 0.32, 0, 0.75), (s * 0.40, -0.12, 0.42), (s * 0.36, 0.05, 0.10)], 0.17, 0.10, "outremer"); p.pointe((s * 0.36, 0.05, 0.06), (s * 0.42, -0.62, 0.10), 0.14, "encre_b", 5); p.boule((s * 0.27, -0.60, 1.55), (0.14, 0.08, 0.10), "ivoire", 2); p.boule((s * 0.25, -0.67, 1.54), (0.05, 0.04, 0.06), "encre_b", 1); p.tube([(s * 0.10, -0.68, 1.72), (s * 0.46, -0.54, 1.80)], [0.045, 0.03], "encre_b", 5); p.boule((s * 0.74, 0, 1.35), (0.10, 0.18, 0.22), "rose_g", 2)
    p.pointe((0, -0.60, 1.52), (0, -1.10, 1.28), 0.16, "rose_g", 6); p.profil([(-0.42, 1.10), (0.42, 1.10), (0.30, 0.86), (-0.30, 0.86)], -0.70, -0.45, "vide", 0.0); [p.pierre((-0.30 + 0.15 * k, -0.71, 1.00), (0.12, 0.06, 0.10), "ivoire", chanfrein=0.0) for k in range(5)]
    p.tour([(1.86, 0.62), (1.96, 0.70), (2.06, 0.62)], "vert_g", 14)
    for s in (-1, 1): q = courbe([(s * 0.35, 0, 1.98), (s * 0.80, 0, 2.55), (s * 1.25, 0, 2.15), (s * 1.30, -0.05, 1.75)], 3); p.tube(q, [0.30, 0.27, 0.24, 0.21, 0.18, 0.15, 0.12, 0.09, 0.07, 0.05], "minium" if s < 0 else "vert_g", 7); p.boule(q[-1], 0.11, "feuille_or", 2)
    q = courbe([(0, 0.6, 1.1), (0.3, 1.2, 0.9), (0.9, 1.3, 1.4), (1.2, 1.2, 2.0)], 3); p.tube(q, [0.12] * 9 + [0.05], "vert_g", 6); p.pointe(q[-1], q[-1] + V((0.10, 0, 0.42)), 0.17, "feuille_or", 4)


def rinceau(p, pts, couleur="vert_g", fleurs=True, r=0.09, y=0.0):
    """Une tige qui s'enroule, avec ses feuilles et ses boutons d'or."""
    q = courbe(pts, 4); p.tube(q, [r] * len(q), couleur, 6)
    for i in range(1, len(q) - 1, 2):
        d_ = (q[i + 1] - q[i - 1]).normalized(); n = d_.cross(V((0, 1, 0))).normalized() * (1 if (i // 2) % 2 else -1); o = q[i]; w = d_ * r * 1.5; b = o + n * r * 5.2 + d_ * r * 4.0; feuille(p, [o, o + n * r * 2.4 - w * 0.2, b, o + n * r * 1.2 + w * 2.0], ("vert_g2", "vert_g2", "minium")[(i // 2) % 3], 0.05)
        if fleurs and i % 4 == 1: p.tube([q[i], q[i] - n * r * 2.4], [r * 0.4, r * 0.3], couleur, 4); p.boule(q[i] - n * r * 2.7, r * 0.85, "feuille_or", 1)


def bestiaire():
    d = Piece("page", 3); cadre = ((-8.6, 0), (8.6, 0))
    for x in (-8.4, 8.4): au_sol(d, [(-0.10, -4.6), (0.10, -4.6), (0.10, 4.6), (-0.10, 4.6)], 0.02, "minium2", x, 0.6); au_sol(d, [(-0.05, -4.6), (0.05, -4.6), (0.05, 4.6), (-0.05, 4.6)], 0.02, "outremer", x * 0.96, 0.6)
    for k in range(7): au_sol(d, [(-7.8, -0.02), (7.8, -0.02), (7.8, 0.02), (-7.8, 0.02)], 0.02, "encre_c", 0, -3.4 + 1.25 * k)
    g = random.Random(8)      # le texte, à l'encre, sur les lignes du sol
    for k in range(6):
        x = -7.4
        while x < 7.2:
            l = g.uniform(0.35, 1.2)
            if g.random() < 0.72: au_sol(d, [(0, 0), (l, 0), (l, 0.26), (0, 0.26)], 0.022, "parchemin2", x, -3.3 + 1.25 * k); [au_sol(d, [(0, 0), (0.05, 0), (0.05, 0.30 + 0.12 * (j % 3 == 0)), (0, 0.30 + 0.12 * (j % 3 == 0))], 0.026, "encre_c", x + 0.10 * j, -3.3 + 1.25 * k) for j in range(int(l / 0.10)) if (j * 7 + k) % 5]
            x += l + 0.28
    d.pierre((-5.4, 5.2, 0), (3.6, 0.5, 4.2), "outremer", chanfrein=0.06); d.pierre((-5.4, 4.92, 0.18), (3.24, 0.1, 3.84), "feuille_or", chanfrein=0.0)      # une lettrine debout, en guise de porte
    d.couronne([(-5.4 + math.cos(2 * math.pi * k / 24) * 1.38, 2.1 + math.sin(2 * math.pi * k / 24) * 1.55) for k in range(24)], [(-5.4 + math.cos(2 * math.pi * k / 24) * 0.80, 2.1 + math.sin(2 * math.pi * k / 24) * 1.05) for k in range(24)], 4.70, 4.90, "minium")
    rinceau(d, [(-3.4, 5.0, 0.3), (-2.0, 5.0, 1.4), (-0.4, 5.0, 0.7), (1.0, 5.0, 1.9), (2.6, 5.0, 0.9), (4.2, 5.0, 2.3), (6.0, 5.0, 1.1), (7.2, 5.0, 2.6), (6.4, 5.0, 3.3)], r=0.15)
    s = [fait("escargot", -4.5, 0.5, escargot, 10, 0, 1.0), fait("lapin", -1.5, 0.8, lapin, 8, 0, 1.05), fait("copiste", 1.9, 0.5, copiste, -8, 0, 1.08), fait("grylle", 4.9, 0.6, grylle, -12, 0, 1.05)]
    image("bestiaire", s + heros(-3.0, -1.9), [d.en_objet(C)], ENLUMINE, 6, 24, marge=1.12, decale=(0, 0.15))


def lettrine():
    """La Lettrine : un S majuscule de six mètres, à la feuille d'or, qui se déroule : c'était un dragon."""
    p = Piece("lettrine", 7)
    q = courbe([(5.6, -1.9, 0.5), (4.0, -2.3, 0.45), (2.4, -1.0, 0.75), (0.2, 0, 1.0), (-2.0, 0, 1.6), (-2.1, 0, 3.0), (-0.2, 0, 3.7), (1.7, 0, 4.5), (1.8, 0, 6.0), (0.2, 0, 6.9), (-1.7, -0.3, 6.6), (-2.7, -1.0, 5.7)], 5); m = len(q)
    r = [0.12 + 0.62 * min(1.0, k / 16) - 0.20 * max(0.0, (k - m + 12) / 12) for k in range(m)]; p.tube(q, r, "outremer", 11)
    for k in range(6, m - 3): p.pointe(q[k] + V((0, -0.0, 0)) + (q[min(k + 1, m - 1)] - q[k - 1]).cross(V((0, 1, 0))).normalized() * r[k] * 0.8, q[k] + (q[min(k + 1, m - 1)] - q[k - 1]).cross(V((0, 1, 0))).normalized() * (r[k] + 0.42), 0.20, "minium", 4)
    for k in range(4, m - 2): p.boule(q[k] + V((0, -r[k] * 0.82, 0)), (r[k] * 0.58, r[k] * 0.25, r[k] * 0.36), "feuille_or", 1)
    with p.dans(placer(*q[-1], 0, -26, 8)):      # la tête, gueule ouverte vers -X
        p.boule((-0.10, 0, 0.05), (0.72, 0.56, 0.52), "outremer", 3)
        for haut, a in ((True, 14), (False, -22)):
            with p.dans(placer(-0.4, 0, 0.02, 0, a, 0)):
                s_ = 1 if haut else -1; p.tube([(0, 0, s_ * 0.14), (-0.8, 0, s_ * 0.16), (-1.55, 0, s_ * 0.18)], [0.40, 0.29, 0.17], "outremer" if haut else "outremer2", 8, 0.5, aplati=0.62)
                for k in range(5):
                    for t in (-1, 1): p.pointe((-0.45 - 0.24 * k, t * (0.28 - 0.03 * k), s_ * 0.04), (-0.47 - 0.24 * k, t * (0.28 - 0.03 * k), -s_ * 0.24), 0.07, "ivoire", 4)
        for t in (-1, 1): p.boule((-0.42, t * 0.36, 0.34), (0.17, 0.12, 0.14), "ivoire", 2); p.boule((-0.50, t * 0.43, 0.34), (0.06, 0.06, 0.10), "vide", 1); p.tube(courbe([(0.10, t * 0.30, 0.42), (0.75, t * 0.55, 0.95), (1.35, t * 0.50, 0.75)], 3), [0.14, 0.13, 0.12, 0.10, 0.08, 0.05, 0.01], "feuille_or", 6)
        v = courbe([(-1.2, 0, 0.0), (-2.0, 0, -0.10), (-2.5, 0, 0.35), (-3.1, 0, 0.10)], 3); p.tube(v, [0.10] * 9 + [0.02], "minium", 6); [p.pointe(v[-1], v[-1] + V((-0.35, 0, dz)), 0.08, "minium", 4) for dz in (-0.28, 0.28)]
    for s, base in ((1, V((-0.6, 0.1, 3.6))),):      # une aile, repliée comme un ornement
        g = base + V((-1.2, 0.8, 2.0)); b = [V((-5.0, 1.3, 5.2)), V((-5.3, 1.3, 3.7)), V((-4.4, 1.2, 2.4)), V((-2.6, 0.9, 2.0))]; p.tube([base, g], [0.24, 0.15], "minium", 7)
        for v in b: p.tube([g, g.lerp(v, 0.5) + V((0, 0, 0.2)), v], [0.13, 0.10, 0.03], "minium", 6)
        for a, c in zip(b, b[1:]): m_ = ((a + c) / 2).lerp(g, 0.2); feuille(p, [g, a, m_], "vert_g", 0.05); feuille(p, [g, m_, c], "vert_g", 0.05)
    rinceau(p, [(1.9, 0.2, 5.2), (3.4, 0.2, 6.1), (4.6, 0.2, 5.2), (3.9, 0.2, 4.3), (3.3, 0.2, 4.9)], r=0.13); rinceau(p, [(-2.0, 0.2, 1.8), (-3.6, 0.2, 0.7), (-4.8, 0.2, 1.4), (-4.3, 0.2, 2.2), (-3.7, 0.2, 1.7)], r=0.13); rinceau(p, [(0.4, 0.3, 7.3), (1.4, 0.3, 8.1), (2.5, 0.3, 7.7), (2.3, 0.3, 6.9)], r=0.12)
    d = Piece("cadre", 2); d.pierre((0.1, 1.9, 0), (8.2, 0.4, 8.6), "minium2", chanfrein=0.08); d.pierre((0.1, 1.66, 0.35), (7.5, 0.1, 7.9), "feuille_or2", chanfrein=0.0)      # le cadre d'or d'où elle sort, fendu
    return [p.en_objet(C)], [d.en_objet(C)]


# ------------------------------------------------------------------ les Arcanes : les grandes cartes en ennemis
def pendu(p):
    for s in (-1, 1): p.tube([(s * 1.0, 0.35, 0), (s * 0.95, 0.35, 1.6), (s * 0.92, 0.35, 3.5)], [0.13, 0.12, 0.11], "bois", 7); [p.pointe((s * 0.95, 0.35, z), (s * (1.30 if z != 2.2 else 0.7), 0.30, z + 0.28), 0.07, "bois2", 4) for z in (1.1, 2.2, 2.9)]
    p.tube([(-1.2, 0.35, 3.5), (1.2, 0.35, 3.45)], [0.12, 0.12], "bois", 7)
    with p.dans(placer(0, 0.1, 3.45, 0, 7, 0)):
        p.tube([(0, 0, 0), (0, 0, -0.55)], [0.035, 0.035], "carte", 5); p.tube([(0, 0, -0.55), (0, 0, -1.30)], [0.10, 0.15], "vermillon2", 8); p.tube([(0.06, -0.02, -1.25), (0.52, -0.10, -1.02), (0.02, -0.16, -0.92)], [0.14, 0.12, 0.09], "nuit2", 8)
        p.tour([(-2.15, 0.22), (-1.95, 0.32), (-1.55, 0.30), (-1.25, 0.24)][::1], "nuit2", 12); p.tour([(-1.40, 0.31), (-1.30, 0.31)], "dore", 12); p.boule((0, 0, -2.42), (0.27, 0.27, 0.31), "ivoire", 3); anneau(p, (0, 0, -2.45), 0.48, 0.045, "feu2", "z", 18); p.pointe((0, 0, -2.62), (0.04, -0.02, -2.95), 0.20, "bois2", 6)
        for s in (-1, 1): p.tube([(s * 0.12, -0.26, -2.46), (s * 0.06, -0.28, -2.40)], [0.03, 0.03], "encre", 4); p.tube(courbe([(s * 0.30, 0, -2.0), (s * 0.62, -0.1, -2.35), (s * 0.50, -0.15, -2.85)], 2), [0.10, 0.09, 0.08, 0.075, 0.07], "nuit2", 7); p.disque((s * 0.50, -0.18, -3.0), 0.12, 0.05, "dore", 12)


def roue_fortune(p):
    with p.dans(placer(0, 0, 1.55)):
        anneau(p, (0, 0, 0), 1.32, 0.15, "dore", "y", 26, 7); anneau(p, (0, 0, 0), 0.62, 0.08, "dore2", "y", 20); p.disque((0, 0, 0), 0.26, 0.34, "dore", 14)
        for k in range(8): a = 2 * math.pi * k / 8; p.tube([(math.cos(a) * 0.2, 0, math.sin(a) * 0.2), (math.cos(a) * 1.32, 0, math.sin(a) * 1.32)], [0.06, 0.06], "dore2", 5); p.pierre((math.cos(a + 0.39) * 1.02, -0.04, math.sin(a + 0.39) * 1.02 - 0.16), (0.30, 0.06, 0.32), ("vermillon", "acier2", "p_vert2", "nuit2")[k % 4], chanfrein=0.03)
        p.boule((0, -0.24, 0), (0.17, 0.08, 0.17), "feu2", 2)
        for k in range(12): a = 2 * math.pi * k / 12; p.pointe((math.cos(a) * 1.44, 0, math.sin(a) * 1.44), (math.cos(a) * 1.72, 0, math.sin(a) * 1.72), 0.09, "dore2", 4)
        # le sphinx en haut, une lame à la patte
        p.boule((0, 0.05, 1.72), (0.34, 0.24, 0.22), "nuit2", 2); p.boule((-0.22, -0.02, 2.05), (0.18, 0.18, 0.20), "ivoire", 2); p.tour([(0, 0)], "dore") if False else None; p.pointe((-0.22, 0, 2.12), (-0.22, 0, 2.52), 0.20, "nuit2", 4); p.tube([(0.10, -0.1, 1.80), (-0.10, -0.2, 2.72)], [0.04, 0.02], "acier", 4)
        q = courbe([(1.3, -0.1, 0.9), (1.75, -0.1, 0.2), (1.45, -0.1, -0.5), (1.85, -0.1, -1.0)], 3); p.tube(q, [0.03, 0.08, 0.11, 0.12, 0.12, 0.12, 0.11, 0.10, 0.12, 0.09], "p_vert2", 7)


def ermite(p):
    p.tour([(0.0, 0.80), (0.10, 0.82), (0.9, 0.52), (1.6, 0.36), (1.95, 0.28)], "nuit2", 16); p.tour([(0.10, 0.83), (0.20, 0.80)], "dore2", 16)
    for k in range(9): a = 2 * math.pi * k / 9 + 0.3; p.etoile((math.cos(a) * 0.66, math.sin(a) * 0.66 - 0.04, 0.55 + 0.3 * (k % 2)), 0.09, 0.03, "lune", 5, 0.45)
    p.boule((0, 0, 2.25), (0.40, 0.42, 0.46), "nuit2", 3); p.boule((0, -0.22, 2.20), (0.29, 0.26, 0.33), "vide", 3); p.pointe((0, 0.15, 2.45), (0.10, 0.55, 2.95), 0.26, "nuit2", 6); p.tube(courbe([(0, -0.42, 2.05), (0.05, -0.62, 1.55), (-0.04, -0.62, 0.95)], 2), [0.20, 0.22, 0.17, 0.10, 0.02], "carte", 7, 0.0, aplati=0.5); [p.boule((s * 0.10, -0.46, 2.27), (0.05, 0.03, 0.03), "feu2", 1) for s in (-1, 1)]
    membre(p, [(-0.32, 0, 1.75), (-0.85, -0.30, 1.75), (-1.05, -0.75, 2.10)], 0.17, 0.22, "nuit2"); p.boule((-1.08, -0.84, 2.18), 0.10, "ivoire", 2)
    with p.dans(placer(-1.10, -0.88, 1.28)): p.tube([(0, 0, 0.78), (0, 0, 0.95)], [0.02, 0.02], "dore2", 4); p.tour([(0.0, 0.24), (0.07, 0.24)], "dore2", 6); p.tour([(0.62, 0.27), (0.80, 0.05)], "dore2", 6); p.etoile((0, 0, 0.34), 0.25, 0.14, "feu2", 6, 0.5); [p.tube([(math.cos(a) * 0.22, math.sin(a) * 0.22, 0.05), (math.cos(a) * 0.22, math.sin(a) * 0.22, 0.64)], [0.022, 0.022], "dore2", 4) for a in (0.5, 1.55, 2.6, 3.65, 4.7, 5.75)]
    membre(p, [(0.32, 0, 1.75), (0.72, -0.15, 1.40), (0.78, -0.55, 1.42)], 0.17, 0.20, "nuit2"); p.tube([(0.80, -0.62, 0.0), (0.80, -0.62, 1.5), (0.78, -0.60, 2.55)], [0.055, 0.05, 0.05], "bois", 6); p.boule((0.80, -0.64, 1.44), 0.10, "ivoire", 2)
    for r in (1.2, 1.7): [au_sol(p, [(-r * 0.09, -0.03), (r * 0.09, -0.03), (r * 0.09, 0.03), (-r * 0.09, 0.03)], 0.03, "feu2", -1.1 + math.cos(2 * math.pi * k / 16) * r, -0.9 + math.sin(2 * math.pi * k / 16) * r, math.degrees(2 * math.pi * k / 16) + 90) for k in range(16)]


def soleil_carte(p):
    p.disque((0, -0.12, 1.75), 0.86, 0.26, "dore", 26, "dore", 0.06); p.boule((0, -0.12, 1.75), (0.72, 0.24, 0.72), "feu2", 3)
    for k in range(16):
        a = 2 * math.pi * k / 16; d_ = V((math.cos(a), 0, math.sin(a))); c_ = V((0, 0, 1.75)); n = V((-d_.z, 0, d_.x))
        if k % 2: p.pointe(c_ + d_ * 0.85, c_ + d_ * 1.50, 0.15, "dore", 4)
        else: q = [c_ + d_ * (0.85 + 0.16 * j) + n * 0.10 * math.sin(j * 1.8) for j in range(6)]; p.tube(q, [0.14, 0.13, 0.11, 0.09, 0.06, 0.0], "feu", 5)
    for s in (-1, 1): p.boule((s * 0.28, -0.36, 1.90), (0.14, 0.06, 0.07), "ivoire", 2); p.boule((s * 0.27, -0.42, 1.89), (0.05, 0.04, 0.06), "encre", 1); p.tube(courbe([(s * 0.12, -0.37, 2.02), (s * 0.30, -0.36, 2.14), (s * 0.48, -0.28, 2.02)], 2), [0.03, 0.04, 0.045, 0.04, 0.02], "dore2", 5)
    p.pointe((0, -0.34, 1.96), (0, -0.52, 1.62), 0.10, "dore", 5); p.tube(courbe([(-0.22, -0.34, 1.42), (0, -0.40, 1.34), (0.22, -0.34, 1.42)], 2), [0.03, 0.05, 0.06, 0.05, 0.03], "vermillon2", 5)
    for k in range(3): anneau(p, (0, 0, 0.12 + 0.10 * k), 0.55 - 0.14 * k, 0.03, "feu2", "z", 14)


def arcanes_majeurs():
    d = Piece("decor", 3)
    for x, y, rz, m in ((-5.6, 4.4, 14, "soleil"), (-2.0, 5.2, 5, "roue"), (1.7, 5.2, -5, "etoile"), (5.4, 4.4, -14, "lune")): carte_debout(d, x, y, rz, m)
    for r in (3.0, 5.2, 7.6):
        for k in range(48): a = 2 * math.pi * k / 48; au_sol(d, [(-r * 0.066, -0.035), (r * 0.066, -0.035), (r * 0.066, 0.035), (-r * 0.066, 0.035)], 0.02, "dore2", math.cos(a) * r, math.sin(a) * r, math.degrees(a) + 90)
    s = [fait("pendu", -4.5, 0.6, pendu, 8, 0, 0.98), fait("roue", -1.1, 1.0, roue_fortune, 22, 0, 0.94), fait("ermite", 2.3, 0.5, ermite, -8, 0, 1.0), fait("soleil", 5.2, 0.6, soleil_carte, -12, 0.35, 0.95)]
    image("arcanes_majeurs", s + heros(-2.8, -1.9), [d.en_objet(C)], ARCANES, 6, 22, marge=1.12, decale=(0, 0.2))


def grand(nom):
    if nom == "jabberwock":
        d = Piece("allee", 2); [d.pierre((i * 1.3, j * 1.3, -0.12), (1.22, 1.22, 0.16), "allee_b" if (i + j) % 2 else "allee_n", chanfrein=0.04, ecart=0.04) for i in range(-9, 10) for j in range(-7, 6)]; haie(d, -11, 11, 7.6, 2.8); scene_boss(nom, jabberwock(), [d.en_objet(C)], MERVEILLES, -3.2, -4.6, 12, 22)
    elif nom == "ammout":
        d = Piece("sol", 2); [d.pierre((i * 1.7 + (j % 2) * 0.8, j * 1.5, -0.14), (1.64, 1.44, 0.17), ("gres", "gres2", "gres")[(i * 5 + j * 3) % 3], (0, 0, 0), 0.05, 0.05) for i in range(-9, 9) for j in range(-7, 6)]; scene_boss(nom, ammout(), [d.en_objet(C)], PHARAON, -2.6, -5.0, 10, 22)
    elif nom == "kraken": d = Piece("fond", 2); fond_marin(d, 12); scene_boss(nom, kraken(), [d.en_objet(C)], ABYSSES, -2.4, -6.2, 14, 24)
    elif nom == "lettrine": a, b = lettrine(); scene_boss(nom, a, b, ENLUMINE, -1.8, -4.4, 10, 18)


BOSS_CONNUS = ("jabberwock", "ammout", "kraken", "lettrine")
SCENES = ("merveilles", "pharaon", "abysses", "bestiaire", "arcanes_majeurs", *BOSS_CONNUS)
if __name__ == "__main__":
    (D / "rendus").mkdir(exist_ok=True)
    for nom in sys.argv[1:]:
        _scene_neuve()
        for m in ("scale",): bpy.context.scene.objects["Sol"].scale = (12, 12, 1)
        grand(nom) if nom in BOSS_CONNUS else globals()[nom]()
