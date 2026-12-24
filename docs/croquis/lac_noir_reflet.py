# Croquis du 24/12/2026 : le Reflet, mini-boss de chaque salle du Lac noir, et quatre nouveaux ennemis (deux qui plongent, deux qui frappent
# par l'eau).   /home/user/hyper-atelier-3d/.venv/bin/python3 docs/croquis/lac_noir_reflet.py entree   ->   docs/croquis/rendus/d_lr_entree.png
# Une pièce nommée « vrai_... » ne se voit qu'au-dessus de l'eau, « eau_... » ne se voit que dans l'eau. Les noms : la liste SCENES, tout en bas.
from lac_noir import *
from lac_noir import _scene_neuve
from commun import _prendre_la_pose

C.update({"v1": (0.36, 0.30, 0.58), "v2": (0.52, 0.40, 0.86), "vif": (0.72, 0.46, 1.0, 1.9), "feu1": (1.0, 0.36, 0.08, 1.6), "feu2": (1.0, 0.70, 0.20, 2.0), "air": (0.70, 1.0, 0.85, 0.9), "air2": (0.86, 1.0, 0.94, 1.3), "onde": (0.20, 0.46, 0.96, 0.9), "onde2": (0.55, 0.80, 1.0, 1.3),
          "volt": (0.80, 0.70, 1.0, 2.6), "volt2": (1.0, 0.95, 0.62, 3.0), "or_l": (1.0, 0.80, 0.36, 1.7), "encre_l": (0.09, 0.07, 0.13), "encre_l2": (0.17, 0.13, 0.24), "gueule": (0.55, 0.05, 0.10), "nuee": (0.34, 0.36, 0.66), "nuee2": (0.50, 0.52, 0.86)})
VUE = dict(ici=(0.2, -13.6, 4.7), la=(0.2, 0.7, 0.45), champ=48, taille=(1200, 760), halo=0.6, sol_z=0.0, apres=miroir_menteur)


def _pose(objets, animation, part):
    """Fige les objets à une fraction (0 à 1) d'une animation, sans garder l'animation."""
    sq = next(o for o in objets if o.type == "ARMATURE"); a = next(x for x in reversed(bpy.data.actions) if x.name.split(".")[0] == animation and x.users >= 0 and x not in _pose.vues)
    if sq.animation_data is None: sq.animation_data_create()
    sq.animation_data.action = a
    if hasattr(sq.animation_data, "action_slot") and a.slots: sq.animation_data.action_slot = a.slots[0]
    d, f = a.frame_range; bpy.context.scene.frame_set(int(d + (f - d) * part)); bpy.context.view_layer.update()
    m = {b.name: b.matrix_basis.copy() for b in sq.pose.bones}; tete = sq.pose.bones["head"].matrix.copy(); sq.animation_data_clear()
    for b in sq.pose.bones: b.matrix_basis = m[b.name]
    bpy.context.view_layer.update(); return sq, tete
_pose.vues = set()


def perso(prefixe, x, y, rz=0.0, animation="Idle", part=0.0, double=False, z=0.0, fichier=CHEVALIER, caches=CACHES_CHEVALIER, t=ECHELLE_CHEVALIER, teinte="double"):
    """Un personnage posé ; « double » : le Reflet, tout violet, aux yeux rouges."""
    avant = set(bpy.data.actions); h = importer_glb(fichier, caches, t, "Idle"); _pose.vues = avant; sq = next(o for o in h if o.type == "ARMATURE"); idle = sq.pose.bones["head"].matrix.copy() if "head" in sq.pose.bones else None; tete = idle
    if animation != "Idle": sq, tete = _pose(h, animation, part)
    if double:
        m = bpy.data.materials.new("reflet"); m.use_nodes = True; m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*lineaire(C[teinte][:3]), 1)
        for o in h:
            if o.type == "MESH":
                for s in o.material_slots: s.link = "OBJECT"; s.material = m
    for o in h:
        if o.parent is None: o.rotation_euler.rotate_axis("Z", math.radians(rz))
    r = []
    if double and idle is not None:
        e = Piece(prefixe + "yeux", 1); k = Matrix.Scale(t, 4) @ tete @ idle.inverted() @ Matrix.Scale(1 / t, 4)
        with e.dans(placer(x, y, z, 0, 0, rz) @ k): [e.boule((s * 0.13, -0.46, 1.17), (0.075, 0.05, 0.035), "rouge_l", 2) for s in (-1, 1)]
        r = [e.en_objet(C)]
    deplacer(h, V((x, y, z)))
    for o in h: o.name = prefixe + o.name
    return h + r


def scene(nom, objets, places=((-7.4, 5.0), (8.4, 6.0)), ronds_=(), **k):
    d = Piece("rives", 3); joncs(d, places); r = dict(VUE); r.update(k)
    vue("lr_" + nom, [o for q in objets for o in (q if isinstance(q, list) else [q])] + [d.en_objet(C), ronds(ronds_), *fond_du_lac(40.0, 13.0)], LAC, **r)


