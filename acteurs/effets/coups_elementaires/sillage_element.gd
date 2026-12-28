# sillage_element.gd
# Le SILLAGE d'un coup imprégné d'un élément (atelier 3D, point 12 du 28/12/2026, idée A) : il
# suit le VRAI chemin de la lame, du poing ou du pied, image par image, et dessine sa courbe en
# feu, en
# éclairs, en eau ou en vent. Rien à régler coup par coup : n'importe quelle animation, présente
# ou future, a son sillage.
# Une seule forme, refaite à chaque image (25 colonnes, 100 à 400 triangles, un dessin). Créé et
# nourri par coups_elementaires.gd : ajouter(dedans, dehors, pivot).
class_name SillageElement
extends MeshInstance3D

const MATIERE: Shader = preload("sillage_element.gdshader")
## Combien de temps (s) le sillage reste derrière le coup.
const DUREE: float = 0.17
## Trop court (m), il ne se montre pas : le coup n'est pas encore parti.
const LONGUEUR_MIN: float = 0.45
const COLONNES: int = 25
const FORCE_MAX: float = 2.5

# Les couleurs (celles des éléments de l'atelier) : couleur, puis force.
const TONS: Dictionary = {
	"coeur": [Color(1.0, 0.95, 0.62), 2.2],
	"jaune": [Color(1.0, 0.78, 0.16), 1.7],
	"orange": [Color(1.0, 0.53, 0.05), 1.5],
	"rouge": [Color(0.86, 0.12, 0.03), 1.25],
	"eclair": [Color(1.0, 0.97, 1.0), 2.0],
	"mauve": [Color(0.62, 0.42, 1.0), 1.5],
	"violet": [Color(0.26, 0.10, 0.86), 1.1],
	"ecume": [Color(0.92, 0.98, 1.0), 1.4],
	"clair": [Color(0.45, 0.80, 1.0), 1.1],
	"bleu": [Color(0.16, 0.48, 1.0), 1.0],
	"nuit": [Color(0.05, 0.22, 0.75), 0.9],
	"air": [Color(0.94, 1.0, 0.97), 1.4],
	"menthe": [Color(0.62, 1.0, 0.82), 1.1],
	"vert": [Color(0.28, 0.80, 0.62), 1.0],
	"feuille": [Color(0.45, 0.80, 0.28), 0.9],
}

static var _matiere: ShaderMaterial = null
static var _tons: Dictionary = {}

var element: String = "feu"
## 0 : une lame (le sillage va de « dedans » à « dehors »). Sinon : la demi-largeur d'un poing,
## d'un pied.
var demi_largeur: float = 0.0
var grosseur: float = 1.0

# Les derniers instants du coup : [âge, dedans, dehors, pivot].
var instants: Array = []
var hasard := RandomNumberGenerator.new()
var horloge: float = 0.0
var points := PackedVector3Array()
var couleurs := PackedColorArray()
var indices := PackedInt32Array()
# Le chemin rééchantillonné, et l'épaisseur du sillage à chaque colonne.
var bas: Array[Vector3] = []
var haut: Array[Vector3] = []
var fin: Array[float] = []


static func creer(
	parent: Node, quel_element: String, large: float = 0.0, gros: float = 1.0
) -> SillageElement:
	var sillage := SillageElement.new()
	sillage.element = quel_element
	sillage.demi_largeur = large
	sillage.grosseur = gros
	sillage.top_level = true
	sillage.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sillage.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	sillage.mesh = ArrayMesh.new()
	if _matiere == null:
		_matiere = ShaderMaterial.new()
		_matiere.shader = MATIERE
		for nom: String in TONS:
			var couleur: Color = (TONS[nom][0] as Color).srgb_to_linear()
			couleur.a = float(TONS[nom][1]) / FORCE_MAX
			_tons[nom] = couleur
	sillage.material_override = _matiere
	# (La forme change à chaque image : une boîte fixe et large, au lieu de la recalculer.)
	sillage.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	sillage.visible = false
	parent.add_child(sillage)
	sillage.global_transform = Transform3D.IDENTITY
	return sillage


## Un instant de plus : où sont la garde et la pointe (ou deux fois le poing). pivot : le milieu
## du corps (le coup tourne autour).
func ajouter(dedans: Vector3, dehors: Vector3, pivot: Vector3) -> void:
	instants.append([0.0, dedans, dehors, pivot])


func vider() -> void:
	instants.clear()
	visible = false


