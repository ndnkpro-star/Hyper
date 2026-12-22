# projecteur.gd
# Un projecteur du Cirque des cauchemars (étape 465, posé par RegleProjecteurs) : un rond de
# lumière qui se promène lentement dans la salle. Celui qui est dedans est la VEDETTE : ses coups
# font 30 % de dégâts en plus. C'est vrai pour le héros et ses alliés... et pour les ennemis.
class_name Projecteur
extends Node3D

const GROUPE: StringName = &"projecteurs"
const VEDETTE: Statut = preload("res://donnees/statuts/vedette.tres")
const SHADER_SOL: Shader = preload("res://systemes/visuel/projecteur_sol.gdshader")
const SHADER_FAISCEAU: Shader = preload("res://systemes/visuel/projecteur_faisceau.gdshader")
## On regarde qui est dans la lumière tant de fois par seconde.
const INTERVALLE: float = 0.2
## Le faisceau : sa longueur (m), le rayon de la lampe, et de combien il penche vers le fond.
const LONGUEUR: float = 9.0
const RAYON_LAMPE: float = 0.3
const PENTE := Vector3(0.16, 1.0, -0.34)
## Le projecteur s'arrête un peu entre deux promenades (s).
const PAUSE: float = 0.8
const HAUTEUR: float = 0.035

var rayon: float = 2.5
var vitesse: float = 1.5
var sols: Array[Rect2] = []
var hasard := RandomNumberGenerator.new()
var cible := Vector3.ZERO
var pause: float = 0.0
var avant_controle: float = 0.0


static func creer(large: float, rapidite: float, lieux: Array[Rect2], graine: int) -> Projecteur:
	var projecteur := Projecteur.new()
	projecteur.rayon = large
	projecteur.vitesse = rapidite
	projecteur.sols = lieux
	projecteur.hasard.seed = graine
	projecteur.position = projecteur._un_lieu()
	projecteur.cible = projecteur._un_lieu()
	projecteur._dessiner()
	return projecteur


func _ready() -> void:
	add_to_group(GROUPE)


## Vrai si ce point est dans le rond de lumière (la hauteur ne compte pas).
func eclaire(point: Vector3) -> bool:
	var ecart := point - global_position
	return Vector2(ecart.x, ecart.z).length() <= rayon


func _physics_process(delta: float) -> void:
	_se_promener(delta)
	avant_controle -= delta
	if avant_controle > 0.0:
		return
	avant_controle = INTERVALLE
	for groupe: StringName in [&"joueur", Ennemi.GROUPE_ALLIES, &"ennemis"]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			var corps := noeud as Node3D
			if corps != null and eclaire(corps.global_position):
				_mettre_en_vedette(corps)


func _se_promener(delta: float) -> void:
	if pause > 0.0:
		pause -= delta
		return
	position = position.move_toward(cible, vitesse * delta)
	if position.is_equal_approx(cible):
		cible = _un_lieu()
		pause = PAUSE


func _mettre_en_vedette(corps: Node3D) -> void:
	var statuts := corps.get(&"statuts") as Statuts
	if statuts != null:
		statuts.appliquer(VEDETTE, null)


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
		Basis(Vector3.RIGHT, PENTE, Vector3.BACK), PENTE * LONGUEUR * 0.5 + Vector3.UP * HAUTEUR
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
