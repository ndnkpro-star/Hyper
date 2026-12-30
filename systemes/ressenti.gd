# ressenti.gd
# Autoload « Ressenti » : les petits effets qui donnent du poids aux coups (« game feel ») :
# - la MICRO-PAUSE : le jeu se fige une fraction de seconde quand un coup touche ;
# - le COUP FINAL (étape 487) : le dernier ennemi d'une salle tombe (ou un boss) : l'image se fige
#   en NOIR ET BLANC une fraction de seconde, puis la couleur revient et le jeu repart au RALENTI ;
#   Étape 517 : ce ralenti dure 1 s, et rien ne le coupe : les cartes d'une montée de niveau et
#   d'un boss l'attendent, et le menu Pause arrête son compte (il reprend après) ;
# - l'ESQUIVE PARFAITE (étape 617) : le jeu passe au ralenti un instant, l'image pâlit, puis tout
#   repart en douceur ;
# - le TREMBLEMENT de l'écran (s'il est coché dans le menu Pause : Options.tremblement_ecran).
# (Le flash blanc des ennemis touchés est dans ennemi.gd.)
# Le temps du jeu est ralenti avec Engine.time_scale (1 = normal, 0,3 = trois fois plus lent).
# Les durées sont comptées en temps RÉEL (Time.get_ticks_msec), pas en temps du jeu.
extends Node

## Émis à chaque coup direct du héros de ce joueur qui fait des dégâts à un ennemi (ou au
## mannequin) : le compteur de combo l'écoute (CompteurCombo, étape 456).
signal coup_porte(coup: Coup)

# Pendant une micro-pause, le jeu va 20 fois moins vite (presque figé).
const ECHELLE_MICRO_PAUSE: float = 0.05
# Depuis l'étape 106, la micro-pause et le tremblement dépendent des DÉGÂTS du coup :
# rien en dessous du seuil, puis de plus en plus fort jusqu'aux dégâts « très gros ».
# Coups du joueur sur un ennemi :
const DEGATS_SEUIL: float = 12.0
const DEGATS_TRES_GROS: float = 100.0
const MICRO_PAUSE_MAX: float = 0.07
const TREMBLEMENT_MAX: float = 0.35
# Coups reçus par le joueur :
const DEGATS_RECUS_SEUIL: float = 5.0
const DEGATS_RECUS_TRES_GROS: float = 45.0
const MICRO_PAUSE_RECUE_MAX: float = 0.06
# Étape 484 : tout coup reçu secoue l'écran (au moins TREMBLEMENT_RECU_MIN), les gros bien plus.
const TREMBLEMENT_RECU_MIN: float = 0.4
const TREMBLEMENT_RECU_MAX: float = 0.85
# Pas deux micro-pauses à moins de 0,12 s d'écart (coups multiples, projectiles...).
const INTERVALLE_MICRO_PAUSES: int = 120
const TREMBLEMENT_EXPLOSION: float = 0.2
# Le ralenti de fin de salle : le jeu à 30 % de sa vitesse pendant 1,7 s (étape 532 : tout l'effet
# du dernier coup est plus long, demande du 24/12/2026).
const FACTEUR_RALENTI_FINAL: float = 0.3
const DUREE_RALENTI_FINAL: float = 1.7
# Avant ce ralenti : l'image figée en noir et blanc, puis le temps que met la couleur à revenir.
const DUREE_COUP_FINAL: float = 0.4
const DUREE_RETOUR_COULEUR: float = 0.8
# L'esquive parfaite : le jeu à 25 % de sa vitesse pendant 0,45 s, puis 0,3 s pour repartir ; les
# couleurs pâlissent d'autant (0,6 = au plus fort, plus de la moitié de la couleur en moins).
const FACTEUR_ESQUIVE: float = 0.25
const DUREE_ESQUIVE: float = 0.45
const DUREE_REPRISE: float = 0.3
const PALEUR_ESQUIVE: float = 0.6
# Touché très souvent (un rayon qui frappe 4 fois par seconde) : au plus un effet tous les 0,4 s.
const INTERVALLE_JOUEUR_TOUCHE: int = 400

# Les moments (en millisecondes, temps réel) où la micro-pause et le ralenti s'arrêtent.
var fin_micro_pause: int = 0
var fin_ralenti: int = 0
var facteur_ralenti: float = 1.0
# Le moment où l'image figée du coup final reprend vie (sa couleur revient ensuite).
var fin_coup_final: int = -100000
# Le moment où le ralenti du coup final s'arrête, et celui de l'image d'avant.
var fin_ralenti_final: int = -100000
var instant_d_avant: int = 0
# Le moment où le ralenti d'une esquive parfaite commence à s'arrêter.
var fin_esquive: int = -100000
var dernier_coup_recu: int = -100000
var derniere_micro_pause: int = -100000


func _ready() -> void:
	# Il continue de compter même quand le jeu est en pause (écran de choix...).
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	var maintenant := Time.get_ticks_msec()
	if get_tree().paused and instant_d_avant < fin_ralenti_final:
		# Le jeu est en pause pendant le coup final : il attend, tout entier.
		var ecoule := maintenant - instant_d_avant
		fin_coup_final += ecoule
		fin_ralenti_final += ecoule
		fin_micro_pause += ecoule
	instant_d_avant = maintenant
	_appliquer()


