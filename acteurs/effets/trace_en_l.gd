# trace_en_l.gd
# Le L dessiné au sol avant le saut du Destrier (l'Échiquier, étape 513) : deux bandes dorées, du
# départ au coin, puis du coin à l'arrivée. Elle s'efface toute seule après effacer().
class_name TraceEnL
extends Node3D

const HAUTEUR: float = 0.045
const LARGEUR: float = 0.34
const DUREE_EFFACEMENT: float = 0.25

## Le départ, le coin et l'arrivée (points du monde).
var points: Array[Vector3] = []
var couleur: Color = Color(1.0, 0.8, 0.35)
var materiau := StandardMaterial3D.new()


func _ready() -> void:
	top_level = true
	add_to_group(Ennemi.GROUPE_EFFETS)
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	materiau.albedo_color = Color(couleur, 0.55)
	for i in points.size() - 1:
		_poser_une_bande(points[i], points[i + 1])


func _poser_une_bande(debut: Vector3, fin: Vector3) -> void:
	var sens := fin - debut
	sens.y = 0.0
	var bande := MeshInstance3D.new()
	var forme := BoxMesh.new()
	forme.size = Vector3.ONE
	bande.mesh = forme
	bande.material_override = materiau
	bande.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bande.position = (debut + fin) / 2.0
	bande.position.y = HAUTEUR
	bande.rotation.y = atan2(sens.x, sens.z)
	bande.scale = Vector3(LARGEUR, 0.01, sens.length() + LARGEUR)
	add_child(bande)


func effacer() -> void:
	var fondu := create_tween()
	fondu.tween_property(materiau, "albedo_color:a", 0.0, DUREE_EFFACEMENT)
	fondu.tween_callback(queue_free)
