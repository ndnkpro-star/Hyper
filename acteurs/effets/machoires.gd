# machoires.gd
# Une GUEULE qui jaillit du sol, s'ouvre et claque (étape 579) : la morsure de la flaque du héros
# (Résurgence niveau 2, MorsureFlaque) et celle de M le Maudit. Un dessin seulement : celui qui la
# pose fait les dégâts, au moment où elle se referme (le signal « mord »).
# Deux mâchoires (à gauche et à droite, vues de la caméra) tournent autour de leur pied ; chacune a
# ses dents et son œil. Tout est fait de formes simples, d'une couleur unie.
class_name Machoires
extends Node3D

signal mord

## Les temps (s) : elle monte la gueule ouverte, elle claque, elle retombe.
const DUREE_MONTEE: float = 0.2
const DUREE_CLAQUE: float = 0.07
const DUREE_TENUE: float = 0.12
const DUREE_RETOUR: float = 0.22
## Son ouverture (radians), et ce qu'il en reste fermée.
const OUVERTURE: float = 0.85
const FERMEE: float = 0.08
const DENTS: int = 4
## Jusqu'où elle s'enfonce dans le sol au départ (m, pour une taille 1).
const PROFONDEUR: float = 1.9

# À régler avant de l'ajouter. Taille 1 = une gueule d'environ 1,7 m de haut.
var taille: float = 1.0
var couleur := Color(0.2, 0.5, 0.95, 0.96)
var couleur_dedans := Color(0.07, 0.2, 0.5)
var couleur_dents := Color(0.92, 0.98, 1.0)
# Plus vite (2 = deux fois plus vite).
var rythme: float = 1.0
# Qui elle suit (null : elle reste où elle est).
var proie: Node3D = null

var temps: float = 0.0
var a_mordu: bool = false
var gueule: Node3D = null
var machoires: Array[Node3D] = []


func _ready() -> void:
	gueule = Node3D.new()
	add_child(gueule)
	gueule.scale = Vector3.ONE * taille
	for cote: float in [-1.0, 1.0]:
		machoires.append(_construire_une_machoire(cote))
	_poser(OUVERTURE, -PROFONDEUR)


func _physics_process(delta: float) -> void:
	temps += delta * rythme
	if is_instance_valid(proie) and not a_mordu:
		global_position = Vector3(proie.global_position.x, global_position.y, proie.global_position.z)
	var fin_claque := DUREE_MONTEE + DUREE_CLAQUE
	if temps < DUREE_MONTEE:
		var part := temps / DUREE_MONTEE
		_poser(OUVERTURE * (0.55 + 0.45 * part), -PROFONDEUR * pow(1.0 - part, 2.0))
	elif temps < fin_claque:
		var part_claque := (temps - DUREE_MONTEE) / DUREE_CLAQUE
		_poser(lerpf(OUVERTURE, FERMEE, part_claque * part_claque), 0.12 * part_claque)
	else:
		if not a_mordu:
			a_mordu = true
			mord.emit()
		var retour := clampf((temps - fin_claque - DUREE_TENUE) / DUREE_RETOUR, 0.0, 1.0)
		_poser(FERMEE, lerpf(0.12, -PROFONDEUR, retour * retour))
		if retour >= 1.0:
			queue_free()


# L'ouverture des deux mâchoires (radians) et la hauteur de la gueule (m, taille 1).
func _poser(ouverture: float, hauteur: float) -> void:
	gueule.position.y = hauteur * taille
	machoires[0].rotation.z = ouverture
	machoires[1].rotation.z = -ouverture


# Une mâchoire : une coque bombée vers le dehors, le dedans sombre, des dents, un œil.
func _construire_une_machoire(cote: float) -> Node3D:
	var machoire := Node3D.new()
	machoire.position = Vector3(cote * 0.1, 0.0, 0.0)
	gueule.add_child(machoire)
	_forme(machoire, _boule(0.62), Vector3(cote * 0.26, 0.72, 0.0), Vector3(0.62, 1.5, 1.05), couleur)
	_forme(machoire, _boule(0.5), Vector3(cote * 0.1, 0.72, 0.0), Vector3(0.5, 1.5, 1.0),
		couleur_dedans)
	for i in DENTS:
		var part := i / float(DENTS - 1)
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.1
		cone.height = 0.34
		cone.radial_segments = 6
		cone.rings = 1
		# Les dents suivent le bord de la gueule (face à la caméra) et pointent vers l'autre côté.
		var dent := _forme(machoire, cone, Vector3(-cote * 0.08, 0.35 + 1.05 * part, 0.36 - 0.2 * part),
			Vector3.ONE * (1.15 - 0.35 * part), couleur_dents)
		dent.rotation.z = cote * (PI / 2.0 - 0.45 * part)
	_forme(machoire, _boule(0.09), Vector3(cote * 0.42, 1.28, 0.42), Vector3(1.0, 1.2, 0.6),
		couleur_dents)
	return machoire


static func _boule(rayon: float) -> SphereMesh:
	var sphere := SphereMesh.new()
	sphere.radius = rayon
	sphere.height = rayon * 2.0
	sphere.radial_segments = 16
	sphere.rings = 8
	return sphere


func _forme(parent: Node3D, forme: PrimitiveMesh, place: Vector3, echelle: Vector3,
		teinte: Color) -> MeshInstance3D:
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.albedo_color = teinte
	if teinte.a < 1.0:
		materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.disable_receive_shadows = true
	var dessin := MeshInstance3D.new()
	dessin.mesh = forme
	dessin.material_override = materiau
	dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(dessin)
	dessin.position = place
	dessin.scale = echelle
	return dessin
