# dessins_cirque.gd
# De quoi fabriquer un cirque avec FormesDecor (étape 464, le monde du Cirque des cauchemars) :
# les couleurs, une étoile, un fût rayé, un toit de chapiteau, une guirlande d'ampoules et une
# tête de clown. Partagé par les pièces provisoires, les grands repères et les ennemis.
class_name DessinsCirque
extends RefCounted

const ROUGE := Color(0.66, 0.13, 0.18)
const ROUGE_SOMBRE := Color(0.42, 0.08, 0.15)
const CREME := Color(0.93, 0.85, 0.7)
const OR := Color(0.88, 0.64, 0.22)
const VIOLET := Color(0.36, 0.2, 0.46)
const NUIT := Color(0.17, 0.11, 0.24)
const TURQUOISE := Color(0.18, 0.55, 0.56)
const BOIS := Color(0.45, 0.26, 0.2)
const IVOIRE := Color(0.92, 0.89, 0.82)
const BLANC := Color(1.0, 1.0, 1.0)


## Une étoile à « branches » pointes, vue de face.
static func etoile(rayon: float, branches: int = 5, creux: float = 0.45) -> PackedVector2Array:
	var points := PackedVector2Array()
	for k in branches * 2:
		var loin := rayon if k % 2 == 0 else rayon * creux
		points.append(Vector2.from_angle(PI * 0.5 + PI * k / branches) * loin)
	return points


