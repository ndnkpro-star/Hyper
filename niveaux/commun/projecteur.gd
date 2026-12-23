# projecteur.gd
# Un projecteur du Cirque des cauchemars (étape 465, posé par RegleProjecteurs) : un rond de
# lumière. Il se promène lentement dans la salle, ou il SUIT la vedette que TirageVedette lui
# désigne (étape 476). C'est TirageVedette qui donne le bonus de dégâts : lui, il éclaire.
class_name Projecteur
extends Node3D

const GROUPE: StringName = &"projecteurs"
const VEDETTE: Statut = preload("res://donnees/statuts/vedette.tres")
const SHADER_SOL: Shader = preload("res://systemes/visuel/projecteur_sol.gdshader")
const SHADER_FAISCEAU: Shader = preload("res://systemes/visuel/projecteur_faisceau.gdshader")
## Le faisceau : sa longueur (m), le rayon de la lampe, et de quel côté chaque projecteur penche
## (ils viennent de trois côtés du fond, et se croisent sur la vedette).
const LONGUEUR: float = 9.0
const RAYON_LAMPE: float = 0.3
const PENTES: Array[Vector3] = [
	Vector3(-0.42, 1.0, -0.26), Vector3(0.05, 1.0, -0.4), Vector3(0.48, 1.0, -0.22)
]
## Le projecteur s'arrête un peu entre deux promenades (s).
const PAUSE: float = 0.8
const HAUTEUR: float = 0.035
## Il suit la vedette : à quelle vitesse il la rattrape (plus grand = plus vite), à quelle distance
## (m) de ses pieds il se pose, et sa ronde autour d'elle (tours par seconde).
const NERVOSITE: float = 5.0
const ECART_VEDETTE: float = 0.75
const RONDE: float = 0.12
## Les trois ronds se superposent alors : ils sont plus petits, et leur lumière plus légère.
const TAILLE_VEDETTE: float = 0.72
const FORCE_LIBRE: float = 0.34
const FORCE_VEDETTE: float = 0.2
## Le temps (s) pendant lequel il bouge encore quand le jeu est figé (voir bouger_en_pause).
const SURSIS: float = 2.0

var rayon: float = 2.5
var vitesse: float = 1.5
var sols: Array[Rect2] = []
var hasard := RandomNumberGenerator.new()
var cible := Vector3.ZERO
var pause: float = 0.0
var pente: Vector3 = PENTES[0]
# Celui qu'il suit (null : il se promène), et sa place autour de lui (un angle).
var suivie: Node3D = null
var angle: float = 0.0
var force: float = FORCE_LIBRE
var sursis: float = 0.0
var matiere_sol: ShaderMaterial = null


static func creer(large: float, rapidite: float, lieux: Array[Rect2], graine: int,
		numero: int = 0) -> Projecteur:
	var projecteur := Projecteur.new()
	projecteur.rayon = large
	projecteur.vitesse = rapidite
	projecteur.sols = lieux
	projecteur.hasard.seed = graine
	projecteur.position = projecteur._un_lieu()
	projecteur.cible = projecteur._un_lieu()
	projecteur.pente = PENTES[numero % PENTES.size()]
	projecteur._dessiner()
	return projecteur


func _ready() -> void:
	add_to_group(GROUPE)


## Suit ce personnage, à cette place (un angle) autour de lui. null : il se promène de nouveau.
func suivre(corps: Node3D, place: float = 0.0) -> void:
	suivie = corps
	angle = place


## Il bouge encore SURSIS secondes, même si le jeu est figé (une cinématique).
func bouger_en_pause() -> void:
	sursis = SURSIS
	process_mode = Node.PROCESS_MODE_ALWAYS


func _physics_process(delta: float) -> void:
	if sursis > 0.0:
		sursis -= delta
		if sursis <= 0.0:
			process_mode = Node.PROCESS_MODE_INHERIT
	var suit := is_instance_valid(suivie)
	if suit:
		_poursuivre(delta)
	else:
		_se_promener(delta)
	_regler_la_lumiere(suit, delta)


# Droit vers la vedette : très vite de loin, en douceur de près.
func _poursuivre(delta: float) -> void:
	angle += TAU * RONDE * delta
	var but := suivie.global_position + Vector3(cos(angle), 0.0, sin(angle)) * ECART_VEDETTE
	but.y = global_position.y
	global_position = global_position.lerp(but, 1.0 - exp(-NERVOSITE * delta))


# Rond plus petit et plus léger sur la vedette, large et franc quand il se promène.
func _regler_la_lumiere(suit: bool, delta: float) -> void:
	var voulue := FORCE_VEDETTE if suit else FORCE_LIBRE
	if is_equal_approx(force, voulue):
		return
	force = move_toward(force, voulue, delta * 0.4)
	var part := inverse_lerp(FORCE_LIBRE, FORCE_VEDETTE, force)
	var taille := lerpf(1.0, TAILLE_VEDETTE, part)
	scale = Vector3(taille, 1.0, taille)
	matiere_sol.set_shader_parameter(&"force", force)


func _se_promener(delta: float) -> void:
	if pause > 0.0:
		pause -= delta
		return
	position = position.move_toward(cible, vitesse * delta)
	if position.is_equal_approx(cible):
		cible = _un_lieu()
		pause = PAUSE


# Un point au hasard sur le sol de la salle (les grands morceaux de sol plus souvent).
func _un_lieu() -> Vector3:
	var total := 0.0
	for sol in sols:
		total += sol.get_area()
	var tirage := hasard.randf() * total
	for sol in sols:
		tirage -= sol.get_area()
		if tirage <= 0.0 or sol == sols[-1]:
			var marge := minf(minf(sol.size.x, sol.size.y) * 0.5, rayon * 0.6)
			var zone := sol.grow(-marge)
			return Vector3(hasard.randf_range(zone.position.x, zone.end.x), 0.0,
				hasard.randf_range(zone.position.y, zone.end.y))
	return Vector3.ZERO


func _dessiner() -> void:
	var rond := PlaneMesh.new()
	rond.size = Vector2.ONE * rayon * 2.0
	var tache := _forme(rond, SHADER_SOL)
	tache.position.y = HAUTEUR
	matiere_sol = tache.material_override as ShaderMaterial
	var cone := CylinderMesh.new()
	cone.height = LONGUEUR
	cone.top_radius = RAYON_LAMPE
	cone.bottom_radius = rayon * 0.97
	cone.radial_segments = 20
	cone.rings = 1
	cone.cap_top = false
	cone.cap_bottom = false
	var faisceau := _forme(cone, SHADER_FAISCEAU)
	# Le cône penche (sa lampe est au-dessus du mur du fond), mais son pied reste à plat.
	faisceau.transform = Transform3D(
		Basis(Vector3.RIGHT, pente, Vector3.BACK), pente * LONGUEUR * 0.5 + Vector3.UP * HAUTEUR
	)


func _forme(forme: Mesh, shader: Shader) -> MeshInstance3D:
	var matiere := ShaderMaterial.new()
	matiere.shader = shader
	matiere.set_shader_parameter(&"couleur", VEDETTE.couleur)
	matiere.render_priority = -10
	var noeud := MeshInstance3D.new()
	noeud.mesh = forme
	noeud.material_override = matiere
	noeud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(noeud)
	return noeud
