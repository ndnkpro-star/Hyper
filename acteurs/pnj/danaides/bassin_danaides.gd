# bassin_danaides.gd
# Le décor du Repos des Danaïdes (étape 549, demande du 24/12/2026), fait en code : un grand bassin
# rond. Au milieu, la JARRE PERCÉE des Danaïdes : l'eau s'en échappe par cinq trous, et deux
# jarres penchées ne finissent jamais de la remplir. Des pétales flottent sur l'eau, des lumières
# roses montent.
# (Dans la légende, les Danaïdes versent sans fin de l'eau dans une jarre percée.)
# Seulement un dessin : la collision et The Lover sont dans la scène repos_danaides.tscn.
class_name BassinDanaides
extends Node3D

const SHADER_EAU: Shader = preload("res://acteurs/sorts/source_resurgence.gdshader")
const SHADER_FILET: Shader = preload("res://acteurs/pnj/danaides/filet_eau.gdshader")

## Le rayon de l'eau, celui du bord en pierre, et la hauteur de l'eau (m).
const RAYON_EAU: float = 1.95
const RAYON_BORD: float = 2.3
const HAUTEUR_EAU: float = 0.34
const HAUTEUR_BORD: float = 0.42
const COTES: int = 20

const MARBRE := Color(0.86, 0.83, 0.86)
const MARBRE_OMBRE := Color(0.64, 0.61, 0.69)
const FOND := Color(0.2, 0.36, 0.55)
const TERRE := Color(0.79, 0.42, 0.28)
const TERRE_CLAIRE := Color(0.9, 0.58, 0.4)
const TERRE_SOMBRE := Color(0.34, 0.16, 0.18)
const DORE := Color(0.95, 0.76, 0.36)
const ROSE := Color(1.0, 0.55, 0.72)
const PETALE := Color(1.0, 0.72, 0.82)

## La grande jarre percée, au milieu : sa place, et la direction de ses cinq trous (degrés).
const PLACE_PERCEE := Vector3(0.0, 0.12, -0.35)
const TROUS: Array[float] = [18.0, 78.0, 128.0, 205.0, 322.0]
## Les deux jarres qui versent : la place de leur socle (de chaque côté, un peu en arrière).
const ECART_VERSEUSES: float = 1.95
const RECUL_VERSEUSES: float = -0.85
const HAUTEUR_COLONNES: float = 1.75

# Le contour d'une jarre, de bas en haut : hauteur et rayon (pour une jarre de 1 m).
const PROFIL_JARRE: Array[Vector2] = [
	Vector2(0.0, 0.15), Vector2(0.06, 0.17), Vector2(0.2, 0.28), Vector2(0.42, 0.37),
	Vector2(0.6, 0.36), Vector2(0.74, 0.27), Vector2(0.83, 0.165), Vector2(0.93, 0.155),
	Vector2(1.0, 0.215),
]

var petales: Node3D = null
var temps: float = 0.0


func _ready() -> void:
	var pierre := FormesDecor.new()
	_dessiner_le_bassin(pierre)
	_dessiner_une_jarre(pierre, Transform3D(Basis(), PLACE_PERCEE), 1.75)
	for cote: float in [-1.0, 1.0]:
		_dessiner_une_verseuse(pierre, cote)
	FormesDecor.montrer(self, pierre.fermer(FormesDecor.materiau_toon()), true)
	_poser_l_eau()
	_poser_les_filets()
	_poser_les_petales()
	add_child(_lueur())
	add_child(_lumieres_roses())


# Les pétales dérivent lentement autour de la jarre.
func _process(delta: float) -> void:
	temps += delta
	petales.rotation.y = temps * 0.12
	petales.position.y = HAUTEUR_EAU + 0.03 + 0.012 * sin(temps * 1.7)


# --- La pierre ------------------------------------------------------------------------------

