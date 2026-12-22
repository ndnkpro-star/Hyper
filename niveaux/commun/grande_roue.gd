# grande_roue.gd
# Une grande roue dentée à plat dans le sol de l'Horlogerie (étape 461) : elle emporte en rond ce
# qui est dessus, de plus en plus vite vers le bord. Voir SolMouvant (transport, foudre).
class_name GrandeRoue
extends SolMouvant

const SHADER: Shader = preload("res://systemes/visuel/grande_roue.gdshader")
## Le creux sombre autour des dents (m).
const BORD: float = 0.25

var rayon: float = 3.0
var angle: float = 0.0


# « rapidite » : la vitesse (m/s) au bord de la roue.
static func creer(taille: float, rapidite: float) -> GrandeRoue:
	var roue := GrandeRoue.new()
	roue.rayon = taille
	roue.vitesse = rapidite
	var disque := CylinderMesh.new()
	disque.top_radius = taille + BORD
	disque.bottom_radius = taille + BORD
	disque.height = HAUTEUR
	disque.radial_segments = 40
	disque.rings = 0
	disque.cap_bottom = false
	roue._dessiner(disque, SHADER)
	(roue.get_node(^"Dessin") as Node3D).position.y = HAUTEUR / 2.0
	roue.matiere.set_shader_parameter(&"rayon", taille)
	return roue


func contient(point: Vector3) -> bool:
	var ici := point - global_position
	return ici.x * ici.x + ici.z * ici.z <= rayon * rayon


# cross() : à angle droit du rayon, donc dans le sens où tourne la roue.
func vitesse_au_point(point: Vector3) -> Vector3:
	var ici := Vector3(point.x - global_position.x, 0.0, point.z - global_position.z)
	return Vector3.UP.cross(ici) * (vitesse / rayon) * sens


func places() -> Array[Vector3]:
	return [Vector3(position.x, position.z, rayon + BORD)]


func _faire_avancer_le_dessin(delta: float) -> void:
	angle = fposmod(angle + vitesse / rayon * sens * delta, TAU)
	matiere.set_shader_parameter(&"angle", angle)


func _gresiller() -> void:
	for i in 4:
		var cote := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + randf() * 0.6) / 4.0) * rayon
		_petit_eclair(Vector3(0.0, 0.15, 0.0), cote + Vector3(0.0, 0.15, 0.0))
