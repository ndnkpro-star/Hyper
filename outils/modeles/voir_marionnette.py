# voir_marionnette.py
# Une planche des animations d'un modèle fait par marionnette.py, en quelques secondes et sans Blender : une ligne par animation, sept
# moments de gauche à droite. Dessin très simple (triangles triés du plus loin au plus proche).
#   python3 outils/modeles/voir_marionnette.py modeles/creatures/pion_gladiateur.glb planche.jpg [texture.png]
import json, struct, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

fichier, sortie = Path(sys.argv[1]), sys.argv[2]
d = fichier.read_bytes(); n = struct.unpack("<I", d[12:16])[0]; js = json.loads(d[20:20 + n]); octets = d[28 + n:]
TYPES = {5126: "<f4", 5123: "<u2", 5121: "u1"}; TAILLE = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
def lire(i):
    a = js["accessors"][i]; v = js["bufferViews"][a["bufferView"]]; k = TAILLE[a["type"]]
    return np.frombuffer(octets, TYPES[a["componentType"]], a["count"] * k, v["byteOffset"]).reshape(-1, k).astype(float)
image = np.asarray(Image.open(sys.argv[3] if len(sys.argv) > 3 else fichier.parent / js["images"][0]["uri"]).convert("RGB")).astype(float)
os_ = js["skins"][0]["joints"]; pere = {f: i for i, q in enumerate(js["nodes"]) for f in q.get("children", [])}
pos, tri, col, qui = [], [], [], []
for q in js["nodes"]:
    if "mesh" not in q: continue
    for p in js["meshes"][q["mesh"]]["primitives"]:
        a = p["attributes"]; o = sum(len(x) for x in pos); s = lire(a["POSITION"]); pos.append(s); qui.append(lire(a["JOINTS_0"])[:, 0].astype(int)); t = lire(p["indices"]).astype(int).reshape(-1, 3); tri.append(t + o)
        uv = lire(a["TEXCOORD_0"])[t[:, 0]]; c = image[(uv[:, 1] * image.shape[0]).astype(int), (uv[:, 0] * image.shape[1]).astype(int)]
        col.append(np.tile([255, 214, 120], (len(t), 1)) if p["material"] == 1 else c)
pos, tri, col, qui = np.concatenate(pos), np.concatenate(tri), np.concatenate(col), np.concatenate(qui)
inv = lire(js["skins"][0]["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)

def matrice(t, r):
    x, y, z, w = np.array(r) / np.linalg.norm(r); m = np.eye(4); m[:3, 3] = t
    m[:3, :3] = [[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]
    return m

def pose(anim, part):
    tr, ro = {}, {}
    for c in anim["channels"]:
        l = anim["samplers"][c["sampler"]]; t, v = lire(l["input"])[:, 0], lire(l["output"]); x = part * t[-1]; i = min(max(np.searchsorted(t, x) - 1, 0), len(t) - 2); k = (x - t[i]) / (t[i + 1] - t[i])
        (tr if c["target"]["path"] == "translation" else ro)[c["target"]["node"]] = v[i] + (v[i + 1] - v[i]) * k
    monde = {}
    def de(i):
        if i not in monde:
            q = js["nodes"][i]; m = matrice(tr.get(i, q.get("translation", (0, 0, 0))), ro.get(i, (0, 0, 0, 1))); monde[i] = de(pere[i]) @ m if i in pere else m
        return monde[i]
    m = np.stack([de(j) for j in os_]) @ inv
    return np.einsum("nij,nj->ni", m[qui], np.c_[pos, np.ones(len(pos))])[:, :3]

AZ, EL = np.radians(35), np.radians(24)
vers = np.array([[np.cos(AZ), 0, -np.sin(AZ)], [-np.sin(AZ) * np.sin(EL), np.cos(EL), -np.cos(AZ) * np.sin(EL)], [np.sin(AZ) * np.cos(EL), np.sin(EL), np.cos(AZ) * np.cos(EL)]])
soleil = np.array([0.5, 0.75, 0.45]); soleil /= np.linalg.norm(soleil)
N, C = 7, 190; taille = np.ptp(pos, axis=0).max() * 1.45; ech = C / taille; anims = js["animations"]; planche = Image.new("RGB", (N * C + 110, len(anims) * C), (150, 148, 145)); trait = ImageDraw.Draw(planche)
for j, a in enumerate(anims):
    trait.text((6, j * C + 8), "%s\n%.2f s" % (a["name"], lire(a["samplers"][0]["input"])[-1, 0]), fill=(20, 20, 30))
    for i in range(N):
        p = pose(a, i / (N - 1)); q = p @ vers.T; x = 110 + i * C + C / 2 + q[:, 0] * ech; y = j * C + C * 0.80 - q[:, 1] * ech
        a_, b_, c_ = p[tri[:, 0]], p[tri[:, 1]], p[tri[:, 2]]; nn = np.cross(b_ - a_, c_ - a_); nn /= np.linalg.norm(nn, axis=1)[:, None] + 1e-9; face = nn @ vers[2] > 0; ombre = 0.55 + 0.45 * np.clip((nn @ soleil) * 4, 0, 1)
        prof = q[tri, 2].mean(axis=1); teinte = np.clip(col * ombre[:, None], 0, 255).astype(int)
        sol = np.array([[-1, 0, -1], [1, 0, -1], [1, 0, 1], [-1, 0, 1]]) * taille * 0.16 @ vers.T; trait.polygon([(110 + i * C + C / 2 + s[0] * ech, j * C + C * 0.80 - s[1] * ech) for s in sol], outline=(110, 108, 106))
        for k in np.argsort(prof):
            if face[k]: trait.polygon([(x[m], y[m]) for m in tri[k]], fill=tuple(teinte[k]))
planche.save(sortie, quality=88); print(sortie, planche.size)
