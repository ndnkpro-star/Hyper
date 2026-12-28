# coupe_ecran.gd
# L'ÉCRAN COUPÉ EN DEUX (étape 582, le sabre géant du Ten-Chi-Jin) : l'image s'assombrit un clin
# d'œil, un fil de lumière traverse tout l'écran, reste un instant suspendu, puis s'ouvre en deux
# et disparaît. C'est ce silence qui dit « c'est déjà tranché ».
#   CoupeEcran.jouer(depuis, lieu, couleur)  ->  lieu : le point du jeu que le fil traverse.
# Les durées sont en temps réel : le ralenti du coup ne les change pas. Tout est fait en code.
class_name CoupeEcran
extends CanvasLayer

## Sous les grands textes (TexteEcran) et les menus.
const COUCHE: int = 4
const SOMBRE: float = 0.42
const DUREE_TRAIT: float = 0.06
const DUREE_SUSPENS: float = 0.1
const DUREE_OUVERTURE: float = 0.2
## Le fil penche un peu (degrés).
const PENTE: float = -5.0

var fond := ColorRect.new()
var fils: Array[Polygon2D] = []


static func jouer(depuis: Node, lieu: Vector3, couleur: Color) -> void:
	if depuis == null or not depuis.is_inside_tree():
		return
	var camera := depuis.get_viewport().get_camera_3d()
	if camera == null or camera.is_position_behind(lieu):
		return
	var coupe := CoupeEcran.new()
	coupe.layer = COUCHE
	depuis.get_tree().root.add_child(coupe)
	coupe._trancher(camera.unproject_position(lieu), couleur)


func _trancher(centre: Vector2, couleur: Color) -> void:
	fond.color = Color(0.0, 0.0, 0.02, 0.0)
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fond)
	var demi := get_viewport().get_visible_rect().size.length()
	# Deux moitiés du même fil : elles s'écartent à la fin.
	for sens: float in [-1.0, 1.0]:
		var fil := Polygon2D.new()
		fil.polygon = PackedVector2Array([
			Vector2(-demi, 0.0), Vector2(0.0, -4.0), Vector2(demi, 0.0), Vector2(0.0, 4.0),
		])
		fil.color = Color.WHITE.lerp(couleur, 0.12)
		fil.position = centre
		fil.rotation_degrees = PENTE
		fil.scale = Vector2(0.0, 1.0)
		add_child(fil)
		fils.append(fil)
		_animer_un_fil(fil, sens)
	var ombre := create_tween().set_ignore_time_scale(true)
	ombre.tween_property(fond, "color:a", SOMBRE, 0.03)
	ombre.tween_interval(DUREE_TRAIT + DUREE_SUSPENS)
	ombre.tween_property(fond, "color:a", 0.0, DUREE_OUVERTURE)
	ombre.tween_callback(queue_free)


func _animer_un_fil(fil: Polygon2D, sens: float) -> void:
	var ecart := Vector2(0.0, 26.0 * sens).rotated(fil.rotation)
	var animation := create_tween().set_ignore_time_scale(true)
	animation.tween_property(fil, "scale", Vector2.ONE, DUREE_TRAIT) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	animation.tween_interval(DUREE_SUSPENS)
	animation.tween_property(fil, "position", fil.position + ecart, DUREE_OUVERTURE * 0.8) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	animation.parallel().tween_property(fil, "color:a", 0.0, DUREE_OUVERTURE * 0.8)
