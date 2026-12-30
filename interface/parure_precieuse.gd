# parure_precieuse.gd
# La PARURE d'une carte d'OBJET RARE. Étape 616 (demande du 30/12/2026), puis étape 620 : toutes les
# cartes ayant désormais une parure (ParureCarte), celle-ci devient bien plus précieuse encore, un
# tableau dans son cadre d'orfèvre :
# - un verre ambré et un gros liseré d'or qui luit ;
# - à chaque coin, une FERRURE d'or qui dépasse de la carte : deux volutes, une feuille, et une
#   pierre taillée de la couleur de l'objet ;
# - de longs rayons de lumière qui partent de l'emoji et balaient toute la carte ;
# - une poussière d'or qui scintille, et un éclat qui passe sur tout l'or, d'un coin à l'autre ;
# - deux étincelles qui se poursuivent sans fin le long du liseré ;
# - l'emoji dans une couronne : un anneau de perles d'or et ses rayons qui tournent.
# (Pas de pierre au sommet : la personne l'a fait retirer.)
# Tout est dessiné par la carte elle-même (CarteChoix, « precieuse »), avec ces fonctions
# « static » ; « temps » est en secondes (temps réel : les menus s'ouvrent jeu en pause).
class_name ParurePrecieuse
extends RefCounted

const VERRE_HAUT := Color(0.27, 0.192, 0.086, 0.94)
const VERRE_BAS := Color(0.071, 0.047, 0.035, 0.97)
const OR_CLAIR := Color(1.0, 0.93, 0.72)
const OR_SOMBRE := Color(0.7, 0.47, 0.16)
const LUEUR := Color(1.0, 0.74, 0.28, 0.42)
## Les étincelles : le temps (s) d'un tour complet, la longueur de leur traîne (pixels), ses
## morceaux.
const DUREE_DU_TOUR: float = 4.2
const TRAINE: float = 120.0
const MORCEAUX: int = 12
## Les grands rayons de la carte, et ceux du médaillon (le temps d'un tour, en secondes).
const GRANDS_RAYONS: int = 12
const TOUR_DES_GRANDS_RAYONS: float = 48.0
const RAYONS: int = 14
const TOUR_DES_RAYONS: float = 26.0
const PERLES: int = 16
const POUSSIERES: int = 16
## Les ferrures : leur longueur le long du bord, le rayon de leurs volutes, l'épaisseur de l'or.
const BRAS: float = 40.0
const VOLUTE: float = 7.5
const EPAISSEUR: float = 3.4
const POINTS_VOLUTE: int = 12
const TAILLE_COMPACTE: float = 0.72
## L'éclat qui passe sur l'or : le temps (s) entre deux passages, et sa largeur (pixels).
const DUREE_ECLAT: float = 3.4
const LARGEUR_ECLAT: float = 90.0


## Tout ce qui est sur la plaque (« coins » : l'arrondi ; « foyer » : le milieu de l'emoji).
static func dessiner(toile: CanvasItem, taille: Vector2, coins: float, couleur: Color,
		compacte: bool, temps: float, foyer: Vector2) -> void:
	_grands_rayons(toile, taille, foyer, temps)
	_poussiere(toile, taille, temps)
	ParureCarte.poser_le_cadre(toile, taille, compacte, Color(StyleVerre.DORE, 0.62), 1.3)
	var echelle := TAILLE_COMPACTE if compacte else 1.0
	var eclat := _place_de_l_eclat(taille, temps)
	for i in 4:
		_ferrure(toile, taille, coins, i, echelle, couleur, eclat)
	for moitie: float in [0.0, 0.5]:
		_etincelle(toile, taille, coins, temps + DUREE_DU_TOUR * moitie)


