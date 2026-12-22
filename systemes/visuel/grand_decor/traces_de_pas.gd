# traces_de_pas.gd
# Les traces de pas du héros dans la neige du Glacier (étape 451, idée 24) : une empreinte tous les
# 60 cm, un pied puis l'autre, qui s'efface en quelques secondes. Toutes les empreintes sont une
# seule forme répétée (MultiMesh) : un seul dessin par image. Quand toutes ont servi, la plus
# vieille est réutilisée.
class_name TracesDePas
extends Node3D

const NOMBRE: int = 44
## Distance (m) entre deux empreintes, écart des pieds, et durée (s) d'une empreinte.
const PAS: float = 0.6
const ECART_PIEDS: float = 0.17
const DUREE: float = 9.0
## On rafraîchit la transparence des empreintes tant de fois par seconde (c'est assez).
const RYTHME: float = 0.12
const COULEUR := Color(0.32, 0.5, 0.78, 0.55)

static var _materiau: StandardMaterial3D = null

## La hauteur du sol de la salle.
var hauteur: float = 0.0
var empreintes := MultiMesh.new()
var ages := PackedFloat32Array()
var suivante: int = 0
var pied: float = 1.0
var dernier := Vector3.INF
var attente: float = 0.0


func _ready() -> void:
	empreintes.transform_format = MultiMesh.TRANSFORM_3D
	empreintes.use_colors = true
	empreintes.mesh = _forme()
	empreintes.instance_count = NOMBRE
	ages.resize(NOMBRE)
	ages.fill(DUREE)
	for i in NOMBRE:
		empreintes.set_instance_color(i, Color(COULEUR, 0.0))
		empreintes.set_instance_transform(i, Transform3D(Basis(), Vector3(0.0, -50.0, 0.0)))
	var dessin := MultiMeshInstance3D.new()
	dessin.multimesh = empreintes
	dessin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Les empreintes bougent : on dit à Godot où elles peuvent être, sinon il les croit loin.
	dessin.custom_aabb = AABB(Vector3(-60.0, -2.0, -60.0), Vector3(120.0, 4.0, 120.0))
	add_child(dessin)


func _physics_process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_marquer()
	attente -= delta
	if attente <= 0.0:
		_effacer(RYTHME - attente)
		attente = RYTHME


# Une empreinte de plus si le héros a assez marché (au sol : ni en vol, ni en roulade).
func _marquer() -> void:
	var joueur := get_tree().get_first_node_in_group(&"joueur") as Joueur
	if joueur == null or joueur.pilote != null:
		return
	var ici := to_local(joueur.global_position)
	if dernier == Vector3.INF or ici.distance_to(dernier) > 3.0:
		dernier = ici
		return
	var chemin := Vector3(ici.x - dernier.x, 0.0, ici.z - dernier.z)
	if chemin.length() < PAS or absf(ici.y - hauteur) > 0.6:
		return
	dernier = ici
	var sens := chemin.normalized()
	var cote := Vector3(-sens.z, 0.0, sens.x) * ECART_PIEDS * pied
	pied = -pied
	var place := Transform3D(Basis(Vector3.UP.cross(sens), Vector3.UP, sens),
		Vector3(ici.x, hauteur + 0.02, ici.z) + cote)
	empreintes.set_instance_transform(suivante, place)
	empreintes.set_instance_color(suivante, COULEUR)
	ages[suivante] = 0.0
	suivante = (suivante + 1) % NOMBRE


func _effacer(ecoule: float) -> void:
	for i in NOMBRE:
		if ages[i] >= DUREE:
			continue
		ages[i] += ecoule
		var reste := clampf(1.0 - ages[i] / DUREE, 0.0, 1.0)
		empreintes.set_instance_color(i, Color(COULEUR, COULEUR.a * minf(1.0, reste * 2.0)))


# L'empreinte d'une botte : une semelle et un talon (vers +Z = l'avant).
static func _forme() -> ArrayMesh:
	if _materiau == null:
		_materiau = StandardMaterial3D.new()
		_materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_materiau.vertex_color_use_as_albedo = true
		_materiau.vertex_color_is_srgb = true
		_materiau.render_priority = -18
	var formes := FormesDecor.new()
	for morceau: Vector3 in [Vector3(0.09, 0.15, 0.09), Vector3(0.075, 0.07, -0.13)]:
		var centre := Vector3(0.0, 0.0, morceau.z)
		for i in 8:
			var a := Vector2.from_angle(TAU * i / 8.0) * Vector2(morceau.x, morceau.y)
			var b := Vector2.from_angle(TAU * (i + 1) / 8.0) * Vector2(morceau.x, morceau.y)
			formes.triangle(centre, centre + Vector3(a.x, 0.0, a.y), centre + Vector3(b.x, 0.0,
					b.y),
				Vector3.UP, Color.WHITE)
	return formes.fermer(_materiau)
