# eruption_lointaine.gd
# L'éruption du volcan de l'horizon (étape 447, idée 28) : toutes les 14 à 22 secondes, il crache
# des gerbes de lave, le ciel rougeoie derrière lui et l'écran tremble à peine (jamais si le
# tremblement est coupé dans les options). Le reste du temps, seulement un peu de fumée claire. Ce
# nœud est posé au bord du cratère. Rien ici ne touche le héros.
class_name EruptionLointaine
extends Node3D

const PAUSE_MIN: float = 14.0
const PAUSE_MAX: float = 22.0
const DUREE: float = 3.4
const TREMBLEMENT: float = 0.1
const COULEUR_GERBE := Color(1.0, 0.5, 0.12)
const COULEUR_CIEL := Color(0.95, 0.3, 0.06)

var attente: float = 5.0
var temps: float = -1.0
var gerbe := CPUParticles3D.new()
var lueur := MeshInstance3D.new()
var materiau_lueur: StandardMaterial3D = null


# Dès la création (et pas dans _ready) : ainsi les deux formes appartiennent tout de suite à ce
# nœud et disparaissent avec lui, même s'il n'entre jamais dans le jeu.
func _init() -> void:
	attente = randf_range(4.0, 9.0)
	_creer_la_lueur()
	_creer_la_gerbe()


# Le ciel qui rougeoie : un grand rond de lumière derrière le volcan, éteint au départ.
func _creer_la_lueur() -> void:
	var carre := QuadMesh.new()
	carre.size = Vector2(46.0, 30.0)
	materiau_lueur = MateriauxEffets.materiau_lumineux(
		MateriauxEffets.image_ronde(), Color(COULEUR_CIEL, 0.0), true, false
	)
	materiau_lueur.disable_fog = true
	lueur.mesh = carre
	lueur.material_override = materiau_lueur
	lueur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lueur.position = Vector3(0.0, 1.0, -7.0)
	lueur.rotation.x = -0.35
	lueur.visible = false
	add_child(lueur)


func _creer_la_gerbe() -> void:
	var goutte := QuadMesh.new()
	goutte.size = Vector2(0.75, 0.75)
	goutte.material = MateriauxEffets.materiau_lumineux(
		MateriauxEffets.image_ronde(), COULEUR_GERBE, true, true
	)
	gerbe.mesh = goutte
	gerbe.emitting = false
	gerbe.amount = 46
	gerbe.lifetime = 2.3
	gerbe.explosiveness = 0.15
	gerbe.direction = Vector3.UP
	gerbe.spread = 24.0
	gerbe.gravity = Vector3(0.0, -7.5, 0.0)
	gerbe.initial_velocity_min = 6.0
	gerbe.initial_velocity_max = 11.5
	gerbe.scale_amount_min = 0.5
	gerbe.scale_amount_max = 1.3
	gerbe.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	gerbe.emission_sphere_radius = 1.4
	add_child(gerbe)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if temps < 0.0:
		attente -= delta
		if attente <= 0.0:
			_commencer()
		return
	temps += delta
	gerbe.emitting = temps < DUREE - 1.4
	# La lueur monte vite, vacille, puis retombe.
	var force := smoothstep(0.0, 0.5, temps) * smoothstep(DUREE, DUREE - 1.8, temps)
	force *= 0.8 + 0.2 * sin(temps * 23.0)
	materiau_lueur.albedo_color.a = 0.55 * force
	if temps >= DUREE:
		temps = -1.0
		attente = randf_range(PAUSE_MIN, PAUSE_MAX)
		lueur.visible = false
		gerbe.emitting = false


func _commencer() -> void:
	temps = 0.0
	lueur.visible = true
	Ressenti.secouer(TREMBLEMENT)
