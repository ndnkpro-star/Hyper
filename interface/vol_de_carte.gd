# vol_de_carte.gd
# La carte choisie VOLE vers le héros (étape 489, demande du 23/12/2026) : elle gonfle un instant,
# puis file vers lui en rétrécissant, le long d'une courbe. À l'arrivée, un éclat de sa couleur, et
# le corps du héros rebondit : il a vraiment reçu quelque chose.
# On prend la carte elle-même à l'écran de choix (qui se referme pendant ce temps), et le jeu
# repart sans attendre. Tout est en temps réel.
class_name VolDeCarte
extends CanvasLayer

## Au-dessus du HUD et des menus, sous le rideau.
const CALQUE: int = 8
## Durées (s) : elle gonfle, puis elle vole.
const DUREE_GONFLE: float = 0.11
const DUREE_VOL: float = 0.34
const ECHELLE_GONFLEE: float = 1.07
const ECHELLE_FIN: float = 0.07
## Sa courbe : elle s'écarte de la ligne droite de cette part de la distance.
const COURBE: float = 0.22
const ANGLE_FIN: float = 0.35
const TAILLE_ECLAT: float = 1.6

var carte: CarteChoix = null
var joueur: Joueur = null
var depart: Vector2 = Vector2.ZERO


# Fait voler la dernière carte choisie (rien si elle n'est plus à l'écran).
static func lancer(heros: Joueur) -> void:
	# (Variant : la carte a pu être supprimée entre-temps.)
	var choisie: Variant = CarteChoix.derniere_choisie
	CarteChoix.derniere_choisie = null
	if not is_instance_valid(choisie) or heros == null:
		return
	var carte_choisie := choisie as CarteChoix
	if not carte_choisie.is_inside_tree():
		return
	var vol := VolDeCarte.new()
	vol.layer = CALQUE
	vol.process_mode = Node.PROCESS_MODE_ALWAYS
	vol.carte = carte_choisie
	vol.joueur = heros
	heros.get_tree().root.add_child(vol)


func _ready() -> void:
	var taille := carte.size
	var place := carte.get_global_rect().get_center() - taille / 2.0
	carte.get_parent().remove_child(carte)
	add_child(carte)
	carte.figer()
	carte.size = taille
	carte.position = place
	carte.pivot_offset = taille / 2.0
	depart = place
	var animation := create_tween().set_ignore_time_scale(true)
	animation.tween_property(carte, "scale", Vector2.ONE * ECHELLE_GONFLEE, DUREE_GONFLE) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	animation.tween_method(_voler, 0.0, 1.0, DUREE_VOL) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	animation.tween_callback(_arriver)


# Une courbe entre son départ et le héros (qui peut bouger : on vise sa place du moment).
func _voler(avance: float) -> void:
	var but := _place_du_heros() - carte.size / 2.0
	var ligne := but - depart
	var milieu := depart + ligne * 0.5 + ligne.orthogonal() * COURBE
	var a := depart.lerp(milieu, avance)
	carte.position = a.lerp(milieu.lerp(but, avance), avance)
	carte.scale = Vector2.ONE * lerpf(ECHELLE_GONFLEE, ECHELLE_FIN, avance)
	carte.rotation = ANGLE_FIN * avance * signf(ligne.x if absf(ligne.x) > 1.0 else 1.0)


func _place_du_heros() -> Vector2:
	var camera := get_viewport().get_camera_3d()
	if camera == null or not is_instance_valid(joueur) or not joueur.is_inside_tree():
		return get_viewport().get_visible_rect().size / 2.0
	return camera.unproject_position(joueur.global_position + Vector3.UP)


func _arriver() -> void:
	if is_instance_valid(joueur) and joueur.is_inside_tree():
		joueur.elastique.rebondir()
		EffetPonctuel.creer(LanceurSort.SCENE_ECLAT_LANCER, joueur.get_parent(),
			joueur.global_position + Vector3.UP, TAILLE_ECLAT, carte.couleur)
	queue_free()
