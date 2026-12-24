# Croquis du 24/12/2026 : le Lac noir, choisi pour le second monde. Ses grands décors, ses ennemis de près, sa règle et son 2e boss.
#   /home/user/hyper-atelier-3d/.venv/bin/python3 docs/croquis/lac_noir.py trone   ->   docs/croquis/rendus/d_lac_trone.png
# L'idée du monde : LE REFLET NE MONTRE PAS LA MÊME CHOSE. Une pièce nommée « vrai_... » ne se voit qu'au-dessus de l'eau, une pièce
# nommée « eau_... » ne se voit que dans l'eau. Les noms possibles : la liste SCENES, tout en bas.
import dimensions as dim
from dimensions import *
from dimensions import _scene_neuve

C.update({"pierre_n": (0.56, 0.45, 0.55), "pierre_n2": (0.40, 0.31, 0.43), "bois_n": (0.44, 0.27, 0.29), "bois_n2": (0.31, 0.18, 0.23), "voile_r": (0.74, 0.08, 0.12), "robe": (0.92, 0.86, 0.86), "robe2": (0.66, 0.54, 0.62), "lueur": (1.0, 0.72, 0.52, 2.2), "lueur2": (1.0, 0.34, 0.26, 1.2), "double": (0.36, 0.30, 0.58), "eclat": (1.0, 0.98, 0.94, 5.0)})


def miroir_menteur(sol, clair=(0.78, 0.62, 0.70), eau=(0.10, 0.035, 0.075)):
    miroir(sol); nt = sol.material_slots[0].material.node_tree; next(n for n in nt.nodes if n.type == "BSDF_GLOSSY").inputs["Color"].default_value = (*clair, 1); next(n for n in nt.nodes if n.type == "EMISSION").inputs["Color"].default_value = (*lineaire(eau), 1)
    for o in bpy.context.scene.objects:
        if o.name.startswith("vrai_"): o.visible_glossy = False
        if o.name.startswith("eau_"): o.visible_camera = False; o.visible_shadow = False


def fond_du_lac(z=36.0, r_=17.0, rose=True): return [*eclipse(z, r_), etoiles(90, 5, 292, (34, 120), ((1, 0.8, 0.76),), 0.6, 1.0), ciel(CIELS["lac"])] + ([brume(200, (0.62, 0.16, 0.18), -4, 9, 0.8)] if rose else [])


def joncs(d, places, graine=4):
    h = random.Random(graine)
    for cx, cy in places:
        for _ in range(11): x, y = cx + h.uniform(-1.0, 1.0), cy + h.uniform(-0.7, 0.7); a = h.uniform(-0.3, 0.3); z = h.uniform(0.9, 2.1); d.tube([(x, y, -0.1), (x + a * 0.4, y, z * 0.6), (x + a, y, z)], [0.045, 0.035, 0.0], "roseau", 4, 0.0)


# ------------------------------------------------------------------ les grands décors
def decor(nom, pieces, x=-3.3, y=-2.6, places=((-7.6, 2.0), (8.2, 4.5)), halo=0.6, ronds_=(), **k):
    d = Piece("rives", 3); joncs(d, places); r = dict(ici=(0.0, -15.5, 4.4), la=(0.0, 8.0, 1.0), champ=52, taille=(900, 720)); r.update(k)
    vue("lac_" + nom, [o for q in pieces for o in (q if isinstance(q, list) else [q])] + [d.en_objet(C), ronds(((x, y, 0.7), *ronds_)), *fond_du_lac(30.0, 13.0)] + heros(x, y), LAC, halo=halo, sol_z=0.0, apres=miroir_menteur, **r)


