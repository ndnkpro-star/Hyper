# boutons_elastiques.gd
# Tous les boutons des menus sont ÉLASTIQUES (étape 489, demande du 23/12/2026) : ils s'écrasent
# sous le doigt (plus bas, à peine moins larges), et rebondissent quand on les relâche.
# Un seul nœud pour tout le jeu, gardé par l'autoload Ecran : il écoute les nœuds qui arrivent et
# s'occupe de chaque bouton. Un nouveau menu n'a rien à faire.
# (Les cartes ont leur propre rebond : CarteChoix ; les boutons ronds du tactile aussi :
# CommandesTactiles.)
class_name BoutonsElastiques
extends Node

## Écrasé : ce que le bouton perd en hauteur (part), et en largeur (pixels au plus de chaque côté :
## un bouton très large ne doit pas rétrécir de partout).
const PART_HAUTEUR: float = 0.12
const PART_LARGEUR: float = 0.06
const LARGEUR_MAX: float = 14.0
## Durées (s, en temps réel) de l'écrasement et du rebond.
const DUREE_APPUI: float = 0.07
const DUREE_REBOND: float = 0.45
const META_ANIMATION: StringName = &"elastique"


func _ready() -> void:
	get_tree().node_added.connect(_quand_noeud_ajoute)


func _quand_noeud_ajoute(noeud: Node) -> void:
	var bouton := noeud as BaseButton
	if bouton == null or bouton.button_down.is_connected(_ecraser.bind(bouton)):
		return
	bouton.button_down.connect(_ecraser.bind(bouton))
	bouton.button_up.connect(_relacher.bind(bouton))


func _ecraser(bouton: BaseButton) -> void:
	# Il rétrécit vers son milieu.
	bouton.pivot_offset = bouton.size / 2.0
	var part := minf(PART_LARGEUR, LARGEUR_MAX * 2.0 / maxf(bouton.size.x, 1.0))
	var animation := _nouvelle_animation(bouton)
	animation.tween_property(bouton, "scale", Vector2(1.0 - part, 1.0 - PART_HAUTEUR), DUREE_APPUI) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _relacher(bouton: BaseButton) -> void:
	if not bouton.is_inside_tree():
		return
	var animation := _nouvelle_animation(bouton)
	animation.tween_property(bouton, "scale", Vector2.ONE, DUREE_REBOND) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


# Une seule animation à la fois par bouton ; en temps réel (le jeu peut être au ralenti).
func _nouvelle_animation(bouton: BaseButton) -> Tween:
	if bouton.has_meta(META_ANIMATION):
		var ancienne := bouton.get_meta(META_ANIMATION) as Tween
		if ancienne != null and ancienne.is_valid():
			ancienne.kill()
	var animation := bouton.create_tween().set_ignore_time_scale(true)
	bouton.set_meta(META_ANIMATION, animation)
	return animation
