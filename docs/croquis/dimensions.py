# Croquis du 24/12/2026 (3e lot) : une « dimension à part » pour le second monde (4 idées, chacune avec ses ennemis et son boss).
#   /home/user/hyper-atelier-3d/.venv/bin/python3 docs/croquis/dimensions.py sentiers   ->   docs/croquis/rendus/d_sentiers.png
# Les noms possibles : la liste SCENES, tout en bas.
import numpy
import mondes_nouveaux as mn
from mondes_nouveaux import *
from mondes_nouveaux import _scene_neuve
from rendu_jeu import ajouter_le_halo, lineaire

C.update({
    # les Limbes
    "fer_n": (0.17, 0.21, 0.27), "fer_n2": (0.27, 0.33, 0.40), "fer_n3": (0.10, 0.12, 0.17), "ame": (0.30, 1.0, 0.78, 1.5), "ame2": (0.62, 1.0, 0.90, 2.0), "ame3": (0.10, 0.52, 0.46, 0.5), "dalle_l": (0.25, 0.32, 0.38), "dalle_l2": (0.20, 0.26, 0.32), "roc_l": (0.13, 0.18, 0.24),
    "os": (0.62, 0.70, 0.68), "os2": (0.40, 0.48, 0.50), "cape": (0.22, 0.14, 0.32), "cape2": (0.34, 0.22, 0.46), "bronze": (0.52, 0.42, 0.30), "bronze2": (0.34, 0.27, 0.24),
    # les Sentiers
    "sable": (0.66, 0.63, 0.70), "sable2": (0.52, 0.49, 0.61), "sable3": (0.78, 0.73, 0.76), "sable4": (0.38, 0.35, 0.50), "fil": (0.62, 0.92, 1.0, 1.9), "fil2": (1.0, 0.90, 0.62, 1.7), "fil3": (0.36, 0.62, 1.0, 1.1), "nuit_s": (0.10, 0.11, 0.30), "trou_s": (0.16, 0.13, 0.32), "argile": (0.62, 0.44, 0.52), "argile2": (0.44, 0.30, 0.44),
    # le Hors-monde
    "bloc0": (0.62, 0.65, 0.72), "bloc1": (0.46, 0.49, 0.57), "bloc2": (0.34, 0.37, 0.45), "bloc3": (0.24, 0.26, 0.34), "bloc4": (0.16, 0.18, 0.25), "bloc5": (0.11, 0.12, 0.18), "tors": (1.0, 0.34, 0.12, 1.7), "tors2": (1.0, 0.70, 0.36, 2.0), "tors3": (0.62, 0.10, 0.10, 0.6), "manteau": (0.10, 0.10, 0.15), "manteau2": (0.20, 0.20, 0.27), "iris": (0.92, 0.12, 0.10, 0.9), "blanc_o": (0.90, 0.90, 0.92), "neant": (0.02, 0.02, 0.04),
    # le Lac noir
    "eau_n": (0.05, 0.03, 0.07), "ombre": (0.10, 0.07, 0.13), "ombre2": (0.24, 0.16, 0.27), "double": (0.50, 0.28, 0.54), "plume": (0.84, 0.78, 0.78), "plume2": (0.58, 0.46, 0.54), "rouge_l": (1.0, 0.16, 0.14, 1.3), "rouge_l2": (0.70, 0.07, 0.12), "rouge_l3": (0.44, 0.04, 0.10), "couronne": (1.0, 0.86, 0.72, 2.6), "couronne2": (1.0, 0.80, 0.70, 0.9), "os_l": (0.80, 0.74, 0.74), "os_l2": (0.54, 0.46, 0.52), "roseau": (0.14, 0.09, 0.15), "stele": (0.30, 0.24, 0.33), "stele2": (0.20, 0.16, 0.24),
})
LIMBES = {**BASE, "couleur_soleil": (0.72, 0.96, 0.92), "energie_soleil": 0.85, "couleur_ombres": (0.24, 0.40, 0.52), "energie_ombres": 0.62, "couleur_sol": (0.05, 0.10, 0.12)}
SENTIERS = {**BASE, "couleur_soleil": (0.90, 0.95, 1.0), "energie_soleil": 0.80, "hauteur_soleil": 24.0, "direction_soleil": -78.0, "couleur_ombres": (0.34, 0.38, 0.66), "energie_ombres": 0.55, "saturation": 0.94, "couleur_sol": (0.50, 0.48, 0.60)}
HORS = {**BASE, "couleur_soleil": (0.92, 0.95, 1.0), "energie_soleil": 0.80, "hauteur_soleil": 56.0, "couleur_ombres": (0.34, 0.36, 0.50), "energie_ombres": 0.50, "couleur_sol": (0.02, 0.02, 0.04)}
LAC = {**BASE, "couleur_soleil": (1.0, 0.72, 0.66), "energie_soleil": 0.72, "hauteur_soleil": 34.0, "direction_soleil": -50.0, "couleur_ombres": (0.44, 0.22, 0.42), "energie_ombres": 0.60, "couleur_sol": (0.05, 0.03, 0.07)}


# ------------------------------------------------------------------ les outils
def emission(nom, teinte, force=1.0):
    m = bpy.data.materials.new(nom); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); e = nt.nodes.new("ShaderNodeEmission"); s = nt.nodes.new("ShaderNodeOutputMaterial")
    e.inputs["Color"].default_value = (*lineaire(teinte[:3]), 1); e.inputs["Strength"].default_value = force; nt.links.new(e.outputs[0], s.inputs[0]); m["fait"] = True; return m


def plat(nom, faces, teintes, force=1.0):
    """Des formes plates qui ont leur propre couleur (le ciel, les silhouettes, la lumière). faces = [(points, numéro de teinte)]."""
    me = bpy.data.meshes.new(nom); pts, fs = [], []
    for q, _ in faces: fs.append(list(range(len(pts), len(pts) + len(q)))); pts += [tuple(v) for v in q]
    me.from_pydata(pts, [], fs); me.update()
    for i, t in enumerate(teintes): me.materials.append(emission(f"{nom}{i}", t, force if not isinstance(force, (list, tuple)) else force[i]))
    for f, (_, i) in zip(me.polygons, faces): f.material_index = i
    o = bpy.data.objects.new(nom, me); o["sans_contour"] = True; o.visible_shadow = False; bpy.context.scene.collection.objects.link(o); return o


def ciel(teintes, y=300.0, bas=-90.0, haut=230.0):
    """Un ciel en dégradé. teintes = [(hauteur, couleur)...]"""
    o = plat("ciel", [([(-520, y, bas), (520, y, bas), (520, y, haut), (-520, y, haut)], 0)], [(0, 0, 0)]); m = o.data.materials[0]; nt = m.node_tree
    g = nt.nodes.new("ShaderNodeNewGeometry"); s = nt.nodes.new("ShaderNodeSeparateXYZ"); r = nt.nodes.new("ShaderNodeMapRange"); c = nt.nodes.new("ShaderNodeValToRGB"); r.inputs[1].default_value, r.inputs[2].default_value = bas, haut
    nt.links.new(g.outputs["Position"], s.inputs[0]); nt.links.new(s.outputs[2], r.inputs[0]); nt.links.new(r.outputs[0], c.inputs[0]); e = next(n for n in nt.nodes if n.type == "EMISSION"); nt.links.new(c.outputs[0], e.inputs["Color"])
    el = c.color_ramp.elements
    while len(el) < len(teintes): el.new(0.5)
    for k, (z, t) in enumerate(teintes): el[k].position = (z - bas) / (haut - bas); el[k].color = (*lineaire(t), 1)
    return o


def brume(y, teinte, z0, z1, force=1.0):
    """Un voile de brume : plein en bas (z0), invisible en haut (z1)."""
    o = plat(f"brume{y}", [([(-520, y, -120), (520, y, -120), (520, y, z1), (-520, y, z1)], 0)], [teinte]); nt = o.data.materials[0].node_tree
    g = nt.nodes.new("ShaderNodeNewGeometry"); s = nt.nodes.new("ShaderNodeSeparateXYZ"); r = nt.nodes.new("ShaderNodeMapRange"); m = nt.nodes.new("ShaderNodeMixShader"); tr = nt.nodes.new("ShaderNodeBsdfTransparent"); e = next(n for n in nt.nodes if n.type == "EMISSION"); fin = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL")
    r.inputs[1].default_value, r.inputs[2].default_value, r.inputs[3].default_value, r.inputs[4].default_value = z0, z1, force, 0.0; nt.links.new(g.outputs["Position"], s.inputs[0]); nt.links.new(s.outputs[2], r.inputs[0]); nt.links.new(r.outputs[0], m.inputs[0]); nt.links.new(tr.outputs[0], m.inputs[1]); nt.links.new(e.outputs[0], m.inputs[2]); nt.links.new(m.outputs[0], fin.inputs[0])
    return o


def etoiles(n=260, graine=3, y=296.0, zs=(12, 190), teintes=((1, 1, 1), (0.72, 0.84, 1.0)), t=0.85, force=1.6):
    h = random.Random(graine); f = []
    for _ in range(n):
        x, z, r = h.uniform(-230, 230), h.uniform(*zs), t * h.choice((0.4, 0.5, 0.6, 0.8, 1.5)); k = r * 0.28
        f.append(([(x - r, y, z), (x - k, y, z - k), (x, y, z - r), (x + k, y, z - k), (x + r, y, z), (x + k, y, z + k), (x, y, z + r), (x - k, y, z + k)], h.randrange(len(teintes))))
    return plat("etoiles", f, teintes, force)


def ruban(pts, l0, l1, y=None):
    """Une bande plate, vue de face, le long de points (x, y, z)."""
    q = [V(p) for p in pts]; n = len(q); a, b = [], []
    for i, p in enumerate(q):
        d = (q[min(i + 1, n - 1)] - q[max(i - 1, 0)]); d = V((d.x, 0, d.z)).normalized(); o = V((-d.z, 0, d.x)) * (l0 + (l1 - l0) * i / (n - 1)); a.append(p + o); b.append(p - o)
    return [[a[i], a[i + 1], b[i + 1], b[i]] for i in range(n - 1)]


def ile(p, x, y, z, r, h, dessus, flanc, graine=1, n=22, ex=1.0, ey=1.0):
    """Un morceau de terre arraché qui flotte."""
    g = random.Random(graine); ks = [g.uniform(0.86, 1.10) for _ in range(n)]; rangs = []; pts = []
    for zz, k, b in ((0, 1.0, 0), (-0.10 * h, 1.03, 0.05), (-0.34 * h, 0.80, 0.16), (-0.66 * h, 0.44, 0.25), (-1.0 * h, 0.08, 0.3)):
        rangs.append(range(len(pts), len(pts) + n)); pts += [(x + math.cos(2 * math.pi * i / n) * r * ks[i] * k * ex * (1 + g.uniform(-b, b)), y + math.sin(2 * math.pi * i / n) * r * ks[i] * k * ey * (1 + g.uniform(-b, b)), z + zz * (1 + g.uniform(-b, b))) for i in range(n)]
    f = [list(rangs[0])]; c = [dessus]
    for a, b in zip(rangs, rangs[1:]):
        for i in range(n): j = (i + 1) % n; f.append([b[i], b[j], a[j], a[i]]); c.append(flanc)
    p.ajouter(pts, f, c, True)


TEL = [False]


def vue(nom, objets, ambiance, ici, la, champ, taille, halo=0.9, seuil=1.0, sol_z=None, apres=None):
    if TEL[0]: objets = objets + SOLS[nom](); nom, ici, la, champ, taille = nom + "_tel", (0.0, -10.6, 18.0), (0.0, 0.2, 0.0), 38, (1080, 1750)
    sol = bpy.context.scene.objects["Sol"]; sol.scale = (30, 30, 1)
    if sol_z is not None: sol.location.z = sol_z
    bpy.context.view_layer.update(); habiller_comme_le_jeu(maillages_visibles(objets), sol, ambiance)
    s = bpy.context.scene; s.render.use_freestyle = False; s.cycles.diffuse_bounces = s.cycles.glossy_bounces = 0
    if apres: apres(sol)
    cam = nouvelle_camera("Vue"); cam.data.sensor_fit = "HORIZONTAL"; cam.data.angle_x = math.radians(champ); cam.data.clip_end = 1500.0; viser(cam, V(ici), V(la))
    f = D / "rendus" / f"d_{nom}.png"; rendre(cam, f.with_suffix(".exr"), taille); lin = lire_exr(f.with_suffix(".exr"))
    Image.fromarray((couleurs_du_jeu(ajouter_le_halo(lin, halo, seuil), ambiance) * 255 + 0.5).astype("uint8"), "RGB").save(f); f.with_suffix(".exr").unlink(); print("CASE", nom)


ICI, LA, CHAMP, TAILLE = (0.0, -21.0, 7.4), (0.0, 20.0, 3.3), 54, (1600, 1000)


def corps_simple(p, c, c2, md, mg, pieds=((-0.24, -0.10), (0.24, 0.10)), H=1.0, jambes=True):
    """Un guerrier simple (jambes, tronc, bras), sans tête."""
    if jambes:
        for i, (x, y) in enumerate(pieds): s = -1 if i == 0 else 1; p.tube([(s * 0.16, 0, 0.78 * H), (x * 1.1, y * 0.5 - 0.10, 0.42 * H), (x, y, 0.06)], [0.17, 0.14, 0.12], c, 8, 0.2); p.boule((x, y - 0.09, 0.08), (0.13, 0.21, 0.09), c2, 2)
    p.tour([(0.62 * H, 0.36), (0.86 * H, 0.27), (1.10 * H, 0.32), (1.32 * H, 0.37), (1.46 * H, 0.28), (1.52 * H, 0.13)], [c2, c, c, c, c], 14)
    for s, m in ((-1, md), (1, mg)):
        m = V(m); e = V((s * 0.38, 0, 1.36 * H)); q = courbe([e, e.lerp(m, 0.5) + V((s * 0.13, 0.05, -0.12)), m], 3); p.tube(q, [0.14, 0.13, 0.12, 0.11, 0.10, 0.09, 0.09][:len(q)], c, 8, 0.3); p.boule(m, 0.11, c2, 2)


def anneaux_de_chaine(p, a, b, r=0.5, ep=0.13, c="fer_n2"):
    a, b = V(a), V(b); n = max(int((b - a).length / (r * 1.45)), 1); d = (b - a).normalized(); u = d.cross(V((0, 1, 0))).normalized(); w = d.cross(u)
    for k in range(n):
        o = a.lerp(b, (k + 0.5) / n); v = u if k % 2 else w; q = [o + d * math.cos(t) * r + v * math.sin(t) * r * 0.62 for t in [2 * math.pi * i / 10 for i in range(11)]]; p.tube(q, [ep] * 11, c, 5, 0.0)


