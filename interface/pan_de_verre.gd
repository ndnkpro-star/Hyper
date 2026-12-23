# pan_de_verre.gd
# Le passage dessiné entre deux salles (étape 493, idée 18 du 23/12/2026) remplace le fondu noir :
# un grand pan de verre sombre, penché, au liseré d'or, traverse l'écran de gauche à droite. Il
# couvre tout le temps de construire la salle suivante, puis continue sa route et la découvre.
# Utilisé par le Rideau. Tout est dessiné par _draw(), d'après un seul nombre : « avancee ».
class_name PanDeVerre
extends Control

## Son bord est penché : le haut est en avance sur le bas (part de la hauteur de l'écran).
const PENTE: float = 0.25
const FOND := Color(0.047, 0.051, 0.063)
const FOND_CLAIR := Color(0.137, 0.141, 0.165)
## Une lame plus fine et transparente passe devant lui, à cette distance (pixels).
const LARGEUR_LAME: float = 74.0
const ECART_LAME: float = 16.0
## Son bord s'éclaircit sur cette largeur (pixels).
const LARGEUR_LUEUR: float = 190.0

## 0 : pas encore entré ; 1 : l'écran est tout couvert ; 2 : il est reparti.
var avancee: float = 0.0:
	set(valeur):
		avancee = valeur
		queue_redraw()


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	# Comme le rideau fermé : on ne clique pas « à travers ».
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _draw() -> void:
	var pente := size.y * PENTE
	var debut := -pente - LARGEUR_LAME - ECART_LAME
	var trajet := size.x - debut + 4.0
	if avancee <= 1.0:
		# Il entre (de plus en plus vite) : tout ce qui est à gauche de son bord est couvert.
		var bord := debut + trajet * pow(clampf(avancee, 0.0, 1.0), 1.5)
		_dessiner_le_verre(-size.y, bord, bord)
		_dessiner_le_liseret(bord, 1.0)
	else:
		# Il sort (de moins en moins vite) : son autre bord découvre la salle.
		var part := clampf(avancee - 1.0, 0.0, 1.0)
		var bord := debut + trajet * (1.0 - (1.0 - part) * (1.0 - part))
		_dessiner_le_verre(bord, size.x + size.y, bord)
		_dessiner_le_liseret(bord, -1.0)


# Le verre, entre deux bords penchés ; plus clair près de celui qui avance.
func _dessiner_le_verre(gauche: float, droite: float, bord: float) -> void:
	_bande(gauche, droite, FOND, FOND)
	if bord == droite:
		_bande(maxf(bord - LARGEUR_LUEUR, gauche), bord, FOND, FOND_CLAIR)
	else:
		_bande(bord, minf(bord + LARGEUR_LUEUR, droite), FOND_CLAIR, FOND)


# Son liseré d'or, un trait plus fin à l'intérieur, et la lame transparente à l'extérieur.
# « sens » : 1 si l'extérieur est à droite du bord, -1 s'il est à gauche.
func _dessiner_le_liseret(bord: float, sens: float) -> void:
	_trait_penche(bord, StyleVerre.DORE, 3.0)
	_trait_penche(bord - 12.0 * sens, Color(StyleVerre.DORE, 0.4), 1.0)
	var pres := bord + ECART_LAME * sens
	var loin := pres + LARGEUR_LAME * sens
	var verre := Color(FOND_CLAIR, 0.55)
	_bande(minf(pres, loin), maxf(pres, loin), verre, verre)
	_trait_penche(loin, Color(StyleVerre.DORE, 0.7), 1.5)


# Une bande penchée, de « gauche » à « droite » (positions en bas de l'écran).
func _bande(gauche: float, droite: float, couleur_gauche: Color, couleur_droite: Color) -> void:
	if droite - gauche < 1.0:
		return
	var pente := size.y * PENTE
	var points := PackedVector2Array([
		Vector2(gauche + pente, 0.0), Vector2(droite + pente, 0.0),
		Vector2(droite, size.y), Vector2(gauche, size.y),
	])
	draw_polygon(points, PackedColorArray(
		[couleur_gauche, couleur_droite, couleur_droite, couleur_gauche]))


func _trait_penche(place: float, couleur: Color, epaisseur: float) -> void:
	draw_line(Vector2(place + size.y * PENTE, 0.0), Vector2(place, size.y), couleur, epaisseur, true)
