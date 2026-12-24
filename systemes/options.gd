# options.gd
# Autoload « Options » : les réglages choisis par la personne qui joue (menu Pause).
# Ils sont sauvegardés dans user://options.cfg et gardés d'une partie à l'autre.
extends Node

signal options_changees
## Une autre tenue a été choisie (chez Zango) : le joueur refait son modèle 3D.
signal tenue_changee
## La luminosité ou le contraste a changé : les lieux règlent leur image (EnvironnementReglable).
signal image_changee
## La qualité de l'image a changé (étape 445) : le décor se montre ou se cache (SelonQualite).
signal qualite_changee

## La qualité de l'image (étape 445, idée 11 du 22/12/2026) : ÉCONOME = le jeu le plus léger (sans
## les grands décors, image 3D un peu moins fine) ; NORMALE = tout le décor ; BELLE = encore plus.
enum Qualite { ECONOME, NORMALE, BELLE }

const CHEMIN: String = "user://options.cfg"
# Luminosité et contraste de l'image : 1 = 100 % = l'image normale du jeu.
const IMAGE_PAR_DEFAUT: float = 1.0
# Attente avant d'écrire le fichier quand on bouge un curseur (pas à chaque petit pas).
const DELAI_SAUVEGARDE: float = 0.5
# Pour chaque qualité : la finesse de l'image 3D (0,75 = dessinée avec 3 points sur 4 dans chaque
# sens, puis agrandie : presque moitié moins de travail ; les textes restent nets), et le lissage
# des bords en escalier (MSAA).
const FINESSE: Array[float] = [0.75, 1.0, 1.0]
# Moins de mémoire graphique (étape 544 : le téléphone coupait l'image du jeu quand il en prenait
# trop). NETTETE : sur la version web, la finesse de l'écran à ne pas dépasser (0 = toute celle de
# l'appareil ; un iPhone est à 3). OMBRES : la taille de l'image où le soleil dessine les ombres
# (deux fois plus grande = quatre fois plus de mémoire, et de travail à chaque image).
const NETTETE: Array[int] = [2, 2, 0]
const OMBRES: Array[int] = [2048, 2048, 4096]
const LISSAGE: Array[Viewport.MSAA] = [
	Viewport.MSAA_DISABLED, Viewport.MSAA_DISABLED, Viewport.MSAA_2X,
]

# Au tactile : si on attaque sans diriger le joystick, le personnage se tourne
# tout seul vers l'ennemi le plus proche.
var aide_visee: bool = true
# Visée automatique des sorts (étape 226, demande du 07/12/2026), au clavier, à la manette et au
# doigt : un sort part vers l'ennemi le plus « en face » du personnage (voir LanceurSort).
var visee_auto_sorts: bool = true
# Contrôle à une main au tactile (étape 258, demande du 11/12/2026) : le doigt glisse pour
# marcher, touche pour attaquer, balaie pour esquiver (voir GestesUneMain). Faux = les anciens
# boutons Attaque et Roulade, avec le joystick à gauche.
var controle_une_main: bool = true
# L'écran tremble un peu aux gros coups et quand on est touché (voir l'autoload Ressenti).
var tremblement_ecran: bool = true
# Les torches et bougies du décor éclairent vraiment autour d'elles (plus beau, mais plus
# lourd à dessiner : à décocher si le jeu rame). Voir LueurDecor.
var lumieres_torches: bool = true
# Affiche le compteur d'images par seconde en haut à gauche (voir CompteurImages).
var compteur_images: bool = false
# La tenue du héros (étape 235) : le chemin de son fichier (donnees/tenues/*.tres) ; vide =
# la tenue de base. Choisie gratuitement chez Zango le Dozo, onglet « Sapologie ».
var tenue: String = ""
# Luminosité et contraste de l'image 3D (étape 245), de 0,5 à 1,5 (menu Pause > Options > Image).
var luminosite: float = IMAGE_PAR_DEFAUT
var contraste: float = IMAGE_PAR_DEFAUT
# La qualité de l'image (menu Pause > Options, voir Qualite ci-dessus).
var qualite: int = Qualite.NORMALE
# Une sauvegarde est déjà prévue (voir _sauvegarder_bientot).
var sauvegarde_prevue: bool = false


func _ready() -> void:
	charger()
	_appliquer_la_qualite()


func definir_aide_visee(active: bool) -> void:
	aide_visee = active
	sauvegarder()
	options_changees.emit()


func definir_visee_auto_sorts(active: bool) -> void:
	visee_auto_sorts = active
	sauvegarder()
	options_changees.emit()


