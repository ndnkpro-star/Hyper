# jeu.gd
# Le « chef d'orchestre » du jeu. C'est un « autoload » : Godot le crée
# automatiquement au lancement, il existe en permanence (même quand on
# change de salle) et on peut l'appeler de partout sous le nom « Jeu ».
# (Il est déclaré dans Projet > Paramètres du projet, onglet « Globals ».)
# Pour l'instant, il s'occupe de passer d'un lieu à l'autre.
extends Node

const SCENE_HUB: String = "res://niveaux/hub.tscn"
const SCENE_PARTIE: String = "res://niveaux/partie.tscn"
const SCENE_BAC_A_SABLE: String = "res://niveaux/bac_a_sable.tscn"
## La vérification faite par GitHub à chaque construction de la version web.
const VERIFICATION: String = "res://systemes/verification/verifier_decor.gd"
## Essai sans écran : une partie jouée toute seule (« -- --partie-auto », dossier outils/ : absent
## de la version publiée).
const PARTIE_AUTO: String = "res://outils/essais/partie_auto.gd"
## Le banc d'essai de l'image (étape 444 : images par seconde et captures, avec un écran virtuel).
const ESSAI_IMAGES: String = "res://systemes/verification/essai_images.gd"
## Le photographe (étape 459) : il prend les images des écrans de chargement.
const PHOTOGRAPHE: String = "res://systemes/verification/photographe.gd"
## La mémoire graphique, mesurée dans un vrai navigateur (étape 542).
const ESSAI_MEMOIRE: String = "res://systemes/verification/essai_memoire.gd"
## Un combat sans fin, joué dans un vrai Safari (étape 550 : l'image coupée des iPhone).
const ESSAI_COMBAT: String = "res://systemes/verification/essai_combat.gd"
## Les mondes à part (étapes 460 et 464). Étape 576 : un boss vaincu très vite mène à l'Horlogerie,
## assez de salles parfaites au Cirque (EnchainementMondes). On peut aussi les visiter (pupitre du
## bac à sable).
const MONDES_A_PART: Array[String] = [
	"res://donnees/mondes/horlogerie.tres",
	"res://donnees/mondes/cirque.tres",
]
## Les mondes JUMEAUX (étape 528) : l'Échiquier prend la place de la Crypte, une partie sur deux au
## hasard (Monde.jumeau, tiré par EnchainementMondes.tirer_les_jumeaux). Ici, la liste pour ceux qui
## montrent tous les mondes : Zango, le pupitre de la salle d'essai, les essais de GitHub.
const MONDES_JUMEAUX: Array[String] = ["res://donnees/mondes/echiquier.tres"]
## Changement de lieu (étape 249) : images attendues avant (pour que l'écran « Chargement… »
## soit bien affiché) et après (le temps que le nouveau lieu se construise), puis le fondu (s).
const IMAGES_AVANT_CHANGEMENT: int = 2
const IMAGES_APRES_CHANGEMENT: int = 3
const DUREE_OUVERTURE: float = 0.35

# Vrai pendant une partie (réglé par la partie elle-même), faux dans le hub.
var en_partie: bool = false
# Le monde à part qu'on part visiter (la partie le lit en commençant, puis l'oublie).
var monde_visite: Monde = null
# L'écran noir « Chargement… » des changements de lieu (étape 249). Le jeu se fige un instant
# le temps de fabriquer le nouveau lieu (hub, partie...) : derrière cet écran, ça ne se voit
# plus (avant, l'image restait bloquée sur l'ancien lieu).
var rideau: Rideau = null
var changement_en_cours: bool = false


func _ready() -> void:
	rideau = Rideau.new()
	add_child(rideau)
	# La boîte noire (étape 550) : seulement dans un navigateur.
	if OS.has_feature("web"):
		add_child(BoiteNoire.new())
	# Seulement si le jeu est lancé avec « -- --verifier-decor » (par GitHub, sans écran) :
	# get_cmdline_user_args() = ce qui suit « -- » dans la commande.
	var essais: Array[Array] = [
		["--verifier-decor", VERIFICATION], ["--partie-auto", PARTIE_AUTO],
		["--essai-images", ESSAI_IMAGES], ["--photos", PHOTOGRAPHE],
		["--essai-memoire", ESSAI_MEMOIRE], ["--essai-combat", ESSAI_COMBAT],
	]
	for essai in essais:
		if OS.get_cmdline_user_args().has(str(essai[0])) and ResourceLoader.exists(str(essai[1])):
			var script := load(str(essai[1])) as GDScript
			if script != null:
				get_tree().root.add_child.call_deferred(script.new() as Node)
	# Faire de la place avant de construire le premier lieu : les brouillons des scripts (étape 631).
	Brouillons.tout_lire_et_rendre(get_script() as GDScript)


# Retour au hub de démarrage (après une mort ou une victoire).
func aller_au_hub() -> void:
	en_partie = false
	# La progression des armes est enregistrée à chaque retour au hub.
	Progression.sauvegarder()
	_changer_de_scene(SCENE_HUB)


# Départ d'une nouvelle partie depuis le hub. En coop, c'est le réseau qui lance la partie pour
# tout le monde en même temps (Reseau.demander_depart, puis lancer_partie chez chacun).
func commencer_partie() -> void:
	if not Reseau.demander_depart():
		lancer_partie()


func lancer_partie() -> void:
	_changer_de_scene(SCENE_PARTIE)


# Une partie dans un seul monde, un monde à part (étape 460). Pas en coop : le serveur ne
# saurait pas où on va.
func visiter(monde: Monde) -> void:
	if changement_en_cours or Reseau.en_coop():
		return
	monde_visite = monde
	lancer_partie()


# La salle d'essai, à côté du hub (pour tester sorts, objets, ennemis...).
func aller_au_bac_a_sable() -> void:
	en_partie = false
	_changer_de_scene(SCENE_BAC_A_SABLE)


func _changer_de_scene(chemin: String) -> void:
	# Si le jeu était en pause (écran de mort), on le relance.
	get_tree().paused = false
	if changement_en_cours:
		return
	changement_en_cours = true
	PageWeb.noter(PageWeb.AU_HUB if chemin == SCENE_HUB else "Départ")
	rideau.fermer_tout_de_suite(true)
	for _i in IMAGES_AVANT_CHANGEMENT:
		await get_tree().process_frame
	# On lâche les programmes de la puce graphique gardés pour l'ancien lieu (étape 556).
	GardeMateriaux.changer_de_lieu("")
	# Et les modèles et les décors de cet ancien lieu (étape 631).
	Rangement.changer_de_lieu()
	# Remplace toute la scène actuelle par une autre.
	get_tree().change_scene_to_file(chemin)
	# Les images des lettres de ses menus (étape 634) : l'ancien lieu est parti, le nouveau pas
	# encore là, il n'y a que « Chargement… » à redessiner.
	Lettres.rendre()
	for _i in IMAGES_APRES_CHANGEMENT:
		await get_tree().process_frame
	changement_en_cours = false
	rideau.ouvrir(DUREE_OUVERTURE)