# ------------------------------------------------------------------ 1. les Limbes : le royaume des morts où l'on t'entraîne
def flamme(p, x, y, z, t=1.0, c="ame", penche=0.3):
    """Une âme : une larme de lumière qui monte."""
    p.tube(courbe([(x, y, z), (x + 0.02, y, z + 0.30 * t), (x + penche * 0.5 * t, y, z + 0.75 * t), (x + penche * t, y, z + 1.25 * t)], 3), [0.0, 0.16 * t, 0.21 * t, 0.19 * t, 0.15 * t, 0.10 * t, 0.06 * t, 0.03 * t, 0.012 * t, 0.0], c, 8, 0.0)


def armure_vide(p, haut=1.0):
    """L'Armure vide : plus personne dedans, seulement une flamme."""
    p.tour([(0.62, 0.52), (0.80, 0.46), (1.04, 0.34), (1.10, 0.34)], ["fer_n3", "fer_n", "bronze"], 12, True)
    for k in range(9): a = 2 * math.pi * k / 9; p.pointe((math.cos(a) * 0.47, math.sin(a) * 0.47, 0.72), (math.cos(a) * 0.52, math.sin(a) * 0.52, 0.10 + 0.22 * (k % 2)), 0.17, "cape", 4)
    p.tour([(1.08, 0.31), (1.34, 0.46), (1.62, 0.50), (1.82, 0.36), (1.90, 0.24)], ["fer_n", "fer_n2", "fer_n2", "fer_n"], 14)
    p.profil([(-0.10, 1.70), (0.10, 1.70), (0.14, 1.40), (0, 1.16), (-0.14, 1.40)], -0.55, -0.40, "bronze", 0.03)
    for s in (-1, 1):
        p.boule((s * 0.56, 0, 1.76), (0.31, 0.32, 0.26), "fer_n2", 2, facettes=True); p.pointe((s * 0.62, 0, 1.86), (s * 0.92, 0, 2.30), 0.13, "bronze", 5)
    for s, m in ((-1, (-0.80, -0.46, 1.36)), (1, (0.80, -0.36, 1.18))):
        m = V(m); e = V((s * 0.62, -0.02, 1.62)); d = (m - e); p.tube([e + d * 0.10, e + d * 0.45 + V((s * 0.10, 0.04, -0.06))], [0.13, 0.12], "ame3", 8, 0.0); p.tube([e + d * 0.50 + V((s * 0.09, 0.03, -0.05)), m], [0.17, 0.14], "fer_n2", 8, 0.0, True); p.boule(m, 0.15, "fer_n", 2)
    p.tour([(1.96, 0.20), (2.02, 0.30), (2.34, 0.34), (2.56, 0.26), (2.70, 0.05)], ["bronze", "fer_n2", "fer_n2", "fer_n"], 10, True); p.pierre((0, -0.30, 2.20), (0.46, 0.14, 0.12), "neant", chanfrein=0.0)
    for s in (-1, 1): p.pierre((s * 0.11, -0.345, 2.225), (0.13, 0.08, 0.06), "ame2", (0, s * 14, 0), 0.0); p.tube(courbe([(s * 0.28, 0, 2.42), (s * 0.60, 0, 2.52), (s * 0.66, -0.04, 2.92)], 2), [0.10, 0.09, 0.07, 0.04, 0.0], "bronze", 6, 0.0)
    for x, z in ((0.0, 2.66), (-0.12, 0.62), (0.16, 0.50)): flamme(p, x, 0.05, z if z > 1 else 0.25, 0.55, "ame", 0.2)
    with p.dans(placer(-0.82, -0.50, 1.36, 18, -30, 0)): p.tube([(0, 0, -0.5), (0, 0, 1.0)], [0.05, 0.05], "fer_n3", 7, 0.0); p.profil([(0.04, 0.55), (0.62, 0.40), (0.72, 0.80), (0.60, 1.16), (0.04, 0.98)], -0.05, 0.05, "fer_n2", 0.03); p.pointe((0, 0, 0.98), (0, 0, 1.36), 0.08, "bronze", 5)


def passeur(p):
    """Le Passeur : il ramasse les âmes dans sa lanterne et les donne aux autres."""
    p.tour([(0.05, 0.10), (0.35, 0.52), (0.95, 0.46), (1.60, 0.36), (1.95, 0.20)], ["cape", "cape", "cape2", "cape2"], 14)
    for k in range(10): a = 2 * math.pi * k / 10; p.pointe((math.cos(a) * 0.46, math.sin(a) * 0.46, 0.52), (math.cos(a) * 0.62, math.sin(a) * 0.62, -0.05 + 0.20 * (k % 3) / 2), 0.17, "cape", 4)
    with p.dans(placer(0, -0.10, 1.80, 14, 0, 0)):
        p.tour([(0.0, 0.34), (0.22, 0.44), (0.52, 0.38), (0.80, 0.16), (1.00, 0.02)], "cape2", 14); p.boule((0, -0.24, 0.32), (0.25, 0.24, 0.27), "neant", 3)
        for s in (-1, 1): p.boule((s * 0.10, -0.46, 0.34), (0.045, 0.04, 0.045), "ame2", 2)
    q = courbe([(-0.34, 0, 1.70), (-0.62, -0.22, 1.40), (-0.74, -0.52, 1.52)], 3); p.tube(q, [0.12, 0.14, 0.15, 0.17, 0.19, 0.20, 0.22], "cape2", 8, 0.0); p.boule((-0.77, -0.60, 1.54), 0.11, "os", 2)
    q = courbe([(0.34, 0, 1.70), (0.60, -0.28, 1.42), (0.30, -0.60, 1.26)], 3); p.tube(q, [0.12, 0.14, 0.15, 0.17, 0.19, 0.20, 0.22], "cape2", 8, 0.0); p.boule((0.24, -0.66, 1.24), 0.11, "os", 2)
    p.tube(courbe([(0.62, -0.62, 0.0), (0.20, -0.66, 1.30), (-0.78, -0.62, 2.60), (-1.30, -0.62, 2.92), (-1.55, -0.62, 2.72)], 3), [0.05] * 13, "fer_n3", 7, 0.0)
    p.tube([(-1.55, -0.62, 2.72), (-1.55, -0.62, 2.45)], [0.025, 0.025], "bronze", 5, 0.0); p.tour([(0, 0)], "bronze") if False else None
    with p.dans(placer(-1.55, -0.62, 1.62)):
        p.tour([(0.0, 0.20), (0.08, 0.30), (0.12, 0.26)], "bronze", 8, True); p.tour([(0.70, 0.26), (0.74, 0.34), (0.86, 0.18), (0.92, 0.05)], "bronze", 8, True); p.boule((0, 0, 0.40), (0.20, 0.20, 0.26), "ame2", 2)
        for k in range(6): a = 2 * math.pi * k / 6; p.tube([(math.cos(a) * 0.25, math.sin(a) * 0.25, 0.10), (math.cos(a) * 0.28, math.sin(a) * 0.28, 0.72)], [0.025, 0.025], "bronze2", 4, 0.0)
    for x, y, z, t in ((-2.1, -0.4, 2.1, 0.45), (-1.1, -0.9, 2.55, 0.38), (-2.0, -0.8, 1.35, 0.35)): flamme(p, x, y, z, t, "ame", -0.3)


def glas(p):
    """Le Glas : une cloche fêlée qui marche ; quand elle sonne, les autres accélèrent."""
    for a, g in ((-125, 0.62), (-55, 0.62), (90, 0.55)):
        d = V((math.cos(math.radians(a)), math.sin(math.radians(a)), 0)); q = [d * 0.40 + V((0, 0, 0.92)), d * 0.95 + V((0, 0, 0.80)), d * 0.88 + V((0, 0, 0.05))]; p.tube(q, [0.12, 0.10, 0.07], "os", 7, 0.3); p.boule(q[1], 0.15, "os2", 2); [p.pointe(q[2] + V((0, 0, 0.03)), q[2] + Matrix.Rotation(math.radians(j * 34), 3, "Z") @ d * 0.34, 0.07, "os", 4) for j in (-1, 0, 1)]
    with p.dans(placer(0, 0, 0.75, -6, 7, 0)):
        p.tour([(0.0, 0.92), (0.10, 0.96), (0.22, 0.86), (0.60, 0.70), (1.15, 0.60), (1.50, 0.46), (1.66, 0.22), (1.70, 0.0)], ["bronze2", "bronze", "bronze2", "bronze", "bronze", "bronze2", "bronze2"], 18); p.tour([(0.04, 0.80), (0.05, 0.0)], "neant", 16)
        anneau(p, (0, 0, 1.86), 0.22, 0.07, "bronze", "y", 12); p.tube(courbe([(0.10, -0.80, 0.16), (0.24, -0.72, 0.52), (0.08, -0.66, 0.80), (0.20, -0.63, 1.12)], 3), [0.03, 0.05, 0.05, 0.045, 0.05, 0.045, 0.04, 0.035, 0.02, 0.0], "ame2", 6, 0.0)
        for s in (-1, 1): p.boule((s * 0.25, -0.66, 0.92), (0.13, 0.06, 0.10), "ame2", 2)
        p.tube([(0, 0, 0.3), (0, -0.05, -0.12)], [0.05, 0.06], "fer_n2", 6, 0.0); p.boule((0, -0.06, -0.18), 0.17, "fer_n2", 2)


def roi_vide(p):
    """Le colosse au loin : une armure de roi, vide, qui a perdu sa couronne."""
    p.tube([(0, 0, -14), (0, 0, -4), (0, 0, 4), (0, 0, 8.2), (0, 0, 10)], [9.0, 9.5, 12.5, 9.5, 4.5], "fer_n3", 10, 0.0, True, aplati=0.62)
    p.profil([(-0.6, 9.0), (0.6, 9.0), (2.0, 4.0), (0.8, -6.0), (-0.8, -6.0), (-2.0, 4.0)], -8.6, -5.0, "fer_n2", 0.25)
    for s in (-1, 1): p.profil([(s * 1.6, 7.6), (s * 7.4, 8.0), (s * 8.4, 3.4), (s * 3.0, 1.6)], -7.7, -4.0, "fer_n", 0.3)
    for s in (-1, 1):
        p.boule((s * 12.5, -0.5, 9.0), (6.6, 6.0, 5.2), "fer_n", 2, 0.04, facettes=True)
        for k in range(3): p.pointe((s * (11.0 + 2.2 * k), -1.0, 12.6 - k * 1.3), (s * (13.4 + 3.4 * k), -1.0, 19.5 - k * 3.0), 1.25, "fer_n2", 5, True)
    p.tour([(8.0, 3.6), (9.2, 5.0), (10.5, 4.6)], "fer_n2", 10, True)
    p.tour([(10.0, 3.4), (11.0, 4.5), (15.5, 5.0), (18.5, 4.3), (20.6, 2.4), (21.4, 0.0)], ["fer_n3", "fer_n", "fer_n", "fer_n2", "fer_n2"], 10, True)
    p.profil([(-0.7, 20.6), (0.7, 20.6), (0.95, 15.6), (0.5, 11.4), (-0.5, 11.4), (-0.95, 15.6)], -5.7, -4.0, "fer_n2", 0.2)
    for s in (-1, 1): p.profil([(s * 0.9, 15.0), (s * 3.9, 16.4), (s * 3.7, 15.2), (s * 1.0, 14.0)], -5.35, -3.0, "ame2", 0.05)
    for k in range(5):
        for s in (-1, 1): p.pierre((s * (1.3 + 0.62 * k), -4.75 + 0.16 * k, 11.7 + 0.1 * k), (0.26, 0.5, 1.7 - 0.2 * k), "neant", chanfrein=0.0)


def sol_des_limbes(p, r=10.5, t=1.7, graine=4):
    if TEL[0]: r = 7.6
    h = random.Random(graine); n = int(r / t) + 1
    for i in range(-n, n + 1):
        for j in range(-n, n + 1):
            x, y = i * t + (j % 2) * t / 2, j * t; d = math.hypot(x, y * 1.12)
            if d > r - 0.6 or h.random() < 0.06 + max(0, d - r * 0.72) * 0.16: continue
            p.pierre((x, y, -0.10 + h.uniform(-0.03, 0.05)), (t * 0.965, t * 0.965, 0.24), h.choice(("dalle_l", "dalle_l", "dalle_l2")), (h.uniform(-1.6, 1.6), h.uniform(-1.6, 1.6), 0), 0.05, 0.03)
    for k in range(9):      # les fissures : la lumière des âmes passe dessous
        a = h.uniform(0, 6.28); q = V((math.cos(a) * h.uniform(1.5, 7), math.sin(a) * h.uniform(1.5, 6), 0.19)); d = h.uniform(0, 6.28); pts = [q]
        for _ in range(6): d += h.uniform(-0.8, 0.8); pts.append(pts[-1] + V((math.cos(d), math.sin(d), 0)) * h.uniform(0.35, 0.7))
        p.tube(pts, [0.02, 0.05, 0.06, 0.07, 0.05, 0.04, 0.0], "ame", 4, 0.0)