def trone_(p):
    for k in range(3): p.pierre((0, 0.2 * k, 0.34 * k - 0.2), (5.4 - 1.1 * k, 4.2 - 0.9 * k, 0.40), ("pierre_n2", "pierre_n")[k % 2], chanfrein=0.06)
    p.pierre((0, 0.55, 0.80), (2.2, 1.7, 1.05), "pierre_n", chanfrein=0.08); p.pierre((0, 0.30, 1.85), (1.7, 1.3, 0.16), "rouge_l3", chanfrein=0.06)
    p.profil([(-1.10, 0.8), (1.10, 0.8), (1.10, 4.7), (0.62, 5.4), (0, 6.4), (-0.62, 5.4), (-1.10, 4.7)], 1.15, 1.55, "pierre_n", 0.07); p.profil([(-0.70, 2.0), (0.70, 2.0), (0.70, 4.5), (0, 5.3), (-0.70, 4.5)], 1.05, 1.16, "rouge_l3", 0.03)
    for s in (-1, 1): p.pierre((s * 1.28, 0.35, 0.80), (0.42, 1.7, 1.75), "pierre_n2", chanfrein=0.06); p.pointe((s * 1.10, 1.35, 4.7), (s * 1.42, 1.35, 6.3), 0.20, "pierre_n2", 5, True); p.pointe((s * 0.62, 1.35, 5.4), (s * 0.78, 1.35, 7.0), 0.18, "pierre_n", 5, True); p.boule((s * 1.28, -0.45, 2.62), (0.26, 0.26, 0.22), "pierre_n", 2)


def trone():
    a = Piece("vrai_trone", 4); b = Piece("eau_trone", 4)
    for p in (a, b):
        with p.dans(placer(1.2, 6.2, 0, 0, 0, -8)): trone_(p)
    with b.dans(placer(1.2, 6.2, 0, 0, 0, -8)):      # celui qu'on ne voit que dans l'eau
        b.tour([(0.55, 1.35), (1.3, 1.10), (2.3, 0.85), (3.1, 0.78), (3.6, 0.35)], ["robe", "robe2", "robe", "robe2", "robe"], 9, True); b.tube(courbe([(0, 0.0, 1.9), (0, -0.75, 1.75), (0, -1.0, 0.55)], 3), [0.85, 0.85, 0.82, 0.78, 0.74, 0.72, 0.76], "robe", 8, 0.0); b.boule((0, 0.15, 4.10), (0.50, 0.46, 0.60), "ombre", 2)
        for s in (-1, 1): b.boule((s * 0.19, -0.28, 4.12), (0.11, 0.08, 0.08), "rouge_l", 2); b.tube(courbe([(s * 0.7, 0.1, 3.3), (s * 1.25, -0.1, 2.9), (s * 1.28, -0.65, 2.75)], 3), [0.28, 0.27, 0.25, 0.23, 0.2, 0.17, 0.15], "robe2", 6, 0.0)
        for k in range(9): a_ = 2 * math.pi * k / 9; b.pointe((math.cos(a_) * 0.48, 0.15 + math.sin(a_) * 0.44, 4.48), (math.cos(a_) * 0.66, 0.15 + math.sin(a_) * 0.60, 5.35), 0.13, "lueur", 4)
    decor("trone", [a.en_objet(C), b.en_objet(C)], ronds_=((1.2, 5.4, 3.0),))


def squelette_d_arbre(p, h=9.0, graine=5):
    g = random.Random(graine); bouts = []
    def b(q, a, l, r_, k):
        d = V((math.cos(a), g.uniform(-0.25, 0.25), math.sin(a))); m = q + d * l * 0.5 + V((g.uniform(-0.2, 0.2) * l * 0.4, 0, 0)); f = q + d * l; p.tube([q, m, f], [r_, r_ * 0.8, r_ * 0.55], "pierre_n2", 6, 0.0)
        if k: [b(f, a + s * g.uniform(0.35, 0.75) - 0.03, l * g.uniform(0.62, 0.80), r_ * 0.55, k - 1) for s in (-1, 1)]
        if k < 4: bouts.append(f)
    b(V((0, 0, -0.2)), math.pi / 2 + 0.12, h * 0.34, 0.42, 5); return bouts


