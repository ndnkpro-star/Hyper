# sablier_tours.gd
# Le grand SABLIER de l'Échiquier (étape 510), en haut de l'écran : à qui le tour ? À gauche un pion
# blanc, à droite un pion noir ; celui qui joue est grand et entouré d'or, l'autre est effacé. Au
# milieu, le sable coule : quand il n'y en a plus, le sablier se retourne et l'autre camp joue.
# Posé par TourDeJeu (la règle du monde), il disparaît avec la salle. Il est sur une feuille SOUS le
# HUD : un menu ouvert le recouvre. Tout est dessiné dans _draw(), sans image.
class_name SablierTours
extends CanvasLayer

const TAILLE := Vector2(178.0, 58.0)
const HAUT_LARGE: float = 14.0
## Écran étroit : sous la plaque du héros (et sous le compteur d'images s'il est montré).
const HAUT_ETROIT: float = 110.0
const HAUT_SOUS_COMPTEUR: float = 136.0
## Un boss a sa grande barre au même endroit : le sablier descend dessous.
const SOUS_LA_BARRE: float = 62.0
const DUREE_RETOURNEMENT: float = 0.45
## « Aux Blancs ! » reste écrit ce temps (s) après un changement de tour.
const DUREE_TEXTE: float = 1.8
const DUREE_APPARITION: float = 0.35
const TAILLE_TEXTE: int = 22
const BLANC := Color(0.95, 0.92, 0.84)
const NOIR := Color(0.2, 0.19, 0.27)
const BORD_NOIR := Color(0.66, 0.6, 0.9)
const SABLE := Color(0.96, 0.82, 0.5)
## La silhouette d'un pion (moitié droite, du haut du corps au socle), et sa tête.
const PROFIL_PION: Array[Vector2] = [
	Vector2(3.0, -4.0), Vector2(7.5, -3.0), Vector2(7.5, -0.5), Vector2(4.0, 0.5),
	Vector2(5.2, 8.0), Vector2(9.5, 12.0), Vector2(10.5, 16.0),
]
const TETE_PION: float = 6.4

var tour: TourDeJeu = null
var toile := Control.new()

var _boite := BoiteVerre.new(16)
var _retournement: float = 1.0
var _texte: float = 0.0
var _apparition: float = 0.0
var _dernier_instant: float = 0.0


func _ready() -> void:
	layer = 0
	toile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toile.size = TAILLE
	toile.draw.connect(_dessiner)
	add_child(toile)
	_dernier_instant = Time.get_ticks_msec() / 1000.0
	if tour != null:
		tour.tour_change.connect(_quand_le_tour_change)


func _quand_le_tour_change(_camp: int) -> void:
	_retournement = 0.0
	_texte = DUREE_TEXTE


# Les animations suivent le temps réel (le ralenti des coups ne les freine pas).
func _process(_delta: float) -> void:
	var instant := Time.get_ticks_msec() / 1000.0
	var pas := clampf(instant - _dernier_instant, 0.0, 0.1)
	_dernier_instant = instant
	if tour == null:
		return
	var avant := _apparition
	_apparition = move_toward(_apparition, 1.0 if tour.en_cours else 0.0, pas / DUREE_APPARITION)
	if avant <= 0.0 and _apparition > 0.0:
		_texte = DUREE_TEXTE
	toile.visible = _apparition > 0.0
	if not toile.visible:
		return
	_retournement = minf(_retournement + pas / DUREE_RETOURNEMENT, 1.0)
	_texte = maxf(_texte - pas, 0.0)
	_se_placer()
	toile.queue_redraw()


# En haut au milieu ; sous la barre d'un boss s'il y en a une.
func _se_placer() -> void:
	var haut := HAUT_LARGE
	if Ecran.est_etroit():
		haut = HAUT_SOUS_COMPTEUR if Options.compteur_images else HAUT_ETROIT
	if _un_boss_a_sa_barre():
		haut += SOUS_LA_BARRE
	var montee := (1.0 - _apparition) * -20.0
	toile.position = Vector2((Ecran.largeur() - TAILLE.x) / 2.0, haut + montee)
	toile.modulate.a = _apparition


func _un_boss_a_sa_barre() -> bool:
	for groupe: StringName in [BarreBoss.GROUPE, &"ennemis"]:
		for noeud in get_tree().get_nodes_in_group(groupe):
			if noeud is Boss and BarreBoss.montre_le_boss(noeud as Ennemi):
				return true
	return false