def limbes():
    d = Piece("ile", 3); ile(d, 0, 0, -0.06, 7.5 if TEL[0] else 11.2, 9.0, "roc_l", "roc_l", 5, 30, ey=0.92); sol_des_limbes(d)
    for x, y, z, r, h, g in ((-17, 6, 1.6, 3.4, 4.5, 2), (18.5, 9, 3.2, 3.8, 5.5, 3), (-24, 22, 6.5, 4.6, 6.5, 4), (27, 26, 8.0, 4.4, 6.0, 6), (-12.5, 14, -1.8, 2.2, 3.0, 7), (13.0, 16, -1.0, 2.6, 3.6, 8)): ile(d, x, y, z, r, h, "dalle_l2", "roc_l", g)
    for x, y, z, hs in ((-17.6, 6.4, 1.6, (3.6, 2.2)), (18.0, 9.4, 3.2, (4.4, 3.0)), (-24, 22, 6.5, (5.5, 3.2)), (27, 26, 8.0, (5.0, 6.2))):      # des colonnes du monde des vivants, arrachées avec leur sol
        for k, hh in enumerate(hs): p_ = (x + k * 2.2 - 0.6, y + k * 0.5, z); d.pierre(p_, (1.3, 1.3, 0.4), "fer_n2", chanfrein=0.06); d.tour([(z_ + p_[2] + 0.3, r_) for z_, r_ in ((0, 0.46), (hh, 0.40), (hh + 0.05, 0.0))], "os2", 9) if False else None; d.tube([(p_[0], p_[1], p_[2] + 0.3), (p_[0] + 0.05, p_[1], p_[2] + hh)], [0.48, 0.42], "os2", 9, 0.0, True)
    for a, b, r in (((-30, 24, 40), (-9.6, 3.0, 0.2), 0.62), ((31, 26, 40), (9.8, 3.6, 0.2), 0.62), ((-4, 60, 60), (-24, 23, 6.6), 0.7), ((8, 60, 60), (27, 27, 8.2), 0.7)): anneaux_de_chaine(d, a, b, r, r * 0.27)
    for s in (-1, 1):      # deux côtes géantes
        for k, (x, y) in enumerate(((s * 30, 34), (s * 37, 46), (s * 45, 60))): d.tube(courbe([(x, y, -14), (x * 1.06, y, 6), (x * 0.86, y, 21), (x * 0.52, y, 28 + 2 * k)], 4), [2.0 - 0.13 * i for i in range(13)], "os2", 8, 0.0, True)
    r = Piece("colosse", 5)
    with r.dans(placer(0, 72, -4.0) @ Matrix.Scale(1.12, 4)): roi_vide(r)
    a = Piece("ames", 6); h = random.Random(8)
    for _ in range(46): x, y = h.uniform(-34, 34), h.uniform(8, 46); flamme(a, x, y, h.uniform(-6, 17), h.uniform(0.7, 1.7), h.choice(("ame", "ame", "ame2")), h.uniform(-0.4, 0.4))
    for x, y, z, t in ((-6.8, 2.2, 0.3, 0.7), (7.4, -0.6, 0.4, 0.6), (3.4, 5.6, 0.5, 0.8), (-3.2, 6.4, 0.6, 0.7)): flamme(a, x, y, z, t)
    e = Piece("ennemis", 4)
    for f, x, y, rz in ((armure_vide, -4.6, -0.6, 26), (armure_vide, 1.9, 3.4, -6), (glas, 5.0, -0.2, -26), (passeur, -2.4, 3.6, 12)):
        with e.dans(placer(x, y, 0.14, 0, 0, rz)): f(e)
    t1, t2, t3 = (0.10, 0.24, 0.27), (0.15, 0.36, 0.37), (0.22, 0.49, 0.47); tours = []
    for x, l, z, y in ((-72, 9, 30, 150), (-58, 6, 40, 150), (-46, 8, 26, 150), (52, 7, 38, 150), (64, 10, 28, 150), (80, 6, 44, 150), (-100, 12, 34, 150), (104, 12, 32, 150)): tours += [([(x - l, y, -40), (x + l, y, -40), (x + l * 0.8, y, z * 0.62), (x + l * 0.3, y, z * 0.74), (x, y, z), (x - l * 0.3, y, z * 0.74), (x - l * 0.8, y, z * 0.62)], 0)]
    for x, l, z, y in ((-128, 9, 52, 190), (-84, 8, 60, 190), (-30, 7, 46, 190), (34, 7, 50, 190), (92, 9, 58, 190), (130, 9, 48, 190)): tours += [([(x - l, y, -40), (x + l, y, -40), (x + l * 0.7, y, z * 0.6), (x, y, z), (x - l * 0.7, y, z * 0.6)], 1)]
    fond = plat("loin", tours, [t2, t3]); voiles = [brume(56, (0.30, 0.62, 0.56), -7, 11, 0.96), brume(130, (0.36, 0.70, 0.62), -10, 26, 0.9)]; c_ = ciel([(-90, (0.03, 0.07, 0.09)), (-8, (0.16, 0.40, 0.40)), (16, (0.42, 0.78, 0.68)), (52, (0.18, 0.42, 0.46)), (110, (0.07, 0.13, 0.22)), (230, (0.03, 0.04, 0.10))])
    vue("limbes", [e.en_objet(C), d.en_objet(C), r.en_objet(C), a.en_objet(C), fond, c_, *voiles] + heros(-0.6, -3.4), LIMBES, ICI, LA, CHAMP, TAILLE, 0.8, sol_z=-60)


# ------------------------------------------------------------------ 2. les Sentiers : le désert où tous les fils se rejoignent
def hauteur_dune(x, y, plat_=10.0):
    d = math.hypot(x, max(abs(y) - 1.0, 0) * 1.05); m = min(max((d - plat_) / 22.0, 0.0), 1.0); m = m * m * (3 - 2 * m)
    u = (y * 0.55 - x * 0.62) * 0.062 + 0.62 * math.sin(y * 0.047 + 1.0) + 0.16 * math.sin((x + y) * 0.10); f = u - math.floor(u); v = f / 0.62 if f < 0.62 else (1 - f) / 0.38
    return m * (7.6 * v ** 1.15 - 1.6) + 0.06 * math.sin(x * 1.3 + 0.8 * math.sin(y * 0.6)) * (1 - m)


def dunes(p, n=120, m=110):
    xs = [-75 + 150 * i / n for i in range(n + 1)]; ys = [-22 + 150 * (j / m) ** 1.5 for j in range(m + 1)]
    pts = [(x, y, hauteur_dune(x, y)) for y in ys for x in xs]; f = [[j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i] for j in range(m) for i in range(n)]
    p.ajouter(pts, f, "sable")


def arbre_de_lumiere(y=150.0, graine=7):
    """L'Arbre des fils : tous les chemins montent dans ses branches."""
    h = random.Random(graine); f = []
    def branche(q, a, l, w, k):
        pts = [q]; n = 5
        for _ in range(n): a += h.uniform(-0.12, 0.12) + (0.030 * (1 if math.cos(a) > 0 else -1) * -1 if k < 5 else 0); pts.append(pts[-1] + V((math.cos(a), 0, math.sin(a))) * l / n)
        f.extend((r, 0 if k > 4 else 1 if k > 2 else 2) for r in ruban(pts, w, w * 0.62))
        if k: [branche(pts[-1 - i], a + s * h.uniform(0.26, 0.62), l * h.uniform(0.66, 0.86), w * (0.60 if i == 0 else 0.42), k - 1) for i, s in ((0, -1), (0, 1), *(((2, h.choice((-1, 1))),) if k > 2 else ()))]
    for x, a, l, w in ((-0.7, 1.72, 14, 0.62), (0.0, 1.57, 16, 0.80), (0.8, 1.42, 14, 0.62), (-1.4, 2.05, 15, 0.42), (1.5, 1.10, 15, 0.42)): branche(V((x, y, 5)), a, l, w, 7)
    for k in range(-7, 8): f += [(r, 1) for r in ruban(courbe([(k * 5.0, y, -3), (k * 1.3, y, 3), (k * 0.22, y, 13)], 4), 0.12, 0.34)]
    return plat("arbre", f, [(1.0, 0.98, 0.92), (0.74, 0.92, 1.0), (0.46, 0.64, 0.92)], [1.9, 1.35, 0.85])


def modele(p, vivant=True):
    """Le Modelé : un guerrier de sable, qui sort du sol. Tant que son fil tient, il se reforme."""
    p.tour([(0.0, 0.80), (0.07, 0.60), (0.26, 0.36), (0.62, 0.21), (0.94, 0.20), (1.16, 0.28), (1.40, 0.37), (1.60, 0.40), (1.74, 0.27), (1.82, 0.13)], ["sable2", "sable2", "sable", "sable2", "sable", "sable", "sable3", "sable3", "sable"], 14)
    for k in range(3): p.tube(courbe([(math.cos(a) * r_, math.sin(a) * r_, z) for a, r_, z in [(k * 2.1 + u * 3.4, 0.70 * (1 - u) + 0.24, 0.05 + 1.02 * u) for u in (0, 0.25, 0.5, 0.75, 1.0)]], 3), [0.0] + [0.055] * 11 + [0.0], "sable3", 5, 0.0)      # le sable monte en vrille
    casse = [(-0.68, -0.46, 1.36), (0.66, -0.20, 1.24)]
    for s, m in zip((-1, 1), casse):
        m = V(m); e = V((s * 0.42, 0, 1.60)); q = courbe([e, e.lerp(m, 0.5) + V((s * 0.14, 0.05, -0.10)), m], 3)
        if s > 0: q = q[:5]; [p.boule(q[-1] + V((0.09 * k, -0.05 * k, -0.10 * k)), 0.075 - 0.015 * k, "sable2", 1) for k in range(1, 4)]      # un bras qui s'effrite
        p.tube(q, [0.16, 0.14, 0.12, 0.11, 0.10, 0.09, 0.09][:len(q)], "sable", 8, 0.3); p.boule(e + V((s * 0.03, 0, 0.05)), (0.25, 0.25, 0.18), "sable3", 1, 0.05, facettes=True)
    p.boule((-0.68, -0.46, 1.36), 0.11, "sable2", 2)
    with p.dans(placer(0, -0.03, 1.80, 6, 0, 0)):      # un casque antique
        p.tour([(0.0, 0.17), (0.06, 0.25), (0.36, 0.29), (0.58, 0.20), (0.68, 0.03)], ["sable2", "sable", "sable", "sable3"], 12); p.profil([(-0.17, 0.06), (0.17, 0.06), (0.19, 0.36), (-0.19, 0.36)], -0.30, -0.10, "trou_s", 0.0); p.profil([(-0.035, 0.12), (0.035, 0.12), (0.045, 0.42), (-0.045, 0.42)], -0.335, -0.10, "sable3", 0.0)
        p.tube(courbe([(0, -0.24, 0.62), (0, 0.0, 0.92), (0, 0.32, 0.80), (0, 0.46, 0.40)], 3), [0.03, 0.07, 0.09, 0.10, 0.10, 0.09, 0.08, 0.06, 0.05, 0.0], "sable2", 6, 0.0)
        if vivant: [p.boule((s * 0.105, -0.315, 0.27), (0.05, 0.03, 0.035), "fil", 1) for s in (-1, 1)]
    if vivant:
        p.boule((0, -0.345, 1.42), (0.13, 0.08, 0.13), "trou_s", 2); p.boule((0, -0.41, 1.42), (0.065, 0.04, 0.065), "fil", 2)
        for a, l in ((0.5, 0.30), (2.4, 0.26), (-1.7, 0.36)): p.tube([(math.cos(a) * 0.11, -0.40, 1.42 + math.sin(a) * 0.11), (math.cos(a + 0.3) * l * 0.7, -0.36, 1.42 + math.sin(a + 0.3) * l * 0.7), (math.cos(a) * l, -0.33, 1.42 + math.sin(a) * l)], [0.022, 0.016, 0.0], "fil", 4, 0.0)
    with p.dans(placer(-0.70, -0.52, 1.36, 30, -20, 0)): p.pierre((0, 0, -0.16), (0.08, 0.08, 0.30), "sable4", chanfrein=0.02); p.profil([(-0.12, 0.10), (0.05, 0.14), (0.16, 0.70), (0.06, 1.30), (-0.10, 1.05), (-0.03, 0.66)], -0.035, 0.035, "sable3", 0.02)


def phalene(p):
    """La Phalène : un grand papillon de nuit qui file la soie de lumière et relie les ennemis entre eux."""
    p.tube(courbe([(0, 0.62, -0.14), (0, 0.30, 0.0), (0, -0.05, 0.04), (0, -0.34, 0.02)], 3), [0.0, 0.10, 0.15, 0.17, 0.17, 0.18, 0.20, 0.21, 0.19, 0.12], ["argile2", "argile"] * 4 + ["argile"], 9, 0.0); p.boule((0, -0.44, 0.06), (0.17, 0.16, 0.16), "argile2", 2)
    for s in (-1, 1):
        p.boule((s * 0.11, -0.54, 0.10), 0.065, "fil", 2); p.tube(courbe([(s * 0.06, -0.52, 0.18), (s * 0.26, -0.80, 0.40), (s * 0.58, -0.86, 0.44)], 3), [0.03, 0.045, 0.05, 0.05, 0.045, 0.03, 0.0], "sable3", 5, 0.0)
        for c in ([(0.12, -0.26, 0.10), (0.70, -0.62, 0.48), (1.42, -0.66, 0.74), (1.52, -0.36, 0.70), (1.10, 0.02, 0.46), (0.16, 0.10, 0.08)], [(0.14, 0.08, 0.06), (0.95, 0.06, 0.34), (1.12, 0.42, 0.30), (0.74, 0.80, 0.16), (0.40, 0.52, 0.08)]): feuille(p, [V((s * x, y, z)) for x, y, z in c], "sable3", 0.05)
        o = V((s * 1.02, -0.36, 0.60)); n = V((-s * 0.44, 0.10, 0.88)).normalized(); a = V((1, 0, 0)); a = (a - n * a.dot(n)).normalized(); b = n.cross(a)
        for rr, c, h_ in ((0.24, "argile2", 0.035), (0.16, "fil2", 0.045), (0.08, "trou_s", 0.055)): p.ajouter([o + n * h_ + a * math.cos(k * 0.628) * rr + b * math.sin(k * 0.628) * rr * 0.75 for k in range(10)], [list(range(10))], c)
        for x0, x1 in ((0.45, 0.62), (1.28, 1.40)): p.tube([(s * x0, -0.36 + 0.1 * x0, 0.10 + 0.40 * x0 + 0.04), (s * x1, -0.02 - 0.1 * x0, 0.10 + 0.36 * x1)], [0.025, 0.025], "argile2", 4, 0.0) if False else None