# Deux marches, le fond, et un bord fait d'une couronne de blocs.
func _dessiner_le_bassin(pierre: FormesDecor) -> void:
	pierre.cone(Vector3.ZERO, RAYON_BORD + 0.36, RAYON_BORD + 0.32, 0.1, COTES, MARBRE_OMBRE)
	pierre.cone(Vector3.UP * 0.1, RAYON_BORD + 0.06, RAYON_BORD + 0.04, 0.06, COTES, FOND)
	var largeur := TAU * RAYON_BORD / COTES * 0.97
	for i in COTES:
		var angle := TAU * i / COTES
		var tourne := Basis(Vector3.UP, angle)
		var place := Transform3D(tourne, tourne * Vector3(0.0, 0.1, RAYON_BORD - 0.18))
		pierre.boite(place, Vector3(largeur, HAUTEUR_BORD - 0.1, 0.4),
			MARBRE if i % 2 == 0 else MARBRE.lerp(MARBRE_OMBRE, 0.35), 0.94)
		# Un clou doré sur un bloc sur quatre.
		if i % 4 == 0:
			pierre.boule(tourne * Vector3(0.0, 0.27, RAYON_BORD + 0.03), Vector3.ONE * 0.06, DORE)


# Une jarre de terre cuite debout dans « place », haute de « hauteur » : panse, bandes, col, anses.
func _dessiner_une_jarre(pierre: FormesDecor, place: Transform3D, hauteur: float) -> void:
	for i in PROFIL_JARRE.size() - 1:
		var bas := PROFIL_JARRE[i] * hauteur
		var haut := PROFIL_JARRE[i + 1] * hauteur
		var couleur := TERRE if i % 2 == 0 else TERRE_CLAIRE
		# La bande sombre de la panse, comme sur les vases grecs.
		if i == 3:
			couleur = TERRE_SOMBRE
		pierre.cone(Vector3.UP * bas.x, bas.y, haut.y, haut.x - bas.x, 14, couleur, place)
	# Un filet doré au-dessus et au-dessous de la bande.
	for rang: int in [3, 4]:
		var point := PROFIL_JARRE[rang] * hauteur
		pierre.cone(Vector3.UP * (point.x - 0.012 * hauteur), point.y * 1.03, point.y * 1.03,
			0.024 * hauteur, 14, DORE, place)
	# L'eau noire du col, puis les deux anses.
	var col := PROFIL_JARRE[PROFIL_JARRE.size() - 1] * hauteur
	pierre.cone(Vector3.UP * (col.x + 0.001), col.y * 0.78, col.y * 0.78, 0.004, 14, FOND, place)
	for cote: float in [-1.0, 1.0]:
		var chemin := PackedVector3Array([
			Vector3(cote * 0.15, 0.9, 0.0) * hauteur, Vector3(cote * 0.33, 0.94, 0.0) * hauteur,
			Vector3(cote * 0.4, 0.82, 0.0) * hauteur, Vector3(cote * 0.33, 0.66, 0.0) * hauteur,
		])
		var epaisseur := 0.032 * hauteur
		pierre.tube(chemin, PackedFloat32Array([epaisseur, epaisseur, epaisseur, epaisseur]), 6,
			TERRE_SOMBRE, place)


# Une colonne cannelée, et sa jarre penchée vers la grande.
func _dessiner_une_verseuse(pierre: FormesDecor, cote: float) -> void:
	var pied := Vector3(cote * ECART_VERSEUSES, 0.1, RECUL_VERSEUSES)
	pierre.cone(pied, 0.42, 0.4, 0.16, 10, MARBRE)
	var haut := Vector3.UP * HAUTEUR_COLONNES
	pierre.cone(pied + Vector3.UP * 0.16, 0.29, 0.25, HAUTEUR_COLONNES - 0.16, 10,
		MARBRE.lerp(MARBRE_OMBRE, 0.2))
	pierre.cone(pied + haut, 0.28, 0.42, 0.14, 10, MARBRE)
	pierre.cone(pied + haut + Vector3.UP * 0.14, 0.42, 0.42, 0.07, 10, DORE)
	_dessiner_une_jarre(pierre, _place_verseuse(cote), 1.0)