def eclair(p, a, b, r=0.07, c="volt", graine=1, n=7, w=0.35):
    g = random.Random(graine); a, b = V(a), V(b); q = [a.lerp(b, k / n) + (V((g.uniform(-w, w), g.uniform(-w, w) * 0.4, g.uniform(-w, w) * 0.4)) if 0 < k < n else V((0, 0, 0))) for k in range(n + 1)]
    p.tube(q, [r * (1.0 - 0.5 * k / n) for k in range(n + 1)], c, 5, 0.0); k = q[n // 2]; p.tube([k, k + V((g.uniform(-1, 1) * w * 1.8, 0, -abs(b.z - a.z) * 0.18 - 0.1)), k + V((g.uniform(-1, 1) * w * 3, 0, -abs(b.z - a.z) * 0.30 - 0.1))], [r * 0.6, r * 0.4, 0.0], c, 4, 0.0)


def gerbe(p, x, y, r=0.7, n=12, graine=1, c=("v1", "v2")):
    g = random.Random(graine)
    for k in range(n): a = 2 * math.pi * k / n + g.uniform(-0.2, 0.2); h = g.uniform(0.5, 1.3); p.tube([(x + math.cos(a) * r * 0.7, y + math.sin(a) * r * 0.7, -0.05), (x + math.cos(a) * r, y + math.sin(a) * r, h * 0.6), (x + math.cos(a) * r * 1.25, y + math.sin(a) * r * 1.25, h)], [0.16, 0.11, 0.0], c[k % 2], 5, 0.0); p.boule((x + math.cos(a) * r * 1.5, y + math.sin(a) * r * 1.5, h * g.uniform(0.5, 1.2)), g.uniform(0.04, 0.10), c[k % 2], 1)


def brillant(o): o["sans_contour"] = True; return o


def arc(p, cx, cy, cz, r, a0, a1, c, w=0.30, rx=0.0, rz=0.0, n=14):
    """Le sillage d'une lame : un croissant plat."""
    with p.dans(placer(cx, cy, cz, rx, 0, rz)):
        q = [math.radians(a0 + (a1 - a0) * k / n) for k in range(n + 1)]; e = [math.sin(math.pi * k / n) * w for k in range(n + 1)]
        pts = [(math.cos(t) * r, math.sin(t) * r, 0) for t in q] + [(math.cos(t) * (r - e[k]), math.sin(t) * (r - e[k]), 0.02) for k, t in enumerate(q)]; f = [[k, k + 1, n + 2 + k, n + 1 + k] for k in range(n)]; p.ajouter(pts, f, c, True); p.ajouter([(x, y, z - 0.03) for x, y, z in pts], [f_[::-1] for f_ in f], c, True)


# ------------------------------------------------------------------ le Reflet : son arrivée, son principe
def entree():
    g = Piece("vrai_gerbe", 2); gerbe(g, 1.9, 0.75, 0.95, 11, 5)
    scene("entree", [perso("vrai_", -2.6, -0.9, 24), perso("", 1.9, 0.6, -28, "Cheer", 0.3, True, z=-0.62), g.en_objet(C)], ronds_=((-2.6, -0.9, 0.7), (1.9, 0.6, 0.9), (1.9, 0.6, 1.5)))


def avance():
    a = Piece("eau_arc", 1); arc(a, 1.7, 0.2, 1.0, 1.75, -190, -20, "vif", 0.55)
    f = [(q, 0) for q in trait_plat([(1.7 + math.cos(math.radians(t)) * 1.9, 0.3 + math.sin(math.radians(t)) * 1.9, 0) for t in range(-190, -15, 8)], 0.07, 0.07, 0.02)]
    scene("avance", [perso("", -2.7, -0.9, 60, "Dodge_Forward", 0.35), perso("vrai_", 1.7, 0.7, -30, "Idle", 0, True), perso("eau_", 1.7, 0.7, -30, "1H_Melee_Attack_Slice_Horizontal", 0.45, True), brillant(a.en_objet(C)), plat("danger", f, [(1.0, 0.16, 0.12)], 1.6)], ronds_=((-2.7, -0.9, 0.7), (1.7, 0.7, 0.7)))


def tel_avance():
    a = Piece("eau_arc", 1); arc(a, 1.2, 0.5, 1.0, 1.75, -190, -20, "vif", 0.55); d = Piece("rives", 3); joncs(d, ((-3.6, 4.6), (3.9, 5.2)))
    f = [(q, 0) for q in trait_plat([(1.2 + math.cos(math.radians(t)) * 1.95, 0.7 + math.sin(math.radians(t)) * 1.95, 0) for t in range(-190, -15, 8)], 0.07, 0.07, 0.02)]
    vue("lr_tel_avance", perso("", -1.5, -2.3, 40, "Dodge_Forward", 0.35) + perso("vrai_", 1.2, 1.0, -30, "Idle", 0, True) + perso("eau_", 1.2, 1.0, -30, "1H_Melee_Attack_Slice_Horizontal", 0.45, True) + [brillant(a.en_objet(C)), plat("danger", f, [(1.0, 0.16, 0.12)], 1.6), d.en_objet(C), ronds(((-1.5, -2.3, 0.7), (1.2, 1.0, 0.7))), *fond_du_lac(40, 13)] + sol_lac(), LAC,
        ici=(0.0, -10.6, 15.0), la=(0.0, 0.2, 0.0), champ=36, taille=(1080, 1750), halo=0.6, sol_z=0.0, apres=miroir_menteur)


# ------------------------------------------------------------------ ses six combinaisons
def tornade(p, x, y, h=3.6, r=0.9, tours=5.5, c=("feu1", "feu2", "air2")):
    n = 90
    for j, col in enumerate(c):
        q = []; w = []
        for k in range(n + 1): u = k / n; a = 2 * math.pi * tours * u + j * 2.1; ra = r * (0.22 + 0.90 * u ** 0.8); q.append((x + math.cos(a) * ra + 0.12 * math.sin(u * 6), y + math.sin(a) * ra, h * u + 0.03)); w.append((0.05 + 0.20 * u) * (1.0 if j < 2 else 0.45) * min(1.0, (1 - u) * 6))
        p.tube(q, w, col, 5, 0.0)


def vents_ardents():
    t = Piece("tornade", 1); tornade(t, 0.1, -0.1); a = Piece("arcs", 1); arc(a, 3.4, 0.6, 1.0, 1.35, 130, 250, "vif", 0.4); s = Piece("sillage", 1)
    for k in range(3): s.tube(courbe([(3.0 - 0.1 * k, 0.4 + 0.2 * k, 0.5 + 0.35 * k), (1.9, 0.5 + 0.2 * k, 0.62 + 0.35 * k), (1.0, 0.1 + 0.2 * k, 0.5 + 0.4 * k)], 4), [0.0] + [0.05] * 6 + [0.0] * 6, "air", 4, 0.0)
    scene("vents_ardents", [perso("", -3.3, -1.0, 78, "2H_Melee_Attack_Slice", 0.30), perso("", 3.4, 0.6, -80, "2H_Melee_Attack_Slice", 0.55, True), brillant(t.en_objet(C)), brillant(a.en_objet(C)), brillant(s.en_objet(C))], ronds_=((-3.3, -1.0, 0.7), (3.4, 0.6, 0.7), (0.1, -0.1, 0.8)))


def njord():
    p = Piece("typhon", 1); g = random.Random(5)
    for j in range(15):
        a0 = 2 * math.pi * j / 15 + g.uniform(-0.2, 0.2); z = 0.12 + 0.20 * (j % 5) + g.uniform(0, 0.1); r_ = 4.3 + 0.32 * (j % 5) + g.uniform(-0.2, 0.2); l = g.uniform(1.1, 2.0); n = 20
        p.tube([(math.cos(a0 + l * k / n) * r_, 0.4 + math.sin(a0 + l * k / n) * r_, z + 0.10 * math.sin(k * 0.9)) for k in range(n + 1)], [0.16 * math.sin(math.pi * k / n) for k in range(n + 1)], ("onde", "onde2", "air")[j % 3], 5, 0.0)
    for k in range(7): a = 2 * math.pi * k / 7; p.boule((math.cos(a) * 5.0, 0.4 + math.sin(a) * 5.0, 1.0 + 0.3 * math.sin(k * 2)), 0.26, "onde2", 2)
    f = [(q, 0) for q in trait_plat(rond_plat(0, 0.4, 0, 2.6, 56) + [rond_plat(0, 0.4, 0, 2.6, 56)[0]], 0.05, 0.05, 0.02)]
    scene("njord", [perso("", -1.0, -0.1, 70, "1H_Melee_Attack_Slice_Diagonal", 0.4), perso("", 1.1, 0.7, -70, "1H_Melee_Attack_Chop", 0.3, True), brillant(p.en_objet(C)), plat("calme", f, [(0.80, 1.0, 0.95)], 1.2)], ronds_=((-1.0, -0.1, 0.5), (1.1, 0.7, 0.5)), ici=(0.2, -14.5, 7.6), la=(0.0, 0.4, 0.2), champ=50)


def nuage(p, x, y, z, t=1.0):
    for dx, dy, dz, r in ((0, 0, 0, 1.0), (-1.1, 0.1, -0.15, 0.75), (1.15, -0.1, -0.1, 0.8), (-0.5, -0.35, 0.35, 0.8), (0.55, -0.3, 0.4, 0.75), (-1.9, 0, -0.3, 0.5), (1.95, 0, -0.3, 0.5)): p.boule((x + dx * t, y + dy * t, z + dz * t), (r * t, r * t * 0.8, r * t * 0.62), ("nuee", "nuee2")[int(dz > 0)], 2, 0.06)


def aquafulgur():
    n = Piece("eau_nuage", 2); nuage(n, 1.5, 0.8, 2.95, 0.95); e = Piece("eau_eclair", 1); eclair(e, (2.3, 0.4, 2.6), (1.4, 0.2, 0.05), 0.09, "volt2", 3); eclair(e, (0.6, 0.5, 2.6), (-0.5, -0.1, 0.05), 0.07, "volt", 8)
    v = Piece("vrai_eclair", 1); eclair(v, (-0.35, -0.1, 6.2), (-0.5, -0.1, 0.03), 0.10, "volt2", 5, 10); eclair(v, (-0.5, -0.1, 0.05), (-1.6, -0.6, 0.05), 0.05, "volt", 2, 5, 0.15); eclair(v, (-0.5, -0.1, 0.05), (0.5, -0.7, 0.05), 0.05, "volt", 4, 5, 0.15)
    scene("aquafulgur", [perso("", -3.4, -0.9, -70, "Running_A", 0.3), perso("", 1.6, 0.8, -40, "Spellcast_Long", 0.4, True), n.en_objet(C), brillant(e.en_objet(C)), brillant(v.en_objet(C))], ronds_=((-3.4, -0.9, 0.7), (1.6, 0.8, 0.7), (-0.5, -0.1, 0.6)))


def supersub():
    o = [perso("", -0.2, -1.3, 0)]; r = [(-0.2, -1.3, 0.6)]
    for k, (x, y, rz, vrai) in enumerate(((-3.9, 0.9, 60, False), (-1.7, 2.8, 20, False), (3.6, 0.5, -60, True), (2.0, 3.0, -20, False))):
        o.append(perso("eau_", x, y, rz, "Running_A", 0.15 + 0.2 * k, True, teinte="v2" if vrai else "double")); r.append((x, y, 0.5))
    e = Piece("eau_foudre", 1); g = random.Random(6)
    for k in range(9): a = 2 * math.pi * k / 9; eclair(e, (3.6 + math.cos(a) * 0.7, 0.5 + math.sin(a) * 0.4, g.uniform(0.2, 1.0)), (3.6 + math.cos(a + 0.9) * 0.9, 0.5 + math.sin(a + 0.9) * 0.5, g.uniform(1.0, 2.2)), 0.045, "volt2", k, 5, 0.2)
    q = Piece("vent", 1)
    for x, y, d in ((-3.9, 0.9, 1), (-1.7, 2.8, 1), (3.6, 0.5, -1), (2.0, 3.0, -1)): [q.tube([(x - d * (0.7 + 0.2 * j), y + 0.25 * j, 0.03), (x - d * (1.9 + 0.3 * j), y + 0.3 * j, 0.03)], [0.035, 0.0], "air", 4, 0.0) for j in (-1, 0, 1)]
    scene("supersub", [*o, brillant(e.en_objet(C)), brillant(q.en_objet(C))], ronds_=r, ici=(0.2, -14.2, 5.6), champ=50)


def plasma():
    a = Piece("vrai_rayon", 1); b = Piece("eau_rayon", 1); cx, cy = 0.4, 0.8
    for p, s in ((a, -1), (b, 1)):
        d = V((s * 1.0, -0.16 * s, 0)); q = [V((cx, cy, 1.05)) + d * (0.8 + 1.15 * k) for k in range(9)]; p.tube(q, [0.10, 0.22] + [0.24] * 7, "feu2", 8, 0.0)
        for j in range(3): p.tube([v + V((0, math.cos(k * 1.7 + j * 2.1) * 0.34, math.sin(k * 1.7 + j * 2.1) * 0.34)) for k, v in enumerate(q)], [0.05] * 9, ("vif", "feu1", "volt")[j], 5, 0.0)
        p.boule(q[0], 0.34, "vif", 2)
    f = [(q, 0) for q in trait_plat([(cx + 0.9, cy - 0.14, 0), (cx + 10, cy - 1.6, 0)], 0.42, 0.42, 0.018)]; g = [(q, 0) for q in trait_plat([(cx + math.cos(math.radians(t)) * 2.5, cy + math.sin(math.radians(t)) * 2.5, 0) for t in range(205, 285, 8)], 0.05, 0.05, 0.02)]
    scene("plasma", [perso("", -2.3, -1.9, -60, "Running_A", 0.2), perso("vrai_", cx, cy, -82, "Spellcast_Shoot", 0.4, True), perso("eau_", cx, cy, 98, "Spellcast_Shoot", 0.4, True), brillant(a.en_objet(C)), brillant(b.en_objet(C)), lumiere_au_sol("trace", f, [(1.0, 0.42, 0.24)], 0.55)], ronds_=((-2.3, -1.9, 0.6), (cx, cy, 0.7)), ici=(0.2, -14.5, 6.0), la=(0.2, 0.2, 0.3), champ=50)


def ebullition():
    A = Path("/home/user/hyper/modeles/allies/the_lover.glb"); f = Piece("fil", 1); g = Piece("bulles", 1); h = random.Random(3); a, b = V((-3.2, 1.6, 1.3)), V((3.4, 0.9, 1.2)); n = 24
    f.tube([a.lerp(b, k / n) + V((0, 0, -0.5 * math.sin(math.pi * k / n) + 0.05 * math.sin(k * 1.5))) for k in range(n + 1)], [0.07] * (n + 1), "feu1", 6, 0.0); f.tube([a.lerp(b, k / n) + V((0, 0.07 * math.cos(k), -0.5 * math.sin(math.pi * k / n) + 0.10 * math.sin(k * 1.5 + 2))) for k in range(n + 1)], [0.035] * (n + 1), "onde2", 5, 0.0)
    for k in range(40): x, y = h.uniform(-4.4, 4.6), h.uniform(-0.2, 2.8); r_ = h.uniform(0.05, 0.16); g.boule((x, y, h.uniform(0, 0.9) ** 2), r_, ("onde2", "feu2", "air2")[k % 3], 1)
    scene("ebullition", [perso("", 0.1, -0.9, 180, "1H_Melee_Attack_Chop", 0.42), perso("", 3.4, 0.9, -50, "Idle", 0, True), perso("", -3.2, 1.6, 40, "Idle", 0, True, fichier=A, caches=(), t=1.0), brillant(f.en_objet(C)), brillant(g.en_objet(C))], ronds_=((0.1, -0.9, 0.6), (3.4, 0.9, 0.7), (-3.2, 1.6, 0.7)))


# ------------------------------------------------------------------ la récompense de l'esquive parfaite, et le choix de la porte
def retour():
    d = perso("eau_", -1.5, -0.4, 60, "1H_Melee_Attack_Slice_Diagonal", 0.42, True, teinte="or_l"); a = Piece("eau_arc", 1); arc(a, -1.3, -0.3, 0.9, 1.9, -60, 60, "or_l", 0.6); v = Piece("vrai_arc", 1); arc(v, -1.3, -0.3, 1.0, 1.7, -55, 55, "air2", 0.4); p = Piece("vrai_lames", 1)
    for k, (x, y, h_) in enumerate(((1.15, 0.2, 2.0), (1.7, -0.1, 2.6), (2.25, 0.3, 1.9), (1.5, 0.75, 2.3))): p.tube([(x, y, -0.1), (x + 0.08, y, h_ * 0.6), (x + 0.02, y, h_)], [0.17, 0.12, 0.0], "or_l", 4, 0.0, aplati=0.4)
    scene("retour", [perso("vrai_", -1.5, -0.4, 60, "1H_Melee_Attack_Slice_Diagonal", 0.42), d, perso("", 1.7, 0.5, -60, "Hit_A", 0.4, True, z=0.25), brillant(a.en_objet(C)), brillant(v.en_objet(C)), brillant(p.en_objet(C))], ronds_=((-1.5, -0.4, 0.7), (1.7, 0.4, 0.9)))


def portes():
    o = [perso("", -2.1, -1.9, 170, "Walking_A", 0.2)]; r = [(-2.1, -1.9, 0.6)]
    for x, y, rz, c1, c2 in ((-4.3, 2.2, 14, "feu1", "air2"), (0.1, 3.0, 0, "onde", "volt2"), (4.5, 2.2, -14, "feu2", "onde2")):
        for nom in ("vrai_", "eau_"):
            p = Piece(nom + f"p{x}", 3)
            with p.dans(placer(x, y, 0, 0, 0, rz)):
                for s in (-1, 1): p.pierre((s * 1.15, 0, -0.2), (0.55, 0.65, 2.9), "pierre_n2", chanfrein=0.06); p.pierre((s * 1.15, 0, 2.62), (0.75, 0.85, 0.30), "pierre_n", chanfrein=0.05)
                p.pierre((0, 0, 2.85), (3.3, 0.75, 0.42), "pierre_n", chanfrein=0.07); p.boule((0, -0.35, 3.05), (0.18, 0.08, 0.18), "rouge_l2", 2)
            o.append(p.en_objet(C))
        l = Piece(f"eau_l{x}", 1)
        with l.dans(placer(x, y, 0, 0, 0, rz)):
            l.profil([(-0.88, 0), (0.0, 0), (0.0, 2.8), (-0.88, 2.8)], 0.05, 0.10, c1, 0.0); l.profil([(0.0, 0), (0.88, 0), (0.88, 2.8), (0.0, 2.8)], 0.05, 0.10, c2, 0.0)
        o.append(brillant(l.en_objet(C))); s = Piece(f"eau_s{x}", 1); g = V((math.sin(math.radians(rz)) * 0.35, -0.35, 0))
        with s.dans(placer(x + g.x, y + g.y, 0, 0, 0, rz)): s.tour([(0, 0.40), (0.8, 0.34), (1.2, 0.30), (1.25, 0.10)], "encre_l", 12); s.boule((0, 0, 1.55), (0.44, 0.40, 0.46), "encre_l", 2); [s.boule((e * 0.15, -0.38, 1.52), (0.08, 0.05, 0.04), "rouge_l", 2) for e in (-1, 1)]
        o.append(s.en_objet(C)); r.append((x, y - 0.2, 1.0))
    scene("portes", o, ronds_=r, places=((-8.0, 5.0), (8.8, 6.0)), ici=(0.1, -14.6, 4.6), la=(0.1, 1.2, 0.2), champ=54)


# ------------------------------------------------------------------ les quatre nouveaux ennemis
def carpe(p):
    """Une carpe d'encre, longue de 2 m, nage vers +x ; des coups de pinceau clairs sur le dos."""
    q = [(-1.05, 0, 0.12), (-0.7, 0, 0.02), (-0.25, 0, 0), (0.25, 0, 0.02), (0.65, 0, 0.0), (0.95, 0, -0.04)]; p.tube(q, [0.10, 0.20, 0.33, 0.37, 0.29, 0.14], "encre_l2", 9, 0.3)
    for s in (-1, 1): p.pointe((-1.0, 0, 0.12), (-1.75, s * 0.10, 0.12 + s * 0.42), 0.16, "rouge_l2", 4); p.boule((0.72, s * 0.24, 0.08), (0.07, 0.05, 0.07), "rouge_l", 2); p.tube(courbe([(0.92, s * 0.10, -0.05), (1.15, s * 0.25, -0.18), (1.20, s * 0.38, -0.42)], 2), [0.03, 0.025, 0.02, 0.01, 0.0], "robe2", 4, 0.0); p.tube([(0.30, s * 0.30, -0.12), (0.05, s * 0.72, -0.30), (-0.25, s * 0.85, -0.38)], [0.16, 0.12, 0.0], "rouge_l2", 4, 0.0, aplati=0.3)
    p.tube(courbe([(0.35, 0, 0.32), (-0.05, 0, 0.68), (-0.55, 0, 0.36)], 2), [0.05, 0.12, 0.16, 0.12, 0.0], "rouge_l2", 4, 0.0, aplati=0.3)
    for x, w in ((0.42, 0.30), (0.02, 0.34), (-0.42, 0.24)): anneau(p, (x, 0, 0.01), w * 1.04, 0.035, "robe", "x", 14, 4)


def carpes():
    o = []; g = Piece("vrai_gerbe", 2)
    for x0, y0, x1, y1, u, h in ((-4.6, 2.4, 0.2, 1.2, 0.55, 2.7), (-1.0, 3.2, 3.6, 0.2, 0.40, 2.9), (3.0, 3.4, 5.8, 1.0, 0.72, 2.3)):
        x, y, z = x0 + (x1 - x0) * u, y0 + (y1 - y0) * u, h * 4 * u * (1 - u); p = Piece("carpe%.1f" % x0, 3); a = -math.degrees(math.atan2(h * 4 * (1 - 2 * u), math.hypot(x1 - x0, y1 - y0))); rz = math.degrees(math.atan2(y1 - y0, x1 - x0))
        with p.dans(placer(x, y, z, 0, 0, rz) @ placer(0, 0, 0, 0, a, 0)): carpe(p)
        o.append(p.en_objet(C)); gerbe(g, x0, y0, 0.35, 8, 2, ("encre_l2", "robe2")); g.tube([(x0 + (x1 - x0) * k / 16 * u, y0 + (y1 - y0) * k / 16 * u, h * 4 * (k / 16 * u) * (1 - k / 16 * u)) for k in range(14)], [0.0] + [0.03] * 12 + [0.0], "robe2", 4, 0.0)
    f = [(q, 0) for x, y in ((0.2, 1.2), (3.6, 0.2), (5.8, 1.0)) for q in trait_plat(rond_plat(x, y, 0, 0.95, 40) + [rond_plat(x, y, 0, 0.95, 40)[0]], 0.08, 0.08, 0.02)]
    e = Piece("eau_carpe", 3)
    with e.dans(placer(-3.0, -0.6, 0.55, 0, 0, 15)): carpe(e)
    scene("carpes", [perso("", -1.0, -1.6, 20, "Dodge_Forward", 0.3), *o, g.en_objet(C), e.en_objet(C), plat("danger", f, [(1.0, 0.16, 0.12)], 1.6)], ronds_=((-1.0, -1.6, 0.6), (-4.6, 2.4, 0.5), (-1.0, 3.2, 0.5), (3.0, 3.4, 0.5), (-3.0, -0.6, 0.4)))


def lanterne():
    b = Piece("eau_baudroie", 4); l = Piece("lumiere", 1); cx, cy = 1.3, 0.9
    with b.dans(placer(cx, cy, 0, 0, 0, -10)):      # sa gueule ouverte, juste sous la petite lumière
        b.boule((0, 0.9, 2.2), (2.1, 1.5, 1.6), "encre_l2", 3, 0.03)
        b.tube(courbe([(-1.7, 0.2, 1.7), (-1.5, -1.0, 2.7), (0, -1.55, 3.05), (1.5, -1.0, 2.7), (1.7, 0.2, 1.7)], 4), [0.34] * 17, "encre_l2", 7, 0.0); b.boule((0, -0.45, 2.05), (1.42, 0.55, 0.85), "gueule", 3)
        for k in range(9): t = math.pi * (k + 0.5) / 9; x = math.cos(t) * 1.45; b.pointe((x, -0.62 - 0.75 * math.sin(t), 2.75 + 0.1 * math.sin(t)), (x * 0.9, -0.75 - 0.6 * math.sin(t), 1.95 + 0.25 * (k % 2)), 0.12, "robe", 5); b.pointe((x * 0.95, -0.72, 1.25 + 0.05 * (k % 2)), (x * 0.85, -0.85, 1.95 - 0.15 * (k % 2)), 0.10, "robe", 5)
        for s in (-1, 1): b.boule((s * 1.15, -0.45, 1.12), (0.27, 0.20, 0.24), "rouge_l", 2); [b.pointe((s * 1.9, 0.9, 2.1), (s * 3.0, 1.2, 1.7 + 0.45 * j), 0.30, "encre_l", 4) for j in range(3)]
        b.tube(courbe([(0, 0.2, 0.9), (0.1, 0.0, 0.45), (0, -0.05, 0.12)], 3), [0.09, 0.08, 0.07, 0.06, 0.05, 0.045, 0.04], "encre_l2", 6, 0.0)
    l.boule((cx, cy, 0.16), 0.20, "lueur", 3); v = Piece("vrai_tige", 1)
    f = [(q, 0) for q in trait_plat(rond_plat(cx, cy, 0, 1.9, 56) + [rond_plat(cx, cy, 0, 1.9, 56)[0]], 0.08, 0.08, 0.02)]
    scene("lanterne", [perso("", -2.6, -1.0, 45), b.en_objet(C), brillant(l.en_objet(C)), plat("danger", f, [(1.0, 0.16, 0.12)], 1.4)], ronds_=((-2.6, -1.0, 0.7), (cx, cy, 0.4)), la=(0.2, 0.2, -0.6))


def morsure():
    v = Piece("vrai_gueule", 4); cx, cy = 0.9, 0.5; l = Piece("lumiere", 1); g = Piece("gerbe", 2); gerbe(g, cx, cy, 2.2, 20, 7, ("encre_l2", "robe2"))
    with v.dans(placer(cx, cy, 0)):
        for s in (-1, 1):      # les deux mâchoires, dressées hors de l'eau
            with v.dans(placer(0, 0, 0, 0, s * 26, 0)):
                v.tube(courbe([(s * 1.7, -1.0, -0.3), (s * 2.0, -0.6, 1.7), (s * 1.75, 0, 2.7), (s * 2.0, 0.6, 1.7), (s * 1.7, 1.0, -0.3)], 4), [0.42, 0.44, 0.45, 0.44, 0.42, 0.40, 0.38, 0.36, 0.34, 0.36, 0.38, 0.40, 0.42, 0.44, 0.45, 0.44, 0.42], "encre_l2", 8, 0.0); v.tube([(s * 1.95, 0, -0.3), (s * 2.05, 0, 1.2), (s * 1.9, 0, 2.3)], [0.95, 0.85, 0.4], "gueule", 8, 0.0, aplati=0.5)
                for k in range(8): t = math.pi * (0.08 + 0.12 * k); y, z = math.cos(t) * 0.95, 0.4 + math.sin(t) * 2.2; v.pointe((s * 1.72, y, z), (s * 0.75, y * 0.8, z * 0.92), 0.15, "robe", 5)
                v.boule((s * 2.35, -0.55, 1.2), (0.16, 0.20, 0.22), "rouge_l", 2)
    l.boule((cx, cy, 0.5), 0.22, "lueur", 3)
    scene("morsure", [perso("", -3.4, -1.2, 60, "Dodge_Forward", 0.3), v.en_objet(C), g.en_objet(C), brillant(l.en_objet(C))], ronds_=((-3.4, -1.2, 0.7), (cx, cy, 2.4)))


def barque():
    a = Piece("vrai_barque", 4); b = Piece("eau_barque", 4); q = placer(1.9, 1.7, -0.05, 0, 3, -14)
    for p in (a, b):
        with p.dans(q @ Matrix.Scale(0.42, 4)): coque(p)
    with b.dans(placer(1.5, 0.9, 0.55, 0, 0, -14) @ Matrix.Scale(1.45, 4)):      # le rameur, qu'on ne voit que dans l'eau
        b.tour([(0, 0.55), (0.6, 0.42), (1.2, 0.40), (1.5, 0.18)], ["robe2", "robe", "robe", "robe"], 10, True); b.tube(courbe([(0, 0.02, 1.35), (0, -0.18, 1.75), (0, -0.05, 2.05)], 2), [0.30, 0.34, 0.33, 0.25, 0.0], "robe", 8, 0.0); b.boule((0, -0.20, 1.68), (0.20, 0.14, 0.20), "encre_l", 2); [b.boule((s * 0.08, -0.34, 1.70), (0.05, 0.03, 0.035), "rouge_l", 1) for s in (-1, 1)]
        for s in (-1, 1): b.tube(courbe([(s * 0.32, 0, 1.15), (s * 0.55, -0.3, 0.95), (-0.55 + 0.2 * s, -0.75, 1.0)], 2), [0.13, 0.12, 0.11, 0.10, 0.08], "robe2", 6, 0.0)
        b.tube([(0.5, -0.7, 1.2), (-3.4, -1.8, 0.1)], [0.06, 0.07], "bois_n", 6, 0.0)
    r = Piece("vrai_rame", 3); g = Piece("gerbe", 2)      # sa rame sort de l'eau sous les pieds du héros
    for x, y, h, t in ((-1.7, -0.5, 2.5, -14), (-3.1, 0.3, 1.8, 10), (-0.4, -1.2, 1.4, -24)):
        with r.dans(placer(x, y, -0.3, 0, t, 24)): r.tube([(0, 0, 0), (0, 0, h * 0.55)], [0.07, 0.07], "bois_n2", 6, 0.0); r.profil([(-0.09, h * 0.50), (0.09, h * 0.50), (0.22, h * 0.66), (0.22, h * 0.98), (0.10, h * 1.05), (-0.10, h * 1.05), (-0.22, h * 0.98), (-0.22, h * 0.66)], -0.05, 0.05, "bois_n", 0.02)
        gerbe(g, x, y, 0.42, 9, int(h * 10), ("robe2", "v1"))
    f = [(k, 0) for x, y in ((-1.7, -0.5), (-3.1, 0.3), (-0.4, -1.2)) for k in trait_plat(rond_plat(x, y, 0, 0.85, 36) + [rond_plat(x, y, 0, 0.85, 36)[0]], 0.06, 0.06, 0.02)]
    scene("barque", [perso("", -3.0, -1.9, 40, "Running_A", 0.2), a.en_objet(C), b.en_objet(C), r.en_objet(C), g.en_objet(C), plat("danger", f, [(1.0, 0.16, 0.12)], 1.5)], ronds_=((1.9, 1.7, 1.5), (-3.0, -1.9, 0.6)))


def arpenteuse_(p):
    """Une araignée d'eau géante : un corps d'aiguille, six pattes immenses, posée sur la peau de l'eau. Elle regarde -Y."""
    p.tube([(0, 1.5, 1.75), (0, 0.8, 1.72), (0, 0, 1.62), (0, -0.55, 1.60), (0, -0.85, 1.62)], [0.0, 0.17, 0.26, 0.24, 0.10], "encre_l2", 8, 0.0); p.boule((0, -0.98, 1.62), (0.27, 0.26, 0.22), "encre_l2", 2); p.tube([(0, -1.20, 1.56), (0, -1.55, 1.15)], [0.07, 0.0], "rouge_l2", 5, 0.0)
    for s in (-1, 1):
        p.boule((s * 0.20, -1.10, 1.70), (0.11, 0.11, 0.11), "rouge_l", 2); p.tube([(s * 0.08, -1.18, 1.76), (s * 0.35, -1.75, 2.05)], [0.03, 0.0], "ombre2", 4, 0.0)
        for (kx, ky, kz), (fx, fy) in (((1.15, -0.95, 2.35), (1.75, -2.25)), ((1.65, 0.15, 2.65), (2.95, 0.25)), ((1.25, 1.15, 2.5), (2.05, 2.55))): p.tube([(s * 0.18, ky * 0.25, 1.66), (s * kx, ky, kz), (s * fx, fy, 0.02)], [0.085, 0.075, 0.03], "encre_l2", 6, 0.4); p.boule((s * kx, ky, kz), 0.10, "rouge_l2", 1)
    for k in range(4): anneau(p, (0, 0.25 + 0.28 * k, 1.66 + 0.02 * k), 0.25 - 0.035 * k, 0.03, "robe", "y", 12, 4)


def arpenteuse():
    a = Piece("arpenteuse", 4); e = Piece("aiguilles", 3); g = random.Random(4); hx, hy = -3.4, -1.7; sx, sy = 1.9, 0.6
    with a.dans(placer(2.7, 1.7, 0, 0, 0, -52)): arpenteuse_(a)
    for k in range(8):
        u = k / 9; x, y = sx + (hx - sx) * u, sy + (hy - sy) * u; h_ = 0.6 + 1.7 * u
        for j in range(3): a_ = 2 * math.pi * j / 3 + k; q = V((x + math.cos(a_) * 0.20, y + math.sin(a_) * 0.18, -0.1)); e.pointe(q, q + V((math.cos(a_) * 0.16 - 0.12, math.sin(a_) * 0.1, h_ * g.uniform(0.7, 1.05))), 0.15, ("encre_l2", "v1")[j % 2], 5, True)
    f = [(q, 0) for q in trait_plat([(sx, sy, 0), (hx - 1.6, hy - 0.72, 0)], 0.06, 0.06, 0.02)]
    scene("arpenteuse", [perso("", -3.2, -0.2, 200, "Dodge_Forward", 0.35), a.en_objet(C), e.en_objet(C), plat("danger", f, [(1.0, 0.16, 0.12)], 1.6)], ronds_=((-3.2, -0.2, 0.6), (1.9, 0.6, 0.5), (4.4, 2.6, 0.3), (0.9, 1.2, 0.3), (3.3, 0.0, 0.3)))


SCENES = ("entree", "avance", "tel_avance", "vents_ardents", "njord", "aquafulgur", "supersub", "plasma", "ebullition", "retour", "portes", "carpes", "lanterne", "morsure", "barque", "arpenteuse")
if __name__ == "__main__":
    (D / "rendus").mkdir(exist_ok=True)
    for nom in sys.argv[1:]: _scene_neuve(); globals()[nom]()