def fuseau(p):
    """Le Fuseau : une toupie de fil ; il tourne sur sa pointe et jette des lassos qui attachent."""
    p.tour([(0.02, 0.0), (0.40, 0.09), (0.66, 0.14), (0.68, 0.46), (0.78, 0.48), (0.80, 0.16)], ["argile2", "argile2", "argile", "argile", "argile"], 14); p.tour([(2.02, 0.13), (2.50, 0.07), (2.56, 0.13), (2.68, 0.10), (2.92, 0.0)], ["argile2", "argile", "argile", "argile"], 10)
    p.tour([(0.80, 0.20), (0.94, 0.38), (1.18, 0.48), (1.42, 0.47), (1.74, 0.30), (2.05, 0.13)], ["sable3", "sable2", "sable3", "sable2", "sable3"], 18)
    for z, r_ in ((1.02, 0.435), (1.60, 0.405), (1.82, 0.27)): anneau(p, (0, 0, z), r_, 0.022, "fil", "z", 22, 4)
    p.profil([(0, 0.92), (0.10, 1.22), (0.07, 1.55), (0, 1.78), (-0.07, 1.55), (-0.10, 1.22)], -0.52, -0.30, "trou_s", 0.0); p.boule((0, -0.51, 1.32), (0.045, 0.04, 0.24), "fil2", 2)
    for s, h_ in ((-1, 0.25), (1, -0.1)): p.tube(courbe([(s * 0.34, 0, 1.55), (s * 0.95, -0.25, 2.05 + h_), (s * 1.30, -0.35, 1.55 + h_), (s * 1.02, -0.45, 1.05 + h_), (s * 0.74, -0.35, 1.42 + h_)], 4), [0.03] * 17, "fil", 5, 0.0)


def potier(p):
    """Le Potier : un scarabée qui porte un tour de potier ; il y façonne de nouveaux Modelés."""
    p.boule((0, 0.10, 0.72), (0.82, 1.00, 0.52), "argile2", 3); p.boule((0, 0.14, 0.80), (0.80, 0.96, 0.50), "argile", 3); p.boule((0, -0.92, 0.62), (0.46, 0.40, 0.32), "argile2", 2, 0.03, facettes=True); p.pierre((0, 0.1, 1.24), (0.05, 1.5, 0.06), "argile2", chanfrein=0.0)
    for s in (-1, 1):
        p.boule((s * 0.22, -1.24, 0.70), (0.09, 0.07, 0.09), "fil", 2); p.tube(courbe([(s * 0.28, -1.16, 0.50), (s * 0.62, -1.55, 0.44), (s * 0.30, -1.90, 0.40)], 2), [0.11, 0.12, 0.10, 0.07, 0.0], "argile2", 6, 0.0)
        for k, (y, g) in enumerate(((-0.50, -0.45), (0.10, 0.0), (0.66, 0.45))): p.tube([(s * 0.68, y, 0.62), (s * 1.18, y + g * 0.6, 0.86), (s * 1.42, y + g, 0.02)], [0.11, 0.10, 0.05], "argile2", 6, 0.3)
    p.tube([(0, 0.12, 1.24), (0, 0.12, 1.42)], [0.20, 0.20], "argile2", 9, 0.0); p.tour([(1.42, 0.62), (1.44, 0.66), (1.52, 0.66), (1.54, 0.60)], "sable4", 20)
    with p.dans(placer(0, 0.12, 1.53)):      # un buste de sable, pas encore fini
        p.tour([(0.0, 0.40), (0.14, 0.36), (0.34, 0.25), (0.56, 0.33), (0.78, 0.36), (0.94, 0.15), (1.02, 0.12), (1.10, 0.21), (1.30, 0.23), (1.42, 0.14), (1.46, 0.02)], ["sable2", "sable", "sable3", "sable", "sable", "sable2", "sable2", "sable", "sable", "sable3"], 14); p.pierre((0, -0.20, 1.18), (0.26, 0.08, 0.07), "trou_s", chanfrein=0.0); p.boule((0, -0.33, 0.62), (0.08, 0.05, 0.10), "fil", 2)


def fil(p, a, b, c="fil", r=0.045, creux=0.5):
    a, b = V(a), V(b); p.tube(courbe([a, a.lerp(b, 0.5) + V((0, 0, -creux)), b], 6), [r] * 13, c, 5, 0.0)


def sentiers():
    d = Piece("dunes", 3); dunes(d); do = d.en_objet(C); do["sans_contour"] = True
    r = Piece("reperes", 4)
    for x, y, z, rx, ry, rz, t in ((-15.0, 13, 0.0, 6, 14, 24, 3.6), (17.0, 22, 0.6, -4, -16, -28, 5.2)):      # des Modelés géants, à moitié ensevelis
        with r.dans(placer(x, y, z - t * 0.95, rx, ry, rz) @ Matrix.Scale(t, 4)): modele(r, False)
    for k in range(9): a = math.radians(-18 + 19 * k); q = [V((24 + math.cos(a) * rr * 1.0, 40 + k * 0.3, 0.5 + math.sin(a) * rr)) for rr in (10, 13)]; r.tube([q[0], q[1]], [0.85, 0.12], "sable3", 6, 0.0, True) if False else None
    lum = Piece("chemins", 2)      # les chemins de lumière, posés sur les dunes, qui vont tous vers l'Arbre
    for x0, y0, x1 in ((-3.6, 7.5, -1.0), (4.4, 7.0, 1.4), (-9.5, 5.0, -3.4), (10.0, 5.5, 3.6), (-20.0, 9.0, -8.0), (22, 10, 8.0), (0.6, 9.0, 0.3)):
        q = []
        for i in range(60): s = i / 59; y = y0 + (132 - y0) * s ** 1.5; x = x0 + (x1 - x0) * s + math.sin(s * 9 + x0) * (0.9 + 5.0 * s) * (1 - s); q.append((x, y, hauteur_dune(x, y) + 0.12 + 0.35 * s))
        lum.tube(q, [0.06 + 0.24 * (i / 59) for i in range(60)], "fil", 4, 0.0, aplati=0.3)
    e = Piece("ennemis", 4); z = 0.05
    for f, x, y, rz in ((modele, -4.6, -0.4, 24), (modele, -1.9, 3.4, 8), (potier, 4.9, 0.2, -30), (fuseau, 2.3, 4.2, -8)):
        with e.dans(placer(x, y, z, 0, 0, rz)): f(e)
    with e.dans(placer(1.0, 0.6, 3.0, 24, 6, -16)): phalene(e)
    l = Piece("liens", 1); fil(l, (-4.42, -0.78, 1.44), (-1.9, 3.0, 1.44)); fil(l, (-1.8, 3.05, 1.44), (1.0, 1.1, 2.95), creux=0.7); fil(l, (1.0, 1.1, 2.95), (4.8, -0.1, 2.2), creux=0.6); fil(l, (1.0, 1.1, 2.95), (2.2, 3.8, 1.5), creux=0.3)
    for x, y, zz in ((-4.6, -0.4, 2.6), (-1.9, 3.4, 2.6)): l.tube([(x, y, zz), (x + 0.5, y + 14, 44)], [0.02, 0.02], "fil3", 4, 0.0)
    for x, y in ((-26, 34), (-13, 50), (15, 44), (30, 38), (-40, 62), (44, 66), (-6, 72), (8, 66)): l.tube([(x, y, hauteur_dune(x, y)), (x * 0.9, y + 18, 78)], [0.05, 0.05], "fil3", 4, 0.0)
    lo = l.en_objet(C); lo["sans_contour"] = True; ch = lum.en_objet(C); ch["sans_contour"] = True
    fond = ciel([(-90, (0.40, 0.42, 0.56)), (0, (0.52, 0.56, 0.70)), (12, (0.34, 0.42, 0.60)), (40, (0.15, 0.20, 0.38)), (85, (0.07, 0.08, 0.20)), (230, (0.03, 0.03, 0.10))])
    vue("sentiers", [e.en_objet(C), r.en_objet(C), do, lo, ch, arbre_de_lumiere(), etoiles(), fond] + heros(-0.6, -3.5), SENTIERS, ICI, LA, CHAMP, TAILLE, 0.75, sol_z=-40)



# ------------------------------------------------------------------ 3. le Hors-monde : des blocs à l'infini, et une spirale qui avale tout
def spirale(p, r0, tours, w, c="tors", y=0.0, n=70, z=None):
    """Une spirale plate, face à -Y (ou posée au sol si z est donné)."""
    q = [((r0 * (k / n) ** 1.15), k / n * tours * 2 * math.pi) for k in range(n + 1)]
    p.tube([(math.cos(a) * r_, y, math.sin(a) * r_) if z is None else (math.cos(a) * r_, math.sin(a) * r_, z) for r_, a in q], [w * (0.25 + 0.75 * k / n) * (1 if k < n * 0.86 else (n - k) / (n * 0.14)) for k in range(n + 1)], c, 5, 0.0, aplati=0.4)


def absent(p):
    """L'Absent : un manteau vide, un cube à la place de la tête. Les coups le traversent, sauf quand il frappe."""
    p.tour([(0.02, 0.05), (0.25, 0.50), (0.90, 0.42), (1.45, 0.34), (1.72, 0.40), (1.90, 0.22)], ["manteau", "manteau", "manteau2", "manteau2", "manteau2"], 12)
    for k in range(9): a = 2 * math.pi * k / 9; p.pointe((math.cos(a) * 0.44, math.sin(a) * 0.44, 0.44), (math.cos(a) * 0.62, math.sin(a) * 0.62, 0.02 + 0.16 * (k % 3) / 2), 0.19, "manteau", 4)
    for k in range(5): a = math.radians(-160 + 35 * k + 5); p.pointe((math.cos(a) * 0.30, math.sin(a) * 0.30, 1.74), (math.cos(a) * 0.46, math.sin(a) * 0.46, 2.12), 0.13, "manteau2", 4)
    with p.dans(placer(0, -0.04, 2.02, 8, 10, 14)): p.pierre((0, 0, 0), (0.50, 0.50, 0.50), "bloc0", chanfrein=0.03); p.pierre((0.0, -0.25, 0.20), (0.36, 0.06, 0.09), "neant", chanfrein=0.0); p.boule((0.05, -0.28, 0.245), (0.05, 0.03, 0.05), "tors2", 2)
    q = courbe([(-0.36, 0, 1.66), (-0.72, -0.16, 1.50), (-0.92, -0.56, 1.66)], 3); p.tube(q, [0.13, 0.14, 0.16, 0.17, 0.19, 0.21, 0.23], "manteau2", 8, 0.0); q = courbe([(0.36, 0, 1.66), (0.60, -0.06, 1.30), (0.66, -0.26, 1.02)], 3); p.tube(q, [0.13, 0.14, 0.16, 0.17, 0.18, 0.20, 0.22], "manteau2", 8, 0.0)
    for x, y, z, s_ in ((-0.98, -0.72, 1.72, 0.17), (-1.13, -0.90, 1.88, 0.12), (-0.86, -0.94, 1.90, 0.11), (0.70, -0.36, 0.86, 0.17), (0.80, -0.44, 0.66, 0.11)): p.pierre((x, y, z - s_ / 2), (s_, s_, s_), "bloc1", (12, 24, 30), 0.015)      # des mains en petits cubes


def bloc(p, a=0.0, t=1.7):
    """Le Bloc : un cube qui bascule de face en face, et qui a un œil sur une seule de ses faces."""
    with p.dans(placer(t / 2 * math.cos(0), 0, 0) @ placer(0, 0, 0, 0, a, 0) @ placer(-t / 2, 0, 0)):
        p.pierre((0, 0, 0), (t, t, t), "bloc0", chanfrein=0.07); [p.pierre((s * t * 0.40, 0, t * 0.40 + 0.0), (0.05, t * 1.012, 0.05), "bloc2", chanfrein=0.0) for s in ()]
        for z in (0.22, 0.78): p.pierre((0, 0, t * z), (t * 1.012, t * 1.012, 0.05), "bloc2", chanfrein=0.0)
        p.profil([(-0.62, t * 0.52), (-0.30, t * 0.66), (0.30, t * 0.66), (0.62, t * 0.52), (0.30, t * 0.38), (-0.30, t * 0.38)], -t / 2 - 0.02, -t / 2 + 0.05, "neant", 0.0); p.disque((0.0, -t / 2 - 0.03, t * 0.52), 0.23, 0.04, "tors", 16, chanfrein=0.0); p.disque((0.0, -t / 2 - 0.05, t * 0.52), 0.11, 0.04, "neant", 12, chanfrein=0.0)


def pli(p):
    """Le Pli : des cadres de pierre pliés les uns dans les autres ; ce qui entre dans sa spirale ressort ailleurs."""
    for k, (l, e, y, a) in enumerate(((2.30, 0.30, 0.42, 45), (1.78, 0.24, 0.20, 28), (1.36, 0.19, 0.0, 12))):
        with p.dans(placer(0, y, 1.75, 0, a, 0)):
            m = l / 2 - e / 2
            for x, z, lx, lz in ((0, m, l, e), (0, -m, l, e), (m, 0, e, l - 2 * e), (-m, 0, e, l - 2 * e)): p.pierre((x, 0, z - lz / 2), (lx, 0.34, lz), ("bloc0", "bloc1", "bloc0")[k], chanfrein=0.03)
    p.disque((0, 0.30, 1.75), 0.62, 0.06, "neant", 28, chanfrein=0.0)
    with p.dans(placer(0, 0.16, 1.75)): spirale(p, 0.52, 2.6, 0.045, "tors2", n=50)
    for x, z, s_ in ((-0.10, 0.16, 0.16), (0.18, 0.02, 0.11), (0.02, -0.02, 0.08)): p.pierre((x, 0.1, z), (s_, s_, s_), "bloc1", (10, 20, 30), 0.02)


def blocs(p, graine=5):
    h = random.Random(graine); t = 4.4
    for i in range(-2, 3):
        for j in range(-2, 2):
            if TEL[0] and (i, j) in ((-1, -1), (1, -2), (2, 0), (-2, 1), (0, 1)): continue
            p.pierre((i * t, j * t + 1.4, -9.0 + h.uniform(-0.05, 0.05)), (t - 0.07, t - 0.07, 9.0), "bloc1" if (i + j) % 2 else "bloc0", chanfrein=0.09)
    for i in range(-9, 10):
        for j in range(-3, 6):
            if -3 < i < 3 and j < 2: continue
            z = h.uniform(-8.5, -1.6) if abs(i) < 5 and j < 5 else h.uniform(-9, 2.6)
            if h.random() < 0.22: continue
            c = "bloc1" if j < 2 else "bloc2"; p.pierre((i * t, j * t + 1.4, z - 14), (t - 0.07, t - 0.07, 14), c, chanfrein=0.10)


def loin_blocs(graine=9):
    h = random.Random(graine); out = []
    for y0, y1, n, c, zz in ((30, 60, 80, "bloc2", (-15, 1.5)), (60, 110, 120, "bloc3", (-18, 5)), (110, 200, 170, "bloc4", (-22, 11))):
        p = Piece("loin", 3)
        for _ in range(n):
            y = h.uniform(y0, y1); x = h.uniform(-0.75, 0.75) * (y + 30); l = h.uniform(3, 7) * (1 + y / 140); z = h.uniform(*zz)
            if abs(x) < 6 + y * 0.10: z = min(z, -3)
            p.pierre((x, y, z - 40), (l, l, 40), c, (0, 0, 0), 0.0)
        o = p.en_objet(C); o["sans_contour"] = True; out.append(o)
    return out


