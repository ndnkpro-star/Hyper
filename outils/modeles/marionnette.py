# marionnette.py
# Transforme un CROQUIS (une fonction de docs/croquis qui remplit une Piece de l'atelier 3D) en modèle animé pour le jeu, « comme une
# marionnette » (étape 511) : chaque morceau du croquis appartient à une PARTIE rigide (tête, bras, jambe...), chaque partie a un os, et les
# animations font tourner et glisser ces os. Le fichier a la même forme que ceux de l'atelier (squelette, Repos, Marche, Touche, Mort...) :
# quand l'atelier livrera le vrai modèle, il suffira de changer les fichiers.
#   regle(rang) -> la partie du morceau n° rang du croquis (None : pas dans le modèle)
#   parties = {nom : (partie qui la porte, pivot)}     pivot dans les axes du croquis (x : sa gauche, -y : devant, z : haut)
#   animations = {nom : (durée, image(t) -> {partie : (rx, ry, rz, dx, dy, dz)})}   t de 0 à 1 ; degrés et mètres ; rx > 0 : penche en avant
# Écrit <nom>.glb et sa palette (une image par camp), et leurs .import s'ils n'existent pas encore.
import json, math, random, struct, sys
from pathlib import Path

JEU = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(JEU / "docs" / "croquis"))

import echiquier_arene as ea                      # noqa: E402
from echiquier_arene import Matrix, Piece, V      # noqa: E402
from PIL import Image                             # noqa: E402

IMAGES_PAR_SECONDE = 15
CASES = 8          # la palette : 8 × 8 cases de 16 pixels


class Croquis(Piece):
    """Une Piece qui retient, dans le nom de la couleur, la partie de chaque morceau : « bras_d|fer »."""
    def __init__(self, nom, regle, graine=3):
        super().__init__(nom, graine); self.regle, self.rang = regle, 0

    def ajouter(self, points, faces, couleurs, facettes=False):
        partie = self.regle(self.rang); self.rang += 1
        if partie is None: return
        couleurs = partie + "|" + couleurs if isinstance(couleurs, str) else [partie + "|" + c for c in couleurs]
        super().ajouter(points, faces, couleurs, facettes)


# ------------------------------------------------------------------ les animations
def cles(*etapes):
    """Des poses clés : (moment, {partie : (rx, ry, rz, dx, dy, dz)}), adoucies de l'une à l'autre. Une partie absente revient au repos."""
    noms = {n for _, p in etapes for n in p}
    def image(t):
        a, b = etapes[0], etapes[-1]
        for q, r in zip(etapes, etapes[1:]):
            if q[0] <= t <= r[0]: a, b = q, r; break
        k = 0.0 if b[0] <= a[0] else min(1.0, max(0.0, (t - a[0]) / (b[0] - a[0]))); k = k * k * (3 - 2 * k)
        return {n: tuple(x + (y - x) * k for x, y in zip(complet(a[1].get(n, ())), complet(b[1].get(n, ())))) for n in noms}
    return image


def complet(p): return tuple(p) + (0.0,) * (6 - len(p))


def avec(*images):
    """Plusieurs mouvements à la fois : on additionne."""
    def image(t):
        r = {}
        for f in images:
            for n, p in f(t).items(): r[n] = tuple(a + b for a, b in zip(r.get(n, (0,) * 6), complet(p)))
        return r
    return image


def onde(t, tours=1, decale=0.0): return math.sin(2 * math.pi * (t * tours + decale))


def quaternion(rx, ry, rz):
    """Rotation (degrés, autour de x, puis y, puis z du croquis) -> quaternion glTF (x, y, z, w), y en haut."""
    q = (Matrix.Rotation(math.radians(rz), 3, "Z") @ Matrix.Rotation(math.radians(ry), 3, "Y") @ Matrix.Rotation(math.radians(rx), 3, "X")).to_quaternion()
    return (q.x, q.z, -q.y, q.w)


def axes(p): return (p[0], p[2], -p[1])


