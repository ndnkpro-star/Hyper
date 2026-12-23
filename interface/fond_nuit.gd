# fond_nuit.gd
# La nuit derrière un écran de choix ou un menu (étape 494, style « Verre ») : un voile de noir fumé
# sur tout l'écran, un peu plus clair en haut. On le pose à la place d'un ColorRect noir ; il arrête
# les clics, comme lui.
# Une nuit profonde cache aussi le HUD dessiné sur le jeu (les nœuds du groupe GROUPE_CACHES : vie,
# statuts, barre du boss, combo), qui sinon se lirait à travers les titres.
class_name FondNuit
extends Control

## À cette part de la hauteur, il a sa couleur du bas.
const PART_DEGRADE: float = 0.46
## À partir de cette force, le HUD est caché derrière elle.
const FORCE_QUI_CACHE: float = 0.7
const GROUPE_CACHES: StringName = &"sous_la_nuit"

# Les nuits affichées en ce moment.
static var _nuits: Array[Node] = []

## 1 = la nuit normale ; moins = on voit mieux le jeu derrière (un dialogue).
@export_range(0.0, 1.0, 0.05) var force: float = 1.0:
	set(valeur):
		force = valeur
		queue_redraw()
		_cacher_le_hud.call_deferred(false)
## Faux : le HUD reste visible derrière cette nuit (menu Pause : on y regarde son or et sa vie).
@export var cache_le_hud: bool = true


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED or what == NOTIFICATION_ENTER_TREE:
		_cacher_le_hud.call_deferred(false)
	elif what == NOTIFICATION_EXIT_TREE:
		_cacher_le_hud(true)


# « partie » : cette nuit quitte le jeu.
func _cacher_le_hud(partie: bool) -> void:
	_nuits.erase(self)
	if not is_inside_tree():
		return
	if not partie and cache_le_hud and is_visible_in_tree() and force >= FORCE_QUI_CACHE:
		_nuits.append(self)
	for noeud in get_tree().get_nodes_in_group(GROUPE_CACHES):
		# (« self_modulate » : leur propre dessin ; la barre du boss anime « modulate ».)
		var dessin := noeud as CanvasItem
		dessin.self_modulate = Color(1.0, 1.0, 1.0, 1.0 if _nuits.is_empty() else 0.0)


func _draw() -> void:
	var haut := Color(StyleVerre.NUIT_HAUT, StyleVerre.NUIT_HAUT.a * force)
	var bas := Color(StyleVerre.NUIT_BAS, StyleVerre.NUIT_BAS.a * force)
	var milieu := size.y * PART_DEGRADE
	draw_polygon(
		PackedVector2Array([
			Vector2.ZERO, Vector2(size.x, 0.0), Vector2(size.x, milieu), Vector2(0.0, milieu),
		]),
		PackedColorArray([haut, haut, bas, bas])
	)
	draw_rect(Rect2(0.0, milieu, size.x, size.y - milieu), bas)
