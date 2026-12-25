class_name BarreBoss
extends Control
## La grande barre de vie d'un BOSS DE MONDE et de M le Maudit (étape 249, demande du 10/12/2026),
## en haut de l'écran, au milieu (juste sous la plaque du héros sur un écran étroit, en portrait).
## Étape 250 : montée (portrait), décalée à droite des carrés des statuts du héros (StatutsHeros)
## sur un grand écran, et plus jamais montée sans boss (au lancement, elle se vidait toute seule
## et ressemblait à une barre de chargement).
## Son nom au-dessus, la vie perdue laisse une traînée claire, et la barre passe au rouge vif
## (et bat) quand le boss entre en colère. Elle se vide puis s'efface quand il tombe.
## Nœud du HUD ; elle cherche elle-même le boss à montrer, toutes les INTERVALLE_RECHERCHE s :
## - un ennemi du groupe GROUPE (ex. un boss posé avec le menu des outils de la salle d'essai) ;
## - M le Maudit ;
## - un Boss dans la salle du boss du monde (pas ses invocations), même en coop (miroirs).
## Tout est dessiné dans _draw() (étape 494, comme la plaque du héros : une barre fine dans un creux
## de verre, le nom en or au-dessus, la part de vie qui reste à droite du nom).
## Dessous (étape 573), sa BARRE DE BREAK, fine et violette (BarreBreak) : elle se vide avec les
## dégâts ; à zéro il tombe par terre, et elle se remplit en battant jusqu'à ce qu'il se relève.

const GROUPE: StringName = &"barre_boss"
const INTERVALLE_RECHERCHE: float = 0.3
const HAUTEUR: float = 66.0
const LARGEUR_LARGE: float = 460.0
const HAUT_LARGE: float = 14.0
## Grand écran : elle commence au moins ici, pour laisser la place aux carrés des statuts
## du héros (StatutsHeros, à droite de sa barre de vie : 8 carrés au moins).
const GAUCHE_MIN_LARGE: float = \
	StatutsHeros.GAUCHE + 8.0 * (StatutsHeros.COTE + StatutsHeros.ECART) + 16.0
## Écran étroit : juste sous la plaque du héros (et sous la ligne des images par seconde si elle
## est affichée).
const HAUT_ETROIT: float = 110.0
const HAUT_ETROIT_SOUS_COMPTEUR: float = 136.0
const MARGE_ETROIT: float = 16.0
## À droite, sur un écran tactile : la place du bouton Pause (rond « II » en haut à droite).
const MARGE_DROITE_TACTILE: float = 84.0
const HAUTEUR_NOM: float = 24.0
const HAUTEUR_BARRE: float = 14.0
## La barre de break : sous la barre de vie, après son nom.
const ECART_BREAK: float = 7.0
const HAUTEUR_BREAK: float = 7.0
const LARGEUR_MOT_BREAK: float = 50.0
const TAILLE_BREAK: int = 14
const TAILLE_NOM: int = 22
const TAILLE_PART: int = 15
const ATTENTE_TRAINEE: float = 0.35
const VITESSE_TRAINEE: float = 0.6
const DUREE_APPARITION: float = 0.35

const COULEUR_COLERE: Color = Color(1.0, 0.45, 0.16)
const COULEUR_TRAINEE: Color = Color(1.0, 0.89, 0.7, 0.85)

var boss: Ennemi = null
var _nom: String = ""
# Vides au départ : sans boss, rien à montrer (pleines, elles faisaient apparaître la barre).
var _part_vie: float = 0.0
var _part_trainee: float = 0.0
var _attente_trainee: float = 0.0
var _en_colere: bool = false
# La barre de break : ce qu'il en reste, s'il est à terre, et l'éclat quand elle prend un gros coup.
var _part_break: float = 1.0
var _brise: bool = false
var _eclat_break: float = 0.0
## 0 = cachée, 1 = toute visible (elle apparaît et s'efface en douceur).
var _apparition: float = 0.0
var _avant_recherche: float = 0.0
var _temps: float = 0.0
var _dernier_instant: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dernier_instant = Time.get_ticks_msec() / 1000.0
	# Différé : la nouvelle taille de l'écran est alors bien connue.
	Ecran.disposition_changee.connect(_se_placer, CONNECT_DEFERRED)
	Options.options_changees.connect(_se_placer)
	_se_placer()
	visible = false