# ------------------------------------------------------------------ le fichier .glb
class Fichier:
    def __init__(self): self.octets = bytearray(); self.vues, self.acces = [], []

    def ranger(self, valeurs, forme, genre, bornes=False, cible=None):
        plat = [x for v in valeurs for x in (v if isinstance(v, (tuple, list)) else (v,))]; code = {5126: "f", 5123: "H", 5121: "B", 5125: "I"}[genre]
        while len(self.octets) % 4: self.octets.append(0)
        debut = len(self.octets); self.octets += struct.pack("<%d%s" % (len(plat), code), *plat)
        vue = {"buffer": 0, "byteOffset": debut, "byteLength": len(self.octets) - debut}
        if cible: vue["target"] = cible
        self.vues.append(vue); a = {"bufferView": len(self.vues) - 1, "componentType": genre, "count": len(valeurs), "type": forme}
        if bornes: a["min"] = [min(v[i] if isinstance(v, (tuple, list)) else v for v in valeurs) for i in range(len(valeurs[0]) if isinstance(valeurs[0], (tuple, list)) else 1)]; a["max"] = [max(v[i] if isinstance(v, (tuple, list)) else v for v in valeurs) for i in range(len(valeurs[0]) if isinstance(valeurs[0], (tuple, list)) else 1)]
        self.acces.append(a); return len(self.acces) - 1

    def ecrire(self, chemin, js):
        while len(self.octets) % 4: self.octets.append(0)
        js = {"asset": {"version": "2.0", "generator": "marionnette.py"}, **js, "accessors": self.acces, "bufferViews": self.vues, "buffers": [{"byteLength": len(self.octets)}]}
        t = json.dumps(js, separators=(",", ":"), ensure_ascii=False).encode(); t += b" " * (-len(t) % 4)
        chemin.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(t) + len(self.octets)) + struct.pack("<II", len(t), 0x4E4F534A) + t + struct.pack("<II", len(self.octets), 0x004E4942) + self.octets)