def arbre():
    a = Piece("vrai_arbre", 4); b = Piece("eau_arbre", 4); g = random.Random(9)
    for p in (a, b):
        with p.dans(placer(1.4, 6.4, 0) @ Matrix.Scale(0.74, 4)):
            bouts = squelette_d_arbre(p)
            for k in range(6): t = 2 * math.pi * k / 6 + 0.3; p.tube(courbe([(0, 0, 0.9), (math.cos(t) * 0.9, math.sin(t) * 0.7, 0.35), (math.cos(t) * 2.1, math.sin(t) * 1.5, -0.2)], 3), [0.30, 0.28, 0.25, 0.21, 0.16, 0.1, 0.03], "pierre_n2", 5, 0.0)
            if p is b: [p.boule(q + V((g.uniform(-0.3, 0.3), g.uniform(-0.8, 0.2), g.uniform(-0.2, 0.3))), (g.uniform(0.9, 1.4), 0.8, g.uniform(0.55, 0.85)), ("rouge_l2", "lueur2", "voile_r")[i % 3], 1, 0.14, facettes=True) for i, q in enumerate(bouts)]
    decor("arbre", [a.en_objet(C), b.en_objet(C)], ronds_=((1.4, 6.6, 1.6),))


def travee(p, x0, x1, casse=0):
    """Un pont en dos d'âne, de x0 à x1 ; casse = de quel côté il est rompu."""
    n = 26; z = lambda x: 3.0 - 0.030 * x * x
    for k in range(n):
        x = -11 + 22 * (k + 0.5) / n
        if not x0 <= x <= x1: continue
        d = min(abs(x - x0), abs(x - x1)) if casse else 9; p.pierre((x, 0, z(x) - 0.55 + (0.10 if k % 2 else 0)), (0.86, 2.0 if d > 0.9 else 1.3, 0.55), ("pierre_n", "pierre_n2")[k % 2], (0, math.degrees(math.atan(0.06 * x)), 0), 0.05)
        for y in (-0.95, 0.95):
            if d > 0.5: p.pierre((x, y, z(x)), (0.84, 0.22, 0.62 if k % 3 else 0.95), "pierre_n", (0, math.degrees(math.atan(0.06 * x)), 0), 0.04)
    for c in (-7.4, 0.0, 7.4):
        for s in (-1, 1):
            xc = c + s * 3.4
            if x0 <= xc <= x1 or abs(xc) > 7: p.pierre((xc, 0, -1.0), (0.9, 1.8, z(xc) + 0.55), "pierre_n2", chanfrein=0.08)


def pont():
    a = Piece("vrai_pont", 4); b = Piece("eau_pont", 4)
    with a.dans(placer(0.6, 7.5, 0, 0, 0, -6)):
        travee(a, -11, -3.2, 1); travee(a, 4.0, 11, 1); [a.pierre((x, y, -0.35), (0.9, 0.7, 0.6), "pierre_n", (20 * x, 30, 40 * x), 0.06) for x, y in ((-1.9, -0.9), (0.4, 0.5), (2.4, -0.7))]
    with b.dans(placer(0.6, 7.5, 0, 0, 0, -6)):
        travee(b, -11, 11)
        for k in range(5): x = -7.2 + 3.6 * k; z = 3.0 - 0.030 * x * x; b.tube([(x, -0.95, z + 0.6), (x, -0.95, z + 1.9)], [0.07, 0.06], "ombre2", 5, 0.0); b.boule((x, -0.95, z + 2.15), (0.32, 0.32, 0.40), "lueur", 2)
    decor("pont", [a.en_objet(C), b.en_objet(C)], x=-3.6, y=-2.4)


def porte():
    a = Piece("vrai_porte", 4); b = Piece("eau_porte", 4); l = Piece("eau_lumiere", 1)
    for p in (a, b):
        with p.dans(placer(1.2, 6.8, 2.7, 0, 0, -8)):
            n = 22
            for k in range(n): t = 2 * math.pi * (k + 0.5) / n; p.pierre((math.cos(t) * 3.1, 0, math.sin(t) * 3.1 - 0.42), (0.90, 1.1 if k % 2 else 0.95, 0.84), ("pierre_n", "pierre_n2")[k % 2], (0, 90 - math.degrees(t), 0), 0.07) if not (p is a and k in (3, 4)) else None
            for k in range(4): t = math.pi * (0.12 + 0.25 * k); (p is b or k != 1) and p.boule((math.cos(t) * 3.1, -0.62, math.sin(t) * 3.1), (0.17, 0.08, 0.17), "rouge_l2" if p is a else "lueur2", 2)
    with l.dans(placer(1.2, 6.8, 2.7, 0, 0, -8)):
        l.disque((0, 0.1, 0), 2.62, 0.06, "lueur", 40, chanfrein=0.0)
    q = Piece("eau_silhouette", 1)
    with q.dans(placer(1.2, 6.6, 0.15, 0, 0, -8)): q.tour([(0, 0.62), (0.9, 0.46), (1.9, 0.36), (2.2, 0.16)], "ombre", 9, True); q.boule((0, 0, 2.45), (0.30, 0.28, 0.36), "ombre", 2)      # quelqu'un t'attend de l'autre côté
    lo = l.en_objet(C); lo["sans_contour"] = True
    decor("porte", [a.en_objet(C), b.en_objet(C), lo, q.en_objet(C)], ronds_=((1.2, 6.2, 2.4),), halo=0.7)