## La couronne de l'emoji : les rayons qui tournent, l'anneau et ses perles.
static func dessiner_medaillon(
	toile: CanvasItem, centre: Vector2, rayon: float, temps: float
) -> void:
	var tour := TAU * fmod(temps / TOUR_DES_RAYONS, 1.0)
	ParureCarte.poser_les_rayons(toile, centre, rayon * 0.35, rayon * 1.28, RAYONS, tour,
		Color(StyleVerre.DORE, 0.42), Color(OR_CLAIR, 0.08))
	toile.draw_arc(centre, rayon - 5.0, 0.0, TAU, 40, Color(StyleVerre.DORE, 0.7), 1.2, true)
	for i in PERLES:
		var angle := TAU * i / float(PERLES) - tour * 2.0
		# Une lueur fait le tour des perles.
		var lueur := pow(maxf(cos(angle - temps * 1.6), 0.0), 8.0)
		toile.draw_circle(centre + Vector2.from_angle(angle) * (rayon + 3.5), 1.5 + 0.9 * lueur,
			StyleVerre.DORE.lerp(Color.WHITE, lueur), true, -1.0, true)


# De longs rayons très doux, de l'emoji jusqu'au bord de la carte (jamais au-delà).
static func _grands_rayons(
	toile: CanvasItem, taille: Vector2, foyer: Vector2, temps: float
) -> void:
	var tour := TAU * fmod(temps / TOUR_DES_GRANDS_RAYONS, 1.0)
	var demi := TAU / GRANDS_RAYONS * 0.2
	var vide := Color(StyleVerre.DORE, 0.0)
	for i in GRANDS_RAYONS:
		var angle := tour + TAU * i / float(GRANDS_RAYONS)
		var force := 0.15 + 0.05 * sin(temps * 1.3 + i * 2.1)
		var bords := PackedVector2Array([foyer])
		for cote: float in [angle - demi, angle + demi]:
			bords.append(foyer + Vector2.from_angle(cote) * _jusqu_au_bord(foyer, cote, taille))
		toile.draw_primitive(bords, PackedColorArray([Color(OR_CLAIR, force), vide, vide]),
			PackedVector2Array())


# La distance entre ce point et le bord de la carte, dans cette direction.
static func _jusqu_au_bord(point: Vector2, angle: float, taille: Vector2) -> float:
	var sens := Vector2.from_angle(angle)
	var loin := 4000.0
	for axe in 2:
		if absf(sens[axe]) > 0.001:
			var bord := taille[axe] - 3.0 if sens[axe] > 0.0 else 3.0
			loin = minf(loin, (bord - point[axe]) / sens[axe])
	return maxf(loin, 0.0)


# Des grains d'or qui montent lentement et scintillent chacun à son tour (toujours aux mêmes
# places d'une carte à l'autre : pas de vrai hasard, qui changerait à chaque image).
static func _poussiere(toile: CanvasItem, taille: Vector2, temps: float) -> void:
	for i in POUSSIERES:
		var x := fposmod(i * 0.618034 + 0.13, 1.0)
		var y := fposmod(i * 0.754877 + 0.4 - temps * (0.018 + 0.012 * x), 1.0)
		var scintille := pow(maxf(sin(temps * (0.9 + 0.5 * x) + i * 2.4), 0.0), 3.0)
		var place := Vector2(10.0, 10.0) + (taille - Vector2(20.0, 20.0)) * Vector2(x, y)
		ParureCarte.etoile(toile, place, 1.5 + 4.5 * scintille, Color(OR_CLAIR, 0.75 * scintille))


# Une ferrure de coin, écrite pour le coin en haut à gauche, puis retournée pour les autres.
static func _ferrure(toile: CanvasItem, taille: Vector2, coins: float, numero: int, echelle: float,
		couleur: Color, eclat: float) -> void:
	var a_droite := numero == 1 or numero == 2
	var en_bas := numero >= 2
	var coin := Vector2(taille.x if a_droite else 0.0, taille.y if en_bas else 0.0)
	var sens := Vector2(-1.0 if a_droite else 1.0, -1.0 if en_bas else 1.0)
	# (Une carte très basse : les ferrures d'un même côté ne doivent pas se toucher.)
	var bras := minf(BRAS * echelle, taille.y * 0.36)
	var trait_d_or := PackedVector2Array()
	for point in _bras_et_volute(coins, bras, VOLUTE * echelle):
		trait_d_or.append(coin + point * sens)
	var autre := PackedVector2Array()
	for point in trait_d_or:
		var local := (point - coin) * sens
		autre.append(coin + Vector2(local.y, local.x) * sens)
	for ligne: PackedVector2Array in [trait_d_or, autre]:
		# (Un bord sombre dessous détache l'or du verre.)
		toile.draw_polyline(ligne, Color(StyleVerre.SOMBRE, 0.9), EPAISSEUR * echelle + 2.4, true)
		toile.draw_polyline_colors(ligne, _or_eclaire(ligne, eclat), EPAISSEUR * echelle, true)
	# La feuille, qui entre dans la carte par la diagonale, et la pierre taillée à sa base.
	var base := coin + Vector2.ONE * coins * 0.42 * sens
	var pointe := coin + Vector2.ONE * (coins * 0.42 + 17.0 * echelle) * sens
	var cote := Vector2(sens.x, -sens.y) * 4.2 * echelle
	var milieu := base.lerp(pointe, 0.45)
	var feuille := PackedVector2Array([base, milieu + cote, pointe, milieu - cote])
	toile.draw_polygon(feuille, _or_eclaire(feuille, eclat))
	_pierre(toile, base, 6.2 * echelle, couleur)