func _process(delta: float) -> void:
	if instants.is_empty():
		return
	horloge += delta
	for instant: Array in instants:
		instant[0] += delta
	while not instants.is_empty() and float(instants[0][0]) > DUREE + delta:
		instants.pop_front()
	visible = _suivre_le_chemin()
	if visible:
		_dessiner()


# Entre deux images, un coup rapide avance de plus d'un mètre : on complète en TOURNANT autour du
# corps, comme lui.
func _entre(a: Vector3, b: Vector3, pivot_a: Vector3, pivot_b: Vector3, part: float) -> Vector3:
	var ra := a - pivot_a
	var rb := b - pivot_b
	var pivot := pivot_a.lerp(pivot_b, part)
	if ra.length() < 0.05 or rb.length() < 0.05 or ra.normalized().dot(rb.normalized()) < -0.95:
		return a.lerp(b, part)
	return (
		pivot + ra.normalized().slerp(rb.normalized(), part) * lerpf(ra.length(), rb.length(), part)
	)


func _suivre_le_chemin() -> bool:
	if instants.size() < 2:
		return false
	var dedans: Array[Vector3] = []
	var dehors: Array[Vector3] = []
	var longueurs: Array[float] = []
	for i in instants.size() - 1:
		var avant: Array = instants[i]
		var apres: Array = instants[i + 1]
		for k in 5:
			var part := k / 5.0
			dedans.append(_entre(avant[1], apres[1], avant[3], apres[3], part))
			dehors.append(_entre(avant[2], apres[2], avant[3], apres[3], part))
	dedans.append(instants[-1][1])
	dehors.append(instants[-1][2])
	var total := 0.0
	for i in dehors.size():
		if i > 0:
			total += dehors[i].distance_to(dehors[i - 1])
		longueurs.append(total)
	if total < LONGUEUR_MIN:
		return false
	bas.clear()
	haut.clear()
	fin.clear()
	var i := 0
	for k in COLONNES:
		var voulu := total * k / (COLONNES - 1)
		while i < longueurs.size() - 2 and longueurs[i + 1] < voulu:
			i += 1
		var part := clampf(
			(voulu - longueurs[i]) / maxf(longueurs[i + 1] - longueurs[i], 0.0001), 0.0, 1.0
		)
		bas.append(dedans[i].lerp(dedans[i + 1], part))
		haut.append(dehors[i].lerp(dehors[i + 1], part))
		# mince au début, large au bout ; et tout le sillage s'amincit s'il est court
		fin.append(
			(
				pow(sin(PI / 2.0 * minf(1.0, k / (COLONNES - 1.0) / 0.75)), 0.8)
				* minf(1.0, total / 1.2)
			)
		)
	if demi_largeur > 0.0:
		_elargir()
	return true


# Un poing, un pied : une bande large comme lui, à plat autant que son chemin le permet.
func _elargir() -> void:
	var milieu := haut.duplicate()
	var avant := Vector3.ZERO
	for k in COLONNES:
		var sens: Vector3 = (
			(milieu[mini(k + 1, COLONNES - 1)] - milieu[maxi(k - 1, 0)]).normalized()
		)
		var cote := sens.cross(Vector3.UP)
		cote = (
			cote.normalized()
			if cote.length() > 0.2
			else (avant if avant != Vector3.ZERO else Vector3.RIGHT)
		)
		if cote.dot(avant) < 0.0:
			cote = -cote
		avant = cote
		bas[k] = milieu[k] - cote * demi_largeur
		haut[k] = milieu[k] + cote * demi_largeur


# Un point du sillage : colonne i ; w = 0 la main, 1 la pointe, plus de 1 au-delà ; monte (m).
func _p(i: int, w: float, monte: float = 0.0) -> Vector3:
	return bas[i].lerp(haut[i], w) + Vector3(0.0, monte, 0.0)


func _dessiner() -> void:
	points.clear()
	couleurs.clear()
	indices.clear()
	# L'éclair et les petits morceaux changent 16 fois par seconde ; entre deux, ils ne bougent pas.
	hasard.seed = 1 + int(horloge * 16.0) * 7919
	match element:
		"feu":
			_feu()
		"foudre":
			_foudre()
		"eau":
			_eau()
		_:
			_vent()
	var listes := []
	listes.resize(Mesh.ARRAY_MAX)
	listes[Mesh.ARRAY_VERTEX] = points
	listes[Mesh.ARRAY_COLOR] = couleurs
	listes[Mesh.ARRAY_INDEX] = indices
	var forme := mesh as ArrayMesh
	forme.clear_surfaces()
	forme.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, listes)