# Couchée sur sa colonne, le col vers la grande jarre.
func _place_verseuse(cote: float) -> Transform3D:
	var tourne := Basis(Vector3.BACK, cote * deg_to_rad(112.0))
	return Transform3D(tourne,
		Vector3(cote * (ECART_VERSEUSES + 0.4), HAUTEUR_COLONNES + 0.82, RECUL_VERSEUSES + 0.06))


# --- L'eau ----------------------------------------------------------------------------------

func _poser_l_eau() -> void:
	var plaque := PlaneMesh.new()
	plaque.size = Vector2(2.2, 2.2)
	var surface := ShaderMaterial.new()
	surface.shader = SHADER_EAU
	surface.set_shader_parameter("rayon", RAYON_EAU)
	surface.set_shader_parameter("profond", Color(0.12, 0.42, 0.85))
	surface.set_shader_parameter("clair", Color(0.45, 0.8, 1.0))
	plaque.material = surface
	var eau := FormesDecor.montrer(self, plaque)
	eau.scale = Vector3(RAYON_EAU, 1.0, RAYON_EAU)
	eau.position.y = HAUTEUR_EAU


# Les filets des deux verseuses (dans le col de la grande jarre), et ceux de ses cinq trous.
func _poser_les_filets() -> void:
	var materiau := ShaderMaterial.new()
	materiau.shader = SHADER_FILET
	var eau := FormesDecor.new()
	var col := PLACE_PERCEE + Vector3.UP * 1.72
	for cote: float in [-1.0, 1.0]:
		var depart := _place_verseuse(cote) * Vector3(-cote * 0.08, 1.0, 0.0)
		_dessiner_un_filet(eau, depart, col + Vector3(cote * 0.12, 0.0, 0.0), 0.12, 0.09, 0.12)
	for i in TROUS.size():
		var sens := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(TROUS[i]))
		var haut := 0.62 + 0.42 * fposmod(i * 0.618, 1.0)
		var portee := 1.05 + 0.2 * fposmod(i * 0.38, 1.0)
		var arrivee := PLACE_PERCEE + sens * portee
		arrivee.y = HAUTEUR_EAU
		_dessiner_un_filet(eau, PLACE_PERCEE + sens * 0.56 + Vector3.UP * haut, arrivee,
			0.05, 0.07, 0.16)
	var forme := FormesDecor.montrer(self, eau.fermer(materiau))
	forme.name = "Filets"
	add_child(_eclaboussures())


# Un filet d'eau : un tube fin qui monte un peu (« elan » m) puis tombe. (FormesDecor.tube ne note
# pas la place le long du tube, dont le dessin de l'eau a besoin : on le fait ici.)
func _dessiner_un_filet(eau: FormesDecor, depart: Vector3, arrivee: Vector3, rayon_haut: float,
		rayon_bas: float, elan: float) -> void:
	var anneaux: Array[PackedVector3Array] = []
	var tours := 10
	var cotes := 7
	for i in tours + 1:
		var part := i / float(tours)
		var point := depart.lerp(arrivee, part)
		point.y = lerpf(depart.y, arrivee.y, part * part) + elan * sin(PI * minf(part * 1.6, 1.0))
		var anneau := PackedVector3Array()
		var rayon := lerpf(rayon_haut, rayon_bas, part)
		for k in cotes + 1:
			var angle := TAU * k / cotes
			anneau.append(point + Vector3(cos(angle), 0.0, sin(angle)) * rayon)
		anneaux.append(anneau)
	for i in tours:
		for k in cotes:
			var coins: Array[Vector2i] = [
				Vector2i(k, i), Vector2i(k + 1, i), Vector2i(k + 1, i + 1),
				Vector2i(k, i), Vector2i(k + 1, i + 1), Vector2i(k, i + 1),
			]
			for coin in coins:
				var angle := TAU * coin.x / cotes
				eau.points.append(anneaux[coin.y][coin.x])
				eau.normales.append(Vector3(cos(angle), 0.0, sin(angle)))
				eau.couleurs.append(Color.WHITE)
				eau.images.append(Vector2(coin.x / float(cotes), coin.y / float(tours)))