def phare():
    a = Piece("vrai_phare", 4); b = Piece("eau_phare", 4); r = Piece("eau_rayon", 1)
    corps = [(-0.6, 1.9), (0.5, 1.75), (2.4, 1.45), (4.3, 1.22), (6.0, 1.05)]
    for p in (a, b):
        with p.dans(placer(2.0, 8.6, 0, 0, 7 if p is a else 0, 0)):
            p.tour(corps if p is b else corps[:4], ["robe2", "rouge_l3"] * 3, 14, True); [p.boule((math.cos(t) * 2.0, math.sin(t) * 2.0, -0.1), (0.9, 0.8, 0.55), "pierre_n2", 1, 0.2, facettes=True) for t in (0.2, 1.1, 2.3, 3.3, 4.2, 5.3)]; p.profil([(-0.42, 0.3), (0.42, 0.3), (0.42, 1.3), (0, 1.75), (-0.42, 1.3)], -1.72, -1.60, "ombre", 0.02)
            if p is a: [p.pointe((math.cos(t) * 1.05, math.sin(t) * 1.05, 4.1), (math.cos(t) * 1.02, math.sin(t) * 1.02, 4.4 + 0.9 * abs(math.sin(2.7 * t))), 0.40, "robe2", 4, True) for t in [2 * math.pi * k / 11 for k in range(11)]]
            else: p.tour([(6.0, 1.45), (6.25, 1.45)], "ombre2", 14, True); p.tour([(6.25, 0.75), (7.5, 0.75)], "lueur", 10, True); p.tour([(7.5, 1.15), (7.7, 1.1), (8.7, 0.0)], "rouge_l3", 12, True)
    with a.dans(placer(6.0, 4.8, 0.25, 70, 18, 40)): a.tour([(-0.6, 0.75), (0.7, 0.75)], "ombre2", 10, True); a.tour([(0.7, 1.15), (1.7, 0.0)], "rouge_l3", 12, True)      # sa lanterne, tombée dans l'eau
    f = [([(1.4, 8.6 + 0.02 * k, 6.8), (-22, 8.6 + 0.02 * k, 7.3 + w), (-22, 8.6 + 0.02 * k, 7.3 - w)], 0) for k, w in enumerate((2.6, 1.7, 0.9))] + [([(2.6, 8.6 + 0.02 * k, 6.9), (24, 8.6 + 0.02 * k, 7.4 + w), (24, 8.6 + 0.02 * k, 7.4 - w)], 0) for k, w in enumerate((2.0, 1.3, 0.7))]; rayon = lumiere_au_sol("eau_rayon", f, [(1.0, 0.56, 0.40)], 0.10)
    decor("phare", [a.en_objet(C), b.en_objet(C), rayon], halo=0.7, ronds_=((2.0, 8.0, 2.3), (6.0, 4.6, 1.0)), ici=(0.0, -16.5, 4.6), la=(0.0, 8.0, 0.4), champ=56)