def siphon(p, centre=(0, 118, 25), graine=4):
    """La spirale géante : elle arrache les blocs et les étire jusqu'à son cœur."""
    h = random.Random(graine); o = V(centre)
    for bras in range(5):
        for k in range(30):
            u = k / 29; r_ = 3.2 + 40 * u ** 1.25; a = bras * 2 * math.pi / 5 + 3.6 * (1 - u) ** 1.4 * 1.5; q = o + V((math.cos(a) * r_ * 1.25, (1 - u) * 26 + h.uniform(-2, 2), math.sin(a) * r_ * 0.74)); s_ = (0.5 + 3.4 * u) * h.uniform(0.7, 1.2); et = 1 + 1.6 * (1 - u); ang = math.degrees(math.atan2(math.cos(a) * 0.74, -math.sin(a) * 1.25))
            with p.dans(placer(*q, 0, -ang, 0)): p.pierre((0, 0, -s_ / 2), (s_ * et, s_, s_), ("bloc2", "bloc3")[(k + bras) % 2] if u > 0.4 else "bloc4", (h.uniform(-18, 18), h.uniform(-10, 10), h.uniform(-18, 18)), 0.0)


def hors_monde():
    d = Piece("blocs", 3); blocs(d); g = Piece("siphon", 3); siphon(g); go = g.en_objet(C); go["sans_contour"] = True; f = []
    for bras in range(5):
        q = []
        for k in range(60): u = k / 59; r_ = 2.0 + 38 * u ** 1.3; a = bras * 2 * math.pi / 5 + 0.35 + 3.6 * (1 - u) ** 1.4 * 1.5; q.append((math.cos(a) * r_ * 1.25, 146, 25 + math.sin(a) * r_ * 0.74))
        f += [(r_, 0 if k < 16 else 1 if k < 34 else 2) for k, r_ in enumerate(ruban(q, 0.55, 0.12))]
    tr = plat("bras", f, [(1.0, 0.62, 0.30), (0.95, 0.30, 0.12), (0.45, 0.10, 0.12)], [2.2, 1.4, 0.8])
    coeur = plat("coeur", [([(math.cos(a) * 3.4 * 1.25, 144, 25 + math.sin(a) * 3.4 * 0.74 * 1.2) for a in [2 * math.pi * k / 40 for k in range(40)]], 0)], [(0.0, 0.0, 0.0)])
    e = Piece("ennemis", 4)
    with e.dans(placer(-4.4, -0.2, 0.05, 0, 0, 24)): absent(e)
    with e.dans(placer(4.3, -0.6, 0.05, 0, 0, -24)): bloc(e, 24)
    with e.dans(placer(2.1, 4.4, 0.75, 0, 0, -8)): pli(e)
    with e.dans(placer(-2.3, 4.4, 0.05, 0, 0, 10)): bloc(e, 0, 1.4)
    s_ = Piece("spirales", 2)      # deux distorsions au sol : ce qui entre dans l'une sort par l'autre
    for x, y in ((-7.2, 2.6), (0.7, 0.6)):
        with s_.dans(placer(x, y, 0)): s_.tube([(0, 0, 0.05), (0, 0, 0.06)], [1.12, 1.12], "neant", 28, 0.0); spirale(s_, 1.06, 3.0, 0.07, "tors", z=0.10); anneau(s_, (0, 0, 0.09), 1.16, 0.04, "tors3", "z", 30, 4)
    fan = Piece("fantomes", 4)
    for k, (x, y) in enumerate(((-5.5, 0.5), (-6.4, 1.1))):
        with fan.dans(placer(x, y, 0.05, 0, 0, 24)): absent(fan)
    fan.faces = [(i, c + "_f", s) for i, c, s in fan.faces]; C.update({c: C[c[:-2]] for c in {q[1] for q in fan.faces}}); fo = fan.en_objet(C, alpha=0.22); so = s_.en_objet(C); so["sans_contour"] = True
    fond = ciel([(-90, (0.05, 0.05, 0.08)), (-6, (0.17, 0.18, 0.25)), (14, (0.13, 0.13, 0.20)), (45, (0.06, 0.06, 0.10)), (100, (0.02, 0.02, 0.04)), (230, (0.01, 0.01, 0.02))])
    vue("hors_monde", [e.en_objet(C), d.en_objet(C), *loin_blocs(), go, tr, coeur, so, fo, brume(60, (0.17, 0.18, 0.25), -14, 5, 0.75), brume(108, (0.17, 0.18, 0.25), -14, 12, 0.7), fond] + heros(-0.9, -3.5), HORS, ICI, LA, CHAMP, TAILLE, 0.9, sol_z=-60)


# ------------------------------------------------------------------ 4. le Lac noir : un miroir sans fin sous une éclipse
def heron(p):
    """Le Héron de craie : immobile, puis un coup de bec comme une lance."""
    for s, q in ((-1, [(-0.14, 0.05, 1.45), (-0.17, 0.22, 0.80), (-0.16, 0.05, 0.02)]), (1, [(0.14, 0.05, 1.45), (0.22, -0.28, 0.98), (0.18, -0.02, 0.62)])): p.tube(q, [0.07, 0.05, 0.045], "ombre2", 6, 0.3); [p.pointe(V(q[2]) + V((0, 0, 0.03)), V(q[2]) + V((0.10 * j, -0.30, 0.0 if s < 0 else -0.16)), 0.035, "ombre2", 4) for j in (-1, 0, 1)]
    p.tube(courbe([(0, 1.05, 1.32), (0, 0.55, 1.56), (0, 0.05, 1.72), (0, -0.34, 1.84)], 3), [0.0, 0.16, 0.26, 0.33, 0.37, 0.38, 0.36, 0.31, 0.23, 0.15], "plume", 9, 0.0)
    p.tube(courbe([(0, -0.24, 1.86), (0, -0.56, 2.22), (0, -0.22, 2.62), (0, -0.40, 3.02), (0, -0.58, 3.10)], 3), [0.17, 0.14, 0.12, 0.11, 0.10, 0.095, 0.09, 0.09, 0.09, 0.10, 0.12, 0.13, 0.12], "plume", 8, 0.0)
    p.boule((0, -0.62, 3.12), (0.13, 0.20, 0.13), "plume", 2); p.tube([(0, -0.76, 3.11), (0, -1.45, 2.98)], [0.075, 0.0], "rouge_l2", 6, 0.0); p.tube(courbe([(0, -0.52, 3.22), (0, -0.10, 3.40), (0, 0.42, 3.24)], 3), [0.05, 0.05, 0.045, 0.04, 0.03, 0.02, 0.0], "rouge_l2", 5, 0.0)
    for s in (-1, 1):
        p.boule((s * 0.10, -0.70, 3.16), (0.035, 0.05, 0.045), "rouge_l", 1)
        for k in range(5): p.tube([(s * 0.30, -0.10 + 0.20 * k, 1.84 - 0.05 * k), (s * (0.44 + 0.02 * k), 0.25 + 0.24 * k, 1.52 - 0.12 * k), (s * 0.34, 0.60 + 0.24 * k, 1.12 - 0.12 * k)], [0.12, 0.11, 0.0], ("plume", "plume2")[k % 2], 5, 0.0, aplati=0.35)


def lotus(p, ouvert=0.8):
    """Le Lotus : une fleur posée sur l'eau ; il se referme sur celui qui passe."""
    for rang, (n, r_, l, a0, c) in enumerate(((9, 0.45, 1.15, 62, "rouge_l3"), (8, 0.36, 1.05, 40, "rouge_l2"), (6, 0.24, 0.85, 18, "rouge_l2"))):
        for k in range(n):
            with p.dans(placer(0, 0, 0.12, 0, 0, 360 / n * k + 17 * rang) @ placer(0, -r_ * 0.6, 0, a0 * ouvert, 0, 0)): feuille(p, [(-0.06, 0, 0), (-0.26, -0.06, 0.40 * l), (-0.17, -0.04, 0.80 * l), (0, 0.05, 1.08 * l), (0.17, -0.04, 0.80 * l), (0.26, -0.06, 0.40 * l), (0.06, 0, 0)], c, 0.05)
    p.boule((0, 0, 0.24), (0.22, 0.22, 0.14), "ombre", 2)
    for k in range(7): a = 2 * math.pi * k / 7; p.pointe((math.cos(a) * 0.16, math.sin(a) * 0.16, 0.28), (math.cos(a) * 0.24, math.sin(a) * 0.24, 0.62), 0.045, "couronne", 4)
    for x, y, r_ in ((-1.15, -0.35, 0.62), (0.95, -0.72, 0.52), (0.85, 0.80, 0.66)): p.tube([(x, y, 0.03), (x, y, 0.06)], [r_, r_ * 0.96], "roseau", 12, 0.0)


def reflet(x, y, rz=0.0):
    """Le Reflet : ton double, sorti de l'eau. Il refait ce que tu as fait deux secondes plus tôt."""
    h = importer_glb(CHEVALIER, CACHES_CHEVALIER, ECHELLE_CHEVALIER, "Idle"); noir = bpy.data.materials.new("reflet"); noir.use_nodes = True; b = noir.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (*lineaire(C["double"]), 1)
    for o in h:
        if o.type == "MESH":
            for s in o.material_slots: s.link = "OBJECT"; s.material = noir
        if o.parent is None: o.rotation_euler.rotate_axis("Z", math.radians(rz))
    deplacer(h, V((x, y, 0))); e = Piece("yeux", 1)
    with e.dans(placer(x, y, 0, 0, 0, rz)): [e.boule((s * 0.13, -0.46, 1.17), (0.075, 0.05, 0.035), "rouge_l", 2) for s in (-1, 1)]
    return h + [e.en_objet(C)]


def arbre_mort(p, x, y, h=7.0, graine=1, rouge=True):
    g = random.Random(graine)
    def b(q, a, l, r_, k):
        d = V((math.cos(a), g.uniform(-0.25, 0.25), math.sin(a))); m = q + d * l * 0.5 + V((g.uniform(-0.2, 0.2) * l * 0.4, 0, 0)); f = q + d * l; p.tube([q, m, f], [r_, r_ * 0.8, r_ * 0.55], "ombre", 6, 0.0)
        if k: [b(f, a + s * g.uniform(0.35, 0.75) - 0.05, l * g.uniform(0.60, 0.80), r_ * 0.55, k - 1) for s in (-1, 1)]
        elif rouge and g.random() < 0.8: [p.boule(f + V((g.uniform(-0.5, 0.5), g.uniform(-0.4, 0.4), g.uniform(-0.2, 0.3))), (0.40 * h / 7, 0.34 * h / 7, 0.20 * h / 7), ("rouge_l2", "rouge_l3")[i], 1, 0.12, facettes=True) for i in range(2)]
    b(V((x, y, -0.2)), math.pi / 2 + g.uniform(-0.2, 0.2), h * 0.36, 0.30 * h / 7, 4)


def eclipse(z=36.0, r_=17.0, y=280.0):
    n = 72; h = random.Random(5); f = []; ro = [(r_ * 1.055) for k in range(n)]
    f.append(([(math.cos(2 * math.pi * k / n) * ro[k], y - 1, z + math.sin(2 * math.pi * k / n) * ro[k]) for k in range(n)], 0))
    for k in range(26):
        a = 2 * math.pi * k / 26 + h.uniform(-0.08, 0.08); l = r_ * h.choice((1.22, 1.30, 1.45, 1.9)); w = 0.050; f.append(([(math.cos(a - w) * r_, y, z + math.sin(a - w) * r_), (math.cos(a) * l, y, z + math.sin(a) * l), (math.cos(a + w) * r_, y, z + math.sin(a + w) * r_)], 1))
    o1 = plat("couronne", f, [(1.0, 0.92, 0.84), (1.0, 0.42, 0.34)], [1.9, 1.0]); o2 = plat("disque", [([(math.cos(2 * math.pi * k / n) * r_, y - 2, z + math.sin(2 * math.pi * k / n) * r_) for k in range(n)], 0)], [(0.015, 0.0, 0.02)]); return [o1, o2]


def miroir(sol):
    """L'eau noire : un miroir sombre."""
    s = bpy.context.scene; s.cycles.glossy_bounces = 2; s.cycles.max_bounces = max(s.cycles.max_bounces, 4); m = sol.material_slots[0].material; nt = m.node_tree; nt.nodes.clear(); g = nt.nodes.new("ShaderNodeBsdfGlossy"); g.inputs["Roughness"].default_value = 0.0; g.inputs["Color"].default_value = (0.42, 0.34, 0.40, 1); e = nt.nodes.new("ShaderNodeEmission"); e.inputs["Color"].default_value = (*lineaire((0.06, 0.03, 0.07)), 1); a = nt.nodes.new("ShaderNodeAddShader"); o = nt.nodes.new("ShaderNodeOutputMaterial")
    nt.links.new(g.outputs[0], a.inputs[0]); nt.links.new(e.outputs[0], a.inputs[1]); nt.links.new(a.outputs[0], o.inputs[0])


def ronds(places):
    f = []
    for x, y, r0 in places:
        for r_, w in ((r0, 0.045), (r0 * 1.55, 0.03), (r0 * 2.2, 0.02)):
            n = 40; f += [([(x + math.cos(a) * r_, y + math.sin(a) * r_, 0.012), (x + math.cos(b) * r_, y + math.sin(b) * r_, 0.012), (x + math.cos(b) * (r_ + w), y + math.sin(b) * (r_ + w), 0.012), (x + math.cos(a) * (r_ + w), y + math.sin(a) * (r_ + w), 0.012)], 0) for a, b in [(2 * math.pi * k / n, 2 * math.pi * (k + 1) / n) for k in range(n)]]
    return plat("ronds", f, [(0.86, 0.46, 0.46)], 0.7)