# En haut au milieu (un peu à droite s'il le faut, pour les carrés des statuts du héros) ;
# sur un écran étroit, toute la largeur, juste sous la plaque du héros.
func _se_placer() -> void:
	var largeur_ecran := Ecran.largeur()
	var gauche := largeur_ecran / 2.0 - LARGEUR_LARGE / 2.0
	var haut := HAUT_LARGE
	var droite := largeur_ecran - MARGE_ETROIT
	if Ecran.tactile:
		droite = largeur_ecran - MARGE_DROITE_TACTILE
	if Ecran.est_etroit():
		gauche = MARGE_ETROIT
		droite = largeur_ecran - MARGE_ETROIT
		haut = HAUT_ETROIT_SOUS_COMPTEUR if Options.compteur_images else HAUT_ETROIT
	else:
		gauche = maxf(gauche, GAUCHE_MIN_LARGE)
		droite = minf(gauche + LARGEUR_LARGE, droite)
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2(gauche, haut)
	size = Vector2(maxf(droite - gauche, 100.0), HAUTEUR)


# Animée en temps réel (Engine.time_scale change avec le Ressenti des coups).
func _process(_delta: float) -> void:
	var instant := Time.get_ticks_msec() / 1000.0
	var pas := clampf(instant - _dernier_instant, 0.0, 0.1)
	_dernier_instant = instant
	_temps += pas
	_avant_recherche -= pas
	if _avant_recherche <= 0.0:
		_avant_recherche = INTERVALLE_RECHERCHE
		_chercher_le_boss()
	var vivant := is_instance_valid(boss) and not boss.points_de_vie.est_mort()
	if is_instance_valid(boss):
		var maximum := maxf(boss.points_de_vie.maximum, 1.0)
		_part_vie = clampf(boss.points_de_vie.actuels / maximum, 0.0, 1.0)
		_en_colere = boss is Boss and (boss as Boss).en_colere
		_suivre_le_break(pas)
	elif _apparition > 0.0:
		_part_vie = 0.0
	# La traînée claire attend un peu, puis rattrape la vie.
	if _part_trainee > _part_vie:
		_attente_trainee -= pas
		if _attente_trainee <= 0.0:
			_part_trainee = maxf(_part_trainee - VITESSE_TRAINEE * pas, _part_vie)
	else:
		_part_trainee = _part_vie
		_attente_trainee = ATTENTE_TRAINEE
	# Elle apparaît avec le boss ; une fois la traînée vidée (boss vaincu), elle s'efface.
	# Jamais sans boss : la traînée ne la garde que si elle était déjà montrée.
	var voulue := 1.0 if vivant or (_apparition > 0.0 and _part_trainee > 0.001) else 0.0
	_apparition = move_toward(_apparition, voulue, pas / DUREE_APPARITION)
	visible = _apparition > 0.0
	modulate.a = _apparition
	if visible:
		queue_redraw()


func _suivre_le_break(pas: float) -> void:
	_eclat_break = maxf(_eclat_break - pas * 3.0, 0.0)
	var barre := BarreBreak.de(boss)
	if barre == null:
		return
	if _part_break - barre.part > 0.03:
		_eclat_break = 1.0
	_part_break = barre.part
	_brise = barre.temps_a_terre > 0.0