## Un polygone régulier (un disque à « cotes » côtés).
static func disque(rayon: float, cotes: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for k in cotes:
		points.append(Vector2.from_angle(TAU * (k + 0.5) / cotes) * rayon)
	return points


## Un fût (ou un cône) rayé de haut en bas : « pans » bandes, une couleur sur deux.
static func fut_raye(f: FormesDecor, base: Vector3, rayon_bas: float, rayon_haut: float,
		hauteur: float, pans: int, une: Color, autre: Color) -> void:
	for k in pans:
		var debut := Vector2.from_angle(TAU * k / pans)
		var fin := Vector2.from_angle(TAU * (k + 1) / pans)
		var dehors := Vector3(debut.x + fin.x, 0.3, debut.y + fin.y)
		var haut := base + Vector3.UP * hauteur
		var bas_a := base + Vector3(debut.x, 0.0, debut.y) * rayon_bas
		var bas_b := base + Vector3(fin.x, 0.0, fin.y) * rayon_bas
		var haut_a := haut + Vector3(debut.x, 0.0, debut.y) * rayon_haut
		var haut_b := haut + Vector3(fin.x, 0.0, fin.y) * rayon_haut
		var couleur := une if k % 2 == 0 else autre
		if rayon_haut < 0.01:
			f.triangle(bas_a, bas_b, haut, dehors, couleur)
		else:
			f.carre(bas_a, bas_b, haut_b, haut_a, dehors, couleur)


## Un chapiteau : un mur de toile rayé, un toit en deux pentes, des festons et un fanion.
static func chapiteau(f: FormesDecor, lieu: Vector3, rayon: float, mur: float, toit: float,
		pans: int, une: Color, autre: Color) -> void:
	fut_raye(f, lieu, rayon, rayon * 0.97, mur, pans, une, autre)
	var bord := lieu + Vector3.UP * mur
	fut_raye(f, bord, rayon * 1.12, rayon * 0.42, toit * 0.45, pans, autre, une)
	fut_raye(f, bord + Vector3.UP * toit * 0.45, rayon * 0.42, 0.0, toit * 0.55, pans, autre, une)
	for k in pans:
		var debut := Vector2.from_angle(TAU * k / pans) * rayon * 1.12
		var fin := Vector2.from_angle(TAU * (k + 1) / pans) * rayon * 1.12
		var milieu := (debut + fin) * 0.5
		f.triangle(
			bord + Vector3(debut.x, 0.0, debut.y), bord + Vector3(fin.x, 0.0, fin.y),
			bord + Vector3(milieu.x, -rayon * 0.2, milieu.y), Vector3(milieu.x, 0.0, milieu.y),
			une if k % 2 == 0 else autre
		)
	var sommet := bord + Vector3.UP * toit
	f.cone(sommet - Vector3.UP * rayon * 0.1, rayon * 0.03, rayon * 0.03, rayon * 0.62, 5, BOIS)
	var haut := sommet + Vector3.UP * rayon * 0.5
	f.triangle(haut, haut - Vector3.UP * rayon * 0.24,
		haut + Vector3(rayon * 0.42, -rayon * 0.1, 0.0), Vector3.BACK, OR)
	f.triangle(haut, haut - Vector3.UP * rayon * 0.24,
		haut + Vector3(rayon * 0.42, -rayon * 0.1, 0.0), Vector3.FORWARD, OR)


## Un fil qui pend entre deux points, et ses ampoules (« lueur » : la partie qui brille).
static func guirlande(f: FormesDecor, lueur: FormesDecor, depart: Vector3, arrivee: Vector3,
		creux: float, ampoules: int, taille: float) -> void:
	var chemin := PackedVector3Array()
	var rayons := PackedFloat32Array()
	for k in ampoules + 2:
		var part := float(k) / (ampoules + 1)
		var point := depart.lerp(arrivee, part)
		point.y -= creux * 4.0 * part * (1.0 - part)
		chemin.append(point)
		rayons.append(taille * 0.2)
		if k > 0 and k <= ampoules:
			lueur.boite(Transform3D(Basis(Vector3.UP, PI * 0.25), point - Vector3.UP * taille * 1.4),
				Vector3(taille, taille * 1.3, taille), BLANC, 0.6)
	f.tube(chemin, rayons, 3, NUIT)


## Un visage de clown (il regarde vers +Z, son milieu à l'origine de « place ») : la face
## blanche, deux houppes, le nez rouge, les yeux en croix. « ouverte » : la bouche est un trou
## qu'on remplit ailleurs ; sinon, un sourire plein de dents.
static func clown(f: FormesDecor, lueur: FormesDecor, place: Transform3D, taille: float) -> void:
	f.boule(place * Vector3.ZERO, Vector3(taille, taille * 1.08, taille * 0.7), IVOIRE, 0.0, true)
	for cote: float in [-1.0, 1.0]:
		for k in 3:
			var angle := 0.15 + 0.5 * k
			var sens := Vector3(cote * cos(angle), sin(angle), -0.2)
			f.boule(place * (sens * taille * 1.05), Vector3.ONE * taille * (0.42 - 0.06 * k),
				ROUGE, 0.0, true)
		var oeil := place * _en(cote * 0.38 * taille, 0.3 * taille, 0.6 * taille)
		f.profil(losange(0.2 * taille, 0.42 * taille), 0.12 * taille, oeil, NUIT)
		lueur.profil(disque(0.11 * taille, 7), 0.16 * taille, oeil, BLANC)
	f.boule(place * Vector3(0.0, 0.02 * taille, 0.74 * taille), Vector3.ONE * taille * 0.2, ROUGE,
		0.0, true)


## Un losange debout (l'œil maquillé d'un clown, un carreau).
static func losange(large: float, haut: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(large, 0.0), Vector2(0.0, haut), Vector2(-large, 0.0), Vector2(0.0, -haut),
	])


## Un sourire (une lune couchée) large de « large », et ses dents.
static func sourire(f: FormesDecor, place: Transform3D, large: float, haut: float) -> void:
	var points := PackedVector2Array()
	for k in 9:
		var part := k / 8.0
		points.append(Vector2(lerpf(-large, large, part) * 0.5, -sin(PI * part) * haut))
	f.profil(points, haut * 0.24, place, NUIT)
	for k in 6:
		var part := (k + 1) / 7.0
		var creux := sin(PI * part) * haut
		f.boite(place * _en(lerpf(-large, large, part) * 0.5, -creux * 0.62, haut * 0.1),
			Vector3(large * 0.1, creux * 0.6, haut * 0.12), IVOIRE, 0.8)


static func _en(x: float, y: float, z: float, tour: float = 0.0,
		roulis: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, tour) * Basis(Vector3.BACK, roulis), Vector3(x, y, z))