def coque(p):
    n = 9; q = []
    for i in range(n):
        u = i / (n - 1); x = -5.2 + 10.4 * u; w = 1.75 * math.sin(math.pi * min(0.93, 0.10 + 0.86 * u)) ** 0.6; z = 1.25 + 1.15 * (2 * u - 1) ** 2; q.append((x, w, z))
    pts, faces, co = [], [], []
    bord = ((1.0, 1.0), (0.97, 0.72), (0.90, 0.44), (0.76, 0.16), (0.0, -0.5)); bord = [(-a, b) for a, b in bord] + [(a, b) for a, b in reversed(bord[:-1])]; m = len(bord)      # les planches
    for x, w, z in q: pts += [(x, w * a, z * b) for a, b in bord]
    for i in range(n - 1):
        for k in range(m - 1): faces.append([m * i + k, m * i + k + 1, m * (i + 1) + k + 1, m * (i + 1) + k]); co.append(("bois_n", "bois_n2")[min(k, m - 2 - k) % 2])
    p.ajouter(pts, faces, co, True); p.ajouter([(x * 0.97, y * 0.90, z + 0.02) for x, y, z in pts], [list(reversed(g)) for g in faces], ["bois_n2"] * len(co), True)
    for s in (-1, 1): p.tube([(x, s * w, z + 0.05) for x, w, z in q], [0.14] * n, "ombre2", 5, 0.0)
    p.tube(courbe([(5.0, 0, 2.2), (5.9, 0, 3.2), (5.7, 0, 4.1), (5.2, 0, 3.8)], 3), [0.30, 0.28, 0.26, 0.24, 0.22, 0.2, 0.18, 0.16, 0.12, 0.06], "bois_n", 6, 0.0)


def navire():
    a = Piece("vrai_navire", 4); b = Piece("eau_navire", 4)
    with a.dans(placer(1.2, 7.4, 0.1, -13, 5, -16)):
        coque(a); a.tube([(-0.5, 0, 0), (-0.3, 0, 4.4)], [0.22, 0.18], "bois_n", 6, 0.0); a.tube([(-0.3, 0, 4.4), (1.9, -0.5, 3.4)], [0.17, 0.08], "bois_n", 6, 0.3); feuille(a, [(-0.3, -0.2, 4.2), (0.5, -0.4, 3.9), (0.3, -0.5, 2.7), (-0.1, -0.4, 3.2)], "voile_r")
        for k in range(4): x = -3.2 + 1.7 * k; a.tube(courbe([(x, -1.6, 1.0), (x, -2.0, 2.1), (x, -1.5, 3.0)], 3), [0.15, 0.14, 0.13, 0.11, 0.09, 0.06, 0.0], "os_l2", 5, 0.0)
    with b.dans(placer(1.2, 7.4, 0.1, 0, 0, -16)):
        coque(b)
        for x, h_, l in ((-2.6, 6.4, 1.9), (1.3, 7.8, 2.4)):
            b.tube([(x, 0, 0), (x, 0, h_ + 0.6)], [0.20, 0.10], "bois_n", 6, 0.0)
            for z0, z1, w in ((2.3, h_ * 0.62, l), (h_ * 0.65, h_, l * 0.75)): b.tube([(x - w, 0, z1), (x + w, 0, z1)], [0.10, 0.10], "bois_n", 5, 0.0); b.ajouter([(x - w, -0.1, z1), (x, -0.55, z1), (x + w, -0.1, z1), (x + w * 0.92, -0.75, (z0 + z1) / 2), (x + w * 0.96, -0.15, z0), (x, -0.55, z0 + 0.25), (x - w * 0.96, -0.15, z0), (x - w * 0.92, -0.75, (z0 + z1) / 2), (x, -1.25, (z0 + z1) / 2)], [[0, 7, 8, 1], [1, 8, 3, 2], [7, 6, 5, 8], [8, 5, 4, 3]], ["voile_r", "rouge_l2", "rouge_l2", "voile_r"], True)
        for x in (-4.6, 0.0, 4.4): b.boule((x, -1.4, 2.6), (0.26, 0.26, 0.32), "lueur", 2)
    decor("navire", [a.en_objet(C), b.en_objet(C)], x=-4.0, y=-2.8, ronds_=((1.2, 6.4, 3.4),))


