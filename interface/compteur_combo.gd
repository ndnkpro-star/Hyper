class_name CompteurCombo
extends Control
## Le compteur de COMBO (étape 456, demande du 22/12/2026) : le nombre de coups portés d'affilée
## par le héros de CE joueur (en coop, chacun a le sien), à droite de l'écran.
## - Chaque coup direct qui fait des dégâts compte pour 1 : arme, sort, projectile, éclair...
##   (signal Ressenti.coup_porte). Les dégâts qui durent (brûlure...) et les coups des alliés
##   (Buddy, Âme sœur...) ne comptent pas.
## - Il revient à zéro si le héros est touché (signal Joueur.coup_recu ; un coup esquivé, évité ou
##   bloqué ne compte pas), ou après DELAI secondes sans coup direct.
## - Le temps ne passe pas quand le héros ne peut rien faire : jeu en pause, écran de choix, entrée
##   d'un boss, carte postale, passage d'une salle à l'autre.
## Nœud du HUD : il trouve lui-même le héros. Tout est dessiné dans _draw(). Les tailles de police
## sont FIXES : pour grossir un texte, on change l'échelle du dessin (voir CLAUDE.md, étape 325).

## Temps (s) sans coup direct avant de revenir à zéro.
const DELAI: float = 5.0
## Il se montre à partir de ce nombre de coups.
const MONTRE_DES: int = 2
## Sa place : contre le bord droit, sous la barre des boss et les « nouveautés ».
## (Étape 517 : un tiers plus petit.)
const LARGEUR: float = 130.0
const HAUTEUR: float = 80.0
const HAUT: float = 204.0
## Téléphone couché : entre le bouton Pause et celui du sort.
const HAUT_COUCHE: float = 78.0
const MARGE_DROITE: float = 18.0
const TAILLE_NOMBRE: int = 42
const TAILLE_MOT: int = 15
## Le bas des lettres du mot « coups ».
const BAS_DU_MOT: float = 58.0
## Le bas du nombre.
const BAS_DU_NOMBRE: float = 41.0
const LONGUEUR_BARRE: float = 56.0
## Le battement à chaque coup : le nombre grossit d'un coup, puis reprend sa taille.
const BATTEMENT: float = 0.45
const DUREE_BATTEMENT: float = 0.22
## Combo perdu : le nombre tombe et s'efface.
const DUREE_CHUTE: float = 0.6
const HAUTEUR_CHUTE: float = 30.0
## La couleur monte avec le combo : à partir de tant de coups, cette couleur.
const PALIERS: Array[int] = [2, 10, 25, 50, 100]
const COULEURS: Array[Color] = [
	Color(1.0, 1.0, 1.0), Color(1.0, 0.85, 0.54), Color(1.0, 0.58, 0.18),
	Color(1.0, 0.3, 0.2), Color(0.86, 0.45, 1.0),
]
const COULEUR_PERDU: Color = Color(0.62, 0.62, 0.66)
const COULEUR_TOUCHE: Color = Color(0.9, 0.2, 0.2)

var joueur: Joueur = null
## Les coups portés d'affilée, et le temps (s) qu'il reste pour en porter un autre.
var nombre: int = 0
var temps_restant: float = 0.0

var _battement: float = 0.0
# L'éclat quand on passe un palier de couleur (1 -> 0).
var _eclat: float = 0.0
# La chute du combo perdu : le nombre qu'on avait, sa couleur, et le temps écoulé.
var _perdu: int = 0
var _couleur_perdu: Color = COULEUR_PERDU
var _chute: float = 1.0
var _dernier_instant: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dernier_instant = Time.get_ticks_msec() / 1000.0
	Ressenti.coup_porte.connect(_quand_coup_porte)
	# Différé : la nouvelle taille de l'écran est alors bien connue.
	Ecran.disposition_changee.connect(_se_placer, CONNECT_DEFERRED)
	_se_placer()


func _se_placer() -> void:
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	var haut := HAUT_COUCHE if Ecran.tactile and not Ecran.portrait else HAUT
	position = Vector2(Ecran.largeur() - MARGE_DROITE - LARGEUR, haut)
	size = Vector2(LARGEUR, HAUTEUR)


