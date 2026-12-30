# parure_carte.gd
# La PARURE de toutes les cartes du jeu (étape 620, demande du 30/12/2026 : « que toutes les cartes
# soient comme ça », sans effet doré ni pierre au sommet) :
# - un second cadre très fin, dont les coins sont creusés comme ceux d'un écrin ;
# - une petite pierre dans chaque creux, de la couleur de la carte (son élément) ;
# - derrière l'emoji, des rayons très doux de cette couleur, dans un double anneau.
# Rien ne bouge : une liste de cent cartes ne coûte rien de plus qu'avant. Une carte d'objet RARE a
# la sienne, bien plus riche (ParurePrecieuse), qui se sert des mêmes outils.
# Tout est dessiné par la carte elle-même (CarteChoix), avec ces fonctions « static ».
class_name ParureCarte
extends RefCounted

## Le second cadre : sa distance au bord et le creux de ses coins (carte normale, compacte).
const RETRAIT: float = 8.0
const RETRAIT_COMPACT: float = 6.0
const CREUX: float = 13.0
const CREUX_COMPACT: float = 9.0
const POINTS_DU_CREUX: int = 6
const PETITE_PIERRE: float = 3.6
## Les rayons derrière l'emoji.
const RAYONS: int = 14


## Le cadre fin et ses quatre pierres, sur une carte de cette taille.
static func dessiner(
	toile: CanvasItem, taille: Vector2, couleur: Color, compacte: bool
) -> void:
	var claire := Color(couleur, 1.0).lerp(Color.WHITE, 0.35)
	poser_le_cadre(toile, taille, compacte, Color(claire, 0.34), 1.0)
	for coin in coins(taille, compacte):
		losange(toile, coin, Vector2.ONE * PETITE_PIERRE, Color(claire, 0.9))


## Les rayons et le second anneau du médaillon (sous l'emoji).
static func dessiner_medaillon(
	toile: CanvasItem, centre: Vector2, rayon: float, couleur: Color
) -> void:
	var pleine := Color(couleur, 1.0)
	poser_les_rayons(toile, centre, rayon * 0.35, rayon * 0.92, RAYONS, 0.0,
		Color(pleine, 0.3), Color(pleine, 0.0))
	toile.draw_arc(centre, rayon - 5.0, 0.0, TAU, 40, Color(pleine.lerp(Color.WHITE, 0.4), 0.42),
		1.0, true)


# --- Les outils (aussi pour ParurePrecieuse) ---------------------------------------------------

static func poser_le_cadre(
	toile: CanvasItem, taille: Vector2, compacte: bool, couleur: Color, epaisseur: float
) -> void:
	var cadre := Rect2(Vector2.ZERO, taille).grow(-(RETRAIT_COMPACT if compacte else RETRAIT))
	toile.draw_polyline(cadre_creuse(cadre, CREUX_COMPACT if compacte else CREUX), couleur,
		epaisseur, true)


## Le milieu des quatre creux (haut gauche, haut droite, bas droite, bas gauche).
static func coins(taille: Vector2, compacte: bool) -> PackedVector2Array:
	# (Un peu vers le milieu de la carte : dans le creux, sans toucher le liseré arrondi.)
	var bord := (RETRAIT_COMPACT if compacte else RETRAIT) + 3.0
	return PackedVector2Array([
		Vector2(bord, bord), Vector2(taille.x - bord, bord),
		Vector2(taille.x - bord, taille.y - bord), Vector2(bord, taille.y - bord),
	])


## Des rayons autour d'un point : « depart » près du milieu, « bout » au loin (un sur deux est plus
## court).
static func poser_les_rayons(toile: CanvasItem, centre: Vector2, depart: float, bout: float,
		nombre: int, tour: float, pres: Color, loin: Color) -> void:
	var demi := TAU / nombre * 0.22
	for i in nombre:
		var angle := tour + TAU * i / float(nombre)
		var fin := bout if i % 2 == 0 else bout * 0.9
		toile.draw_primitive(
			PackedVector2Array([
				centre + Vector2.from_angle(angle - demi) * depart,
				centre + Vector2.from_angle(angle) * fin,
				centre + Vector2.from_angle(angle + demi) * depart,
			]),
			PackedColorArray([pres, loin, pres]), PackedVector2Array())


## Un rectangle dont les coins sont creusés en arc de cercle (le contour se referme).
static func cadre_creuse(cadre: Rect2, creux: float) -> PackedVector2Array:
	var angles := [
		cadre.position, Vector2(cadre.end.x, cadre.position.y),
		cadre.end, Vector2(cadre.position.x, cadre.end.y),
	]
	var points := PackedVector2Array()
	for i in 4:
		# L'arc est autour du coin lui-même : il part du bord d'avant et rejoint le bord suivant.
		var debut := PI / 2.0 + PI / 2.0 * i
		for j in POINTS_DU_CREUX + 1:
			var angle := debut - PI / 2.0 * j / float(POINTS_DU_CREUX)
			points.append((angles[i] as Vector2) + Vector2.from_angle(angle) * creux)
	points.append(points[0])
	return points


static func losange(toile: CanvasItem, centre: Vector2, demi: Vector2, couleur: Color) -> void:
	toile.draw_colored_polygon(PackedVector2Array([
		centre + Vector2(0.0, -demi.y), centre + Vector2(demi.x, 0.0),
		centre + Vector2(0.0, demi.y), centre + Vector2(-demi.x, 0.0),
	]), couleur)


## Une petite étoile à quatre branches fines.
static func etoile(toile: CanvasItem, centre: Vector2, rayon: float, couleur: Color) -> void:
	if rayon < 1.0 or couleur.a < 0.02:
		return
	var points := PackedVector2Array()
	for i in 8:
		var loin := rayon if i % 2 == 0 else rayon * 0.2
		points.append(centre + Vector2.from_angle(PI / 4.0 * i) * loin)
	toile.draw_colored_polygon(points, couleur)
