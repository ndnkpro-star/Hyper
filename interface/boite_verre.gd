# boite_verre.gd
# La matière de l'interface (étape 494, style « Verre » choisi le 23/12/2026) : une plaque de verre
# fumé aux coins ronds, plus claire en haut qu'en bas, au fin liseré d'or, avec un reflet sous son
# bord du haut. Une teinte (la couleur d'un élément) peut entrer par la gauche, et une 2e par la
# droite (élément combiné).
# C'est une « StyleBox » : on la donne à un panneau ou à une carte, et Godot l'appelle pour dessiner
# le fond. Le dégradé est fait de triangles dont chaque sommet a sa couleur ; le liseré, l'ombre et
# la lueur sont ceux d'une StyleBoxFlat ordinaire, sans centre.
class_name BoiteVerre
extends StyleBox

## Le nombre de points de chaque coin arrondi.
const POINTS_PAR_COIN: int = 7
## La teinte s'efface à cette part de la largeur.
const PART_TEINTE: float = 0.42
const FORCE_TEINTE: float = 0.26

var haut: Color = StyleVerre.VERRE_HAUT
var bas: Color = StyleVerre.VERRE_BAS
var rayon: int = 16
## Les couleurs qui entrent par la gauche et par la droite (transparentes = aucune).
var teinte: Color = Color.TRANSPARENT
var teinte_bis: Color = Color.TRANSPARENT

var _contour := StyleBoxFlat.new()


func _init(coins: int = 16, marges: Vector2 = Vector2(18.0, 16.0)) -> void:
	rayon = coins
	content_margin_left = marges.x
	content_margin_right = marges.x
	content_margin_top = marges.y
	content_margin_bottom = marges.y
	_contour.draw_center = false
	_contour.set_corner_radius_all(coins)
	_contour.corner_detail = POINTS_PAR_COIN
	liserer(StyleVerre.LISERE)


## Appelée une fois au démarrage par l'autoload Ecran : les panneaux du thème deviennent du verre.
## (Le thème lui-même garde un fond uni : c'est ce qu'on voit dans l'éditeur.)
static func installer() -> void:
	var theme := ThemeDB.get_project_theme()
	if theme == null:
		return
	for type: StringName in [&"PanelContainer", &"Panel"]:
		var uni := theme.get_stylebox(&"panel", type)
		var verre := BoiteVerre.new(18)
		for cote: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			verre.set_content_margin(cote, uni.get_content_margin(cote))
		theme.set_stylebox(&"panel", type, verre)


## Le liseré (sa couleur, son épaisseur) et ce qui l'entoure : une ombre, ou une lueur.
func liserer(
	couleur: Color, epaisseur: int = 2, autour: Color = StyleVerre.OMBRE, taille: int = 14
) -> void:
	_contour.border_color = couleur
	_contour.set_border_width_all(epaisseur)
	_contour.shadow_color = autour
	_contour.shadow_size = taille
	# Prévient le panneau qu'il doit se redessiner.
	emit_changed()


# Appelée par Godot : « dessin » est la feuille où l'on dessine, « rect » la place du panneau.
func _draw(dessin: RID, rect: Rect2) -> void:
	if rect.size.x < 4.0 or rect.size.y < 4.0:
		return
	# (Un peu plus petit que le liseré : ses bords sont cachés dessous.)
	var plaque := rect.grow(-1.0)
	var points := _coins_ronds(plaque)
	var couleurs := PackedColorArray()
	for point in points:
		couleurs.append(haut.lerp(bas, (point.y - plaque.position.y) / plaque.size.y))
	_eventail(dessin, points, couleurs)
	if teinte.a > 0.0:
		_teindre(dessin, points, plaque, teinte, false)
	if teinte_bis.a > 0.0:
		_teindre(dessin, points, plaque, teinte_bis, true)
	_contour.draw(dessin, rect)
	_reflet(dessin, rect)


# La couleur qui entre par un côté, et s'efface vers le milieu.
func _teindre(
	dessin: RID, points: PackedVector2Array, plaque: Rect2, couleur: Color, a_droite: bool
) -> void:
	var largeur := plaque.size.x * PART_TEINTE
	var bord := plaque.end.x if a_droite else plaque.position.x
	var fin := bord - largeur if a_droite else bord + largeur
	var bande := PackedVector2Array()
	var couleurs := PackedColorArray()
	for point in points:
		# Les points de l'autre côté sont ramenés là où la teinte finit.
		var x := maxf(point.x, fin) if a_droite else minf(point.x, fin)
		var place := Vector2(x, point.y)
		if x == fin:
			place.y = plaque.position.y if point.y < plaque.get_center().y else plaque.end.y
		if not bande.is_empty() and bande[bande.size() - 1].is_equal_approx(place):
			continue
		bande.append(place)
		var force := FORCE_TEINTE * couleur.a * (1.0 - absf(x - bord) / largeur)
		couleurs.append(Color(couleur, force))
	_eventail(dessin, bande, couleurs)


# Le reflet : un trait clair sous le bord du haut, qui s'efface vers les coins.
func _reflet(dessin: RID, rect: Rect2) -> void:
	var y := rect.position.y + 2.5
	var gauche := rect.position.x + rayon
	var droite := rect.end.x - rayon
	if droite - gauche < 8.0:
		return
	var points := PackedVector2Array([
		Vector2(gauche, y), Vector2(lerpf(gauche, droite, 0.25), y),
		Vector2(lerpf(gauche, droite, 0.75), y), Vector2(droite, y),
	])
	var vide := Color(StyleVerre.REFLET, 0.0)
	var couleurs := PackedColorArray([vide, StyleVerre.REFLET, StyleVerre.REFLET, vide])
	RenderingServer.canvas_item_add_polyline(dessin, points, couleurs, 1.0)


# Les points du contour d'un rectangle aux coins ronds, dans le sens des aiguilles d'une montre.
func _coins_ronds(plaque: Rect2) -> PackedVector2Array:
	var arrondi := minf(rayon - 1.0, minf(plaque.size.x, plaque.size.y) / 2.0)
	var centres := [
		plaque.position + Vector2(arrondi, arrondi),
		Vector2(plaque.end.x - arrondi, plaque.position.y + arrondi),
		plaque.end - Vector2(arrondi, arrondi),
		Vector2(plaque.position.x + arrondi, plaque.end.y - arrondi),
	]
	var points := PackedVector2Array()
	for coin in 4:
		var centre: Vector2 = centres[coin]
		for i in POINTS_PAR_COIN:
			var angle := PI + PI / 2.0 * (coin + i / float(POINTS_PAR_COIN - 1))
			points.append(centre + Vector2.from_angle(angle) * arrondi)
	return points


# Remplit une forme sans creux : des triangles qui partent tous de son premier point.
func _eventail(dessin: RID, points: PackedVector2Array, couleurs: PackedColorArray) -> void:
	if points.size() < 3:
		return
	var triangles := PackedInt32Array()
	for i in range(1, points.size() - 1):
		triangles.append_array([0, i, i + 1])
	RenderingServer.canvas_item_add_triangle_array(dessin, triangles, points, couleurs)