# ------------------------------------------------------------------ les ennemis de près
def stele_vivante(p):
    """La Stèle : une pierre tombale qui marche sur l'eau ; son œil pétrifie."""
    with p.dans(placer(0, 0, 0.75, 6, 0, 0)):
        p.profil([(-0.72, 0), (0.72, 0), (0.78, 2.2), (0.50, 2.62), (0.10, 2.78), (0.02, 2.55), (-0.12, 2.80), (-0.52, 2.60), (-0.78, 2.2)], -0.24, 0.24, "stele", 0.06)
        p.disque((0, -0.27, 1.70), 0.56, 0.06, "stele2", 20, chanfrein=0.0); p.disque((0, -0.31, 1.70), 0.46, 0.06, "robe", 20, chanfrein=0.0); p.disque((0, -0.36, 1.70), 0.29, 0.05, "rouge_l", 18, chanfrein=0.0); p.profil([(0, 1.45), (0.075, 1.70), (0, 1.95), (-0.075, 1.70)], -0.44, -0.39, "neant", 0.0)
        for k in range(9): t = math.pi * (0.08 + 0.105 * k); p.pointe((math.cos(t) * 0.60, -0.28, 1.70 + math.sin(t) * 0.60), (math.cos(t) * 0.80, -0.28, 1.70 + math.sin(t) * 0.80), 0.05, "rouge_l2", 3)
        for z in (0.95, 0.70, 0.45): p.pierre((0.06 * (z > 0.8), -0.25, z), (0.86 - 0.18 * (z < 0.5), 0.05, 0.08), "stele2", chanfrein=0.0)
        p.tube([(-0.60, -0.26, 0.05), (-0.42, -0.26, 0.55), (-0.62, -0.26, 1.05)], [0.03, 0.025, 0.0], "neant", 4, 0.0)
    for k, t in enumerate((-155, -115, -65, -25, 40, 140)): t = math.radians(t); c, s = math.cos(t), math.sin(t); p.tube(courbe([(c * 0.4, s * 0.2, 0.85), (c * 1.05, s * 0.75, 1.05), (c * 1.45, s * 1.05, 0.0)], 3), [0.13, 0.13, 0.12, 0.11, 0.09, 0.06, 0.0], "ombre2", 5, 0.0)


def portrait(nom, objets, r0, x=0.0, z=1.45, champ=26, places=((-4.0, 5.0), (4.6, 7.0))):
    d = Piece("rives", 3); joncs(d, places)
    vue("lac_" + nom, objets + [d.en_objet(C), ronds(((0, 0, r0),)), *fond_du_lac(40.0, 13.0)], LAC, ici=(2.4, -11.0, 3.0), la=(x, 0.0, z), champ=champ, taille=(760, 760), halo=0.5, sol_z=0.0, apres=miroir_menteur)


def portrait_reflet(): portrait("reflet", reflet(0, 0, 14), 0.8, z=0.75, champ=20)
def portrait_heron(): portrait("heron", [groupe(((heron, 0, 0, 0, -34),))], 0.5, x=-0.3, z=1.25, champ=30)
def portrait_lotus(): portrait("lotus", [groupe(((lotus, 0, 0, 0, 6, 0.70),))], 1.5, z=0.3, champ=24)
def portrait_stele(): portrait("stele", [groupe(((stele_vivante, 0, 0, 0, 14),))], 1.1, z=1.25, champ=30)


def regle():
    """La règle : l'ennemi a plongé, on ne voit plus que son reflet."""
    e = Piece("eau_heron", 4); d = Piece("rives", 3); joncs(d, ((-7.5, 5.0), (8.6, 6.0)))
    with e.dans(placer(1.0, 0.8, 0, 0, 0, -24) @ Matrix.Scale(1.25, 4)): heron(e)
    f = [(q, 0) for q in trait_plat(rond_plat(1.0, 0.3, 0, 1.9, 48) + [rond_plat(1.0, 0.3, 0, 1.9, 48)[0]], 0.09, 0.09, 0.02)]
    vue("lac_regle", [e.en_objet(C), d.en_objet(C), plat("danger", f, [(1.0, 0.16, 0.12)], 1.6), groupe(((heron, 5.0, 2.6, 0, -40),)), ronds(((-3.6, -1.0, 0.7), (1.0, 0.3, 0.5), (5.0, 2.6, 0.5))), *fond_du_lac(40.0, 13.0)] + heros(-3.6, -1.0), LAC, ici=(0.4, -14.5, 5.4), la=(0.4, 0.6, 0.35), champ=52, taille=(1400, 720), halo=0.5, sol_z=0.0, apres=miroir_menteur)