def rives(d, graine=6, pres=False):
    h = random.Random(graine)
    for x, y, t, rx, ry in ((-13, 9, 1.5, 5, 12), (15, 13, 1.9, -6, -14), (-24, 26, 2.2, 0, 9), (25, 32, 2.5, 4, -8), (9.0, 24, 1.4, 0, 16)):      # des stèles qui penchent dans l'eau
        with d.dans(placer(x, y, -0.8, rx, ry, h.uniform(-20, 20)) @ Matrix.Scale(t, 4)): d.profil([(-0.62, 0), (0.62, 0), (0.62, 2.1), (0.40, 2.5), (0, 2.66), (-0.40, 2.5), (-0.62, 2.1)], -0.18, 0.18, "stele", 0.05); d.disque((0, -0.20, 1.85), 0.30, 0.04, "stele2", 14, chanfrein=0.0); d.disque((0.08, -0.23, 1.85), 0.22, 0.04, "rouge_l2", 14, chanfrein=0.0)
    for x, y, hh, g in ((-20, 17, 9.5, 2), (22, 20, 11, 5), (-34, 42, 14, 8), (38, 50, 16, 11)): arbre_mort(d, x, y, hh, g)
    for cx, cy in ((-10.5, 3.5), (11.0, 5.5), (-15, 15), (7.5, 12), (17, 6), (-7.0, 17))[: 3 if pres else 6]:
        for _ in range(13): x, y = cx + h.uniform(-1.3, 1.3), cy + h.uniform(-0.8, 0.8); a = h.uniform(-0.3, 0.3); z = h.uniform(1.2, 2.6); d.tube([(x, y, -0.1), (x + a * 0.4, y, z * 0.6), (x + a, y, z)], [0.045, 0.035, 0.0], "roseau", 4, 0.0); (h.random() < 0.4) and d.tube([(x + a * 0.55, y, z * 0.70), (x + a * 0.8, y, z * 0.88)], [0.09, 0.08], "ombre2", 6, 0.5)


def cotes_geantes(d, y=78, t=1.0):
    """Les côtes d'une bête immense, au loin dans l'eau."""
    for k in range(7):
        x = -44 + 9.5 * k + (k > 3) * 26
        d.tube(courbe([(x, y, -3), (x - 5 * t, y, 9 * t), (x + 1.0, y, 19 * t), (x + 9 * t, y, 20 * t)], 4), [1.25 - 0.09 * i for i in range(13)], "os_l2", 7, 0.0)


def lac():
    d = Piece("rives", 3); rives(d); c = Piece("cotes", 3); cotes_geantes(c); e = Piece("ennemis", 4)
    with e.dans(placer(4.6, 0.0, 0, 0, 0, -32)): heron(e)
    with e.dans(placer(1.7, 4.2, 0, 0, 0, 6)): lotus(e, 0.62)
    with e.dans(placer(-3.3, 5.0, 0, 0, 0, 24) @ Matrix.Scale(0.95, 4)): heron(e)
    y_ = Piece("yeux", 2)
    f = []
    for x, z, y in ((-150, 9, 250), (-90, 13, 250), (-40, 7, 250), (30, 10, 250), (88, 15, 250), (150, 9, 250)): f.append(([(x - 62, y, -6), (x + 62, y, -6), (x + 34, y, z * 0.5), (x + 10, y, z), (x - 8, y, z * 0.86), (x - 30, y, z * 0.45)], 0))
    fond = ciel([(-90, (0.30, 0.05, 0.10)), (0, (0.72, 0.20, 0.20)), (9, (0.56, 0.11, 0.17)), (30, (0.27, 0.05, 0.13)), (70, (0.10, 0.03, 0.09)), (230, (0.03, 0.01, 0.04))])
    vue("lac", [e.en_objet(C), d.en_objet(C), c.en_objet(C), plat("collines", f, [(0.20, 0.05, 0.11)]), *eclipse(), etoiles(90, 5, 292, (34, 120), ((1, 0.8, 0.76),), 0.6, 1.0), ronds(((-0.7, -1.9, 0.7), (-4.4, -0.4, 0.7), (4.6, 0, 0.5), (1.7, 4.2, 1.5), (-3.3, 5.0, 0.5))), fond, brume(200, (0.62, 0.16, 0.18), -4, 9, 0.8)] + heros(-0.7, -1.9) + reflet(-4.4, -0.4, 34), LAC, ICI, LA, CHAMP, TAILLE, 0.55, sol_z=0.0, apres=miroir)



# ------------------------------------------------------------------ les ennemis de près
PRES = dict(ici=(0.0, -12.4, 3.7), la=(0.0, 0.6, 1.40), champ=45, taille=(1400, 720))
CIELS = {
    "limbes": [(-90, (0.03, 0.07, 0.09)), (-8, (0.16, 0.40, 0.40)), (16, (0.42, 0.78, 0.68)), (52, (0.18, 0.42, 0.46)), (110, (0.07, 0.13, 0.22)), (230, (0.03, 0.04, 0.10))],
    "sentiers": [(-90, (0.40, 0.42, 0.56)), (0, (0.52, 0.56, 0.70)), (12, (0.34, 0.42, 0.60)), (40, (0.15, 0.20, 0.38)), (85, (0.07, 0.08, 0.20)), (230, (0.03, 0.03, 0.10))],
    "hors_monde": [(-90, (0.05, 0.05, 0.08)), (-6, (0.17, 0.18, 0.25)), (14, (0.13, 0.13, 0.20)), (45, (0.06, 0.06, 0.10)), (100, (0.02, 0.02, 0.04)), (230, (0.01, 0.01, 0.02))],
    "lac": [(-90, (0.30, 0.05, 0.10)), (0, (0.72, 0.20, 0.20)), (9, (0.56, 0.11, 0.17)), (30, (0.27, 0.05, 0.13)), (70, (0.10, 0.03, 0.09)), (230, (0.03, 0.01, 0.04))]}


def groupe(liste):
    e = Piece("groupe", 4)
    for f, x, y, z, rz, *a in liste:
        with e.dans(placer(x, y, z, 0, 0, rz)): f(e, *a)
    return e.en_objet(C)


def ennemis_limbes():
    d = Piece("sol", 3); ile(d, 0, 0, -0.06, 11.2, 9.0, "roc_l", "roc_l", 5, 30, ey=0.92); sol_des_limbes(d); a = Piece("ames", 6); h = random.Random(2); [flamme(a, h.uniform(-12, 12), h.uniform(8, 18), h.uniform(-2, 7), h.uniform(0.5, 1.0), "ame", h.uniform(-0.3, 0.3)) for _ in range(16)]
    vue("limbes_ennemis", [groupe(((armure_vide, -2.9, 0, 0.14, 14), (passeur, 0.5, 0.2, 0.14, 4), (glas, 3.2, 0, 0.14, -16))), d.en_objet(C), a.en_objet(C), ciel(CIELS["limbes"])], LIMBES, halo=0.7, sol_z=-60, **PRES)


def ennemis_sentiers():
    d = Piece("dunes", 3); dunes(d); do = d.en_objet(C); do["sans_contour"] = True; l = Piece("liens", 1); fil(l, (-3.3, -0.35, 1.42), (-1.1, 0.0, 2.55), creux=0.45); fil(l, (-1.1, 0.0, 2.55), (1.0, -0.1, 1.5), creux=0.4); fil(l, (-1.1, 0.0, 2.55), (3.15, -0.2, 2.1), creux=0.9); lo = l.en_objet(C); lo["sans_contour"] = True
    vue("sentiers_ennemis", [groupe(((modele, -3.4, 0, 0.0, 12), (fuseau, 1.0, 0.3, 0.05, -4), (potier, 3.3, 0.1, 0.0, -22))), fait("ph", -1.1, -0.1, phalene, rz=6, z=2.45, rx=34), do, lo, etoiles(), ciel(CIELS["sentiers"])], SENTIERS, halo=0.7, sol_z=-40, **PRES)


def ennemis_hors():
    d = Piece("blocs", 3); blocs(d); s_ = Piece("spirales", 2)
    with s_.dans(placer(-0.6, -1.6, 0)): s_.tube([(0, 0, 0.05), (0, 0, 0.06)], [1.0, 1.0], "neant", 28, 0.0); spirale(s_, 0.94, 3.0, 0.06, "tors", z=0.10); anneau(s_, (0, 0, 0.09), 1.03, 0.04, "tors3", "z", 30, 4)
    fan = Piece("fantomes", 4)
    for x, y in ((-4.0, 0.7), (-4.8, 1.2)):
        with fan.dans(placer(x, y, 0.05, 0, 0, 10)): absent(fan)
    fan.faces = [(i, c + "_f", q) for i, c, q in fan.faces]; C.update({c: C[c[:-2]] for c in {q[1] for q in fan.faces}}); so = s_.en_objet(C); so["sans_contour"] = True
    vue("hors_monde_ennemis", [groupe(((absent, -3.0, 0, 0.05, 10), (pli, 0.4, 1.4, 0.25, -4), (bloc, 3.2, 0, 0.05, -20, 24))), fan.en_objet(C, alpha=0.22), so, d.en_objet(C), *loin_blocs(), brume(60, (0.17, 0.18, 0.25), -14, 5, 0.75), ciel(CIELS["hors_monde"])], HORS, halo=0.8, sol_z=-60, **PRES)


def ennemis_lac():
    d = Piece("rives", 3); rives(d, pres=True)
    vue("lac_ennemis", [groupe(((lotus, 0.0, 0.2, 0, 6, 0.62), (heron, 3.1, 0.2, 0, -34))), d.en_objet(C), *eclipse(), ronds(((-3.0, 0, 0.7), (0, 0.2, 1.5), (3.1, 0.2, 0.5))), ciel(CIELS["lac"]), brume(200, (0.62, 0.16, 0.18), -4, 9, 0.8)] + reflet(-3.0, 0, 16), LAC, halo=0.5, sol_z=0.0, apres=miroir, **PRES)


# ------------------------------------------------------------------ les boss (aucun n'a une forme humaine)
BOSS = dict(ici=(0.0, -20.0, 5.6), la=(0.0, 6.0, 4.3), champ=46, taille=(1200, 800))


def couronne_sans_roi(p):
    """La Couronne sans roi : elle a perdu sa tête et en cherche une. Elle vole tes pouvoirs, un par joyau."""
    n = 40; R = 2.9
    with p.dans(placer(0, 0, 5.3, 12, -7, 0)):
        for z0, z1, r0, r1, c in ((0.0, 0.34, 1.0, 1.02, "bronze"), (0.34, 1.05, 0.98, 1.03, "fer_n2"), (1.05, 1.36, 1.05, 1.07, "bronze")):
            a = [(math.cos(2 * math.pi * k / n), math.sin(2 * math.pi * k / n)) for k in range(n)]; e = 0.22 if c == "fer_n2" else 0.30; pts = [(x * R * r0, y * R * r0, z0) for x, y in a] + [(x * R * r1, y * R * r1, z1) for x, y in a] + [(x * (R * r1 - e * 1.6), y * (R * r1 - e * 1.6), z1) for x, y in a] + [(x * (R * r0 - e * 1.6), y * (R * r0 - e * 1.6), z0) for x, y in a]
            p.ajouter(pts, [[q * n + k, q * n + (k + 1) % n, ((q + 1) % 4) * n + (k + 1) % n, ((q + 1) % 4) * n + k] for q in range(4) for k in range(n)], c)
        for k in range(8):
            a = 2 * math.pi * k / 8 + math.radians(22.5); d = V((math.cos(a), math.sin(a), 0)); h_ = 3.1 if k % 2 else 2.2; casse = k == 6
            q = [d * R * 1.04 + V((0, 0, 1.1)), d * R * 1.14 + V((0, 0, 1.1 + h_ * 0.5)), d * R * 1.08 + V((0, 0, 1.1 + h_ * (0.62 if casse else 1.0)))]; p.tube(q, [0.52, 0.34, 0.12 if casse else 0.0], "fer_n2", 5, 0.0, True)
            g = d * R * 1.10 + V((0, 0, 0.70)); u = V((-d.y, d.x, 0)); c = ("ame", "tors", "fil3", "ame2")[k % 4]
            p.ajouter([g + d * 0.26, g + V((0, 0, 0.36)), g + u * 0.27, g - V((0, 0, 0.36)), g - u * 0.27], [[0, 2, 1], [0, 3, 2], [0, 4, 3], [0, 1, 4]], c, True); [p.pointe(g + (u * s) * 0.36, g + (u * s) * 0.70 + V((0, 0, 0.0)), 0.13, "bronze", 4) for s in (-1, 1)]
    for k in range(9):      # le tourbillon d'âmes qui la porte
        q = [];
        for i in range(26): u = i / 25; a = 2 * math.pi * k / 9 + u * 4.2; r_ = 2.45 * (1 - u) ** 0.8 * (1 - 0.15 * math.sin(u * 9)) + 0.25 + 0.9 * max(0, u - 0.8) * 5 * 0.5; q.append((math.cos(a) * r_, math.sin(a) * r_, 5.3 - 5.0 * u))
        p.tube(q, [0.02 + 0.17 * math.sin(math.pi * min(i / 25 + 0.12, 1)) for i in range(26)], ("ame3", "ame", "ame3")[k % 3], 6, 0.0)
    for s in (-1, 1): p.profil([(s * 0.45, 4.55), (s * 1.45, 5.05), (s * 1.30, 4.45), (s * 0.60, 4.20)], -2.35, -2.2, "ame2", 0.0)
    with p.dans(placer(-5.0, -0.8, 3.3, 10, 26, 0)):      # une masse et un bouclier, sans main pour les tenir
        p.tube([(0, 0, -2.5), (0, 0, 1.6)], [0.14, 0.14], "fer_n3", 8, 0.0); p.boule((0, 0, 2.2), 0.80, "fer_n2", 2, facettes=True); [p.pointe(V((0, 0, 2.2)) + V(v) * 0.62, V((0, 0, 2.2)) + V(v) * 1.35, 0.26, "bronze", 5) for v in ((1, 0, 0), (-1, 0, 0), (0, 0, 1), (0, -1, 0), (0.7, -0.4, 0.6), (-0.7, -0.4, 0.6), (0.7, -0.4, -0.6), (-0.7, -0.4, -0.6))]; [p.tour([(z, 0.17), (z + 0.03, 0.22), (z + 0.16, 0.22), (z + 0.19, 0.17)], "bronze", 9) for z in (-2.4, -1.0, 1.2)]
    with p.dans(placer(5.0, -0.6, 3.2, -4, -10, -20)): p.profil([(-1.25, 1.5), (0, 1.85), (1.25, 1.5), (1.12, -0.5), (0, -2.0), (-1.12, -0.5)], -0.16, 0.12, "fer_n2", 0.10); p.profil([(-0.95, 1.22), (0, 1.48), (0.95, 1.22), (0.84, -0.4), (0, -1.55), (-0.84, -0.4)], -0.26, -0.1, "fer_n", 0.05); p.profil([(-0.12, 1.0), (0.12, 1.0), (0.20, 0.3), (0, -1.1), (-0.20, 0.3)], -0.34, -0.2, "bronze", 0.03); p.tube([(-0.6, -0.30, 0.9), (0.1, -0.30, 0.1), (-0.2, -0.30, -0.4)], [0.0, 0.06, 0.0], "ame2", 4, 0.0)
    for s, x in ((-1, -4.6), (1, 4.5)): anneaux_de_chaine(p, (s * 2.4, -0.6, 5.4), (x, -0.7, 4.3), 0.26, 0.075, "fer_n2")


