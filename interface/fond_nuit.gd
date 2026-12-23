# fond_nuit.gd
# La nuit derrière un écran de choix ou un menu (étape 494, style « Verre ») : un voile de noir fumé
# sur tout l'écran, un peu plus clair en haut. On le pose à la place d'un ColorRect noir ; il arrête
# les clics, comme lui.
class_name FondNuit
extends Control

## À cette part de la hauteur, il a sa couleur du bas.
const PART_DEGRADE: float = 0.46

## 1 = la nuit normale ; moins = on voit mieux le jeu derrière (un dialogue).
@export_range(0.0, 1.0, 0.05) var force: float = 1.0:
	set(valeur):
		force = valeur
		queue_redraw()


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)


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