# Les gouttes qui sautent là où l'eau tombe, tout autour de la jarre.
func _eclaboussures() -> CPUParticles3D:
	var gouttes := CPUParticles3D.new()
	gouttes.amount = 26
	gouttes.lifetime = 0.55
	gouttes.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	gouttes.emission_ring_axis = Vector3.UP
	gouttes.emission_ring_radius = 1.25
	gouttes.emission_ring_inner_radius = 1.0
	gouttes.emission_ring_height = 0.0
	gouttes.direction = Vector3.UP
	gouttes.spread = 32.0
	gouttes.gravity = Vector3(0.0, -8.0, 0.0)
	gouttes.initial_velocity_min = 1.0
	gouttes.initial_velocity_max = 1.9
	gouttes.scale_amount_min = 0.5
	gouttes.scale_amount_max = 1.1
	var goutte := SphereMesh.new()
	goutte.radius = 0.04
	goutte.height = 0.08
	goutte.radial_segments = 6
	goutte.rings = 3
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.albedo_color = Color(0.8, 0.95, 1.0)
	goutte.material = materiau
	gouttes.mesh = goutte
	gouttes.position = Vector3(PLACE_PERCEE.x, HAUTEUR_EAU, PLACE_PERCEE.z)
	return gouttes


# --- La douceur du lieu -----------------------------------------------------------------------

# Des pétales roses posés sur l'eau, en une seule forme.
func _poser_les_petales() -> void:
	var dessin := FormesDecor.new()
	for i in 13:
		var angle := TAU * i * 0.381966
		var loin := lerpf(1.05, RAYON_EAU - 0.3, fposmod(i * 0.618, 1.0))
		var place := Transform3D(Basis(Vector3.UP, angle * 2.3),
			Vector3(cos(angle) * loin, 0.0, sin(angle) * loin))
		var teinte := PETALE.lerp(Color.WHITE, 0.4 * fposmod(i * 0.27, 1.0))
		dessin.boule(Vector3.ZERO, Vector3(0.12, 0.02, 0.075), teinte, 0.0, false, place)
	petales = Node3D.new()
	petales.name = "Petales"
	petales.position.y = HAUTEUR_EAU + 0.03
	add_child(petales)
	FormesDecor.montrer(petales, dessin.fermer(FormesDecor.materiau_toon(false)))


func _lueur() -> MeshInstance3D:
	var forme := PlaneMesh.new()
	forme.size = Vector2.ONE * 8.0
	forme.material = MateriauxEffets.materiau_lumineux(
		MateriauxEffets.image_ronde(), Color(ROSE, 0.26), true, false)
	var noeud := MeshInstance3D.new()
	noeud.mesh = forme
	noeud.position.y = 0.07
	noeud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return noeud


# De petites lumières roses qui montent lentement au-dessus de l'eau.
func _lumieres_roses() -> CPUParticles3D:
	var lumieres := CPUParticles3D.new()
	lumieres.amount = 16
	lumieres.lifetime = 2.8
	lumieres.preprocess = 2.8
	lumieres.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	lumieres.emission_ring_axis = Vector3.UP
	lumieres.emission_ring_radius = RAYON_BORD
	lumieres.emission_ring_inner_radius = 0.6
	lumieres.emission_ring_height = 0.0
	lumieres.direction = Vector3.UP
	lumieres.spread = 8.0
	lumieres.gravity = Vector3.ZERO
	lumieres.initial_velocity_min = 0.45
	lumieres.initial_velocity_max = 0.85
	lumieres.scale_amount_min = 0.5
	lumieres.scale_amount_max = 1.0
	var forme := QuadMesh.new()
	forme.size = Vector2.ONE * 0.2
	forme.material = MateriauxEffets.materiau_lumineux(
		MateriauxEffets.image_ronde(), Color(ROSE, 0.9), true, true)
	lumieres.mesh = forme
	lumieres.position.y = HAUTEUR_EAU
	return lumieres