def boss_limbes():
    d = Piece("ile", 3); ile(d, 0, 0, -0.06, 11.2, 9.0, "roc_l", "roc_l", 5, 30, ey=0.92); sol_des_limbes(d); p = Piece("couronne", 5)
    with p.dans(placer(0.4, 2.4, 0.1)): couronne_sans_roi(p)
    a = Piece("ames", 6); h = random.Random(4); [flamme(a, h.uniform(-22, 22), h.uniform(12, 34), h.uniform(-4, 14), h.uniform(0.6, 1.4), h.choice(("ame", "ame2")), h.uniform(-0.3, 0.3)) for _ in range(26)]
    t_ = [([(x - l, 150, -40), (x + l, 150, -40), (x + l * 0.8, 150, z * 0.62), (x, 150, z), (x - l * 0.8, 150, z * 0.62)], 0) for x, l, z in ((-72, 9, 30), (-50, 7, 42), (-30, 8, 26), (30, 7, 36), (50, 9, 30), (72, 7, 44))]
    vue("limbes_boss", [p.en_objet(C), d.en_objet(C), a.en_objet(C), plat("tours", t_, [(0.18, 0.42, 0.42)]), brume(120, (0.36, 0.70, 0.62), -10, 26, 0.9), ciel(CIELS["limbes"])] + heros(-2.6, -5.0), LIMBES, halo=0.7, sol_z=-60, **BOSS)


def fileuse(p):
    """La Grande Fileuse : une colonne de vertèbres qui sort du sable ; ses pattes tirent tous les fils de l'arène."""
    q = courbe([(5.4, 3.4, -1.6), (6.0, 3.6, 1.6), (4.2, 3.4, 4.6), (0.6, 2.8, 5.2), (-1.4, 2.0, 3.6), (-0.4, 1.0, 2.3), (1.4, 0.0, 3.0), (1.5, -1.2, 4.2)], 5); n = len(q)
    p.tube(q, [0.30] * n, "fil", 8, 0.0)
    for i in range(1, n - 1, 1):
        d = (q[i + 1] - q[i - 1]).normalized(); lat = d.cross(V((0, 0, 1))); lat = (V((0, 1, 0)) if lat.length < 0.2 else lat).normalized(); ht = lat.cross(d).normalized(); u = i / n; g = 0.62 + 0.34 * math.sin(math.pi * min(u * 1.15, 1))
        a = q[i] - d * 0.23; b = q[i] + d * 0.23; p.tube([a, a.lerp(b, 0.25), a.lerp(b, 0.75), b], [g * 0.66, g, g * 0.96, g * 0.60], ("sable3", "sable")[i % 2], 9, 0.0, True); p.pointe(q[i] + ht * g * 0.8, q[i] + ht * (g + 0.62) - d * 0.35, 0.22, "sable2", 5, True)
        if i % 2 == 0 and u < 0.92:
            for s in (-1, 1): k1 = q[i] + lat * s * g * 0.8; k2 = k1 + lat * s * 1.25 + ht * 0.35 - V((0, 0, 0.1)); k3 = k2 + lat * s * 0.75 - V((0, 0, 1.25)); p.tube(courbe([k1, k2, k3], 3), [0.17, 0.15, 0.13, 0.12, 0.09, 0.06, 0.0], "argile2", 6, 0.0)
    with p.dans(placer(1.5, -1.5, 4.55, 24, 0, 8)):      # la tête : une quenouille, une seule fente, et des peignes
        p.tour([(-0.75, 0.30), (-0.45, 0.78), (0.10, 0.98), (0.70, 0.78), (1.30, 0.40), (1.95, 0.0)], ["sable2", "sable3", "sable3", "sable3", "sable2"], 12, True); p.profil([(0, -0.55), (0.24, 0.10), (0.15, 0.80), (0, 1.25), (-0.15, 0.80), (-0.24, 0.10)], -1.06, -0.5, "trou_s", 0.0); p.boule((0, -1.02, 0.18), (0.13, 0.08, 0.36), "fil2", 3)
        for s in (-1, 1):
            for k in range(4): p.tube(courbe([(s * (0.42 + 0.10 * k), -0.55, -0.42 + 0.10 * k), (s * (0.95 + 0.24 * k), -0.95, -0.70 + 0.12 * k), (s * (0.55 + 0.30 * k), -1.35, -1.25 + 0.16 * k)], 3), [0.11, 0.11, 0.10, 0.09, 0.07, 0.04, 0.0], "argile", 5, 0.0)
            p.tube(courbe([(s * 0.35, -0.2, 1.15), (s * 1.25, 0.1, 1.9), (s * 2.1, 0.4, 1.5)], 3), [0.09, 0.08, 0.07, 0.06, 0.05, 0.03, 0.0], "argile2", 5, 0.0)


def boss_sentiers():
    d = Piece("dunes", 3); dunes(d); do = d.en_objet(C); do["sans_contour"] = True; p = Piece("fileuse", 5)
    with p.dans(placer(-0.4, 1.8, 0)): fileuse(p)
    h = random.Random(3); [p.boule((5.0 + math.cos(k * 0.7) * h.uniform(0.9, 1.6), 5.2 + math.sin(k * 0.7) * h.uniform(0.9, 1.5), 0.0), (h.uniform(0.4, 0.8), h.uniform(0.4, 0.7), h.uniform(0.2, 0.45)), "sable2", 1, 0.08, facettes=True) for k in range(9)]
    with p.dans(placer(-5.4, 0.6, 0, 0, 0, 24)): modele(p)
    with p.dans(placer(6.2, -0.8, 0, 0, 0, -28)): modele(p)
    l = Piece("liens", 1); fil(l, (0.2, -1.0, 3.2), (-5.2, 0.25, 1.44), creux=0.8); fil(l, (2.0, -1.0, 3.4), (6.0, -1.1, 1.44), creux=0.6); fil(l, (1.2, -1.2, 3.0), (-2.6, -4.7, 1.0), "fil2", creux=0.5)
    for x0, y0, x1, y1, z1 in ((-2.6, 4.2, -14, 40, 60), (0.4, 5.0, -3, 40, 60), (4.4, 5.6, 9, 40, 60), (6.6, 5.4, 22, 40, 60)): l.tube([(x0, y0, 4.2), (x1, y1, z1)], [0.03, 0.03], "fil3", 4, 0.0)
    lo = l.en_objet(C); lo["sans_contour"] = True
    vue("sentiers_boss", [p.en_objet(C), do, lo, arbre_de_lumiere(), etoiles(), ciel(CIELS["sentiers"])] + heros(-2.6, -5.0), SENTIERS, halo=0.7, sol_z=-40, **BOSS)


def regard(p):
    """Le Regard : un œil immense dans un cube ouvert ; il plie l'arène autour de lui."""
    o = V((0, 0, 4.7)); p.boule(o, 1.95, "blanc_o", 4); p.boule(o + V((0, -0.62, -0.10)), (1.18, 1.42, 1.18), "iris", 4); p.boule(o + V((0, -1.22, -0.16)), (0.56, 0.90, 0.80), "neant", 3)
    with p.dans(placer(o.x, o.y - 2.13, o.z - 0.2, -6, 0, 0)): spirale(p, 0.50, 2.2, 0.035, "tors2", n=40)
    for k in range(7): a = 2 * math.pi * k / 7 + 0.3; p.tube(courbe([o + V((math.cos(a) * 1.90, -0.75, math.sin(a) * 1.90)), o + V((math.cos(a + 0.12) * 1.62, -1.16, math.sin(a + 0.12) * 1.62)), o + V((math.cos(a - 0.05) * 1.28, -1.52, math.sin(a - 0.05) * 1.28))], 2), [0.05, 0.05, 0.045, 0.03, 0.0], "tors3", 4, 0.0)
    for k in range(4):      # les quatre coins du cube, qui s'écartent comme des paupières
        sx, sz = ((-1, -1), (1, -1), (1, 1), (-1, 1))[k]; e = 0.62 + 0.10 * k
        with p.dans(placer(o.x + sx * (1.35 + e), o.y + 0.25, o.z + sz * (1.30 + e), sz * 7, sx * sz * -9, sx * 10)):
            for bx, bz in ((0, 0), (-sx * 1.02, 0), (0, -sz * 1.02)): p.pierre((bx * 1.35, 0, bz * 1.35 - 0.66), (1.34, 2.7, 1.32), "bloc1" if (bx, bz) != (0, 0) else "bloc0", chanfrein=0.06)
    h = random.Random(6)
    for k in range(30):      # l'anneau de blocs qui tourne autour de lui
        a = 2 * math.pi * k / 30; r_ = 5.9 + h.uniform(-0.35, 0.35); s_ = h.uniform(0.35, 0.95); q = V((math.cos(a) * r_, math.sin(a) * r_ * 0.62, 4.3 + math.cos(a) * 1.3 + math.sin(a) * 2.7)); p.pierre(q, (s_ * 1.5, s_, s_), ("bloc0", "bloc1", "bloc2")[k % 3], (h.uniform(-20, 20), h.uniform(-20, 20), math.degrees(a) + 90), 0.05)
    for k in range(5): a = math.radians(-160 + 28 * k); s_ = 0.7 - 0.1 * (k % 3); p.pierre((math.cos(a) * 1.6, 0.5 + 0.2 * (k % 2), 2.0 - 0.32 * k), (s_, s_, s_ * 0.8), "bloc2", (10 * k, 14 * k, 9 * k), 0.05)


def boss_hors():
    d = Piece("blocs", 3); blocs(d); p = Piece("regard", 5)
    with p.dans(placer(0.6, 3.2, 0)): regard(p)
    s_ = Piece("spirales", 2)
    for x, y, r_ in ((-5.6, -0.6, 1.2), (5.6, -1.6, 1.2)):
        with s_.dans(placer(x, y, 0) @ Matrix.Scale(r_, 4)): s_.tube([(0, 0, 0.05), (0, 0, 0.06)], [1.0, 1.0], "neant", 28, 0.0); spirale(s_, 0.94, 3.0, 0.06, "tors", z=0.10); anneau(s_, (0, 0, 0.09), 1.03, 0.04, "tors3", "z", 30, 4)
    so = s_.en_objet(C); so["sans_contour"] = True
    vue("hors_monde_boss", [p.en_objet(C), so, d.en_objet(C), *loin_blocs(), brume(60, (0.17, 0.18, 0.25), -14, 5, 0.75), brume(108, (0.17, 0.18, 0.25), -14, 12, 0.7), ciel(CIELS["hors_monde"])] + heros(-2.6, -5.0), HORS, halo=0.8, sol_z=-60, **BOSS)


def baleine(p):
    """La Baleine d'en dessous : un squelette immense qui nage sous le miroir. Son œil est une éclipse."""
    q = courbe([(8.6, 5.6, -2.4), (7.9, 5.2, 1.4), (5.0, 4.6, 4.9), (0.8, 3.8, 6.6), (-3.0, 2.8, 6.1)], 7); n = len(q)
    for i in range(n - 1):
        d = (q[min(i + 1, n - 1)] - q[max(i - 1, 0)]).normalized(); u = i / (n - 1); g = 0.26 + 0.30 * u; lat = d.cross(V((0, 0, 1))).normalized(); ht = lat.cross(d).normalized()
        if ht.z < 0: ht = -ht
        p.tube([q[i] - d * 0.24, q[i] - d * 0.10, q[i] + d * 0.10, q[i] + d * 0.24], [g * 0.7, g, g, g * 0.7], "os_l" if i % 2 else "os_l2", 8, 0.0, True); p.pointe(q[i] + ht * g * 0.8, q[i] + ht * (g + 0.55) - d * 0.35, 0.17, "os_l2", 5, True)
        if 0.24 < u < 0.96 and i % 2 == 0:
            R = 2.5 * math.sin(math.pi * min(max((u - 0.10) / 0.98, 0), 1)) ** 0.6
            for s in (-1, 1): p.tube(courbe([q[i] + lat * s * 0.2, q[i] + lat * s * R * 0.78 - ht * R * 0.38, q[i] + lat * s * R * 0.80 - ht * R * 1.05, q[i] + lat * s * R * 0.22 - ht * R * 1.52], 3), [0.21, 0.20, 0.19, 0.18, 0.165, 0.15, 0.13, 0.10, 0.06, 0.0], "os_l", 7, 0.0)
    c = q[int(n * 0.66)] + V((0.2, 0, -1.75)); p.boule(c, (0.85, 0.75, 0.90), "rouge_l", 3); [p.tube(courbe([c, c + V((math.cos(a) * 0.9, 0.1, math.sin(a) * 0.9)), c + V((math.cos(a + 0.4) * 1.7, 0.1, math.sin(a + 0.4) * 1.5))], 3), [0.12, 0.11, 0.09, 0.07, 0.05, 0.03, 0.0], "rouge_l2", 5, 0.0) for a in (0.3, 1.5, 2.6, 3.9, 5.1)]
    t0 = q[-1]
    with p.dans(placer(t0.x - 0.4, t0.y - 0.2, t0.z - 0.10, 0, -24, 10)):      # le crâne regarde -x
        p.tube([(1.2, 0, 0.0), (0.3, 0, 0.35), (-0.9, 0, 0.30), (-2.6, 0, 0.0), (-4.6, 0, -0.55), (-5.6, 0, -1.0)], [0.75, 1.45, 1.38, 0.95, 0.50, 0.10], "os_l", 10, 0.0, True)
        for s in (-1, 1):
            p.tube(courbe([(0.5, s * 1.05, -0.8), (-1.0, s * 1.45, -1.75), (-3.2, s * 1.05, -2.35), (-5.2, s * 0.15, -2.5)], 4), [0.34, 0.36, 0.35, 0.33, 0.31, 0.29, 0.27, 0.25, 0.23, 0.21, 0.18, 0.15, 0.12], "os_l", 7, 0.0, True)
            for k in range(9): x = -1.2 - 0.42 * k; p.pointe((x, s * (0.95 - 0.09 * k), -0.35 - 0.06 * k), (x + 0.12, s * (0.95 - 0.09 * k), -1.05 - 0.05 * k), 0.10, "plume2", 4)
        p.disque((-0.35, -1.40, 0.10), 0.62, 0.10, "couronne2", 24, chanfrein=0.0); p.disque((-0.35, -1.47, 0.10), 0.50, 0.10, "neant", 24, chanfrein=0.0); [p.pointe((-0.35 + math.cos(a) * 0.60, -1.43, 0.10 + math.sin(a) * 0.60), (-0.35 + math.cos(a) * 0.92, -1.40, 0.10 + math.sin(a) * 0.92), 0.06, "rouge_l", 3) for a in [2 * math.pi * k / 12 for k in range(12)]]
    for s, b in ((-1, V((-0.6, 1.4, 4.4))), (1, V((0.6, 5.6, 4.6)))):      # les nageoires : de longues mains d'os
        for k in range(5): p.tube(courbe([b, b + V((0.8 + 0.35 * k, s * 1.5, -0.6 - 0.10 * k)), b + V((0.4 + 1.0 * k, s * 2.8, -2.4 + 0.35 * k))], 3), [0.20, 0.18, 0.16, 0.14, 0.11, 0.07, 0.0], "os_l", 6, 0.0)