# Le trait d'or d'un côté : du milieu de l'arrondi, le long du bord, puis il s'enroule vers
# l'intérieur de la carte.
static func _bras_et_volute(coins: float, bras: float, volute: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	# (Le demi-arrondi du coin, du milieu vers le bord du haut.)
	for i in 5:
		var angle := PI * 1.25 + PI / 4.0 * i / 4.0
		points.append(Vector2.ONE * coins + Vector2.from_angle(angle) * coins)
	points.append(Vector2(coins + bras * 0.5, 0.0))
	var centre := Vector2(coins + bras, volute)
	for i in POINTS_VOLUTE + 1:
		var part := i / float(POINTS_VOLUTE)
		var angle := -PI / 2.0 + TAU * 1.15 * part
		points.append(centre + Vector2.from_angle(angle) * volute * lerpf(1.0, 0.3, part))
	return points


# La couleur de l'or point par point : sombre ou clair selon l'endroit, presque blanc sous l'éclat
# qui passe.
static func _or_eclaire(points: PackedVector2Array, eclat: float) -> PackedColorArray:
	var couleurs := PackedColorArray()
	for point in points:
		var relief := 0.5 + 0.5 * sin((point.x - point.y) * 0.16)
		var dore := OR_SOMBRE.lerp(StyleVerre.DORE, 0.45 + 0.55 * relief)
		var lueur := 1.0 - minf(absf(point.x + point.y - eclat) / LARGEUR_ECLAT, 1.0)
		couleurs.append(dore.lerp(Color(1.0, 0.98, 0.9), lueur * lueur))
	return couleurs


# L'éclat traverse la carte en diagonale, puis se fait attendre.
static func _place_de_l_eclat(taille: Vector2, temps: float) -> float:
	var part := fmod(temps / DUREE_ECLAT, 1.0) * 1.7
	return lerpf(-LARGEUR_ECLAT, taille.x + taille.y + LARGEUR_ECLAT, part)


# Une petite pierre ronde sertie d'or, à quatre facettes.
static func _pierre(toile: CanvasItem, centre: Vector2, rayon: float, couleur: Color) -> void:
	toile.draw_circle(centre, rayon + 1.6, StyleVerre.SOMBRE, true, -1.0, true)
	toile.draw_circle(centre, rayon + 0.4, StyleVerre.DORE, true, -1.0, true)
	var pleine := Color(couleur, 1.0)
	var facettes := [
		pleine.lightened(0.5), pleine.darkened(0.1), pleine.darkened(0.4), pleine.lightened(0.15),
	]
	var dedans := rayon * 0.86
	for i in 4:
		# (La première facette est en haut à droite : la lumière vient de là.)
		var debut := -PI / 2.0 + PI / 2.0 * i
		toile.draw_colored_polygon(PackedVector2Array([
			centre, centre + Vector2.from_angle(debut) * dedans,
			centre + Vector2.from_angle(debut + PI / 4.0) * dedans * 0.92,
			centre + Vector2.from_angle(debut + PI / 2.0) * dedans,
		]), facettes[i])
	toile.draw_circle(centre + Vector2(0.28, -0.34) * rayon, rayon * 0.2, Color.WHITE, true, -1.0,
		true)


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
	ParureCarte.etoile(toile, points[MORCEAUX], 8.0, Color(1.0, 1.0, 1.0, 0.95))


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
