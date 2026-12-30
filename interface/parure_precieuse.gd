# parure_precieuse.gd
# La PARURE d'une carte précieuse (étape 616, demande du 30/12/2026) : celle d'un OBJET RARE. On
# doit la reconnaître au premier coup d'œil parmi les autres :
# - un verre ambré, et un liseré d'or plus épais, qui luit ;
# - un second cadre d'or, très fin, dont les coins sont creusés comme ceux d'un écrin, avec une
#   petite pierre dans chacun ;
# - une pierre taillée, de la couleur de l'objet, sertie au milieu du bord du haut ;
# - une étincelle qui court sans arrêt le long du liseré ;
# - des rayons d'or qui tournent lentement derrière l'emoji, dans un double anneau.
# Tout est dessiné par la carte elle-même (CarteChoix, « precieuse »), avec ces fonctions
# « static » ; « temps » est en secondes (temps réel : les menus s'ouvrent jeu en pause).
class_name ParurePrecieuse
extends RefCounted

const VERRE_HAUT := Color(0.235, 0.176, 0.094, 0.93)
const VERRE_BAS := Color(0.078, 0.059, 0.043, 0.96)
const OR_CLAIR := Color(1.0, 0.93, 0.72)
const LUEUR := Color(0.96, 0.74, 0.32, 0.34)
## Le second cadre : sa distance au bord et le creux de ses coins (carte normale, compacte).
const RETRAIT: float = 8.0
const RETRAIT_COMPACT: float = 6.0
const CREUX: float = 13.0
const CREUX_COMPACT: float = 9.0
const POINTS_DU_CREUX: int = 6
## La pierre du haut (demi-largeur, demi-hauteur), et celles des coins.
const PIERRE := Vector2(15.0, 9.0)
const PIERRE_COMPACTE := Vector2(11.0, 7.0)
const PETITE_PIERRE: float = 3.6
## L'étincelle : le temps (s) d'un tour complet, la longueur de sa traîne (pixels), ses morceaux.
const DUREE_DU_TOUR: float = 4.2
const TRAINE: float = 120.0
const MORCEAUX: int = 12
## Les rayons derrière l'emoji.
const RAYONS: int = 14
const TOUR_DES_RAYONS: float = 26.0


## Le cadre fin, les pierres et l'étincelle d'une carte de cette taille (« coins » : l'arrondi).
static func dessiner(
	toile: CanvasItem, taille: Vector2, coins: float, couleur: Color, compacte: bool, temps: float
) -> void:
	var retrait := RETRAIT_COMPACT if compacte else RETRAIT
	var creux := CREUX_COMPACT if compacte else CREUX
	var cadre := Rect2(Vector2.ZERO, taille).grow(-retrait)
	toile.draw_polyline(_cadre_creuse(cadre, creux), Color(StyleVerre.DORE, 0.5), 1.0, true)
	for coin: Vector2 in [
		cadre.position, Vector2(cadre.end.x, cadre.position.y),
		cadre.end, Vector2(cadre.position.x, cadre.end.y),
	]:
		# (Un peu vers le milieu de la carte : dans le creux, sans toucher le liseré arrondi.)
		var place := coin + (taille / 2.0 - coin).sign() * 3.0
		_losange(toile, place, Vector2.ONE * PETITE_PIERRE, StyleVerre.DORE)
	_etincelle(toile, taille, coins, temps)
	_pierre(toile, Vector2(taille.x / 2.0, 1.0), PIERRE_COMPACTE if compacte else PIERRE, couleur,
		temps)


## Les rayons d'or et le double anneau du médaillon (sous l'emoji).
static func dessiner_medaillon(
	toile: CanvasItem, centre: Vector2, rayon: float, temps: float
) -> void:
	var tour := TAU * fmod(temps / TOUR_DES_RAYONS, 1.0)
	for i in RAYONS:
		var angle := tour + TAU * i / float(RAYONS)
		var demi := TAU / RAYONS * 0.22
		# (Un rayon sur deux est plus long.)
		var bout := rayon * (1.2 if i % 2 == 0 else 1.1)
		toile.draw_primitive(
			PackedVector2Array([
				centre + Vector2.from_angle(angle - demi) * rayon * 0.35,
				centre + Vector2.from_angle(angle) * bout,
				centre + Vector2.from_angle(angle + demi) * rayon * 0.35,
			]),
			PackedColorArray([
				Color(StyleVerre.DORE, 0.34), Color(OR_CLAIR, 0.1), Color(StyleVerre.DORE, 0.34),
			]),
			PackedVector2Array())
	toile.draw_arc(centre, rayon - 5.0, 0.0, TAU, 40, Color(StyleVerre.DORE, 0.55), 1.0, true)