# Le boss à montrer : on garde celui qu'on a tant qu'il vit ; sinon on en cherche un nouveau.
func _chercher_le_boss() -> void:
	if is_instance_valid(boss) and not boss.points_de_vie.est_mort():
		return
	# (Les Deux Mains : leur chef n'est pas dans le groupe des ennemis, seulement dans le nôtre.)
	var candidats := get_tree().get_nodes_in_group(&"ennemis")
	candidats.append_array(get_tree().get_nodes_in_group(GROUPE))
	for noeud in candidats:
		var ennemi := noeud as Ennemi
		if ennemi != null and not ennemi.points_de_vie.est_mort() and _est_a_montrer(ennemi):
			boss = ennemi
			_nom = ennemi.nom_bestiaire
			if ennemi is Boss and (ennemi as Boss).nom_annonce != "":
				_nom = (ennemi as Boss).nom_annonce
			_part_vie = 1.0
			_part_trainee = 1.0
			return


func _est_a_montrer(ennemi: Ennemi) -> bool:
	return montre_le_boss(ennemi)


## Cet ennemi a-t-il droit à la grande barre ? (Lu aussi par BarreVieEnnemi : alors pas de
## petite barre au-dessus de lui.)
static func montre_le_boss(ennemi: Ennemi) -> bool:
	if ennemi.is_in_group(GROUPE) or ennemi is Maudit:
		return true
	if not ennemi is Boss or ennemi.is_in_group(&"invocations"):
		return false
	var salle := ennemi.get_tree().get_first_node_in_group(Salle.GROUPE) as Salle
	return salle != null and salle.salle_du_boss


func _draw() -> void:
	# Le nom du boss, centré au-dessus de la barre ; à droite, la part de vie qui reste.
	StyleVerre.ecrire(self, get_theme_font("font", &"Titre"), Vector2(0.0, HAUTEUR_NOM - 4.0), _nom,
		size.x, TAILLE_NOM, StyleVerre.DORE, HORIZONTAL_ALIGNMENT_CENTER)
	StyleVerre.ecrire(self, get_theme_font("font", &"CartePrix"), Vector2(0.0, HAUTEUR_NOM - 4.0),
		"%d %%" % ceili(_part_vie * 100.0), size.x, TAILLE_PART, StyleVerre.TEXTE,
		HORIZONTAL_ALIGNMENT_RIGHT)
	# La barre : son bord bat pendant la colère.
	var cadre := Rect2(1.0, HAUTEUR_NOM + 6.0, size.x - 2.0, HAUTEUR_BARRE)
	var battement := 0.5 + 0.5 * sin(_temps * 6.0) if _en_colere else 0.0
	StyleVerre.dessiner_creux(self, cadre, StyleVerre.LISERE.lerp(COULEUR_COLERE, battement))
	if _part_trainee > _part_vie:
		StyleVerre.remplir_barre(self, cadre, _part_trainee, COULEUR_TRAINEE)
	if _part_vie > 0.001:
		var couleur := COULEUR_COLERE.lerp(Color.WHITE, battement * 0.15) if _en_colere \
			else StyleVerre.VIE
		StyleVerre.remplir_barre(self, cadre, _part_vie, couleur)
	_dessiner_le_break(cadre)


# « Break », puis la barre violette. À terre, ou vide (il va tomber) : elle bat.
func _dessiner_le_break(vie: Rect2) -> void:
	var bat := 0.5 + 0.5 * sin(_temps * 9.0) if _brise or _part_break <= 0.0 else 0.0
	var couleur := BarreBreak.COULEUR.lerp(Color.WHITE, maxf(bat * 0.45, _eclat_break * 0.6))
	var cadre := Rect2(vie.position.x + LARGEUR_MOT_BREAK, vie.end.y + ECART_BREAK,
		vie.size.x - LARGEUR_MOT_BREAK, HAUTEUR_BREAK)
	StyleVerre.ecrire(self, get_theme_font("font", &"Titre"), Vector2(3.0, cadre.end.y + 2.0),
		"Break", LARGEUR_MOT_BREAK, TAILLE_BREAK, couleur.lightened(0.35))
	StyleVerre.dessiner_creux(self, cadre, StyleVerre.LISERE.lerp(BarreBreak.COULEUR, 0.6))
	if _part_break > 0.001:
		StyleVerre.remplir_barre(self, cadre, _part_break, couleur)