def _points(fichier, morceaux, couleurs, os_, brille):
    """Les sommets de ces morceaux (partie -> Piece), en une forme : {matériau : (attributs, indices)}."""
    formes = {}
    for partie, p in morceaux.items():
        if not p.faces: continue
        m = p._maillage(partie); normales = [tuple(n.vector) for n in m.corner_normals]
        for face, (_, couleur, _) in zip(m.polygons, p.faces):
            lueur = couleur in brille; pos, nor, uv, jo, ind, deja = formes.setdefault("lueur" if lueur else "corps", ([], [], [], [], [], {}))
            c = couleurs[couleur]; u = ((c % CASES + 0.5) / CASES, (c // CASES + 0.5) / CASES); coins = []
            for b in face.loop_indices:
                s = m.vertices[m.loops[b].vertex_index].co; cle = (tuple(round(x, 5) for x in s), tuple(round(x, 3) for x in normales[b]), c, partie)
                if cle not in deja: deja[cle] = len(pos); pos.append(axes(s)); nor.append(axes(normales[b])); uv.append(u); jo.append((os_[partie], 0, 0, 0))
                coins.append(deja[cle])
            for i in range(1, len(coins) - 1): ind += [coins[0], coins[i], coins[i + 1]]
    sortie = []
    for mat, (pos, nor, uv, jo, ind, _) in formes.items():
        attributs = {"POSITION": fichier.ranger(pos, "VEC3", 5126, True, 34962), "NORMAL": fichier.ranger(nor, "VEC3", 5126, False, 34962), "TEXCOORD_0": fichier.ranger(uv, "VEC2", 5126, False, 34962)}
        if jo[0][0] >= 0: attributs["JOINTS_0"] = fichier.ranger(jo, "VEC4", 5121, False, 34962); attributs["WEIGHTS_0"] = fichier.ranger([(1.0, 0.0, 0.0, 0.0)] * len(pos), "VEC4", 5126, False, 34962)
        sortie.append((mat, {"attributes": attributs, "indices": fichier.ranger(ind, "SCALAR", 5123, True, 34963)}, len(ind) // 3))
    return sortie


def _couper_en_parties(p):
    morceaux = {}
    for indices, couleur, facettes in p.faces:
        partie, c = couleur.split("|"); q = morceaux.setdefault(partie, Piece(partie))
        if not hasattr(q, "numero"): q.numero = {}
        for i in indices:
            if i not in q.numero: q.numero[i] = len(q.sommets); q.sommets.append(p.sommets[i].copy())
        q.faces.append(([q.numero[i] for i in indices], c, facettes))
    return morceaux


def palettes(noms, camps, brille, dossier, nom):
    """Une image par camp. noms : les paires « couleur du 1er camp/couleur du 2e »."""
    images = []
    for k, camp in enumerate(camps):
        im = Image.new("RGB", (CASES * 16, CASES * 16), (128, 128, 128))
        for i, n in enumerate(noms):
            rvb = tuple(round(255 * min(1.0, x)) for x in ea.er.C[n.split("/")[k]][:3]); im.paste(rvb, (i % CASES * 16, i // CASES * 16, i % CASES * 16 + 16, i // CASES * 16 + 16))
        chemin = dossier / (nom + ("_" + camp if camp else "") + "_texture.png"); im.save(chemin); images.append(chemin)
    return images


def _materiaux(nom, image, lueur):
    base = {"name": nom, "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0}, "doubleSided": True}
    m = [base]
    if lueur: m.append({"name": nom + "_lueur", "pbrMetallicRoughness": {"baseColorFactor": [*lueur, 1.0], "metallicFactor": 0}, "emissiveFactor": list(lueur)})
    return {"materials": m, "images": [{"name": nom + "_palette", "uri": image.name}], "textures": [{"sampler": 0, "source": 0}], "samplers": [{"magFilter": 9728, "minFilter": 9728}]}


LUEUR = (1.0, 0.72, 0.26)      # l'or pâle des lumières de l'Échiquier (couleur linéaire)


def marionnette(nom, dessiner, regle, parties, animations, camps=("",), a_part=(), lueur=(), echelle=1.0, tourne=0.0, dossier=None, morts=()):
    """dessiner(piece, numero_du_camp). camps : le nom de chaque camp (deux images). a_part : les parties qui sont un objet à part, que le
    jeu cache. lueur : les couleurs qui brillent. tourne : pour un croquis qui regarde vers +x : -90."""
    dossier = dossier or JEU / "modeles" / "creatures"; repere = Matrix.Scale(echelle, 4) @ Matrix.Rotation(math.radians(tourne), 4, "Z"); dessins = []
    for k in range(len(camps)):
        p = Croquis(nom, regle)
        with p.dans(repere): dessiner(p, k)
        partie = ""
        for i, (coins, c, lisse) in enumerate(p.faces):      # une face posée à la main par le croquis : la partie de la précédente
            if "|" in c: partie = c.split("|")[0]
            else: p.faces[i] = (coins, partie + "|" + c, lisse)
        dessins.append(p)
    p = dessins[0]
    if len(dessins) > 1:      # la même forme pour les deux camps : seule la couleur change
        assert len(p.faces) == len(dessins[1].faces), nom
        p.faces = [(i, c + "/" + d.split("|")[1], f) for (i, c, f), (_, d, _) in zip(p.faces, dessins[1].faces)]
    avant = p.triangles(); morceaux = _couper_en_parties(p)
    for q in morceaux.values(): q.alleger(sol=False)
    noms = sorted({c for q in morceaux.values() for _, c, _ in q.faces}); assert len(noms) <= CASES * CASES, len(noms)
    brille = {n for n in noms if all(c in lueur for c in n.split("/"))}; images = palettes(noms, camps, brille, dossier, nom)
    f = Fichier(); numeros = {n: i for i, n in enumerate(parties)}; pivots = {n: repere @ V(q) for n, (_, q) in parties.items()}
    # les objets : le corps (toutes les parties), et ceux qui sont à part
    objets = [("Corps", {n: q for n, q in morceaux.items() if n not in a_part})] + [(n, {n: morceaux[n]}) for n in a_part]
    index = {n: i for i, n in enumerate(noms)}; meshes, total = [], 0
    for n, contenu in objets:
        prims = _points(f, contenu, index, numeros, brille); total += sum(q[2] for q in prims)
        meshes.append({"name": n, "primitives": [{**q, "material": 1 if mat == "lueur" else 0} for mat, q, _ in prims]})
    noeuds = [{"name": "os_" + n, "translation": list(axes(pivots[n] - (pivots[porte] if porte else V((0, 0, 0)))))} for n, (porte, _) in parties.items()]
    for n, (porte, _) in parties.items():
        if porte: noeuds[numeros[porte]].setdefault("children", []).append(numeros[n])
    racines = [numeros[n] for n, (porte, _) in parties.items() if not porte]
    for i, (n, _) in enumerate(objets): noeuds.append({"name": n, "mesh": i, "skin": 0})
    noeuds.append({"name": "Squelette", "children": racines + list(range(len(parties), len(parties) + len(objets)))})
    inverses = [(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, *(-x for x in axes(pivots[n])), 1) for n in parties]
    peau = {"joints": list(range(len(parties))), "inverseBindMatrices": f.ranger(inverses, "MAT4", 5126), "skeleton": racines[0]}
    anims = []
    for a, (duree, image) in animations.items():
        n = max(2, round(duree * IMAGES_PAR_SECONDE) + 1); temps = [duree * i / (n - 1) for i in range(n)]; poses = [image(i / (n - 1)) for i in range(n)]
        entree = f.ranger(temps, "SCALAR", 5126, True); canaux, lecteurs = [], []
        for partie in parties:
            q = [complet(p.get(partie, ())) for p in poses]
            if max(abs(x) for v in q for x in v) < 0.05: q = [(0.3, 0, 0, 0.001, 0, 0)] * n      # (jamais tout à fait au repos : Godot oublierait cette partie)
            base = V(noeuds[numeros[partie]]["translation"]); rot = [quaternion(*v[:3]) for v in q]
            for i in range(1, n):      # toujours par le plus court chemin
                if sum(x * y for x, y in zip(rot[i], rot[i - 1])) < 0: rot[i] = tuple(-x for x in rot[i])
            for chemin, valeurs, forme in (("rotation", rot, "VEC4"), ("translation", [tuple(base + V(axes([x * echelle for x in v[3:]]))) for v in q], "VEC3")):
                lecteurs.append({"input": entree, "output": f.ranger(valeurs, forme, 5126), "interpolation": "LINEAR"}); canaux.append({"sampler": len(lecteurs) - 1, "target": {"node": numeros[partie], "path": chemin}})
        anims.append({"name": a, "channels": canaux, "samplers": lecteurs})
    chemin = dossier / (nom + ".glb")
    f.ecrire(chemin, {"scene": 0, "scenes": [{"name": nom, "nodes": [len(noeuds) - 1]}], "nodes": noeuds, "meshes": meshes, "skins": [peau], "animations": anims, **_materiaux(nom, images[0], LUEUR if brille else None)})
    s = [axes(v) for q in morceaux.values() for v in q.sommets]; taille = [max(v[i] for v in s) - min(v[i] for v in s) for i in range(3)]
    print("%-16s %4d triangles (croquis %d), %2d parties, %2d animations, %.2f × %.2f × %.2f m, %d Ko" % (nom, total, avant, len(parties), len(anims), *taille, chemin.stat().st_size // 1024))
    for q in (chemin, *images): importer(q)


def petites_choses(nom, choses, dossier, lueur=()):
    """Un fichier de plusieurs objets sans squelette (un par nom, à la racine)."""
    f = Fichier(); pieces = {}
    for n, dessiner in choses.items(): p = Croquis(n, lambda _: "x"); dessiner(p); pieces[n] = _couper_en_parties(p)
    noms = sorted({c for q in pieces.values() for r in q.values() for _, c, _ in r.faces}); brille = {n for n in noms if n in lueur}; images = palettes(noms, ("",), brille, dossier, nom); index = {n: i for i, n in enumerate(noms)}
    meshes = [{"name": n, "primitives": [{**q, "material": 1 if mat == "lueur" else 0} for mat, q, _ in _points(f, m, index, {"x": -1}, brille)]} for n, m in pieces.items()]
    chemin = dossier / (nom + ".glb"); f.ecrire(chemin, {"scene": 0, "scenes": [{"name": nom, "nodes": list(range(len(meshes)))}], "nodes": [{"name": m["name"], "mesh": i} for i, m in enumerate(meshes)], "meshes": meshes, **_materiaux(nom, images[0], LUEUR if brille else None)})
    print("%-16s %s, %d Ko" % (nom, ", ".join(pieces), chemin.stat().st_size // 1024))
    for q in (chemin, *images): importer(q)


# ------------------------------------------------------------------ les fichiers .import (pour que l'éditeur Godot n'en crée pas d'autres)
def importer(chemin):
    """Le .import d'un nouveau fichier, copié de celui d'un modèle déjà livré (même réglages, un autre identifiant)."""
    import hashlib, re
    cible = Path(str(chemin) + ".import")
    if cible.exists() or JEU not in chemin.parents: return
    modele = JEU / "modeles" / "creatures" / ("planetaire.glb.import" if chemin.suffix == ".glb" else "planetaire_texture.png.import"); t = modele.read_text(); res = "res://" + str(chemin.relative_to(JEU)); ancien = re.search(r'source_file="([^"]+)"', t).group(1)
    ext = ".scn" if chemin.suffix == ".glb" else ".ctex"
    t = re.sub(r"res://\.godot/imported/[^\"]+", "res://.godot/imported/%s-%s%s" % (chemin.name, hashlib.md5(res.encode()).hexdigest(), ext), t).replace(ancien, res)
    lettres = "abcdefghijklmnopqrstuvwxy012345678"; n = random.SystemRandom().getrandbits(63); u = ""
    while n: u = lettres[n % 34] + u; n //= 34
    cible.write_text(re.sub(r'uid="uid://\w+"', 'uid="uid://%s"' % u, t))