# Un rectangle dont les coins sont creusés en arc de cercle (le contour se referme).
static func _cadre_creuse(cadre: Rect2, creux: float) -> PackedVector2Array:
	var coins := [
		cadre.position, Vector2(cadre.end.x, cadre.position.y),
		cadre.end, Vector2(cadre.position.x, cadre.end.y),
	]
	var points := PackedVector2Array()
	for i in 4:
		# L'arc est autour du coin lui-même : il part du bord d'avant et rejoint le bord suivant.
		var debut := PI / 2.0 + PI / 2.0 * i
		for j in POINTS_DU_CREUX + 1:
			var angle := debut - PI / 2.0 * j / float(POINTS_DU_CREUX)
			points.append((coins[i] as Vector2) + Vector2.from_angle(angle) * creux)
	points.append(points[0])
	return points


static func _losange(toile: CanvasItem, centre: Vector2, demi: Vector2, couleur: Color) -> void:
	toile.draw_colored_polygon(PackedVector2Array([
		centre + Vector2(0.0, -demi.y), centre + Vector2(demi.x, 0.0),
		centre + Vector2(0.0, demi.y), centre + Vector2(-demi.x, 0.0),
	]), couleur)


# La pierre sertie : un losange d'or, la pierre dedans en quatre facettes, et un éclat qui bat.
static func _pierre(
	toile: CanvasItem, centre: Vector2, demi: Vector2, couleur: Color, temps: float
) -> void:
	_losange(toile, centre, demi + Vector2(4.5, 3.5), Color(StyleVerre.SOMBRE, 1.0))
	_losange(toile, centre, demi + Vector2(3.0, 2.2), StyleVerre.DORE)
	var bords := [
		centre + Vector2(0.0, -demi.y), centre + Vector2(demi.x, 0.0),
		centre + Vector2(0.0, demi.y), centre + Vector2(-demi.x, 0.0),
	]
	var pleine := Color(couleur, 1.0)
	var facettes := [
		pleine.lightened(0.45), pleine.darkened(0.12), pleine.darkened(0.42), pleine.lightened(0.12),
	]
	for i in 4:
		# (La première facette est en haut à droite : la lumière vient de là.)
		toile.draw_colored_polygon(
			PackedVector2Array([centre, bords[i], bords[(i + 1) % 4]]), facettes[i])
	var eclat := pow(maxf(sin(temps * 1.9), 0.0), 6.0)
	if eclat > 0.02:
		_etoile(toile, centre + demi * Vector2(0.28, -0.38), 9.0 * eclat, Color(1.0, 1.0, 1.0, eclat))


# Une petite étoile à quatre branches fines.
static func _etoile(toile: CanvasItem, centre: Vector2, rayon: float, couleur: Color) -> void:
	var points := PackedVector2Array()
	for i in 8:
		var loin := rayon if i % 2 == 0 else rayon * 0.2
		points.append(centre + Vector2.from_angle(PI / 4.0 * i) * loin)
	if rayon >= 1.0:
		toile.draw_colored_polygon(points, couleur)


# L'étincelle qui court le long du liseré, et sa traîne qui s'efface.
static func _etincelle(toile: CanvasItem, taille: Vector2, coins: float, temps: float) -> void:
	var longueur := _longueur_du_bord(taille, coins)
	var tete := fmod(temps / DUREE_DU_TOUR, 1.0) * longueur
	var points := PackedVector2Array()
	var couleurs := PackedColorArray()
	for i in MORCEAUX + 1:
		var part := i / float(MORCEAUX)
		points.append(_point_du_bord(tete - TRAINE * (1.0 - part), taille, coins))
		couleurs.append(Color(OR_CLAIR, part * part))
	toile.draw_polyline_colors(points, couleurs, 3.0, true)
	_etoile(toile, points[MORCEAUX], 7.0, Color(1.0, 1.0, 1.0, 0.9))


static func _longueur_du_bord(taille: Vector2, coins: float) -> float:
	return 2.0 * (taille.x + taille.y - 4.0 * coins) + TAU * coins


# Le point du bord arrondi à cette distance du coin en haut à gauche, dans le sens des aiguilles
# d'une montre.
static func _point_du_bord(distance: float, taille: Vector2, coins: float) -> Vector2:
	var reste := fposmod(distance, _longueur_du_bord(taille, coins))
	var dedans := Rect2(Vector2.ZERO, taille).grow(-coins)
	var centres := [
		Vector2(dedans.end.x, dedans.position.y), dedans.end,
		Vector2(dedans.position.x, dedans.end.y), dedans.position,
	]
	for i in 4:
		var vers := Vector2.RIGHT.rotated(PI / 2.0 * i)
		var droit := dedans.size.x if i % 2 == 0 else dedans.size.y
		var dehors := vers.rotated(-PI / 2.0) * coins
		if reste <= droit:
			return (centres[i] as Vector2) + dehors - vers * (droit - reste)
		reste -= droit
		var arc := PI / 2.0 * coins
		if reste <= arc:
			return (centres[i] as Vector2) + dehors.rotated(reste / maxf(coins, 0.01))
		reste -= arc
	return dedans.position