# Un réglage à cocher, d'après son nom (les cases CaseOption du menu Pause, étape 258).
func definir_option(nom: StringName, active: bool) -> void:
	set(nom, active)
	sauvegarder()
	options_changees.emit()


func definir_tremblement_ecran(active: bool) -> void:
	tremblement_ecran = active
	sauvegarder()
	options_changees.emit()


func definir_lumieres_torches(active: bool) -> void:
	lumieres_torches = active
	sauvegarder()
	options_changees.emit()


func definir_compteur_images(active: bool) -> void:
	compteur_images = active
	sauvegarder()
	options_changees.emit()


func definir_tenue(chemin: String) -> void:
	tenue = chemin
	sauvegarder()
	tenue_changee.emit()


func definir_luminosite(valeur: float) -> void:
	luminosite = valeur
	image_changee.emit()
	_sauvegarder_bientot()


func definir_contraste(valeur: float) -> void:
	contraste = valeur
	image_changee.emit()
	_sauvegarder_bientot()


func definir_qualite(niveau: int) -> void:
	qualite = clampi(niveau, Qualite.ECONOME, Qualite.BELLE)
	_appliquer_la_qualite()
	sauvegarder()
	qualite_changee.emit()


# La fenêtre du jeu dessine l'image 3D à la finesse et avec le lissage de cette qualité.
func _appliquer_la_qualite() -> void:
	var fenetre := get_tree().root
	fenetre.scaling_3d_scale = FINESSE[qualite]
	fenetre.msaa_3d = LISSAGE[qualite]
	PageWeb.limiter_la_nettete(NETTETE[qualite])
	RenderingServer.directional_shadow_atlas_set_size(OMBRES[qualite], true)


# Le bouton « Par défaut » de la section Image : luminosité et contraste à 100 %.
func remettre_image_par_defaut() -> void:
	luminosite = IMAGE_PAR_DEFAUT
	contraste = IMAGE_PAR_DEFAUT
	image_changee.emit()
	sauvegarder()


func charger() -> void:
	var fichier := ConfigFile.new()
	if fichier.load(CHEMIN) != OK:
		# Pas encore de fichier (premier lancement) : on garde les valeurs par défaut.
		return
	aide_visee = bool(fichier.get_value("commandes", "aide_visee", aide_visee))
	visee_auto_sorts = bool(fichier.get_value("commandes", "visee_auto_sorts", visee_auto_sorts))
	controle_une_main = bool(fichier.get_value("commandes", "une_main", controle_une_main))
	tremblement_ecran = bool(fichier.get_value("affichage", "tremblement_ecran", tremblement_ecran))
	lumieres_torches = bool(fichier.get_value("affichage", "lumieres_torches", lumieres_torches))
	compteur_images = bool(fichier.get_value("affichage", "compteur_images", compteur_images))
	tenue = str(fichier.get_value("apparence", "tenue", tenue))
	luminosite = clampf(float(fichier.get_value("affichage", "luminosite", luminosite)), 0.5, 1.5)
	contraste = clampf(float(fichier.get_value("affichage", "contraste", contraste)), 0.5, 1.5)
	qualite = clampi(int(fichier.get_value("affichage", "qualite", qualite)), 0, Qualite.BELLE)


func sauvegarder() -> void:
	var fichier := ConfigFile.new()
	fichier.set_value("commandes", "aide_visee", aide_visee)
	fichier.set_value("commandes", "visee_auto_sorts", visee_auto_sorts)
	fichier.set_value("commandes", "une_main", controle_une_main)
	fichier.set_value("affichage", "tremblement_ecran", tremblement_ecran)
	fichier.set_value("affichage", "lumieres_torches", lumieres_torches)
	fichier.set_value("affichage", "compteur_images", compteur_images)
	fichier.set_value("apparence", "tenue", tenue)
	fichier.set_value("affichage", "luminosite", luminosite)
	fichier.set_value("affichage", "contraste", contraste)
	fichier.set_value("affichage", "qualite", qualite)
	fichier.save(CHEMIN)


# Pendant qu'on fait glisser un curseur, la valeur change à chaque petit pas : on n'écrit le
# fichier qu'une fois, un peu après (minuteur qui marche aussi pendant la pause du jeu).
func _sauvegarder_bientot() -> void:
	if sauvegarde_prevue:
		return
	sauvegarde_prevue = true
	await get_tree().create_timer(DELAI_SAUVEGARDE, true, false, true).timeout
	sauvegarde_prevue = false
	sauvegarder()