func _dessiner() -> void:
	toile.draw_style_box(_boite, Rect2(Vector2.ZERO, TAILLE))
	_dessiner_un_pion(Vector2(36.0, 31.0), Camp.BLANC)
	_dessiner_un_pion(Vector2(TAILLE.x - 36.0, 31.0), Camp.NOIR)
	_dessiner_le_sablier(TAILLE / 2.0)
	if _texte > 0.0:
		var opacite := clampf(_texte / 0.4, 0.0, 1.0)
		StyleVerre.ecrire(toile, StyleVerre.police_titres(), Vector2(-60.0, TAILLE.y + 25.0),
			"Aux %s !" % Camp.NOMS[tour.camp], TAILLE.x + 120.0, TAILLE_TEXTE,
			Color(StyleVerre.DORE, opacite), HORIZONTAL_ALIGNMENT_CENTER)


# Un pion : une tête ronde et une silhouette. Celui qui joue est plus grand, dans un halo d'or.
func _dessiner_un_pion(centre: Vector2, camp: int) -> void:
	var joue := tour.camp == camp
	var elan := 1.0 + 0.35 * sin(_retournement * PI) if joue else 1.0
	var echelle := (1.18 if joue else 0.86) * elan
	var opacite := 1.0 if joue else 0.42
	if joue:
		toile.draw_circle(centre, 25.0, Color(StyleVerre.DORE, 0.16), true, -1.0, true)
		toile.draw_arc(centre, 24.0, 0.0, TAU, 40, StyleVerre.DORE, 2.0, true)
	var points := PackedVector2Array()
	for point in PROFIL_PION:
		points.append(centre + point * echelle)
	for i in PROFIL_PION.size():
		var point := PROFIL_PION[PROFIL_PION.size() - 1 - i]
		points.append(centre + Vector2(-point.x, point.y) * echelle)
	var fond := Color(BLANC if camp == Camp.BLANC else NOIR, opacite)
	var bord := Color(NOIR if camp == Camp.BLANC else BORD_NOIR, opacite)
	var tete := centre + Vector2(0.0, -10.0) * echelle
	toile.draw_circle(tete, TETE_PION * echelle, fond, true, -1.0, true)
	toile.draw_arc(tete, TETE_PION * echelle, 0.0, TAU, 28, bord, 1.4, true)
	toile.draw_colored_polygon(points, fond)
	points.append(points[0])
	toile.draw_polyline(points, bord, 1.4, true)


# Le sablier : deux triangles de verre, le sable qui passe de l'un à l'autre. Il se retourne d'un
# demi-tour à chaque changement, et tremble quand il est presque vide.
func _dessiner_le_sablier(centre: Vector2) -> void:
	var reste := tour.part_restante()
	var adouci := 1.0 - pow(1.0 - _retournement, 3.0)
	var angle := (adouci - 1.0) * PI
	if tour.temps_restant < 1.5 and _retournement >= 1.0:
		angle = 0.1 * sin(_dernier_instant * 38.0)
	toile.draw_set_transform(centre, angle)
	var verre := Color(0.75, 0.85, 1.0, 0.16)
	for sens: float in [-1.0, 1.0]:
		toile.draw_colored_polygon(PackedVector2Array([
			Vector2(-11.0, 18.0 * sens), Vector2(11.0, 18.0 * sens), Vector2(0.0, 0.0)]), verre)
	# Le sable du haut s'enfonce vers le milieu ; celui du bas monte.
	if reste > 0.02:
		var haut := 17.0 * sqrt(reste)
		toile.draw_colored_polygon(PackedVector2Array([
			Vector2(-11.0 * haut / 18.0, -haut), Vector2(11.0 * haut / 18.0, -haut),
			Vector2(0.0, 0.0)]), SABLE)
		toile.draw_line(Vector2.ZERO, Vector2(0.0, 16.0), Color(SABLE, 0.8), 1.5)
	if reste < 0.95:
		var tas := 17.0 * (1.0 - sqrt(reste))
		var large := 11.0 * (18.0 - tas) / 18.0
		toile.draw_colored_polygon(PackedVector2Array([
			Vector2(-10.5, 17.5), Vector2(10.5, 17.5), Vector2(large, 17.5 - tas),
			Vector2(-large, 17.5 - tas)]), SABLE)
	for sens: float in [-1.0, 1.0]:
		toile.draw_line(Vector2(-11.0, 18.0 * sens), Vector2.ZERO, StyleVerre.LISERE, 1.4, true)
		toile.draw_line(Vector2(11.0, 18.0 * sens), Vector2.ZERO, StyleVerre.LISERE, 1.4, true)
		toile.draw_line(Vector2(-13.5, 19.5 * sens), Vector2(13.5, 19.5 * sens),
			StyleVerre.DORE, 3.0, true)
	toile.draw_set_transform(Vector2.ZERO)