# ------------------------------------------------------------------ le 2e boss : l'Éclipse, descendue du ciel (elle n'y est plus)
def eclipse_vivante(p, z=5.2, R=3.0):
    p.boule((0, 0, z), (R, R * 0.55, R), "neant", 4); g = random.Random(4); n = 20
    for k in range(n):      # les flammes de sa couronne : des lames courbes
        t = 2 * math.pi * k / n; l = (3.0, 1.35, 2.0, 1.2)[k % 4]; q = [(math.cos(t + 0.10 * j * l / 2) * (R * 0.98 + l * j / 4), 0.12, z + math.sin(t + 0.10 * j * l / 2) * (R * 0.98 + l * j / 4)) for j in range(5)]; p.tube(q, [0.36, 0.33, 0.25, 0.14, 0.0], "rouge_l2" if k % 2 else "voile_r", 5, 0.0, aplati=0.45)
    anneau(p, (0, -0.1, z), R * 1.02, 0.13, "couronne", "y", 60, 6)
    for k, (r_, inc, rot) in enumerate(((R * 1.55, 72, 14), (R * 1.95, 80, -20))):      # ses deux orbites brisées
        with p.dans(placer(0, 0, z, inc, 0, rot)):
            for i in range(26):
                if (i + 5 * k) % 13 in (4, 5, 6): continue
                t = 2 * math.pi * i / 26; p.pierre((math.cos(t) * r_, math.sin(t) * r_, -0.12), (0.60, r_ * 0.20, 0.24), ("pierre_n", "pierre_n2")[i % 2], (0, 0, math.degrees(t)), 0.05)
    for k in range(9): x = -2.2 + 0.55 * k + g.uniform(-0.15, 0.15); z0 = z - R * math.sqrt(max(0.05, 1 - (x / R) ** 2)); p.tube(courbe([(x, 0, z0 + 0.35), (x * 1.05, 0.0, z0 * 0.55), (x * 0.95 + g.uniform(-0.3, 0.3), 0, -0.1)], 3), [0.22, 0.16, 0.11, 0.08, 0.07, 0.08, 0.14], "neant", 5, 0.0)      # l'ombre qui coule dans l'eau


def boss_eclipse():
    p = Piece("eclipse_v", 4); d = Piece("rives", 3); rives(d); e = Piece("eclat", 1)
    with p.dans(placer(1.4, 3.4, 0)): eclipse_vivante(p)
    t = math.radians(38); c = V((1.4 + math.cos(t) * 3.06, 2.9, 5.2 + math.sin(t) * 3.06)); f = []      # le diamant : son point faible
    for k in range(4): a = math.pi / 2 * k + 0.35; l = 1.7 if k % 2 == 0 else 1.05; w = 0.14; f.append(([(c.x + math.cos(a + 1.571) * w, c.y - 0.3, c.z + math.sin(a + 1.571) * w), (c.x + math.cos(a) * l, c.y - 0.3, c.z + math.sin(a) * l), (c.x - math.cos(a + 1.571) * w, c.y - 0.3, c.z - math.sin(a + 1.571) * w)], 0))
    e.boule(c, (0.42, 0.30, 0.42), "eclat", 3); eo = e.en_objet(C); eo["sans_contour"] = True; h = random.Random(3)
    vue("lac_eclipse", [p.en_objet(C), d.en_objet(C), eo, plat("rayons", f, [(1.0, 0.95, 0.88)], 3.2), ronds(((-3.4, -3.6, 0.7), (1.4, 3.4, 2.4))), etoiles(150, 5, 292, (20, 130), ((1, 0.8, 0.76),), 0.7, 1.3), brume(200, (0.62, 0.16, 0.18), -4, 9, 0.8), ciel(CIELS["lac"])] + heros(-3.4, -3.6), LAC, ici=(0, -20, 4.2), la=(0, 6, 3.9), champ=55, taille=(1200, 800), halo=0.6, sol_z=0.0, apres=miroir_menteur)


SCENES = ("trone", "arbre", "pont", "porte", "phare", "navire", "portrait_reflet", "portrait_heron", "portrait_lotus", "portrait_stele", "regle", "boss_eclipse")
if __name__ == "__main__":
    (D / "rendus").mkdir(exist_ok=True)
    for nom in sys.argv[1:]: _scene_neuve(); globals()[nom]()
