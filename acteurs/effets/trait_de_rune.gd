# trait_de_rune.gd
# L'inscription de runes au sol entre un pylône et l'Écho des Ruines (étape 593, demande du
# 28/12/2026) : purement décorative, elle ne blesse pas et ne bloque rien.
# Elle se grave depuis le pylône quand il apparaît, suit le boss partout où il va, et quand le
# pylône est détruit elle brûle d'un bout à l'autre, jusqu'au boss, puis disparaît.
# Chaque pylône pose la sienne (StatueEcho), aussi sur les téléphones de la coop.
class_name TraitDeRune
extends MeshInstance3D

const LARGEUR: float = 0.9
const HAUTEUR: float = 0.075
# Il commence et s'arrête à cette distance (m) du centre du pylône et du boss.
const PIED_DU_PYLONE: float = 0.7
const PIED_DU_BOSS: float = 0.9
const DUREE_GRAVURE: float = 0.7
const DUREE_BRULURE: float = 0.3
# Sous les ronds rouges des attaques, au-dessus des ombres et des traces du décor.
const PRIORITE: int = -12

var pylone: StatueEcho = null
var boss: Node3D = null
var matiere: ShaderMaterial = null
var depart: Vector3 = Vector3.ZERO
var avance: float = 0.0
var brule: float = 0.0


static func relier(scene: PackedScene, le_pylone: StatueEcho, le_boss: Node3D) -> TraitDeRune:
	if scene == null or le_boss == null or not le_pylone.is_inside_tree():
		return null
	var nouveau := scene.instantiate() as TraitDeRune
	nouveau.pylone = le_pylone
	nouveau.boss = le_boss
	nouveau.visible = false
	le_pylone.get_parent().add_child(nouveau)
	return nouveau


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# (Une copie : chaque trait a sa longueur.)
	matiere = material_override.duplicate() as ShaderMaterial
	matiere.render_priority = PRIORITE
	matiere.set_shader_parameter(&"largeur", LARGEUR)
	material_override = matiere


func _process(delta: float) -> void:
	if not is_instance_valid(boss) or not boss.is_inside_tree():
		queue_free()
		return
	var debout := is_instance_valid(pylone) and pylone.etat != Ennemi.Etat.MORT
	if debout:
		depart = pylone.global_position
		avance = minf(avance + delta / DUREE_GRAVURE, 1.0)
	else:
		brule += delta / DUREE_BRULURE
		if brule >= 1.0:
			queue_free()
			return
	_se_placer()


# Du pied du pylône aux pieds du boss (là où on le voit : entre deux pas de physique).
func _se_placer() -> void:
	var arrivee := boss.get_global_transform_interpolated().origin
	var vers := Vector3(arrivee.x - depart.x, 0.0, arrivee.z - depart.z)
	var longueur := vers.length() - PIED_DU_PYLONE - PIED_DU_BOSS
	visible = longueur > 0.4
	if not visible:
		return
	var sens := vers.normalized()
	var milieu := depart + sens * (PIED_DU_PYLONE + longueur / 2.0) + Vector3.UP * HAUTEUR
	var travers := Vector3.UP.cross(sens)
	global_transform = Transform3D(Basis(travers * LARGEUR, Vector3.UP, sens * longueur), milieu)
	matiere.set_shader_parameter(&"longueur", longueur)
	matiere.set_shader_parameter(&"avance", avance)
	matiere.set_shader_parameter(&"brule", brule)
