class_name StatutsHeros
extends Control
## Les bonus et malus du HÉROS, en petits carrés de couleur (étape 249, demande du 10/12/2026),
## en haut, À DROITE DE LA BARRE DE VIE du héros (étape 250 ; avant : sous les images par seconde) :
## - 1re ligne : les BONUS (Fureur, Vent arrière, Régénération...) ;
## - 2e ligne : les MALUS (Brûlure, Gelure, Étourdi, Anti-soin...), voir Statut.est_un_malus().
## S'il y en a trop pour la place (bouton Pause du tactile, barre des boss), une ligne continue
## en dessous (les bonus d'abord, puis les malus).
## Chaque carré a la couleur du statut ; le nombre de cumuls est écrit dessus (s'il y en a
## plusieurs) ; il se vide par le haut avec le temps qui reste, et clignote juste avant la fin.
## (Avant, leurs noms étaient écrits au-dessus de la tête du héros : Statuts.textes_au_dessus.)
## Étape 405 : après les malus, les INVOCATIONS mortes qui vont revenir (Buddy, The Lover, The
## Loved, Âme sœur ; voir RetoursInvocations) : un carré de leur couleur, bordé de clair, avec
## les secondes avant leur retour ; il se remplit par le bas jusqu'à leur retour.
## Étape 571 : au DÉBUT de la ligne des bonus, les invocations qui ne restent qu'un moment (la
## Rouquine ; voir PresencesInvocations) : un carré avec les secondes qu'il leur reste.
## Nœud du HUD : il trouve lui-même le héros (groupe « joueur »). Tout est dessiné dans _draw().

const COTE: float = 16.0
const ECART: float = 4.0
## Où il se place : juste à droite de la barre de vie de la plaque du héros (PlaqueJoueur :
## plaque à 12 px du bord, barre de vie jusqu'à x = 312 dans la plaque), la première ligne au
## niveau de la barre, les autres dessous.
const GAUCHE: float = 12.0 + 312.0 + 8.0
const HAUT: float = 12.0 + 42.0 - COTE / 2.0
## Marge à droite de l'écran ; sur un écran tactile, la place du bouton Pause (rond « II »).
const MARGE_DROITE: float = 12.0
const MARGE_DROITE_TACTILE: float = 84.0
## Il clignote quand il reste moins de tant de secondes.
const FIN_PROCHE: float = 1.0
const COULEUR_CADRE: Color = Color(StyleVerre.HALO, 0.9)
const ARRONDI: int = 4

var joueur: Joueur = null
var _boite := StyleBoxFlat.new()
var _temps: float = 0.0
## La barre des boss du HUD (sur un grand écran, elle est sur la même hauteur : on s'arrête avant).
var _barre_boss: Control = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barre_boss = get_parent().get_node_or_null(^"BarreBoss") as Control
	# Différé : la nouvelle taille de l'écran est alors bien connue.
	Ecran.disposition_changee.connect(_se_placer, CONNECT_DEFERRED)
	_se_placer()


func _se_placer() -> void:
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2(GAUCHE, HAUT)
	size = Vector2(maxf(_fin_de_ligne() - GAUCHE, COTE), COTE * 4.0 + ECART * 3.0)


# Jusqu'où une ligne de carrés peut aller (x à l'écran).
func _fin_de_ligne() -> float:
	var marge := MARGE_DROITE_TACTILE if Ecran.tactile else MARGE_DROITE
	var fin := Ecran.largeur() - marge
	# La barre des boss, quand elle est montrée à la même hauteur (grand écran).
	if _barre_boss != null and _barre_boss.visible and _barre_boss.position.y < HAUT + COTE * 2.0:
		fin = minf(fin, _barre_boss.position.x - ECART * 2.0)
	return fin


# Combien de carrés tiennent sur une ligne (au moins un).
func _carres_par_ligne() -> int:
	return maxi(floori((_fin_de_ligne() - GAUCHE + ECART) / (COTE + ECART)), 1)


func _process(_delta: float) -> void:
	_temps = Time.get_ticks_msec() / 1000.0
	if not is_instance_valid(joueur):
		joueur = _trouver_le_heros()
	queue_redraw()


# Le héros de ce joueur (pas une doublure de coéquipier : elles ne sont pas des Joueur).
func _trouver_le_heros() -> Joueur:
	for noeud in get_tree().get_nodes_in_group(&"joueur"):
		if noeud is Joueur:
			return noeud as Joueur
	return null


func _draw() -> void:
	if not is_instance_valid(joueur) or joueur.statuts == null:
		return
	var police := get_theme_font("font", &"Button")
	var bonus: Array[Statuts.StatutActif] = []
	var malus: Array[Statuts.StatutActif] = []
	for valeur: Variant in joueur.statuts.actifs.values():
		var actif := valeur as Statuts.StatutActif
		if actif == null or actif.statut == null:
			continue
		if actif.statut.est_un_malus():
			malus.append(actif)
		else:
			bonus.append(actif)
	var par_ligne := _carres_par_ligne()
	# D'abord les invocations de passage (la Rouquine), puis les bonus.
	var presentes := PresencesInvocations.du_heros(joueur)
	for rang in presentes.size():
		_dessiner_presence(_place_du_carre(rang, 0, par_ligne), presentes[rang], police)
	# Les malus commencent sur la ligne qui suit la dernière ligne des bonus (la 2e en général).
	var lignes_bonus := maxi(ceili((presentes.size() + bonus.size()) / float(par_ligne)), 1)
	_dessiner_les_carres(bonus, presentes.size(), 0, par_ligne, police)
	_dessiner_les_carres(malus, 0, lignes_bonus, par_ligne, police)
	# Les invocations qui attendent leur retour : sur la ligne qui suit les malus.
	var lignes_malus := ceili(malus.size() / float(par_ligne))
	var retours := RetoursInvocations.du_heros(joueur)
	for rang in retours.size():
		var place := _place_du_carre(rang, lignes_bonus + lignes_malus, par_ligne)
		_dessiner_retour(place, retours[rang], police)