# Des bandes de couleur côte à côte : « rangs » = les lignes de points, « noms » = une couleur
# entre deux lignes.
func _nappe(rangs: Array, noms: Array) -> void:
	for r in noms.size():
		var couleur: Color = _tons[noms[r]]
		var ici := points.size()
		var ligne: PackedVector3Array = rangs[r]
		var suivante: PackedVector3Array = rangs[r + 1]
		for i in ligne.size():
			points.append(ligne[i])
			points.append(suivante[i])
			couleurs.append(couleur)
			couleurs.append(couleur)
			if i > 0:
				var n := ici + i * 2
				indices.append_array([n - 2, n - 1, n + 1, n - 2, n + 1, n])


# Une bande qui suit des points, tournée vers la caméra ou vers le haut.
func _ruban(
	ligne: PackedVector3Array,
	larges: PackedFloat32Array,
	nom: String,
	face: Vector3,
	avance: float = 0.0
) -> void:
	var gauche := PackedVector3Array()
	var droite := PackedVector3Array()
	for i in ligne.size():
		var sens := ligne[mini(i + 1, ligne.size() - 1)] - ligne[maxi(i - 1, 0)]
		var cote := sens.cross(face).normalized() * larges[i] / 2.0
		gauche.append(ligne[i] + cote + face * avance)
		droite.append(ligne[i] - cote + face * avance)
	_nappe([gauche, droite], [nom])


# Un petit losange (braise, goutte, feuille), tourné vers la caméra.
func _eclat(
	place: Vector3, sens: Vector3, longueur: float, large: float, nom: String, face: Vector3
) -> void:
	var long := sens.normalized() * longueur
	var cote := long.cross(face).normalized() * large
	var ici := points.size()
	for q: Vector3 in [place + long, place + cote, place - long * 0.5, place - cote]:
		points.append(q)
		couleurs.append(_tons[nom] as Color)
	indices.append_array([ici, ici + 1, ici + 2, ici, ici + 2, ici + 3])


func _vers_la_camera() -> Vector3:
	var camera := get_viewport().get_camera_3d()
	return camera.global_basis.z if camera != null else Vector3.UP


func _feu() -> void:
	var rangs := [
		PackedVector3Array(),
		PackedVector3Array(),
		PackedVector3Array(),
		PackedVector3Array(),
		PackedVector3Array()
	]
	var lieux := [[0.62, 0.0], [0.80, 0.02], [0.93, 0.16], [1.02, 0.32], [1.08, 0.52]]
	var langues := [0.0, 0.45, 1.0, 0.30]
	for i in COLONNES:
		var e := fin[i]
		var langue: float = langues[i % 4] * (0.75 + 0.25 * sin(i * 1.7 + horloge * 40.0))
		for r in 5:
			var w: float = lieux[r][0]
			var pique: float = lieux[r][1]
			var j := maxi(0, i - roundi(1.6 * pique * langue))
			rangs[r].append(
				_p(
					j,
					1.0 - (1.0 - w) * e + pique * langue * e * grosseur,
					0.22 * pique * langue * e
				)
			)
	_nappe(rangs, ["coeur", "jaune", "orange", "rouge"])
	var face := _vers_la_camera()
	for k in 8:
		var i := hasard.randi_range(5, COLONNES - 1)
		_eclat(
			_p(i, hasard.randf_range(1.15, 1.5), hasard.randf_range(0.0, 0.35)),
			Vector3(hasard.randf_range(-1, 1), 1.0, hasard.randf_range(-1, 1)),
			0.11 * grosseur,
			0.045 * grosseur,
			"jaune",
			face
		)


# Un éclair vu par la caméra : un cœur blanc, un bord mauve, un bord violet.
func _un_eclair(ligne: PackedVector3Array, rayons: PackedFloat32Array, face: Vector3) -> void:
	for couche: Array in [["violet", 0.055, 0.0], ["mauve", 0.024, 0.015], ["eclair", 0.0, 0.03]]:
		var larges := PackedFloat32Array()
		for r in rayons:
			larges.append((r + float(couche[1]) * minf(1.0, r / 0.012)) * 2.0)
		_ruban(ligne, larges, couche[0], face, couche[2])


