# silhouette_remanente.gd
# Une SILHOUETTE du héros (étape 435, idées 2b et 10b de docs/EFFETS_SORTS.md) : une image figée
# de son modèle à cet instant, d'une couleur unie qui brille (violet de la Surcharge, de la
# foudre...), laissée derrière lui pendant qu'il court ; elle pâlit et rétrécit, puis s'éteint.
# - SilhouetteRemanente.laisser(modele, couleur) la pose (null s'il y en a déjà trop).
# - Chaque appareil fait les siennes pour SON affichage (son héros, ou la copie d'un coéquipier :
#   Coequipier) : rien ne passe par le réseau.
# Étape 550 (l'image coupée des iPhone) : avant, la pose était « cuite » dans une forme neuve
# (bake_mesh_from_current_skeleton_pose). Pour cela, Godot RELIT la forme du héros dans la mémoire
# de la puce graphique : une trentaine de lectures par silhouette, 22 silhouettes par seconde
# pendant le Coup de grâce, et tout s'arrête à chaque lecture. Maintenant, rien n'est relu :
# la silhouette montre la MÊME forme que le héros, avec une copie de ses os (PoseFigee).
# Et on n'en fabrique plus à chaque fois : les mêmes (10 au plus par modèle) resservent.
class_name SilhouetteRemanente
extends Node3D

## Au plus tant de silhouettes à la fois pour un modèle.
const NOMBRE_MAX: int = 10
## Durée de vie (s) d'une silhouette, par défaut.
const DUREE: float = 0.35
## Taille (× celle du héros) d'une silhouette au moment où elle s'efface.
const TAILLE_FIN: float = 0.85
## Le centre de la silhouette, où elle rétrécit : à tant (m) au-dessus des pieds.
const HAUTEUR_CENTRE: float = 0.8
## Où un modèle garde les siennes (elles disparaissent avec lui).
const META_RESERVE: StringName = &"silhouettes"

# Le matériau de base (gardé par GardeMateriaux), copié pour chaque silhouette (qui pâlit seule).
static var _materiau_base: StandardMaterial3D = null

var materiau: StandardMaterial3D = null
var temps: float = 0.0
var duree: float = DUREE
var opacite: float = 0.5
# Une copie par forme du modèle, dans le même ordre.
var copies: Array[PoseFigee] = []


# Laisse une silhouette du « modele », de cette couleur (son « a » = l'opacité au départ).
# « duree_vie » : le temps (s) qu'elle met à s'effacer.
static func laisser(
	modele: ModeleAnime, couleur: Color, duree_vie: float = DUREE
) -> SilhouetteRemanente:
	if modele == null or not is_instance_valid(modele) or not modele.is_visible_in_tree():
		return null
	var silhouette := _une_libre(modele)
	if silhouette != null:
		silhouette._montrer(modele, couleur, maxf(duree_vie, 0.05))
	return silhouette


# Une silhouette éteinte de ce modèle, ou une neuve (null : elles servent toutes).
static func _une_libre(modele: ModeleAnime) -> SilhouetteRemanente:
	var reserve: Array = modele.get_meta(META_RESERVE, [])
	for noeud: Node3D in reserve:
		if not noeud.visible:
			return noeud as SilhouetteRemanente
	if reserve.size() >= NOMBRE_MAX:
		return null
	var neuve := SilhouetteRemanente.new()
	neuve.name = "SilhouetteRemanente"
	neuve.materiau = _nouveau_materiau()
	neuve.top_level = true
	neuve.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# (Elle s'efface même si le héros est figé par une scène.)
	neuve.process_mode = Node.PROCESS_MODE_PAUSABLE
	modele.add_child(neuve)
	reserve.append(neuve)
	modele.set_meta(META_RESERVE, reserve)
	return neuve


static func _nouveau_materiau() -> StandardMaterial3D:
	if _materiau_base == null:
		_materiau_base = StandardMaterial3D.new()
		_materiau_base.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_materiau_base.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_materiau_base.disable_receive_shadows = true
		GardeMateriaux.garder(_materiau_base)
	return _materiau_base.duplicate() as StandardMaterial3D


func _process(delta: float) -> void:
	temps += delta
	var part := clampf(temps / duree, 0.0, 1.0)
	materiau.albedo_color.a = opacite * (1.0 - part)
	scale = Vector3.ONE * lerpf(1.0, TAILLE_FIN, part)
	if part >= 1.0:
		visible = false
		set_process(false)


func _montrer(modele: ModeleAnime, couleur: Color, duree_vie: float) -> void:
	temps = 0.0
	duree = duree_vie
	opacite = couleur.a
	materiau.albedo_color = couleur
	scale = Vector3.ONE
	global_position = modele.global_position + Vector3.UP * HAUTEUR_CENTRE
	visible = true
	set_process(true)
	for i in modele.formes.size():
		if i >= copies.size():
			var neuve := PoseFigee.new()
			neuve.material_override = materiau
			neuve.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(neuve)
			copies.append(neuve)
		copies[i].prendre(modele.formes[i])