# La place du carré numéro « rang » (de gauche à droite, « par_ligne » par ligne).
func _place_du_carre(rang: int, premiere_ligne: int, par_ligne: int) -> Rect2:
	var ligne := premiere_ligne + floori(rang / float(par_ligne))
	var coin := Vector2((rang % par_ligne) * (COTE + ECART), ligne * (COTE + ECART))
	return Rect2(coin, Vector2.ONE * COTE)


# Une suite de carrés, à partir de la ligne « premiere_ligne » et de la place « premier ».
func _dessiner_les_carres(
	liste: Array[Statuts.StatutActif], premier: int, premiere_ligne: int, par_ligne: int,
	police: Font
) -> void:
	for rang in liste.size():
		_dessiner_carre(_place_du_carre(premier + rang, premiere_ligne, par_ligne), liste[rang], police)


# Un carré plein aux coins ronds.
func _carre(place: Rect2, couleur: Color, arrondi: int) -> void:
	_boite.bg_color = couleur
	_boite.set_corner_radius_all(arrondi)
	draw_style_box(_boite, place)


func _dessiner_carre(carre: Rect2, actif: Statuts.StatutActif, police: Font) -> void:
	var couleur := actif.statut.couleur
	# Bientôt fini : il clignote.
	if actif.temps_restant < FIN_PROCHE and sin(_temps * 18.0) < 0.0:
		couleur.a = 0.35
	_carre(carre.grow(1.5), COULEUR_CADRE, ARRONDI + 1)
	_carre(carre, Color(couleur.darkened(0.6), couleur.a), ARRONDI)
	# La part de temps restant : le carré se vide par le haut.
	var duree := maxf(actif.statut.duree, actif.temps_restant)
	var part := clampf(actif.temps_restant / maxf(duree, 0.01), 0.0, 1.0)
	var hauteur := carre.size.y * part
	_carre(Rect2(carre.position.x, carre.end.y - hauteur, carre.size.x, hauteur), couleur, ARRONDI)
	if actif.statut.cumuls_max > 1 and actif.cumuls > 1:
		var base := Vector2(carre.position.x, carre.end.y - 3.0)
		var texte := str(actif.cumuls)
		draw_string_outline(police, base, texte, HORIZONTAL_ALIGNMENT_CENTER, carre.size.x, 12, 4,
			COULEUR_CADRE)
		draw_string(police, base, texte, HORIZONTAL_ALIGNMENT_CENTER, carre.size.x, 12, Color.WHITE)


# Une invocation de passage (la Rouquine) : comme un bonus, mais avec les secondes qu'il lui reste ;
# le carré se vide par le haut, et clignote juste avant son départ.
func _dessiner_presence(carre: Rect2, presence: Dictionary, police: Font) -> void:
	var couleur: Color = presence["couleur"]
	var restant: float = presence["restant"]
	if restant < FIN_PROCHE and sin(_temps * 18.0) < 0.0:
		couleur.a = 0.35
	_carre(carre.grow(1.5), COULEUR_CADRE, ARRONDI + 1)
	_carre(carre, Color(couleur.darkened(0.6), couleur.a), ARRONDI)
	var hauteur := carre.size.y * clampf(restant / maxf(float(presence["duree"]), 0.01), 0.0, 1.0)
	_carre(Rect2(carre.position.x, carre.end.y - hauteur, carre.size.x, hauteur), couleur, ARRONDI)
	_ecrire_les_secondes(carre, restant, police)


# Une invocation qui revient bientôt : un carré de sa couleur, qui se remplit par le bas, avec
# les secondes qui restent (bordure claire : ce n'est pas un statut).
func _dessiner_retour(carre: Rect2, retour: Dictionary, police: Font) -> void:
	var couleur: Color = retour["couleur"]
	var restant: float = retour["restant"]
	var duree: float = retour["duree"]
	_carre(carre.grow(2.5), COULEUR_CADRE, ARRONDI + 2)
	_carre(carre.grow(1.5), couleur.lightened(0.5), ARRONDI + 1)
	_carre(carre, couleur.darkened(0.7), ARRONDI)
	var part := clampf(1.0 - restant / maxf(duree, 0.01), 0.0, 1.0)
	var hauteur := carre.size.y * part
	_carre(Rect2(carre.position.x, carre.end.y - hauteur, carre.size.x, hauteur),
		Color(couleur, 0.75), ARRONDI)
	_ecrire_les_secondes(carre, restant, police)


func _ecrire_les_secondes(carre: Rect2, restant: float, police: Font) -> void:
	var base := Vector2(carre.position.x, carre.end.y - 3.0)
	var texte := str(ceili(restant))
	draw_string_outline(police, base, texte, HORIZONTAL_ALIGNMENT_CENTER, carre.size.x, 11, 4,
		COULEUR_CADRE)
	draw_string(police, base, texte, HORIZONTAL_ALIGNMENT_CENTER, carre.size.x, 11, Color.WHITE)
