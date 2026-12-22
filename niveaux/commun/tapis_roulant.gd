# tapis_roulant.gd
# Un tapis roulant de l'Horlogerie (étape 461) : il avance vers son « avant » (-Z), ses flèches
# montrent le sens. Voir SolMouvant pour ce qu'il transporte et la foudre qui l'inverse.
class_name TapisRoulant
extends SolMouvant

const SHADER: Shader = preload("res://systemes/visuel/tapis_roulant.gdshader")
## Écart (m) entre deux flèches (le même que dans le shader).
const PAS_DES_FLECHES: float = 1.3

var largeur: float = 2.6
var longueur: float = 9.0
var decalage: float = 0.0


static func creer(large: float, long: float, rapidite: float) -> TapisRoulant:
	var tapis := TapisRoulant.new()
	tapis.largeur = large
	tapis.longueur = long
	tapis.vitesse = rapidite
	var plan := PlaneMesh.new()
	plan.size = Vector2(large, long)
	tapis._dessiner(plan, SHADER)
	(tapis.get_node(^"Dessin") as Node3D).position.y = HAUTEUR
	tapis.matiere.set_shader_parameter(&"taille", Vector2(large, long))
	return tapis


func contient(point: Vector3) -> bool:
	var ici := to_local(point)
	return absf(ici.x) <= largeur / 2.0 and absf(ici.z) <= longueur / 2.0


func vitesse_au_point(_point: Vector3) -> Vector3:
	return -global_basis.z * vitesse * sens


func places() -> Array[Vector3]:
	var liste: Array[Vector3] = []
	var nombre := ceili(longueur / largeur)
	for i in nombre:
		var long := ((i + 0.5) / nombre - 0.5) * longueur
		var lieu := transform * Vector3(0.0, 0.0, long)
		liste.append(Vector3(lieu.x, lieu.z, largeur * 0.75))
	return liste


func _faire_avancer_le_dessin(delta: float) -> void:
	decalage = fposmod(decalage + vitesse * sens * delta, PAS_DES_FLECHES)
	matiere.set_shader_parameter(&"decalage", decalage)
	matiere.set_shader_parameter(&"sens", sens)


func _gresiller() -> void:
	for i in 3:
		var long := randf_range(-0.4, 0.4) * longueur
		_petit_eclair(Vector3(-largeur * 0.5, 0.15, long),
			Vector3(largeur * 0.5, 0.15, long + randf_range(-0.8, 0.8)))