# Un coup du joueur touche un ennemi : plus il fait de dégâts, plus le jeu se fige et plus
# l'écran tremble (rien pour les petits coups).
func quand_coup_porte(coup: Coup) -> void:
	if coup.degats > 0.0 and coup.source is Joueur:
		coup_porte.emit(coup)
	var force := _force_selon_degats(coup.degats, DEGATS_SEUIL, DEGATS_TRES_GROS)
	# Certaines attaques secouent moins (ex. l'Éclair : Attaque.facteur_ressenti).
	if coup.attaque != null:
		force *= coup.attaque.facteur_ressenti
	if force <= 0.0:
		return
	_micro_pause_espacee(MICRO_PAUSE_MAX * force)
	secouer(TREMBLEMENT_MAX * force)


# Le joueur est touché : pareil, selon les dégâts reçus ; mais même un petit coup secoue l'écran
# (les bords rouges sont dans EffetTouche, un nœud du HUD).
func quand_joueur_touche(degats: float) -> void:
	var maintenant := Time.get_ticks_msec()
	if maintenant - dernier_coup_recu < INTERVALLE_JOUEUR_TOUCHE:
		return
	if degats <= 0.0:
		return
	dernier_coup_recu = maintenant
	var force := _force_selon_degats(degats, DEGATS_RECUS_SEUIL, DEGATS_RECUS_TRES_GROS)
	secouer(lerpf(TREMBLEMENT_RECU_MIN, TREMBLEMENT_RECU_MAX, force))
	if force > 0.0:
		_micro_pause_espacee(MICRO_PAUSE_RECUE_MAX * force)


# De 0 (dégâts sous le seuil) à 1 (dégâts très gros ou plus).
func _force_selon_degats(degats: float, seuil: float, tres_gros: float) -> float:
	return clampf((degats - seuil) / (tres_gros - seuil), 0.0, 1.0)


func _micro_pause_espacee(duree: float) -> void:
	var maintenant := Time.get_ticks_msec()
	if maintenant - derniere_micro_pause < INTERVALLE_MICRO_PAUSES:
		return
	derniere_micro_pause = maintenant
	micro_pause(duree)


# Une explosion (boule de feu, kunai explosif...).
func quand_explosion() -> void:
	secouer(TREMBLEMENT_EXPLOSION)


# La salle est vidée (dernier ennemi, mini-boss ou boss vaincu) : le coup final.
func ralenti_final() -> void:
	fin_coup_final = Time.get_ticks_msec() + int(DUREE_COUP_FINAL * 1000.0)
	micro_pause(DUREE_COUP_FINAL)
	fin_ralenti_final = fin_coup_final + int(DUREE_RALENTI_FINAL * 1000.0)
	_appliquer()


# Combien l'image est en noir et blanc : 1 pendant qu'elle est figée, puis de moins en moins
# (lu par EnvironnementReglable).
func noir_et_blanc() -> float:
	var depuis := (Time.get_ticks_msec() - fin_coup_final) / 1000.0
	var coup_final := clampf(1.0 - depuis / DUREE_RETOUR_COULEUR, 0.0, 1.0)
	return maxf(coup_final, PALEUR_ESQUIVE * _force_de_l_esquive())


# Le héros vient d'éviter un coup au tout dernier moment (EsquiveParfaite).
func esquive_parfaite() -> void:
	fin_esquive = Time.get_ticks_msec() + int(DUREE_ESQUIVE * 1000.0)
	_appliquer()


# De 1 (en plein ralenti de l'esquive parfaite) à 0 (tout est revenu à la normale).
func _force_de_l_esquive() -> float:
	var depuis := (Time.get_ticks_msec() - fin_esquive) / 1000.0
	return clampf(1.0 - depuis / DUREE_REPRISE, 0.0, 1.0)


# Le temps (s) qu'il reste avant que l'image figée du coup final reprenne vie.
func attente_du_coup_final() -> float:
	return maxf((fin_coup_final - Time.get_ticks_msec()) / 1000.0, 0.0)


# Rend la main quand le ralenti du coup final est fini (tout de suite s'il n'y en a pas) : à
# attendre (await) avant d'ouvrir un écran de choix à la fin d'une salle.
func attendre_la_fin_du_ralenti() -> void:
	while Time.get_ticks_msec() < fin_ralenti_final:
		await get_tree().process_frame


func micro_pause(duree: float) -> void:
	fin_micro_pause = maxi(fin_micro_pause, Time.get_ticks_msec() + int(duree * 1000.0))
	_appliquer()


func ralenti(facteur: float, duree: float) -> void:
	facteur_ralenti = facteur
	fin_ralenti = maxi(fin_ralenti, Time.get_ticks_msec() + int(duree * 1000.0))
	_appliquer()


# Secoue la caméra (si l'option est cochée et si c'est une caméra qui sait trembler).
func secouer(force: float) -> void:
	if not Options.tremblement_ecran:
		return
	var camera := get_viewport().get_camera_3d()
	if camera is CameraSuiveuse:
		(camera as CameraSuiveuse).secouer(force)


# La vitesse du jeu : normale, ralentie, ou presque figée (la plus lente l'emporte).
func _appliquer() -> void:
	var maintenant := Time.get_ticks_msec()
	var echelle := 1.0
	if maintenant < fin_ralenti:
		echelle = facteur_ralenti
	echelle = minf(echelle, lerpf(1.0, FACTEUR_ESQUIVE, _force_de_l_esquive()))
	if maintenant < fin_ralenti_final:
		echelle = minf(echelle, FACTEUR_RALENTI_FINAL)
	if maintenant < fin_micro_pause:
		echelle = minf(echelle, ECHELLE_MICRO_PAUSE)
	Engine.time_scale = echelle