def boss_lac():
    d = Piece("rives", 3); rives(d); p = Piece("baleine", 5)
    with p.dans(placer(0.4, 3.2, 0)): baleine(p)
    h = random.Random(8)
    for k in range(26): a = 2 * math.pi * k / 13; r_ = h.uniform(1.3, 2.6); b = V((9.0 + math.cos(a) * r_, 8.4 + math.sin(a) * r_, 0.0)); p.pointe(b, b + V((math.cos(a) * h.uniform(0.3, 1.4), math.sin(a) * 0.5, h.uniform(0.8, 3.0))), h.uniform(0.14, 0.30), "rouge_l3", 4)      # l'eau qui jaillit
    vue("lac_boss", [p.en_objet(C), d.en_objet(C), *eclipse(40, 15), etoiles(90, 5, 292, (34, 120), ((1, 0.8, 0.76),), 0.6, 1.0), ronds(((-2.6, -5.0, 0.7), (9.0, 8.4, 3.0), (-6.4, 2.4, 1.6))), brume(200, (0.62, 0.16, 0.18), -4, 9, 0.8), ciel(CIELS["lac"])] + heros(-2.6, -5.0), LAC, ici=(0, -20, 4.2), la=(0, 6, 3.7), champ=48, taille=(1200, 800), halo=0.5, sol_z=0.0, apres=miroir)



# ------------------------------------------------------------------ le sol, vu du téléphone : c'est lui qui fait l'ambiance pendant le jeu
def lumiere_au_sol(nom, faces, teintes, force=1.0):
    """Des formes qui ajoutent leur couleur à ce qu'il y a dessous (un reflet dans l'eau, une lueur au fond du vide)."""
    o = plat(nom, faces, teintes, force)
    for m in o.data.materials: nt = m.node_tree; e = next(n for n in nt.nodes if n.type == "EMISSION"); s = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL"); a = nt.nodes.new("ShaderNodeAddShader"); tr = nt.nodes.new("ShaderNodeBsdfTransparent"); nt.links.new(e.outputs[0], a.inputs[0]); nt.links.new(tr.outputs[0], a.inputs[1]); nt.links.new(a.outputs[0], s.inputs[0])
    return o


def rond_plat(x, y, z, r_, n=48, g=None, b=0.0): return [(x + math.cos(2 * math.pi * k / n) * r_ * (1 + (g.uniform(-b, b) if g else 0)), y + math.sin(2 * math.pi * k / n) * r_ * (1 + (g.uniform(-b, b) if g else 0)), z) for k in range(n)]


def trait_plat(q, w0, w1, z):
    q = [V(p) for p in q]; n = len(q); a, b = [], []
    for i, p in enumerate(q): d = q[min(i + 1, n - 1)] - q[max(i - 1, 0)]; d = V((d.x, d.y, 0)).normalized(); o = V((-d.y, d.x, 0)) * (w0 + (w1 - w0) * i / (n - 1)); a.append((p.x + o.x, p.y + o.y, z)); b.append((p.x - o.x, p.y - o.y, z))
    return [[a[i], a[i + 1], b[i + 1], b[i]] for i in range(n - 1)]


def sol_limbes():
    h = random.Random(12); f = []      # le vide sous l'île : des nuages d'âmes, des îles plus bas
    for k in range(34): x, y = h.uniform(-20, 20), h.uniform(-16, 24); r_ = h.uniform(2.5, 7); f += [(rond_plat(x, y, -24 + 0.05 * k, r_ * q, 26, h, 0.16), 0) for q in (1.0, 0.66, 0.36)]
    d = Piece("bas", 3); [ile(d, x, y, z, r_, 3.5, "dalle_l2", "roc_l", k + 20) for k, (x, y, z, r_) in enumerate(((-9.6, -5.6, -7, 2.2), (10.4, -4.4, -9, 2.6), (-11.5, 7.5, -10, 3.0), (10.0, 9.0, -6, 2.2), (0.5, -11.5, -8, 2.4)))]
    anneaux_de_chaine(d, (-6.4, -4.2, 0.2), (-13, -13, -12), 0.42, 0.12); anneaux_de_chaine(d, (6.6, 3.6, 0.2), (14, 3, -8), 0.42, 0.12)
    a = Piece("ames2", 2); [flamme(a, h.uniform(-10, 10), h.uniform(-9, 10), h.uniform(-9, -3), h.uniform(0.7, 1.2), "ame", h.uniform(-0.3, 0.3)) for _ in range(16)]
    return [lumiere_au_sol("nuages", f, [(0.16, 0.40, 0.37)], 0.55), d.en_objet(C), a.en_objet(C)]


def sol_sentiers():
    h = random.Random(4); p = Piece("rides", 2); f = []
    for k in range(120):      # les rides du sable
        x, y = h.uniform(-9.5, 9.5), h.uniform(-9.5, 11); l = h.uniform(0.7, 1.9); q = [(x + (u - 0.5) * 2 * l, y + 0.18 * math.sin(u * 5 + x) + (u - 0.5) * 0.5, 0) for u in [i / 8 for i in range(9)]]; w = h.uniform(0.03, 0.075)
        a = [(v[0], v[1] + w * math.sin(math.pi * i / 8), hauteur_dune(v[0], v[1]) + 0.012) for i, v in enumerate(q)]; b = [(v[0], v[1] - w * math.sin(math.pi * i / 8), hauteur_dune(v[0], v[1]) + 0.012) for i, v in enumerate(q)]; p.ajouter(a + b[1:-1], [[0, 9, 1]] + [[i, 8 + i, 9 + i, i + 1] for i in range(1, 7)] + [[7, 15, 8]], "sable2" if k % 3 else "sable3", True)
    for i in range(9): y = -4.3 - 0.52 * i; x = -0.6 - 0.10 * i + (0.17 if i % 2 else -0.17); p.ajouter([(x + math.cos(a) * 0.10, y + math.sin(a) * 0.17, 0.05) for a in [k * 0.785 for k in range(8)]], [list(range(8))], "sable4", True)      # ses traces
    for x0, a0, s_ in ((-7.5, 0.4, 1), (-2.4, 1.4, -1), (3.2, 2.3, 1), (8.0, 0.2, -1)):      # les chemins de lumière, qui remontent vers l'Arbre
        q = [(x0 * (1 - 0.07 * k) + s_ * 0.55 * math.sin(k * 0.9 + a0), -10 + 1.5 * k, 0) for k in range(17)]; q = courbe(q, 3)
        for w, c in ((0.20, 1), (0.05, 0)): f += [([(v[0], v[1], hauteur_dune(v[0], v[1]) + 0.05 + 0.02 * (1 - c)) for v in s], c) for s in trait_plat(q, w, w, 0)]
    g = Piece("statues", 3)
    for x, y, rz, rx, ry, s_ in ((-6.4, 7.4, 20, 10, 18, 2.4), (6.6, -5.6, -150, -14, 24, 1.9)):
        with g.dans(placer(x, y, -s_ * 1.02, rx, ry, rz) @ Matrix.Scale(s_, 4)): modele(g, False)
    o = p.en_objet(C); o["sans_contour"] = True; return [o, g.en_objet(C), lumiere_au_sol("chemins2", f, [(0.72, 0.94, 1.0), (0.20, 0.36, 0.62)], [1.6, 0.5])]


def sol_hors():
    h = random.Random(6); p = Piece("dessous", 3); f = []      # le vide entre les blocs : d'autres blocs, et la spirale tout au fond
    for _ in range(70): x, y = h.uniform(-14, 14), h.uniform(-14, 16); s_ = h.uniform(1.6, 3.4); z = h.uniform(-30, -11); p.pierre((x, y, z), (s_, s_, s_), "bloc3" if z > -17 else "bloc4", (h.uniform(-14, 14), h.uniform(-14, 14), h.uniform(0, 90)), 0.0)
    for bras in range(4): q = [(0.5 + math.cos(a) * r_, -2.0 + math.sin(a) * r_, 0) for a, r_ in [(bras * math.pi / 2 + 0.16 * k, 0.8 + 0.34 * k) for k in range(46)]]; f += [(s, 0 if k < 16 else 1) for k, s in enumerate(trait_plat(q, 0.7, 0.25, -33))]
    o = p.en_objet(C); o["sans_contour"] = True; return [o, lumiere_au_sol("fond", f, [(1.0, 0.52, 0.22), (0.80, 0.22, 0.12)], [1.5, 0.9])]


def sol_lac():
    f = [(rond_plat(1.0, 3.5, 0.004 + 0.0003 * k, 15 - 1.25 * k), 0) for k in range(11)]; w = []      # le ciel rouge dans l'eau
    ex, ey, er = 3.1, -2.3, 1.75; w += [(s, 2) for s in trait_plat(rond_plat(ex, ey, 0, er, 60) + [rond_plat(ex, ey, 0, er, 60)[0]], 0.06, 0.06, 0.014)]
    for k in range(20): a = 2 * math.pi * k / 20; l = er * (1.55 if k % 5 == 0 else 1.28 if k % 2 else 1.18); w.append(([(ex + math.cos(a - 0.06) * er * 1.06, ey + math.sin(a - 0.06) * er * 1.06, 0.013), (ex + math.cos(a) * l, ey + math.sin(a) * l, 0.013), (ex + math.cos(a + 0.06) * er * 1.06, ey + math.sin(a + 0.06) * er * 1.06, 0.013)], 1))
    noir = plat("noir", [(rond_plat(ex, ey, 0.012, er, 60), 0)], [(0.03, 0.0, 0.03)])
    dos = courbe([(-8.5, 9.5, 0), (-5.6, 5.0, 0), (-3.2, 0.6, 0), (-3.4, -4.0, 0), (-6.0, -8.0, 0)], 8); n = len(dos)      # la Baleine, qui passe dessous
    w += [(s, 0) for s in trait_plat(dos, 0.26, 0.16, 0.010)]
    for i in range(4, n - 3, 2):
        d = (dos[i + 1] - dos[i - 1]).normalized(); lat = V((-d.y, d.x, 0)); R = 2.5 * math.sin(math.pi * (i - 2) / (n + 2)) ** 0.7
        for s in (-1, 1): w += [(q, 0) for q in trait_plat(courbe([dos[i] + lat * s * 0.3, dos[i] + lat * s * R * 0.7 - d * 0.15, dos[i] + lat * s * R + d * 0.75], 3), 0.13, 0.02, 0.010)]
    t0 = dos[0]; d = (dos[0] - dos[2]).normalized(); lat = V((-d.y, d.x, 0)); w.append(([tuple(t0 + lat * a * 1.0 + d * b + V((0, 0, 0.010))) for a, b in ((-0.4, -0.2), (-1.05, 0.7), (-0.7, 2.2), (0, 4.2), (0.7, 2.2), (1.05, 0.7), (0.4, -0.2))], 0))
    p = Piece("bords", 3); h = random.Random(3)
    for cx, cy in ((-6.6, -4.2), (6.8, 1.6), (6.2, -7.4)):
        for _ in range(9): x, y = cx + h.uniform(-0.8, 0.8), cy + h.uniform(-0.7, 0.7); a = h.uniform(-0.3, 0.3); z = h.uniform(0.9, 1.8); p.tube([(x, y, -0.1), (x + a * 0.4, y, z * 0.6), (x + a, y, z)], [0.055, 0.04, 0.0], "ombre2", 4, 0.0)
        for k in range(3): x, y, r_ = cx + h.uniform(-1.6, 1.6), cy + h.uniform(-1.4, 1.4), h.uniform(0.35, 0.65); p.tube([(x, y, 0.02), (x, y, 0.05)], [r_, r_ * 0.96], "rouge_l3" if k == 1 else "ombre2", 11, 0.0)
    with p.dans(placer(-5.6, 3.8, -0.5, 8, 16, 22) @ Matrix.Scale(1.15, 4)): p.profil([(-0.62, 0), (0.62, 0), (0.62, 2.1), (0.40, 2.5), (0, 2.66), (-0.40, 2.5), (-0.62, 2.1)], -0.18, 0.18, "stele", 0.05); p.disque((0, -0.20, 1.85), 0.30, 0.04, "rouge_l2", 14, chanfrein=0.0)
    return [noir, lumiere_au_sol("ciel_eau", f, [(0.15, 0.035, 0.055)], 0.42), lumiere_au_sol("dessous", w, [(0.30, 0.10, 0.14), (0.86, 0.34, 0.28), (1.0, 0.86, 0.78)], [1.0, 0.8, 1.7]), p.en_objet(C)]


SOLS = {"limbes": sol_limbes, "sentiers": sol_sentiers, "hors_monde": sol_hors, "lac": sol_lac}
SCENES = ("limbes", "sentiers", "hors_monde", "lac", "ennemis_limbes", "ennemis_sentiers", "ennemis_hors", "ennemis_lac", "boss_limbes", "boss_sentiers", "boss_hors", "boss_lac", "tel_limbes", "tel_sentiers", "tel_hors_monde", "tel_lac")
if __name__ == "__main__":
    (D / "rendus").mkdir(exist_ok=True)
    for nom in sys.argv[1:]: _scene_neuve(); TEL[0] = nom.startswith("tel_"); globals()[nom.removeprefix("tel_")]()