func _foudre() -> void:
	var face := _vers_la_camera()
	for c in 2:
		var w := 0.94 if c == 0 else 0.66
		var ecart := 0.10 if c == 0 else 0.13
		var ligne := PackedVector3Array()
		var rayons := PackedFloat32Array()
		var signe := 1.0
		for i in range(0 if c == 0 else 8, COLONNES, 2 if c == 0 else 3):
			ligne.append(
				_p(
					i,
					w + ecart * signe * hasard.randf_range(0.6, 1.2),
					hasard.randf_range(-0.05, 0.05)
				)
			)
			rayons.append(maxf(0.004, (0.034 if c == 0 else 0.020) * grosseur * fin[i]))
			signe = -signe
		_un_eclair(ligne, rayons, face)
	for k in 4:
		var i := mini(7 + 5 * k, COLONNES - 1)
		var depart := _p(i, 0.95)
		var bout := _p(i, 1.45, hasard.randf_range(0.0, 0.25))
		var cote := (bout - depart).cross(face).normalized() * 0.08
		_un_eclair(
			PackedVector3Array(
				[depart, depart.lerp(bout, 0.35) + cote, depart.lerp(bout, 0.7) - cote, bout]
			),
			PackedFloat32Array([0.017 * grosseur, 0.014 * grosseur, 0.010 * grosseur, 0.0]),
			face
		)


func _eau() -> void:
	var rangs := [
		PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array()
	]
	for i in COLONNES:
		var e := fin[i]
		var vague := 0.5 + 0.5 * sin(i * 2.1 - horloge * 30.0)
		var lieux := [
			[0.60, -0.03], [0.80, 0.0], [0.97, 0.05], [1.06 + 0.12 * vague, 0.14 + 0.05 * vague]
		]
		for r in 4:
			var w: float = lieux[r][0]
			rangs[r].append(
				_p(
					i,
					1.0 - (1.0 - w) * e * (1.0 if w < 1.0 else grosseur),
					float(lieux[r][1]) * grosseur * e
				)
			)
	_nappe(rangs, ["nuit", "bleu", "ecume"])
	var face := _vers_la_camera()
	for k in 9:
		var i := hasard.randi_range(5, COLONNES - 1)
		var arriere := _p(maxi(i - 2, 0), 1.0) - _p(i, 1.0) + Vector3(0.0, 0.1, 0.0)
		_eclat(
			_p(i, hasard.randf_range(1.15, 1.45), hasard.randf_range(0.02, 0.35)),
			arriere,
			0.10 * grosseur,
			0.045 * grosseur,
			"clair" if k % 2 == 1 else "bleu",
			face
		)


func _vent() -> void:
	var n := COLONNES
	for c: Array in [
		[0.98, 0.15, 0.02, 0, "menthe"],
		[1.02, 0.05, 0.06, 0, "air"],
		[0.74, 0.12, 0.10, 4, "vert"],
		[1.22, 0.07, 0.20, 6, "menthe"],
		[0.50, 0.06, 0.0, 7, "air"]
	]:
		var ligne := PackedVector3Array()
		var larges := PackedFloat32Array()
		for i in range(int(c[3]), n):
			ligne.append(
				_p(
					i,
					float(c[0]) + 0.05 * sin(i * 0.8 + float(c[0]) * 9.0 - horloge * 20.0),
					float(c[2]) * i / n
				)
			)
			var u := (i - float(c[3])) / (n - 1.0 - float(c[3]))
			larges.append(
				(
					float(c[1])
					* grosseur
					* pow(sin(PI * clampf(0.02 + 0.96 * u, 0.0, 1.0)), 0.7)
					* minf(1.0, fin[i] + 0.2)
				)
			)
		_ruban(ligne, larges, c[4], Vector3.UP)
	# la volute qui s'enroule au bout
	var bout := _p(n - 1, 1.02, 0.03)
	var sens := (_p(n - 1, 1.0) - _p(n - 3, 1.0)).normalized()
	var cote := Vector3.UP.cross(sens)
	var volute := PackedVector3Array()
	var fines := PackedFloat32Array()
	for i in 13:
		var t := i / 12.0
		volute.append(
			(
				bout
				+ sens * 0.24 * grosseur * sin(t * 5.2) * (1.0 - 0.7 * t)
				+ cote * 0.24 * grosseur * (1.0 - cos(t * 5.2) * (1.0 - 0.7 * t))
			)
		)
		fines.append(0.06 * grosseur * (1.0 - 0.8 * t) * fin[n - 1])
	_ruban(volute, fines, "air", Vector3.UP)
	var face := _vers_la_camera()
	for k in 5:
		_eclat(
			_p(
				hasard.randi_range(5, n - 1),
				hasard.randf_range(0.7, 1.4),
				hasard.randf_range(0.05, 0.3)
			),
			Vector3(hasard.randf_range(-1, 1), 0.3, hasard.randf_range(-1, 1)),
			0.10 * grosseur,
			0.05 * grosseur,
			"feuille",
			face
		)