# « delta » suit le temps du jeu (le ralenti ralentit aussi le chrono) ; les animations du dessin,
# elles, suivent le temps réel.
func _process(delta: float) -> void:
	var instant := Time.get_ticks_msec() / 1000.0
	var pas := clampf(instant - _dernier_instant, 0.0, 0.1)
	_dernier_instant = instant
	if not is_instance_valid(joueur):
		_brancher(_trouver_le_heros())
	if nombre > 0 and _le_temps_passe():
		temps_restant -= delta
		if temps_restant <= 0.0:
			_perdre(COULEUR_PERDU)
	_battement = maxf(_battement - pas / DUREE_BATTEMENT, 0.0)
	_eclat = maxf(_eclat - pas / 0.5, 0.0)
	_chute = minf(_chute + pas / DUREE_CHUTE, 1.0)
	visible = nombre >= MONTRE_DES or _chute < 1.0
	if visible:
		queue_redraw()


# Le héros de ce joueur (pas une doublure de coéquipier : elles ne sont pas des Joueur).
func _trouver_le_heros() -> Joueur:
	for noeud in get_tree().get_nodes_in_group(&"joueur"):
		if noeud is Joueur:
			return noeud as Joueur
	return null


func _brancher(nouveau: Joueur) -> void:
	joueur = nouveau
	if joueur != null:
		joueur.coup_recu.connect(_quand_coup_recu)


# Faux quand le héros ne peut rien faire : jeu en pause, héros figé (entrée d'un boss, carte
# postale...), ou écran noir entre deux salles.
func _le_temps_passe() -> bool:
	if not is_instance_valid(joueur) or not joueur.can_process():
		return false
	var partie := get_tree().get_first_node_in_group(&"partie")
	return partie == null or not bool(partie.get(&"changement_en_cours"))


func _quand_coup_porte(_coup: Coup) -> void:
	var palier := _palier(nombre)
	nombre += 1
	temps_restant = DELAI
	_battement = 1.0
	if _palier(nombre) > palier and nombre > MONTRE_DES:
		_eclat = 1.0


func _quand_coup_recu(_coup: Coup) -> void:
	_perdre(COULEUR_TOUCHE)


func _perdre(couleur: Color) -> void:
	if nombre >= MONTRE_DES:
		_perdu = nombre
		_couleur_perdu = couleur
		_chute = 0.0
	nombre = 0
	temps_restant = 0.0


# Le numéro du palier de couleur de ce nombre de coups (0 = le premier).
func _palier(coups: int) -> int:
	var palier := 0
	for i in PALIERS.size():
		if coups >= PALIERS[i]:
			palier = i
	return palier


func _draw() -> void:
	if _chute < 1.0:
		# Le combo perdu tombe en penchant, et s'efface.
		var couleur := Color(_couleur_perdu, 1.0 - _chute)
		var bas := Vector2(0.0, HAUTEUR_CHUTE * _chute * _chute)
		_dessiner_nombre(_perdu, couleur, 1.0 - 0.15 * _chute, bas, 0.35 * _chute)
	if nombre < MONTRE_DES:
		return
	var teinte := COULEURS[_palier(nombre)]
	var echelle := 1.0 + BATTEMENT * _battement * _battement + 0.25 * _eclat
	_dessiner_nombre(nombre, teinte.lerp(Color.WHITE, 0.6 * _battement), echelle,
		Vector2.ZERO, -0.05)
	StyleVerre.ecrire(self, get_theme_font(&"font", &"Titre"), Vector2(0.0, BAS_DU_MOT), "coups",
		LARGEUR, TAILLE_MOT, teinte, HORIZONTAL_ALIGNMENT_RIGHT)
	# Le temps qui reste pour porter un autre coup : une barre qui se vide vers la droite.
	var reste := clampf(temps_restant / DELAI, 0.0, 1.0)
	var cadre := Rect2(LARGEUR - LONGUEUR_BARRE, BAS_DU_MOT + 7.0, LONGUEUR_BARRE, 4.0)
	StyleVerre.dessiner_creux(self, cadre, Color(StyleVerre.CREUX, 0.4))
	var plein := LONGUEUR_BARRE * reste
	StyleVerre.remplir_barre(self, Rect2(LARGEUR - plein, cadre.position.y, plein, 4.0), 1.0, teinte)


# Le nombre, aligné à droite ; « echelle » le grossit depuis son coin en bas à droite.
func _dessiner_nombre(valeur: int, couleur: Color, echelle: float, decalage: Vector2,
		angle: float) -> void:
	var police := get_theme_font(&"font", &"Titre")
	draw_set_transform(Vector2(LARGEUR, BAS_DU_NOMBRE) + decalage, angle, Vector2.ONE * echelle)
	var base := Vector2(-LARGEUR, 0.0)
	StyleVerre.ecrire(self, police, base, str(valeur), LARGEUR, TAILLE_NOMBRE, couleur,
		HORIZONTAL_ALIGNMENT_RIGHT)
	draw_set_transform(Vector2.ZERO)
